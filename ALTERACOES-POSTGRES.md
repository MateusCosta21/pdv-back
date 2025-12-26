# Alterações - MySQL para PostgreSQL

## Resumo das Mudanças

O projeto foi atualizado para usar **PostgreSQL 16** ao invés de MySQL 8.0.

## Arquivos Alterados

### 1. [docker-compose.yml](docker-compose.yml)
**Antes (MySQL):**
```yaml
db:
  image: mysql:8.0
  environment:
    MYSQL_DATABASE: laravel
    MYSQL_USER: laravel
    MYSQL_PASSWORD: root
  ports:
    - "3306:3306"
  volumes:
    - dbdata:/var/lib/mysql
```

**Depois (PostgreSQL):**
```yaml
db:
  image: postgres:16-alpine
  environment:
    POSTGRES_DB: laravel
    POSTGRES_USER: laravel
    POSTGRES_PASSWORD: secret
  ports:
    - "5432:5432"
  volumes:
    - dbdata:/var/lib/postgresql/data
```

### 2. [Dockerfile](Dockerfile)
**Antes:**
```dockerfile
docker-php-ext-install pdo_mysql pdo_pgsql mbstring exif pcntl bcmath gd
```

**Depois:**
```dockerfile
docker-php-ext-install pdo_pgsql pgsql mbstring exif pcntl bcmath gd
```

### 3. [.env](.env) e [.env.example](.env.example)
**Antes:**
```env
DB_CONNECTION=mysql
DB_HOST=db
DB_PORT=3306
DB_DATABASE=laravel
DB_USERNAME=laravel
DB_PASSWORD=root
```

**Depois:**
```env
DB_CONNECTION=pgsql
DB_HOST=db
DB_PORT=5432
DB_DATABASE=laravel
DB_USERNAME=laravel
DB_PASSWORD=secret
```

### 4. Documentação Atualizada
- [README.md](README.md) - Atualizado para PostgreSQL 16
- [COMECE-AQUI.txt](COMECE-AQUI.txt) - Atualizado para PostgreSQL
- [ESTRUTURA.md](ESTRUTURA.md) - Diagrama atualizado
- [PRODUCAO.md](PRODUCAO.md) - Comandos de backup atualizados para pg_dump

## Novos Acessos

- **PostgreSQL**: localhost:5432
- **Database**: laravel
- **Username**: laravel
- **Password**: secret

## Comandos Importantes

### Backup do Banco (PostgreSQL)
```bash
# Via docker-compose
docker-compose exec -T db pg_dump -U laravel laravel > backup.sql

# Restaurar backup
docker-compose exec -T db psql -U laravel laravel < backup.sql
```

### Acessar PostgreSQL
```bash
# Via docker
docker-compose exec db psql -U laravel -d laravel

# Comandos úteis no psql:
\l              # Listar databases
\dt             # Listar tabelas
\d nome_tabela  # Descrever tabela
\q              # Sair
```

### Conectar com Cliente Externo
```bash
# Usando psql nativo
psql -h localhost -p 5432 -U laravel -d laravel

# Senha: secret
```

## Ferramentas Recomendadas

### GUI Clients para PostgreSQL
1. **pgAdmin 4** - Oficial PostgreSQL (gratuito)
2. **DBeaver** - Universal (gratuito)
3. **TablePlus** - Moderno (pago)
4. **DataGrip** - JetBrains (pago)

### VS Code Extensions
- **PostgreSQL** by Chris Kolkman
- **SQLTools PostgreSQL Driver**

## Diferenças MySQL vs PostgreSQL

### 1. Tipos de Dados
- MySQL: `TINYINT`, `MEDIUMINT`, `BIGINT`
- PostgreSQL: `SMALLINT`, `INTEGER`, `BIGINT`

### 2. Auto Increment
- MySQL: `AUTO_INCREMENT`
- PostgreSQL: `SERIAL` ou `BIGSERIAL`

### 3. Strings
- MySQL: Case insensitive por padrão
- PostgreSQL: Case sensitive

### 4. JSON
- PostgreSQL tem suporte superior a JSON/JSONB
- Laravel funciona melhor com PostgreSQL para campos JSON

### 5. Full Text Search
- PostgreSQL tem FTS nativo mais poderoso
- MySQL requer configuração adicional

## Vantagens do PostgreSQL

✅ **Open Source Completo** - Sem versões comerciais
✅ **ACID Compliant** - Mais robusto
✅ **Suporte a JSON/JSONB** - Melhor para dados não estruturados
✅ **Full Text Search Nativo** - Pesquisa de texto avançada
✅ **Window Functions** - Consultas analíticas avançadas
✅ **Extensões** - PostGIS para dados geográficos
✅ **Performance** - Melhor para leituras complexas
✅ **Standards Compliance** - Mais aderente ao SQL padrão

## Migrations Laravel

As migrations criadas já são compatíveis com PostgreSQL. O Laravel abstrai as diferenças entre bancos de dados.

### Exemplo de Migration Compatível
```php
Schema::create('products', function (Blueprint $table) {
    $table->id();                    // BIGSERIAL no PostgreSQL
    $table->string('name');          // VARCHAR no PostgreSQL
    $table->text('description');     // TEXT no PostgreSQL
    $table->decimal('price', 10, 2); // NUMERIC(10,2) no PostgreSQL
    $table->integer('stock');        // INTEGER no PostgreSQL
    $table->timestamps();            // TIMESTAMP no PostgreSQL
});
```

## Performance Tips PostgreSQL

### 1. Indexação
```sql
-- Criar índices para campos frequentemente buscados
CREATE INDEX idx_products_name ON products(name);
CREATE INDEX idx_products_sku ON products(sku);
```

### 2. Vacuum
```bash
# PostgreSQL precisa de vacuum periódico
docker-compose exec db vacuumdb -U laravel -d laravel --analyze
```

### 3. Configurações Recomendadas (postgresql.conf)
```conf
shared_buffers = 256MB
effective_cache_size = 1GB
maintenance_work_mem = 64MB
work_mem = 4MB
```

## Troubleshooting

### Erro: "role does not exist"
```bash
docker-compose down
docker-compose up -d
# Aguardar PostgreSQL inicializar completamente
docker-compose exec app php artisan migrate
```

### Erro: "could not connect to server"
```bash
# Verificar se PostgreSQL está rodando
docker-compose ps

# Ver logs do PostgreSQL
docker-compose logs db

# Reiniciar container
docker-compose restart db
```

### Limpar e Recriar Banco
```bash
docker-compose down -v  # Remove volumes
docker-compose up -d    # Recria tudo
docker-compose exec app php artisan migrate --seed
```

## Próximos Passos

1. ✅ PostgreSQL configurado
2. 🔄 Execute: `./install.sh` para configurar tudo
3. 📊 Ou use comandos manuais do README.md
4. 🚀 Comece a desenvolver!

## Recursos Úteis

- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Laravel Database](https://laravel.com/docs/12.x/database)
- [PostgreSQL vs MySQL](https://www.postgresqltutorial.com/postgresql-vs-mysql/)
