# Guia de Instalação e Uso - 197 Monitora

## Pré-requisitos

- Python 3.8 ou superior
- pip (gerenciador de pacotes Python)
- Bot do Telegram ativo

## Passo 1: Criar um Bot do Telegram

1. Abra o Telegram e procure por **@BotFather**
2. Inicie uma conversa e envie `/start`
3. Envie `/newbot`
4. Escolha um nome para seu bot
5. Escolha um username único (termina em _bot)
6. Você receberá um **TOKEN** - guarde-o com segurança

## Passo 2: Preparar o Ambiente

### No Linux/Mac:

```bash
# Entre na pasta do projeto
cd /home/davi/projetos/197Monitora

# Crie um ambiente virtual
python3 -m venv venv

# Ative o ambiente
source venv/bin/activate

# Instale as dependências
pip install -r requirements.txt
```

### No Windows:

```bash
cd C:\Users\seu_usuario\projetos\197Monitora
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
```

## Passo 3: Configurar Variáveis de Ambiente

1. Copie o arquivo `.env.example` para `.env`:

```bash
cp .env.example .env
```

2. Edite o arquivo `.env` com seus dados:

```
TELEGRAM_BOT_TOKEN=seu_token_do_botfather_aqui
TELEGRAM_ADMIN_ID=seu_user_id_telegram
DATABASE_PATH=./data/monitora.db
LOG_LEVEL=INFO
DEBUG_MODE=False
LOCATION_CHECK_INTERVAL=300
LOCATION_RETENTION_DAYS=30
```

### Como obter seu User ID do Telegram:

1. Converse com o bot **@userinfobot**
2. Ele retornará seu User ID
3. Copie este ID para `TELEGRAM_ADMIN_ID` no `.env`

## Passo 4: Executar a Aplicação

```bash
# Certifique-se de estar no diretório correto e com o venv ativado
python main.py
```

Se tudo correr bem, você verá:

```
==================================================
197 MONITORA - Sistema de Monitoramento de Localização
==================================================
```

## Usando o Bot

### Iniciando uma Conversa

1. Procure por seu bot no Telegram (use o username que você criou)
2. Envie `/start` - o bot responderá com as opções disponíveis

### Comandos Disponíveis

| Comando | Descrição |
|---------|-----------|
| `/start` | Inicia o bot e cadastra o usuário |
| `/help` | Mostra a ajuda completa |
| `/location` | Instruções para enviar localização |
| `/monitoring` | Inicia/para monitoramento contínuo |
| `/share` | Compartilha localização com contatos |
| `/history` | Visualiza histórico de localizações |
| `/settings` | Configurações do sistema |
| `/stop` | Para todas as sessões ativas |

### Enviando Localização

1. Clique em sobre o Campo de Mensagem (o ícone de clipe 📎)
2. Selecione **Localização** 📍
3. Compartilhe sua posição
4. O bot salvará e processará automaticamente

### Monitoramento em Tempo Real

```bash
# No Telegram, envie:
/monitoring
```

O sistema começará a registrar sua localização. A frequência padrão é a cada 5 minutos (configurável em `.env`).

## Estrutura do Projeto

```
197Monitora/
├── src/
│   ├── bot/                  # Bot do Telegram
│   │   ├── telegram_bot.py   # Classe principal do bot
│   │   └── handlers.py       # Handlers de eventos (futuro)
│   ├── user/                 # Gerenciamento de usuários
│   │   ├── user_model.py     # Modelo de usuário
│   │   └── user_manager.py   # Gerenciador de usuários
│   ├── location/             # Gerenciamento de localização
│   │   ├── location_service.py # Classe Location
│   │   └── location_manager.py # Gerenciador de localização
│   ├── database/             # Camada de banco de dados
│   │   └── db_manager.py     # Gerenciador SQLite
│   └── utils/                # Utilitários
│       ├── config.py         # Configurações
│       └── logger.py         # Logging
├── main.py                   # Ponto de entrada
├── requirements.txt          # Dependências
└── .env                      # Variáveis de ambiente (não fazer push!)
```

## Banco de Dados

O SQLite é usado por padrão. As seguintes tabelas são criadas automaticamente:

- **users** - Registro de usuários
- **locations** - Histórico de localizações
- **location_permissions** - Permissões de compartilhamento
- **active_sessions** - Sessões de monitoramento ativas
- **action_logs** - Log de ações do sistema

## Troubleshooting

### "TELEGRAM_BOT_TOKEN não configurado"

**Solução:** Certifique-se de que:
1. O arquivo `.env` existe no diretório raiz
2. `TELEGRAM_BOT_TOKEN` está preenchido com seu token do BotFather

### "ModuleNotFoundError: No module named 'telegram'"

**Solução:** Instale as dependências novamente:
```bash
pip install -r requirements.txt
```

### Bot não responde às mensagens

**Checklist:**
1. O token está correto?
2. O bot está rodando? (veja a saída do console)
3. Você enviou `/start` primeiro?
4. O servidor Telegram consegue alcançar sua máquina?

### Localização não é atualizada

1. Verifique se o GPS está ativado no seu telefone
2. Confirme permissões do Telegram para acessar localização
3. Verifique a configuração `LOCATION_CHECK_INTERVAL` em `.env`

## Configurações Avançadas

### Alterar Intervalo de Monitoramento

Em `.env`, modifique `LOCATION_CHECK_INTERVAL` (em segundos):

```
LOCATION_CHECK_INTERVAL=300  # 5 minutos
LOCATION_CHECK_INTERVAL=60   # 1 minuto (mais frequente)
```

### Reter Dados por Mais Tempo

```
LOCATION_RETENTION_DAYS=30   # Padrão
LOCATION_RETENTION_DAYS=90   # 3 meses
```

### Aumentar Verbosidade de Logs

```
LOG_LEVEL=DEBUG  # Mostra mais detalhes
```

## Segurança

⚠️ **Importante:**

- Nunca compartilhe seu `TELEGRAM_BOT_TOKEN`
- Não faça push do arquivo `.env` para Git
- Use permissões restritivas no banco de dados (`data/monitora.db`)
- Apenas autorizados podem ver suas localizações
- Considere usar variáveis de ambiente do sistema em produção

## Suporte

Para problemas ou dúvidas:

1. Verifique os logs da aplicação
2. Consulte a documentação do python-telegram-bot: https://python-telegram-bot.readthedocs.io/
3. Revise o código-fonte em `src/`

## Próximas Melhorias

- [ ] Integração com SMS (Twilio, AWS SNS)
- [ ] Autenticação de dois fatores
- [ ] Notificações por push
- [ ] Widgets de mapa (Google Maps, OpenStreetMap)
- [ ] Dashboard web para visualização
- [ ] Alertas geográficos (geofencing)
- [ ] Integração com wearables

## Licença

MIT

## Autor

Desenvolvido como solução de monitoramento de localização.
