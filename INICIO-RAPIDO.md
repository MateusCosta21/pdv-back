# Guia de Início Rápido

## Instalação em 3 passos

### 1️⃣ Execute o script de instalação

```bash
chmod +x install.sh
./install.sh
```

Este script irá:
- Instalar o Laravel 12
- Configurar Docker com MySQL, Redis e Nginx
- Instalar Sanctum (autenticação)
- Instalar Swagger (documentação)
- Executar migrations
- Gerar documentação

**Tempo estimado: 5-10 minutos**

### 2️⃣ Popular banco de dados (opcional)

```bash
docker-compose exec app php artisan db:seed
```

Isso criará:
- Um usuário de teste (admin@example.com / password123)
- 5 produtos de exemplo

### 3️⃣ Acessar a aplicação

- **API**: http://localhost:8000
- **Swagger**: http://localhost:8000/api/documentation

## Teste Rápido da API

### 1. Login

```bash
curl -X POST http://localhost:8000/api/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@example.com",
    "password": "password123"
  }'
```

Copie o `token` retornado.

### 2. Listar produtos

```bash
curl -X GET http://localhost:8000/api/products \
  -H "Authorization: Bearer SEU_TOKEN_AQUI"
```

### 3. Criar produto

```bash
curl -X POST http://localhost:8000/api/products \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer SEU_TOKEN_AQUI" \
  -d '{
    "name": "Novo Produto",
    "description": "Descrição",
    "price": 99.99,
    "stock": 100,
    "sku": "PROD-NEW-001"
  }'
```

## Comandos Úteis

```bash
# Usando Makefile (recomendado)
make help           # Ver todos os comandos disponíveis
make up             # Subir containers
make down           # Parar containers
make logs           # Ver logs
make migrate        # Executar migrations
make fresh-seed     # Resetar e popular banco
make swagger        # Gerar documentação

# Ou usando docker-compose diretamente
docker-compose up -d                              # Subir
docker-compose down                               # Parar
docker-compose logs -f                            # Logs
docker-compose exec app php artisan migrate       # Migrate
docker-compose exec app php artisan db:seed       # Seed
```

## Estrutura do Projeto

```
app/
├── Http/Controllers/Api/     # Controllers (recebem requisições)
├── Services/                 # Lógica de negócio
├── Repositories/             # Acesso a dados
├── Interfaces/               # Contratos/Interfaces
└── Models/                   # Modelos Eloquent
```

## Arquitetura (SRP - Single Responsibility Principle)

**Request → Controller → Service → Repository → Model → Database**

1. **Controller**: Valida entrada e retorna resposta HTTP
2. **Service**: Processa lógica de negócio
3. **Repository**: Manipula dados no banco
4. **Model**: Representa entidade do banco

## Próximos Passos

1. ✅ API rodando
2. 📖 Explore a documentação Swagger
3. 🔧 Customize os endpoints
4. 🎨 Integre com seu frontend Vue.js
5. 🚀 Deploy em produção

## Integração com Vue.js

Exemplo usando Axios:

```javascript
import axios from 'axios'

const api = axios.create({
  baseURL: 'http://localhost:8000/api'
})

// Login
const { data } = await api.post('/login', {
  email: 'admin@example.com',
  password: 'password123'
})

// Salvar token
localStorage.setItem('token', data.token)

// Usar em requisições
api.defaults.headers.common['Authorization'] = `Bearer ${data.token}`

// Listar produtos
const products = await api.get('/products')
```

## Problemas?

### Erro de permissão
```bash
docker-compose exec app chmod -R 775 storage bootstrap/cache
```

### Container não sobe
```bash
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

### Regenerar Swagger
```bash
docker-compose exec app php artisan l5-swagger:generate
```

## Suporte

Consulte o [README.md](README.md) completo para documentação detalhada.
