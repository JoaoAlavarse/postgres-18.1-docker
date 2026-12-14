#!/usr/bin/env bash

set -euo pipefail

# Garante a execução a partir do diretório do projeto.
cd "$(dirname "${BASH_SOURCE[0]}")"

# ============================================================
# VARIÁVEIS DE AMBIENTE
# ============================================================

if [[ ! -f .env ]]; then
    echo "Criando arquivo .env..."

    (
        umask 077
        set -C

        printf 'POSTGRES_PASSWORD=%s\n' \
            "$(openssl rand -hex 32)" > .env
    )
else
    echo "Arquivo .env já existe. Preservando conteúdo."
fi

# Restringe a leitura e escrita ao proprietário.
chmod 600 .env


# ============================================================
# PROTEÇÃO DE ARQUIVOS
# ============================================================

# Adiciona uma regra somente se ela ainda não existir.
add_ignore() {
    local file="$1"
    local pattern="$2"

    touch "$file"

    if ! grep -Fxq -- "$pattern" "$file"; then
        printf '\n%s\n' "$pattern" >> "$file"
    fi
}

# Impede o versionamento de arquivos sensíveis.
add_ignore .gitignore ".env"
add_ignore .gitignore "secrets/"
add_ignore .gitignore "backups/"
add_ignore .gitignore "*.log"

# Impede o envio de arquivos desnecessários e sensíveis
# para o contexto de construção da imagem Docker.
add_ignore .dockerignore ".env"
add_ignore .dockerignore ".git/"
add_ignore .dockerignore "secrets/"
add_ignore .dockerignore "backups/"
add_ignore .dockerignore "*.log"


# ============================================================
# VOLUME PERSISTENTE
# ============================================================

# Carrega as variáveis do .env.
source .env

# Valida se o nome do volume foi definido.
VOLUME_NAME="${POSTGRES_VOLUME_NAME:?Nome do volume não definido}"

# Cria o volume somente se ele ainda não existir.
if ! docker volume inspect "$VOLUME_NAME" > /dev/null 2>&1; then
    echo "Criando volume $VOLUME_NAME..."

    docker volume create \
        --label protected=true \
        --label critical=true \
        --label service=postgresql \
        "$VOLUME_NAME"
else
    echo "Volume $VOLUME_NAME já existe."
fi

# ============================================================
# VALIDAÇÃO
# ============================================================

echo "Validando Docker Compose..."

docker compose config --quiet

echo "Ambiente preparado com sucesso."

# ============================================================
# INICIALIZAÇÃO DO POSTGRESQL
# ============================================================

echo "Inicializando PostgreSQL..."

docker compose up -d --build --wait


# ============================================================
# EXECUÇÃO DO SCRIPT SQL
# ============================================================

if [[ ! -f scripts/setup.sql ]]; then
    echo "Arquivo setup.sql não encontrado. Ignorando..."
    exit 1
fi

echo "Executando setup.sql..."

docker compose exec -T postgres psql \
    -U postgres \
    -d postgres \
    -v ON_ERROR_STOP=1 \
    < scripts/setup.sql

echo "Ambiente preparado com sucesso."