#!/bin/bash

echo "==========================================";
echo "Instalando Laravel 12 com Docker";
echo "==========================================";

# Criar projeto Laravel
if [ ! -f "composer.json" ]; then
    echo "Instalando Laravel 12...";
    docker run --rm -v $(pwd):/app composer create-project laravel/laravel:^12.0 temp
    mv temp/* temp/.* . 2>/dev/null
    rm -rf temp
fi

# Copiar .env
if [ ! -f ".env" ]; then
    cp .env.example .env
fi

# Subir containers
echo "Subindo containers Docker...";
docker-compose up -d

# Aguardar containers iniciarem
echo "Aguardando containers iniciarem...";
sleep 10

# Instalar dependências
echo "Instalando dependências do Composer...";
docker-compose exec app composer install

# Gerar chave
echo "Gerando chave da aplicação...";
docker-compose exec app php artisan key:generate

# Instalar Sanctum
echo "Instalando Laravel Sanctum...";
docker-compose exec app composer require laravel/sanctum

# Instalar Swagger
echo "Instalando L5-Swagger...";
docker-compose exec app composer require darkaonline/l5-swagger

# Publicar configurações
echo "Publicando configurações...";
docker-compose exec app php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"
docker-compose exec app php artisan vendor:publish --provider="L5Swagger\L5SwaggerServiceProvider"

# Rodar migrations
echo "Rodando migrations...";
docker-compose exec app php artisan migrate

# Gerar documentação Swagger
echo "Gerando documentação Swagger...";
docker-compose exec app php artisan l5-swagger:generate

echo "==========================================";
echo "Instalação concluída!";
echo "API rodando em: http://localhost:8000";
echo "Swagger em: http://localhost:8000/api/documentation";
echo "==========================================";
