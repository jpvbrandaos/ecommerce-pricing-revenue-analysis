-- =====================================================================
-- 03_views.sql  |  Views para o dashboard (Power BI)
-- Projeto: E-commerce Pricing & Revenue Analysis (Índia, 36 meses)
-- Banco: PostgreSQL 16


-- VIEW 1 | Performance mensal (página "Visão Geral" do dashboard)
--   Receita mensal ao longo dos 36 meses, quebrada por dimensões.

DROP VIEW IF EXISTS analytics.vw_monthly_performance;
CREATE VIEW analytics.vw_monthly_performance AS
SELECT
    year_month,
    year,
    month,
    category,
    zone,
    brand_type,
    sales_event,
    COUNT(*)                        AS total_pedidos,
    ROUND(AVG(discount_percent), 2) AS desconto_medio,
    ROUND(SUM(revenue), 2)          AS receita_total,
    ROUND(AVG(revenue), 2)          AS ticket_medio,
    SUM(units_sold)                 AS unidades_vendidas
FROM raw.orders
GROUP BY year_month, year, month, category, zone, brand_type, sales_event;



-- VIEW 2 | Efetividade de desconto (página "Estratégia de Preços")
--   Base para os gráficos de desconto por categoria/faixa e Festival.

DROP VIEW IF EXISTS analytics.vw_discount_effectiveness;
CREATE VIEW analytics.vw_discount_effectiveness AS
SELECT
    category,
    discount_tier,
    sales_event,
    brand_type,
    COUNT(*)                        AS pedidos,
    ROUND(AVG(discount_percent), 2) AS desconto_medio,
    ROUND(AVG(revenue), 2)          AS receita_media,
    ROUND(SUM(revenue), 2)          AS receita_total,
    ROUND(AVG(revenue_per_unit), 2) AS receita_por_unidade
FROM raw.orders
GROUP BY category, discount_tier, sales_event, brand_type;


-- VIEW 3 | Performance regional (página "Regiões")
--   Inclui a "receita ajustada por desconto" já calculada.

DROP VIEW IF EXISTS analytics.vw_regional_performance;
CREATE VIEW analytics.vw_regional_performance AS
SELECT
    state,
    zone,
    COUNT(*)                                              AS pedidos,
    ROUND(AVG(discount_percent), 2)                       AS desconto_medio,
    ROUND(SUM(revenue), 2)                                AS receita_total,
    ROUND(AVG(revenue), 2)                                AS ticket_medio,
    ROUND(AVG(revenue) / NULLIF(AVG(discount_percent),0), 2) AS receita_por_ponto_desconto
FROM raw.orders
GROUP BY state, zone;



-- VIEW 4 | Comparativo de segmento e cliente (página "Segmentação")
--   Mass vs Premium, por gênero e faixa etária agrupada.

DROP VIEW IF EXISTS analytics.vw_segment_comparison;
CREATE VIEW analytics.vw_segment_comparison AS
SELECT
    brand_type,
    customer_gender,
    CASE
        WHEN customer_age < 25 THEN '18-24'
        WHEN customer_age < 35 THEN '25-34'
        WHEN customer_age < 45 THEN '35-44'
        WHEN customer_age < 55 THEN '45-54'
        ELSE '55+'
    END                             AS faixa_etaria,
    category,
    zone,
    COUNT(*)                        AS pedidos,
    ROUND(AVG(discount_percent), 2) AS desconto_medio,
    ROUND(SUM(revenue), 2)          AS receita_total,
    ROUND(AVG(revenue), 2)          AS ticket_medio
FROM raw.orders
GROUP BY brand_type, customer_gender, faixa_etaria, category, zone;



-- Conferência: lista as views criadas
SELECT table_name
FROM information_schema.views
WHERE table_schema = 'analytics'
ORDER BY table_name;
