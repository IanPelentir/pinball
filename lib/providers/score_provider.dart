import 'package:flutter/material.dart';
import '../core/constants.dart';

/// Provider de pontuação.
///
/// Acumula pontos durante a partida, aplica multiplicador de bônus,
/// e mantém histórico do melhor score.
class ScoreProvider extends ChangeNotifier {
  int _currentScore = 0;
  int _highScore = 0;

  int get currentScore => _currentScore;
  int get highScore => _highScore;

  /// Adiciona pontos, com multiplicador se bônus ativo.
  void addPoints(int points, {bool bonusActive = false}) {
    final earned = bonusActive
        ? points * GameConstants.bonusMultiplier
        : points;
    _currentScore += earned;

    if (_currentScore > _highScore) {
      _highScore = _currentScore;
    }

    notifyListeners();
  }

  /// Pontos por colisão com parede.
  void onWallHit({bool bonusActive = false}) {
    addPoints(GameConstants.pointsWallHit, bonusActive: bonusActive);
  }

  /// Pontos por colisão com bumper.
  void onBumperHit({bool bonusActive = false}) {
    addPoints(GameConstants.pointsBumper, bonusActive: bonusActive);
  }

  /// Pontos por acertar target.
  void onTargetHit({bool bonusActive = false}) {
    addPoints(GameConstants.pointsTarget, bonusActive: bonusActive);
  }

  /// Reseta score para nova partida.
  void resetScore() {
    _currentScore = 0;
    notifyListeners();
  }
}
