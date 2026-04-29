import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'core/theme.dart';
import 'core/routes.dart';
import 'providers/auth_provider.dart' as app_auth;
import 'providers/game_provider.dart';
import 'providers/score_provider.dart';
import 'views/terms_view.dart';
import 'views/login_view.dart';
import 'views/game_view.dart';

/// Entry point do Space Pinball.
///
/// Sequência de inicialização:
/// 1. WidgetsFlutterBinding (obrigatório antes de async)
/// 2. Firebase.initializeApp (com options geradas pelo FlutterFire)
/// 3. Orientação portrait + fullscreen
/// 4. MultiProvider + roteamento condicional
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const SpacePinballApp());
}

class SpacePinballApp extends StatelessWidget {
  const SpacePinballApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => app_auth.AuthProvider()),
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => ScoreProvider()),
      ],
      child: MaterialApp(
        title: 'Space Pinball',
        debugShowCheckedModeBanner: false,
        theme: SpaceTheme.darkTheme,
        routes: AppRoutes.routes,
        home: const _AppGate(),
      ),
    );
  }
}

/// Gate de navegação inicial.
///
/// Decide a tela inicial baseado em:
/// 1. Termos aceitos? (SharedPreferences)
/// 2. Usuário autenticado? (AuthProvider)
///
/// Fluxo: TermsView → LoginView → GameView
class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkTermsAccepted(),
      builder: (context, snapshot) {
        // Enquanto carrega, mostra splash simples
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: SpaceTheme.neonCyan,
              ),
            ),
          );
        }

        final termsAccepted = snapshot.data!;
        if (!termsAccepted) {
          return const TermsView();
        }

        // Termos aceitos → verifica auth
        return Consumer<app_auth.AuthProvider>(
          builder: (context, auth, _) {
            if (auth.status == app_auth.AuthStatus.initial ||
                auth.status == app_auth.AuthStatus.loading) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(
                    color: SpaceTheme.neonCyan,
                  ),
                ),
              );
            }

            if (auth.isAuthenticated) {
              return const GameView();
            }

            return const LoginView();
          },
        );
      },
    );
  }

  Future<bool> _checkTermsAccepted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('acceptedTerms') ?? false;
  }
}
