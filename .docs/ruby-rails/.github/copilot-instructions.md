# Copilot Instructions — API Ruby on Rails

## Contexto do Projeto
API REST em Ruby on Rails (API mode), seguindo Service Objects pattern, Clean Code e SOLID.

## Stack
- Ruby 3.3+ | Rails 8.0+ (API mode) | ActiveRecord | PostgreSQL 16+
- Redis 7+ | Solid Queue (ou Sidekiq 7+) | Devise + devise-jwt | Pundit 2+
- Alba (serialização) | Pagy (paginação)
- RSpec 3+ | FactoryBot + Faker + Shoulda Matchers + SimpleCov
- RuboCop + rubocop-rails + rubocop-rspec + rubocop-performance
- Docker + Docker Compose | GitHub Actions

## Arquitetura: Rails API com Service Objects
- `app/controllers/api/v1/` → Controllers thin. Recebem request, chamam Service, respondem JSON.
- `app/services/` → Service Objects com toda lógica de negócio. Retornam `Result` (success/failure).
- `app/models/` → ActiveRecord models. Validações, associations, scopes. Sem lógica de negócio complexa.
- `app/queries/` → Query Objects para consultas complexas (filtros, ordenação, busca).
- `app/serializers/` → Serialização JSON (Alba/Blueprinter). Nunca `.to_json` direto do model.
- `app/policies/` → Pundit policies para autorização granular.
- `app/jobs/` → Background jobs (Solid Queue / Sidekiq).
- `app/errors/` → Exceções customizadas de domínio.

## Convenções de Código

### Geral
- Idioma do código: inglês (variáveis, métodos, classes, comentários)
- `# frozen_string_literal: true` em **todo** arquivo Ruby
- Métodos com no máximo 15 linhas — extrair métodos privados se necessário
- Nomes descritivos: `calculate_total_with_discount`, não `calc`
- Sem magic numbers — usar constantes com `freeze`, `enum` ou config
- Guard clauses em vez de if/else profundo (`return unless`, `raise unless`)
- Memoization com `||=` para computações caras
- `Time.current` em vez de `Time.now` (respeita timezone da app)
- `&.` (safe navigation) em vez de `try`

### Controllers
- Controller é thin: recebe request, chama service, responde
- Nenhuma lógica de negócio no controller
- Strong Parameters em todo action que recebe input
- Respostas padronizadas com serializer + status code correto

```ruby
# frozen_string_literal: true

module Api
  module V1
    class OrdersController < BaseController
      before_action :authenticate_user!

      def index
        orders = Orders::ListQuery.new(current_user, filter_params).call
        pagy, records = pagy(orders)

        render json: OrderSerializer.new(records).serialize,
               meta: pagy_metadata(pagy),
               status: :ok
      end

      def create
        result = Orders::CreateOrderService.new(current_user, order_params).call

        if result.success?
          render json: OrderSerializer.new(result.data).serialize,
                 status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      private

      def order_params
        params.require(:order).permit(:address_id, items: %i[product_id quantity])
      end

      def filter_params
        params.permit(:status, :start_date, :end_date, :sort_by, :sort_dir)
      end
    end
  end
end
```

### Service Objects
- Uma classe, uma operação de negócio
- Retorna `Result` object (nunca exceptions para fluxo de negócio)
- Dependências via construtor
- Método público `call` como ponto de entrada

```ruby
# frozen_string_literal: true

module Orders
  class CreateOrderService < ApplicationService
    def initialize(user, params)
      @user = user
      @params = params
    end

    def call
      ActiveRecord::Base.transaction do
        order = @user.orders.build(status: :pending)
        build_items(order)
        order.calculate_total

        if order.save
          ProcessOrderJob.perform_later(order.id)
          success(order)
        else
          failure(order.errors.full_messages)
        end
      end
    rescue ActiveRecord::RecordInvalid => e
      failure(e.record.errors.full_messages)
    end

    private

    def build_items(order)
      @params[:items].each do |item_params|
        product = Product.find(item_params[:product_id])
        order.order_items.build(
          product: product,
          quantity: item_params[:quantity],
          unit_price: product.price
        )
      end
    end
  end
end
```

### Result Pattern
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

### Models
- Validações, associations, scopes, enums
- Concerns para comportamentos compartilhados (`Searchable`, `SoftDeletable`)
- Sem lógica de negócio complexa — mover para services
- Callbacks com cautela — preferir services para side effects

```ruby
# frozen_string_literal: true

class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy

  enum :status, { pending: 0, confirmed: 1, shipped: 2, delivered: 3, cancelled: 4 }

  validates :status, presence: true
  validates :total, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  scope :recent, -> { order(created_at: :desc) }
  scope :by_status, ->(status) { where(status: status) if status.present? }
  scope :created_between, ->(start_date, end_date) {
    where(created_at: start_date..end_date) if start_date && end_date
  }

  def calculate_total
    self.total = order_items.sum { |item| item.quantity * item.unit_price }
  end
end
```

### Query Objects
```ruby
# frozen_string_literal: true

module Orders
  class ListQuery
    def initialize(user, params = {})
      @user = user
      @params = params
    end

    def call
      scope = @user.orders.includes(:order_items)
      scope = scope.by_status(@params[:status])
      scope = scope.created_between(@params[:start_date], @params[:end_date])
      scope = apply_sorting(scope)
      scope
    end

    private

    def apply_sorting(scope)
      column = @params.fetch(:sort_by, 'created_at')
      direction = @params.fetch(:sort_dir, 'desc')

      return scope.recent unless valid_sort_column?(column)

      scope.order(column => direction)
    end

    def valid_sort_column?(column)
      Order.column_names.include?(column.to_s)
    end
  end
end
```

### Serializers (Alba)
```ruby
# frozen_string_literal: true

class OrderSerializer
  include Alba::Resource

  attributes :id, :status, :total, :created_at

  has_many :order_items, resource: OrderItemSerializer

  attribute :user_name do |order|
    order.user.name
  end
end
```

### Testes (RSpec)
- Request specs para integração de API (em `spec/requests/`)
- Unit specs para models, services, queries, policies
- FactoryBot para criação de objetos
- Shared examples para comportamentos repetidos
- Nomenclatura: `it 'creates order with valid params'`

```ruby
# frozen_string_literal: true

RSpec.describe Orders::CreateOrderService do
  subject(:service) { described_class.new(user, params) }

  let(:user) { create(:user) }
  let(:product) { create(:product, price: 29.90) }
  let(:params) do
    { items: [{ product_id: product.id, quantity: 2 }] }
  end

  describe '#call' do
    context 'with valid params' do
      it 'creates an order' do
        result = service.call

        expect(result).to be_success
        expect(result.data).to be_a(Order)
        expect(result.data.total).to eq(59.80)
      end

      it 'enqueues ProcessOrderJob' do
        expect { service.call }
          .to have_enqueued_job(ProcessOrderJob)
      end
    end

    context 'with invalid params' do
      let(:params) { { items: [] } }

      it 'returns failure' do
        result = service.call

        expect(result).to be_failure
        expect(result.errors).to be_present
      end
    end
  end
end
```

### SOLID Aplicado
- **SRP**: Controllers fazem UMA coisa. Services encapsulam UMA operação. Models definem UMA entidade.
- **OCP**: Usar concerns/módulos para estender sem modificar. Adicionar novos services em vez de complicar existentes.
- **LSP**: Subclasses de `ApplicationService` respeitam o contrato de retorno (`Result`).
- **ISP**: Concerns pequenos e focados. Nunca concerns com métodos desnecessários.
- **DIP**: Controllers dependem de services via construtor. Services dependem de abstrações quando possível.

### Segurança
- Strong Parameters (`params.permit`) — nunca `params.permit!`
- Pundit policies para autorização em todos os endpoints
- Rate limiting nos endpoints de autenticação
- N+1 prevenido com `includes`, `preload`, `eager_load`
- SQL injection prevenida — nunca interpolar strings em queries
- CORS configurado restritivamente por ambiente
- Secrets via `Rails.application.credentials` ou ENV vars

## Não Fazer
- Não colocar lógica de negócio nos controllers
- Não usar callbacks para side effects complexos — usar services
- Não usar `all.each` em coleções grandes — usar `find_each`
- Não usar `DateTime` — usar `Time.current`
- Não interpolar strings em queries SQL (`where("name = #{x}")` → PROIBIDO)
- Não usar `params.permit!` — sempre whitelist explícita
- Não retornar models com `.to_json` — usar serializers
- Não criar migrations destrutivas sem reversão (`up`/`down`)
- Não hardcodar secrets — usar credentials ou ENV
- Não omitir `# frozen_string_literal: true` no topo dos arquivos
