# 🔧 Troubleshooting - Problemas de Login

## ❌ Erro: "Usuário não encontrado" ou "Login ou senha incorretos"

### 🔍 Diagnóstico

Se você consegue acessar http://localhost:5173 mas não consegue fazer login, siga estes passos:

#### 1. Verificar se os usuários foram criados no banco

```bash
docker exec monitora-postgres psql -U postgres -d monitora_dev -c "SELECT nome_usuario, perfil FROM usuarios;"
```

**Esperado:**
```
        nome_usuario        |   perfil   
---------------------------+------------
 superadmin@monitora.local | superadmin
 admin@monitora.local      | admin
 operador@monitora.local   | user
(3 rows)
```

Se retornar vazio: **continue no passo 2**

#### 2. Verificar logs do backend

```bash
docker-compose logs backend --tail=50 | grep -i "login\|admin\|user"
```

Procure por: `Usuário não encontrado` ou `Login falhou`

#### 3. Verificar constraints UNIQUE

```bash
docker exec monitora-postgres psql -U postgres -d monitora_dev \
  -c "SELECT constraint_name FROM information_schema.table_constraints WHERE table_name='usuarios';"
```

**Esperado:**
```
        constraint_name      
--------------------------
 usuarios_pkey
 usuarios_nome_usuario_key   ← IMPORTANTE
 usuarios_email_key          ← IMPORTANTE
 usuarios_telegram_id_key
```

Se faltarem `usuarios_nome_usuario_key` ou `usuarios_email_key`, **vá para SOLUÇÃO**

---

## ✅ SOLUÇÃO

### Opção A: Inserir usuários manualmente (5 minutos)

```bash
cd /home/davi/projetos/197Monitora

# 1. Adicionar constraints UNIQUE
docker exec monitora-postgres psql -U postgres -d monitora_dev -c \
  "ALTER TABLE usuarios ADD CONSTRAINT usuarios_nome_usuario_key UNIQUE (nome_usuario);"

docker exec monitora-postgres psql -U postgres -d monitora_dev -c \
  "ALTER TABLE usuarios ADD CONSTRAINT usuarios_email_key UNIQUE (email);"

# 2. Inserir superadmin
docker exec monitora-postgres psql -U postgres -d monitora_dev -c \
  "INSERT INTO usuarios (nome_usuario, email, nome_completo, telefone, unidade_operador, hash_senha, administrador, ativo, perfil, deve_alterar_senha) 
   VALUES ('superadmin@monitora.local', 'superadmin@monitora.local', 'Super Administrador', '(81)9999-9999', 'COINT', '\$2b\$12\$VRr4z0ig0s4mox.jrUXPeuD4EBnu.7YyVbGRud12m1UfpW5OJOplm', TRUE, TRUE, 'superadmin', FALSE);"

# 3. Inserir admin e operador
docker exec monitora-postgres psql -U postgres -d monitora_dev -c \
  "INSERT INTO usuarios (nome_usuario, email, nome_completo, telefone, unidade_operador, hash_senha, administrador, ativo, perfil, deve_alterar_senha) 
   VALUES ('admin@monitora.local', 'admin@monitora.local', 'Administrador', '(81)8888-8888', 'CODES', '\$2b\$12\$VRr4z0ig0s4mox.jrUXPeuD4EBnu.7YyVbGRud12m1UfpW5OJOplm', TRUE, TRUE, 'admin', FALSE),
          ('operador@monitora.local', 'operador@monitora.local', 'Operador Sistema', '(81)7777-7777', 'Plantão Central', '\$2b\$12\$VRr4z0ig0s4mox.jrUXPeuD4EBnu.7YyVbGRud12m1UfpW5OJOplm', FALSE, TRUE, 'user', FALSE);"
```

### Opção B: Resetar tudo (10 minutos)

```bash
# 1. Parar containers
docker-compose down -v

# 2. Iniciar novamente (melhoria no script garante constraints)
bash docker-setup.sh up
```

---

## 🧪 Testar Login

Após a solução, teste os três usuários:

```bash
# SUPERADMIN
curl -s -X POST "http://localhost:8000/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"login": "superadmin@monitora.local", "password": "password", "orgao": "policiacivil"}' | jq .

# ADMIN
curl -s -X POST "http://localhost:8000/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"login": "admin@monitora.local", "password": "password", "orgao": "policiacivil"}' | jq .

# OPERADOR
curl -s -X POST "http://localhost:8000/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"login": "operador@monitora.local", "password": "password", "orgao": "policiacivil"}' | jq .
```

Todos devem retornar um `access_token` válido.

---

## 📚 Informações Adicionais

### Credenciais Padrão

| Usuário | Senha | Perfil | Role |
|---------|-------|--------|------|
| superadmin@monitora.local | password | superadmin | Super Admin |
| admin@monitora.local | password | admin | Admin |
| operador@monitora.local | password | user | Operador |

### Hash da Senha "password"
```
$2b$12$VRr4z0ig0s4mox.jrUXPeuD4EBnu.7YyVbGRud12m1UfpW5OJOplm
```

### Alternativa de Desenvolvimento

Em modo desenvolvimento, você também pode usar:

```bash
curl -X POST "http://localhost:8000/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"login": "admin", "password": "123456", "orgao": "policiacivil"}'
```

Usuários de dev: `admin`, `operador`, `usuario1`, `usuario2`, `user1`, `user2`  
Senhas de dev: `123456` ou `password`

---

## 🐛 Se o Problema Persistir

1. **Verificar logs do backend:**
   ```bash
   docker-compose logs backend -f
   ```

2. **Verificar conexão com banco:**
   ```bash
   docker exec monitora-postgres pg_isready
   ```

3. **Limpar tudo e recomeçar:**
   ```bash
   docker-compose down -v
   bash docker-setup.sh up
   ```

4. **Contatar suporte com:**
   - Saída de: `docker-compose ps`
   - Saída de: `docker-compose logs backend --tail=50`
   - Saída de: `docker exec monitora-postgres psql -U postgres -d monitora_dev -c "SELECT * FROM usuarios;"`

---

**Versão:** 1.0  
**Atualizado:** 16 de Abril de 2026
