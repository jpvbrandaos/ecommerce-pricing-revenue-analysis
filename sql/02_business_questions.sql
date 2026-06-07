-- =====================================================================
-- 02_business_questions.sql  |  Respondendo as Perguntas de Negócio
-- Projeto: E-commerce Pricing & Revenue Analysis (Índia, 36 meses)
-- Banco: PostgreSQL 16


-- KPIs gerais (visão de topo, usados no dashboard)
SELECT
    COUNT(*)                                   AS total_pedidos,
    ROUND(SUM(revenue), 2)                     AS receita_total,
    ROUND(AVG(revenue), 2)                     AS ticket_medio,
    ROUND(AVG(discount_percent), 2)            AS desconto_medio_pct,
    SUM(units_sold)                            AS unidades_vendidas
FROM raw.orders;


-- =====================================================================
-- Q1 | Existe correlação entre o % de desconto e a receita gerada?
-- corr() calcula o coeficiente de correlação de Pearson direto no banco.
SELECT
    discount_tier,
    COUNT(*)                                            AS pedidos,
    ROUND(AVG(discount_percent), 2)                     AS desconto_medio,
    ROUND(AVG(revenue), 2)                              AS receita_media,
    ROUND(AVG(units_sold), 2)                           AS unidades_media,
    ROUND(SUM(revenue), 2)                              AS receita_total,
    ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 2) AS pct_da_receita_total
FROM raw.orders
GROUP BY discount_tier
ORDER BY desconto_medio;

-- Correlação global (número único entre -1 e 1)
SELECT
    ROUND(CORR(discount_percent, revenue)::numeric, 4)    AS corr_desconto_receita,
    ROUND(CORR(discount_percent, units_sold)::numeric, 4) AS corr_desconto_unidades
FROM raw.orders;


-- =====================================================================
-- Q2 | Qual o ponto de desconto ótimo por categoria de produto?
WITH receita_por_faixa AS (
    SELECT
        category,
        discount_tier,
        ROUND(AVG(revenue), 2) AS receita_media,
        COUNT(*)               AS pedidos
    FROM raw.orders
    GROUP BY category, discount_tier
),
ranqueado AS (
    SELECT
        *,
        RANK() OVER (PARTITION BY category ORDER BY receita_media DESC) AS rank_faixa
    FROM receita_por_faixa
)
SELECT category, discount_tier AS faixa_otima, receita_media, pedidos
FROM ranqueado
WHERE rank_faixa = 1
ORDER BY receita_media DESC;


-- =====================================================================
-- Q3 | Em eventos de Festival, os descontos agressivos se pagam?
SELECT
    sales_event,
    COUNT(*)                          AS total_pedidos,
    ROUND(AVG(discount_percent), 2)   AS desconto_medio,
    ROUND(AVG(units_sold), 2)         AS unidades_media,
    ROUND(AVG(revenue), 2)            AS receita_media,
    ROUND(SUM(revenue), 2)            AS receita_total,
    ROUND(AVG(revenue_per_unit), 2)   AS receita_por_unidade
FROM raw.orders
GROUP BY sales_event
ORDER BY receita_media DESC;


-- =====================================================================
-- Q4 | Premium e Mass respondem de formas diferentes ao desconto?
SELECT
    brand_type,
    discount_tier,
    COUNT(*)                        AS pedidos,
    ROUND(AVG(discount_percent), 2) AS desconto_medio,
    ROUND(AVG(revenue), 2)          AS receita_media,
    ROUND(AVG(revenue_per_unit), 2) AS receita_por_unidade
FROM raw.orders
GROUP BY brand_type, discount_tier
ORDER BY brand_type, desconto_medio;


-- =====================================================================
-- Q5 | Como a intensidade de concorrência influencia o desconto?
SELECT
    competition_intensity,
    COUNT(*)                        AS pedidos,
    ROUND(AVG(discount_percent), 2) AS desconto_medio,
    ROUND(AVG(revenue), 2)          AS receita_media
FROM raw.orders
GROUP BY competition_intensity
ORDER BY CASE competition_intensity
            WHEN 'Low' THEN 1 WHEN 'Medium' THEN 2 WHEN 'High' THEN 3 END;


-- =====================================================================
-- Q5b | Pressão de estoque alta -> mais desconto? Gera mais receita?
SELECT
    inventory_pressure,
    COUNT(*)                        AS pedidos,
    ROUND(AVG(discount_percent), 2) AS desconto_medio,
    ROUND(AVG(revenue), 2)          AS receita_media,
    ROUND(SUM(revenue), 2)          AS receita_total
FROM raw.orders
GROUP BY inventory_pressure
ORDER BY desconto_medio DESC;


-- =====================================================================
-- Q6 | Quais regiões têm melhor receita ajustada pelo desconto?
WITH metricas_estado AS (
    SELECT
        state,
        zone,
        COUNT(*)                        AS pedidos,
        ROUND(AVG(discount_percent), 2) AS desconto_medio,
        ROUND(AVG(revenue), 2)          AS receita_media,
        ROUND(SUM(revenue), 2)          AS receita_total
    FROM raw.orders
    GROUP BY state, zone
)
SELECT
    state,
    zone,
    pedidos,
    desconto_medio,
    receita_media,
    receita_total,
    ROUND(receita_media / NULLIF(desconto_medio, 0), 2)              AS receita_por_ponto_desconto,
    RANK() OVER (ORDER BY receita_media / NULLIF(desconto_medio,0) DESC) AS rank_eficiencia
FROM metricas_estado
ORDER BY rank_eficiencia;


-- =====================================================================
-- Q6b | Top 10 estados por receita total 

SELECT
    state,
    zone,
    ROUND(SUM(revenue), 2) AS receita_total,
    COUNT(*)               AS pedidos
FROM raw.orders
GROUP BY state, zone
ORDER BY receita_total DESC
LIMIT 10;


-- =====================================================================
-- Q7 | Existe sazonalidade? Houve crescimento real ao longo dos 3 anos?

WITH receita_anual AS (
    SELECT
        year,
        ROUND(SUM(revenue), 2) AS receita_total
    FROM raw.orders
    GROUP BY year
)
SELECT
    year,
    receita_total,
    LAG(receita_total) OVER (ORDER BY year) AS receita_ano_anterior,
    ROUND(
        100.0 * (receita_total - LAG(receita_total) OVER (ORDER BY year))
        / NULLIF(LAG(receita_total) OVER (ORDER BY year), 0), 2
    ) AS crescimento_yoy_pct
FROM receita_anual
ORDER BY year;


-- =====================================================================
-- Q7b | Sazonalidade: receita média por mês (todos os anos somados)
SELECT
    month,
    ROUND(AVG(revenue), 2) AS receita_media,
    ROUND(SUM(revenue), 2) AS receita_total,
    COUNT(*)               AS pedidos
FROM raw.orders
GROUP BY month
ORDER BY month;


-- =====================================================================
-- Q7c | Tendência mensal com média móvel de 3 meses (window function)
WITH receita_mensal AS (
    SELECT
        year_month,
        ROUND(SUM(revenue), 2) AS receita_total
    FROM raw.orders
    GROUP BY year_month
)
SELECT
    year_month,
    receita_total,
    ROUND(
        AVG(receita_total) OVER (ORDER BY year_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2
    ) AS media_movel_3m
FROM receita_mensal
ORDER BY year_month;