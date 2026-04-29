import 'package:firebase_auth/firebase_auth.dart';

/// Serviço de autenticação Firebase.
///
/// Encapsula FirebaseAuth para desacoplar dependência direta.
/// Controllers e Providers usam este serviço, nunca FirebaseAuth direto.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Usuário atual (nullable).
  User? get currentUser => _auth.currentUser;

  /// Stream de mudanças de autenticação.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Login com email e senha.
  Future<User?> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  /// Cadastro com email e senha.
  Future<User?> signUp(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  /// Logout.
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
