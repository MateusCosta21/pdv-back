.PHONY: help install up down restart logs bash migrate fresh seed swagger cache-clear test

help: ## Mostrar este help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

install: ## Instalar e configurar o projeto
	@echo "Instalando Laravel API..."
	@bash install.sh

up: ## Subir containers
	docker-compose up -d

down: ## Parar containers
	docker-compose down

restart: down up ## Reiniciar containers

logs: ## Ver logs dos containers
	docker-compose logs -f

bash: ## Acessar container da aplicação
	docker-compose exec app bash

migrate: ## Executar migrations
	docker-compose exec app php artisan migrate

fresh: ## Resetar banco de dados
	docker-compose exec app php artisan migrate:fresh

seed: ## Executar seeders
	docker-compose exec app php artisan db:seed

fresh-seed: ## Resetar banco e popular com dados
	docker-compose exec app php artisan migrate:fresh --seed

swagger: ## Gerar documentação Swagger
	docker-compose exec app php artisan l5-swagger:generate

cache-clear: ## Limpar cache
	docker-compose exec app php artisan cache:clear
	docker-compose exec app php artisan config:clear
	docker-compose exec app php artisan route:clear

test: ## Executar testes
	docker-compose exec app php artisan test

tinker: ## Acessar Tinker
	docker-compose exec app php artisan tinker

composer-install: ## Instalar dependências do composer
	docker-compose exec app composer install

composer-update: ## Atualizar dependências do composer
	docker-compose exec app composer update
