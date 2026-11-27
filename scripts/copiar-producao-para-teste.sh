#!/bin/bash
# Copia os dados da PRODUÇÃO para o TESTE (o teste fica igual ao real, inclusive os logins).
# A produção só é lida; quem é apagado e substituído é o banco do teste.
#   bash ~/oficina-teste/scripts/copiar-producao-para-teste.sh
set -euo pipefail
PROD=~/oficina
TESTE=~/oficina-teste
lerenv() { grep -E "^$1=" "$2/.env" | head -1 | cut -d= -f2- | tr -d '\r'; }
PU=$(lerenv POSTGRES_USER $PROD); PD=$(lerenv POSTGRES_DB $PROD)
TU=$(lerenv POSTGRES_USER $TESTE); TD=$(lerenv POSTGRES_DB $TESTE)

read -r -p "Isso vai APAGAR os dados do TESTE e copiar os da produção. Digite SIM: " ok
[ "$ok" = "SIM" ] || { echo "Cancelado."; exit 1; }

echo ">> Copiando..."
cd $PROD && docker compose -f docker-compose.prod.yml exec -T db pg_dump -U "$PU" -d "$PD" --clean --if-exists --no-owner \
  | (cd $TESTE && docker compose -f docker-compose.teste.yml exec -T db psql -q -U "$TU" -d "$TD" -v ON_ERROR_STOP=1 >/dev/null)
cd $TESTE && docker compose -f docker-compose.teste.yml restart app >/dev/null
echo ">> Pronto: o teste agora tem uma cópia da produção."
