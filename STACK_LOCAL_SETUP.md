# 📋 Setup Local - Stack NestJS + Quasar + Bot Worker

## ✅ Pré-requisitos Instalados

- [ ] **Docker Desktop** ou Docker + Docker Compose instalados
- [ ] **Git** configurado (já checado, estamos aqui!)
- [ ] **Node.js 20+** (opcional, para debugging local fora do container)

## 🔐 Variáveis de Ambiente - Estado Atual

### Root `./.env`
```bash
DB_USER=postgres
DB_PASSWORD=password          # ✅ Válido para dev local
DB_NAME=monitora_dev
ENVIRONMENT=development
```

### API `./api/.env`
```bash
NODE_ENV=development
DATABASE_URL=postgresql://postgres:password@postgres:5432/monitora_dev?schema=public
REDIS_URL=redis://redis:6379
JWT_SECRET=change_me_super_secret    # ✅ Válido para dev local (não usar em produção!)
TELEGRAM_BOT_ENABLED=false            # ✅ Bot desativado por padrão
TELEGRAM_BOT_TOKEN=                   # Deixar vazio se bot desativado
TELEGRAM_ADMIN_ID=                    # Deixar vazio se bot desativado
```

### Web `./web/.env`
```bash
VITE_API_BASE_URL=http://localhost:3000/api    # ✅ Configurado
```

## 🚀 Antes de Rodar: Checklist Final

1. **Validar Docker**
   ```bash
   docker --version && docker-compose --version
   ```

2. **Limpar ambientes antigos** (se houver)
   ```bash
   docker-compose down -v
   ```

3. **Build e Start da Stack Nova**
   ```bash
   docker-compose up --build
   ```

## 📊 Stack Components

| Serviço | Porta | Status | Comando |
|---------|-------|--------|---------|
| **PostgreSQL** | 5432 | Health check | `pg_isready` |
| **Redis** | 6379 | Health check | `redis-cli ping` |
| **API (NestJS)** | 3000 | Dev mode | `npm run start:dev` |
| **Web (Quasar)** | 9000 | Dev mode | Vite dev server |
| **Bot Worker** | - | Dev mode | `npm run start:bot:dev` |

## 🧪 Validação Pós-Startup

Após `docker-compose up`:

### 1. Verificar Saúde dos Serviços
```bash
# PostgreSQL
docker exec monitora-postgres pg_isready -U postgres

# Redis
docker exec monitora-redis redis-cli ping

# API (aguarde ~10s)
curl http://localhost:3000/health || curl http://localhost:3000/api/health
```

### 2. Acessar Frontend
- URL: **http://localhost:9000**
- Será redirecionado para login
- API base: `http://localhost:3000/api`

### 3. Verificar Bot (se habilitado)
- Editar `./api/.env`:
  ```bash
  TELEGRAM_BOT_ENABLED=true
  TELEGRAM_BOT_TOKEN=<seu_token_do_botfather>
  TELEGRAM_ADMIN_ID=<seu_user_id_telegram>
  ```
- Restart container bot: `docker-compose restart bot`
- Logs: `docker logs -f monitora-bot`

## 🔧 Comandos Úteis

```bash
# Ver logs em tempo real
docker-compose logs -f api
docker-compose logs -f web
docker-compose logs -f bot

# Acessar container
docker exec -it monitora-api sh
docker exec -it monitora-postgres psql -U postgres -d monitora_dev

# Parar tudo
docker-compose down

# Parar e remover volumes (limpar dados)
docker-compose down -v

# Rebuild específico
docker-compose build --no-cache api
docker-compose up -d api
```

## 📦 Volumes Criados

- `postgres_data` - Dados persistentes do banco
- `redis_data` - Cache persistente

## 🌳 Próximas Etapas

1. ✅ **Agora**: Rodar `docker-compose up --build` 
2. ⏳ **Depois**: Acessar http://localhost:9000
3. 📝 **Login**: Usar credenciais padrão (verificar `scripts/init-db.sql`)
4. 🤖 **Bot**: Se ativar, testar comandos `/start`, `/help`, `/location`
5. 🔒 **Produção**: Usar `docker-compose.prod.yml` (criar após testes)

## ⚠️ Notas Importantes

- **Dev Local**: Senhas fracas OK, JWT_SECRET genérico OK
- **Produção**: Usar variáveis seguras, secrets manager
- **Legacy**: Stack antiga backupada em `docker-compose.legacy.yml`
- **Bot Token**: Solicitar em https://t.me/BotFather

## 🎯 Stack Removida

❌ FastAPI Backend (Python)  
❌ Vue.js Frontend  
✅ NestJS + Quasar + Node Stack

---

**Status**: ✅ Pronto para teste local!
