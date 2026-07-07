# 197 Monitora - Sistema de Monitoramento de Localização

Aplicação Python orientada a objeto que permite monitorar a localização em tempo real de dispositivos móveis através de um bot do Telegram.

## Funcionalidades

- 🤖 Bot Telegram para gerenciar conexões e usuários
- 📍 Monitoramento de localização em tempo real
- 👥 Gerenciamento de usuários e permissões
- 💾 Armazenamento seguro de dados de localização
- 📱 Compartilhamento de localização com usuários autorizados
- 🔒 Autenticação e segurança

## Estrutura do Projeto

```
197Monitora/
├── src/
│   ├── __init__.py
│   ├── bot/
│   │   ├── __init__.py
│   │   ├── telegram_bot.py
│   │   └── handlers.py
│   ├── location/
│   │   ├── __init__.py
│   │   ├── location_manager.py
│   │   └── location_service.py
│   ├── user/
│   │   ├── __init__.py
│   │   ├── user_manager.py
│   │   └── user_model.py
│   ├── database/
│   │   ├── __init__.py
│   │   └── db_manager.py
│   └── utils/
│       ├── __init__.py
│       ├── config.py
│       └── logger.py
├── main.py
├── requirements.txt
├── .env.example
└── README.md
```

## Requisitos

- Python 3.8+
- Telegram Bot Token
- Banco de dados (SQLite padrão)

## Instalação

1. Clone ou copie o projeto
2. Crie um ambiente virtual:
   ```bash
   python -m venv venv
   source venv/bin/activate  # Linux/Mac
   venv\Scripts\activate     # Windows
   ```

3. Instale as dependências:
   ```bash
   pip install -r requirements.txt
   ```

4. Configure as variáveis de ambiente:
   ```bash
   cp .env.example .env
   ```

5. Edite o arquivo `.env` com suas credenciais do Telegram

## Uso

```bash
python main.py
```

## Fluxo de Uso

1. Usuário inicia conversa com o bot no Telegram (`/start`)
2. Bot autentica o usuário
3. Usuário autoriza compartilhamento de localização
4. Aplicação monitora localização em tempo real
5. Bot permite compartilhar localização com contatos autorizados

## Segurança

- Tokens e credenciais em variáveis de ambiente
- Autenticação de usuários
- Permissões granulares de acesso

## Autor

Desenvolvido como solução de monitoramento de localização.

## Licença

MIT
