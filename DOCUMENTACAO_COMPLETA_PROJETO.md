# Documentação Completa do Projeto 197 Monitora

## 1. Visão Geral

O 197 Monitora é uma plataforma de monitoramento de localização com:

- Backend FastAPI para autenticação, gestão de operadores, clientes e monitoramento.
- Frontend Vue.js para operação (dashboard, usuários e senha).
- Bot Telegram para coleta de localização e controle de compartilhamento.
- PostgreSQL como banco principal e Redis para cache/sessão.
- Frontend de manutenção em container separado para janelas de indisponibilidade planejada.

## 2. Estrutura de Containers (Docker)

Definida em `docker-compose.yml`:

- `postgres`: banco de dados PostgreSQL.
- `redis`: cache/session store.
- `backend`: API FastAPI (Gunicorn).
- `frontend`: interface principal Vue/Vite (produção/operação).
- `maintenance-frontend` (profile `maintenance`): tela estática de indisponibilidade na mesma porta do frontend principal.
- `bot`: integração Telegram para fluxo de compartilhamento e localização.

## 3. Frontend de Manutenção

Pasta: `maintenance-frontend/`

- `Dockerfile`: imagem Nginx com página estática.
- `nginx.conf`: roteamento simples para `index.html`.
- `index.html`: tela de indisponibilidade temporária.

### Função

Permitir troca operacional rápida entre frontend principal e tela de manutenção sem alterar backend/banco:

- Parar `frontend`.
- Subir `maintenance-frontend` na mesma porta (`5173`).
- Após atualização, fazer o caminho inverso.

## 4. Frontend de Produção (Vue)

Base: `frontend/src/`

### Arquivos principais

- `main.js`: bootstrap do app e rotas.
- `App.vue`: shell principal, navegação e logout.
- `pages/Dashboard.vue`: mapa em tempo real, busca de dispositivo, parada manual com justificativa.
- `pages/Users.vue`: CRUD de operadores com modais (criar/editar/reset senha).
- `pages/Login.vue`: autenticação e redirecionamento conforme política de senha.
- `pages/Settings.vue`: alteração de senha do usuário autenticado.
- `services/api.js`: cliente HTTP para endpoints da API.
- `services/auth.js`: gestão de token, sessão e helpers de papel/permissão.

### Lógicas relevantes no frontend

- Mapa com interação completa (zoom e pan) e seleção de cliente por clique no marcador.
- Marcador de aparelho (ícone de celular) para clientes monitorados.
- Painel de parada de monitoramento com motivo obrigatório.
- Separação de domínios:
  - Dashboard: clientes em monitoramento.
  - Users: operadores administrativos.

## 5. Backend (FastAPI)

Base: `backend/src/`

### `api.py` (arquivo central da API)

Responsabilidades:

- Health checks (`/`, `/health`, `/api/health`).
- Autenticação JWT (`/api/auth/login`, `/verify`, `/me`, `/change-password`).
- Gestão de operadores (`/api/users`, `/api/user-levels`, reset de senha etc.).
- Gestão de clientes (`/api/clients`).
- Localização (`/api/locations/live`, `/search`, `/latest/{user_id}`, `/history/{user_id}`).
- Compartilhamento e permissões (`/api/permissions/*`, `/api/share/permissions/*`).
- Sessões e monitoramento (`/api/sessions/{user_id}`, `/api/monitoring/reasons`, `/api/monitoring/stop`).

### Módulos por pasta

#### `auth/`

- `auth_manager.py`: fluxo de autenticação e emissão de token.
- `security.py`: hash/verificação de senha, criação e validação JWT.
- `dependencies.py`: dependências de autenticação/autorizações para FastAPI.
- `models.py`: modelos Pydantic de autenticação.

#### `database/`

- `postgresql_manager.py`: pool de conexões, inicialização/migração de schema e execução SQL.
- `db_manager.py`: camada de banco legada (fallback/compatibilidade).

#### `location/`

- `location_manager.py`: gravação/consulta de localização, sessões ativas, parada com justificativa e reconciliação no startup.
- `permission_manager.py`: permissões com expiração, lembretes e encerramento automático por fim de período.
- `expiration_scheduler.py`: job periódico de expiração.
- `location_buffer.py`: buffer de localização (otimização em carga).
- `location_service.py`: estrutura/modelo de localização.

#### `user/`

- `user_manager.py`: CRUD de usuário e operações de permissão.
- `user_model.py`: modelo de usuário.

#### `bot/`

- `telegram_bot.py`: comandos do bot, coleta de telefone (texto/contato), compartilhamento por duração, verificação SMS e envio de localização.

#### `utils/`

- `config.py`: leitura centralizada de variáveis de ambiente.
- `logger.py`: logging estruturado.
- `rate_limiter.py`: proteção básica de endpoints.
- `redis_client.py`: integração de cache/sessão.

## 6. Endpoints principais (resumo)

### Health

- `GET /`
- `GET /health`
- `GET /api/health`

### Autenticação

- `POST /api/auth/login`
- `GET /api/auth/verify`
- `GET /api/auth/me`
- `POST /api/auth/change-password`

### Operadores

- `GET /api/users`
- `GET /api/users/{user_id}`
- `POST /api/users`
- `PUT /api/users/{user_id}`
- `DELETE /api/users/{user_id}`
- `POST /api/users/{user_id}/reset-password`
- `GET /api/users/telegram/{telegram_id}`
- `GET /api/user-levels`

### Clientes e localização

- `GET /api/clients`
- `GET /api/locations/live`
- `GET /api/locations/search`
- `GET /api/locations/latest/{user_id}`
- `GET /api/locations/history/{user_id}`

### Compartilhamento e monitoramento

- `GET /api/permissions/{user_id}`
- `POST /api/permissions/{user_id}/{authorized_user_id}`
- `DELETE /api/permissions/{user_id}/{authorized_user_id}`
- `GET /api/share/permissions/shared`
- `GET /api/share/permissions/received`
- `GET /api/share/permissions/{permission_id}`
- `DELETE /api/share/permissions/{permission_id}/revoke`
- `GET /api/sessions/{user_id}`
- `GET /api/monitoring/reasons`
- `POST /api/monitoring/stop`

## 7. Banco de Dados e Conexão da API

### Como a API conecta no PostgreSQL

1. `Config` (em `utils/config.py`) lê variáveis de ambiente.
2. `PostgreSQLManager` monta DSN (`postgresql://user:pass@host:port/db`).
3. Cria pool de conexões (`SimpleConnectionPool`) para escala.
4. Normaliza placeholders SQL (`?` -> `%s`) para compatibilidade de consultas.
5. Inicializa/migra schema na subida da aplicação.

### Variáveis principais

- `DATABASE_HOST`
- `DATABASE_PORT`
- `DATABASE_USER`
- `DATABASE_PASSWORD`
- `DATABASE_NAME`

### Boas práticas aplicadas

- Pool de conexões (melhor throughput).
- Índices em campos de consulta frequente.
- Criação idempotente de tabela/coluna.
- Logs de auditoria de ações de monitoramento.
- Registro de motivo e autor da parada de monitoramento.

## 8. Tabelas principais do domínio

Tabelas efetivamente usadas no fluxo atual:

- `users`
- `locations`
- `location_permissions`
- `active_sessions`
- `monitoring_reason_codes`
- `action_logs`
- `jwt_tokens`

Tabelas adicionais encontradas no schema (uso legado/expansão):

- `audit_logs`
- `monitoring_sessions`

Para dicionário completo de colunas, consulte `DOCUMENTACAO_TABELAS_BANCO.md`.

## 9. Fluxo operacional resumido

1. Cliente inicia compartilhamento no bot (com telefone e validação).
2. Bot cria permissões e sessão ativa.
3. Frontend mostra apenas clientes realmente monitorados (sessão ativa + localização recente).
4. Operador pode interromper manualmente com justificativa auditável.
5. Expiração automática encerra monitoramento com motivo padrão.

## 10. Segurança e auditoria

- RBAC para operadores (`superadmin`, `admin`, `user`).
- Cliente (`role=client`) separado do domínio de operadores.
- JWT com validação de sessão.
- Logs de ação em monitoramento com `stopped_by`, `stop_reason_code`, `stop_reason`, `stopped_at`.
