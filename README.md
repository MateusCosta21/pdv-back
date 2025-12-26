# Laravel 12 API - Sistema PDV

API RESTful construída com Laravel 12, Docker, Laravel Sanctum para autenticação, Swagger para documentação e seguindo o padrão de Responsabilidade Única (SRP) com Service, Repository e Controller.

## Tecnologias

- **Laravel 12** - Framework PHP
- **Docker** - Containerização
- **PostgreSQL 16** - Banco de dados
- **Redis** - Cache e sessões
- **Laravel Sanctum** - Autenticação de API
- **Swagger (L5-Swagger)** - Documentação da API
- **Nginx** - Servidor web

## Arquitetura

O projeto segue o padrão de **Responsabilidade Única (SRP)** com a seguinte estrutura:

```
app/
├── Http/
│   └── Controllers/
│       └── Api/
│           ├── AuthController.php      # Responsável apenas por receber requisições
│           └── ProductController.php   # e retornar respostas HTTP
├── Services/
│   ├── AuthService.php                 # Lógica de negócio de autenticação
│   └── ProductService.php              # Lógica de negócio de produtos
├── Repositories/
│   └── ProductRepository.php           # Acesso aos dados (camada de persistência)
├── Interfaces/
│   ├── AuthServiceInterface.php        # Contratos das services
│   └── ProductRepositoryInterface.php  # Contratos dos repositories
└── Models/
    ├── User.php
    └── Product.php
```

### Camadas e Responsabilidades

1. **Controller**: Recebe requisições HTTP, valida dados e delega para Services
2. **Service**: Contém a lógica de negócio da aplicação
3. **Repository**: Responsável pelo acesso e manipulação de dados
4. **Interface**: Define os contratos que Services e Repositories devem implementar

## Pré-requisitos

- Docker
- Docker Compose
- Git

## Instalação

### 1. Clone o repositório (se aplicável)

```bash
git clone <seu-repositorio>
cd back-app
```

### 2. Execute o script de instalação

```bash
chmod +x install.sh
./install.sh
```

O script irá:
- Instalar o Laravel 12
- Configurar o ambiente Docker
- Instalar todas as dependências (Sanctum, Swagger, etc.)
- Executar as migrations
- Gerar a documentação Swagger

### 3. Ou execute manualmente

Se preferir executar passo a passo:

```bash
# 1. Copiar .env
cp .env.example .env

# 2. Subir containers
docker-compose up -d

# 3. Instalar dependências
docker-compose exec app composer install

# 4. Gerar chave da aplicação
docker-compose exec app php artisan key:generate

# 5. Executar migrations
docker-compose exec app php artisan migrate

# 6. Gerar documentação Swagger
docker-compose exec app php artisan l5-swagger:generate
```

## Acessos

- **API**: http://localhost:8000
- **Documentação Swagger**: http://localhost:8000/api/documentation
- **PostgreSQL**: localhost:5432
- **Redis**: localhost:6379

## Credenciais do Banco de Dados

```
Host: localhost (ou 'db' dentro do container)
Port: 5432
Database: laravel
Username: laravel
Password: secret
```

## Endpoints da API

### Autenticação (Públicos)

#### POST /api/register
Registrar novo usuário

**Body:**
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "password_confirmation": "password123"
}
```

**Response:**
```json
{
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com"
  },
  "token": "1|xxxxxxxxxxxxx"
}
```

#### POST /api/login
Fazer login

**Body:**
```json
{
  "email": "john@example.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com"
  },
  "token": "1|xxxxxxxxxxxxx"
}
```

### Endpoints Protegidos

> Todos os endpoints abaixo requerem autenticação via Bearer Token

**Header obrigatório:**
```
Authorization: Bearer {seu_token}
```

#### POST /api/logout
Fazer logout

**Response:**
```json
{
  "message": "Logged out successfully"
}
```

#### GET /api/user
Obter dados do usuário autenticado

**Response:**
```json
{
  "id": 1,
  "name": "John Doe",
  "email": "john@example.com"
}
```

### Produtos (CRUD Completo)

#### GET /api/products
Listar todos os produtos

#### POST /api/products
Criar novo produto

**Body:**
```json
{
  "name": "Produto Exemplo",
  "description": "Descrição do produto",
  "price": 99.99,
  "stock": 100,
  "sku": "PROD-001"
}
```

#### GET /api/products/{id}
Obter produto específico

#### PUT /api/products/{id}
Atualizar produto

**Body:**
```json
{
  "name": "Produto Atualizado",
  "price": 149.99,
  "stock": 50
}
```

#### DELETE /api/products/{id}
Deletar produto

## Testando a API

### Com cURL

```bash
# 1. Registrar usuário
curl -X POST http://localhost:8000/api/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test@example.com",
    "password": "password123",
    "password_confirmation": "password123"
  }'

# 2. Login (guarde o token retornado)
curl -X POST http://localhost:8000/api/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'

# 3. Criar produto (use o token do login)
curl -X POST http://localhost:8000/api/products \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer SEU_TOKEN_AQUI" \
  -d '{
    "name": "Produto Teste",
    "description": "Descrição",
    "price": 99.99,
    "stock": 100,
    "sku": "PROD-001"
  }'

# 4. Listar produtos
curl -X GET http://localhost:8000/api/products \
  -H "Authorization: Bearer SEU_TOKEN_AQUI"
```

### Com Swagger

1. Acesse: http://localhost:8000/api/documentation
2. Clique em "Authorize"
3. Digite: `Bearer {seu_token}`
4. Teste os endpoints diretamente pela interface

## Integração com Vue.js

### Configuração CORS

O CORS já está configurado para aceitar requisições de:
- http://localhost:3000 (Nuxt.js padrão)
- http://localhost:8080 (Vue CLI padrão)
- http://localhost:5173 (Vite padrão)

Se seu frontend roda em outra porta, adicione em [config/cors.php](config/cors.php):

```php
'allowed_origins' => [
    'http://localhost:3000',
    'http://localhost:8080',
    'http://localhost:5173',
    'http://localhost:SUA_PORTA', // adicione aqui
],
```

### Exemplo de Integração (Vue 3 + Axios)

```javascript
// api.js
import axios from 'axios'

const api = axios.create({
  baseURL: 'http://localhost:8000/api',
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json'
  }
})

// Adicionar token em todas as requisições
api.interceptors.request.use(config => {
  const token = localStorage.getItem('token')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})

export default api

// Uso:
// Login
const login = async (email, password) => {
  const response = await api.post('/login', { email, password })
  localStorage.setItem('token', response.data.token)
  return response.data
}

// Criar produto
const createProduct = async (productData) => {
  const response = await api.post('/products', productData)
  return response.data
}

// Listar produtos
const getProducts = async () => {
  const response = await api.get('/products')
  return response.data
}
```

## Comandos Úteis do Docker

```bash
# Subir containers
docker-compose up -d

# Parar containers
docker-compose down

# Ver logs
docker-compose logs -f

# Acessar container da aplicação
docker-compose exec app bash

# Executar comandos artisan
docker-compose exec app php artisan migrate
docker-compose exec app php artisan tinker
docker-compose exec app php artisan l5-swagger:generate

# Limpar cache
docker-compose exec app php artisan cache:clear
docker-compose exec app php artisan config:clear
docker-compose exec app php artisan route:clear

# Rodar migrations
docker-compose exec app php artisan migrate

# Criar nova migration
docker-compose exec app php artisan make:migration nome_da_migration

# Criar novo controller
docker-compose exec app php artisan make:controller NomeController

# Criar novo model
docker-compose exec app php artisan make:model NomeModel -m
```

## Estrutura de Desenvolvimento

### Criar um novo recurso seguindo SRP

Exemplo: Criar recurso de "Categorias"

#### 1. Criar Model e Migration
```bash
docker-compose exec app php artisan make:model Category -m
```

#### 2. Criar Interface do Repository
```php
// app/Interfaces/CategoryRepositoryInterface.php
namespace App\Interfaces;

interface CategoryRepositoryInterface extends RepositoryInterface
{
    // Métodos específicos de Category
}
```

#### 3. Criar Repository
```php
// app/Repositories/CategoryRepository.php
namespace App\Repositories;

use App\Interfaces\CategoryRepositoryInterface;

class CategoryRepository implements CategoryRepositoryInterface
{
    // Implementação dos métodos
}
```

#### 4. Criar Service
```php
// app/Services/CategoryService.php
namespace App\Services;

use App\Interfaces\CategoryRepositoryInterface;

class CategoryService
{
    protected $categoryRepository;

    public function __construct(CategoryRepositoryInterface $categoryRepository)
    {
        $this->categoryRepository = $categoryRepository;
    }

    // Lógica de negócio
}
```

#### 5. Criar Controller
```php
// app/Http/Controllers/Api/CategoryController.php
namespace App\Http\Controllers\Api;

use App\Services\CategoryService;

class CategoryController extends Controller
{
    protected $categoryService;

    public function __construct(CategoryService $categoryService)
    {
        $this->categoryService = $categoryService;
    }

    // Métodos HTTP (index, store, show, update, destroy)
}
```

#### 6. Registrar no Service Provider
```php
// app/Providers/AppServiceProvider.php
public function register(): void
{
    $this->app->bind(CategoryRepositoryInterface::class, CategoryRepository::class);
}
```

#### 7. Adicionar rotas
```php
// routes/api.php
Route::middleware('auth:sanctum')->group(function () {
    Route::apiResource('categories', CategoryController::class);
});
```

## Troubleshooting

### Erro de permissão no storage
```bash
docker-compose exec app chmod -R 775 storage bootstrap/cache
docker-compose exec app chown -R www-data:www-data storage bootstrap/cache
```

### Regenerar documentação Swagger
```bash
docker-compose exec app php artisan l5-swagger:generate
```

### Resetar banco de dados
```bash
docker-compose exec app php artisan migrate:fresh
```

### Container não sobe
```bash
# Verificar logs
docker-compose logs app

# Rebuild dos containers
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

## Licença

Este projeto é open-source sob a licença MIT.

## Suporte

Para mais informações:
- [Documentação Laravel 12](https://laravel.com/docs/12.x)
- [Laravel Sanctum](https://laravel.com/docs/12.x/sanctum)
- [L5-Swagger](https://github.com/DarkaOnLine/L5-Swagger)
