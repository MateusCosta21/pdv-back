#!/bin/bash

echo "==========================================";
echo "Setup rápido do projeto";
echo "==========================================";

# Verificar se os containers estão rodando
if ! docker-compose ps | grep -q "Up"; then
    echo "Containers não estão rodando. Iniciando...";
    docker-compose up -d
    sleep 10
fi

# Rodar migrations
echo "Executando migrations...";
docker-compose exec app php artisan migrate

# Popular banco com dados de exemplo
echo "Deseja popular o banco com dados de exemplo? (s/n)";
read -r resposta
if [ "$resposta" = "s" ] || [ "$resposta" = "S" ]; then
    docker-compose exec app php artisan db:seed
    echo "Banco populado com sucesso!";
    echo "";
    echo "Usuário de teste criado:";
    echo "Email: admin@example.com";
    echo "Senha: password123";
fi

# Gerar documentação Swagger
echo "";
echo "Gerando documentação Swagger...";
docker-compose exec app php artisan l5-swagger:generate

echo "";
echo "==========================================";
echo "Setup concluído!";
echo "==========================================";
echo "API: http://localhost:8000";
echo "Swagger: http://localhost:8000/api/documentation";
echo "";
echo "Usuário de teste:";
echo "Email: admin@example.com";
echo "Senha: password123";
echo "==========================================";
