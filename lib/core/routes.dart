import 'package:flutter/material.dart';
import '../views/terms_view.dart';
import '../views/login_view.dart';
import '../views/game_view.dart';
import '../views/ranking_view.dart';

/// Definição centralizada de rotas nomeadas.
///
/// Navegação do app segue: Terms → Login → Game → Ranking
class AppRoutes {
  AppRoutes._();

  static const String terms = '/terms';
  static const String login = '/login';
  static const String game = '/game';
  static const String ranking = '/ranking';

  static Map<String, WidgetBuilder> get routes => {
    terms: (_) => const TermsView(),
    login: (_) => const LoginView(),
    game: (_) => const GameView(),
    ranking: (_) => const RankingView(),
  };
}
