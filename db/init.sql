CREATE EXTENSION IF NOT EXISTS unaccent;

CREATE TABLE IF NOT EXISTS produtos (
  id             SERIAL PRIMARY KEY,
  nome_produto   TEXT NOT NULL,
  preco          NUMERIC(10,2) NOT NULL,
  preco_promocao NUMERIC(10,2),
  em_estoque     BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS estado_usuario (
  user_id       BIGINT PRIMARY KEY,
  estado_atual  TEXT NOT NULL DEFAULT 'MENU',
  atualizado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Dados fictícios de exemplo
INSERT INTO produtos (nome_produto, preco, preco_promocao, em_estoque) VALUES
  ('Camiseta Básica',   49.90, 39.90, TRUE),
  ('Calça Jeans',      149.90, NULL,  TRUE),
  ('Jaqueta de Couro', 399.90, 329.90, FALSE),
  ('Tênis Casual',     229.90, NULL,  TRUE),
  ('Boné Preto',        59.90, 44.90, TRUE);
