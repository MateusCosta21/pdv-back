# Troubleshooting - Problemas Comuns

## ✅ PROBLEMA RESOLVIDO: Erro 403 Forbidden

### O que aconteceu?
Você estava recebendo erro **403 Forbidden** ao acessar http://localhost:8033

### Por que aconteceu?
Os arquivos tinham permissões muito restritivas (rw-------) que impediam o PHP-FPM de ler os arquivos.

### Como foi resolvido?
Executamos os seguintes comandos:

```bash
# 1. Corrigir permissões de todos os arquivos e diretórios
docker exec laravel-app sh -c "find /var/www -type f -exec chmod 644 {} \; && find /var/www -type d -exec chmod 755 {} \;"

# 2. Tornar scripts executáveis  
docker exec laravel-app chmod +x /var/www/artisan /var/www/install.sh /var/www/setup.sh

# 3. Reiniciar containers
docker restart laravel-app laravel-nginx
```

### Verificação
Agora funcionando! Teste:
- http://localhost:8033 ✅
- http://localhost:8033/api/documentation ✅

## Script para Corrigir Permissões no Futuro

Se o problema acontecer novamente, execute:

```bash
docker exec laravel-app sh -c "find /var/www -type f -exec chmod 644 {} \; && find /var/www -type d -exec chmod 755 {} \; && chmod +x /var/www/artisan /var/www/*.sh && chmod -R 755 /var/www/storage /var/www/bootstrap/cache"
docker restart laravel-app laravel-nginx
```


## ✅ PROBLEMA RESOLVIDO: Rotas não encontradas (404)

### O que aconteceu?
Ao tentar acessar `/api/register`, `/api/login` você recebia erro 404 "route not found".

### Por que aconteceu?
A extensão Redis do PHP não estava instalada, causando erro ao limpar o cache e impedindo o Laravel de carregar as rotas corretamente.

### Como foi resolvido?
```bash
# 1. Instalar extensão Redis
docker exec laravel-app sh -c "pecl install redis && docker-php-ext-enable redis"

# 2. Reiniciar container
docker restart laravel-app
```

### Verificação
Agora todos os endpoints funcionam:

```bash
# Registrar usuário
curl -X POST http://localhost:8033/api/register \
  -H "Content-Type: application/json" \
  -d '{"name":"Test User","email":"test@example.com","password":"password123","password_confirmation":"password123"}'

# Login
curl -X POST http://localhost:8033/api/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'

# Logout (use o token retornado)
curl -X POST http://localhost:8033/api/logout \
  -H "Authorization: Bearer SEU_TOKEN"
```

### Dockerfile Atualizado
O Dockerfile foi atualizado para incluir Redis automaticamente. Em novos builds, o Redis já virá instalado.

