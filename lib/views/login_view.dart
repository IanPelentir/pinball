import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../core/routes.dart';
import '../providers/auth_provider.dart';

/// Tela de Login/Cadastro com animações via código.
/// Gerencia autenticação Firebase, tratamento de erros e redirecionamento.
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  late AnimationController _animController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
       vsync: this,
       duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _glowAnimation = Tween<double>(begin: 2.0, end: 12.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(bool isLogin) async {
    if (_formKey.currentState?.validate() ?? false) {
       final auth = Provider.of<AuthProvider>(context, listen: false);
       try {
         if (isLogin) {
           await auth.signIn(_emailController.text.trim(), _passwordController.text.trim());
         } else {
           await auth.signUp(_emailController.text.trim(), _passwordController.text.trim());
         }
         if (mounted) {
            Navigator.pushReplacementNamed(context, AppRoutes.game);
         }
       } catch (e) {
         if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Falha: ${e.toString().replaceAll('Exception: ', '')}'),
                backgroundColor: SpaceTheme.error,
              ),
            );
         }
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _glowAnimation,
                  builder: (context, child) {
                    return Text(
                      'SPACE\nPINBALL',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: SpaceTheme.neonCyan,
                        shadows: [
                          Shadow(
                            color: SpaceTheme.neonCyan,
                            blurRadius: _glowAnimation.value,
                          ),
                        ]
                      ),
                      textAlign: TextAlign.center,
                    );
                  }
                ),
                const SizedBox(height: 60),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    prefixIcon: Icon(Icons.email_outlined, color: SpaceTheme.neonCyan),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: SpaceTheme.textPrimary),
                  validator: (val) => (val == null || val.isEmpty || !val.contains('@')) ? 'E-mail inválido' : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Senha',
                    prefixIcon: Icon(Icons.lock_outline, color: SpaceTheme.neonPink),
                  ),
                  obscureText: true,
                  style: const TextStyle(color: SpaceTheme.textPrimary),
                  validator: (val) => (val == null || val.length < 6) ? 'Mínimo 6 caracteres' : null,
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _submit(true),
                    child: const Text('ENTRAR'),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _submit(false),
                    child: const Text('CADASTRAR'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
