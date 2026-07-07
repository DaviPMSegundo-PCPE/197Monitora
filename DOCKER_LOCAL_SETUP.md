# 🐳 Docker Compose - Setup Local Completo

**Data**: 13 de abril de 2026  
**Status**: ✅ Pronto para testes locais

---

## 📋 O Que Está Incluído

### Serviços Docker

```
┌─────────────────────────────────────────┐
│                                         │
│  📚 PostgreSQL 16 (Database Testes)    │
│     Port: 5432                          │
│     User: postgres / password: password │
│     DB: monitora_dev                    │
│                                         │
├─────────────────────────────────────────┤
│                                         │
│  🔴 Redis 7 (Cache & Sessions)          │
│     Port: 6379                          │
│                                         │
├─────────────────────────────────────────┤
│                                         │
│  🐍 Backend (FastAPI + Gunicorn)        │
│     Port: 8000                          │
│     API Docs: http://localhost:8000  │
│                                         │
├─────────────────────────────────────────┤
│                                         │
│  🎨 Frontend (Vue.js + Vite)            │
│     Port: 5173                          │
│     App: http://localhost:5173         │
│                                         │
├─────────────────────────────────────────┤
│                                         │
│  🤖 Bot (Telegram Integration)          │
│     Integrado com Backend & DB          │
│                                         │
└─────────────────────────────────────────┘
```

---

## 🚀 Quick Start

### 1️⃣ Requisitos

```bash
# Verificar Docker
docker --version      # v24.0+
docker-compose --version  # v2.0+
```

Se não tiver Docker:
- **Windows/Mac**: [Download Docker Desktop](https://www.docker.com/products/docker-desktop)
- **Linux**: `sudo apt install docker.io docker-compose`

### 2️⃣ Setup Inicial (30 segundos)

```bash
# Na raiz do projeto
bash docker-setup.sh up

# Aguarde até ver:
# ✅ PostgreSQL ready
# ✅ Redis ready
# ✅ Backend ready
```

### 3️⃣ Acessar Aplicação

```
🎨 Frontend:  http://localhost:5173
🐍 API:       http://localhost:8000/docs
📊 Database:  localhost:5432 (psql connection)
```

---

## 📖 Detalhes da Configuração

### PostgreSQL (Database para Testes)

```sql
-- Credenciais padrão
Host: localhost
Port: 5432
User: postgres
Password: password
Database: monitora_dev

-- Conectar com psql
psql -h localhost -U postgres -d monitora_dev

-- Tabelas criadas automaticamente
- users
- locations
- location_permissions
- monitoring_sessions
- audit_logs
- jwt_tokens
```

**Volume de dados**: `postgres_data/`  
**Persist**: Dados persistem entre restarts

### Redis (Cache & Cache)

```bash
# Conectar
redis-cli

# Testar
redis-cli ping
# Resultado: PONG

# Ver keys
KEYS *
```

**Port**: 6379  
**Volume de dados**: `redis_data/`

### Backend (FastAPI)

```
Port: 8000
Workers: Auto-scales com CPU
Reload: ON (hot reload ativado)
Environment: development
```

**URLs**:
- API REST: `http://localhost:8000/api/`
- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`
- Health: `http://localhost:8000/health`

**Variáveis de Ambiente**: `.env.local`

### Frontend (Vue.js + Vite)

```
Port: 5173
HMR: Hot Module Reload ativado
Node Env: development
```

**URL**: `http://localhost:5173`

---

## 🔧 Comandos Úteis

### Iniciar/Parar

```bash
# Iniciar tudo
docker-compose up -d

# Parar tudo (manter dados)
docker-compose stop

# Parar e remover containers (PERDER DADOS)
docker-compose down

# Parar e remover TUDO (containers + volumes)
docker-compose down -v

# Reiniciar
docker-compose restart
```

### Visualizar Logs

```bash
# Todos os services
docker-compose logs -f

# Backend apenas
docker-compose logs -f backend

# Frontend apenas
docker-compose logs -f frontend

# PostgreSQL apenas
docker-compose logs -f postgres

# Últimas 100 linhas
docker-compose logs --tail=100
```

### Executar Comandos em Containers

```bash
# Dentro do container backend
docker exec -it monitora-backend bash
docker exec -it monitora-backend python -m pytest

# Dentro do container postgres
docker exec -it monitora-postgres psql -U postgres -d monitora_dev

# Dentro do container redis
docker exec -it monitora-redis redis-cli

# Dentro do container frontend
docker exec -it monitora-frontend npm list
```

### Database Management

```bash
# Conectar ao BD via psql
docker exec -it monitora-postgres psql -U postgres -d monitora_dev

# Ver tabelas
\dt

# Ver usuários
SELECT * FROM users;

# Backup do BD
docker exec monitora-postgres pg_dump -U postgres monitora_dev > backup.sql

# Restaurar backup
docker exec -i monitora-postgres psql -U postgres monitora_dev < backup.sql

# Reset BD (limpar dados)
docker-compose down -v
docker-compose up -d postgres
docker exec monitora-postgres psql -U postgres -d monitora_dev < scripts/init-db.sql
```

### Rebuild

```bash
# Rebuild imagens sem cache
docker-compose build --no-cache backend

# Rebuild e reiniciar
docker-compose up -d --build
```

---

## 📊 Verificação de Saúde

### Verificar Status dos Services

```bash
# Ver status
docker-compose ps

# Resultado esperado:
# NAME                COMMAND             STATUS              PORTS
# monitora-postgres   postgres            Up (healthy)        5432
# monitora-redis      redis-server        Up (healthy)        6379
# monitora-backend    gunicorn...         Up (healthy)        8000
# monitora-frontend   npm run dev         Up                   5173
```

### Health Checks

```bash
# PostgreSQL
docker exec monitora-postgres pg_isready -U postgres

# Redis
docker exec monitora-redis redis-cli ping
# Resultado: PONG

# Backend
curl http://localhost:8000/health
# Resultado: {"status":"ok"}

# Frontend
curl http://localhost:5173
# Resultado: HTML content
```

---

## 🔑 Variáveis de Ambiente

### Arquivo: `.env.local`

Configurações locais para desenvolvimento:

```bash
# Database
DATABASE_HOST=postgres
DATABASE_PORT=5432
DATABASE_USER=postgres
DATABASE_PASSWORD=password
DATABASE_NAME=monitora_dev

# Redis
REDIS_ENABLED=true
REDIS_HOST=redis
REDIS_PORT=6379

# JWT
JWT_SECRET_KEY=your-secret-key-here

# APIs Externas
TELEGRAM_BOT_ENABLED=false
EXPRESSO_AUTH_ENABLED=false

# Logging
LOG_LEVEL=INFO
```

**Nota**: Este arquivo não deve ser commitado em produção!

---

## 🧪 Testar Endpoints

### Com curl

```bash
# Health check
curl http://localhost:8000/health

# Login (exemplo)
curl -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "password"
  }'

# Listar usuários
curl http://localhost:8000/api/users

# Listar localizações (com cache)
curl http://localhost:8000/api/locations/live
```

### Com Postman/Insomnia

```
1. Importar collection da API
2. Configurar base URL: http://localhost:8000
3. Testar endpoints
```

### Com Swagger UI

```
1. Acesse http://localhost:8000/docs
2. Clique "Try it out" em qualquer endpoint
3. Execute requests
```

---

## 🐛 Troubleshooting

### Porta já em uso

```bash
# Se porta 5173 (frontend) estiver em uso
lsof -i :5173
kill -9 <PID>

# Se porta 8000 (backend) estiver em uso
lsof -i :8000
kill -9 <PID>

# Se porta 5432 (postgres) estiver em uso
lsof -i :5432
kill -9 <PID>
```

### Container não inicia

```bash
# Ver logs detalhados
docker-compose logs backend

# Rebuild e reiniciar
docker-compose down
docker-compose up -d --build
```

### PostgreSQL não inicia

```bash
# Verificar logs
docker-compose logs postgres

# Remover volume e reiniciar
docker-compose down -v postgres
docker-compose up -d postgres
docker-compose up -d backend
```

### Redis problema de conexão

```bash
# Verificar Redis
docker exec monitora-redis redis-cli ping

# Remover volume e reiniciar
docker-compose down -v redis
docker-compose up -d redis
```

### Backend não conecta ao BD

```bash
# Verificar variáveis de ambiente
docker exec monitora-backend env | grep DATABASE

# Testar conexão PostgreSQL
docker exec monitora-backend python -c "import psycopg2; psycopg2.connect('host=postgres user=postgres password=password dbname=monitora_dev')"
```

### Frontend não carrega

```bash
# Verificar logs do frontend
docker-compose logs -f frontend

# Limpar cache e rebuild
docker-compose down frontend
rm -rf frontend/node_modules
docker-compose up -d --build frontend
```

---

## 💾 Persistência de Dados

### Volumes

Dados persistem automaticamente em:

```
postgres_data/    → PostgreSQL databases
redis_data/       → Redis snapshots
./logs/           → Application logs
./backend/        → Código (volume de desenvolvimento)
./frontend/       → Código (volume de desenvolvimento)
```

### Backup de Dados

```bash
# Backup PostgreSQL
docker exec monitora-postgres pg_dump -U postgres monitora_dev > backup_$(date +%Y%m%d).sql

# Backup Redis
docker exec monitora-redis redis-cli BGSAVE

# Backup completo de volumes
mkdir backups
docker run --rm \
  -v monitora_postgres_data:/data \
  -v $(pwd)/backups:/backup \
  alpine tar czf /backup/postgres_backup.tar.gz -C /data .
```

### Restore de Dados

```bash
# Restaurar PostgreSQL
docker exec -i monitora-postgres psql -U postgres monitora_dev < backup.sql

# Restaurar Redis
docker exec -it monitora-redis redis-cli < redis_backup.rdb

# Restaurar volumes
docker run --rm \
  -v monitora_postgres_data:/data \
  -v $(pwd)/backups:/backup \
  alpine tar xzf /backup/postgres_backup.tar.gz -C /data
```

---

## 📈 Performance & Optimization

### Limitar recursos por container

Editar `docker-compose.yml`:

```yaml
backend:
  # ... outras configurações
  deploy:
    resources:
      limits:
        cpus: '2'
        memory: 1G
      reservations:
        cpus: '1'
        memory: 512M
```

### Limpar espaço

```bash
# Remover containers parados
docker container prune -f

# Remover imagens não utilizadas
docker image prune -f

# Remover volumes não utilizados
docker volume prune -f

# Limpeza completa
docker system prune -a --volumes -f
```

---

## 🔐 Segurança (Desenvolvimento)

### NÃO fazer isto em produção:

- ❌ Usar credenciais padrão
- ❌ Expor portas sem firewall
- ❌ Debug=true em produção
- ❌ Volumes compartilhados de código
- ❌ Sem rate limiting
- ❌ Logs em stdout sem rotation

### Para Produção:

- ✅ Usar secrets management
- ✅ Firewall + VPN
- ✅ Debug=false
- ✅ Apenas binários, sem código
- ✅ Rate limiting ativo
- ✅ Log aggregation

---

## 📞 Quick Reference

```bash
# Iniciar tudo em um comando
bash docker-setup.sh up

# Ver status
docker-compose ps

# Ver logs em tempo real
docker-compose logs -f

# Parar tudo
docker-compose stop

# Reset completo (PERDER DADOS)
docker-compose down -v
bash docker-setup.sh up
```

---

## ✅ Checklist de Setup

- [ ] Docker instalado (`docker --version`)
- [ ] Docker Compose instalado (`docker-compose --version`)
- [ ] `.env.local` configurado
- [ ] `bash docker-setup.sh up` executado
- [ ] PostgreSQL respondendo (`docker-compose ps` mostra healthy)
- [ ] Redis respondendo (`docker exec monitora-redis redis-cli ping`)
- [ ] Backend respondendo (`http://localhost:8000/health`)
- [ ] Frontend carrega (`http://localhost:5173`)
- [ ] Swagger UI funciona (`http://localhost:8000/docs`)

---

## 🎉 Pronto!

```
✅ Ambiente local completo
✅ Database de testes pronto
✅ Cache Redis funcionando
✅ Backend com hot-reload
✅ Frontend com HMR
✅ Tudo integrado

Acesse: http://localhost:5173
API: http://localhost:8000/docs
```

---

**Duvidas?** Veja `docker-compose.yml` para detalhes técnicos.
