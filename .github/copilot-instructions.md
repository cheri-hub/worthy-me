# Copilot Instructions — Worthy Me (Full-Stack)

## Produto: Worthy Me
Aplicativo de **descompressão cognitiva e ancoragem pessoal**. Não é um gestor de produtividade — é um espaço seguro de baixíssimo atrito, fundamentado em psicanálise (Freud/Lacan) e neurociência (Efeito Zeigarnik). O sistema funciona de forma **passiva por padrão**, atuando como espelho das intenções do usuário e "bloco mágico" para aliviar a sobrecarga da memória de trabalho.

### Conceitos de Domínio
- **Pílula Diária:** Citação filosófica/psicanalítica rotativa exibida na tela inicial. Apenas contemplação.
- **Âncoras da Semana:** 3–5 cartões suaves de prioridades. **Sem checkboxes.** Não podem ser riscadas. Toque revela detalhes.
- **Termômetro da Psique:** Check-in emocional de 1 toque com 3 estados:
  - 🌪️ **O Impulso (Id):** Ansiedade, fuga
  - ⚓ **O Centro (Ego):** Equilíbrio, presença
  - ⚖️ **O Juiz (Superego):** Culpa, auto-cobrança
  - O clique não abre formulário — vira uma carta com micro-ação de contorno e salva registro silenciosamente.
- **Bloco Mágico:** FAB → Bottom Sheet com campo de texto livre. Sem títulos, datas, categorias. Botão "Descarregar" salva com ID + timestamp e exibe: *"Guardado. Sua mente pode descansar."*
- **Inconsciente / Baú:** Lista com todas as notas do Bloco Mágico. Drag-and-drop para transformar em Âncora.
- **Filtro do Desejo:** Ao promover nota para Âncora, exige validação: *"Isso atende a um desejo seu ou a uma expectativa do Outro?"* (Meu Desejo / Expectativa Externa).

### Entidades Principais
- `MagicBlockNote`: id, text, created_at
- `WeekAnchor`: id, text, desire_origin (internal/external), promoted_at
- `PsycheRecord`: id, psyche_state (id/ego/superego), recorded_at

### Filosofia de Design
- **Zero atrito** — mínimo de cliques/inputs para qualquer ação
- **Sem culpa** — nada de checkboxes, streaks, ou métricas de produtividade
- **Passivo por padrão** — o app não cobra, não notifica, não julga
- **Estética:** Interface minimalista, paleta de cores neutras e calmas, tipografia legível, espaços em branco generosos

---

## Arquitetura Geral
- **Front-end:** Flutter (multiplataforma: iOS, Android, Web)
- **Back-end:** Ruby on Rails (API mode)
- **Princípios:** Clean Architecture, Clean Code, SOLID, Design Patterns

---

## Flutter (Front-end)

### Stack
- Flutter 3.27+ | Dart 3.6+ (null safety, patterns, sealed classes)
- Riverpod 2+ (code generation) | GoRouter 14+ | Dio 5+
- freezed + json_serializable | Reactive Forms
- Drift 2+ (SQLite) | SharedPreferences + flutter_secure_storage
- flutter_test + mockito + integration_test | very_good_analysis
- Firebase Crashlytics + Analytics | Fastlane ou Codemagic

### Arquitetura: Clean Architecture por Feature
```
lib/
├── main.dart
├── app.dart
├── core/                                # Código compartilhado
│   ├── config/                          # env.dart, app_config.dart
│   ├── network/                         # Dio client, interceptors, exceptions
│   ├── router/                          # GoRouter, route names, guards
│   ├── theme/                           # app_theme, app_colors, app_typography, app_spacing
│   ├── utils/                           # Extensions, formatters, validators, constants
│   ├── widgets/                         # Widgets reutilizáveis globais
│   └── errors/                          # Failure (Either pattern), exceptions
├── features/
│   └── [feature]/
│       ├── domain/                      # Entidades puras, use cases, interfaces de repository
│       ├── data/                        # Datasources, models (@freezed), repository implementations
│       └── presentation/               # Pages, Widgets, Providers/BLoCs
└── l10n/                                # Arquivos .arb (pt-BR, en)
```

### Convenções Dart/Flutter

#### Geral
- Idioma do código: **inglês**
- Um widget por arquivo, snake_case = PascalCase (`order_card.dart` → `OrderCard`)
- Null safety rigoroso — nunca usar `!` sem verificação prévia
- `final` para toda variável não reatribuída
- Sem magic numbers — usar constantes em `app_spacing.dart`, `app_colors.dart`
- Sem `print()` — usar `log()` de `dart:developer` ou logger configurado
- Sem `dynamic` — tipar tudo explicitamente
- `const` constructors em todo widget possível

#### Widgets / Componentes
- Máximo 80 linhas no `build()` — extrair sub-widgets
- Sem lógica de negócio no `build()` — mover para providers/blocs/use cases
- Sempre tratar 4 estados: **loading** (shimmer/skeleton), **error**, **empty**, **success**
- `Key` em widgets dentro de listas (`ValueKey`, `ObjectKey`)

```dart
class AnchorCard extends StatelessWidget {
  const AnchorCard({
    super.key,
    required this.anchor,
    required this.onTap,
  });

  final WeekAnchor anchor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(anchor.text, style: context.textTheme.titleMedium),
        ),
      ),
    );
  }
}
```

#### State Management (Riverpod)
```dart
@riverpod
Future<List<WeekAnchor>> weekAnchors(WeekAnchorsRef ref) async {
  final repository = ref.watch(anchorRepositoryProvider);
  return repository.getAll();
}

// Uso na page
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final anchorsAsync = ref.watch(weekAnchorsProvider);

    return anchorsAsync.when(
      loading: () => const AnchorsShimmer(),
      error: (error, _) => ErrorView(
        message: error.toUserMessage(),
        onRetry: () => ref.invalidate(weekAnchorsProvider),
      ),
      data: (anchors) => anchors.isEmpty
          ? const EmptyState(message: 'Nenhuma âncora definida')
          : ListView.builder(
              itemCount: anchors.length,
              itemBuilder: (context, index) => AnchorCard(
                key: ValueKey(anchors[index].id),
                anchor: anchors[index],
                onTap: () => context.push('/anchors/${anchors[index].id}'),
              ),
            ),
    );
  }
}
```

#### Models (freezed)
```dart
@freezed
class MagicBlockNoteModel with _$MagicBlockNoteModel {
  const factory MagicBlockNoteModel({
    required String id,
    required String text,
    required DateTime createdAt,
  }) = _MagicBlockNoteModel;

  factory MagicBlockNoteModel.fromJson(Map<String, dynamic> json) =>
      _$MagicBlockNoteModelFromJson(json);
}
```

#### Use Cases
```dart
class GetWeekAnchorsUseCase {
  const GetWeekAnchorsUseCase(this._repository);

  final AnchorRepository _repository;

  Future<Either<Failure, List<WeekAnchor>>> call() {
    return _repository.getAll();
  }
}
```

#### Repository Pattern
```dart
// Domain — abstract (port)
abstract class AnchorRepository {
  Future<Either<Failure, List<WeekAnchor>>> getAll();
  Future<Either<Failure, WeekAnchor>> promoteNote(String noteId, DesireOrigin origin);
}

// Data — implementation
class AnchorRepositoryImpl implements AnchorRepository {
  const AnchorRepositoryImpl(this._remoteDataSource);

  final AnchorRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<WeekAnchor>>> getAll() async {
    try {
      final models = await _remoteDataSource.getAnchors();
      return Right(models.map((m) => m.toEntity()).toList());
    } on DioException catch (e) {
      return Left(e.toFailure());
    }
  }
}
```

#### Either Pattern para Erros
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

#### Performance
- `const` widgets sempre que possível
- `RepaintBoundary` em widgets pesados
- `ListView.builder` / `ListView.separated` para listas (nunca `Column` + `SingleChildScrollView`)
- `cached_network_image` para imagens remotas
- `Isolate.run()` para computação pesada

#### Navegação (GoRouter)
```dart
GoRouter(
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: '/unconscious',
          builder: (context, state) => const UnconsciousPage(),
        ),
      ],
    ),
  ],
);
```

#### Testes
- Unit tests para use cases e repositories
- Widget tests para componentes isolados
- Integration tests com robot/page object pattern
- Mocks com `@GenerateNiceMocks` do mockito
- Nomenclatura: `test('should load anchors when page opens', ...)`

#### Internacionalização
- Toda string visível ao usuário em arquivos `.arb` — nunca hardcoded
- Suporte mínimo a pt-BR e en

#### Não Fazer (Flutter)
- Não usar `!` sem null check prévio
- Não criar widgets com mais de 80 linhas no `build()`
- Não usar `dynamic` — tipar tudo
- Não usar `print()` — usar logger
- Não usar `Column` + `SingleChildScrollView` para listas longas
- Não armazenar tokens em SharedPreferences (usar `flutter_secure_storage`)
- Não ignorar loading/error/empty states
- Não usar `setState` para estado complexo — usar Riverpod
- Não gerar código manualmente — usar `build_runner`

---

## Ruby on Rails (Back-end API)

### Stack
- Ruby 3.3+ | Rails 8.0+ (API mode) | ActiveRecord | PostgreSQL 16+
- Redis 7+ | Solid Queue | Devise + devise-jwt | Pundit 2+
- Alba (serialização) | Pagy (paginação)
- RSpec 3+ | FactoryBot + Faker + Shoulda Matchers + SimpleCov
- RuboCop + rubocop-rails + rubocop-rspec + rubocop-performance
- Docker + Docker Compose | GitHub Actions

### Arquitetura: Rails API com Service Objects
```
app/
├── controllers/api/v1/                  # Controllers thin
├── services/                            # Service Objects (lógica de negócio)
├── models/                              # ActiveRecord (validações, associations, scopes)
├── queries/                             # Query Objects (consultas complexas)
├── serializers/                         # Alba serializers (JSON responses)
├── policies/                            # Pundit policies (autorização)
├── jobs/                                # Background jobs (Solid Queue)
├── errors/                              # Exceções customizadas de domínio
└── validators/                          # Custom validators
```

### Convenções Ruby/Rails

#### Geral
- Idioma do código: **inglês**
- `# frozen_string_literal: true` em **todo** arquivo Ruby
- Métodos com no máximo 15 linhas — extrair métodos privados
- Nomes descritivos: `calculate_total_with_discount`, não `calc`
- Sem magic numbers — usar constantes com `freeze`, enums ou config
- Guard clauses em vez de if/else profundo (`return unless`, `raise unless`)
- Memoization com `||=` para computações caras
- `Time.current` em vez de `Time.now`
- `&.` (safe navigation) em vez de `try`

#### Controllers
- Controller é thin: recebe request, chama service, responde
- Nenhuma lógica de negócio no controller
- Strong Parameters em todo action com input
- Respostas padronizadas com serializer + status code correto

```ruby
# frozen_string_literal: true

module Api
  module V1
    class MagicBlockNotesController < BaseController
      before_action :authenticate_user!

      def index
        notes = MagicBlockNotes::ListQuery.new(current_user, filter_params).call
        pagy, records = pagy(notes)

        render json: MagicBlockNoteSerializer.new(records).serialize,
               meta: pagy_metadata(pagy),
               status: :ok
      end

      def create
        result = MagicBlockNotes::CreateNoteService.new(current_user, note_params).call

        if result.success?
          render json: MagicBlockNoteSerializer.new(result.data).serialize,
                 status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      private

      def note_params
        params.require(:note).permit(:text)
      end

      def filter_params
        params.permit(:sort_by, :sort_dir)
      end
    end
  end
end
```

#### Service Objects
- Uma classe, uma operação de negócio
- Retorna `Result` object (nunca exceptions para fluxo normal)
- Método público `call` como ponto de entrada

```ruby
# frozen_string_literal: true

module WeekAnchors
  class PromoteNoteService < ApplicationService
    def initialize(user, note_id, params)
      @user = user
      @note_id = note_id
      @params = params
    end

    def call
      note = @user.magic_block_notes.find(@note_id)

      anchor = @user.week_anchors.build(
        text: note.text,
        desire_origin: @params[:desire_origin],
        promoted_at: Time.current
      )

      if anchor.save
        success(anchor)
      else
        failure(anchor.errors.full_messages)
      end
    rescue ActiveRecord::RecordNotFound
      failure(['Nota não encontrada'])
    end

    private

    attr_reader :user, :note_id, :params
  end
end
```

#### Result Pattern
```ruby
# frozen_string_literal: true

class ApplicationService
  protected

  def success(data = nil)
    Result.new(success: true, data: data, errors: [])
  end

  def failure(errors)
    errors = Array.wrap(errors)
    Result.new(success: false, data: nil, errors: errors)
  end

  Result = Struct.new(:success, :data, :errors, keyword_init: true) do
    def success? = success
    def failure? = !success
  end
end
```

#### Models
```ruby
# frozen_string_literal: true

class WeekAnchor < ApplicationRecord
  belongs_to :user

  enum :desire_origin, { internal: 0, external: 1 }

  validates :text, presence: true
  validates :desire_origin, presence: true
  validates :promoted_at, presence: true

  scope :current_week, -> { where(promoted_at: Time.current.beginning_of_week..) }
  scope :recent, -> { order(promoted_at: :desc) }
end
```

#### Query Objects
```ruby
# frozen_string_literal: true

module MagicBlockNotes
  class ListQuery
    def initialize(user, params = {})
      @user = user
      @params = params
    end

    def call
      scope = @user.magic_block_notes
      scope = apply_sorting(scope)
      scope
    end

    private

    def apply_sorting(scope)
      column = @params.fetch(:sort_by, 'created_at')
      direction = @params.fetch(:sort_dir, 'desc')

      return scope.order(created_at: :desc) unless valid_sort_column?(column)

      scope.order(column => direction)
    end

    def valid_sort_column?(column)
      MagicBlockNote.column_names.include?(column.to_s)
    end
  end
end
```

#### Serializers (Alba)
```ruby
# frozen_string_literal: true

class WeekAnchorSerializer
  include Alba::Resource

  attributes :id, :text, :desire_origin, :promoted_at
end

class MagicBlockNoteSerializer
  include Alba::Resource

  attributes :id, :text, :created_at
end

class PsycheRecordSerializer
  include Alba::Resource

  attributes :id, :psyche_state, :recorded_at
end
```

#### Testes (RSpec)
- Request specs para integração de API
- Unit specs para models, services, queries, policies
- FactoryBot para criação de objetos
- Shared examples para comportamentos repetidos

```ruby
# frozen_string_literal: true

RSpec.describe WeekAnchors::PromoteNoteService do
  subject(:service) { described_class.new(user, note.id, params) }

  let(:user) { create(:user) }
  let(:note) { create(:magic_block_note, user: user, text: 'Meditar pela manhã') }
  let(:params) { { desire_origin: 'internal' } }

  describe '#call' do
    context 'with valid params' do
      it 'promotes note to week anchor' do
        result = service.call

        expect(result).to be_success
        expect(result.data).to be_a(WeekAnchor)
        expect(result.data.text).to eq('Meditar pela manhã')
        expect(result.data.desire_origin).to eq('internal')
      end
    end

    context 'when note does not exist' do
      subject(:service) { described_class.new(user, 'nonexistent', params) }

      it 'returns failure' do
        result = service.call

        expect(result).to be_failure
        expect(result.errors).to include('Nota não encontrada')
      end
    end
  end
end
```

#### Segurança
- Strong Parameters — nunca `params.permit!`
- Pundit policies para autorização em todos os endpoints
- Rate limiting nos endpoints de autenticação
- N+1 prevenido com `includes`, `preload`, `eager_load`
- SQL injection prevenida — nunca interpolar strings em queries
- CORS configurado restritivamente por ambiente
- Secrets via `Rails.application.credentials` ou ENV vars

#### Não Fazer (Rails)
- Não colocar lógica de negócio nos controllers
- Não usar callbacks para side effects complexos — usar services
- Não usar `all.each` — usar `find_each`
- Não usar `DateTime` — usar `Time.current`
- Não interpolar strings em queries SQL
- Não usar `params.permit!`
- Não retornar models com `.to_json` — usar serializers
- Não criar migrations destrutivas sem reversão
- Não hardcodar secrets
- Não omitir `# frozen_string_literal: true`

---

## SOLID (Ambas as Stacks)
- **SRP:** Cada classe/widget/service tem uma única responsabilidade
- **OCP:** Extensível via composição/concerns, não por modificação direta
- **LSP:** Subclasses e implementações respeitam contratos originais
- **ISP:** Interfaces/abstrações pequenas e coesas
- **DIP:** Dependências via abstração — nunca instanciar implementações diretamente

## Regras Universais
1. Código em **inglês** (variáveis, métodos, classes)
2. **Sem magic numbers** — constantes nomeadas
3. **Sem código morto** — remover imports/métodos não usados
4. **Testes obrigatórios** para toda funcionalidade
5. **Either/Result pattern** para tratamento de erros no fluxo de negócio (nunca exceptions)
6. **Serialização explícita** — nunca expor models diretamente
7. **Segurança first** — tokens seguros, strong params, autorização em todo endpoint
8. Strings visíveis ao usuário em **arquivos de internacionalização** (nunca hardcoded)
