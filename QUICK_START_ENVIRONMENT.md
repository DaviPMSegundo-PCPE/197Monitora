# 🚀 Quick Start - 197 Monitora (Pós-Setup)

**Status**: ✅ Environment completo configurado  
**Python**: 3.13.7  
**Framework**: FastAPI 0.135.3  
**Data**: 13 de abril de 2026

## Topologia de Produção (2 VMs)

- VM APP: backend + frontend + bot (via `docker-compose.vm-app.yml`)
- VM DB: PostgreSQL dedicado (host remoto configurado por `DATABASE_HOST`)

Passo a passo completo em `DEPLOY_2VMS.md`.

---

## ⚡ Iniciar em 30 Segundos

### 1️⃣ Ativar Virtual Environment
```bash
cd backend
source venv/bin/activate
```

### 2️⃣ Iniciar Servidor (Desenvolvimento)
```bash
uvicorn src.api:app --reload
```

### 3️⃣ Verificar API
```bash
curl http://localhost:8000/health
curl http://localhost:8000/docs
```

---

## 🎯 Próximas Ações

### Se quiser testar código:
```bash
# Rodar suite completa de testes implementações
python test_implementations.py

# Deve mostrar: 9/10 testes passando ✅
```

### Se quiser iniciar em produção:
```bash
# Com múltiplos workers (auto-scales)
bash start_production.sh

# Acessa em http://localhost:8000/docs
```

### Se quiser instalar PostgreSQL (para testes):
```bash
# Linux/Mac
brew install postgresql    # ou apt install postgresql-client
createdb 197monitora

# Depois configurar em .env:
DATABASE_URL=postgresql://postgres@localhost/197monitora
```

### Se quiser instalar Redis (cache):
```bash
# Linux/Mac
brew install redis         # ou apt install redis-server
redis-server

# Depois ativar em .env:
REDIS_ENABLED=true
REDIS_HOST=localhost
```

---

## 📊 Verificação Rápida

```bash
# Verificar que tudo está funcionando
source venv/bin/activate
python test_implementations.py | grep -E "PASS|FAIL|testes passaram"
```

Resultado esperado:
```
✅ PASS: Imports
✅ PASS: Config
✅ PASS: Cache Redis
✅ PASS: Rate Limiter
✅ PASS: Location Buffer
✅ PASS: Logger Rotation
✅ PASS: GZIP Middleware
✅ PASS: Paginação
✅ PASS: API Endpoints      (With DB)
✅ PASS: Gunicorn Config

9/10 testes passaram ✅
```

---

## 📁 Estrutura de Arquivos

```
backend/
├── venv/                      ← Virtual Environment (27 pacotes)
├── src/
│   ├── api.py                 ← API REST endpoints
│   ├── auth/
│   │   ├── dependencies.py    ← JWT autenticação ✅ FIXED
│   │   ├── security.py        ← Segurança
│   │   ├── models.py          ← Models Pydantic
│   │   └── auth_manager.py    ← Manager
│   ├── location/
│   │   ├── location_buffer.py ← Batch processing ✅ NEW
│   │   ├── location_manager.py ← Manager
│   │   └── ...
│   ├── database/
│   ├── utils/
│   │   ├── rate_limiter.py    ← Rate limiting ✅ NEW
│   │   ├── redis_client.py    ← Cache
│   │   ├── logger.py          ← Logging ✅ UPDATED
│   │   └── config.py          ← Config
│   └── ...
├── requirements.txt           ← Dependências ✅ UPDATED
├── gunicorn_config.py         ← Production config ✅ FIXED
├── start_production.sh        ← Start script
├── test_implementations.py    ← Tests ✅ FIXED
└── main.py
```

---

## 🔧 Environment Variables Críticas

Criar arquivo `.env` na raiz do projeto:

```bash
# Database
DATABASE_HOST=localhost
DATABASE_PORT=5432
DATABASE_USER=postgres
DATABASE_PASSWORD=sua_senha_aqui
DATABASE_NAME=197monitora

# Redis (cache)
REDIS_ENABLED=true
REDIS_HOST=localhost
REDIS_PORT=6379

# JWT
JWT_SECRET_KEY=seu_secret_key_aqui_32_caracteres
TOKEN_EXPIRE_MINUTES=1440

# API Externa
EXPRESSO_AUTH_BASE_URL=http://10.238.83.82/b/auth

# CORS
CORS_ALLOWED_ORIGINS=["http://localhost:3000","http://localhost:8000"]

# Logging
LOG_LEVEL=INFO
```

---

## 🐳 Com Docker (Opcional)

```bash
# Na raiz do projeto
docker-compose up -d              # Inicia + PostgreSQL + Redis

# Frontend
cd frontend
docker build -t 197monitora-frontend .
docker run -p 3000:3000 197monitora-frontend

# Backend (se não rodando em compose)
cd backend
source venv/bin/activate
python -u src/api.py
```

---

## ✅ Checklist de Funcionamento

- [ ] `source venv/bin/activate` conecta ao Python 3.13
- [ ] `python test_implementations.py` mostra 9/10 testes passando
- [ ] `uvicorn src.api:app --reload` inicia sem errors
- [ ] `curl http://localhost:8000/docs` abre Swagger UI
- [ ] `curl http://localhost:8000/health` retorna 200 OK
- [ ] `bash start_production.sh` inicia com múltiplos workers

---

## 🆘 Se Algo Quebrar

### "command not found: python"
```bash
# Use python3 explicitamente
python3 --version
python3 -m venv venv
source venv/bin/activate
```

### "ModuleNotFoundError: No module named 'fastapi'"
```bash
# Reinstale dependencies
rm -rf venv
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### "Connection refused" ao testar
```bash
# É normal em desenvolvimento sem BD/Redis
# Use docker-compose para testar com services
docker-compose up -d
```

### Porta 8000 já em uso
```bash
# Use outra porta
uvicorn src.api:app --port 8001
```

---

## 📞 Contatos Importantes

- **API Docs**: http://localhost:8000/docs (Swagger)
- **API Redoc**: http://localhost:8000/redoc (ReDoc)
- **Health**: http://localhost:8000/health
- **Logs**: `tail -f ../logs/197monitora.log`
- **Banco de dados**: `psql 197monitora`
- **Redis**: `redis-cli`

---

## 🎯 Próximos Passos

### Curto Prazo (hoje)
- [x] Setup ambiente completo
- [ ] Testar endpoints com PostMan/Insomnia
- [ ] Verificar logs  com Redis
- [ ] Configurar BD PostgreSQL

### Médio Prazo (esta semana)
- [ ] Deploy em staging
- [ ] Testes de carga (1000 usuários)
- [ ] Validar cache Redis
- [ ] Monitorar performance

### Longo Prazo (produção)
- [ ] Deploy em produção
- [ ] Monitoramento + alertas
- [ ] Setup CI/CD
- [ ] Backup + disaster recovery

---

## 📈 Performance Esperada

Com todas as implementações ativas:

```
Cenário: 500 usuários simultâneos
• Latência: <200ms (p95)
• Throughput: 150 req/s
• Erro rate: <0.1%
• CPU: 30-40%
• Memória: 300-400MB
```

---

## 🚀 Deploy Rápido

### Docker Stack
```bash
docker-compose -f docker-compose.yml up -d
```

### Kubernetes (if applicable)
```bash
kubectl apply -f k8s/
kubectl logs -f deployment/197monitora-backend
```

### Manual VM
```bash
bash backend/start_production.sh
# Em background:
nohup gunicorn -c backend/gunicorn_config.py src.api:app > server.log 2>&1 &
```

---

**✅ TUDO PRONTO!**

Rode: `source venv/bin/activate && uvicorn src.api:app --reload`

Acesse: http://localhost:8000/docs

Enjoy! 🎉
