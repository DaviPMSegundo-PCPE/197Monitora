# 🚀 Quick Start - Novo Setup Frontend + Backend + PostgreSQL

## ⚡ Início Rápido (5 minutos)

### 1️⃣ Pré-requisitos

```bash
✓ Python 3.8+
✓ Node.js 16+
✓ PostgreSQL 12+ (local ou remoto)
✓ Git
```

### 2️⃣ Setup Automático

```bash
cd /home/davi/projetos/197Monitora

# Execute script de setup (cria venv, instala deps, etc)
bash setup_production.sh

# Edite arquivo .env com suas credenciais
cp .env.production .env
nano .env  # Editar TELEGRAM_BOT_TOKEN, DATABASE_HOST, etc
```

### 3️⃣ Configure PostgreSQL

**Opção A: PostgreSQL Local**
```bash
# Ubuntu/Debian
sudo apt install postgresql postgresql-contrib

# Crie usuário e banco
sudo -u postgres psql
postgres=# CREATE USER monitora WITH PASSWORD 'sua_senha';
postgres=# CREATE DATABASE monitora_db OWNER monitora;
postgres=# \q
```

**Opção B: PostgreSQL Remoto (outra VM)**
```bash
# Na máquina com BD:
# 1. PostgreSQL escuta em todas interfaces
#    /etc/postgresql/*/main/postgresql.conf
#    listen_addresses = '*'

# 2. Permitir conexão no firewall
#    /etc/postgresql/*/main/pg_hba.conf
#    host  monitora_db  monitora  192.168.1.0/24  md5

# 3. Edite .env na máquina da aplicação:
DATABASE_HOST=192.168.1.50  # IP do servidor BD
```

### 4️⃣ Rode Aplicação

```bash
# Terminal 1: Backend + Bot Telegram
cd backend
source venv/bin/activate
python main.py

# Terminal 2: REST API
cd backend
source venv/bin/activate
uvicorn src.api:app --host 0.0.0.0 --port 8000

# Terminal 3: Frontend
cd frontend
npm run dev
```

### 5️⃣ Acesse

- **Dashboard**: http://localhost:5173
- **API Docs**: http://localhost:8000/docs
- **Telegram**: Procure seu bot

---

## 📊 Estrutura Nova

```
197Monitora/
├── backend/           ← API Python + Bot Telegram
│   ├── src/
│   │   ├── api.py                    ← REST API (FastAPI)
│   │   ├── database/postgresql_manager.py  ← PostgreSQL
│   │   └── ...
│   └── requirements.txt
│
├── frontend/          ← Dashboard Vue.js
│   ├── src/
│   │   ├── pages/    ← Dashboard, Users, Settings
│   │   ├── services/ ← Comunicação com API
│   │   └── ...
│   └── package.json
│
└── infra/            ← Deployment
    └── migrate_data.py  ← Migrar SQLite→PostgreSQL
```

---

## 🔄 Migração SQLite → PostgreSQL

Se tem dados no SQLite antigo:

```bash
# 1. Backup (segurança)
cp data/monitora.db data/monitora.db.backup

# 2. Migrar
python infra/migrate_data.py

# 3. Seguir instruções
```

---

## 🌐 Frontend - Principais Features

### Pages

| Page | Função |
|------|--------|
| Dashboard | Usuários ativos + status API |
| Users | Lista e gerenciar usuários |
| UserDetail | Detalhes + histórico + mapa |
| Settings | Configurações e status |

### Chamar API

```javascript
// Em qualquer componente
import api from '@/services/api.js'

// Listar usuários
const users = await api.getUsers()

// Obter localização recente
const loc = await api.getLatestLocation(userId)

// Obter histórico
const hist = await api.getLocationHistory(userId, 24)
```

---

## 🔌 Backend - REST API

### Rotas Implementadas

```
GET  /health                          ← Health check
GET  /api/users                       ← Listar usuários
GET  /api/users/{id}                  ← Detalhes do usuário
GET  /api/locations/latest/{user_id}  ← Última localização
GET  /api/locations/history/{user_id} ← Histórico (últimas N horas)
```

Documentação interativa: http://localhost:8000/docs (Swagger)

### Como Adicionar Novos Endpoints

```python
# Em backend/src/api.py

@app.post("/api/novo-endpoint", tags=["NomeCategoria"])
async def novo_endpoint(param: str):
    """Documentação aqui"""
    # Implementar
    return {"resultado": "sucesso"}
```

---

## 🗄️ Banco de Dados

### Conexão Remota

Em `.env`:

```ini
DATABASE_HOST=192.168.1.50  # IP da máquina com PostgreSQL
DATABASE_PORT=5432
DATABASE_USER=monitora
DATABASE_PASSWORD=sua_senha
DATABASE_NAME=monitora_db
```

Backend automaticamente:
- ✅ Conecta ao host especificado
- ✅ Cria pool de conexões
- ✅ Retry automático se BD cair
- ✅ Suporta múltiplas conexões simultâneas

### Tabelas

```sql
users                    ← Usuários
locations                ← GPS em tempo real
location_permissions     ← Quem pode ver quem
active_sessions          ← Monitoramento ativo
action_logs              ← Auditoria
```

---

## 🎯 Fluxo Completo

```
1. Usuário envia /start no Telegram
   ↓
2. Bot Telegram recebe (telegram_bot.py)
   ↓
3. Usuário autoriza localização
   ↓
4. Bot salva em PostgreSQL (via PostgreSQLManager)
   ↓
5. Frontend consulta via API (axios → api.py)
   ↓
6. Dashboard mostra localização em tempo real
```

---

## 📦 Arquivos Importantes

| Arquivo | Descrição |
|---------|-----------|
| `.env` | Configurações (não fazer push!) |
| `.env.production` | Exemplo para produção |
| `backend/src/database/postgresql_manager.py` | Manager PostgreSQL ⭐ NOVO |
| `backend/src/api.py` | REST API ⭐ NOVO |
| `frontend/src/services/api.js` | Client HTTP |
| `infra/migrate_data.py` | Migração de dados |
| `setup_production.sh` | Setup automático |

---

## 🐛 Troubleshooting

### "Port 8000 já em uso"

```bash
# Encontrar o processo
lsof -i :8000

# Matar
kill -9 PID

# Ou usar porta diferente
uvicorn src.api:app --port 8001
```

### "PostgreSQL refused connection"

```bash
# Verificar se está rodando
sudo systemctl status postgresql

# Iniciar se necessário
sudo systemctl start postgresql

# Ou Docker
docker-compose up  # Levanta BD no Docker
```

### "Frontend não conecta com API"

```bash
# Verificar CORS está habilitado em api.py
# Verificar URL em frontend/src/services/api.js

# Debug no console do navegador
const response = await fetch('http://localhost:8000/api/health')
console.log(await response.json())
```

### "BD remota não conecta"

```bash
# Testar conexão manualmente
python -c "
import psycopg2
conn = psycopg2.connect(
    host='192.168.1.50',
    user='monitora',
    password='senha',
    database='monitora_db'
)
print('Conectado!')
"
```

---

## ✅ Checklist

- [ ] PostgreSQL rodando (local ou remoto)
- [ ] Backend `python main.py` iniciado
- [ ] API `uvicorn src.api:app` iniciada
- [ ] Frontend `npm run dev` iniciado
- [ ] Dashboard carrega em http://localhost:5173
- [ ] API docs disponíveis em http://localhost:8000/docs
- [ ] Bot Telegram responde a `/start`

---

## 📖 Documentação

Arquivos para ler:

1. [STRUCTURE.md](STRUCTURE.md) - Estrutura completa do projeto
2. [ARCHITECTURE.md](ARCHITECTURE.md) - Design técnico
3. [INSTALLATION.md](INSTALLATION.md) - Guia detalhado
4. [README.md](README.md) - Visão geral

---

**Pronto para usar! 🎉**

Dúvidas? Consulte os arquivos `.md` na raiz do projeto.
