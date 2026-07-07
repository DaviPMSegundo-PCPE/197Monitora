# 📍 Compartilhamento de Localização com Duração

## Visão Geral

O sistema de compartilhamento de localização com duração permite que usuários compartilhem sua posição com contatos autorizados por um período limitado. Após esse período, o compartilhamento é automaticamente cancelado.

**Principais Características:**
- ⏱️ Duração configurável (minutos/horas/dias)
- 🔄 Auto-expiração automática
- 🔔 Lembretes 15 minutos antes de vencer
- 🎯 Seleção rápida via botões no Telegram
- 🆔 Rastreamento completo de permissões
- 🔐 Controle total do compartilhador

---

## Arquitetura Técnica

### Banco de Dados

A tabela `location_permissions` foi estendida com novos campos:

```sql
CREATE TABLE location_permissions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    authorized_user_id INTEGER NOT NULL,
    permission_type TEXT DEFAULT 'view',
    
    -- Novos campos para duração
    share_duration_minutes INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP,
    
    -- Campos de controle
    is_active BOOLEAN DEFAULT 1,
    reminder_sent BOOLEAN DEFAULT 0,
    
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (authorized_user_id) REFERENCES users(id)
);
```

**Campos Novos:**
- `share_duration_minutes`: Duração em minutos
- `expires_at`: Timestamp quando a permissão expira
- `reminder_sent`: Flag se lembrete foi enviado

### Módulos Python

#### 1. **permission_manager.py**
Gerencia todo o ciclo de vida das permissões.

```python
class PermissionManager:
    def create_permission(user_id, authorized_user_id, duration_minutes)
    def get_active_permission(user_id, authorized_user_id)
    def get_permissions_for_user(user_id, only_active=True)
    def get_permissions_received(user_id, only_active=True)
    def deactivate_permission(permission_id)
    def check_and_expire_permissions()  # Verificação automática
```

#### 2. **expiration_scheduler.py**
Executa verificações periódicas de expiração.

```python
class ExpirationScheduler:
    def start()          # Inicia agendador (verificações a cada 5 min)
    def stop()           # Para agendador
    def is_running()     # Status do agendador
    def check_expired_permissions()  # Lógica de expiração
```

#### 3. **telegram_bot.py (Atualizado)**
Novos handlers para fluxo de compartilhamento:

```python
async def share_command()                    # /share - inicia fluxo
async def handle_share_message()             # Processamento de contato
async def handle_share_duration_callback()   # Seleção de duração (botões)
async def _handle_custom_duration()          # Duração customizada
async def _handle_text_messages()            # Roteador genérico
```

---

## Fluxo de Uso - Via Telegram Bot

### 1. Iniciar Compartilhamento (/share)

```
Usuário: /share

Bot: 👥 **Compartilhamento de Localização**

Para compartilhar sua localização com um contato:

1️⃣ O contato precisa estar no Telegram
2️⃣ Envie o ID ou @username do contato
3️⃣ Selecione a duração do compartilhamento

Digite o ID ou @username do contato:
```

### 2. Informar Contato

```
Usuário: @joao
ou
Usuário: 12345678

Bot: 👥 Compartilhando com: **@joao**

⏱️ Selecione a duração do compartilhamento:
(Após o tempo, o compartilhamento será automaticamente cancelado)

[⏱️ 1 hora]      [⏱️ 4 horas]
[⏱️ 24 horas]    [⏱️ 7 dias]
[✏️ Customizado] [❌ Cancelar]
```

### 3. Selecionar Duração

**Opções Rápidas:**
- **1 hora** (60 minutos)
- **4 horas** (240 minutos)
- **24 horas** (1440 minutos)
- **7 dias** (10080 minutos)
- **Customizado** (digitar minutos manualmente)

**Exemplo - Customizado:**
```
Usuário: [Clica em ✏️ Customizado]

Bot: ✏️ Digite a duração em minutos (ex: 120 para 2 horas):

Usuário: 180

Bot: ✅ **Compartilhamento criado com sucesso!**

👤 Compartilhando com: **@joao**
⏱️ Duração: **3 horas**
🔔 Expira em: 2 horas 59 minutos
🆔 ID da permissão: `42`

Você pode revogar este compartilhamento a qualquer momento.
```

### 4. Durante o Compartilhamento

- **Localização é enviada** para o contato autorizado automaticamente
- **Lembrete é enviado** 15 minutos antes de expirar
- **Compartilhamento expira** automaticamente após o tempo decorrido

### 5. Após Expiração

- Permissão é automaticamente **desativada**
- Localização **não é mais enviada** ao contato
- Usuário pode compartilhar novamente se desejar

---

## API REST Endpoints

### Autenticação
Todos os endpoints requerem Bearer Token (JWT).

```bash
Authorization: Bearer {token}
```

### Listar Compartilhamentos Que Estou Dando

```http
GET /api/share/permissions/shared

Response: 200 OK
[
  {
    "id": 42,
    "user_id": 1,
    "authorized_user_id": 2,
    "duration_minutes": 180,
    "created_at": "2024-01-15T10:00:00",
    "expires_at": "2024-01-15T13:00:00",
    "is_active": true,
    "is_expired": false,
    "time_remaining": "2h 55m",
    "reminder_sent": false
  }
]
```

### Listar Compartilhamentos Que Estou Recebendo

```http
GET /api/share/permissions/received

Response: 200 OK
[
  {
    "id": 42,
    "user_id": 1,
    "authorized_user_id": 2,
    "sharer_name": "joao",
    "viewer_name": "maria",
    "duration_minutes": 180,
    "created_at": "2024-01-15T10:00:00",
    "expires_at": "2024-01-15T13:00:00",
    "is_active": true,
    "is_expired": false,
    "time_remaining": "2h 55m",
    "reminder_sent": false
  }
]
```

### Obter Detalhes de Uma Permissão

```http
GET /api/share/permissions/{permission_id}

Response: 200 OK
{
  "id": 42,
  "user_id": 1,
  "authorized_user_id": 2,
  "sharer_name": "joao",
  "viewer_name": "maria",
  "duration_minutes": 180,
  "created_at": "2024-01-15T10:00:00",
  "expires_at": "2024-01-15T13:00:00",
  "is_active": true,
  "is_expired": false,
  "time_remaining": "2h 55m",
  "reminder_sent": false
}
```

### Revogar uma Permissão

```http
DELETE /api/share/permissions/{permission_id}/revoke

Response: 200 OK
{
  "status": "success",
  "message": "Permissão revogada com sucesso",
  "permission_id": 42
}
```

---

## Agendador de Expiração

### Funcionamento

O `ExpirationScheduler` verifica periodicamente permissões expiradas:

1. **Frequência:** A cada 5 minutos
2. **Verificação:** Busca permissões onde `expires_at < now`
3. **Ações:**
   - Define `is_active = 0` (desativa)
   - Envia lembrete 15 min antes (se não foi enviado)
   - Marca `reminder_sent = 1`

### Início e Parada

```python
# Em main.py (Bot)
scheduler = get_scheduler()
scheduler.start()

# Em api.py (FastAPI)
@app.on_event("startup")
async def startup_event():
    scheduler = get_scheduler()
    scheduler.start()

@app.on_event("shutdown")
async def shutdown_event():
    scheduler = get_scheduler()
    scheduler.stop()
```

### Monitoramento

Verificar status do agendador:

```python
scheduler = get_scheduler()
print(f"Rodando: {scheduler.is_running()}")
print(f"Jobs: {scheduler.get_jobs()}")
```

---

## Exemplos de Uso

### Exemplo 1: Compartilhar Localização por 2 Horas

```python
from src.location.permission_manager import PermissionManager
from src.database.db_manager import DatabaseManager

db = DatabaseManager()
pm = PermissionManager(db)

# Criar permissão
permission = pm.create_permission(
    user_id=1,              # João
    authorized_user_id=2,   # Maria
    duration_minutes=120    # 2 horas
)

print(f"Permissão criada: {permission.id}")
print(f"Expira em: {permission.expires_at}")
print(f"Tempo restante: {permission.time_remaining_human()}")
# Output:
# Permissão criada: 42
# Expira em: 2024-01-15 14:30:00
# Tempo restante: 1h 59m
```

### Exemplo 2: Verificar Permissões Ativas

```python
# Listar permissões que João está dando
permissions = pm.get_permissions_for_user(user_id=1, only_active=True)

for perm in permissions:
    if not perm.is_expired():
        print(f"Compartilhando com {perm.authorized_user_id}")
        print(f"Expires in: {perm.time_remaining_human()}")
```

### Exemplo 3: Expiração Automática

```python
# Manual check (normalmente feito pelo agendador)
stats = pm.check_and_expire_permissions()

print(f"Permissões expiradas: {stats['expired']}")
print(f"Lembretes enviados: {stats['reminders_sent']}")
```

---

## Validações e Limites

### Duração Permitida
- **Mínima:** 5 minutos
- **Máxima:** 241 dias (347.040 minutos)

### Validações
- Usuário deve existir no sistema
- Contato deve estar no Telegram
- Duração deve ser numérica
- Lembrete é enviado apenas 1 hora antes de expirar

### Segurança
- Apenas o compartilhador pode revogar
- Permissões expiram automaticamente
- Auditoria em logs (logger)

---

## Integração com Sistema Existente

### Mudanças no Banco de Dados

Execute a migração:

```python
from src.database.db_manager import DatabaseManager

db = DatabaseManager()
db._init_database()  # Cria/atualiza schema
```

### Dependências Novas

```
APScheduler==3.10.4
```

Adicione ao `requirements.txt`:

```bash
pip install -r requirements.txt
```

### Imports Necessários

```python
from src.location.permission_manager import PermissionManager
from src.location.expiration_scheduler import get_scheduler
```

---

## Troubleshooting

### Problema: Permissões não estão expirando

**Solução:** Verifique se o agendador está rodando:

```python
from src.location.expiration_scheduler import get_scheduler
scheduler = get_scheduler()
print(f"Is running: {scheduler.is_running()}")
if not scheduler.is_running():
    scheduler.start()
```

### Problema: Lembrete não foi enviado

**Solução:** Verifique logs e status:

```python
# Ver Jobs agendados
jobs = scheduler.get_jobs()
for job in jobs:
    print(f"{job['name']}: {job['trigger']}")

# Executar manualmente
stats = permission_manager.check_and_expire_permissions()
print(stats)
```

### Problema: Erro ao criar permissão via API

**Solução:** Verifique autenticação:

```bash
# Obter token
curl -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"login": "user", "password": "pass", "orgao": "org"}'

# Usar token na requisição
curl -X GET http://localhost:8000/api/share/permissions/shared \
  -H "Authorization: Bearer {token}"
```

---

## Próximas Melhorias

- [ ] Notificações push to contato quando compartilhamento inicia
- [ ] Limite de compartilhamentos simultâneos
- [ ] Histórico de compartilhamentos
- [ ] Dashboard com estatísticas
- [ ] Renovação automática de compartilhamentos
- [ ] Grupos de compartilhamento (1 para muitos)

---

## Referências

- [PermissionManager](../location/permission_manager.py) - Lógica de permissões
- [ExpirationScheduler](../location/expiration_scheduler.py) - Agendador
- [TelegramBot](../bot/telegram_bot.py) - Handlers do bot
- [API Endpoints](api.py) - Endpoints REST
- [Database Schema](../database/db_manager.py) - Banco de dados
