import 'package:flame/events.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import '../../core/constants.dart';
import '../providers/score_provider.dart';
import '../providers/game_provider.dart';
import 'components/ball.dart';
import 'components/flipper.dart';
import 'components/bumper.dart';
import 'components/wall.dart';
import 'components/target.dart';

/// O Engine Principal do Jogo baseada em Flame + Forge2D.
/// Recebe os providers por injeção para separar lógica de UI (MVC).
class PinballGame extends Forge2DGame with TapCallbacks {
  final ScoreProvider scoreProvider;
  final GameProvider gameProvider;

  PinballGame({
    required this.scoreProvider,
    required this.gameProvider,
  }) : super(gravity: Vector2(0, GameConstants.gravity), zoom: 30.0);

  late Flipper leftFlipper;
  late Flipper rightFlipper;
  late Ball ball;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    final width = GameConstants.boardWidth;
    final height = GameConstants.boardHeight;
    
    // Walls and board limits
    world.add(Wall(start: Vector2(-width / 2, -height / 2), end: Vector2(width / 2, -height / 2))); // Top
    world.add(Wall(start: Vector2(-width / 2, -height / 2), end: Vector2(-width / 1.5, height / 2))); // Left funneled
    world.add(Wall(start: Vector2(width / 2, -height / 2), end: Vector2(width / 1.5, height / 2))); // Right funneled
    
    // Sloped floors guiding to flippers
    world.add(Wall(start: Vector2(-width / 1.5, height / 2), end: Vector2(-2.5, height / 2))); 
    world.add(Wall(start: Vector2(width / 1.5, height / 2), end: Vector2(2.5, height / 2))); 

    // Add obstacles: Bumpers
    world.add(Bumper(position: Vector2(-2, -5)));
    world.add(Bumper(position: Vector2(2, -5)));
    world.add(Bumper(position: Vector2(0, -2)));

    // Add Special Targets
    world.add(ScoreTarget(position: Vector2(-4, -8)));
    world.add(ScoreTarget(position: Vector2(4, -8)));

    // Flippers
    leftFlipper = Flipper(side: FlipperSide.left, position: Vector2(-2.5, height / 2));
    rightFlipper = Flipper(side: FlipperSide.right, position: Vector2(2.5, height / 2));
    world.add(leftFlipper);
    world.add(rightFlipper);

    // Initial ball
    ball = Ball(position: Vector2(0, -height / 2 + 2));
    world.add(ball);
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Game Over / Lose Life state detection when ball falls out
    // Since center is 0, bottom is height/2.
    if (ball.body.position.y > GameConstants.boardHeight / 2 + 1) {
      gameProvider.loseLife();
      if (gameProvider.lives > 0) {
        // Reset position securely
        ball.body.setTransform(Vector2(0, -GameConstants.boardHeight / 2 + 2), 0);
        ball.body.linearVelocity = Vector2.zero();
        ball.body.angularVelocity = 0.0;
      } else {
        pauseEngine();
      }
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (event.localPosition.x < size.x / 2) {
      leftFlipper.flip();
    } else {
      rightFlipper.flip();
    }
  }
  
  @override
  void onTapUp(TapUpEvent event) {
    if (event.localPosition.x < size.x / 2) {
      leftFlipper.relax();
    } else {
      rightFlipper.relax();
    }
  }
  
  @override
  void onTapCancel(TapCancelEvent event) {
    leftFlipper.relax();
    rightFlipper.relax();
  }
}
