import 'package:flutter/material.dart';

/// Estados do jogo.
enum GameStatus { idle, playing, paused, gameOver }

/// Provider do estado do jogo.
///
/// Controla ciclo de vida: idle → playing → paused/gameOver.
/// Views consomem para mostrar overlays e controles.
class GameProvider extends ChangeNotifier {
  GameStatus _status = GameStatus.idle;
  int _lives = 3;
  bool _bonusActive = false;

  GameStatus get status => _status;
  int get lives => _lives;
  bool get bonusActive => _bonusActive;
  bool get isPlaying => _status == GameStatus.playing;

  /// Inicia nova partida.
  void startGame() {
    _status = GameStatus.playing;
    _lives = 3;
    _bonusActive = false;
    notifyListeners();
  }

  /// Pausa o jogo.
  void pauseGame() {
    if (_status == GameStatus.playing) {
      _status = GameStatus.paused;
      notifyListeners();
    }
  }

  /// Retoma o jogo.
  void resumeGame() {
    if (_status == GameStatus.paused) {
      _status = GameStatus.playing;
      notifyListeners();
    }
  }

  /// Perde uma vida. Se zerou → gameOver.
  void loseLife() {
    if (_lives > 0) {
      _lives--;
      if (_lives <= 0) {
        _status = GameStatus.gameOver;
      }
      notifyListeners();
    }
  }

  /// Ativa multiplicador de bônus.
  void activateBonus() {
    _bonusActive = true;
    notifyListeners();

    // Desativa após 10 segundos
    Future.delayed(const Duration(seconds: 10), () {
      _bonusActive = false;
      notifyListeners();
    });
  }

  /// Reseta para estado inicial.
  void reset() {
    _status = GameStatus.idle;
    _lives = 3;
    _bonusActive = false;
    notifyListeners();
  }
}
