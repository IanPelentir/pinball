import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import '../utils/game_colors.dart';
import '../pinball_game.dart';
import 'ball.dart';

/// Parede estática limitadora usando EdgeShape.
class Wall extends BodyComponent<PinballGame> with ContactCallbacks {
  final Vector2 start;
  final Vector2 end;

  Wall({required this.start, required this.end});

  @override
  Body createBody() {
    final shape = EdgeShape()..set(start, end);
    final fixtureDef = FixtureDef(shape)
      ..restitution = 0.1
      ..friction = 0.3;

    final bodyDef = BodyDef()
      ..type = BodyType.static
      ..position = Vector2.zero();

    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }

  @override
  void beginContact(Object other, Contact contact) {
    super.beginContact(other, contact);
    if (other is Ball) {
      game.scoreProvider.onWallHit(bonusActive: game.gameProvider.bonusActive);
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = GameColors.wallBright
      ..strokeWidth = 0.2
      ..style = PaintingStyle.stroke;
    
    // Cor alternativa para glow
    final glow = Paint()
      ..color = const Color(0x6000E5FF)
      ..strokeWidth = 0.6
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.0);

    final p1 = Offset(start.x, start.y);
    final p2 = Offset(end.x, end.y);
    
    canvas.drawLine(p1, p2, glow);
    canvas.drawLine(p1, p2, paint);
  }
}
