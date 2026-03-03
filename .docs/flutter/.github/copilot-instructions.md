# Copilot Instructions — Aplicativo Flutter

## Contexto do Projeto
Aplicativo multiplataforma (iOS, Android, Web) em Flutter/Dart, seguindo Clean Architecture por feature, Clean Code e SOLID.

## Stack
- Flutter 3.27+ | Dart 3.6+ (null safety, patterns, sealed classes)
- Riverpod 2+ (ou BLoC 8+) | GoRouter 14+ | Dio 5+
- freezed + json_serializable | Reactive Forms (ou flutter_form_builder)
- Drift 2+ (SQLite) | SharedPreferences + flutter_secure_storage
- flutter_test + mockito + integration_test | very_good_analysis (RuboCop-style linting)
- Firebase Crashlytics + Analytics | Fastlane ou Codemagic

## Arquitetura: Clean Architecture por Feature
- `lib/features/[feature]/domain/` → Entidades puras, use cases, interfaces de repository. ZERO dependências de framework.
- `lib/features/[feature]/data/` → Datasources (remote + local), models (@freezed), repository implementations.
- `lib/features/[feature]/presentation/` → Pages, Widgets, Providers/BLoCs (state management).
- `lib/core/` → Código compartilhado: theme, network (Dio), router, widgets reutilizáveis, errors.
- `lib/l10n/` → Internacionalização (arquivos .arb).

## Convenções de Código

### Geral
- Idioma do código: inglês
- Um widget por arquivo, nome do arquivo em snake_case = classe em PascalCase (`order_card.dart` → `OrderCard`)
- Null safety rigoroso — nunca usar `!` (bang operator) sem verificação prévia
- `final` para toda variável que não será reatribuída
- Sem magic numbers — usar constantes em `app_spacing.dart`, `app_colors.dart`
- Sem `print()` — usar `log()` de `dart:developer` ou logger configurado
- Sem `dynamic` — tipar tudo explicitamente

### Widgets / Componentes
- `const` constructors em todo widget possível (performance na rebuild tree)
- Máximo 80 linhas no método `build()` — extrair sub-widgets se necessário
- Sem lógica de negócio no `build()` — mover para providers/blocs/use cases
- Sempre tratar 4 estados em telas com dados: **loading** (shimmer/skeleton), **error**, **empty**, **success**
- `Key` em widgets dentro de listas (`ValueKey`, `ObjectKey`)

```dart
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
  });

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(order.number, style: context.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              OrderStatusChip(status: order.status),
              const SizedBox(height: AppSpacing.xs),
              Text(
                order.total.toCurrency(),
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### State Management (Riverpod)
```dart
// Provider — features/orders/presentation/providers/orders_provider.dart
@riverpod
Future<List<Order>> orders(OrdersRef ref) async {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.getAll();
}

// Uso na page
class OrdersPage extends ConsumerWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);

    return ordersAsync.when(
      loading: () => const OrdersShimmer(),
      error: (error, _) => ErrorView(
        message: error.toUserMessage(),
        onRetry: () => ref.invalidate(ordersProvider),
      ),
      data: (orders) => orders.isEmpty
          ? const EmptyState(message: 'Nenhum pedido encontrado')
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) => OrderCard(
                key: ValueKey(orders[index].id),
                order: orders[index],
                onTap: () => context.push('/orders/${orders[index].id}'),
              ),
            ),
    );
  }
}
```

### Models com freezed
```dart
@freezed
class OrderModel with _$OrderModel {
  const factory OrderModel({
    required String id,
    required String number,
    required OrderStatus status,
    required double total,
    required DateTime createdAt,
    required List<OrderItemModel> items,
  }) = _OrderModel;

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);
}
```

### Use Cases
```dart
class GetOrdersUseCase {
  const GetOrdersUseCase(this._repository);

  final OrderRepository _repository;

  Future<Either<Failure, List<Order>>> call({
    int page = 1,
    int perPage = 20,
  }) {
    return _repository.getAll(page: page, perPage: perPage);
  }
}
```

### Repository Pattern
```dart
// Domain — abstract (port)
abstract class OrderRepository {
  Future<Either<Failure, List<Order>>> getAll({int page, int perPage});
  Future<Either<Failure, Order>> getById(String id);
  Future<Either<Failure, Order>> create(CreateOrderDto dto);
}

// Data — implementation
class OrderRepositoryImpl implements OrderRepository {
  const OrderRepositoryImpl(this._remoteDataSource);

  final OrderRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<Order>>> getAll({
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final models = await _remoteDataSource.getOrders(page: page, perPage: perPage);
      return Right(models.map((m) => m.toEntity()).toList());
    } on DioException catch (e) {
      return Left(e.toFailure());
    }
  }
}
```

### Either Pattern para Erros
- Usar `dartz` ou `fpdart` para `Either<Failure, T>`
- Nunca lançar exceptions no fluxo normal de negócio
- `Failure` como sealed class para pattern matching exaustivo

```dart
sealed class Failure {
  const Failure(this.message);
  final String message;
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Erro de conexão']);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Erro no servidor']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Recurso não encontrado']);
}
```

### Performance
- `const` widgets sempre que possível
- `RepaintBoundary` em widgets pesados que atualizam frequentemente
- `ListView.builder` / `ListView.separated` para listas (nunca `Column` + `SingleChildScrollView` para listas longas)
- `cached_network_image` para imagens remotas
- `Isolate.run()` para computação pesada (parsing JSON grande, processamento de imagem)
- Lazy loading de features com deferred imports quando aplicável

### Navegação (GoRouter)
```dart
GoRouter(
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/orders',
          builder: (context, state) => const OrdersPage(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (context, state) => OrderDetailPage(
                id: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
```

### Testes
- Unit tests para use cases e repositories
- Widget tests para componentes isolados
- Integration tests com robot/page object pattern
- Mocks com `@GenerateNiceMocks` do mockito
- Nomenclatura: `test('should load orders when page opens', ...)`

### SOLID Aplicado
- **SRP**: Cada widget renderiza UMA coisa. Cada use case executa UMA operação. Cada provider gerencia UM estado.
- **OCP**: Widgets extensíveis via composição e parâmetros (`Widget children`, callbacks), não modificação.
- **LSP**: Widgets wrapper mantêm o contrato visual/funcional do widget original.
- **ISP**: Interfaces pequenas e coesas. Repository com métodos mínimos necessários.
- **DIP**: Dependências via abstração (abstract class como port). Use cases injetados nos providers, nunca instanciados diretamente.

### Internacionalização
- Toda string visível ao usuário em arquivos `.arb` — nunca hardcoded
- Acessar via `AppLocalizations.of(context)!.orderTitle`
- Suporte mínimo a pt-BR e en

## Não Fazer
- Não usar `!` (bang operator) sem null check prévio
- Não criar widgets com mais de 80 linhas no `build()`
- Não usar `dynamic` — tipar tudo explicitamente
- Não usar `print()` — usar logger configurado
- Não usar `Column` + `SingleChildScrollView` para listas longas (usar `ListView.builder`)
- Não armazenar tokens em SharedPreferences (usar `flutter_secure_storage`)
- Não ignorar loading/error/empty states nas telas com dados
- Não usar callbacks do model (como `afterSave`) para lógica de negócio — usar use cases
- Não usar `setState` para estado complexo — usar Riverpod/BLoC
- Não gerar código manualmente — usar `build_runner` para freezed, json_serializable, etc.
