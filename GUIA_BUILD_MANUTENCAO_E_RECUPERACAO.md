# Guia de Build, Manutenção e Recuperação

## 1. Objetivo

Este guia descreve os comandos Docker para:

- iniciar/parar serviços,
- alternar entre frontend normal e frontend de manutenção,
- rebuild de atualizações,
- reset em caso de falha operacional.

## 2. Subida padrão do projeto

```bash
docker compose up -d --build
```

Verificar status:

```bash
docker compose ps
```

Ver logs de serviços críticos:

```bash
docker logs monitora-backend --tail 100
docker logs monitora-bot --tail 100
```

## 3. Janela de manutenção (troca de frontend)

### 3.1 Entrar em manutenção

```bash
docker compose stop frontend
docker compose --profile maintenance up -d --build maintenance-frontend
```

Resultado esperado: porta `5173` passa a exibir a tela de manutenção.

### 3.2 Sair de manutenção e voltar ao frontend normal

```bash
docker compose stop maintenance-frontend
docker compose up -d --build frontend
```

## 4. Build de atualização por serviço

### Backend

```bash
docker compose up -d --build backend
```

### Bot

```bash
docker compose up -d --build bot
```

### Frontend

```bash
docker compose up -d --build frontend
```

### Frontend de manutenção

```bash
docker compose --profile maintenance up -d --build maintenance-frontend
```

## 5. Reinício controlado

Reiniciar stack inteira sem rebuild:

```bash
docker compose restart
```

Reiniciar apenas backend+bot:

```bash
docker compose restart backend bot
```

## 6. Procedimento de recuperação se o sistema cair

### 6.1 Diagnóstico rápido

```bash
docker compose ps
docker logs monitora-backend --tail 200
docker logs monitora-bot --tail 200
docker logs monitora-postgres --tail 200
```

### 6.2 Recuperação padrão

```bash
docker compose down
docker compose up -d --build
```

### 6.3 Recuperação com limpeza de artefatos de build

```bash
docker compose down
docker compose build --no-cache
docker compose up -d
```

## 7. Reset do projeto (atenção)

### Reset sem apagar dados de banco (volumes preservados)

```bash
docker compose down
docker compose up -d --build
```

### Reset total com perda de dados locais (apaga volumes)

```bash
docker compose down -v
docker compose up -d --build
```

Use este modo somente em ambiente de desenvolvimento/teste.

## 8. Health checks pós-deploy

```bash
curl -s http://localhost:8000/health
curl -s http://localhost:8000/api/health
```

Para rotas autenticadas, obter token e validar:

```bash
TOKEN=$(curl -s -X POST http://localhost:8000/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"login":"admin@monitora.local","password":"123456","orgao":"policiacivil"}' \
  | python3 -c "import sys,json; print(json.load(sys.stdin).get('access_token',''))")

curl -s http://localhost:8000/api/auth/me -H "Authorization: Bearer $TOKEN"
```

## 9. Checklist de manutenção segura

1. Colocar frontend em modo manutenção.
2. Aplicar build dos serviços alterados.
3. Validar health e logs.
4. Validar endpoint crítico (`/api/clients`, `/api/locations/live`, autenticação).
5. Retornar frontend normal.
