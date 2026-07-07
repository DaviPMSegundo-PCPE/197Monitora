# 🚀 Quick Start - 197 Monitora

**Comece em 5 minutos!**

## 1️⃣ Obter Token do Telegram

- Abra Telegram → Procure **@BotFather**
- Envie `/newbot`
- Escolha um nome e username
- **Copie o TOKEN** que receber

## 2️⃣ Configurar Projeto

```bash
cd /home/davi/projetos/197Monitora

# Criar ambiente virtual
python3 -m venv venv
source venv/bin/activate  # Linux/Mac

# Instalar dependências
pip install -r requirements.txt
```

## 3️⃣ Configurar `.env`

```bash
cp .env.example .env
```

Edite o arquivo `.env` e preencha:

```
TELEGRAM_BOT_TOKEN=seu_token_aqui
TELEGRAM_ADMIN_ID=seu_user_id_aqui
```

**Como obter User ID:**
- Procure por **@userinfobot** no Telegram
- Ele mostrará seu ID

## 4️⃣ Executar

```bash
python main.py
```

Pronto! 🎉 Seu bot está rodando!

## 5️⃣ No Telegram

1. Procure por seu bot (use o username)
2. Envie `/start`
3. Explore os comandos!

---

## Comandos Básicos

| Comando | O que faz |
|---------|-----------|
| `/start` | Inicia conversa com o bot |
| `/help` | Mostra ajuda completa |
| `/location` | Enviar sua localização |
| `/monitoring` | Iniciar monitoramento |
| `/history` | Ver histórico |

---

## Troubleshooting Rápido

**Bot não responde?**
- ✅ Token está correto em `.env`?
- ✅ Você enviou `/start`?
- ✅ Python está rodando sem erros?

**Não consegue encontrar seu User ID?**
- Use **@userinfobot** no Telegram

**Módulos não encontrados?**
- Rode: `pip install -r requirements.txt`

---

## Próximos Passos

1. Leia [INSTALLATION.md](INSTALLATION.md) para configuração completa
2. Veja [EXTENSIONS.md](EXTENSIONS.md) para recursos avançados
3. Estude o código em `src/` para customizar
4. Configure banco de dados em `src/database/db_manager.py`

---

## Estrutura Básica

```
src/
├── bot/              ← Commands do Telegram aqui
├── user/             ← Gerencia usuários
├── location/         ← Localização em tempo real
└── database/         ← Banco de dados
```

---

## Precisa de Ajuda?

1. Verifique os logs (vê no console)
2. Leia comentários no código
3. Consulte a documentação do python-telegram-bot

---

**Boa sorte! 🎯**
