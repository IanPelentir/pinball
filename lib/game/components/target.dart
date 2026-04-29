import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import '../utils/game_colors.dart';
import '../pinball_game.dart';
import 'ball.dart';

/// Sensor quadrado ou fixo que dá muitos pontos.
class ScoreTarget extends BodyComponent<PinballGame> with ContactCallbacks {
  final Vector2 _startPosition;

  ScoreTarget({required Vector2 position}) : _startPosition = position;

  @override
  Body createBody() {
    final shape = PolygonShape()..setAsBox(0.8, 0.8, Vector2.zero(), 0.0);
    final fixtureDef = FixtureDef(shape)
      ..restitution = 0.3;

    final bodyDef = BodyDef()
      ..type = BodyType.static
      ..position = _startPosition;

    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }

  @override
  void beginContact(Object other, Contact contact) {
    super.beginContact(other, contact);
    if (other is Ball) {
      game.scoreProvider.onTargetHit(bonusActive: game.gameProvider.bonusActive);
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = GameColors.target
      ..style = PaintingStyle.fill;
    
    final glow = Paint()
      ..color = GameColors.targetGlow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);

    const rect = Rect.fromLTRB(-0.8, -0.8, 0.8, 0.8);
    final rRect = RRect.fromRectAndRadius(rect, const Radius.circular(0.2));

    canvas.drawRRect(rRect, glow);
    canvas.drawRRect(rRect, paint);
  }
}
