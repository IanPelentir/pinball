import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../utils/game_colors.dart';
import '../pinball_game.dart';
import 'ball.dart';

/// Bumpers: obstáculos fixos que impulsionam e dão score forte
class Bumper extends BodyComponent<PinballGame> with ContactCallbacks {
  final Vector2 _startPosition;

  Bumper({required Vector2 position}) : _startPosition = position;

  @override
  Body createBody() {
    final shape = CircleShape()..radius = GameConstants.bumperRadius;
    final fixtureDef = FixtureDef(shape)
      ..restitution = GameConstants.bumperRestitution // Alta resiliência (pulo)
      ..density = 1.0;

    final bodyDef = BodyDef()
      ..type = BodyType.static
      ..position = _startPosition;

    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }

  @override
  void beginContact(Object other, Contact contact) {
    super.beginContact(other, contact);
    
    if (other is Ball) {
      game.scoreProvider.onBumperHit(bonusActive: game.gameProvider.bonusActive);
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = GameColors.bumper;
    final glow = Paint()
      ..color = GameColors.bumperGlow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);

    canvas.drawCircle(Offset.zero, GameConstants.bumperRadius, glow);
    canvas.drawCircle(Offset.zero, GameConstants.bumperRadius, paint);
  }
}
