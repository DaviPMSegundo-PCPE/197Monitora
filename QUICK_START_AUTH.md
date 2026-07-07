# ⚡ QUICK START - Sistema de Autenticação (5 minutos)

## 📦 Instalação (1 min)

```bash
# 1. Ir para backend
cd /home/davi/projetos/197Monitora/backend

# 2. Instalar/atualizar pacotes
pip install -r requirements.txt --upgrade
```

## ⚙️ Configuração (2 min)

```bash
# 3. Copiar variáveis de ambiente
cp ../.env.example ../.env

# 4. Gerar chave JWT segura
openssl rand -hex 32
# Copiar output

# 5. Editar .env
nano ../.env

# Colar a chave em JWT_SECRET_KEY
JWT_SECRET_KEY=<colar-aqui>

# Salvar: Ctrl+O, Enter, Ctrl+X
```

## 🚀 Iniciar (1 min)

```bash
# 6. Iniciar servidor FastAPI
python -m uvicorn src.api:app --reload --host 127.0.0.1 --port 8000
```

Saída esperada:
```
INFO:     Started server process [12345]
INFO:     Waiting for application startup.
INFO:     Application startup complete.
INFO:     Uvicorn running on http://127.0.0.1:8000
```

## 🧪 Testar (1 min)

### Terminal novo:

```bash
# 7. Testar login
curl -X POST "http://localhost:8000/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "login": "usuario.teste",
    "password": "senha123!",
    "orgao": "policiacivil"
  }'
```

Resposta esperada:
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "bearer",
  "expires_in": 86400,
  "user_info": {
    "login": "usuario.teste",
    "nome": "João Silva",
    "orgao": "policiacivil"
  }
}
```

## 🔐 Usar Token (1 min)

```bash
# 8. Copiar o token da resposta anterior
TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."

# 9. Testar endpoint protegido
curl -X GET "http://localhost:8000/api/auth/me" \
  -H "Authorization: Bearer $TOKEN"
```

Resposta esperada:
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

---

## ✅ Pronto!

Sistema de autenticação está rodando! 🎉

### Próximos passos:
1. Ler `AUTHENTICATION.md` para mais detalhes
2. Integrar com frontend usando `INTEGRACAO_FRONTEND.md`
3. Revisar segurança em `SEGURANCA_PRODUCAO.md`
4. Testar em ambiente de staging

---

## 🆘 Troubleshooting Rápido

### Erro: "ModuleNotFoundError"
```bash
pip install -r requirements.txt --upgrade
```

### Erro: "connection refused" (Expresso Auth)
```bash
# Testar conectividade
curl http://10.238.83.82/b/auth/v1/auth

# Se não funcionar, verificar firewall/VPN
```

### Erro: "Token inválido"
- Verificar se `JWT_SECRET_KEY` está na variável de ambiente
- Copiar token completo (sem quebras de linha)

### Servidor não inicia
```bash
# Verificar se porta 8000 está livre
lsof -i :8000

# Se não estiver, mudar porta
python -m uvicorn src.api:app --port 8001
```

---

## 📚 Documentação Completa

| Arquivo | Para quem | Tempo |
|---------|----------|-------|
| **AUTHENTICATION.md** | Developers | 15 min |
| **INTEGRACAO_FRONTEND.md** | Frontend devs | 20 min |
| **SEGURANCA_PRODUCAO.md** | DevOps/Sec | 30 min |
| **INSTALACAO_AUTENTICACAO.md** | SysAdmins | 10 min |

---

⚡ **Pronto para desenvolver!** ⚡
