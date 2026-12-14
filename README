# PostgreSQL 18 com Docker

Ambiente PostgreSQL 18.7 baseado em Docker Compose, preparado para uso local em
Linux. A imagem usa a base `postgres:18.7-trixie`, instala o locale
`pt_BR.UTF-8` e aplica configurações específicas para desenvolvimento,
replicação lógica e monitoramento.

## Recursos

- PostgreSQL 18.7
- Locale brasileiro `pt_BR.UTF-8`
- Banco inicial `postgres`
- Usuário administrativo `postgres`
- Banco adicional `domynus`
- Role adicional `domynus`
- Porta pública somente em `127.0.0.1`
- Volume Docker externo para persistência dos dados
- Configuração para replicação lógica e `pg_stat_statements`
- Health check do Docker Compose

## Estrutura

```text
.
├── Dockerfile                 # Imagem personalizada do PostgreSQL
├── docker-compose.yml        # Serviço, volume, rede e health check
├── config/postgresql.conf     # Configuração do PostgreSQL
├── scripts/setup.sql          # Criação inicial do banco domynus
├── setup.sh                   # Preparação e inicialização do ambiente
├── restore.sh                 # Restaura um arquivo de backup PostgreSQL
├── .env                       # Senha e nome do volume
└── .gitignore
```

## Pré-requisitos

- Docker Engine
- Docker Compose v2
- Bash
- OpenSSL, utilizado pelo `setup.sh` para gerar uma senha

Verifique a instalação do Docker Compose:

```bash
docker compose version
```

## Configuração

O arquivo `.env` deve conter:

```dotenv
POSTGRES_PASSWORD=uma-senha-forte
POSTGRES_VOLUME_NAME=test-postgres-docker
```

- `POSTGRES_PASSWORD`: senha do usuário administrativo `postgres`.
- `POSTGRES_VOLUME_NAME`: nome do volume Docker externo usado para armazenar os dados.

O arquivo `.env` já é ignorado pelo Git e deve ser mantido em segurança. Não o
adicione a uma imagem, arquivo de backup ou repositório público.

## Inicialização

Execute o script de preparação a partir de qualquer diretório:

```bash
./setup.sh
```

O script:

1. Cria um `.env` com uma senha aleatória caso ele não exista.
2. Restringe o `.env` às permissões do proprietário.
3. Cria o volume externo indicado em `POSTGRES_VOLUME_NAME`, caso necessário.
4. Valida o Docker Compose.
5. Constrói a imagem e inicia o container.
6. Aguarda o PostgreSQL ficar saudável.
7. Executa `scripts/setup.sql`.

> O script preserva um `.env` já existente. Remova ou edite manualmente o arquivo
> caso queira substituir a senha ou o nome do volume.

## Uso diário

Iniciar ou reconstruir o ambiente:

```bash
docker compose up -d --build --wait
```

Verificar o estado dos containers:

```bash
docker compose ps
```

Consultar os logs:

```bash
docker compose logs -f postgres
```

Parar o serviço sem apagar os dados:

```bash
docker compose down
```

Abrir o terminal `psql`:

```bash
docker compose exec postgres psql -U postgres -d postgres
```

## Conectar a partir do host

O serviço escuta apenas no endereço local da máquina:

```text
Host:     127.0.0.1
Porta:    5433
Banco:    postgres
Usuário:  postgres
Senha:    valor de POSTGRES_PASSWORD
```

Exemplo com `psql`:

```bash
PGPASSWORD="$(sed -n 's/^POSTGRES_PASSWORD=//p' .env)" \
psql -h 127.0.0.1 -p 5433 -U postgres -d postgres
```

Exemplo de string de conexão:

```text
postgresql://postgres:<senha>@127.0.0.1:5433/postgres
```

Substitua `<senha>` pelo valor real de `POSTGRES_PASSWORD`.

## Dados persistentes

O volume Docker externo é declarado com:

```yaml
volumes:
  postgres_data:
    external: true
```

Por isso, `docker compose down` não apaga os dados.

Para conferir o volume configurado:

```bash
source .env
docker volume inspect "$POSTGRES_VOLUME_NAME"
```

Para remover o volume e todos os dados permanentemente:

```bash
docker compose down
source .env
docker volume rm "$POSTGRES_VOLUME_NAME"
```

⚠️ A remoção do volume é irreversível. Faça um backup antes.

## Configuração do PostgreSQL

As opções principais estão em `config/postgresql.conf`:

- Conexões: até 300 conexões
- Memória compartilhada: `shared_buffers = 4GB`
- Cache efetivo: `effective_cache_size = 6GB`
- Replicação lógica: `wal_level = logical`
- Biblioteca monitorada: `pg_stat_statements`
- Fuso horário: `America/Sao_Paulo`
- Configuração localizada em português

Esses valores são destinados a um ambiente com recursos compatíveis. Ajuste a
memória e o paralelismo conforme a máquina que executará o container.

O container usa `shm_size: 512mb` e solicita até 120 segundos para encerrar
graciosamente antes de ser finalizado pelo Docker.

## Inicialização SQL

`scripts/setup.sql` é executado automaticamente pelo `setup.sh` e cria:

- O role `domynus`, se ainda não existir.
- O banco `domynus`, se ainda não existir.

Para executar o arquivo novamente manualmente:

```bash
docker compose exec -T postgres psql \
  -U postgres \
  -d postgres \
  -v ON_ERROR_STOP=1 \
  < scripts/setup.sql
```

## Restauração e backup

O script `restore.sh` recebe o arquivo de backup como parâmetro e o restaura no
banco `domynus`.

```bash
./restore.sh ../dump-domynus-backup.tar
```

Caso prefira um backup com `pg_dump`, por exemplo:

```bash
docker compose exec -T postgres pg_dump \
  -U postgres \
  -d postgres \
  --format=custom \
  --file=/tmp/postgres.dump
```

## Recomendações de segurança

- Use uma senha forte em `POSTGRES_PASSWORD`.
- Não exponha a porta em todas as interfaces do host.
- Não versione `.env`, diretórios `secrets/` ou `backups/`.
- Restrinja o acesso ao volume Docker e aos arquivos de backup.
- Ajuste os recursos da configuração antes de usar em produção.