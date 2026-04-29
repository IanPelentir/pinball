/// Constantes globais do jogo Space Pinball.
///
/// Centraliza valores de física, pontuação e configuração
/// para facilitar ajustes de game design sem alterar lógica.
library;

class GameConstants {
  GameConstants._();

  // --- Física ---
  static const double gravity = 15.0;
  static const double ballRadius = 0.3;
  static const double ballDensity = 1.0;
  static const double ballRestitution = 0.4;
  static const double ballFriction = 0.1;

  // --- Flippers ---
  static const double flipperLength = 3.0;
  static const double flipperWidth = 0.5;
  static const double flipperSpeed = 20.0;
  static const double flipperMaxAngle = 0.5;

  // --- Bumpers ---
  static const double bumperRadius = 0.7;
  static const double bumperRestitution = 1.5;

  // --- Pontuação ---
  static const int pointsWallHit = 10;
  static const int pointsBumper = 50;
  static const int pointsTarget = 100;
  static const int bonusMultiplier = 2;

  // --- Bônus (palavras-chave no Firestore) ---
  static const List<String> bonusKeywords = ['space', 'galaxy'];

  // --- Plunger ---
  static const double plungerMaxForce = 50.0;

  // --- Tabuleiro ---
  static const double boardWidth = 10.0;
  static const double boardHeight = 18.0;
}

class AppConstants {
  AppConstants._();

  static const String appName = 'Space Pinball';
  static const String termsKey = 'acceptedTerms';

  // --- Firestore Collections ---
  static const String scoresCollection = 'scores';
  static const String usersCollection = 'users';
  static const String eventsCollection = 'events';

  // --- Limites ---
  static const int maxTopScores = 20;
}
