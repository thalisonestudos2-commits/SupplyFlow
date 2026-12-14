-- =====================================================
-- PROJETO: SupplyFlow
-- MODULO: Analytics
-- ARQUIVO: 01_analise_estoques.sql
-- OBJETIVO: Analise operacional e financeira dos estoques
-- SGBD: PostgreSQL 18
-- =====================================================


-- 01. Visao geral dos estoques

SELECT *
FROM public.vw_estoque_detalhado
ORDER BY produto, armazem;


-- 02. Distribuicao por status de estoque

SELECT
    status_estoque,
    COUNT(*) AS total_registros,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentual
FROM public.vw_estoque_detalhado
GROUP BY status_estoque
ORDER BY total_registros DESC;


-- 03. Produtos com estoque critico

SELECT
    sku,
    produto,
    categoria,
    armazem,
    quantidade,
    estoque_minimo,
    estoque_minimo - quantidade AS deficit
FROM public.vw_estoque_detalhado
WHERE status_estoque = 'CRITICO'
ORDER BY deficit DESC;


-- 04. Produtos sem estoque

SELECT
    sku,
    produto,
    categoria,
    armazem,
    estoque_minimo
FROM public.vw_estoque_detalhado
WHERE status_estoque = 'SEM ESTOQUE'
ORDER BY produto, armazem;


-- 05. Necessidade de reposicao

SELECT
    sku,
    produto,
    armazem,
    quantidade,
    estoque_minimo,
    estoque_minimo - quantidade AS unidades_repor,
    ROUND(
        (estoque_minimo - quantidade) * custo_unitario,
        2
    ) AS custo_estimado_reposicao
FROM public.vw_estoque_detalhado
WHERE quantidade < estoque_minimo
ORDER BY custo_estimado_reposicao DESC;


-- 06. Valor financeiro por armazem

SELECT
    armazem,
    COUNT(DISTINCT produto_id) AS total_produtos,
    SUM(quantidade) AS unidades_estoque,
    ROUND(SUM(valor_estoque), 2) AS valor_total
FROM public.vw_estoque_detalhado
GROUP BY armazem
ORDER BY valor_total DESC;


-- 07. Valor financeiro por categoria

SELECT
    categoria,
    COUNT(DISTINCT produto_id) AS total_produtos,
    SUM(quantidade) AS unidades_estoque,
    ROUND(SUM(valor_estoque), 2) AS valor_total
FROM public.vw_estoque_detalhado
GROUP BY categoria
ORDER BY valor_total DESC;


-- 08. Top 10 produtos com maior valor em estoque

SELECT
    produto_id,
    sku,
    produto,
    categoria,
    SUM(quantidade) AS quantidade_total,
    ROUND(SUM(valor_estoque), 2) AS valor_total
FROM public.vw_estoque_detalhado
GROUP BY produto_id, sku, produto, categoria
ORDER BY valor_total DESC
LIMIT 10;


-- 09. Participacao financeira dos armazens

SELECT
    armazem,
    ROUND(SUM(valor_estoque), 2) AS valor_total,
    ROUND(
        SUM(valor_estoque) * 100.0 /
        NULLIF(SUM(SUM(valor_estoque)) OVER (), 0),
        2
    ) AS participacao_percentual
FROM public.vw_estoque_detalhado
GROUP BY armazem
ORDER BY valor_total DESC;


-- 10. Resumo gerencial dos estoques

SELECT
    COUNT(*) AS registros_estoque,
    COUNT(DISTINCT produto_id) AS total_produtos,
    COUNT(DISTINCT armazem_id) AS total_armazens,
    SUM(quantidade) AS unidades_estoque,
    ROUND(SUM(valor_estoque), 2) AS valor_total_estoque,
    COUNT(*) FILTER (
        WHERE status_estoque = 'CRITICO'
    ) AS estoques_criticos,
    COUNT(*) FILTER (
        WHERE status_estoque = 'SEM ESTOQUE'
    ) AS estoques_zerados,
    COUNT(*) FILTER (
        WHERE status_estoque = 'ATENCAO'
    ) AS estoques_atencao,
    COUNT(*) FILTER (
        WHERE status_estoque = 'ADEQUADO'
    ) AS estoques_adequados
FROM public.vw_estoque_detalhado;


-- =====================================================
-- FIM DO ARQUIVO
-- =====================================================
