#!/usr/bin/env bash

set -euo pipefail

# Garante a execução a partir do diretório do projeto.
cd "$(dirname "${BASH_SOURCE[0]}")"

# ============================================================
# EXECUÇÃO DA RESTAURAÇÃO
# ============================================================

if [[ $# -ne 1 ]]; then
    echo "Uso: $0 <arquivo-de-backup>"
    exit 1
fi

BACKUP_FILE="$1"

if [[ ! -f "$BACKUP_FILE" ]]; then
    echo "Arquivo de backup não encontrado: $BACKUP_FILE"
    exit 1
fi

if [[ ! -r "$BACKUP_FILE" ]]; then
    echo "Arquivo de backup não pode ser lido: $BACKUP_FILE"
    exit 1
fi

echo "Restaurando $BACKUP_FILE..."

docker compose exec -T postgres pg_restore \
    -U postgres \
    -d domynus \
    --verbose \
    --exit-on-error \
    < "$BACKUP_FILE"

echo "Ambiente preparado com sucesso."