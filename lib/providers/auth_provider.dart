import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

/// Estados de autenticação do app.
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

/// Provider de autenticação.
///
/// Gerencia o ciclo de vida do usuário: login, cadastro, logout.
/// Views consomem este provider para reagir a mudanças de auth.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.initial;
  User? _user;
  String _errorMessage = '';

  AuthStatus get status => _status;
  User? get user => _user;
  String get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  AuthProvider() {
    _init();
  }

  /// Escuta mudanças de autenticação do Firebase.
  void _init() {
    _authService.authStateChanges.listen((User? user) {
      _user = user;
      if (user != null) {
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
      notifyListeners();
    });
  }

  /// Login com email e senha.
  Future<bool> signIn(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _user = await _authService.signIn(email, password);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Erro inesperado. Tente novamente.';
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  /// Cadastro com email e senha.
  Future<bool> signUp(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _user = await _authService.signUp(email, password);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Erro inesperado. Tente novamente.';
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  /// Logout.
  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Mapeia códigos de erro do Firebase para mensagens amigáveis em PT-BR.
  String _mapAuthError(String code) {
    return switch (code) {
      'user-not-found' => 'Usuário não encontrado.',
      'wrong-password' => 'Senha incorreta.',
      'email-already-in-use' => 'Este email já está cadastrado.',
      'weak-password' => 'Senha muito fraca. Use ao menos 6 caracteres.',
      'invalid-email' => 'Email inválido.',
      'too-many-requests' => 'Muitas tentativas. Tente mais tarde.',
      _ => 'Erro de autenticação ($code).',
    };
  }
}
