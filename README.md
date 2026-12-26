# 🤖 JJ Bot — Atendimento automatizado no Telegram

Bot de atendimento para uma loja fictícia (**JJ Botica**) construído com **n8n**, **PostgreSQL** e **Docker**. O cliente consulta **preços, estoque e promoções** pelo Telegram, e o bot **lembra em que etapa da conversa cada usuário está** (máquina de estados persistente).

![Demonstração do bot](docs/demo.gif)

## 🎯 Problema e solução

Lojas pequenas gastam tempo respondendo as mesmas perguntas ("quanto custa?", "tem em estoque?", "tem promoção?"). O JJ Bot responde isso sozinho, 24h, e só chama um humano quando o cliente pede ("Falar com atendente").

## ✨ Funcionalidades

- 📋 Menu interativo com botões (Reply Keyboard)
- 💰 Consulta de preço (mostra o preço promocional quando existe)
- 📦 Consulta de produtos em estoque
- 🔥 Lista de promoções em uma única mensagem
- 👤 Encaminhamento para atendimento humano
- 🔎 Busca tolerante: ignora maiúsculas, acentos e aceita parte do nome (`calca` encontra "Calça Jeans")
- 🧠 Memória de conversa por usuário (estado salvo no banco)

## 🏗️ Arquitetura

```mermaid
flowchart TD
    A[Telegram Trigger] --> B[Busca dados do usuário no PostgreSQL]
    B --> C{Usuário já existe?}
    C -- Não --> D[Mensagem de boas-vindas + menu] --> E[Grava estado MENU]
    C -- Sim --> F[Lê estado atual]
    F --> G{Estado = MENU?}
    G -- Sim --> H{Mensagem é uma opção do menu?}
    H -- Sim --> I[Switch das opções]
    H -- Não --> J[Reorienta o usuário]
    G -- Não --> K{Estado?}
    K -- CONSULTAR_PRECO --> L[Busca preço] --> M[Monta mensagem] --> N[Volta para MENU] --> O[Envia resposta]
    K -- CONSULTAR_PRODUTO --> P[Busca estoque] --> M
    I --> Q[Atendente / Promoções / Pede nome do produto e grava estado]
```

### Máquina de estados

Cada usuário tem uma linha na tabela `estado_usuario`:

| Estado | Significa | Próximo estado |
|---|---|---|
| `MENU` | Aguardando o usuário escolher uma opção | `CONSULTAR_PRECO` ou `CONSULTAR_PRODUTO` |
| `CONSULTAR_PRECO` | Bot perguntou o nome do produto; a próxima mensagem é a busca | `MENU` |
| `CONSULTAR_PRODUTO` | Bot perguntou o produto para checar estoque | `MENU` |

Isso permite usar **um único Telegram Trigger** para conversas com várias etapas: a mesma mensagem de texto ("camiseta") significa coisas diferentes dependendo do estado salvo.

## 🛠️ Tecnologias

| Tecnologia | Uso |
|---|---|
| **n8n** (self-hosted) | Orquestração do fluxo |
| **Telegram Bot API** | Interface de conversa |
| **PostgreSQL 16** | Catálogo de produtos e estado das conversas |
| **Docker Compose** | Ambiente reproduzível com um comando |
| **ngrok** | Túnel HTTPS para o webhook do Telegram em ambiente local |
| **SQL** (`unaccent`, `ON CONFLICT`) | Busca sem acento e upsert do estado |
| **JavaScript** (nós Code) | Montagem das mensagens de resposta |

## 🚀 Como rodar

Pré-requisitos: **Docker**, uma conta no **ngrok** (gratuita) e um bot criado no **@BotFather**.

```bash
git clone https://github.com/MicaellyLima05/projeto_JJ_Bot
cd projeto_JJ_Bot
cp .env.example .env        # edite: WEBHOOK_URL, N8N_ENCRYPTION_KEY, POSTGRES_PASSWORD
docker compose up -d        # sobe n8n + PostgreSQL (o banco já vem com dados de exemplo)
ngrok http --url=SEU-DOMINIO.ngrok-free.app 5678
```

Depois, no n8n (`http://localhost:5678`):

1. **Workflows → Import from file** → `workflows/jj_bot.json`
2. Crie a credencial **Telegram** (token do @BotFather) e a credencial **Postgres** (host `db`, banco `jjbot`, usuário `jjbot`, senha do `.env`)
3. Selecione as credenciais nos nós que ficarem com aviso
4. Ative o workflow (**Active/Publish**) e mande `/start` ao seu bot

> Dica: não use o botão *Execute workflow* ao testar pelo Telegram, ele registra um webhook de teste que substitui o de produção.

## 🗄️ Modelo de dados

```sql
produtos(id, nome_produto, preco, preco_promocao, em_estoque)
estado_usuario(user_id PRIMARY KEY, estado_atual, atualizado_em)
```

Os dados de exemplo estão em [`db/init.sql`](db/init.sql).

## 🔐 Segurança

Resumo das práticas aplicadas e das limitações conhecidas em [SECURITY.md](SECURITY.md).

## 📚 Decisões técnicas e aprendizados

- **Estado persistente em vez de vários fluxos:** um trigger só, e o banco guarda o contexto de cada usuário.
- **Migração de Google Sheets para PostgreSQL:** sem limites de API, consultas parametrizadas (`$1`) e ambiente reproduzível com Docker.
- **Busca "vazia" não pode interromper o fluxo:** os nós de busca usam *Always Output Data*, senão o n8n encerra a execução quando o banco retorna zero linhas.
- **Webhook de teste × produção:** o n8n tem dois webhooks; para o bot responder sozinho o workflow precisa estar ativo e o Telegram precisa apontar para a URL HTTPS pública.
- **O reset do estado acontece antes do envio da resposta,** assim uma falha no envio não deixa o usuário preso num estado.

## 🔭 Próximos passos

- [ ] Classificação de intenção com LLM para entender texto livre ("tem calça barata?")
- [ ] Rate limiting por usuário
- [ ] Log de auditoria das consultas
- [ ] Tratamento de mensagens que não são texto (foto, áudio, sticker)
- [ ] Testes automatizados com mensagens simuladas

## 📄 Licença

MIT. Projeto desenvolvido para estudo e portfólio.

👩‍💻 Desenvolvido por **Micaelly Lima**
