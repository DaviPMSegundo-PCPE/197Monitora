# 🔐 Guia de Segurança - Produção e Boas Práticas

## 📋 Visão Geral

Documento abrangente com todas as práticas de segurança implementadas no sistema de autenticação do 197 Monitora para ambiente de produção.

---

## 🛡️ Boas Práticas de Segurança Implementadas

### 1. Autenticação JWT Seguro

✅ **JTI (JWT ID) Único**
- Cada token recebe um ID único
- Previne reuso de tokens
- Facilita revogação de tokens específicos

✅ **Assinatura HMAC-SHA256**
- Algoritmo criptográfico forte
- Verifica integridade do token
- Impossível forjar sem a chave

✅ **Expiração Configurável**
- Tokens expiram após X minutos
- Reduz impacto de tokens vazados
- Força re-autenticação periódica

✅ **Sem Armazenamento de Senhas**
- Token contém apenas dados públicos
- Senhas nunca são armazenadas no token
- Senhas validadas apenas durante login

### 2. Proteção contra Brute Force

✅ **Limite de Tentativas**
```
Máximo de 5 tentativas falhadas
Bloqueio automático por 15 minutos
Rastreamento por login do usuário
```

✅ **Implementação**
```python
# AuthManager valida automaticamente
if login_attempts[user] > MAX_LOGIN_ATTEMPTS:
    lock_account(user)
```

### 3. Hash Seguro de Senhas

✅ **Bcrypt com Salt**
- Salt aleatório por senha
- Computacionalmente caro (lento)
- Resistente a ataques de dicionário

### 4. Validação de Entrada

✅ **Pydantic Models**
```python
class LoginRequest(BaseModel):
    login: str = Field(..., min_length=1)
    password: str = Field(..., min_length=1)
    orgao: str
```

✅ **Tipos Validados**
- Email validation
- Length checks
- Pattern matching

### 5. Logging e Auditoria

✅ **Todas as Tentativas Registradas**
- IP do cliente
- User-Agent
- Referer
- Origin
- Timestamp
- Status (sucesso/falha)

✅ **Exemplo de Log**
```json
{
  "timestamp": "2026-04-10T10:00:00Z",
  "login": "usuario.teste",
  "ip": "192.168.1.100",
  "user_agent": "Mozilla/5.0...",
  "status": "success",
  "orgao": "policiacivil"
}
```

### 6. CORS Seguro

✅ **Whitelist de Domínios**
```python
CORS_ALLOWED_ORIGINS = [
    "http://localhost:3000",
    "http://localhost:5173",
    "https://seu-dominio.com"
]
```

✅ **Headers Controlados**
- Apenas métodos necessários
- Credenciais apenas quando necessário

### 7. Comunicação Segura

✅ **HTTPS em Produção**
- Certificados SSL/TLS
- Criptografia em trânsito
- Previne man-in-the-middle

✅ **Timeout de Conexão**
```python
EXPRESSO_AUTH_TIMEOUT = 30  # segundos
```

---

## ⚙️ Configuração de Produção

### 1️⃣ **Variáveis de Ambiente Críticas**

```bash
# NUNCA coitar hardcoded em código
# SEMPRE usar .env em produção

# Gerar chave JWT segura
JWT_SECRET_KEY=$(openssl rand -hex 32)

# Exemplo:
# JWT_SECRET_KEY=a1b2c3d4e5f6789012345678901234567890abcdef1234567890abcdef123456
```

### 2️⃣ **Checklist de Segurança em Produção**

#### Antes de Deploy

- [ ] ✅ **JWT_SECRET_KEY**
  - [ ] Gerar com `openssl rand -hex 32`
  - [ ] Mínimo 64 caracteres
  - [ ] Armazenar em cofre de segredos (AWS Secrets Manager, Azure Key Vault)
  - [ ] Nunca commitir em repositório

- [ ] **Database Credentials**
  - [ ] Trocar senha padrão
  - [ ] Usar usuário com permissões limitadas
  - [ ] Armazenar em cofre de segredos
  - [ ] Conexão criptografada (SSL)

- [ ] **CORS Configuration**
  - [ ] Remover `*` (all origins)
  - [ ] Adicionar apenas domínios necessários
  - [ ] Usar HTTPS URLs

- [ ] **API Expresso Auth**
  - [ ] Verificar URL é acessível
  - [ ] Usar HTTPS se disponível
  - [ ] Testar conectividade

- [ ] **Logging**
  - [ ] Mudar LOG_LEVEL para WARNING
  - [ ] Não logar dados sensíveis
  - [ ] Centralizar logs (ELK, DataDog, etc)

- [ ] **Debug Mode**
  - [ ] DEBUG_MODE = False
  - [ ] Desativar stack traces detalhados

- [ ] **Rate Limiting**
  - [ ] Implementar limite de requisições por IP
  - [ ] Proteger endpoints públicos
  - [ ] Usar Redis ou similar

#### Proteções de Infraestrutura

- [ ] ✅ **HTTPS/TLS 1.3+**
  - [ ] Certificado válido
  - [ ] Renovação automática (Let's Encrypt)
  - [ ] Redirecionamento de HTTP → HTTPS

- [ ] **Firewall**
  - [ ] Restringir IPs se possível
  - [ ] Ports: 80, 443 apenas
  - [ ] Rate limiting por IP

- [ ] **Headers de Segurança**
  - [ ] X-Content-Type-Options: nosniff
  - [ ] X-Frame-Options: DENY
  - [ ] Strict-Transport-Security: max-age=31536000
  - [ ] Content-Security-Policy adequada

- [ ] **Rotação de Secrets**
  - [ ] JWT_SECRET_KEY: a cada 90 dias
  - [ ] Database passwords: a cada 180 dias
  - [ ] Implementar rotação sem downtime

---

## 🔍 Monitoramento e Alertas

### Métricas a Monitorar

```python
# Total de logins bem-sucedidos por hora
login_success_rate = sucesso / total

# Taxa de falhas de autenticação
auth_failure_rate = falhas / total

# Contas bloqueadas
blocked_accounts = count(locked_until > now)

# Tempo de resposta da API Expresso Auth
expresso_auth_latency = response_time
```

### Alertas Recomendados

```
🚨 CRÍTICO:
- Taxa de falha > 50%
- Serviço Expresso Auth indisponível
- Múltiplas contas bloqueadas simultaneamente

⚠️ AVISO:
- Taxa de falha > 25%
- Lentidão no serviço (>1s por requisição)
- Muitas tentativas do mesmo IP

ℹ️ INFO:
- Padrões de acesso incomuns
- Novos logins fora do horário
- Logins de IPs diferentes
```

---

## 🔄 Rotação de Secrets

### Estratégia de Rotação de JWT_SECRET_KEY

```python
# Nova chave é gerada
NEW_SECRET = generate_secure_key()

# Período de transição (ex: 7 dias)
# Ambas chaves são aceitas
VALID_SECRETS = [OLD_SECRET, NEW_SECRET]

# Tokens novos são assinados com NEW_SECRET
sign_with = NEW_SECRET

# Validação aceita ambas
for secret in VALID_SECRETS:
    try:
        payload = verify_with(secret)
        return payload
    except:
        continue

# Após período, remover OLD_SECRET
VALID_SECRETS = [NEW_SECRET]
```

---

## 📊 Estrutura de Auditoria

### Log de Auditoria Recomendado

```sql
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY,
    timestamp TIMESTAMP NOT NULL,
    action VARCHAR(50),  -- login, verify_token, etc
    login VARCHAR(255),
    status VARCHAR(20),  -- success, failure, locked
    ip_address VARCHAR(45),
    user_agent TEXT,
    error_reason VARCHAR(255),
    duration_ms INT
);

CREATE INDEX idx_audit_login ON audit_logs(login);
CREATE INDEX idx_audit_timestamp ON audit_logs(timestamp);
CREATE INDEX idx_audit_status ON audit_logs(status);
```

### Retenção de Logs

```
- 30 dias: banco de dados de produção
- 90 dias: arquivo compactado
- 1 ano: archive frio
- 7 anos: compliance (se necessário)
```

---

## 🛡️ Defesa contra Ataques Comuns

### 1. SQL Injection
✅ **Mitigação**: Usar ORM/Pydantic
```python
# ✅ Seguro - Pydantic valida entrada
login = LoginRequest.login  # type validated

# ❌ Inseguro
query = f"SELECT * FROM users WHERE login = '{user_input}'"
```

### 2. XSS (Cross-Site Scripting)
✅ **Mitigação**: Frontend sanitização
```javascript
// Vue sanitiza automaticamente
<p>{{ user.login }}</p>  // ✅ Seguro

// Evitar innerHTML
element.innerHTML = user.login  // ❌ Inseguro
```

### 3. CSRF (Cross-Site Request Forgery)
✅ **Mitigação**: SameSite cookies + CORS
```python
# CORS configurado
# SameSite=Strict no cookie
```

### 4. Token Replay
✅ **Mitigação**: JTI + Timestamp
```json
{
  "jti": "unique-id-123",  // ID único, impossível replayar
  "exp": 1712833800,        // Expira
  "iat": 1712747400         // Emissão
}
```

### 5. Bruteforce
✅ **Mitigação**: Rate limiting + bloqueio
```python
MAX_LOGIN_ATTEMPTS = 5
LOCK_TIME_MINUTES = 15
```

### 6. Man-in-the-Middle
✅ **Mitigação**: HTTPS + certificados
```
HTTPS com TLS 1.3+
Certificados válidos
HSTS headers
```

---

## 🚨 Incident Response

### Procedimento em caso de Vazamento

1. **Imediato (0-5 min)**
   ```bash
   # Revogar secret comprometido
   JWT_SECRET_KEY = generate_new_secure_key()
   
   # Invalidar todos os tokens ativos
   REVOKED_TOKENS = [...]
   ```

2. **Curto Prazo (5-60 min)**
   - [ ] Notificar todos os usuários
   - [ ] Força logout em todos os dispositivos
   - [ ] Revisar logs de acesso
   - [ ] Identificar acessos não autorizados

3. **Médio Prazo (1-24 h)**
   - [ ] Auditar banco de dados para modificações
   - [ ] Resetar senhas dos usuários afetados
   - [ ] Implementar MFA obrigatória
   - [ ] Gerar relatório de incidente

4. **Longo Prazo (1+ semanas)**
   - [ ] Post-mortem completo
   - [ ] Melhorias implementadas
   - [ ] Testes de segurança aumentados
   - [ ] Treinamento de equipe

---

## 🧪 Testes de Segurança

### Testes Recomendados

```bash
# 1. Teste de Injeção
./tools/injection_tests.sh

# 2. Teste de Token
./tools/token_tests.sh

# 3. Teste de Brute Force
./tools/brute_force_tests.sh

# 4. Teste de CORS
./tools/cors_tests.sh

# 5. Penetration Testing
./tools/pentest.sh
```

### Exemplo de Teste com Burp Suite

```
1. Proxy traffic through Burp
2. Capture login request
3. Test for SQL injection
4. Test for authentication bypass
5. Test for session fixation
6. Test for rate limiting
```

---

## 📚 Conformidade e Compliance

### LGPD (Lei Geral de Proteção de Dados)

- [ ] ✅ Consentimento para coleta de dados
- [ ] ✅ Transparência em uso de dados
- [ ] ✅ Direito de erasure (GDPR)
- [ ] ✅ Retenção de dados adequada

### Logs de Auditoria

```
Manter por:
- 90 dias: tentativas de acesso
- 1 ano: logins bem-sucedidos
- 7 anos: eventos de segurança
```

---

## 🔗 Referências e Resources

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [JWT Best Practices](https://tools.ietf.org/html/rfc8949)
- [FastAPI Security](https://fastapi.tiangolo.com/tutorial/security/)
- [NIST Cybersecurity](https://www.nist.gov/cyberframework)

---

## 📋 Checklist Final

### Documentação
- [ ] ✅ AUTHENTICATION.md revisado
- [ ] ✅ Logs de segurança arquivados
- [ ] ✅ Plano de incidente documentado
- [ ] ✅ Contatos de emergência atualizados

### Infraestrutura
- [ ] ✅ HTTPS configurado
- [ ] ✅ Certificados válidos
- [ ] ✅ Firewall configurado
- [ ] ✅ Backup automatizado

### Código
- [ ] ✅ Secrets não em repositório
- [ ] ✅ Validação de entrada
- [ ] ✅ Tratamento de erros
- [ ] ✅ Logging adequado

### Operação
- [ ] ✅ Monitoramento ativo
- [ ] ✅ Alertas configurados
- [ ] ✅ Runbooks preparados
- [ ] ✅ Equipe treinada

---

🎯 **Segurança é um processo contínuo, não um destino final.**

Revisar regularmente e atualizar conforme necessário.
