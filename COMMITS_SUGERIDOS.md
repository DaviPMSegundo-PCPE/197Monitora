# 📝 Commits Sugeridos - Sistema de Autenticação

Use estes commits para organizar o controle de versão do projeto.

## Ordem Sugerida de Commits

### 1️⃣ Dependências
```bash
git add backend/requirements.txt
git commit -m "feat(auth): adicione dependências de autenticação

- PyJWT==2.8.1 para tokens JWT
- passlib==1.7.4 para hashing seguro
- bcrypt==4.1.1 para bcrypt
- cryptography==41.0.7 para operações criptográficas
- email-validator==2.1.0 para validação
"
```

### 2️⃣ Configuração
```bash
git add backend/src/utils/config.py .env.example
git commit -m "feat(auth): adicione variáveis de configuração de autenticação

- JWT_SECRET_KEY, JWT_ALGORITHM, TOKEN_EXPIRE_MINUTES
- EXPRESSO_AUTH_BASE_URL, EXPRESSO_AUTH_TIMEOUT
- MAX_LOGIN_ATTEMPTS, LOCK_TIME_MINUTES
- CORS_ALLOWED_ORIGINS configurável

[skip tests]
"
```

### 3️⃣ Módulo de Autenticação
```bash
git add backend/src/auth/
git commit -m "feat(auth): implemente módulo completo de autenticação

- auth_manager.py: integração com Expresso Auth
- security.py: funções JWT, bcrypt, hash
- models.py: modelos Pydantic para validação
- dependencies.py: guards FastAPI para proteção

Recursos:
- Proteção contra brute force (5 tentativas + 15 min)
- Tokens JWT com JTI único
- Integração com API corporativa Expresso Auth
- Logging completo de auditoria
"
```

### 4️⃣ Endpoints
```bash
git add backend/src/api.py
git commit -m "feat(auth): adicione endpoints de autenticação à API

Novos endpoints:
- POST /api/auth/login: autenticar contra Expresso Auth
- GET /api/auth/verify: verificar JWT token (protegido)
- GET /api/auth/me: dados do usuário autenticado (protegido)

Recursos:
- Rastreamento de IP e User-Agent
- Tratamento de erros robusto
- Documentação Swagger completa
"
```

### 5️⃣ Testes
```bash
git add backend/tests_auth.py
git commit -m "test(auth): adicione testes de autenticação

Testes inclusos:
- test_login_success: login bem-sucedido
- test_login_invalid_credentials: credenciais inválidas
- test_login_brute_force_protection: proteção brute force
- test_verify_token_*: validação de tokens
- test_get_current_user_info: dados do usuário

Exemplos:
- exemplo_login_completo()
- exemplo_teste_brute_force()
"
```

### 6️⃣ Documentação
```bash
git add AUTHENTICATION.md INSTALACAO_AUTENTICACAO.md INTEGRACAO_FRONTEND.md SEGURANCA_PRODUCAO.md RESUMO_IMPLEMENTACAO.md QUICK_START_AUTH.md
git commit -m "docs(auth): adicione documentação completa do sistema de autenticação

Documentos criados:
- AUTHENTICATION.md: documentação técnica completa
- INSTALACAO_AUTENTICACAO.md: guia de instalação passo-a-passo
- INTEGRACAO_FRONTEND.md: integração Vue.js com exemplos
- SEGURANCA_PRODUCAO.md: checklist de segurança em produção
- RESUMO_IMPLEMENTACAO.md: resumo visual da implementação
- QUICK_START_AUTH.md: quick start de 5 minutos

Cobertura:
- Arquitetura e fluxo de autenticação
- Configuração e instalação
- Uso de endpoints
- Testes manuais
- Boas práticas de segurança
- Troubleshooting
"
```

## 📋 Script Completo para Commits

```bash
#!/bin/bash

# Script para fazer todos os commits de uma vez

git add backend/requirements.txt
git commit -m "feat(auth): adicione dependências de autenticação"

git add backend/src/utils/config.py .env.example
git commit -m "feat(auth): adicione variáveis de configuração"

git add backend/src/auth/
git commit -m "feat(auth): implemente módulo de autenticação"

git add backend/src/api.py
git commit -m "feat(auth): adicione endpoints de autenticação"

git add backend/tests_auth.py
git commit -m "test(auth): adicione testes de autenticação"

git add *.md
git commit -m "docs(auth): adicione documentação completa"

# Verificar commits
git log --oneline | head -6

# Sugerido: Fazer um PR para main
# git push origin feature/autenticacao
```

## 🏷️ Tags Sugeridas

```bash
# Tag de versão
git tag -a v1.0.0-auth -m "Sistema de autenticação implementado

Recursos:
- JWT tokens
- Integração Expresso Auth
- Proteção brute force
- Logging de auditoria
- Documentação completa
"

git push origin v1.0.0-auth
```

## 📊 Versioning Semântico

```
1.0.0-auth
  ↓ ↓ ↓
  | | └── Patch (correções de bugs)
  | └──── Minor (novas funcionalidades)
  └────── Major (mudanças incompatíveis)
```

**Para próximas versões:**
- `1.1.0-auth`: Adicionar refresh tokens
- `1.2.0-auth`: Adicionar MFA
- `2.0.0-auth`: Mudança incompatível (ex: nova API)

## 🔄 Pull Request Template

```markdown
# Autenticação e Segurança - Sistema de Login 197 Monitora

## Descrição
Implementação completa de sistema de autenticação com integração à API Expresso Auth, tokens JWT, proteção contra brute force e logging de auditoria.

## Tipo de Mudança
- [x] 🆕 Nova funcionalidade
- [x] 📝 Documentação
- [ ] 🐛 Correção de bug
- [ ] 🔄 Refatoração

## Mudanças Realizadas

### Backend
- ✅ Módulo de autenticação (`src/auth/`)
- ✅ Endpoints de login (`/api/auth/login`, `/api/auth/verify`, `/api/auth/me`)
- ✅ Integração Expresso Auth
- ✅ Proteção brute force
- ✅ Logging de auditoria

### Configuração
- ✅ Variáveis de ambiente (`config.py`, `.env.example`)
- ✅ Dependências (`requirements.txt`)

### Documentação
- ✅ AUTHENTICATION.md
- ✅ INSTALACAO_AUTENTICACAO.md
- ✅ INTEGRACAO_FRONTEND.md
- ✅ SEGURANCA_PRODUCAO.md
- ✅ Testes (tests_auth.py)

## Testing

- [ ] Testes locais executados
- [ ] Login com credenciais válidas funcionando
- [ ] Endpoints protegidos requerem token
- [ ] Proteção brute force ativa
- [ ] Logs de auditoria gravados

## Security Checklist

- [x] Sem secrets em código
- [x] Validação de entrada
- [x] Proteção CORS
- [x] JWT com expiração
- [x] Senha protegida com bcrypt
- [x] Logging de tentativas

## Screenshots (se aplicável)
(Descrever aqui o que foi testado)

## Relacionados
Closes #XXX (se houver issue)
Related to #YYY

## Notas Adicionais
- Ler QUICK_START_AUTH.md para teste rápido
- Ler SEGURANCA_PRODUCAO.md antes de deploy
- Seguir INTEGRACAO_FRONTEND.md para completar frontend
```

## 🚀 Antes de Merge

```bash
# 1. Verificar se todos os testes passam
python backend/tests_auth.py

# 2. Verificar linting
flake8 backend/src/auth/

# 3. Verificar imports
python -c "from src.auth import AuthManager"

# 4. Verificar documentação
ls -la *.md | grep -i auth

# 5. Fazer push
git push origin feature/autenticacao

# 6. Abrir PR e aguardar review
```

## 📈 Gitflow Workflow

```
develop branch
    ↓
    ├── feature/autenticacao
    │   ├── auth_setup
    │   ├── endpoints
    │   └── docs
    │   (PR → develop)
    │
    ├── feature/frontend-integration
    │   (futura)
    │
    └── bugfix/security-issue
        (se necessário)

main branch (releases)
    ↑
    (merge de develop)
```

---

## 📝 Convenções de Commit

Use o padrão Conventional Commits:

```
<tipo>(<escopo>): <assunto>

<corpo>

<rodapé>

Tipos:
- feat: nova funcionalidade
- fix: correção de bug
- docs: documentação
- style: formatação
- refactor: refatoração
- perf: performance
- test: testes

Escopos:
- auth: autenticação
- security: segurança
- api: API
- config: configuração
- deps: dependências
```

Exemplos:
```
feat(auth): adicione endpoint de login
fix(auth): corrija validação de token expirado
docs(auth): update AUTHENTICATION.md
```

---

Boa sorte com os commits! 🚀
