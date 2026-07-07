# Deploy em 2 VMs (Aplicacao + Banco)

## Objetivo

Executar o sistema em duas VMs separadas:
- VM 1 (APP): backend, frontend, bot e (opcionalmente) redis
- VM 2 (DB): PostgreSQL dedicado

## 1. VM de Banco (DB)

1. Instale PostgreSQL 16+.
2. Configure `postgresql.conf` com `listen_addresses = '*'`.
3. Configure `pg_hba.conf` para liberar somente a rede da VM APP.
4. Abra firewall apenas para `5432/tcp` a partir do IP da VM APP.
5. Crie banco e usuario de aplicacao:

```sql
CREATE USER monitora_app WITH ENCRYPTED PASSWORD 'trocar_senha_forte';
CREATE DATABASE monitora_prod OWNER monitora_app;
GRANT ALL PRIVILEGES ON DATABASE monitora_prod TO monitora_app;
```

## 2. VM de Aplicacao (APP)

1. Copie o projeto para a VM APP.
2. Crie diretório persistente externo para credenciais administrativas:

```bash
sudo mkdir -p /var/lib/197monitora/auth
sudo chown -R $USER:$USER /var/lib/197monitora/auth
```

3. Ajuste as variaveis de ambiente:

```bash
cp .env.production.example .env.production
```

Edite `.env.production`:
- `DATABASE_HOST=<IP_PRIVADO_DA_VM_DB>`
- `DATABASE_PORT=5432`
- `DATABASE_USER=monitora_app`
- `DATABASE_PASSWORD=<senha_forte>`
- `DATABASE_NAME=monitora_prod`
- `AUTH_REGISTRY_ENABLED=true`
- `AUTH_REGISTRY_FILE_PATH=/opt/monitora/auth-registry/users_registry.json`

4. Suba os servicos da VM APP (sem PostgreSQL local):

```bash
docker compose -f docker-compose.vm-app.yml up -d --build
```

5. Validacoes:

```bash
docker compose -f docker-compose.vm-app.yml ps
curl http://localhost:8000/health
```

## 3. Checklist de Rede

- VM APP consegue conectar na VM DB em `5432/tcp`.
- VM DB aceita conexao apenas do IP da VM APP.
- `DATABASE_HOST` aponta para IP privado da VM DB.
- `AUTH_COOKIE_SECURE=true` em producao com HTTPS.

## 4. Observacoes

- O arquivo `docker-compose.yml` continua sendo para ambiente local de desenvolvimento com PostgreSQL em container.
- O arquivo `docker-compose.vm-app.yml` e o arquivo recomendado para producao em 2 VMs.
- O arquivo externo de usuarios administrativos e atualizado automaticamente em criacao, edicao, desativacao e troca/reset de senha.
