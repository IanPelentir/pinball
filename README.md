# 🚀 Space Pinball Flutter

Projeto acadêmico de um jogo Pinball de arcade construído nativamente usando Flutter, integrando físicas computacionais de colisão reais, integração com banco de dados remoto cloud, autenticação e aderência estrita a arquiteturas corporativas de desenvolvimento de software (*MVC* e *State Management*).

O aplicativo mescla elementos modernos de UX (Estilo Cyberpunk/Neon usando Canvas e Shader emulation embutidos em renderização Flutter) com requisitos de desenvolvimento ágil escalável, preparando o ecossistema para distribuição multi-plataforma e concorrência na nuvem por meio do Global Ranking (Firebase).

---

## 🛠️ Tecnologias e Dependências

- **Linguagem Principal**: Dart (tipagem forte, null-safety ativado)
- **Framework UI/Core**: Flutter (Deploy multi-plataforma)
- **Motor Gráfico e Física**: 
  - `flame` (Loop de Jogo baseado no Flutter)
  - `flame_forge2d` (Bindings em Dart para o famoso Motor Box2D escrito em C++)
- **Backend / Nuvem**: Firebase
  - `firebase_auth` (Controle e Autenticação de sessões)
  - `cloud_firestore` (Banco de Dados NoSQL em tempo real para Rankings Computados)
- **Gerenciamento de Estado Reativo**: `provider` (Arquitetura de inversão de controle baseada em Listeners O(1))
- **Persistência de Sessão Local**: `shared_preferences` (Controle contínuo do aceite da LGPD)

---

## 🏛️ Arquitetura do Software (MVC)

O projeto evita _"God Classes"_ centralizadas aplicando rigorosamente o rigor do paradigma **Model-View-Controller**, que reterá as lógicas intrínsecas isoladas por domínio em diretórios específicos (`lib/`):

*   **`models/`**: Classes _Data Class_, que representam as estruturas (ex: `ScoreModel.fromMap`). Encapsulam contratos JSON da rede para a UI.
*   **`providers/` / `controllers/`**: Desacoplam regras de negócio da interface. (`ScoreProvider`, `GameProvider`, `AuthProvider`). Respondem à comandos assíncronos de Login, validação dos Firebase Triggers e progressão algorítmica de Game Design do Pinball (morte, recomeço de partida, contagem matemática via *collision intercepts*).
*   **`views/`**: Exclusivamente instâncias declarativas da Interface (`LoginView`, `GameView`, `TermsView`, `RankingView`). Limitadas a escutar seus provedores (_Consumer_) e responder a inputs humanos sem acoplar complexidade lógica complexa.
*   **`game/` (Domain Especial de Física)**: Diretório contendo os `BodyComponent` e instâncias do `Forge2DGame`. Mantidos com design *Component-base* que herda interfaces modulares (Bumper, Wall, Flipper, Target).
*   **`services/`**: Camadas exclusíveis de API e Network HTTP. (`FirestoreService`). Isolam integrações puras das Views.
*   **`core/`**: Abordagens utilitárias independentes do estado (Rotas estáticas, Tokens de Design do Tema Neon, Constantes e Configurações paramétricas unificadas de Física).

---

## 🔐 Compliance e Proteção (LGPD)

Em respeito à legislação atual, o fluxo inicial de roteamento condicional intercepta todo usuário novo injetando o _Gateway_ `TermsView`. O software adota o princípio de _Data Minimization_: apenas coleta pontuações geradas ativamente pelos usuários e email sem cruzamento demográfico perigoso. Estes termos são persistidos localmente (`SharedPreferences`) para evitar perturbar UX reincidentes, bloqueando uso ilegal e não consentido.

---

## ⚙️ Instruções de Execução do Projeto

> **Aviso de Ambiente**: Devido à restrições de simulação, certifique-se de configurar um ambiente atrelado à uma conta Firebase ativa e configurada via CLI para que o Backend processe o Login corretamente.

### 1. Pré-Requisitos
* Instalar o `Flutter SDK` (versão 3.10+ recomendada).
* Instalar Ferramentas Nativas (Android Studio/Xcode).
* Ativar a `FlutterFire CLI`.

### 2. Configurando o Firebase (Novo Banco de dados)
Inicialize a plataforma pelo terminal para recriar as chaves locais exclusivas da build.
```bash
flutterfire configure
```
Acesse o Console Firebase, crie o projeto e ative:
1. **Authentication**: Provedor "E-mail/Senha".
2. **Cloud Firestore**: Crie uma coleção em modo teste. Coleção obrigatória requisitada será criada e manipulada dinamicamente: `scores`.

### 3. Execução

```bash
flutter pub get
flutter run
```

---

## 🎓 Objetivos Acadêmicos Atingidos
1. Estudo aprofundado na transição síncrono-assíncrona de inputs (Touch Delay -> Física Rígida Flame).
2. Compreensão completa de Ciclo de Vida do Flutter (`initState`, `didChangeDependencies`, `dispose`) operando em memória alta.
3. Demonstração de estabilidade arquitetural MVC corporativa sob _Animações Tickers/Tweens_ em conjunto com Game Motors e Web Sockets do Firebase. 
4. Implementação limpa focada primordialmente em tolerância a acidentes (Blocos generalizados e polidos de `try-catch`).
