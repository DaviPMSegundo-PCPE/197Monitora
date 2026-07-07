# Documentação das Tabelas do Banco de Dados

## 1. Escopo

Esta documentação descreve as tabelas encontradas no schema público do PostgreSQL (`monitora_dev`) e o significado funcional das colunas.

Tabelas identificadas:

- `users`
- `locations`
- `location_permissions`
- `active_sessions`
- `monitoring_reason_codes`
- `action_logs`
- `jwt_tokens`
- `audit_logs`
- `monitoring_sessions`

## 2. Tabela `users`

Função: cadastro de operadores e clientes.

Colunas principais:

- `id`: PK do usuário.
- `username`: login único.
- `email`: e-mail único (também usado para login).
- `full_name`: nome completo.
- `password_hash`: hash da senha.
- `is_active`: status ativo/inativo.
- `is_admin`: flag administrativa (compatibilidade).
- `role`: papel (`superadmin`, `admin`, `user`, `client`).
- `last_login`: última autenticação.
- `created_at`, `updated_at`: trilha temporal.
- `telegram_id`: vínculo com Telegram (clientes/bot).
- `phone`: telefone do usuário.
- `operator_unit`: unidade do operador.
- `must_change_password`: troca obrigatória de senha.

## 3. Tabela `locations`

Função: histórico de posições recebidas.

Colunas principais:

- `id`: PK da localização.
- `user_id`: FK para `users.id`.
- `latitude`, `longitude`: coordenadas geográficas.
- `accuracy`: precisão reportada.
- `altitude`, `speed`, `heading`: metadados adicionais de localização.
- `timestamp`: data/hora da coleta.
- `source`: origem (`mobile` etc.).
- `device_name`: nome do dispositivo.
- `is_expired`: marcação de expiração lógica (quando aplicável).

## 4. Tabela `location_permissions`

Função: controle de compartilhamento de localização.

Colunas principais:

- `id`: PK da permissão.
- `owner_id`: dono da localização compartilhada (legado).
- `user_id`: identificador equivalente/compatível com dono.
- `authorized_user_id`: usuário autorizado a visualizar.
- `can_view`: permite visualização.
- `can_share`: permite re-compartilhar.
- `permission_type`: tipo da permissão (ex.: `view`).
- `expires_at`: expiração da autorização.
- `is_active`: estado ativo/inativo.
- `created_at`: criação da permissão.

## 5. Tabela `active_sessions`

Função: sessão de monitoramento em andamento ou já encerrada.

Colunas principais:

- `id`: PK da sessão.
- `user_id`: cliente monitorado.
- `device_name`: referência amigável do aparelho.
- `last_location_update`: último update conhecido.
- `is_monitoring`: sessão ativa (`TRUE`) ou encerrada (`FALSE`).
- `stopped_at`: data/hora de encerramento.
- `stop_reason_code`: código do motivo de encerramento.
- `stop_reason`: texto complementar do motivo.
- `stopped_by`: autor do encerramento (`operador` ou `sistema`).
- `created_at`: início da sessão.

## 6. Tabela `monitoring_reason_codes`

Função: catálogo de motivos para parada de monitoramento.

Colunas principais:

- `id`: PK.
- `code`: código único do motivo.
- `label`: descrição curta para interface.
- `description`: descrição detalhada.
- `is_active`: motivo habilitado para uso.
- `created_at`: criação do registro.

Exemplos de códigos em uso:

- `client_request`
- `police_approach_device`
- `popular_delivery`
- `share_period_ended`
- `other`

## 7. Tabela `action_logs`

Função: trilha de ações operacionais (auditoria de eventos).

Colunas principais:

- `id`: PK.
- `user_id`: FK opcional de usuário relacionado.
- `action`: nome da ação (ex.: `stop_monitoring`).
- `details`: detalhes textuais.
- `timestamp`: data/hora do evento.

## 8. Tabela `jwt_tokens`

Função: controle de tokens JWT emitidos/revogados.

Colunas principais:

- `id`: PK.
- `jti`: identificador único do token.
- `user_id`: dono do token.
- `token_type`: tipo (`access`, etc.).
- `issued_at`: emissão.
- `expires_at`: expiração.
- `revoked_at`: momento da revogação.
- `is_revoked`: status de revogação.

## 9. Tabelas adicionais de suporte/legado

### `audit_logs`

Auditoria estruturada com JSON:

- `action`, `resource_type`, `resource_id`, `details`, `ip_address`, `user_agent`, `created_at`.

### `monitoring_sessions`

Estrutura paralela de sessão (legado/expansão):

- `operator_id`, `user_id`, `is_monitoring`, `started_at`, `ended_at`, `notes`.

## 10. Relacionamentos principais

- `users` 1:N `locations`
- `users` 1:N `active_sessions`
- `users` 1:N `jwt_tokens`
- `users` 1:N `action_logs`
- `users` 1:N `location_permissions` (como dono e autorizado)

## 11. Observações de manutenção

- Existem colunas/tabelas de compatibilidade entre versões (ex.: `owner_id` e `user_id` em permissões).
- Antes de simplificar schema, realizar migração controlada e validação de regressão em API e bot.
