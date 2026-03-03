# Worthy Me

Aplicativo de **descompressão cognitiva e ancoragem pessoal** — um espaço de baixíssimo atrito para aliviar a sobrecarga da memória de trabalho.

- **Back-end:** Ruby on Rails 8 (API mode) — pasta `ruby-rails/`
- **Front-end:** Flutter 3.27+ — pasta `flutter/`

---

## Pré-requisitos

| Ferramenta | Versão mínima |
|---|---|
| Docker + Docker Compose | 24+ |
| Flutter SDK | 3.27+ |
| Dart SDK | 3.6+ |

> O Rails **não precisa** estar instalado localmente — toda a API roda via Docker.

---

## 1. Primeira execução

### 1.1 Back-end (Rails API)

```bash
cd ruby-rails

# Copie e ajuste as variáveis de ambiente
cp .env.example .env   # se não existir, edite docker-compose.yml diretamente

# Suba os containers (db + redis + web)
docker compose up --build -d

# Crie o banco e rode as migrations
docker compose exec web bin/rails db:create db:migrate

# Popule o banco com as pílulas filosóficas iniciais
docker compose exec web bin/rails db:seed

# Confirme que a API está respondendo
curl http://localhost:3000/api/v1/daily_pills/random
```

A API ficará disponível em **http://localhost:3000**.

### 1.2 Front-end (Flutter)

```bash
cd flutter

# Instale as dependências
flutter pub get

# Gere os arquivos de código (freezed / json_serializable / riverpod)
dart run build_runner build --delete-conflicting-outputs

# Rode no Chrome (web) — mais rápido para desenvolvimento
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000

# Ou em um emulador/dispositivo Android ou iOS
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

> **Variável obrigatória:** `API_BASE_URL` aponta para a URL base da API Rails.  
> Em dispositivo físico Android use o IP da máquina (ex.: `http://192.168.1.x:3000`).

---

## 2. Testes

### 2.1 Back-end (RSpec)

```bash
# Prepara o banco de teste
docker compose exec web bin/rails db:test:prepare

# Roda toda a suite
docker compose exec web bundle exec rspec

# Roda apenas um arquivo ou pasta
docker compose exec web bundle exec rspec spec/services/
docker compose exec web bundle exec rspec spec/requests/api/v1/magic_block_notes_spec.rb

# Com cobertura (SimpleCov)
docker compose exec web bundle exec rspec --format documentation
```

### 2.2 Front-end (Flutter)

```bash
cd flutter

# Testes unitários e de widget
flutter test

# Análise estática
flutter analyze

# Testes de integração (requer dispositivo/emulador conectado)
flutter test integration_test/
```

---

## 3. Deploy em VPS

### 3.1 Requisitos na VPS

- Ubuntu 22.04+ (ou Debian 12+)
- Docker 24+ e Docker Compose
- Nginx (reverse proxy)
- Domínio apontando para o IP da VPS (necessário para SSL)

### 3.2 Preparar o servidor

```bash
# Instalar Docker
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER

# Instalar Nginx e Certbot
sudo apt install -y nginx certbot python3-certbot-nginx
```

### 3.3 Configurar as variáveis de ambiente de produção

Crie o arquivo `/var/app/worthy-me/ruby-rails/.env.production`:

```dotenv
DATABASE_URL=postgres://worthy_me:<senha>@db:5432/worthy_me_production
REDIS_URL=redis://redis:6379/0
RAILS_ENV=production
SECRET_KEY_BASE=<gere com: openssl rand -hex 64>
JWT_SECRET_KEY=<gere com: openssl rand -hex 32>
RAILS_LOG_TO_STDOUT=true
```

> **Nunca** versione o `.env.production`. Use um gerenciador de secrets (Vault, Doppler, GitHub Secrets) em pipelines CI/CD.

### 3.4 Subir a aplicação com Docker Compose

Crie `docker-compose.prod.yml` na raiz de `ruby-rails/`:

```yaml
services:
  db:
    image: postgres:16-alpine
    restart: unless-stopped
    environment:
      POSTGRES_DB: worthy_me_production
      POSTGRES_USER: worthy_me
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    restart: unless-stopped
    volumes:
      - redis_data:/data

  web:
    build: .
    restart: unless-stopped
    command: bin/rails server -b 0.0.0.0 -p 3000
    env_file: .env.production
    ports:
      - "127.0.0.1:3000:3000"
    depends_on:
      - db
      - redis

volumes:
  postgres_data:
  redis_data:
```

```bash
cd /var/app/worthy-me/ruby-rails

# Build e sobe em background
docker compose -f docker-compose.prod.yml up --build -d

# Migrate + seed (apenas na primeira vez)
docker compose -f docker-compose.prod.yml exec web bin/rails db:create db:migrate db:seed
```

### 3.5 Configurar Nginx como reverse proxy

`/etc/nginx/sites-available/worthy-me`:

```nginx
server {
    listen 80;
    server_name api.seudominio.com;

    location / {
        proxy_pass         http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header   Host $host;
        proxy_set_header   X-Real-IP $remote_addr;
        proxy_set_header   X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header   X-Forwarded-Proto $scheme;
    }
}
```

```bash
sudo ln -s /etc/nginx/sites-available/worthy-me /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx

# Emitir certificado SSL (HTTPS)
sudo certbot --nginx -d api.seudominio.com
```

### 3.6 Build do app Flutter para produção

```bash
cd flutter

# Web
flutter build web --dart-define=API_BASE_URL=https://api.seudominio.com
# Artefatos gerados em: build/web/ — sirva com Nginx ou S3/CloudFront

# Android (APK)
flutter build apk --release --dart-define=API_BASE_URL=https://api.seudominio.com

# iOS (arquivo para App Store)
flutter build ipa --dart-define=API_BASE_URL=https://api.seudominio.com
```

Para servir o build web com Nginx, adicione um bloco ao site:

```nginx
server {
    listen 443 ssl;
    server_name app.seudominio.com;

    root /var/app/worthy-me/flutter/build/web;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

### 3.7 Atualizações futuras

```bash
cd /var/app/worthy-me

# Puxar novo código
git pull origin main

# Rebuildar e reiniciar apenas o serviço web
cd ruby-rails
docker compose -f docker-compose.prod.yml up --build -d web

# Rodar migrations pendentes
docker compose -f docker-compose.prod.yml exec web bin/rails db:migrate
```

---

## Estrutura do projeto

```
worthy-me/
├── ruby-rails/       # API Rails 8 (Docker)
│   ├── app/
│   │   ├── controllers/api/v1/
│   │   ├── models/
│   │   ├── services/
│   │   ├── serializers/
│   │   └── policies/
│   ├── spec/         # RSpec
│   └── docker-compose.yml
└── flutter/          # App Flutter (iOS / Android / Web)
    ├── lib/
    │   ├── core/     # Theme, Router, Network, Errors
    │   └── features/ # magic_block | week_anchors | psyche_thermometer | home | auth
    └── test/
```

---

## Variáveis de ambiente resumidas

| Variável | Descrição |
|---|---|
| `API_BASE_URL` | URL base da API (Flutter, em build) |
| `DATABASE_URL` | Connection string PostgreSQL |
| `REDIS_URL` | Connection string Redis |
| `SECRET_KEY_BASE` | Chave de sessão do Rails |
| `JWT_SECRET_KEY` | Chave de assinatura dos tokens JWT |
| `RAILS_ENV` | `development` / `test` / `production` |
