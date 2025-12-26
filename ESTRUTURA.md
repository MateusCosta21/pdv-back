# Estrutura do Projeto

## Visão Geral da Arquitetura

```
┌─────────────────────────────────────────────────────────────┐
│                      FRONTEND (Vue.js)                      │
│                  http://localhost:3000                      │
└──────────────────────────┬──────────────────────────────────┘
                           │ HTTP/JSON
                           │ Authorization: Bearer token
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                    NGINX (Port 8000)                        │
│                    Reverse Proxy                            │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                  LARAVEL 12 API (PHP 8.3)                   │
│                                                             │
│  ┌───────────────────────────────────────────────────────┐ │
│  │              API Routes (Sanctum Auth)                │ │
│  └──────────┬────────────────────────────────────────────┘ │
│             │                                               │
│             ▼                                               │
│  ┌───────────────────────────────────────────────────────┐ │
│  │  CONTROLLERS (Api/)                                   │ │
│  │  • Recebe requisições HTTP                            │ │
│  │  • Valida dados (Validator)                           │ │
│  │  • Retorna JSON responses                             │ │
│  └──────────┬────────────────────────────────────────────┘ │
│             │ injeta                                        │
│             ▼                                               │
│  ┌───────────────────────────────────────────────────────┐ │
│  │  SERVICES                                             │ │
│  │  • Lógica de negócio                                  │ │
│  │  • Orquestra repositories                             │ │
│  │  • Processa dados                                     │ │
│  └──────────┬────────────────────────────────────────────┘ │
│             │ injeta                                        │
│             ▼                                               │
│  ┌───────────────────────────────────────────────────────┐ │
│  │  REPOSITORIES                                         │ │
│  │  • Acesso ao banco de dados                           │ │
│  │  • CRUD operations                                    │ │
│  │  • Queries específicas                                │ │
│  └──────────┬────────────────────────────────────────────┘ │
│             │ usa                                           │
│             ▼                                               │
│  ┌───────────────────────────────────────────────────────┐ │
│  │  MODELS (Eloquent)                                    │ │
│  │  • User, Product, etc                                 │ │
│  │  • Relacionamentos                                    │ │
│  │  • Casts, Mutators                                    │ │
│  └──────────┬────────────────────────────────────────────┘ │
│             │                                               │
└─────────────┼───────────────────────────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────────────────────────┐
│                  PostgreSQL 16 (Port 5432)                  │
│                    Database: laravel                        │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                    Redis (Port 6379)                        │
│                    Cache & Sessions                         │
└─────────────────────────────────────────────────────────────┘
```

## Estrutura de Diretórios

```
back-app/
│
├── app/
│   ├── Http/
│   │   ├── Controllers/
│   │   │   ├── Controller.php              # Base controller com Swagger config
│   │   │   └── Api/
│   │   │       ├── AuthController.php      # Login, Register, Logout, User
│   │   │       └── ProductController.php   # CRUD de Products
│   │   └── Middleware/
│   │       └── EnsureEmailIsVerified.php
│   │
│   ├── Services/
│   │   ├── AuthService.php                 # Lógica de autenticação
│   │   └── ProductService.php              # Lógica de produtos
│   │
│   ├── Repositories/
│   │   └── ProductRepository.php           # Queries de produtos
│   │
│   ├── Interfaces/
│   │   ├── RepositoryInterface.php         # Interface base
│   │   ├── AuthServiceInterface.php        # Contrato de auth
│   │   └── ProductRepositoryInterface.php  # Contrato de products
│   │
│   ├── Models/
│   │   ├── User.php                        # Model de usuário (Sanctum)
│   │   └── Product.php                     # Model de produto
│   │
│   └── Providers/
│       └── AppServiceProvider.php          # Bind de Interfaces
│
├── bootstrap/
│   ├── app.php                             # Bootstrap do Laravel 12
│   └── cache/
│
├── config/
│   ├── cors.php                            # Configuração CORS (Vue.js)
│   └── l5-swagger.php                      # Configuração Swagger
│
├── database/
│   ├── migrations/
│   │   ├── 2024_01_01_000000_create_users_table.php
│   │   ├── 2024_01_01_000001_create_cache_table.php
│   │   ├── 2024_01_01_000002_create_jobs_table.php
│   │   └── 2024_01_01_000003_create_products_table.php
│   │
│   └── seeders/
│       └── DatabaseSeeder.php              # Seeds de exemplo
│
├── docker/
│   └── nginx/
│       └── conf.d/
│           └── default.conf                # Config Nginx
│
├── public/
│   ├── index.php                           # Entry point
│   └── .htaccess
│
├── routes/
│   ├── api.php                             # Rotas da API
│   ├── web.php                             # Rotas web (redirect)
│   └── console.php                         # Comandos Artisan
│
├── storage/
│   ├── app/
│   ├── framework/
│   │   ├── cache/
│   │   ├── sessions/
│   │   └── views/
│   └── logs/
│
├── tests/
│   ├── Feature/
│   └── Unit/
│
├── .env                                    # Configurações ambiente
├── .env.example                            # Template .env
├── .gitignore
├── artisan                                 # CLI do Laravel
├── composer.json                           # Dependências PHP
├── docker-compose.yml                      # Orquestração Docker
├── Dockerfile                              # Imagem PHP-FPM
├── install.sh                              # Script instalação
├── setup.sh                                # Script setup rápido
├── Makefile                                # Comandos facilitados
├── phpunit.xml                             # Config PHPUnit
├── api-examples.http                       # Exemplos de requisições
├── README.md                               # Documentação completa
├── INICIO-RAPIDO.md                        # Guia rápido
└── ESTRUTURA.md                            # Este arquivo
```

## Fluxo de uma Requisição

### Exemplo: Criar um Produto

```
1. Frontend (Vue.js)
   ↓
   POST /api/products
   Headers: { Authorization: Bearer token }
   Body: { name, description, price, stock, sku }

2. Nginx (docker-compose)
   ↓
   Roteia para PHP-FPM (porta 9000)

3. Laravel (public/index.php)
   ↓
   Carrega framework e roteia para api.php

4. Middleware (Sanctum)
   ↓
   Verifica autenticação via token

5. Route (routes/api.php)
   ↓
   Route::post('/products', [ProductController::class, 'store'])

6. ProductController::store()
   ↓
   • Valida dados com Validator
   • Chama ProductService

7. ProductService::createProduct()
   ↓
   • Aplica regras de negócio
   • Chama ProductRepository

8. ProductRepository::create()
   ↓
   • Cria registro no banco via Model
   • Retorna Product criado

9. Response
   ↓
   Controller retorna JSON response
   ↓
   Frontend recebe produto criado
```

## Princípios de Design (SRP - Single Responsibility)

### 1. Controller
**Responsabilidade única**: Gerenciar HTTP
- ✅ Receber requisições
- ✅ Validar inputs
- ✅ Retornar respostas JSON
- ❌ Lógica de negócio
- ❌ Acesso direto ao banco

### 2. Service
**Responsabilidade única**: Lógica de negócio
- ✅ Processar dados
- ✅ Aplicar regras de negócio
- ✅ Orquestrar repositories
- ❌ Validação HTTP
- ❌ Queries SQL diretas

### 3. Repository
**Responsabilidade única**: Acesso a dados
- ✅ CRUD operations
- ✅ Queries específicas
- ✅ Usar Models Eloquent
- ❌ Lógica de negócio
- ❌ Validações

### 4. Model
**Responsabilidade única**: Representar entidade
- ✅ Definir estrutura da tabela
- ✅ Relacionamentos
- ✅ Casts e Mutators
- ❌ Queries complexas
- ❌ Lógica de negócio

## Benefícios desta Arquitetura

### 🧪 Testabilidade
Cada camada pode ser testada independentemente com mocks

### 🔧 Manutenibilidade
Mudanças em uma camada não afetam as outras

### 📦 Reutilização
Services e Repositories podem ser usados em diferentes Controllers

### 🎯 Clareza
Cada classe tem uma responsabilidade bem definida

### 🔄 Flexibilidade
Fácil trocar implementações (ex: mudar de MySQL para PostgreSQL)

## Exemplo de Uso das Camadas

```php
// ❌ ERRADO - Tudo no Controller
class ProductController {
    public function store(Request $request) {
        // Validação, lógica de negócio e acesso a dados misturados
        if (!$request->name) return response()->json(['error'], 422);
        $product = Product::create($request->all());
        // calcula desconto, envia email, atualiza estoque...
        return response()->json($product);
    }
}

// ✅ CORRETO - Responsabilidades separadas
class ProductController {
    public function __construct(
        private ProductService $service
    ) {}

    public function store(Request $request) {
        $validator = Validator::make($request->all(), [...]);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $product = $this->service->createProduct($request->all());
        return response()->json($product, 201);
    }
}

class ProductService {
    public function __construct(
        private ProductRepositoryInterface $repository
    ) {}

    public function createProduct(array $data) {
        // Lógica de negócio (calcular desconto, etc)
        $data['final_price'] = $this->calculateDiscount($data['price']);

        $product = $this->repository->create($data);

        // Outras operações (enviar email, atualizar estoque)
        return $product;
    }
}

class ProductRepository implements ProductRepositoryInterface {
    public function create(array $data) {
        return Product::create($data);
    }
}
```

## Adicionando Novos Recursos

Para adicionar um novo recurso (ex: Categories), siga esta ordem:

1. **Model** → `php artisan make:model Category -m`
2. **Interface** → `app/Interfaces/CategoryRepositoryInterface.php`
3. **Repository** → `app/Repositories/CategoryRepository.php`
4. **Service** → `app/Services/CategoryService.php`
5. **Controller** → `app/Http/Controllers/Api/CategoryController.php`
6. **Provider** → Bind em `AppServiceProvider.php`
7. **Routes** → Adicionar em `routes/api.php`
8. **Swagger** → Anotar controller com @OA\*

Consulte o README.md para exemplos detalhados.
