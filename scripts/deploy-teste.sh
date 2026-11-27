#!/bin/bash
# Atualiza o AMBIENTE DE TESTE com a última versão da branch "teste".
#   bash scripts/deploy-teste.sh      (rodar dentro de ~/oficina-teste)
set -euo pipefail
cd "$(dirname "$0")/.."
git fetch origin teste
git checkout -q teste
git reset --hard -q origin/teste
docker compose -f docker-compose.teste.yml up -d --build
docker image prune -f >/dev/null
sleep 10
docker compose -f docker-compose.teste.yml ps
echo "----- últimas linhas do app (teste) -----"
docker compose -f docker-compose.teste.yml logs app --tail 20
