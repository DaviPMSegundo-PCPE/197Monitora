# 🚀 Guia de Instalação e Configuração - Sistema de Autenticação

## 📋 Sumário da Implementação

Sistema completo de autenticação e segurança implementado para o projeto 197 Monitora, integrando:

✅ **Autenticação JWT** - Tokens seguros com expiração configurável
✅ **Integração Expresso Auth** - Reutiliza API corporativa existente
✅ **Proteção Brute Force** - Bloqueio automático após múltiplas tentativas
✅ **Logging de Auditoria** - Rastreamento de logins e tentativas
✅ **Boas Práticas de Segurança** - CORS, validação entrada, criptografia

---

## 🔧 Passos de Instalação

### 1️⃣ **Atualizar Dependências**

```bash
# Ir para o diretório backend
cd /home/davi/projetos/197Monitora/backend

# Instalar/atualizar pacotes
pip install -r requirements.txt
```

**Pacotes adicionados automaticamente:**
- `PyJWT==2.8.1` - Tokens JWT
- `python-jose==3.3.0` - Suporte JWT
- `passlib==1.7.4` - Hash seguro
- `bcrypt==4.1.1` - Bcrypt
- `cryptography==41.0.7` - Criptografia
- `email-validator==2.1.0` - Validação

### 2️⃣ **Configurar Variáveis de Ambiente**

```bash
# Copiar template de variáveis
cp .env.example .env

# Editar .env com suas configurações
nano .env  # ou seu editor preferido
```

**Variáveis críticas a configurar:**

```bash
# === JWT e Autenticação ===
JWT_SECRET_KEY=sua_chave_secreta_muito_segura_aqui_64caracteres_aleatorios
JWT_ALGORITHM=HS256
TOKEN_EXPIRE_MINUTES=1440      # 24 horas

# === API Expresso Auth ===
EXPRESSO_AUTH_BASE_URL=http://10.238.83.82/b/auth
EXPRESSO_AUTH_ORGAO=policiacivil
EXPRESSO_AUTH_TIMEOUT=30

# === Segurança ===
MAX_LOGIN_ATTEMPTS=5
LOCK_TIME_MINUTES=15

# === CORS ===
CORS_ALLOWED_ORIGINS=http://localhost:3000,http://localhost:5173
```

### 3️⃣ **Gerar Chaves Seguras**

```bash
# Gerar chave JWT segura (64 caracteres)
openssl rand -hex 32

# Exemplo de saída:
# a1b2c3d4e5f6789012345678901234567890abcdef1234567890abcdef123456

# Adicionar ao .env:
JWT_SECRET_KEY=a1b2c3d4e5f6789012345678901234567890abcdef1234567890abcdef123456
```

### 4️⃣ **Estrutura de Diretórios Criada**

```
backend/src/
├── auth/                       # 🆕 Novo módulo de autenticação
│   ├── __init__.py
│   ├── auth_manager.py         # Lógica de autenticação
│   ├── dependencies.py         # Dependências FastAPI
│   ├── models.py               # Modelos Pydantic
│   └── security.py             # Funções de segurança
├── bot/
├── database/
├── location/
├── user/
└── utils/
    └── config.py               # ✏️ Atualizado com nova config
```

---

## 🧪 Testando a Implementação

### Teste Manual com cURL

#### 1️⃣ Login

```bash
curl -X POST "http://localhost:8000/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "login": "usuario.teste",
    "password": "senha123!",
    "orgao": "policiacivil"
  }'
```

**Resposta esperada (200 OK):**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refresh_token": null,
  "token_type": "bearer",
  "expires_in": 86400,
  "user_info": {
    "login": "usuario.teste",
    "nome": "João Silva",
    "orgao": "policiacivil"
  }
}
```

#### 2️⃣ Verificar Token

```bash
curl -X GET "http://localhost:8000/api/auth/verify" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
```

#### 3️⃣ Obter Dados do Usuário

```bash
curl -X GET "http://localhost:8000/api/auth/me" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
```

### Teste com Python

```python
# Executar script de testes
cd /home/davi/projetos/197Monitora/backend
python tests_auth.py
```

### Teste com Postman

1. Importar coleção (se disponível) ou criar requisições manualmente
2. Endpoint de login: `POST http://localhost:8000/api/auth/login`
3. Incluir token no header: `Authorization: Bearer <token>`

---

## 🛡️ Recursos de Segurança Implementados

### ✅ Proteção contra Brute Force
- Máximo de 5 tentativas de login
- Bloqueio automático por 15 minutos
- Rastreamento por usuário

### ✅ Tokens JWT Seguros
- ID único (JTI) por token
- Assinatura HMAC-SHA256
- Expiração configurável
- Sem dados sensíveis

### ✅ Hash de Senhas
- Bcrypt com salt automático
- Nunca transmite senhas
- Comparação segura

### ✅ Logging e Auditoria
- Todos os logins registrados
- IP do cliente rastreado
- User-Agent armazenado
- Timestamps precisos

### ✅ CORS Configurável
- Whitelist de domínios
- Origin validation
- Headers de segurança

---

## 📚 Documentação Arquivos

| Arquivo | Descrição |
|---------|-----------|
| `AUTHENTICATION.md` | 📖 Documentação completa de autenticação |
| `tests_auth.py` | 🧪 Exemplos e testes de autenticação |
| `.env.example` | ⚙️ Variáveis de ambiente com exemplos |
| `backend/src/auth/` | 🔐 Módulo de autenticação |

---

## 🚨 Troubleshooting

### Erro: "ModuleNotFoundError: No module named 'jose'"

```bash
# Instalar dependências novamente
pip install -r requirements.txt --upgrade
```

### Erro: "EXPRESSO_AUTH_BASE_URL connection refused"

- Verificar se URL está correta
- Verificar conectividade com IP 10.238.83.82
- Verificar timeout (30 segundos)

```bash
# Testar conectividade
ping 10.238.83.82
curl http://10.238.83.82/b/auth/v1/auth
```

### Erro: "Token inválido"

- Verificar se `JWT_SECRET_KEY` está correto
- Verificar se token não expirou
- Verificar se token foi copiado corretamente

### Erro: "Conta bloqueada"

- Aguardar 15 minutos (valor padrão de `LOCK_TIME_MINUTES`)
- Ou resetar contador em desenvolvimento

---

## 🔄 Fluxo de Autenticação Resumido

```
Frontend
   ↓
[Login Form]
   ↓
POST /api/auth/login {login, password, orgao}
   ↓
Backend - AuthManager
   ├─ Valida entrada
   ├─ Verifica tentativas (brute force)
   ├─ Conecta à API Expresso Auth
   └─ Gera JWT Token
   ↓
[Token Retornado]
   ↓
Frontend armazena em localStorage/sessionStorage
   ↓
GET /api/dados/protegidos
Authorization: Bearer <token>
   ↓
Backend - Middleware
   ├─ Verifica token
   ├─ Extrai usuário
   └─ Autoriza acesso
   ↓
[Dados Retornados]
```

---

## 📋 Checklist de Configuração

- [ ] ✅ Instalou dependências com `pip install -r requirements.txt`
- [ ] ✅ Copiou `.env.example` para `.env`
- [ ] ✅ Configurou `JWT_SECRET_KEY` com valor seguro
- [ ] ✅ Verificou `EXPRESSO_AUTH_BASE_URL`
- [ ] ✅ Testou login com cURL/Postman
- [ ] ✅ Verificou logs da API
- [ ] ✅ Testou endpoint protegido
- [ ] ✅ Configurou CORS para domínios corretos
- [ ] ✅ Leu documentação em `AUTHENTICATION.md`

---

## 📞 Próximos Passos

1. **Integrar com Frontend Vue.js**
   - Implementar login form
   - Armazenar token
   - Adicionar Bearer token em requisições

2. **Expandir Segurança**
   - Implementar refresh tokens
   - Adicionar MFA (Multi-Factor Authentication)
   - Rate limiting global

3. **Melhorias**
   - Persistir logs em banco de dados
   - Dashboard de segurança
   - Webhooks de eventos

---

## 🎯 Endpoints Disponíveis

| Método | Endpoint | Autenticação | Descrição |
|--------|----------|-------------|-----------|
| `POST` | `/api/auth/login` | ✗ | Login do usuário |
| `GET` | `/api/auth/verify` | ✓ | Verifica token |
| `GET` | `/api/auth/me` | ✓ | Dados do usuário |

---

🎉 **Sistema de autenticação implementado com sucesso!**

Para mais detalhes, consulte a documentação em `AUTHENTICATION.md`.
