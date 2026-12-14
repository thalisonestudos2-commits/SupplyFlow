-- =====================================================
-- PROJETO: SupplyFlow
-- MODULO: Analytics
-- ARQUIVO: 03_analise_compras.sql
-- OBJETIVO: Analise operacional e financeira das compras
-- SGBD: PostgreSQL 18
-- =====================================================


-- 01. Visao geral dos pedidos de compra

SELECT *
FROM public.vw_pedidos_compra
ORDER BY data_pedido DESC;


-- 02. Distribuicao dos pedidos por status

SELECT
    status,
    COUNT(*) AS total_pedidos,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentual
FROM public.pedidos_compra
GROUP BY status
ORDER BY total_pedidos DESC;


-- 03. Evolucao mensal das compras

SELECT
    DATE_TRUNC('month', data_pedido)::date AS mes,
    COUNT(*) AS total_pedidos,
    ROUND(SUM(valor_pedido), 2) AS valor_total
FROM public.vw_pedidos_compra
GROUP BY DATE_TRUNC('month', data_pedido)
ORDER BY mes;


-- 04. Volume financeiro por fornecedor

SELECT
    f.id AS fornecedor_id,
    f.nome AS fornecedor,
    COUNT(*) AS total_pedidos,
    ROUND(SUM(v.valor_pedido), 2) AS valor_total
FROM public.vw_pedidos_compra v
JOIN public.fornecedores f
    ON f.id = v.fornecedor_id
GROUP BY f.id, f.nome
ORDER BY valor_total DESC;


-- 05. Volume financeiro por armazem

SELECT
    armazem_id,
    armazem,
    COUNT(*) AS total_pedidos,
    ROUND(SUM(valor_pedido), 2) AS valor_total
FROM public.vw_pedidos_compra
GROUP BY armazem_id, armazem
ORDER BY valor_total DESC;


-- 06. Pedidos com prazo vencido e sem entrega

SELECT
    pc.id AS pedido_id,
    f.nome AS fornecedor,
    a.nome AS armazem,
    pc.data_pedido,
    pc.data_prevista,
    CURRENT_DATE - pc.data_prevista AS dias_atraso,
    pc.status
FROM public.pedidos_compra pc
JOIN public.fornecedores f
    ON f.id = pc.fornecedor_id
JOIN public.armazens a
    ON a.id = pc.armazem_id
WHERE pc.data_entrega IS NULL
  AND pc.data_prevista < CURRENT_DATE
  AND pc.status <> 'CANCELADO'
ORDER BY dias_atraso DESC;


-- 07. Ticket medio mensal

SELECT
    DATE_TRUNC('month', data_pedido)::date AS mes,
    COUNT(*) AS total_pedidos,
    ROUND(SUM(valor_pedido), 2) AS valor_total,
    ROUND(AVG(valor_pedido), 2) AS ticket_medio
FROM public.vw_pedidos_compra
GROUP BY DATE_TRUNC('month', data_pedido)
ORDER BY mes;


-- 08. Prazo medio de entrega por fornecedor

SELECT
    f.id AS fornecedor_id,
    f.nome AS fornecedor,
    COUNT(*) AS total_entregas,
    ROUND(
        AVG(pc.data_entrega - pc.data_pedido),
        2
    ) AS prazo_medio_dias
FROM public.pedidos_compra pc
JOIN public.fornecedores f
    ON f.id = pc.fornecedor_id
WHERE pc.data_entrega IS NOT NULL
  AND pc.status <> 'CANCELADO'
GROUP BY f.id, f.nome
ORDER BY prazo_medio_dias;


-- 09. Top 10 produtos mais comprados

SELECT
    p.id AS produto_id,
    p.sku,
    p.nome AS produto,
    SUM(ip.quantidade) AS total_unidades,
    ROUND(SUM(ip.valor_total), 2) AS valor_total
FROM public.itens_pedido ip
JOIN public.produtos p
    ON p.id = ip.produto_id
JOIN public.pedidos_compra pc
    ON pc.id = ip.pedido_id
WHERE pc.status <> 'CANCELADO'
GROUP BY p.id, p.sku, p.nome
ORDER BY total_unidades DESC, p.id
LIMIT 10;


-- 10. Volume de compras por categoria

SELECT
    c.id AS categoria_id,
    c.nome AS categoria,
    SUM(ip.quantidade) AS total_unidades,
    ROUND(SUM(ip.valor_total), 2) AS valor_total
FROM public.itens_pedido ip
JOIN public.produtos p
    ON p.id = ip.produto_id
JOIN public.categorias c
    ON c.id = p.categoria_id
JOIN public.pedidos_compra pc
    ON pc.id = ip.pedido_id
WHERE pc.status <> 'CANCELADO'
GROUP BY c.id, c.nome
ORDER BY valor_total DESC;


-- 11. Evolucao acumulada das compras

WITH compras_mensais AS (
    SELECT
        DATE_TRUNC('month', data_pedido)::date AS mes,
        SUM(valor_pedido) AS valor_mensal
    FROM public.vw_pedidos_compra
    GROUP BY DATE_TRUNC('month', data_pedido)
)
SELECT
    mes,
    ROUND(valor_mensal, 2) AS valor_mensal,
    ROUND(
        SUM(valor_mensal) OVER (
            ORDER BY mes
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS valor_acumulado
FROM compras_mensais
ORDER BY mes;


-- 12. Variacao mensal do volume financeiro

WITH compras_mensais AS (
    SELECT
        DATE_TRUNC('month', data_pedido)::date AS mes,
        SUM(valor_pedido) AS valor_mensal
    FROM public.vw_pedidos_compra
    GROUP BY DATE_TRUNC('month', data_pedido)
),
comparacao AS (
    SELECT
        mes,
        valor_mensal,
        LAG(valor_mensal) OVER (
            ORDER BY mes
        ) AS valor_mes_anterior
    FROM compras_mensais
)
SELECT
    mes,
    ROUND(valor_mensal, 2) AS valor_mensal,
    ROUND(valor_mes_anterior, 2) AS valor_mes_anterior,
    ROUND(
        (valor_mensal - valor_mes_anterior) * 100.0 /
        NULLIF(valor_mes_anterior, 0),
        2
    ) AS variacao_percentual
FROM comparacao
ORDER BY mes;


-- 13. Resumo gerencial das compras

SELECT
    COUNT(*) AS total_pedidos,
    ROUND(SUM(valor_pedido), 2) AS valor_total,
    ROUND(AVG(valor_pedido), 2) AS ticket_medio,
    ROUND(MIN(valor_pedido), 2) AS menor_pedido,
    ROUND(MAX(valor_pedido), 2) AS maior_pedido
FROM public.vw_pedidos_compra;


-- =====================================================
-- FIM DO ARQUIVO
-- =====================================================
