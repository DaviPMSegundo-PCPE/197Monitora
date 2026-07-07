# 🔐 Sistema de Autenticação e Segurança - 197 Monitora

## 📋 Visão Geral

Este documento descreve o sistema de autenticação implementado para o projeto 197 Monitora, que integra a API de autenticação do Expresso Auth com tokens JWT para gerenciar acesso de usuários.

## 🏗️ Arquitetura

### Fluxo de Autenticação

```
Cliente Frontend
    ↓
POST /api/auth/login (login + senha)
    ↓
AuthManager.authenticate_user()
    ↓
API Expresso Auth (http://10.238.83.82/b/auth/v1/auth)
    ↓
Validação de Credenciais
    ↓
Geração JWT Token
    ↓
Retorno Token ao Cliente
    ↓
Cliente armazena Token (localStorage/sessionStorage)
    ↓
Requisições com Authorization: Bearer <token>
    ↓
Validação de Token em Endpoints Protegidos
```

## 🔑 Componentes Principais

### 1. **AuthManager** (`src/auth/auth_manager.py`)

Gerenciador central de autenticação que:
- Valida credenciais contra a API Expresso Auth
- Implementa proteção contra brute force
- Registra logs de tentativas
- Gera tokens JWT

**Recursos de Segurança:**
- ✅ Bloqueio de conta após N tentativas falhadas
- ✅ Timeout de reconexão configurável
- ✅ Rastreamento de IP e User-Agent
- ✅ Logs detalhados de segurança

### 2. **Security Module** (`src/auth/security.py`)

Funções de criptografia e geração de tokens:
- `create_access_token()`: Gera JWT com JTI único
- `verify_token()`: Valida e decodifica JWT
- `hash_password()`: Hash bcrypt de senhas
- `verify_password()`: Validação de senha

### 3. **Models** (`src/auth/models.py`)

Modelos Pydantic para:
- `LoginRequest`: Credenciais de entrada
- `TokenResponse`: Resposta com token
- `AuthenticatedUser`: Dados do usuário autenticado
- `LoginAuditLog`: Log de auditoria de login

### 4. **Dependencies** (`src/auth/dependencies.py`)

Dependências FastAPI para proteção de rotas:
- `get_current_user()`: Valida e extrai usuário do token
- `get_current_user_optional()`: Versão opcional

## 🛠️ Configuração

### Variáveis de Ambiente Necessárias

```bash
# JWT & Authentication
JWT_SECRET_KEY=sua_chave_secreta_muito_segura_aqui_mude_em_producao
JWT_ALGORITHM=HS256
TOKEN_EXPIRE_MINUTES=1440  # 24 horas
TOKEN_REFRESH_EXPIRE_DAYS=7

# External Authentication API (Expresso Auth)
EXPRESSO_AUTH_BASE_URL=http://10.238.83.82/b/auth
EXPRESSO_AUTH_TIMEOUT=30  # segundos
EXPRESSO_AUTH_ORGAO=policiacivil

# Security Settings
MAX_LOGIN_ATTEMPTS=5  # Máximo de tentativas de login
LOCK_TIME_MINUTES=15  # Tempo de bloqueio
PASSWORD_MIN_LENGTH=8

# CORS Settings
CORS_ALLOWED_ORIGINS=http://localhost:3000,http://localhost:5173
```

### Instalação de Dependências

```bash
pip install -r backend/requirements.txt
```

Pacotes adicionados:
- `PyJWT==2.8.1` - Tokens JWT
- `python-jose==3.3.0` - Suporte adicional JWT
- `passlib==1.7.4` - Hash de senhas
- `bcrypt==4.1.1` - Hashing seguro
- `cryptography==41.0.7` - Funções criptográficas
- `email-validator==2.1.0` - Validação de email

## 🔗 Endpoints de Autenticação

### 1. Login

**POST** `/api/auth/login`

Autentica usuário contra Expresso Auth e retorna JWT.

**Request:**
```json
{
    "login": "usuario.teste",
    "password": "senha123!",
    "orgao": "policiacivil"
}
```

**Response (200 OK):**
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

**Response (401 Unauthorized):**
```json
{
    "detail": "Login ou senha incorretos."
}
```

**Características:**
- Integração com API Expresso Auth
- Geração de token JWT único por login
- Rastreamento de IP e User-Agent
- Proteção contra brute force (bloqueio após 5 tentativas)
- Logs de auditoria completos

### 2. Verificar Token

**GET** `/api/auth/verify`

Valida se um token JWT é válido.

**Request:**
```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response (200 OK):**
```json
{
    "status": "valid",
    "user": {
        "login": "usuario.teste",
        "orgao": "policiacivil",
        "system": "197Monitora"
    },
    "timestamp": "2026-04-10T10:00:00.123456"
}
```

**Response (401 Unauthorized):**
```json
{
    "detail": "Token inválido ou expirado"
}
```

### 3. Obter Dado Usuário Atual

**GET** `/api/auth/me`

Retorna informações do usuário autenticado.

**Request:**
```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response (200 OK):**
```json
{
    "login": "usuario.teste",
    "orgao": "policiacivil",
    "system": "197Monitora",
    "token_id": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
    "issued_at": 1712747400,
    "expires_at": 1712833800
}
```

## 🛡️ Usando Autenticação em Endpoints

### Exemplo: Proteger um Endpoint

```python
from fastapi import Depends
from src.auth.dependencies import get_current_user
from src.auth.models import AuthenticatedUser

@app.get("/api/protected-route")
async def protected_route(current_user: AuthenticatedUser = Depends(get_current_user)):
    """Endpoint protegido por autenticação JWT"""
    return {
        "message": f"Bem-vindo, {current_user.login}!",
        "orgao": current_user.orgao
    }
```

### Exemplo: Cliente Frontend (JavaScript/Vue)

```javascript
// Login
const loginResponse = await fetch('http://localhost:8000/api/auth/login', {
    method: 'POST',
    headers: {
        'Content-Type': 'application/json'
    },
    body: JSON.stringify({
        login: 'usuario.teste',
        password: 'senha123!',
        orgao: 'policiacivil'
    })
});

const tokenData = await loginResponse.json();

// Armazenar token
localStorage.setItem('access_token', tokenData.access_token);

// Usar token em requisições futuras
const protectedResponse = await fetch('http://localhost:8000/api/protected-route', {
    headers: {
        'Authorization': `Bearer ${tokenData.access_token}`
    }
});

const data = await protectedResponse.json();
console.log(data);
```

### Exemplo: Cliente Python

```python
import requests

# Login
login_response = requests.post(
    'http://localhost:8000/api/auth/login',
    json={
        'login': 'usuario.teste',
        'password': 'senha123!',
        'orgao': 'policiacivil'
    }
)

token_data = login_response.json()
access_token = token_data['access_token']

# Usar token em requisições futuras
headers = {
    'Authorization': f'Bearer {access_token}'
}

protected_response = requests.get(
    'http://localhost:8000/api/protected-route',
    headers=headers
)

print(protected_response.json())
```

## 🔍 Estrutura do JWT Token

O token JWT contém as seguintes informações:

```json
{
    "jti": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",  // ID único do token
    "login": "usuario.teste",                       // Login do usuário
    "system": "197Monitora",                        // Sistema emissor
    "orgao": "policiacivil",                        // Órgão do usuário
    "iat": 1712747400,                              // Issued At (timestamp)
    "exp": 1712833800                               // Expiration (timestamp)
}
```

## 🔐 Boas Práticas de Segurança Implementadas

### 1. **Proteção contra Brute Force**
- Limite de 5 tentativas de login
- Bloqueio por 15 minutos após limite
- Rastreamento por login do usuário

### 2. **Tokens JWT**
- ID único (JTI) para cada token
- Assinatura HMAC-SHA256
- Expiração configurável (padrão: 24h)
- Sem armazenamento de senhas no token

### 3. **Hash de Senhas**
- Bcrypt com salt
- Nunca senhas em texto plano
- Comparação segura

### 4. **Logging e Auditoria**
- Login de todas as tentativas
- Rastreamento de IP e User-Agent
- Timestamps em UTC
- Registro de falhas e bloqueios

### 5. **Validação de Entrada**
- Verificação de credenciais obrigatórias
- Timeout de conexão configurável
- Tratamento de erros robusto

### 6. **CORS Seguro**
- Whitelist de origens configuráveis
- Suporte a credenciais
- Headers de segurança

## 📊 Fluxo de Integração com Expresso Auth

A integração com a API Expresso Auth segue este fluxo:

```
1. Cliente envia login + senha
   ↓
2. 197 Monitora valida entrada
   ↓
3. Envia credenciais para Expresso Auth
   POST http://10.238.83.82/b/auth/v1/auth
   {
     "login": "usuario.teste",
     "pass": "senha123!",
     "orgao": "policiacivil"
   }
   ↓
4. Expresso Auth valida e retorna informações
   Resposta bem-sucedida: HTTP 200 com { login, nome, ... }
   Resposta falha: HTTP 401
   ↓
5. 197 Monitora gera JWT token
   ↓
6. Retorna token ao cliente
```

## ⚙️ Configuração em Produção

### Checklist de Segurança

- [ ] **JWT_SECRET_KEY**: Usar chave forte e aleatória (mínimo 32 caracteres)
- [ ] **EXPRESSO_AUTH_BASE_URL**: Usar HTTPS em produção
- [ ] **Database**: Usar senha forte
- [ ] **CORS_ALLOWED_ORIGINS**: Restring apenas domínios de produção
- [ ] **DEBUG_MODE**: Desativar em produção
- [ ] **LOG_LEVEL**: Usar ERROR ou WARNING em produção
- [ ] **Certificados SSL**: Implementar HTTPS
- [ ] **Rate Limiting**: Considerar implementar limite global de requisições

### Exemplos de Chaves Seguras

```bash
# Gerar SECRET_KEY (64 caracteres)
JWT_SECRET_KEY=$(openssl rand -hex 32)

# Gerar senha de database (32 caracteres)
DATABASE_PASSWORD=$(openssl rand -base64 32)
```

## 🐛 Troubleshooting

### Erro: "Token inválido ou expirado"
- Verificar se JWT_SECRET_KEY está correto
- Verificar se token não expirou
- Verificar se algoritmo JWT_ALGORITHM está correto

### Erro: "Credenciais inválidas"
- Verificar credenciais no Expresso Auth
- Verificar se EXPRESSO_AUTH_BASE_URL está acessível
- Verificar logs de segurança

### Erro: "Conta bloqueada"
- Aguardar LOCK_TIME_MINUTES
- Ou resetar contador (em desenvolvimento)

### Erro: "Serviço de autenticação indisponível"
- Verificar se API Expresso Auth está rodando
- Verificar conectividade de rede
- Verificar EXPRESSO_AUTH_TIMEOUT

## 📚 Referências

- [JWT.io](https://jwt.io) - JSON Web Tokens
- [FastAPI Security](https://fastapi.tiangolo.com/tutorial/security/)
- [OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html)
- [Bcrypt](https://github.com/pyca/bcrypt)

## 📝 Melhorias Futuras

- [ ] Implementar refresh tokens
- [ ] Adicionar suporte a MFA
- [ ] Implementar rate limiting global
- [ ] Adicionar log de auditoria em banco de dados
- [ ] Suporte a múltiplos sistemas (integração com múltiplas APIs)
- [ ] Dashboard de segurança
- [ ] Webhooks de eventos de segurança

---

**Última atualização:** 10 de Abril de 2026
