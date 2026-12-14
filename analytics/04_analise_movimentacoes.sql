-- =====================================================
-- PROJETO: SupplyFlow
-- MODULO: Analytics
-- ARQUIVO: 04_analise_movimentacoes.sql
-- OBJETIVO: Analise das movimentacoes de estoque
-- SGBD: PostgreSQL 18
-- =====================================================


-- 01. Visao geral das movimentacoes

SELECT *
FROM public.vw_movimentacoes
ORDER BY movimentacao_id DESC;


-- 02. Distribuicao por tipo de movimentacao

SELECT
    tipo,
    COUNT(*) AS total_movimentacoes,
    SUM(quantidade) AS total_unidades,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentual
FROM public.movimentacoes
GROUP BY tipo
ORDER BY total_movimentacoes DESC;


-- 03. Evolucao mensal das movimentacoes

SELECT
    DATE_TRUNC(
        'month', data_movimentacao
    )::date AS mes,
    COUNT(*) AS total_movimentacoes,
    SUM(quantidade) AS total_unidades
FROM public.movimentacoes
GROUP BY DATE_TRUNC('month', data_movimentacao)
ORDER BY mes;


-- 04. Entradas e saidas por mes

SELECT
    DATE_TRUNC(
        'month', data_movimentacao
    )::date AS mes,
    COALESCE(SUM(quantidade) FILTER (
        WHERE tipo = 'ENTRADA'
    ), 0) AS entradas,
    COALESCE(SUM(quantidade) FILTER (
        WHERE tipo = 'SAIDA'
    ), 0) AS saidas
FROM public.movimentacoes
GROUP BY DATE_TRUNC('month', data_movimentacao)
ORDER BY mes;


-- 05. Saldo liquido mensal

SELECT
    DATE_TRUNC(
        'month', data_movimentacao
    )::date AS mes,
    SUM(
        CASE
            WHEN tipo = 'ENTRADA' THEN quantidade
            WHEN tipo = 'SAIDA' THEN -quantidade
            ELSE 0
        END
    ) AS saldo_movimentado
FROM public.movimentacoes
GROUP BY DATE_TRUNC('month', data_movimentacao)
ORDER BY mes;


-- 06. Movimentacoes por armazem

SELECT
    a.id AS armazem_id,
    a.nome AS armazem,
    COUNT(*) AS total_movimentacoes,
    COALESCE(SUM(m.quantidade) FILTER (
        WHERE m.tipo = 'ENTRADA'
    ), 0) AS entradas,
    COALESCE(SUM(m.quantidade) FILTER (
        WHERE m.tipo = 'SAIDA'
    ), 0) AS saidas,
    SUM(m.quantidade) AS volume_total
FROM public.movimentacoes m
JOIN public.armazens a
    ON a.id = m.armazem_id
GROUP BY a.id, a.nome
ORDER BY volume_total DESC;


-- 07. Movimentacoes por categoria

SELECT
    c.id AS categoria_id,
    c.nome AS categoria,
    COUNT(*) AS total_movimentacoes,
    COALESCE(SUM(m.quantidade) FILTER (
        WHERE m.tipo = 'ENTRADA'
    ), 0) AS entradas,
    COALESCE(SUM(m.quantidade) FILTER (
        WHERE m.tipo = 'SAIDA'
    ), 0) AS saidas,
    SUM(m.quantidade) AS volume_total
FROM public.movimentacoes m
JOIN public.produtos p
    ON p.id = m.produto_id
JOIN public.categorias c
    ON c.id = p.categoria_id
GROUP BY c.id, c.nome
ORDER BY volume_total DESC;


-- 08. Top 10 produtos mais movimentados

SELECT
    p.id AS produto_id,
    p.sku,
    p.nome AS produto,
    COUNT(*) AS total_movimentacoes,
    SUM(m.quantidade) AS total_unidades
FROM public.movimentacoes m
JOIN public.produtos p
    ON p.id = m.produto_id
GROUP BY p.id, p.sku, p.nome
ORDER BY total_unidades DESC, p.id
LIMIT 10;


-- 09. Top 10 produtos com maior volume de saidas

SELECT
    p.id AS produto_id,
    p.sku,
    p.nome AS produto,
    COUNT(*) AS total_saidas,
    SUM(m.quantidade) AS unidades_saida
FROM public.movimentacoes m
JOIN public.produtos p
    ON p.id = m.produto_id
WHERE m.tipo = 'SAIDA'
GROUP BY p.id, p.sku, p.nome
ORDER BY unidades_saida DESC, p.id
LIMIT 10;


-- 10. Atividade operacional por usuario

SELECT
    u.id AS usuario_id,
    u.nome AS usuario,
    u.perfil,
    COUNT(*) AS total_movimentacoes,
    COUNT(*) FILTER (
        WHERE m.tipo = 'ENTRADA'
    ) AS registros_entrada,
    COUNT(*) FILTER (
        WHERE m.tipo = 'SAIDA'
    ) AS registros_saida,
    SUM(m.quantidade) AS total_unidades
FROM public.movimentacoes m
JOIN public.usuarios u
    ON u.id = m.usuario_id
GROUP BY u.id, u.nome, u.perfil
ORDER BY total_movimentacoes DESC;


-- 11. Distribuicao por motivo

SELECT
    COALESCE(motivo, 'NAO INFORMADO') AS motivo,
    tipo,
    COUNT(*) AS total_movimentacoes,
    SUM(quantidade) AS total_unidades
FROM public.movimentacoes
GROUP BY COALESCE(motivo, 'NAO INFORMADO'), tipo
ORDER BY total_movimentacoes DESC;


-- 12. Saldo movimentado acumulado

WITH movimentacoes_mensais AS (
    SELECT
        DATE_TRUNC(
            'month', data_movimentacao
        )::date AS mes,
        SUM(
            CASE
                WHEN tipo = 'ENTRADA' THEN quantidade
                WHEN tipo = 'SAIDA' THEN -quantidade
                ELSE 0
            END
        ) AS saldo_mensal
    FROM public.movimentacoes
    GROUP BY DATE_TRUNC('month', data_movimentacao)
)
SELECT
    mes,
    saldo_mensal,
    SUM(saldo_mensal) OVER (
        ORDER BY mes
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS saldo_acumulado
FROM movimentacoes_mensais
ORDER BY mes;


-- 13. Variacao mensal das movimentacoes

WITH volume_mensal AS (
    SELECT
        DATE_TRUNC(
            'month', data_movimentacao
        )::date AS mes,
        SUM(quantidade) AS total_unidades
    FROM public.movimentacoes
    GROUP BY DATE_TRUNC('month', data_movimentacao)
),
comparacao AS (
    SELECT
        mes,
        total_unidades,
        LAG(total_unidades) OVER (
            ORDER BY mes
        ) AS volume_anterior
    FROM volume_mensal
)
SELECT
    mes,
    total_unidades,
    volume_anterior,
    ROUND(
        (total_unidades - volume_anterior) * 100.0 /
        NULLIF(volume_anterior, 0),
        2
    ) AS variacao_percentual
FROM comparacao
ORDER BY mes;


-- 14. Resumo gerencial das movimentacoes

SELECT
    COUNT(*) AS total_movimentacoes,
    COUNT(DISTINCT produto_id) AS produtos_movimentados,
    COUNT(DISTINCT armazem_id) AS armazens_utilizados,
    COUNT(DISTINCT usuario_id) AS usuarios_operacionais,
    COUNT(*) FILTER (
        WHERE tipo = 'ENTRADA'
    ) AS registros_entrada,
    COUNT(*) FILTER (
        WHERE tipo = 'SAIDA'
    ) AS registros_saida,
    COALESCE(SUM(quantidade) FILTER (
        WHERE tipo = 'ENTRADA'
    ), 0) AS unidades_entrada,
    COALESCE(SUM(quantidade) FILTER (
        WHERE tipo = 'SAIDA'
    ), 0) AS unidades_saida,
    COALESCE(SUM(
        CASE
            WHEN tipo = 'ENTRADA' THEN quantidade
            WHEN tipo = 'SAIDA' THEN -quantidade
            ELSE 0
        END
    ), 0) AS saldo_movimentado
FROM public.movimentacoes;


-- =====================================================
-- FIM DO ARQUIVO
-- =====================================================
