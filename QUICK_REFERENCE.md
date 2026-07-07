# 🎯 Quick Reference - Estrutura do Projeto

## 📊 Visualização da Estrutura

```
197Monitora/
│
├── 📖 DOCUMENTAÇÃO (Comece aqui!)
│   ├── README.md                  ← Visão geral
│   ├── QUICK_START.md             ← Comece em 5 min
│   ├── INSTALLATION.md            ← Guia completo
│   ├── ARCHITECTURE.md            ← Design técnico
│   ├── PROJECT_SUMMARY.md         ← Resumo do projeto
│   ├── EXTENSIONS.md              ← Recursos futuros
│   ├── CHANGELOG.md               ← Histórico
│   └── QUICK_REFERENCE.md         ← Este arquivo
│
├── ⚙️ CONFIGURAÇÃO
│   ├── .env.example               ← Copiar para .env
│   ├── .gitignore
│   ├── requirements.txt           ← pip install -r requirements.txt
│   ├── requirements-dev.txt       ← Dependências dev
│   ├── setup.sh                   ← Executar: bash setup.sh
│   ├── Dockerfile
│   └── docker-compose.yml
│
├── 🚀 APLICAÇÃO PRINCIPAL
│   └── main.py                    ← Executar: python main.py
│
├── 🧪 TESTES
│   └── tests_example.py           ← Executar: pytest tests_example.py
│
└── 📦 CÓDIGO-FONTE (src/)
    │
    ├── 🤖 bot/
    │   ├── telegram_bot.py      (...Main bot class, handlers)
    │   └── __init__.py
    │
    ├── 👤 user/
    │   ├── user_model.py        ← Modelo User
    │   ├── user_manager.py      ← Gerenciar usuários
    │   └── __init__.py
    │
    ├── 📍 location/
    │   ├── location_service.py  ← Modelo Location
    │   ├── location_manager.py  ← Gerenciar localização
    │   └── __init__.py
    │
    ├── 🗄️ database/
    │   ├── db_manager.py        ← SQLite abstraction
    │   └── __init__.py
    │
    └── 🔧 utils/
        ├── config.py            ← Config centralizado
        ├── logger.py            ← Logging
        └── __init__.py

```

## 🎓 Por Onde Começar

### 1️⃣ **Configuração (5 min)**
```bash
cd /home/davi/projetos/197Monitora
bash setup.sh                    # Cria venv e instala
cp .env.example .env             # Criar .env
# Editar .env com TELEGRAM_BOT_TOKEN
```

### 2️⃣ **Primeira Execução (2 min)**
```bash
source venv/bin/activate
python main.py
```

### 3️⃣ **No Telegram (1 min)**
- Procure seu bot
- Envie `/start`
- Explore com `/help`

---

## 📖 Guias de Leitura

### Para Iniciantes
1. Leia [QUICK_START.md](QUICK_START.md) - Conceitos básicos
2. Execute [setup.sh](setup.sh) - Prepare o ambiente
3. Explore [README.md](README.md) - Como usar

### Para Aprender Código
1. Estude [ARCHITECTURE.md](ARCHITECTURE.md) - Design
2. Leia [src/bot/telegram_bot.py](src/bot/telegram_bot.py) - Bot principal
3. Entenda [src/user/user_manager.py](src/user/user_manager.py) - Managers
4. Explore [src/database/db_manager.py](src/database/db_manager.py) - BD

### Para Customizar
1. Consulte [EXTENSIONS.md](EXTENSIONS.md) - Exemplos
2. Estude [src/bot/telegram_bot.py](src/bot/telegram_bot.py) - Adicione handlers
3. Crie novo Manager conforme exemplo

### Para Deploy
1. Use [Dockerfile](Dockerfile) e [docker-compose.yml](docker-compose.yml)
2. Configure variáveis de ambiente
3. Leia instruções em [INSTALLATION.md](INSTALLATION.md#produção)

---

## 🔍 Estrutura do Código

### Padrão: Cada Domínio é um Pacote

```
💡 Exemplo: Como adicionar SMS

1. Crie: src/sms/
2. Crie: src/sms/sms_service.py      ← Classe do serviço
3. Crie: src/sms/__init__.py
4. Use em: src/bot/telegram_bot.py   ← No handler
5. Configure: parametrize em .env    ← SMS_PROVIDER, SMS_API_KEY
```

### Classes Principais Já Existentes

```python
# Modelos (Domain Models)
User             # usuário
Location         # localização

# Managers (Business Logic)
UserManager      # operações com usuários
LocationManager  # operações de localização

# Bot
TelegramBot      # interface com Telegram

# Persistência
DatabaseManager  # SQLite operations

# Utilitários
Config           # configurações centralizadas
logger           # logging
```

---

## 🎯 Tarefas Rápidas

### Adicionar Novo Comando do Bot
```python
# Em src/bot/telegram_bot.py
async def novo_comando(self, update: Update, context: ContextTypes.DEFAULT_TYPE):
    """Documentar aqui"""
    # Implementar
    pass

# Em setup_handlers():
self.application.add_handler(CommandHandler("novo", self.novo_comando))
```

### Criar Novo Manager
```python
# Em src/novo_feature/novo_manager.py
class NovoManager:
    def __init__(self, db_manager: DatabaseManager):
        self.db = db_manager
    
    def nova_funcao(self):
        # Implementar
        pass
```

### Testar Novo Código
```bash
pytest tests_example.py -v
pytest tests_example.py::TestClass::test_method -v
pytest --cov=src tests_example.py
```

---

## 🔧 Variáveis de Ambiente (.env)

```
TELEGRAM_BOT_TOKEN          ← Seu bot token (obrigatório)
TELEGRAM_ADMIN_ID           ← Seu user ID Telegram
DATABASE_PATH               ← Arquivo SQLite
LOG_LEVEL                   ← DEBUG, INFO, WARNING, ERROR
DEBUG_MODE                  ← True/False
LOCATION_CHECK_INTERVAL     ← Segundos entre atualizações
LOCATION_RETENTION_DAYS     ← Dias de retenção de dados
SMS_API_KEY                 ← Para futura integração SMS
SMS_PROVIDER                ← Provedor SMS
```

---

## 📊 Banco de Dados

### Tabelas Criadas Automaticamente

| Tabela | Propósito |
|--------|-----------|
| `users` | Usuários cadastrados |
| `locations` | Histórico de GPS |
| `location_permissions` | Quem pode ver quem |
| `active_sessions` | Sessões de monitoramento |
| `action_logs` | Auditoria |

**Arquivo**: `data/monitora.db` (SQLite)

---

## 🚀 Comandos Úteis

### Desenvolvimento
```bash
python main.py                    # Rodar aplicação
pytest tests_example.py -v        # Rodar testes
black src/                        # Formatar código
flake8 src/                       # Checar lint
mypy src/                         # Checar tipos
```

### Ambiente
```bash
source venv/bin/activate          # Ativar venv (Linux/Mac)
pip install -r requirements.txt   # Instalar deps
pip freeze > requirements.txt     # Atualizar deps
```

### Docker
```bash
docker-compose up                 # Rodar com Docker
docker-compose down               # Parar
docker build -t monitora-bot .    # Build imagem
```

---

## ❓ FAQ Rápido

**P: Como adiciono SMS?**  
R: Veja [EXTENSIONS.md](EXTENSIONS.md) - Exemplo completo là

**P: Como mudo banco de dados?**  
R: Crie nova classe em `src/database/` e altere.

**P: Como deploy em produção?**  
R: Use Docker (Dockerfile + docker-compose.yml)

**P: Qual Python usar?**  
R: 3.8+ (testado em 3.11)

**P: Bot não responde?**  
R: Veja troubleshooting em [INSTALLATION.md](INSTALLATION.md#troubleshooting)

---

## 📚 Recursos Externos

- [Python Telegram Bot Docs](https://python-telegram-bot.readthedocs.io/)
- [Python Async/Await](https://docs.python.org/3/library/asyncio.html)
- [SQLite Python](https://docs.python.org/3/library/sqlite3.html)
- [Python Dotenv](https://github.com/theskumar/python-dotenv)

---

## 🎓 Próximas Melhorias Sugeridas

1. **Notificações SMS** → `src/sms/sms_manager.py`
2. **Dashboard Web** → Flask/Django app
3. **Google Maps** → Integração
4. **Geofencing** → `src/geofence/`
5. **API REST** → FastAPI/Flask

---

## ✅ Checklist de Início

- [ ] Leu [QUICK_START.md](QUICK_START.md)
- [ ] Executou [setup.sh](setup.sh)
- [ ] Tem TOKEN do Telegram
- [ ] Editou .env
- [ ] Rodou `python main.py`
- [ ] Bot respondeu no Telegram
- [ ] Explorou comandos com `/help`

---

**Pronto para começar? 🚀**

Dúvidas? Leia os arquivos `.md` - temos documentação completa para tudo!
