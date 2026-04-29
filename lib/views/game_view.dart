import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flame/game.dart';
import '../models/score_model.dart';
import '../services/firestore_service.dart';
import '../providers/score_provider.dart';
import '../providers/game_provider.dart';
import '../providers/auth_provider.dart';
import '../game/pinball_game.dart';
import '../core/theme.dart';
import '../core/routes.dart';

/// Tela conectada do Jogo que encapsula motor Flame com Flutter UI overlays (HUD)
class GameView extends StatefulWidget {
  const GameView({super.key});

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> {
  PinballGame? _game;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_game == null) {
      final scoreProvider = Provider.of<ScoreProvider>(context, listen: false);
      final gameProvider = Provider.of<GameProvider>(context, listen: false);
      
      // Reseta state no Provider via MVC padrão.
      gameProvider.startGame();
      scoreProvider.resetScore();
      
      _game = PinballGame(
        scoreProvider: scoreProvider, 
        gameProvider: gameProvider
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Backplane Flame
          if (_game != null) GameWidget(game: _game!),
          
          // 2. HUD Overlay
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Consumer<ScoreProvider>(
                    builder: (context, score, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SCORE',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: SpaceTheme.neonCyan,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${score.currentScore}',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: SpaceTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Consumer<GameProvider>(
                    builder: (context, game, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'LIVES',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: SpaceTheme.neonPink,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${game.lives}',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: SpaceTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // 3. Game Over Dialog Lock Overlay
          Consumer<GameProvider>(
            builder: (context, game, _) {
              if (game.status == GameStatus.gameOver) {
                return Container(
                  color: SpaceTheme.background.withValues(alpha: 200/255),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'GAME OVER',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: SpaceTheme.error,
                          ),
                        ),
                        const SizedBox(height: 30),
                        ElevatedButton(
                          onPressed: () {
                            Provider.of<ScoreProvider>(context, listen: false).resetScore();
                            Navigator.pushReplacementNamed(context, '/game');
                          },
                          child: const Text('REINICIAR'),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: () async {
                            try {
                              final auth = Provider.of<AuthProvider>(context, listen: false);
                              final score = Provider.of<ScoreProvider>(context, listen: false);
                              final email = auth.user?.email ?? 'Unknown Player';
                              final playerName = email.split('@').first;
                              
                              final newScore = ScoreModel(
                                playerName: playerName,
                                points: score.currentScore,
                                timestamp: DateTime.now(),
                              );
                              
                              await FirestoreService().saveScore(newScore);
                              
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Placar salvo com sucesso!'), backgroundColor: SpaceTheme.neonCyan),
                                );
                                Navigator.pushReplacementNamed(context, AppRoutes.ranking);
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Erro ao salvar: $e'), backgroundColor: SpaceTheme.error),
                                );
                              }
                            }
                          },
                          child: const Text('SALVAR & VER RANKING'),
                        )
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}
