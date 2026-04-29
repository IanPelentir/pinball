import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../utils/game_colors.dart';

/// Bola do Pinball usando Forge2D e fisica realística.
class Ball extends BodyComponent {
  final Vector2 _startPosition;

  Ball({required Vector2 position}) : _startPosition = position;

  @override
  Body createBody() {
    final shape = CircleShape()..radius = GameConstants.ballRadius;
    final fixtureDef = FixtureDef(shape)
      ..restitution = GameConstants.ballRestitution
      ..density = GameConstants.ballDensity
      ..friction = GameConstants.ballFriction;

    final bodyDef = BodyDef()
      ..type = BodyType.dynamic
      ..position = _startPosition
      ..bullet = true;

    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = GameColors.ball
      ..style = PaintingStyle.fill;
    
    final glowPaint = Paint()
      ..color = GameColors.ballGlow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);

    // Efeito de neon p/ Space Pinball
    canvas.drawCircle(Offset.zero, GameConstants.ballRadius, glowPaint);
    canvas.drawCircle(Offset.zero, GameConstants.ballRadius, paint);
  }
}
