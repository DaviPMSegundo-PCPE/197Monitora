# 📦 Estrutura da Aplicação com Frontend + Backend

## 🎯 Visão Geral

Reorganizamos totalmente o projeto em uma estrutura profissional com:
- **Frontend**: Dashboard Vue.js 3 (Vite)
- **Backend**: API REST (FastAPI) + Bot Telegram (python-telegram-bot)
- **Database**: PostgreSQL (suporte a conexão remota em outra VM)
- **Infra**: Scripts de setup, migração e deployment

```
197Monitora/
│
├── 📊 frontend/                    ← Dashboard Vue.js
│   ├── src/
│   │   ├── components/            ← Componentes reutilizáveis
│   │   ├── pages/                 ← Páginas (Dashboard, Users, Settings)
│   │   ├── services/              ← Serviço de API (comunicação com backend)
│   │   ├── store/                 ← Estado global (Pinia/Vuex - futuro)
│   │   ├── main.js                ← Ponto de entrada
│   │   └── App.vue                ← Componente raiz
│   ├── index.html                 ← HTML base
│   ├── vite.config.js             ← Configuração Vite
│   ├── package.json               ← Dependências Node
│   ├── .env.example               ← Exemplo de variáveis
│   └── .gitignore
│
├── 🔧 backend/                     ← API + Bot
│   ├── src/
│   │   ├── bot/                   ← Bot Telegram
│   │   │   ├── telegram_bot.py    ← Classe principal
│   │   │   └── handlers.py        ← Handlers específicos
│   │   ├── api.py                 ← REST API (FastAPI)
│   │   ├── user/                  ← Gerenciar usuários
│   │   ├── location/              ← Gerenciar localização
│   │   ├── database/              ← Camada de persistência
│   │   │   ├── postgresql_manager.py ← Manager PostgreSQL ⭐ NOVO
│   │   │   └── db_manager.py      ← Mock para compatibilidade
│   │   └── utils/                 ← Config, logger
│   ├── main.py                    ← Iniciar Bot Telegram
│   ├── requirements.txt           ← Dependências Python
│   ├── requirements-dev.txt       ← Dev dependencies
│   └── .env.example
│
├── 🗄️ infra/                      ← Infraestrutura
│   ├── migrate_data.py            ← Migração SQLite → PostgreSQL
│   ├── docker-compose.yml         ← BD PostgreSQL (para dev)
│   └── nginx.conf                 ← Config Nginx (futuro)
│
├── 📄 .env                        ← Configurações (git ignore)
├── .env.production                ← Exemplo de produção
├── setup_production.sh            ← Setup para VM única
├── setup.sh                       ← Setup antigo (compatibilidade)
├── .gitignore                     ← Padrões Git
├── README.md                      ← Documentação
├── INSTALLATION.md                ← Guia de instalação
├── ARCHITECTURE.md                ← Design técnico
├── STRUCTURE.md                   ← Este arquivo
├── Dockerfile                     ← (histórico)
└── docker-compose.yml             ← (histórico)
```

---

## 🌐 Frontend (Vue.js 3 + Vite)

### Estrutura de Pastas

```
frontend/src/
├── components/            ← Componentes reutilizáveis
│   ├── Header.vue
│   ├── Sidebar.vue
│   ├── LocationMap.vue
│   └── UserCard.vue
│
├── pages/                 ← Páginas/Views
│   ├── Dashboard.vue      ← Dashboard principal
│   ├── Users.vue          ← Lista de usuários
│   ├── UserDetail.vue     ← Detalhes do usuário + mapa
│   └── Settings.vue       ← Configurações
│
├── services/              ← Serviços/APIs
│   ├── api.js            ← Cliente HTTP (Axios)
│   └── auth.js           ← Autenticação (futuro)
│
├── store/                 ← Estado Global
│   ├── modules/
│   ├── index.js
│   └── mutations.js
│
├── App.vue               ← Componente raiz
│   (Navbar + Router + Footer)
│
└── main.js               ← Inicialização (Vue + Router)
```

### Pages Implementadas

| Page | Descrição |
|------|-----------|
| **Dashboard** | Visão em tempo real com usuários ativos e sessões |
| **Users** | Lista completa de usuários com status |
| **UserDetail** | Detalhes do usuário + histórico de localização + mapa |
| **Settings** | Status da API, BD, informações do sistema |

### Como Comunicar com Backend

```javascript
// Em qualquer componente Vue
import api from '@/services/api.js'

// Obter usuários
const users = await api.getUsers()

// Obter localização recente
const location = await api.getLatestLocation(userId)

// Obter histórico
const history = await api.getLocationHistory(userId, 24)
```

### Build e Deploy

```bash
# Desenvolvimento
cd frontend
npm run dev            # Abre http://localhost:5173

# Produção
npm run build          # Gera dist/
```

---

## 🔌 Backend (FastAPI + Python-Telegram-Bot)

### Estrutura

```
backend/src/
├── api.py              ← ⭐ REST API FastAPI
│                        (Substitui handlers.py)
├── bot/
│   ├── telegram_bot.py ← Bot Telegram continua funcionando
│   └── handlers.py
│
├── user/
│   ├── user_model.py   ← Modelo User
│   └── user_manager.py ← Gerenciar usuários
│
├── location/
│   ├── location_service.py ← Modelo Location
│   └── location_manager.py ← Gerenciar localização
│
├── database/
│   ├── postgresql_manager.py ← ⭐ NOVO: PostgreSQL Manager
│   ├── db_manager.py         ← SQLite (histórico)
│   └── __init__.py
│
└── utils/
    ├── config.py       ← Configurações (agora com BD remoto)
    └── logger.py       ← Logging
```

### Endpoints da REST API

Documentação automatica em: `http://localhost:8000/docs` (Swagger)

```
GET  /                          ← Health check básico
GET  /health                    ← Health detalhado

GET  /api/users                 ← Listar todos os usuários
GET  /api/users/{id}            ← Obter usuário por ID
GET  /api/users/telegram/{id}   ← Obter por Telegram ID

GET  /api/locations/latest/{user_id}      ← Última localização
GET  /api/locations/history/{user_id}     ← Histórico

GET  /api/permissions/{user_id}           ← Permissões do usuário
POST /api/permissions/{user_id}/{auth_id} ← Conceder permissão
DELETE /api/permissions/{user_id}/{auth_id}

GET  /api/sessions/{user_id}    ← Sessões ativas
```

### Como Rodar

```bash
# Terminal 1: Bot Telegram
cd backend
source venv/bin/activate
python main.py

# Terminal 2: REST API
cd backend
source venv/bin/activate
uvicorn src.api:app --host 0.0.0.0 --port 8000 --reload
```

---

## 🗄️ Banco de Dados: PostgreSQL

### Por que PostgreSQL?

✅ Suporta conexão remota (VM diferente)  
✅ Melhor para produção que SQLite  
✅ Pool de conexões automático  
✅ Índices e otimizações built-in  

### Configuração

Em `.env`:

```ini
DATABASE_TYPE=postgresql
DATABASE_HOST=192.168.1.50      # Pode ser IP externo
DATABASE_PORT=5432
DATABASE_USER=monitora
DATABASE_PASSWORD=senha_segura
DATABASE_NAME=monitora_db
```

### Tabelas

| Tabela | Descrição |
|--------|-----------|
| `users` | Usuários cadastrados |
| `locations` | Histórico de GPS |
| `location_permissions` | Permissões de acesso |
| `active_sessions` | Sessões de monitoramento |
| `action_logs` | Auditoria |

### Inferência de Conexão Remota

```
Máquina 1 (Frontend + Backend)
    ↓ TCP:5432
Máquina 2 (PostgreSQL)
    ← Banco de dados

O manager PostgreSQL mantém pool de conexões
automaticamente conectado ao servidor remoto
```

---

## 🚀 Setup e Deploy

### Setup Rápido (VM Única)

```bash
# Clone/abra o projeto
cd /home/davi/projetos/197Monitora

# Execute setup
bash setup_production.sh

# Edite .env com suas credenciais

# Inicie tudo
source backend/venv/bin/activate
python backend/main.py &
uvicorn backend.src.api:app --host 0.0.0.0 --port 8000 &
cd frontend && npm run dev
```

### Setup de Produção (BD remoto)

1. **Configure Máquina 1 (App)**
   ```bash
   # Backend + Frontend roda aqui
   bash setup_production.sh
   ```

2. **Configure Máquina 2 (BD)**
   ```bash
   # Instale PostgreSQL
   sudo apt install postgresql postgresql-contrib
   
   # Crie usuário e BD
   sudo -u postgres createuser monitora
   sudo -u postgres createdb -O monitora monitora_db
   ```

3. **Edite `.env` em Máquina 1**
   ```ini
   DATABASE_HOST=192.168.1.50  # IP da Máquina 2
   ```

4. **Rodar**
   ```bash
   # Máquina 1
   cd backend && source venv/bin/activate
   python main.py &
   uvicorn src.api:app --host 0.0.0.0 --port 8000 &
   cd ../frontend && npm run dev
   ```

---

## 📊 Fluxo de Dados

```
USUÁRIO (Telegram)
    ↓
Bot Telegram (telegram_bot.py)
    ↓
LocationManager.save_location()
    ↓
PostgreSQL (remoto)
    ↓ (também salvo)
    ← (consultas)
Frontend (via Axios)
    ↓
REST API (api.py / FastAPI)
    ↓
Dashboard Vue.js
    ↓
USUÁRIO (Browser)
```

---

## 🔄 Migração de SQLite→PostgreSQL

```bash
# Backup SQLite primeiro!
cp data/monitora.db data/monitora.db.backup

# Migrate
python infra/migrate_data.py

# Seguir instruções interativas
```

---

## 🧬 Arquitetura em Camadas

```
┌─────────────────────────────────────────────┐
│  Vue.js 3 (Dashboard)                       │ ← Frontend
├─────────────────────────────────────────────┤
│  Axios (Client HTTP)                        │
├─────────────────────────────────────────────┤
│  FastAPI REST API                           │ ← Backend
├─────────────────────────────────────────────┤
│  Bot Telegram + Managers                    │
├─────────────────────────────────────────────┤
│  PostgreSQL Manager (Pool de conexões)      │ ← Acesso a Dados
├─────────────────────────────────────────────┤
│  PostgreSQL (VM remota ou localhost)        │ ← BD
└─────────────────────────────────────────────┘
```

---

## 📝 Variáveis de Ambiente

### Backend

```ini
# .env (root do projeto)
TELEGRAM_BOT_TOKEN=...
DATABASE_HOST=localhost  # ← Mude para IP em produção
DATABASE_PORT=5432
DATABASE_USER=monitora
DATABASE_PASSWORD=...
DATABASE_NAME=monitora_db
API_HOST=0.0.0.0         # Aceitar conexões externas
API_PORT=8000
```

### Frontend

```ini
# frontend/.env
VITE_API_URL=http://localhost:8000/api
VITE_DB_HOST=localhost
VITE_DB_PORT=5432
```

---

## 🐳 Docker (Opcional)

Para desenvolvimento rápido com PostgreSQL:

```bash
docker-compose up              # Sobe PostgreSQL
python infra/migrate_data.py   # Migra dados
bash setup_production.sh       # Setup completo
```

---

## ✅ Checklist de Deploy

- [ ] Git: `.env` adicionado ao `.gitignore`
- [ ] BD: PostgreSQL instalado e acessível
- [ ] Backend: `python main.py` rodando
- [ ] Backend: `uvicorn src.api:app --host 0.0.0.0` rodando
- [ ] Frontend: `npm run build` gerou `dist/`
- [ ] Frontend: Nginx/Apache servindo `frontend/dist/`
- [ ] Proxy: Configurado para `/api` → `http://localhost:8000/api`
- [ ] Testes: `/health` retorna `healthy`
- [ ] Testes: Dashboard carrega usuários

---

## 🎓 Próximas Melhorias

- [ ] Autenticação (JWT)
- [ ] Websocket para atualizações em tempo real
- [ ] Mapa interativo (Leaflet)
- [ ] Gráficos de heatmap
- [ ] Notificações push
- [ ] Dark mode
- [ ] Multiidioma

---

## 📞 Troubleshooting

### "API não conecta com BD"

```bash
# Verificar conexão PostgreSQL
psql -h 192.168.1.50 -U monitora -d monitora_db

# Checar pool em api.py
# Aumentar se necessário: SimpleConnectionPool(1, 20)
```

### "Frontend não consegue chamar API"

```javascript
// Verificar CORS em api.py
# Deve estar configurado:
CORSMiddleware(
    allow_origins=["*"],  # Em produção: especificar domínios
)
```

### "PostgreSQL em outra VM não conecta"

```bash
# Verificar firewall na máquina do BD
sudo ufw allow 5432/tcp

# Verificar se PostgreSQL escuta em todas interfaces
# /etc/postgresql/*/main/postgresql.conf
listen_addresses = '*'

# Então no pg_hba.conf permitir a máquina:
host    monitora_db    monitora    192.168.1.0/24    md5
```

---

**Estrutura pronta para escala!** 🚀
