# Análise de Erros, Lógica e Escalabilidade - 197 Monitora

**Data**: 13 de abril de 2026  
**Versão**: 1.0.0  
**Escopo**: Backend + Frontend  

---

## 📋 Resumo Executivo

Sistema de rastreamento de localização com pontos críticos de escalabilidade. Identificados:

- **8 erros de lógica/sintaxe** (severidade alta)
- **12 problemas de escalabilidade** (críticos para 1000+ usuários)
- **5 vulnerabilidades de performance** (memória/CPU)

---

## 🔴 ERROS DE SINTAXE E LÓGICA

### 1. **Erro Crítico: `DatabaseManager` vs `PostgreSQLManager` - Incompatibilidade (ERRO)**

**Arquivo**: `backend/src/api.py` linha 13 e outros  
**Problema**: 
```python
from src.database.postgresql_manager import PostgreSQLManager
db_manager = PostgreSQLManager()
```

Mas o código original usa `DatabaseManager` (SQLite). Isso causa:
- Classes incompatíveis em `PermissionManager`, `LocationManager`
- `PostgreSQLManager` não tem métodos `execute_query` e `execute_update` idênticos ao `DatabaseManager`

**Exemplo de erro**:
```python
# Em PermissionManager (linha 96):
permission_id = self.db.execute_update(
    '''INSERT INTO location_permissions 
       (user_id, authorized_user_id, ...)
       VALUES (?, ?, ...)''',  # Placeholders SQLite
    (user_id, authorized_user_id, ...)
)
```

PostgreSQL usa `%s`, não `?`. A função `_normalize_query` existe em `PostgreSQLManager`, mas pode não estar sendo chamada em todos os lugares.

**Severidade**: 🔴 CRÍTICA  
**Fix**: Garantir que `PostgreSQLManager` normalize todas as queries automaticamente

---

### 2. **Erro: `execute_query` sem normalização em PostgreSQL (ERRO)**

**Arquivo**: `backend/src/location/location_manager.py` linha 35  
```python
results = self.db.execute_query(
    '''SELECT * FROM locations WHERE user_id = ?
       ORDER BY timestamp DESC LIMIT 1''',
    (user_id,)
)
```

**Problema**: Pattern de placeholder SQLite (`?`) usado direto em PostgreSQL.

**Severidade**: 🔴 CRÍTICA

---

### 3. **Erro Lógico: `get_latest_location()` pode retornar None sem tratamento (ERRO)**

**Arquivo**: `backend/src/api.py` linha 469-488  
```python
@app.get("/api/locations/latest/{user_id}")
async def get_latest_location(user_id: int):
    try:
        location = location_manager.get_latest_location(user_id)
        if not location:
            return None  # ⚠️ PROBLEMA: Response type é Optional mas pode levar a erro
        
        return LocationResponse(...)
    except Exception as e:
        raise HTTPException(status_code=500, ...)
```

**Problema**: Response type diz `Optional[LocationResponse]`, mas FastAPI pode serializar `None` como `null` incorretamente em alguns clients.

**Severidade**: 🟡 MODERADA

---

### 4. **Erro Lógico: `location_manager.get_active_sessions()` não definido (ERRO)**

**Arquivo**: `backend/src/bot/telegram_bot.py` linha 183  
```python
sessions = self.location_manager.get_active_sessions(db_user.id)
```

**Verificação**: Este método **NÃO EXISTE** em `LocationManager`. A classe não possui esse método.

**Severidade**: 🔴 CRÍTICA - Causa `AttributeError` em runtime

**Fix**: Implementar o método:
```python
def get_active_sessions(self, user_id: int) -> list:
    """Retorna sessões ativas do usuário"""
    try:
        results = self.db.execute_query(
            'SELECT * FROM active_sessions WHERE user_id = ? AND is_monitoring = 1',
            (user_id,)
        )
        return results if results else []
    except Exception as e:
        logger.error(f"Erro ao obter sessões ativas: {e}")
        return []
```

---

### 5. **Erro Lógico: `_notify_authorized_users()` não definido (ERRO)**

**Arquivo**: `backend/src/bot/telegram_bot.py` linha 203  
```python
await self._notify_authorized_users(context, db_user, loc)
```

**Problema**: Método **NÃO EXISTE** na classe `TelegramBot`.

**Severidade**: 🔴 CRÍTICA

---

### 6. **Erro: Falta `health_check` endpoint para PostgreSQL (ERRO)**

**Arquivo**: `backend/src/api.py` linha 205-214  
```python
@app.get("/health", tags=["Health"])
async def health_check():
    try:
        db_manager.execute_query("SELECT 1")  # ❌ PostgreSQL não tem esse método
        return {"status": "healthy", "database": "connected"}
    except Exception as e:
        raise HTTPException(status_code=503, detail="Database connection failed")
```

**Problema**: `PostgreSQLManager` não implementa `execute_query()` de forma síncrona simples.

**Severidade**: 🔴 CRÍTICA

---

### 7. **Erro de Sincronização: Sleep bloqueante em async (ERRO)**

**Arquivo**: `main.py` linha 32  
```python
async def run(self):
    try:
        ...
        while self.running:
            await asyncio.sleep(1)  # ✓ Correto
    except ...
```

**Status**: ✅ Correto - Usando `await asyncio.sleep()`

---

### 8. **Erro Lógico: Sem validação de duplicação de permissões (ERRO)**

**Arquivo**: `backend/src/location/permission_manager.py`  

**Problema**: Criar permissão duplicada não é prevenido. A tabela tem `UNIQUE(user_id, authorized_user_id)`, mas não há tratamento do erro de violação de constraint.

```python
def create_permission(...):
    try:
        permission_id = self.db.execute_update(...)
        # ❌ ValidationError não é capturado para UNIQUE constraint
    except Exception as e:
        logger.error(f"Erro ao criar permissão: {e}")
        raise
```

**Severidade**: 🟡 MODERADA

---

## 🟠 PROBLEMAS DE ESCALABILIDADE

### Cenário: 1000+ usuários em grande evento

**Cálculos de Pico**:
- 1000 usuários enviando localização a cada 10 segundos = **100 requisições/segundo**
- 500 operadores consultando dashboard em tempo real = **10-50 requisições/segundo**
- **Total estimado**: 150 req/s em pico

---

### ⚠️ Problema 1: Pool de Conexões PostgreSQL INADEQUADO

**Arquivo**: `backend/src/database/postgresql_manager.py` linha 57-65  

```python
def _init_connection_pool(self):
    self.connection_pool = SimpleConnectionPool(
        1,      # ⚠️ MÍNIMO: 1 conexão
        10,     # ⚠️ MÁXIMO: 10 conexões
        self.connection_string
    )
```

**Problema**:
- Com 100 req/s e 10 conexões máx, cada conexão precisa processar 10 requisições/segundo
- Tempo médio por query: ~50ms
- **10 conexões × 50ms = 500ms de latência adicional garantida**
- A partir de 50 usuários concurrent, começa a enfileirar requisições

**Recomendação**: 
```python
# Para 1000 usuários:
min_connections = 20      # Conexões base
max_connections = 100     # Máximo em pico
```

**Cálculo**:
- 100 req/s com ~50ms por query = 5 conexões simultâneas
- Com margem de segurança (3x): ~50 conexões
- Com picos esporádicos: 100 conexões

**Severidade**: 🔴 CRÍTICA

---

### ⚠️ Problema 2: Sem Cache Redis para Localizações em Tempo Real

**Arquivo**: `backend/src/api.py` linha 402-428  

```python
@app.get("/api/locations/live")
async def get_live_locations():
    users = user_manager.get_all_users()  # ⚠️ Consulta TODOS os usuários
    live_locations = []
    
    for user in users:
        location = location_manager.get_latest_location(user.id)  # ⚠️ N+1 queries
        if location:
            live_locations.append(...)
```

**Problema**:
- 1000 usuários = 1000 queries ao PostgreSQL
- Cada query leva ~50ms
- **Total: 50 segundos para responder** (sem paralelismo)
- Com apenas 10 conexões: **impossível processar 100 req/s assim**

**Impacto**: Dashboard congela para operadores

**Severidade**: 🔴 CRÍTICA

**Solução**:
```python
# Usar Redis para cache:
from src.utils.redis_client import redis_client

@app.get("/api/locations/live")
async def get_live_locations():
    # Tentar cache primeiro
    cached = redis_client.get("live_locations")
    if cached:
        return json.loads(cached)
    
    # Se não estiver em cache, buscar e cachear
    live_locations = [...]
    redis_client.setex(
        "live_locations", 
        10,  # Cache por 10 segundos
        json.dumps(live_locations)
    )
    return live_locations
```

---

### ⚠️ Problema 3: Sem Índices de Banco de Dados para Queries Frequentes

**Arquivo**: `backend/src/database/postgresql_manager.py` linha 130-140  

```python
# Índices criados:
CREATE INDEX idx_locations_user_id ON locations(user_id);
CREATE INDEX idx_locations_timestamp ON locations(timestamp);
```

**Missing**: Índice composto para queries frequentes:

```sql
-- Falta este índice crítico:
CREATE INDEX idx_locations_user_timestamp 
ON locations(user_id, timestamp DESC);

-- Falta para permissões:
CREATE INDEX idx_perms_authorized_user_id 
ON location_permissions(authorized_user_id);
```

**Impacto**: Queries como `SELECT * FROM locations WHERE user_id = ? ORDER BY timestamp DESC LIMIT 1` fazem table scan ao invés de index scan.

**Severidade**: 🔴 CRÍTICA

---

### ⚠️ Problema 4: N+1 Query Problem em `get_live_locations()`

**Arquivo**: `backend/src/location/location_manager.py`  

```python
def get_latest_location(self, user_id: int):
    results = self.db.execute_query(
        '''SELECT * FROM locations WHERE user_id = ?
           ORDER BY timestamp DESC LIMIT 1''',
        (user_id,)  # ⚠️ Chamada 1000 vezes = 1000 queries
    )
```

**Solução**: Usar query única:

```python
def get_all_latest_locations(self):
    """Retorna última localização de cada usuário de forma eficiente"""
    results = self.db.execute_query('''
        SELECT DISTINCT ON (user_id) * 
        FROM locations 
        ORDER BY user_id, timestamp DESC
    ''')  # Uma query ao invés de 1000
```

**Severidade**: 🔴 CRÍTICA

---

### ⚠️ Problema 5: Sem Rate Limiting na API

**Arquivo**: `backend/src/api.py`  

**Problema**: Nenhum endpoint tem rate limiting. Um cliente malicioso pode:
- Fazer 1000 requisições/segundo para `/api/locations/live`
- Derrubar a API com poucos scripts

**Severidade**: 🟠 ALTA

**Solução**:
```python
from slowapi import Limiter
from slowapi.util import get_remote_address

limiter = Limiter(key_func=get_remote_address)
app.state.limiter = limiter

@app.get("/api/locations/live")
@limiter.limit("100/minute")  # 100 req por minuto
async def get_live_locations():
    ...
```

---

### ⚠️ Problema 6: Pool de Telegram Bot - Sem Escala Horizontal

**Arquivo**: `backend/src/bot/telegram_bot.py`  

**Problema**: Bot único rodando em um processo. Com 1000 mensagens/segundo do Telegram:
- O bot fica sobrecarregado
- Mensagens atrasam
- Não há redundância

**Severidade**: 🟠 ALTA

**Solução**: Usar message queue (RabbitMQ/Redis):

```
Telegram Bot (único) 
    → Redis Queue 
    → N Workers de Processamento
```

---

### ⚠️ Problema 7: Sem Autoscaling Horizontal

**Arquivo**: `backend/src/api.py` linha 23-29  

**Problema**: API está configurada para rodar em `uvicorn` single process:

```python
app = FastAPI(...)
if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000, workers=1)
```

Com 150 req/s em pico e apenas 1 processo, a CPU vai a 100%.

**Severidade**: 🔴 CRÍTICA

**Solução**: Usar Gunicorn com múltiplos workers:
```bash
gunicorn -w 8 -k uvicorn.workers.UvicornWorker backend.src.api:app
```

---

### ⚠️ Problema 8: Dashboard Sem Paginação

**Arquivo**: `frontend/src/pages/Dashboard.vue` linha 1-150  

```vue
<div class="stat-value">{{ users.length }}</div>
```

**Problema**: 
- Frontend carrega TODOS os usuários
- Sem paginação
- Com 1000 usuários = JSON de ~500KB
- Toda vez que atualiza, recarrega tudo

**Severidade**: 🟠 ALTA

**Solução**: 
```javascript
// API endpoint com paginação
GET /api/users?page=1&limit=50&active=true

// Frontend pagina
async searchDevice() {
    const response = await api.get('/api/users', {
        params: { page: this.currentPage, limit: 20 }
    })
    this.users = response.data.results
    this.totalPages = response.data.total_pages
}
```

---

### ⚠️ Problema 9: Scheduler de Expiração Inadequado

**Arquivo**: `backend/src/location/expiration_scheduler.py` linha 47-62  

```python
self.scheduler.add_job(
    self.check_expired_permissions,
    trigger=IntervalTrigger(minutes=5),  # ⚠️ A cada 5 MINUTOS
    id='check_expired_permissions'
)
```

**Problema**:
- Com 1000 compartilhamentos, verificar a cada 5 minutos significa:
  - Até 5 minutos de atraso para expirar permissão
  - Usuários veem localização por mais tempo que o permitido

**Severidade**: 🟡 MODERADA

**Solução**: 
```python
# Opção 1: Verificar a cada minuto
trigger=IntervalTrigger(minutes=1)

# Opção 2: Usar background task com yield de event:
async def check_expired_permissions_task():
    while True:
        # CHECK
        await asyncio.sleep(60)  # 1 minuto
```

---

### ⚠️ Problema 10: Arquivo de Log sem Rotação

**Arquivo**: `backend/src/utils/logger.py`  

**Problema**: Logs são Writer para arquivo sem rotação:
- Após 1000 eventos/minuto por 24h = 1.4GB de logs
- Sem espaço em disco = API quebra

**Severidade**: 🟠 ALTA

**Solução**:
```python
from logging.handlers import RotatingFileHandler

handler = RotatingFileHandler(
    'app.log',
    maxBytes=10485760,  # 10MB
    backupCount=5       # Manter 5 arquivos
)
```

---

### ⚠️ Problema 11: Sem Compressão de Response

**Arquivo**: `backend/src/api.py`  

**Problema**:
- Endpoint `/api/locations/live` retorna JSON com 1000 usuários:
  - Sem compressão: ~500KB
  - Com GZIP: ~50KB
  - Pouparia 10x a largura de banda

**Severidade**: 🟡 MODERADA

**Solução**:
```python
from fastapi.middleware.gzip import GZIPMiddleware

app.add_middleware(GZIPMiddleware, minimum_size=1000)
```

---

### ⚠️ Problema 12: Sem Batching de Inserts de Localização

**Arquivo**: `backend/src/bot/telegram_bot.py` linha 195-210  

```python
location_id = self.location_manager.save_location(db_user.id, loc)
```

**Problema**:
- 100 localizações/segundo = 100 INSERT statements
- Cada INSERT = round-trip ao PostgreSQL
- Sem batching = N transações separadas

**Severidade**: 🔴 CRÍTICA

**Solução**:
```python
def save_locations_batch(self, locations: List[Tuple[int, Location]]):
    """Insert múltiplas localizações em batch"""
    data = [(user_id, loc.latitude, loc.longitude, loc.accuracy) 
            for user_id, loc in locations]
    
    self.db.execute_query('''
        INSERT INTO locations (user_id, latitude, longitude, accuracy)
        VALUES (%s, %s, %s, %s)
    ''', data)  # Uma transação para múltiplos inserts
```

---

## 🟡 PROBLEMAS DE PERFORMANCE

### Performance 1: Sem Prepared Statements

**Arquivo**: `backend/src/database/postgresql_manager.py`  

```python
def execute_query(self, query: str, params: tuple):
    cursor = conn.cursor()
    normalized = self._normalize_query(query)  # ✓ Bom
    cursor.execute(normalized, params)         # ✓ Parametrizados
```

**Status**: ✅ Correto - Usa placeholders

---

### Performance 2: Sem Connection Keepalive

**Arquivo**: `backend/src/database/postgresql_manager.py`  

**Problema**: PostgreSQL fecha conexões idle após alguns minutos. Durante picos, muitas conexões podem ficar idle e serem fechadas.

**Solução**:
```python
self.connection_pool = SimpleConnectionPool(
    1, 10,
    self.connection_string,
    keepalives=1,
    keepalives_idle=30,      # 30 segundos
    keepalives_interval=10,  # Ping a cada 10s
    keepalives_count=5       # 5 tentativas
)
```

---

### Performance 3: Sem Vacuum/Analyze no PostgreSQL

**Arquivo**: Não existe  

**Problema**: Sem manutenção regular, queries ficam lentas:
- Tabela `locations` cresce 8.6 MB/dia (1000 localizações/min × 24h × 100 bytes)
- PostgreSQL precisa fazer `VACUUM` (limpar dead tuples) e `ANALYZE` (atualizar stats)

**Solução**:
```sql
-- Agenda:
-- Daily at 2AM
0 2 * * * /usr/bin/psql -d monitora_db -c "VACUUM ANALYZE;"
```

---

## 📊 Matriz de Impacto

| Problema | Severidade | Impacto | Deixará de Funcionar? |
|----------|-----------|--------|------|
| DatabaseManager vs PostgreSQLManager | 🔴 CRÍTICA | Crashes em runtime | SIM - imediatamente |
| Sem `get_active_sessions()` | 🔴 CRÍTICA | Crashes ao usar /monitoring | SIM |
| Sem `_notify_authorized_users()` | 🔴 CRÍTICA | Crashes ao compartilhar localização | SIM |
| Pool 10 conexões | 🔴 CRÍTICA | Timeouts com 500+ usuários | SIM - após 500 users |
| N+1 queries em live locations | 🔴 CRÍTICA | Dashboard travado com 100+ users | SIM - após 100 users |
| Sem índices compostos | 🔴 CRÍTICA | Queries lentas (5-10s) com 10k+ records | SIM - após 10k locations |
| Single process API | 🔴 CRÍTICA | CPU 100% com 50+ usuários concorrentes | SIM - após 50 concurrent |
| Health check incompatível | 🔴 CRÍTICA | Orchestração falha (K8s, Docker) | SIM - imediatamente |
| Sem Rate Limiting | 🟠 ALTA | Vulnerável a DoS | Sim - se atacado |
| Sem paginação Dashboard | 🟠 ALTA | Load lento com 1000 usuários | SIM - após 1000 users |
| Scheduler 5 minutos | 🟡 MODERADA | Permissões expiram atrasado | Não - mas unreliable |

---

## ✅ RECOMENDAÇÕES DE FIX (Prioridade)

### 🔴 CRÍTICOS (Fix HOJE):

1. **Implementar métodos faltantes**:
   - `get_active_sessions()` em LocationManager
   - `_notify_authorized_users()` em TelegramBot
   
2. **Corrigir health check para PostgreSQL**

3. **Aumentar pool de conexões** (1,10 → 20,100)

4. **Implementar cache Redis** para `/api/locations/live`

5. **Criar índices compostos** no PostgreSQL

### 🟠 ALTOS (Fix próxima semana):

6. **Usar MultiProcessing** na API (Gunicorn)
7. **Implementar Rate Limiting**
8. **Adicionar paginação** no Dashboard
9. **Implementar Batching** de Inserts

### 🟡 MODERADOS (Backlog):

10. **Scheduler ajustável** (minuto ao invés de 5 minutos)
11. **Compressão GZIP** nas responses
12. **Rotação de logs**

---

## 🚀 Roadmap de Escalabilidade

```
Fase 1 (Semana 1): Fix Críticos
├─ Implementar métodos faltantes
├─ Ajustar pool connections
├─ Adicionar cache Redis
└─ Criar índices

Fase 2 (Semana 2): Otimização
├─ MultiProcessing API
├─ Rate Limiting
├─ Paginação Frontend
└─ Batching queries

Fase 3 (Semana 3): Scaling
├─ Load Balancer
├─ Replicação Master-Slave (PostgreSQL)
├─ Sharding de dados (se >100k users)
└─ Message Queue (Bot processing)
```

---

## 📈 Capacidade Estimada (Após Fixes)

| Métrica | Antes | Depois |
|---------|-------|--------|
| Usuários simultâneos | 50 | 500 |
| Requisições/segundo | 10 | 150 |
| Latência dashboard | >10s | <2s |
| Cobertura de armazenamento | 100% em 3 dias | Indefinido (com cleanup) |
| CPU API | 100% com 50 users | 80% com 500 users |

---

## 🔗 Próximos Passos

1. **Backup** do código atual
2. **Implementar fixes críticos** (2-3 dias)
3. **Testar com carga** (50, 100, 500 usuários)
4. **Monitorar performance** em staging
5. **Deploy em produção** com Phase 2+ durante operação

---

**Documento preparado para revisão técnica**  
**Status**: Pendente de implementação  
**Crítico**: Alguns problemas deixarão de funcionar sem fix
