import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../utils/game_colors.dart';

enum FlipperSide { left, right }

/// Flippers do Pinball com motor rotativo (RevoluteJoint).
class Flipper extends BodyComponent {
  final FlipperSide side;
  final Vector2 _startPosition;
  late final RevoluteJoint _joint;

  Flipper({required this.side, required Vector2 position}) : _startPosition = position;

  @override
  Body createBody() {
    final isLeft = side == FlipperSide.left;
    final shape = PolygonShape();
    
    final length = GameConstants.flipperLength;
    final width = GameConstants.flipperWidth;
    
    // Calcula o encaixe correto pro polígono baseado no pivô
    final offset = isLeft ? Vector2(length / 2, 0) : Vector2(-length / 2, 0);
    shape.setAsBox(length / 2, width / 2, offset, 0.0);

    final fixtureDef = FixtureDef(shape)
      ..density = 10.0
      ..restitution = 0.2
      ..friction = 0.5;

    final bodyDef = BodyDef()
      ..type = BodyType.dynamic
      ..position = _startPosition;

    final flipperBody = world.createBody(bodyDef)..createFixture(fixtureDef);

    // Anchor body invisível pra servir como âncora do joint
    final anchorBodyDef = BodyDef()..position = _startPosition;
    final anchorBody = world.createBody(anchorBodyDef);

    final jointDef = RevoluteJointDef()
      ..initialize(anchorBody, flipperBody, _startPosition)
      ..enableLimit = true
      ..enableMotor = true
      ..maxMotorTorque = 5000.0
      ..motorSpeed = 0.0;

    // Ajusta o ângulo baseado no lado (esquerdo bate pra cima no sentido horário ou anti-horário)
    if (isLeft) {
      jointDef.lowerAngle = -GameConstants.flipperMaxAngle;
      jointDef.upperAngle = GameConstants.flipperMaxAngle * 1.5;
    } else {
      jointDef.lowerAngle = -GameConstants.flipperMaxAngle * 1.5;
      jointDef.upperAngle = GameConstants.flipperMaxAngle;
    }

    _joint = RevoluteJoint(jointDef);
    world.createJoint(_joint);
    return flipperBody;
  }

  /// Acionado via tap na tela.
  void flip() {
    _joint.motorSpeed = side == FlipperSide.left 
      ? GameConstants.flipperSpeed 
      : -GameConstants.flipperSpeed;
  }

  /// Acionado via release da tela.
  void relax() {
    _joint.motorSpeed = side == FlipperSide.left 
      ? -GameConstants.flipperSpeed 
      : GameConstants.flipperSpeed;
  }

  @override
  void render(Canvas canvas) {
    final isLeft = side == FlipperSide.left;
    final length = GameConstants.flipperLength;
    final width = GameConstants.flipperWidth;
    
    final rect = isLeft 
      ? Rect.fromLTRB(0, -width / 2, length, width / 2)
      : Rect.fromLTRB(-length, -width / 2, 0, width / 2);
      
    final rRect = RRect.fromRectAndRadius(rect, Radius.circular(width / 2));
    
    final paint = Paint()..color = GameColors.flipper;
    final glow = Paint()
      ..color = GameColors.flipperGlow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);
      
    canvas.drawRRect(rRect, glow);
    canvas.drawRRect(rRect, paint);
  }
}
