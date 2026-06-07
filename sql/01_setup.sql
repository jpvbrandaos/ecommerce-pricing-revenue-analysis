-- =====================================================================
-- 01_setup.sql  |  Criação do schema e importação dos dados
-- Projeto: E-commerce Pricing & Revenue Analysis (Índia, 36 meses)
-- Banco: PostgreSQL 16
-- Autor: João Pedro Brandão
-- ---------------------------------------------------------------------
-- O QUE ESTE ARQUIVO FAZ:
--   1. Cria a tabela `orders` com o mesmo schema do CSV limpo
--      (data/processed/ecommerce_clean.csv  -> 23 colunas, 30.600 linhas)
--   2. Importa os dados do CSV
--   3. Cria índices para acelerar as queries de análise
--
-- COMO EXECUTAR (dentro do container, ver guia passo a passo):
--   psql -U analyst -d ecommerce -f /sql/01_setup.sql
-- =====================================================================


-- ---------------------------------------------------------------------
-- 0. Schemas (modelagem em camadas)
--    raw       -> dados brutos, como vieram do CSV
--    analytics -> camada de consumo (as views que o Power BI usa)
--    Separar bruto de consumo é boa prática e deixa o projeto organizado.
--    Limpamos a tabela antiga do schema public, caso já tenha sido criada.
-- ---------------------------------------------------------------------
CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS analytics;
DROP TABLE IF EXISTS public.orders;


-- ---------------------------------------------------------------------
-- 1. Tabela principal (camada raw)
--    Sempre derrube a tabela antes de recriar, assim o script é
--    "idempotente" (pode rodar várias vezes sem dar erro).
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS raw.orders;

CREATE TABLE raw.orders (
    order_id              TEXT,
    order_date            DATE,
    state                 TEXT,
    zone                  TEXT,           -- East, West, North, Central, South
    category              TEXT,           -- 8 categorias de produto
    brand_type            TEXT,           -- Mass | Premium
    customer_gender       TEXT,           -- Male | Female
    customer_age          INTEGER,
    base_price            NUMERIC(12,2),  -- preço cheio
    discount_percent      NUMERIC(6,2),   -- % de desconto aplicado
    final_price           NUMERIC(12,2),  -- preço pago após desconto
    units_sold            INTEGER,
    revenue               NUMERIC(14,2),  -- final_price * units_sold
    sales_event           TEXT,           -- Normal | Festival
    competition_intensity TEXT,           -- Low | Medium | High
    inventory_pressure    TEXT,           -- Low | High
    -- ---- colunas derivadas, criadas no notebook de limpeza (Etapa 2) ----
    year                  INTEGER,        -- 2023, 2024, 2025
    month                 INTEGER,        -- 1..12
    quarter               INTEGER,        -- 1..4
    year_month            TEXT,           -- 'YYYY-MM' (ex: '2023-01')
    discount_amount       NUMERIC(12,2),  -- base_price - final_price
    discount_tier         TEXT,           -- faixa de desconto (Baixo..Agressivo)
    revenue_per_unit      NUMERIC(12,2)   -- revenue / units_sold
);


-- ---------------------------------------------------------------------
-- 2. Importação do CSV
--    `\copy` é um comando do cliente psql (roda no client, não precisa
--    de permissão de superusuário, diferente do COPY do servidor).
--    HEADER true  -> ignora a primeira linha (cabeçalho)
--    ENCODING     -> o CSV limpo é salvo em UTF-8
--    Ajuste o caminho conforme onde o CSV está montado no container.
-- ---------------------------------------------------------------------
\copy raw.orders FROM '/data/ecommerce_clean.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');


-- ---------------------------------------------------------------------
-- 3. Índices
--    Criamos índices nas colunas mais usadas nos filtros e GROUP BY.
--    Isso deixa as queries da Etapa 4 mais rápidas e mostra que você
--    pensa em performance (um diferencial de nível sênior).
-- ---------------------------------------------------------------------
CREATE INDEX idx_orders_date        ON raw.orders (order_date);
CREATE INDEX idx_orders_category    ON raw.orders (category);
CREATE INDEX idx_orders_state_zone  ON raw.orders (state, zone);
CREATE INDEX idx_orders_sales_event ON raw.orders (sales_event);
CREATE INDEX idx_orders_brand_type  ON raw.orders (brand_type);


-- ---------------------------------------------------------------------
-- 4. Validação rápida (sanity check)
--    Rode estas linhas e confira:
--      - total de linhas esperado: 30.600
--      - período: 2023-01-31 até 2025-12-31
--      - nenhum revenue nulo ou negativo
-- ---------------------------------------------------------------------
SELECT COUNT(*)            AS total_linhas,
       MIN(order_date)     AS primeira_data,
       MAX(order_date)     AS ultima_data,
       COUNT(*) FILTER (WHERE revenue IS NULL OR revenue < 0) AS revenue_invalido
FROM raw.orders;
