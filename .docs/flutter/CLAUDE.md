# CLAUDE.md — Aplicativo Flutter

## Projeto
Aplicativo multiplataforma (iOS, Android, Web) em Flutter para [NOME DO PROJETO].

## Stack Tecnológica
- **Framework:** Flutter 3.27+ (Dart 3.6+)
- **Linguagem:** Dart 3.6+ (null safety, patterns, sealed classes)
- **Gerenciamento de Estado:** Riverpod 2+ (com code generation) ou BLoC 8+
- **Navegação:** GoRouter 14+ (declarative routing, deep linking)
- **HTTP Client:** Dio 5+ com interceptors
- **Injeção de Dependência:** Riverpod (se Riverpod) ou GetIt + Injectable (se BLoC)
- **Banco Local:** Drift 2+ (SQLite) ou Isar 4+
- **Key-Value Storage:** SharedPreferences (dados não sensíveis) + flutter_secure_storage (tokens/secrets)
- **Serialização:** freezed + json_serializable (code generation)
- **Validação de Formulários:** Reactive Forms ou flutter_form_builder
- **Testes:** flutter_test + mockito + integration_test
- **Linting:** flutter_lints (very_good_analysis) + custom analysis_options.yaml
- **CI/CD:** GitHub Actions + Fastlane (ou Codemagic)
- **Internacionalização:** flutter_localizations + intl + arb files
- **Observabilidade:** Firebase Crashlytics + Firebase Analytics (ou Sentry)

## Estrutura do Projeto (Feature-first com Clean Architecture)
```
lib/
├── main.dart                            # Entry point, ProviderScope / BlocProviders
├── app.dart                             # MaterialApp.router (tema, rotas, localizações)
├── core/                                # Código compartilhado cross-feature
│   ├── config/
│   │   ├── env.dart                     # Variáveis de ambiente (--dart-define)
│   │   └── app_config.dart              # Configurações globais
│   ├── network/
│   │   ├── dio_client.dart              # Instância Dio configurada (base URL, interceptors)
│   │   ├── api_interceptor.dart         # Auth token, refresh, logging
│   │   └── api_exceptions.dart          # Exceções de rede tipadas
│   ├── router/
│   │   ├── app_router.dart              # GoRouter config (routes, guards)
│   │   ├── route_names.dart             # Constantes de nomes de rotas
│   │   └── auth_guard.dart              # Redirect guard para autenticação
│   ├── theme/
│   │   ├── app_theme.dart               # ThemeData (light + dark)
│   │   ├── app_colors.dart              # Paleta de cores (ColorScheme)
│   │   ├── app_typography.dart          # TextTheme customizado
│   │   └── app_spacing.dart             # Constantes de espaçamento
│   ├── utils/
│   │   ├── extensions/                  # Extension methods (String, DateTime, BuildContext)
│   │   │   ├── string_extensions.dart
│   │   │   ├── context_extensions.dart
│   │   │   └── date_extensions.dart
│   │   ├── formatters.dart              # Formatação de moeda, data, CPF, etc.
│   │   ├── validators.dart              # Funções de validação reutilizáveis
│   │   └── constants.dart
│   ├── widgets/                         # Widgets reutilizáveis globais
│   │   ├── app_button.dart
│   │   ├── app_text_field.dart
│   │   ├── app_card.dart
│   │   ├── loading_indicator.dart
│   │   ├── error_view.dart
│   │   ├── empty_state.dart
│   │   └── shimmer_loading.dart         # Skeleton screens
│   └── errors/
│       ├── failure.dart                 # Classe Failure (Either pattern)
│       └── exceptions.dart              # Exceções customizadas de domínio
├── features/                            # Feature modules (cada feature isolada)
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── auth_remote_datasource.dart
│   │   │   │   └── auth_local_datasource.dart
│   │   │   ├── models/
│   │   │   │   ├── user_model.dart      # @freezed model (JSON serializable)
│   │   │   │   └── token_model.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user.dart            # Entidade pura (sem dependências externas)
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart # Abstract class (port)
│   │   │   └── usecases/
│   │   │       ├── login_usecase.dart
│   │   │       ├── register_usecase.dart
│   │   │       └── logout_usecase.dart
│   │   └── presentation/
│   │       ├── providers/               # Riverpod providers (ou blocs/)
│   │       │   ├── auth_provider.dart
│   │       │   └── auth_state.dart
│   │       ├── pages/
│   │       │   ├── login_page.dart
│   │       │   ├── register_page.dart
│   │       │   └── forgot_password_page.dart
│   │       └── widgets/
│   │           ├── login_form.dart
│   │           └── social_login_button.dart
│   ├── home/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── orders/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── order_remote_datasource.dart
│   │   │   ├── models/
│   │   │   │   ├── order_model.dart
│   │   │   │   └── order_model.g.dart   # Gerado pelo build_runner
│   │   │   └── repositories/
│   │   │       └── order_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── order.dart
│   │   │   │   └── order_item.dart
│   │   │   ├── repositories/
│   │   │   │   └── order_repository.dart
│   │   │   └── usecases/
│   │   │       ├── get_orders_usecase.dart
│   │   │       ├── get_order_detail_usecase.dart
│   │   │       └── create_order_usecase.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── pages/
│   │       │   ├── orders_page.dart
│   │       │   └── order_detail_page.dart
│   │       └── widgets/
│   │           ├── order_card.dart
│   │           └── order_status_chip.dart
│   └── profile/
│       ├── data/
│       ├── domain/
│       └── presentation/
├── l10n/                                # Internacionalização
│   ├── app_en.arb                       # Strings em inglês
│   └── app_pt.arb                       # Strings em português
test/
├── core/
│   └── network/
│       └── dio_client_test.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl_test.dart
│   │   ├── domain/
│   │   │   └── usecases/
│   │   │       └── login_usecase_test.dart
│   │   └── presentation/
│   │       └── providers/
│   │           └── auth_provider_test.dart
│   └── orders/
├── helpers/                             # Test helpers e mocks
│   ├── test_helpers.dart
│   └── mocks.dart                       # @GenerateNiceMocks
├── widget_test.dart
integration_test/
├── app_test.dart
└── robots/                              # Page Object / Robot pattern
    ├── login_robot.dart
    └── orders_robot.dart
pubspec.yaml
analysis_options.yaml
build.yaml                               # build_runner config
l10n.yaml                                # Configuração de localização
```

## Arquitetura
- **Clean Architecture** por feature: cada `feature/` contém `data/`, `domain/`, `presentation/`
- **Domain** é o núcleo — entidades e use cases puros, sem dependências de framework
- **Data** implementa repositories e datasources (remoto + local)
- **Presentation** contém Pages, Widgets e State Management (Providers/BLoCs)
- **Either pattern** (`dartz` ou `fpdart`) para tratamento de erros sem exceptions no fluxo de negócio
- **Use Cases** como classes callable (`call()`) — cada uma faz uma única operação

## Princípios Obrigatórios

### Clean Code
- Widgets com no máximo 80 linhas de `build()`; extrair sub-widgets se necessário
- Um widget por arquivo, nomeado igual ao arquivo (`order_card.dart` → `OrderCard`)
- Nomes descritivos em inglês: `OrderStatusChip`, não `Chip2`
- Sem lógica de negócio no `build()` — extrair para providers/blocs/use cases
- Sem magic numbers — usar constantes em `app_spacing.dart`, `app_colors.dart`
- Sem código morto, imports não usados ou widgets sem referência

### SOLID Aplicado a Flutter
- **S** (SRP): Cada widget renderiza UMA coisa. Cada use case executa UMA operação. Cada provider gerencia UM estado
- **O** (OCP): Widgets extensíveis via composição e parâmetros, não por modificação. Usar `Widget children` e callbacks
- **L** (LSP): Widgets wrapper devem manter o contrato visual/funcional do widget original
- **I** (ISP): Interfaces pequenas e coesas. Repository abstrato com métodos mínimos necessários
- **D** (DIP): Dependências sempre via abstração (abstract class como port). Use cases injetados nos providers, nunca instanciados diretamente

### Padrões de Código Dart/Flutter
- **Null safety** rigoroso — nunca usar `!` (bang operator) sem verificação prévia
- **Immutability:** usar `final` para variáveis, `@freezed` para models e states
- **Pattern matching** e sealed classes para estados (Dart 3+)
- **Extension methods** para funcionalidades auxiliares em tipos existentes
- **const constructors** em todo widget possível (performance na rebuild tree)
- **Keys** em widgets dentro de listas (`ValueKey`, `ObjectKey`)
- **Typedef** para callbacks complexos
- Usar `switch` expressions (Dart 3) e exhaustive pattern matching com sealed classes
- `BuildContext` extensions para acessar `Theme.of(context)`, `MediaQuery`, etc.
- **Code generation** via `build_runner` para models, providers, injeção de dependência

### Performance
- `const` widgets sempre que possível
- `RepaintBoundary` em widgets pesados que atualizam frequentemente
- `ListView.builder` / `ListView.separated` para listas (nunca `Column` com `SingleChildScrollView` para listas longas)
- Imagens cacheadas com `cached_network_image`
- Lazy loading de features com deferred imports quando aplicável
- `Isolate.run()` para computação pesada (parsing JSON grande, processamento de imagem)

## Comandos
```bash
# Desenvolvimento
flutter run                              # Rodar no device/emulador conectado
flutter run -d chrome                    # Rodar na web
flutter run --dart-define=ENV=dev         # Com variável de ambiente

# Code Generation
dart run build_runner build --delete-conflicting-outputs  # Gerar código (freezed, json, etc.)
dart run build_runner watch --delete-conflicting-outputs  # Watch mode

# Testes
flutter test                             # Todos os testes
flutter test test/features/auth/         # Testes de uma feature
flutter test --coverage                  # Coverage
genhtml coverage/lcov.info -o coverage/html  # Relatório HTML de coverage

# Integration Tests
flutter test integration_test/app_test.dart

# Lint e Formatação
dart format .                            # Formatar código
dart fix --apply                         # Aplicar fixes automáticos
flutter analyze                          # Análise estática

# Localização
flutter gen-l10n                         # Gerar arquivos de localização

# Build
flutter build apk --release             # Android APK
flutter build appbundle --release        # Android App Bundle (Play Store)
flutter build ios --release              # iOS
flutter build web --release              # Web

# Dependências
flutter pub get                          # Instalar dependências
flutter pub upgrade                      # Atualizar dependências
flutter pub outdated                     # Verificar pacotes desatualizados
flutter doctor                           # Verificar ambiente
```

## Regras para Geração de Código
1. Todo widget DEVE usar `const` constructor quando possível
2. Toda tela DEVE tratar 4 estados: loading (shimmer/skeleton), error, empty, success
3. Todo model de dados DEVE usar `@freezed` com `fromJson`/`toJson`
4. Todo repository DEVE ter uma abstract class (port) em `domain/` e implementação em `data/`
5. Todo use case DEVE ser uma classe com método `call()` e receber o repository via construtor
6. Toda chamada de rede DEVE retornar `Either<Failure, T>` (nunca lançar exceptions no fluxo normal)
7. Todo formulário DEVE ter validação com feedback visual inline
8. Toda string visível ao usuário DEVE estar nos arquivos `.arb` (internacionalização)
9. Toda listagem DEVE usar `ListView.builder` ou `SliverList` com paginação
10. Tokens e dados sensíveis DEVEM ser armazenados com `flutter_secure_storage` (nunca SharedPreferences)
