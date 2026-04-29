import 'package:flutter/material.dart';
import '../models/score_model.dart';
import '../services/firestore_service.dart';
import '../core/theme.dart';
import '../core/routes.dart';

/// Tela de Ranking Global puxando dados do Firestore.
/// Usa animações de lista escalonadas por código.
class RankingView extends StatefulWidget {
  const RankingView({super.key});

  @override
  State<RankingView> createState() => _RankingViewState();
}

class _RankingViewState extends State<RankingView> {
  final FirestoreService _firestore = FirestoreService();
  late Future<List<ScoreModel>> _scoresFuture;

  @override
  void initState() {
    super.initState();
    _scoresFuture = _firestore.getTopScores();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RANKING GLOBAL'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.game),
        ),
      ),
      body: FutureBuilder<List<ScoreModel>>(
        future: _scoresFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: SpaceTheme.neonCyan));
          }
          
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar ranking.',
                style: TextStyle(color: SpaceTheme.error),
              ),
            );
          }
          
          final scores = snapshot.data ?? [];
          if (scores.isEmpty) {
            return const Center(
              child: Text(
                'Nenhum recorde ainda.',
                style: TextStyle(color: SpaceTheme.textSecondary),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: scores.length,
            itemBuilder: (context, index) {
              final score = scores[index];
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 300 + (index * 100).clamp(0, 500)),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(50 * (1 - value), 0),
                    child: Opacity(
                      opacity: value,
                      child: child,
                    ),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: index == 0 ? SpaceTheme.neonPink : SpaceTheme.surfaceLight,
                      child: Text(
                        '#${index + 1}',
                        style: TextStyle(
                          color: index == 0 ? SpaceTheme.background : SpaceTheme.neonCyan,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      score.playerName,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: SpaceTheme.textPrimary),
                    ),
                    trailing: Text(
                      '${score.points}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: SpaceTheme.neonCyan,
                        shadows: [
                          const Shadow(color: SpaceTheme.neonCyan, blurRadius: 4),
                        ]
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
