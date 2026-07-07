# 🚀 Primeiros Passos - Docker Local (5 minutos)

**Status**: ✅ Pronto para iniciar  
**Tempo de Setup**: ~5 minutos  
**Requisitos**: Docker + Docker Compose

---

## ⚡ Iniciar em 5 Passos

### 1️⃣ Verificar Docker

```bash
docker --version
# Esperado: Docker version 24.0.0 (ou mais recente)

docker-compose --version
# Esperado: Docker Compose version v2.20.0 (ou mais recente)
```

**Não tem Docker?**  
→ [Download Docker Desktop](https://www.docker.com/products/docker-desktop)

---

### 2️⃣ Executar Setup Script

```bash
# Na raiz do projeto
cd /home/davi/projetos/197Monitora

# Executar script de setup
bash docker-setup.sh up
```

**O que faz o script:**
- ✅ Verifica Docker/Docker Compose
- ✅ Cria arquivo `.env.local`
- ✅ Gera `JWT_SECRET_KEY` seguro
- ✅ Builda imagens Docker
- ✅ Inicia todos os containers
- ✅ Aguarda services ficarem prontos

---

### 3️⃣ Aguardar Status `ready`

Você verá isto no terminal:

```
🐳 Setup Docker Local 197 Monitora

✅ Docker: Docker version 24.0.0, build abcdef
✅ Docker Compose: Docker Compose version v2.28.0
✅ .env.local encontrado
✅ JWT_SECRET_KEY gerado
ℹ️  Buildando backend...
ℹ️  Buildando frontend...
✅ Imagens buildadas com sucesso
ℹ️  Iniciando containers...
✅ Containers iniciados

ℹ️  Aguardando services ficarem prontos...
✅ PostgreSQL ready
✅ Redis ready
✅ Backend ready
```

---

### 4️⃣ Acessar URLs

Quando ver "Backend ready", abra em seu navegador:

```
🎨 Frontend:  https://localhost:5173
🐍 API:       https://localhost:8000/docs
📊 Dashboard: https://localhost:5173
```

---

### 5️⃣ Testando API

#### Opção A: Swagger UI (Mais fácil)
```
1. Acesse http://localhost:8000/docs
2. Expanda um endpoint (ex: GET /health)
3. Clique "Try it out"
4. Clique "Execute"
```

#### Opção B: Terminal
```bash
# Health check
curl http://localhost:8000/health

# Resposta esperada:
# {"status":"ok"}

# API Docs
curl http://localhost:8000/docs
```

---

## 🔍 Verificar Status

### Ver Containers Rodando

```bash
docker-compose ps
```

Resultado esperado:
```
NAME                COMMAND             STATUS              PORTS
monitora-postgres   postgres            Up (healthy)        5432
monitora-redis      redis-server        Up (healthy)        6379
monitora-backend    gunicorn...         Up (healthy)        8000
monitora-frontend   npm run dev         Up                   5173
monitora-bot        python main.py      Up                   (no ports)
```

### Ver Logs

```bash
# Todos os logs
docker-compose logs

# Backend apenas
docker-compose logs backend

# Tempo real (recommended)
docker-compose logs -f
```

---

## 🧪 Testar Endpoints

### 1. Health Check
```bash
curl http://localhost:8000/health
# Resposta: {"status":"ok"}
```

### 2. Listar Usuários (sem autenticação requirida em dev)
```bash
curl http://localhost:8000/api/users
```

### 3. Testar Autenticação
```bash
# Login
curl -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "your_password"
  }'
```

---

## 📊 Acessar Database

### Via psql CLI

```bash
# Conectar ao banco
psql -h localhost -U postgres -d monitora_dev
# Password: password

# Ver tabelas
\dt

# Consulta de exemplo
SELECT * FROM users LIMIT 5;
```

### Via Terminal Docker

```bash
docker exec -it monitora-postgres psql -U postgres -d monitora_dev

# Help
\?

# Listar tabelas
\dt

# Ver usuários
SELECT id, username, email, is_active FROM users;
```

### Via Cliente SQL

Se tiver DBeaver, pgAdmin, etc:
- Host: `localhost`
- Port: `5432`
- User: `postgres`
- Password: `password`
- Database: `monitora_dev`

---

## 🔴 Redis

### Verificar Cache

```bash
# Conectar
docker exec -it monitora-redis redis-cli

# Ver todas as keys
KEYS *

# Ver conteúdo de uma key
GET "locations:live"

# Sair
exit
```

---

## 📁 Estrutura de Dados

### Onde os dados são armazenados

```
/home/davi/projetos/197Monitora
├── postgres_data/        ← Database PostgreSQL (persistente)
├── redis_data/           ← Cache Redis (persistente)
├── logs/                 ← Logs da aplicação
├── backend/              ← Código backend (volume)
├── frontend/             ← Código frontend (volume)
└── docker-compose.yml    ← Configuração dos containers
```

**Importante**: Dados em `postgres_data/` e `redis_data/` persistem entre restarts!

---

## 🛑 Parar Serviços

### Parar mantendo dados
```bash
docker-compose stop
```

Dados persistem. Para reiniciar:
```bash
docker-compose start
```

### Parar removendo containers (manter dados)
```bash
docker-compose down
```

Para reiniciar:
```bash
docker-compose up -d
```

### Remover TUDO (limpar dados)
```bash
docker-compose down -v
```

⚠️ Isto **remove todos os dados** de PostgreSQL e Redis!

---

## 🔄 Restartar Um Serviço

```bash
# Reiniciar um serviço específico
docker-compose restart backend

# Rebuild e reiniciar
docker-compose up -d --build backend

# Ver logs após restart
docker-compose logs -f backend
```

---

## 🆘 Se Algo Não Funcionar

### Backend não conecta ao database

```bash
# Verificar se PostgreSQL está rodando
docker-compose ps postgres

# Ver logs do postgres
docker-compose logs postgres

# Testar conexão manualmente
docker exec -it monitora-postgres psql -U postgres -d monitora_dev -c "SELECT 1"
```

### Frontend não carrega

```bash
# Ver logs
docker-compose logs frontend

# Reiniciar
docker-compose restart frontend

# Limpar cache npm
docker-compose down frontend
rm -rf frontend/node_modules
docker-compose up -d --build frontend
```

### API retorna erro 500

```bash
# Ver logs do backend
docker-compose logs -f backend

# Atualizar código? Restart o backend
docker-compose restart backend
```

### Porta já em uso

```bash
# Verificar qual processo está usando a porta
lsof -i :8000      # Backend
lsof -i :5173      # Frontend
lsof -i :5432      # Database
lsof -i :6379      # Redis

# Matar processo (Linux/Mac)
kill -9 <PID>
```

---

## ⚙️ Editar Configurações

### Mudar Credenciais do Database

1. Editar `.env.local`:
```bash
DB_USER=novo_user
DB_PASSWORD=nova_senha
```

2. Remover dados antigos:
```bash
docker-compose down -v postgres
```

3. Reiniciar:
```bash
docker-compose up -d
```

### Mudar Porta do Frontend/Backend

1. Editar `docker-compose.yml`:
```yaml
backend:
  ports:
    - '8001:8000'  # Externa:Interna

frontend:
  ports:
    - '5174:5173'  # Muda de 5173 para 5174
```

2. Restart:
```bash
docker-compose restart
```

---

## 📚 Próximos Passos

### Depois do primeiro teste:

- [ ] Verificar se todos containers estão rodando: `docker-compose ps`
- [ ] Testar API em http://localhost:8000/docs
- [ ] Acessar frontend em http://localhost:5173
- [ ] Conectar ao database e verificar tabelas
- [ ] Ler [DOCKER_LOCAL_SETUP.md](DOCKER_LOCAL_SETUP.md) para mais detalhes

---

## 🧑‍💻 Fazer Alterações de Código

### Backend (Python)

```bash
# 1. Editar código em backend/src/
# 2. Backend recarrega automaticamente (hot reload)
# 3. Verificar logs
docker-compose logs -f backend
```

### Frontend (Vue.js)

```bash
# 1. Editar código em frontend/src/
# 2. Frontend recarrega automaticamente (HMR)
# 3. Verificar em http://localhost:5173
```

### Database (Adicionar migração)

```bash
# Se criou migration nova, executar:
docker exec monitora-backend alembic upgrade head

# Ou via container:
docker compose exec backend bash
python -m alembic upgrade head
```

---

## 💡 Dicas & Tricks

### Ver tudo em tempo real
```bash
docker-compose logs -f --tail=50
```

### Executar comando dentro do container
```bash
# Backend
docker-compose exec backend python -m pytest

# Frontend
docker-compose exec frontend npm run build

# Database
docker-compose exec postgres psql -U postgres -d monitora_dev
```

### Copiar arquivo para container
```bash
docker cp arquivo.txt monitora-backend:/app/arquivo.txt
```

### Copiar arquivo de container
```bash
docker cp monitora-backend:/app/arquivo.txt ./arquivo.txt
```

---

## ✅ Checklist Rápida

- [ ] Docker instalado
- [ ] Docker Compose instalado
- [ ] Executou `bash docker-setup.sh up`
- [ ] Todos containers com status `Up`
- [ ] Health check passou
- [ ] Frontend carrega em http://localhost:5173
- [ ] API responde em http://localhost:8000/health
- [ ] Database conecta

---

## 🎉 Tudo Pronto!

```
✅ Environment local 100% funcional
✅ Database pronto para testes
✅ Frontend rodando
✅ Backend respondendo
✅ Redis cacheando

Próximo passo: Testar & Desenvolver!
```

---

**Tempo total**: ~5 minutos  
**Pronto?** → Execute: `bash docker-setup.sh up`
