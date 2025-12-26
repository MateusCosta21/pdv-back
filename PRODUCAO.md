# Guia de Deploy para Produção

## Checklist antes de ir para produção

### 1. Variáveis de Ambiente (.env)

```bash
APP_ENV=production
APP_DEBUG=false
APP_URL=https://sua-api.com

# Gerar nova chave
php artisan key:generate

# Usar banco de produção
DB_CONNECTION=pgsql
DB_HOST=seu-host-producao
DB_PORT=5432
DB_DATABASE=seu_banco_producao
DB_USERNAME=usuario_producao
DB_PASSWORD=senha_segura_aqui

# Cache em Redis (recomendado)
CACHE_STORE=redis
SESSION_DRIVER=redis

# Configurar CORS para seu domínio frontend
SANCTUM_STATEFUL_DOMAINS=seu-frontend.com
```

### 2. Otimizações

```bash
# Otimizar autoloader
composer install --optimize-autoloader --no-dev

# Cachear configurações
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Otimizar eventos
php artisan event:cache
```

### 3. Segurança

```bash
# Desabilitar debug
APP_DEBUG=false

# Usar HTTPS
APP_URL=https://sua-api.com

# Configurar rate limiting em routes/api.php
Route::middleware(['throttle:60,1'])->group(function () {
    // suas rotas
});

# Adicionar Headers de segurança no Nginx
add_header X-Frame-Options "SAMEORIGIN";
add_header X-XSS-Protection "1; mode=block";
add_header X-Content-Type-Options "nosniff";
```

### 4. Monitoramento

```bash
# Logs
LOG_CHANNEL=stack
LOG_LEVEL=error

# Considerar ferramentas:
# - Laravel Telescope (desenvolvimento)
# - Sentry (erros em produção)
# - New Relic (performance)
```

### 5. Backup

```bash
# Configurar backup automático do banco
# Usar pacote: spatie/laravel-backup

composer require spatie/laravel-backup

# Configurar em config/backup.php
```

### 6. Docker em Produção

Modificar [docker-compose.yml](docker-compose.yml) para produção:

```yaml
version: '3.8'

services:
  app:
    restart: always
    environment:
      - APP_ENV=production
    # ... resto da config

  nginx:
    restart: always
    # Configurar SSL/TLS
    volumes:
      - ./ssl:/etc/nginx/ssl

  db:
    restart: always
    # Usar volumes nomeados para persistência
    volumes:
      - db_data:/var/lib/postgresql/data

volumes:
  db_data:
    driver: local
```

### 7. Nginx com SSL

```nginx
server {
    listen 443 ssl http2;
    server_name api.seudominio.com;

    ssl_certificate /etc/nginx/ssl/cert.pem;
    ssl_certificate_key /etc/nginx/ssl/key.pem;

    # ... resto da configuração
}

server {
    listen 80;
    server_name api.seudominio.com;
    return 301 https://$server_name$request_uri;
}
```

### 8. Banco de Dados

```bash
# NUNCA usar migrate:fresh em produção!

# Usar migrations normalmente
php artisan migrate --force

# Fazer backup antes de qualquer migration (PostgreSQL)
pg_dump -U usuario -d banco > backup_$(date +%Y%m%d).sql
# ou usando docker:
docker-compose exec -T db pg_dump -U laravel laravel > backup_$(date +%Y%m%d).sql
```

### 9. Performance

```bash
# Usar OPcache no PHP
# Adicionar ao php.ini:
opcache.enable=1
opcache.memory_consumption=128
opcache.max_accelerated_files=10000

# Queue para tarefas pesadas
QUEUE_CONNECTION=redis

# Usar CDN para assets estáticos
```

### 10. CI/CD Exemplo (GitHub Actions)

Criar [.github/workflows/deploy.yml](.github/workflows/deploy.yml):

```yaml
name: Deploy to Production

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
    - uses: actions/checkout@v2

    - name: Setup PHP
      uses: shivammathur/setup-php@v2
      with:
        php-version: '8.3'

    - name: Install Dependencies
      run: composer install --no-dev --optimize-autoloader

    - name: Run Tests
      run: php artisan test

    - name: Deploy to Server
      uses: appleboy/ssh-action@master
      with:
        host: ${{ secrets.HOST }}
        username: ${{ secrets.USERNAME }}
        key: ${{ secrets.SSH_KEY }}
        script: |
          cd /var/www/api
          git pull
          composer install --no-dev
          php artisan migrate --force
          php artisan config:cache
          php artisan route:cache
          php artisan view:cache
```

## Plataformas de Deploy Recomendadas

### 1. DigitalOcean App Platform
- Deploy automático via Git
- Gerencia SSL automaticamente
- Escalável

### 2. AWS (ECS + RDS)
- Altamente escalável
- Usa Docker nativamente
- Mais complexo

### 3. Laravel Forge + DigitalOcean
- Especificamente para Laravel
- Fácil configuração
- Gerencia servidor automaticamente

### 4. Heroku
- Deploy simples
- Add-ons para MySQL/Redis
- Pode ser caro em escala

### 5. VPS (Ubuntu) Manual

```bash
# 1. Instalar Docker e Docker Compose no servidor
curl -fsSL https://get.docker.com | sh
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# 2. Clonar repositório
git clone seu-repo.git /var/www/api
cd /var/www/api

# 3. Configurar .env
cp .env.example .env
nano .env  # editar para produção

# 4. Subir containers
docker-compose up -d

# 5. Rodar migrations
docker-compose exec app php artisan migrate --force

# 6. Otimizar
docker-compose exec app php artisan config:cache
docker-compose exec app php artisan route:cache
```

## Monitoramento em Produção

### Health Check Endpoint

Adicionar em [routes/api.php](routes/api.php):

```php
Route::get('/health', function () {
    return response()->json([
        'status' => 'ok',
        'database' => DB::connection()->getDatabaseName(),
        'cache' => Cache::get('health_check') !== null,
    ]);
});
```

### Logs

```bash
# Ver logs em tempo real
docker-compose logs -f app

# Ver apenas erros
docker-compose logs app | grep ERROR
```

## Backup Automatizado

Script de backup diário:

```bash
#!/bin/bash
# backup.sh

DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/backups"

# Backup do banco PostgreSQL
docker-compose exec -T db pg_dump -U laravel laravel > $BACKUP_DIR/db_$DATE.sql

# Backup de arquivos
tar -czf $BACKUP_DIR/files_$DATE.tar.gz storage/app

# Manter apenas últimos 7 dias
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete

echo "Backup concluído: $DATE"
```

Adicionar ao crontab:

```bash
0 2 * * * /var/www/api/backup.sh
```

## Rollback em Caso de Problemas

```bash
# 1. Voltar para versão anterior no Git
git checkout TAG_ANTERIOR

# 2. Reinstalar dependências
docker-compose exec app composer install

# 3. Reverter migrations (se necessário)
docker-compose exec app php artisan migrate:rollback

# 4. Limpar caches
docker-compose exec app php artisan cache:clear
docker-compose exec app php artisan config:clear
```

## Considerações Finais

- Sempre teste em staging antes de produção
- Mantenha backups regulares
- Configure alertas de erro (Sentry, etc)
- Monitore performance (New Relic, etc)
- Use HTTPS sempre
- Configure rate limiting
- Documente mudanças
- Mantenha dependências atualizadas

## Recursos Úteis

- [Laravel Deployment](https://laravel.com/docs/12.x/deployment)
- [Docker Production Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Laravel Forge](https://forge.laravel.com/)
- [Envoyer](https://envoyer.io/) - Zero-downtime deployment
