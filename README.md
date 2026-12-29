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
| **ngrok** | Túnel HTTPS para o webhook do Telegram em ambiente local |
| **SQL** (`unaccent`, `ON CONFLICT`) | Busca sem acento e upsert do estado |
| **JavaScript** (nós Code) | Montagem das mensagens de resposta |

## 🔭 Próximos passos

- [ ] Classificação de intenção com LLM para entender texto livre ("tem calça barata?")
- [ ] Rate limiting por usuário
- [ ] Log de auditoria das consultas
- [ ] Tratamento de mensagens que não são texto (foto, áudio, sticker)
- [ ] Testes automatizados com mensagens simuladas

## 📄 Licença

MIT. Projeto desenvolvido para estudo e portfólio.

👩‍💻 Desenvolvido por **Micaelly Lima**
