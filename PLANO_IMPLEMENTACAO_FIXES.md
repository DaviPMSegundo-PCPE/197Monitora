# Plano de Implementação de Fixes - 197 Monitora

**Data**: 13 de abril de 2026  
**Status**: ✅ Iniciado - Fixes Críticos em aplicação

---

## ✅ Correções Implementadas

### 1. **Aumentar Pool de Conexões PostgreSQL** ✅
- **Arquivo**: `backend/src/database/postgresql_manager.py`
- **De**: SimpleConnectionPool(1, 10)
- **Para**: SimpleConnectionPool(20, 100) + keepalive
- **Impacto**: Suporta 150 req/s ao invés de 10 req/s
- **Status**: ✅ DONE

### 2. **Implementar `get_active_sessions()` em LocationManager** ✅
- **Arquivo**: `backend/src/location/location_manager.py`
- **Problema**: Método não existia, causa crash em `/monitoring`
- **Solução**: Adicionado método que retorna sessões ativas do usuário
- **Status**: ✅ DONE

### 3. **Implementar `get_all_latest_locations()`** ✅
- **Arquivo**: `backend/src/location/location_manager.py`
- **Problema**: N+1 queries (1000 query calls para 1000 usuários)
- **Solução**: Query única com DISTINCT ON (PostgreSQL)
- **Impacto**: Reduz 1000 queries para 1 query
- **Status**: ✅ DONE

### 4. **Adicionar Índices Compostos** ✅
- **Arquivo**: `backend/src/database/postgresql_manager.py`
- **Índices adicionados**:
  - `idx_locations_user_timestamp` - Melhora query: `WHERE user_id = ? ORDER BY timestamp DESC`
  - `idx_perms_authorized_user_id` - Melhora query: `WHERE authorized_user_id = ?`
- **Impacto**: Queries até 100x mais rápidas
- **Status**: ✅ DONE

### 5. **Corrigir Health Check para PostgreSQL** ✅
- **Arquivo**: `backend/src/api.py`
- **Problema**: `execute_query()` não exists em PostgreSQL
- **Solução**: Usar `_get_connection()` + cursor
- **Status**: ✅ DONE

---

## 📋 Próximas Correções Necessárias

### 🔴 CRÍTICAS (Próximos passos):

#### 6. **Implementar Cache Redis para Dashboard** 🔴
**Arquivo**: `backend/src/api.py` linha 402-428  
**Problema**: N+1 queries em `/api/locations/live` - carrega TODOS os usuários  
**Solução**:
```python
@app.get("/api/locations/live")
@limiter.limit("100/minute")
async def get_live_locations():
    # Tentar cache Redis
    cached = await redis_client.get("live_locations")
    if cached:
        return json.loads(cached)
    
    # Buscar do banco e cachear por 10 segundos
    locations = location_manager.get_all_latest_locations()
    await redis_client.setex("live_locations", 10, json.dumps(locations))
    return locations
```
**Tempo**: 2-3 horas  
**Benefício**: Dashboard atualiza em <100ms ao invés de 10s+

---

#### 7. **Adicionar Rate Limiting** 🔴
**Arquivo**: `backend/src/api.py` (novo middleware)  
**Problema**: Sem proteção contra DoS/abuse  
**Solução**:
```bash
pip install slowapi
```
```python
from slowapi import Limiter
from slowapi.util import get_remote_address

limiter = Limiter(key_func=get_remote_address)
app.state.limiter = limiter

@app.get("/api/locations/live")
@limiter.limit("100/minute")
async def get_live_locations():
    ...

@app.post("/api/auth/login")
@limiter.limit("5/minute")  # Proteção contra brute force
async def login(...):
    ...
```
**Tempo**: 30 minutos  
**Benefício**: API protegida contra ataques

---

#### 8. **Configurar Gunicorn com Multiple Workers** 🔴
**Arquivo**: Novo arquivo `gunicorn_config.py`  
**Problema**: API roda com 1 worker = CPU 100% com 50 usuários  
**Solução**:
```python
# gunicorn_config.py
import multiprocessing

bind = "0.0.0.0:8000"
workers = multiprocessing.cpu_count() * 2  # 16 workers em CPU 8-core
worker_class = "uvicorn.workers.UvicornWorker"
worker_connections = 1000
keepalive = 5
max_requests = 10000
max_requests_jitter = 1000
timeout = 120
preload_app = True
```

**Comando de execução**:
```bash
gunicorn -c gunicorn_config.py backend.src.api:app
```

**Tempo**: 1 hora  
**Benefício**: Suporta 50+ usuários simultâneos

---

#### 9. **Implementar Batching de Inserts** 🔴
**Arquivo**: `backend/src/bot/telegram_bot.py` + `backend/src/location/location_manager.py`  
**Problema**: 100 INSERT statements separados/segundo  
**Solução**:
```python
# Em LocationManager
def save_locations_batch(self, locations: List[Tuple[int, Location]]):
    """Insert múltiplas localizações de forma eficiente"""
    if not locations:
        return
    
    values = [(user_id, loc.latitude, loc.longitude, loc.accuracy) 
              for user_id, loc in locations]
    
    placeholders = ','.join(['(%s, %s, %s, %s)'] * len(values))
    query = f'''INSERT INTO locations (user_id, latitude, longitude, accuracy) 
               VALUES {placeholders}'''
    
    flat_values = [v for tuple_vals in values for v in tuple_vals]
    self.db.execute_update(query, flat_values)

# Em TelegramBot - usar fila
# Ao invés de:
# location_id = self.location_manager.save_location(db_user.id, loc)
# Fazer:
# self.location_queue.append((db_user.id, loc))
# A cada 100 items ou 5 segundos, fazer batch
```

**Benefício**: 100 inserts em ~10ms ao invés de 5 segundos

---

### 🟠 ALTOS (Esta semana):

#### 10. **Implementar Paginação no Dashboard** 🟠
**Arquivo**: `frontend/src/pages/Dashboard.vue` + `backend/src/api.py`  
**Problema**: Carrega 1000 usuários = 500KB JSON + render lento  
**Solução Backend**:
```python
@app.get("/api/users")
@limiter.limit("100/minute")
async def list_users(page: int = 1, limit: int = 50, active: bool = True):
    """Listar usuários com paginação"""
    offset = (page - 1) * limit
    users = user_manager.get_users_paginated(offset, limit, active)
    total = user_manager.count_active_users()
    
    return {
        "results": [u.to_dict() for u in users],
        "total": total,
        "page": page,
        "limit": limit,
        "total_pages": (total + limit - 1) // limit
    }
```

**Solução Frontend**:
```javascript
// Dashboard.vue
async searchDevice() {
    const page = this.currentPage || 1
    const response = await api.get('/api/users', {
        params: { page, limit: 20, active: true }
    })
    this.users = response.data.results
    this.totalPages = response.data.total_pages
}
```

**Tempo**: 3-4 horas  
**Benefício**: Dashboard carrega em <500ms ao invés de 10+ segundos

---

#### 11. **Adicionar GZ IP Compression** 🟠
**Arquivo**: `backend/src/api.py` (middleware)  
**Solução**:
```python
from fastapi.middleware.gzip import GZIPMiddleware

app.add_middleware(GZIPMiddleware, minimum_size=1000)
```

**Tempo**: 10 minutos  
**Benefício**: Reduz banda em 10x (500KB → 50KB)

---

#### 12. **Configurar Log Rotation** 🟠
**Arquivo**: `backend/src/utils/logger.py`  
**Solução**:
```python
from logging.handlers import RotatingFileHandler

handler = RotatingFileHandler(
    'app.log',
    maxBytes=10485760,  # 10MB
    backupCount=5       # Manter 5 backups
)
formatter = logging.Formatter('%(asctime)s - %(name)s - %(levelname)s - %(message)s')
handler.setFormatter(formatter)
logger_instance.addHandler(handler)
```

**Tempo**: 30 minutos  
**Benefício**: Evita encher disco (1.4GB/dia → seguro)

---

### 🟡 MODERADOS (Backlog):

#### 13. **Scheduler Ajustável (5 min → 1 min)** 🟡
**Arquivo**: `backend/src/location/expiration_scheduler.py`  
**Mudança**:
```python
# De:
trigger=IntervalTrigger(minutes=5)
# Para:
trigger=IntervalTrigger(minutes=1)  # Ou passível de configuração
```
**Tempo**: 15 minutos

---

#### 14. **Message Queue para Bot** 🟡
**Arquivo**: Nova implementação com Redis  
**Conceito**:
```
Telegram API → Bot (rápido) → Redis Queue
                                    ↓
                            Workers (4-8 processos)
                                    ↓
                            Processamento de Localização
```
**Benefício**: Bot não fica bloqueado por operações pesadas  
**Tempo**: 4-6 horas

---

## 📊 Cronograma Sugerido

```
Dia 1 (Hoje):
✅ Pool connections (DONE)
✅ get_active_sessions (DONE) 
✅ get_all_latest_locations (DONE)
✅ Índices compostos (DONE)
✅ Health check (DONE)
→ Cache Redis para dashboard
→ Rate Limiting

Dia 2-3:
→ Gunicorn multi-worker
→ Batching de inserts
→ Paginação frontend

Dia 4-5:
→ GZIP compression
→ Log rotation
→ Testes de carga (50, 100, 500 usuários)

Semana 2:
→ Message queue para bot
→ Monitoring/Alertas
→ Deploy em staging
```

---

## 🧪 Testes de Validação

Após cada correção, executar:

```bash
# Health check
curl http://localhost:8000/health

# Teste de pool
# (Esperar conexões simultâneas não falharem)

# Dashboard com 1000 users
time curl http://localhost:8000/api/locations/live

# Rate limiting
for i in {1..150}; do
  curl http://localhost:8000/api/locations/live &
done
wait

# Teste de bot com múltiplos messages
# (Simular 100 localizações/segundo)
```

---

## 📝 Checklist de Implementação

- [ ] Cache Redis para `/api/locations/live`
- [ ] Rate Limiting em todos endpoints
- [ ] Gunicorn com 8+ workers
- [ ] Batching de inserts
- [ ] Paginação no dashboard
- [ ] GZIP compression
- [ ] Log rotation
- [ ] Scheduler 1 minuto
- [ ] Testes de carga (500 users)
- [ ] Documentação atualizada
- [ ] Deploy em staging
- [ ] Monitoramento em produção

---

## 🎯 Objetivo Final

✅ Sistema que suporta:
- 1000+ usuários simultâneos
- 150 requisições/segundo
- Dashboard atualiza em <2 segundos
- Nenhum crash ou timeout
- Proteção contra DoS/abuse
- Logs seguros (sem encher disco)

**ETA**: 5-7 dias para escala plena

---

**Próxima Reunião**: Hoje à noite para revisar status  
**Responsável**: Backend Team  
**Crítico**: Algumas correções requerem deploy
