# Segurança

Projeto de estudo. Abaixo, o que **já está implementado** e o que **ainda falta**, sem exageros.

## Já implementado

| Ameaça | Mitigação |
|---|---|
| **SQL injection** | Todas as consultas do usuário usam parâmetros (`$1`) no nó Postgres; o texto digitado nunca é concatenado na query. |
| **Entrada muito grande** | O texto de busca é cortado em 100 caracteres (`.trim().slice(0, 100)`). |
| **Curinga em busca (`%`, `_`)** | A busca usa `position(... IN ...)` em vez de `LIKE`, então esses caracteres não funcionam como curinga. |
| **Enumeração do catálogo** | Buscas retornam no máximo 5 itens (e promoções, 10). |
| **Vazamento de credenciais** | Token do Telegram e senha do banco ficam nas *Credentials* do n8n e no `.env` (ignorado pelo Git). O workflow exportado não contém segredos. |
| **Credenciais cifradas no n8n** | Uso de `N8N_ENCRYPTION_KEY` própria. |
| **Segredos no repositório** | `.gitignore` bloqueia `.env`; `.env.example` traz apenas placeholders. |

## Limitações conhecidas (próximos passos)

- Sem **rate limiting**: um usuário pode enviar muitas mensagens seguidas.
- Sem **log de auditoria** das consultas.
- Mensagens **sem texto** (foto, sticker, áudio) ainda não têm tratamento específico.
- Túnel ngrok expõe o n8n **somente durante a demonstração**; em produção seria necessário um servidor com HTTPS próprio.

## Boas práticas ao operar

- Se o token do bot vazar, revogue no `@BotFather` com `/revoke`.
- Não use `docker compose down -v` se quiser manter os dados do banco.
