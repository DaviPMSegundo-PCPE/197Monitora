# Arquitetura e Decisões de Design

## 🏗️ Visão Geral da Arquitetura

O projeto 197 Monitora é construído com uma **arquitetura orientada a objeto em camadas**, seguindo princípios de separação de responsabilidades e facilitando manutenção e extensão.

### Camadas da Aplicação

```
┌─────────────────────────────────────┐
│   Bot Handler (Telegram)            │ ← Interface com usuário
├─────────────────────────────────────┤
│   Business Logic                    │
│  - UserManager                      │ ← Lógica de negócio
│  - LocationManager                  │
├─────────────────────────────────────┤
│   Data Models                       │ ← Modelos de dados
│  - User                            │
│  - Location                        │
├─────────────────────────────────────┤
│   Database Layer                    │ ← Acesso a dados
│  - DatabaseManager (SQLite)        │
├─────────────────────────────────────┤
│   Infrastructure                    │ ← Suporte
│  - Config                          │
│  - Logger                          │
└─────────────────────────────────────┘
```

## 📁 Estrutura de Diretórios

```
src/
├── bot/                          # Camada de Interface (Controllers)
│   ├── telegram_bot.py           # Classe principal do bot
│   └── handlers.py               # Handlers específicos (expandível)
│
├── user/                         # Domínio: Usuários
│   ├── user_model.py             # Modelo de dados (Domain Model)
│   └── user_manager.py           # Gerenciador (Use Case)
│
├── location/                     # Domínio: Localização
│   ├── location_service.py       # Modelo de dados (Domain Model)
│   └── location_manager.py       # Gerenciador (Use Case)
│
├── database/                     # Camada de Persistência
│   └── db_manager.py             # Acesso a dados (Repository)
│
└── utils/                        # Utilitários
    ├── config.py                 # Configurações centralizadas
    └── logger.py                 # Logging
```

## 🎯 Padrões de Design Utilizados

### 1. **Manager Pattern** (Gerenciadores)
Cada domínio possui um manager responsável pelas operações:

```python
# Exemplo: UserManager gerencia todas operações com usuários
user_manager = UserManager(db_manager)
user = user_manager.create_user(telegram_id=123, username="João")
```

**Vantagens:**
- Centraliza lógica de negócio
- Facilita testes unitários
- Interface clara para outras camadas

### 2. **Repository Pattern** (DatabaseManager)
Abstrai operações com banco de dados:

```python
# DatabaseManager encapsula SQL e conexões
db_manager.execute_query("SELECT * FROM users WHERE id = ?", (1,))
```

**Vantagens:**
- Troca fácil de banco de dados
- Testes com mock database
- Operações CRUD centralizadas

### 3. **Dependency Injection**
Managers recebem dependências via construtor:

```python
db_manager = DatabaseManager()
user_manager = UserManager(db_manager)  # Injeta dependência
location_manager = LocationManager(db_manager)
```

**Vantagens:**
- Facilita testes
- Reduz acoplamento
- Flexibilidade de implementação

### 4. **Model Layer** (Domain Models)
Classes que representam conceitos do negócio:

```python
# User e Location são domain models
user = User(telegram_id=123, username="João")
location = Location(latitude=-23.5505, longitude=-46.6333)
```

**Vantagens:**
- Separação clara de dados
- Lógica encapsulada
- Fácil serialização

## 🔄 Fluxo de Dados

### Caso de Uso: Usuário Envia Localização

```
1. Telegram API
   ↓
2. telegram_bot.handle_location()
   ↓
3. user_manager.get_user_by_telegram_id()
   ↓
4. DatabaseManager.execute_query() → SQLite
   ↓ (obtém User)
5. location_manager.save_location(db_user, Location)
   ↓
6. DatabaseManager.execute_update() → SQLite
   ↓ (salva Location)
7. _notify_authorized_users()
   ↓
8. Telegram API (notifica autorizados)
```

## 🗄️ Banco de Dados

### Modelo Entidade-Relacionamento

```
users
├── id (PK)
├── telegram_id (UNIQUE)
├── username
├── phone
├── is_active
├── created_at
└── updated_at

locations
├── id (PK)
├── user_id (FK → users)
├── latitude
├── longitude
├── accuracy
└── timestamp

location_permissions
├── id (PK)
├── user_id (FK → users)
├── authorized_user_id (FK → users)
├── permission_type
├── created_at
└── is_active

active_sessions
├── id (PK)
├── user_id (FK → users)
├── device_name
├── last_location_update
├── is_monitoring
└── created_at

action_logs
├── id (PK)
├── user_id (FK → users)
├── action
├── details
└── timestamp
```

## 🔐 Fluxo de Autenticação

1. **Primeiro contato**: Usuário envia `/start`
2. **Cadastro automático**: UserManager cria usuário com Telegram ID
3. **Sessão ativa**: LocationManager cria sessão de monitoramento
4. **Permissões**: location_permissions controla acesso

```
Usuário A (dono da localização)
    ↓
    Autoriza Usuário B
    ↓
location_permissions: B pode ver A
    ↓
Quando A envia localização
    ↓
Sistema notifica B via Telegram
```

## 📊 Decisões Arquiteturais

### 1. **SQLite ao invés de PostgreSQL/MySQL**
**Por quê:**
- Sem necessidade de servidor separado
- Perfeito para aplicações pequenas/médias
- Fácil backup e distribuição

**Quando Mudar:**
- Migrar para PostgreSQL em produção com múltiplos usuários
- Usar `FROM src.database.db_manager import DatabaseManager` como abstração

### 2. **Async/Await para Bot**
**Por quê:**
- Telegram API não-bloqueante
- Múltiplos usuários simultâneos
- Escala bem

### 3. **Classes Manager + Domain Models**
**Por quê:**
- Separação clara de responsabilidades
- Fácil de testar
- Reutilizável

### 4. **Config via Variáveis de Ambiente**
**Por quê:**
- Segurança (tokens fora do código)
- Diferentes ambientes (dev, prod)
- Docker-friendly

## 🧪 Estratégia de Testes

### Testes Unitários
```python
# Testar modelos isoladamente
def test_location_validation():
    loc = Location(latitude=-23.5505, longitude=-46.6333)
    assert loc.is_valid()
```

### Testes de Integração
```python
# Testar fluxo completo
def test_user_creation_and_location_save():
    db = DatabaseManager(":memory:")  # BD em memória
    user_manager = UserManager(db)
    location_manager = LocationManager(db)
    
    user = user_manager.create_user(12345, "test")
    loc = Location(-23.5505, -46.6333)
    location_manager.save_location(user.id, loc)
```

### Testes de Bot
```python
# Usar mock do Telegram para testar handlers
from unittest.mock import Mock, AsyncMock

async def test_start_command():
    update = Mock()
    context = AsyncMock()
    
    await bot.start_command(update, context)
    
    context.bot.send_message.assert_called_once()
```

## 🚀 Pontos de Extensão

### 1. Adicionar Novo Handler
```python
# Em src/bot/telegram_bot.py
async def new_command(self, update: Update, context: ContextTypes.DEFAULT_TYPE):
    # Implementar
    pass

# No setup_handlers():
self.application.add_handler(CommandHandler("new", self.new_command))
```

### 2. Adicionar Novo Manager
```python
# Criar novo arquivo em src/newfeature/
class NewFeatureManager:
    def __init__(self, db_manager: DatabaseManager):
        self.db = db_manager
```

### 3. Integrar Serviço Externo
```python
# Criar classe service
class SMSService:
    def send_sms(self, phone: str, message: str):
        # Implementar com Twilio, AWS SNS, etc
        pass
```

## 🔄 Fluxo de Deploy

### Desenvolvimento Local
```bash
python main.py
```

### Com Docker
```bash
docker-compose up
```

### Em Produção
```bash
# Usar systemd, supervisor, ou similar
# Configurar variáveis de ambiente do sistema
# Usar banco de dados em servidor separado
# Implementar health checks
```

## 📈 Escalabilidade Futura

### Horizontal
- Múltiplos bots (um por serviço/região)
- Load balancer com Redis para sessões compartilhadas

### Vertical
- Migrar SQLite para PostgreSQL
- Implementar cache com Redis
- Separar workers para processamento assíncrono

### Melhorias
- WebSocket para atualizações em tempo real
- Message queues (RabbitMQ, Kafka)
- Microserviços separados por domínio

## 📝 Convenções de Código

### Naming
- Classes: `PascalCase` (UserManager)
- Funções: `snake_case` (get_user_by_id)
- Constantes: `UPPER_SNAKE_CASE` (DATABASE_PATH)

### Organização
- 1 classe por arquivo
- Imports organizados (standard lib, third-party, local)
- Docstrings em todas funções públicas

### Type Hints
```python
def save_location(self, user_id: int, location: Location) -> int:
    """Salva localização e retorna ID"""
    pass
```

## 🎓 Recomendações de Estudo

1. **Design Patterns**: Estude repository, manager, dependency injection
2. **Clean Code**: Leia "Clean Code" de Robert C. Martin
3. **Python**: Understand async/await, type hints, dataclass
4. **Telegram Bot API**: Leia python-telegram-bot docs
5. **Banco de Dados**: Estude SQL, relações, índices

---

**Esta arquitetura é agnóstica a tecnologia**. Você pode facilmente:
- Trocar SQLite por PostgreSQL
- Adicionar REST API
- Integrar com website
- Usar Worker tasks
- Implementar microserviços

Mantém flexibilidade! 🔧
