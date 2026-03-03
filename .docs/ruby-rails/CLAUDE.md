# CLAUDE.md — API Ruby on Rails

## Projeto
API REST em Ruby on Rails para [NOME DO PROJETO].

## Stack Tecnológica
- **Linguagem:** Ruby 3.3+
- **Framework:** Ruby on Rails 8.0+ (API mode)
- **ORM:** ActiveRecord (com migrations nativas)
- **Banco de Dados:** PostgreSQL 16+
- **Cache:** Redis 7+ (via Solid Cache ou redis gem)
- **Background Jobs:** Solid Queue (Rails 8 padrão) ou Sidekiq 7+
- **Autenticação:** Devise + devise-jwt (ou Authentication nativo do Rails 8)
- **Autorização:** Pundit 2+
- **Serialização:** Alba (ou Blueprinter / jsonapi-serializer)
- **Validação:** ActiveModel Validations + dry-validation (casos complexos)
- **Testes:** RSpec 3+ + FactoryBot + Faker + Shoulda Matchers + SimpleCov
- **Linting:** RuboCop + rubocop-rails + rubocop-rspec + rubocop-performance
- **Documentação API:** Rswag (OpenAPI/Swagger via specs)
- **Observabilidade:** Rails logger (structured) + Sentry (error tracking)
- **Containerização:** Docker + Docker Compose
- **CI/CD:** GitHub Actions

## Estrutura do Projeto
```
app/
├── controllers/
│   ├── application_controller.rb        # Base controller (error handling, auth)
│   └── api/
│       └── v1/
│           ├── base_controller.rb       # Base para v1 (autenticação, paginação)
│           ├── users_controller.rb
│           ├── orders_controller.rb
│           └── sessions_controller.rb
├── models/
│   ├── application_record.rb            # Base model
│   ├── user.rb
│   ├── order.rb
│   ├── order_item.rb
│   └── concerns/                        # Shared model behaviors
│       ├── searchable.rb
│       ├── soft_deletable.rb
│       └── auditable.rb
├── services/                            # Service Objects (lógica de negócio)
│   ├── application_service.rb           # Base service com Result pattern
│   ├── users/
│   │   ├── create_user_service.rb
│   │   ├── update_user_service.rb
│   │   └── authenticate_user_service.rb
│   └── orders/
│       ├── create_order_service.rb
│       ├── cancel_order_service.rb
│       └── calculate_total_service.rb
├── queries/                             # Query Objects (consultas complexas)
│   ├── base_query.rb
│   ├── users_query.rb                   # Filtros, busca, ordenação
│   └── orders_query.rb
├── serializers/                         # Serialização de respostas JSON
│   ├── user_serializer.rb
│   ├── order_serializer.rb
│   └── order_item_serializer.rb
├── policies/                            # Pundit policies (autorização)
│   ├── application_policy.rb
│   ├── user_policy.rb
│   └── order_policy.rb
├── validators/                          # Custom validators
│   ├── cpf_validator.rb
│   └── future_date_validator.rb
├── jobs/                                # Background jobs
│   ├── application_job.rb
│   ├── send_welcome_email_job.rb
│   └── process_order_job.rb
├── mailers/
│   ├── application_mailer.rb
│   └── user_mailer.rb
├── errors/                              # Exceções customizadas
│   ├── application_error.rb
│   ├── not_found_error.rb
│   ├── unauthorized_error.rb
│   ├── forbidden_error.rb
│   └── unprocessable_error.rb
└── lib/
    └── result.rb                        # Result object (Success/Failure pattern)
config/
├── routes.rb
├── database.yml
├── application.rb
├── environments/
│   ├── development.rb
│   ├── test.rb
│   └── production.rb
└── initializers/
    ├── cors.rb                          # Rack::Cors config
    ├── redis.rb
    └── sentry.rb
db/
├── migrate/                             # ActiveRecord migrations
│   ├── 20240101000000_create_users.rb
│   └── 20240101000001_create_orders.rb
├── schema.rb
└── seeds.rb
spec/
├── spec_helper.rb
├── rails_helper.rb                      # RSpec config com suporte Rails
├── support/
│   ├── factory_bot.rb
│   ├── request_helpers.rb               # Auth helpers para specs
│   ├── shared_examples/
│   │   ├── authenticatable.rb
│   │   └── paginatable.rb
│   └── shared_contexts/
│       └── authenticated_user.rb
├── models/
│   ├── user_spec.rb
│   └── order_spec.rb
├── requests/                            # Request specs (integração de API)
│   └── api/
│       └── v1/
│           ├── users_spec.rb
│           └── orders_spec.rb
├── services/
│   ├── users/
│   │   └── create_user_service_spec.rb
│   └── orders/
│       └── create_order_service_spec.rb
├── policies/
│   ├── user_policy_spec.rb
│   └── order_policy_spec.rb
├── queries/
│   └── orders_query_spec.rb
└── factories/
    ├── users.rb
    └── orders.rb
Gemfile
Dockerfile
docker-compose.yml
.rubocop.yml
```

## Arquitetura
- **Rails API mode** — sem views/assets, apenas JSON responses
- **Service Objects** encapsulam toda lógica de negócio (controllers são thin)
- **Query Objects** isolam consultas complexas ao banco (mantém models limpos)
- **Pundit Policies** para autorização granular por recurso
- **Result Pattern** — services retornam `Result.success(data)` ou `Result.failure(errors)` em vez de exceptions
- **Versionamento** via namespace `Api::V1` nas rotas e controllers
- **Serializers** controlam exatamente o que é exposto na API (nunca `.to_json` direto do model)

## Princípios Obrigatórios

### Clean Code
- Métodos com no máximo 15 linhas; extrair métodos privados se necessário
- Nomes descritivos em inglês: `calculate_total_with_discount`, não `calc`
- Sem comentários óbvios; o código deve ser autoexplicativo
- Sem magic numbers — usar constantes nomeadas, `freeze` em strings constantes, ou enums (ActiveRecord enum)
- Uma responsabilidade por classe (SRP) — especialmente nos Service Objects
- Sem código morto, requires não usados, ou métodos não referenciados

### SOLID
- **S** (SRP): Controllers fazem UMA coisa — receber, chamar service, responder. Services encapsulam UMA operação de negócio
- **O** (OCP): Usar concerns e módulos para estender comportamento sem modificar classes existentes
- **L** (LSP): Subclasses de `ApplicationService` devem respeitar o contrato de retorno (`Result`)
- **I** (ISP): Concerns pequenos e focados. Nunca criar concerns com métodos desnecessários
- **D** (DIP): Controllers dependem de services via injeção (parâmetro ou DI container). Services dependem de abstrações quando possível

### Padrões de Código Ruby/Rails
- **Frozen string literals** em todos os arquivos (`# frozen_string_literal: true`)
- **Strong Parameters** em todo controller action que recebe input
- **Scopes** nomeados em models para queries reutilizáveis
- **Callbacks** com cautela — preferir service objects para efeitos colaterais
- **I18n** para mensagens de erro e validação — nunca strings hardcoded
- **Enums** do ActiveRecord para status fields com prefixo (`enum :status, { pending: 0, confirmed: 1 }`)
- Usar `find_each` para iteração em lote (nunca `all.each` em coleções grandes)
- `Time.current` em vez de `Time.now` (respeita timezone da app)
- Guard clauses em vez de if/else profundo (`return unless`, `raise unless`)
- Memoization com `||=` para computações caras
- **Bang methods** (`create!`, `save!`) em services onde falha deve levantar erro
- Usar `&.` (safe navigation) em vez de `try` — mais idiomático
- Lambdas e procs para lógica inline configurável

### Segurança
- Nunca expor IDs sequenciais — considerar UUIDs ou hashids
- `params.permit` (whitelist) em todo input — nunca `params.permit!`
- Rate limiting nos endpoints de autenticação
- N+1 queries prevenidas com `includes`, `preload`, `eager_load`
- SQL injection prevenida — nunca interpolar strings em queries (`where("name = #{x}")` → PROIBIDO)
- CORS configurado restritivamente por ambiente

## Comandos
```bash
# Desenvolvimento
bin/rails server                         # Iniciar servidor (porta 3000)
bin/rails console                        # Console interativo (IRB com Rails)
bin/rails routes                         # Listar rotas

# Banco de Dados
bin/rails db:create                      # Criar banco
bin/rails db:migrate                     # Executar migrations
bin/rails db:rollback                    # Reverter última migration
bin/rails db:seed                        # Popular banco com seeds
bin/rails db:reset                       # Drop + create + migrate + seed

# Generators
bin/rails generate model User name:string email:string   # Gerar model + migration
bin/rails generate migration AddPhoneToUsers phone:string # Gerar migration

# Testes
bundle exec rspec                        # Todos os testes
bundle exec rspec spec/requests/         # Request specs
bundle exec rspec spec/services/         # Service specs
bundle exec rspec --format documentation # Output detalhado
bundle exec rspec --coverage             # Coverage (SimpleCov)

# Linting
bundle exec rubocop                      # Lint
bundle exec rubocop -A                   # Autocorrigir (safe + unsafe)
bundle exec rubocop --auto-gen-config    # Gerar TODO

# Dependências
bundle install                           # Instalar gems
bundle update                            # Atualizar gems
bundle outdated                          # Gems desatualizadas

# Docker
docker compose up -d                     # Subir ambiente
docker compose down                      # Derrubar ambiente
docker compose run --rm web bin/rails db:migrate  # Migration no container
```

## Regras para Geração de Código
1. Todo controller action DEVE chamar um Service Object — controllers não contêm lógica de negócio
2. Todo Service Object DEVE retornar um `Result` (success/failure) — nunca lançar exceptions para fluxo de negócio
3. Todo endpoint DEVE ter validação de input via Strong Parameters + model validations
4. Todo endpoint DEVE ter request spec em RSpec com cenários de sucesso e erro
5. Todo model DEVE ter spec com validações, associações e scopes testados
6. Todo endpoint de listagem DEVE suportar paginação (Pagy ou Kaminari)
7. Todo endpoint sensível DEVE ter policy Pundit correspondente
8. Toda query complexa DEVE ser extraída para um Query Object
9. Todo arquivo Ruby DEVE ter `# frozen_string_literal: true` na primeira linha
10. Secrets DEVEM vir de `Rails.application.credentials` ou variáveis de ambiente (nunca hardcoded)
