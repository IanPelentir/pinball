import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme.dart';
import '../core/routes.dart';
import '../core/constants.dart';

/// Tela de Termos de Uso (LGPD).
/// Garante responsabilidade sobre dados coletados e avisa o usuário.
class TermsView extends StatefulWidget {
  const TermsView({super.key});

  @override
  State<TermsView> createState() => _TermsViewState();
}

class _TermsViewState extends State<TermsView> {
  bool _accepted = false;

  Future<void> _continue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.termsKey, true);
    if (!mounted) return;
    
    // Após aceite, vai para o Login, validando fluxo restrito.
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Termos de Privacidade (LGPD)'),
        automaticallyImplyLeading: false, // Bloqueia volta, forçando resposta
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: SpaceTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: SpaceTheme.neonCyan.withAlpha(100)),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    '''Bem-vindo ao Space Pinball!

Para garantir a melhor experiência e respeitar sua privacidade (em conformidade com a LGPD e regulamentações de dados), informamos que:

1. Dados Coletados: Coletamos seu e-mail (para autenticação única), a sua pontuação (score) dentro do jogo e a data de cada jogada (timestamps).

2. Objetivos da Coleta: Seus dados são utilizados exclusivamente para gerenciar sua conta, compor o Ranking Global visível a outros jogadores e gerar melhorias de jogabilidade. 

3. Garantia de Privacidade: Não vendemos seus dados para terceiros e não os compartilhamos com redes de anúncios externas. Seu e-mail não é exibido publicamente no ranking. Todo o armazenamento é feito de forma segura usando o Google Firebase.

4. Segurança e Exclusão: Você possui os diretos totais sobre os seus dados. Pode solicitar a remoção permanente da sua conta e de todo o seu histórico a qualquer momento.

Ao selecionar a opção "Li e aceito os termos" abaixo, você concorda explicitamente com a coleta dos dados mínimos para o funcionamento das funcionalidades de competição global.''',
                    style: textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Theme(
              // Remoção do default unselected widget color p/ dar destaque
              data: Theme.of(context).copyWith(
                unselectedWidgetColor: SpaceTheme.textSecondary,
              ),
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Li e aceito os termos de uso e privacidade',
                  style: textTheme.bodyLarge,
                ),
                value: _accepted,
                activeColor: SpaceTheme.neonCyan,
                checkColor: SpaceTheme.background,
                onChanged: (val) {
                  setState(() {
                    _accepted = val ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _accepted ? _continue : null,
              style: ElevatedButton.styleFrom(
                disabledBackgroundColor: SpaceTheme.surfaceLight,
                disabledForegroundColor: SpaceTheme.textSecondary,
              ),
              child: const Text('Continuar'),
            ),
          ],
        ),
      ),
    );
  }
}
