-- =====================================================
-- PROJETO: SupplyFlow
-- MODULO: Analytics
-- ARQUIVO: 02_analise_fornecedores.sql
-- OBJETIVO: Avaliacao do desempenho dos fornecedores
-- SGBD: PostgreSQL 18
-- =====================================================


-- 01. Visao geral dos fornecedores

SELECT
    f.nome AS fornecedor,
    f.cidade,
    f.estado,
    f.ativo,
    v.*
FROM public.vw_desempenho_fornecedores v
JOIN public.fornecedores f
    ON f.id = v.fornecedor_id
ORDER BY f.nome;


-- 02. Ranking financeiro dos fornecedores

SELECT
    f.nome AS fornecedor,
    v.total_pedidos,
    v.valor_total_compras,
    DENSE_RANK() OVER (
        ORDER BY v.valor_total_compras DESC
    ) AS ranking
FROM public.vw_desempenho_fornecedores v
JOIN public.fornecedores f
    ON f.id = v.fornecedor_id
ORDER BY ranking, fornecedor;


-- 03. Top 10 fornecedores por volume de compras

SELECT
    f.nome AS fornecedor,
    v.total_pedidos,
    v.total_unidades,
    v.valor_total_compras
FROM public.vw_desempenho_fornecedores v
JOIN public.fornecedores f
    ON f.id = v.fornecedor_id
ORDER BY v.valor_total_compras DESC, f.id
LIMIT 10;


-- 04. Ranking de pontualidade

SELECT
    f.nome AS fornecedor,
    v.entregas_no_prazo,
    v.entregas_com_atraso,
    v.taxa_pontualidade,
    DENSE_RANK() OVER (
        ORDER BY v.taxa_pontualidade DESC
    ) AS ranking
FROM public.vw_desempenho_fornecedores v
JOIN public.fornecedores f
    ON f.id = v.fornecedor_id
WHERE v.taxa_pontualidade IS NOT NULL
ORDER BY ranking, fornecedor;


-- 05. Fornecedores com baixa pontualidade

SELECT
    f.nome AS fornecedor,
    v.total_pedidos,
    v.entregas_no_prazo,
    v.entregas_com_atraso,
    v.taxa_pontualidade
FROM public.vw_desempenho_fornecedores v
JOIN public.fornecedores f
    ON f.id = v.fornecedor_id
WHERE v.taxa_pontualidade < 50
ORDER BY v.taxa_pontualidade;


-- 06. Fornecedores com pedidos atrasados

SELECT
    f.nome AS fornecedor,
    v.total_pedidos,
    v.pedidos_atrasados,
    ROUND(
        v.pedidos_atrasados * 100.0 /
        NULLIF(v.total_pedidos, 0),
        2
    ) AS taxa_atrasos
FROM public.vw_desempenho_fornecedores v
JOIN public.fornecedores f
    ON f.id = v.fornecedor_id
WHERE v.pedidos_atrasados > 0
ORDER BY taxa_atrasos DESC;


-- 07. Ticket medio por fornecedor

SELECT
    f.nome AS fornecedor,
    v.total_pedidos,
    v.valor_total_compras,
    ROUND(
        v.valor_total_compras /
        NULLIF(v.total_pedidos, 0),
        2
    ) AS ticket_medio
FROM public.vw_desempenho_fornecedores v
JOIN public.fornecedores f
    ON f.id = v.fornecedor_id
ORDER BY ticket_medio DESC NULLS LAST;


-- 08. Prazo medio de entrega

SELECT
    f.nome AS fornecedor,
    v.entregas_no_prazo,
    v.entregas_com_atraso,
    v.prazo_medio_entrega
FROM public.vw_desempenho_fornecedores v
JOIN public.fornecedores f
    ON f.id = v.fornecedor_id
WHERE v.prazo_medio_entrega IS NOT NULL
ORDER BY v.prazo_medio_entrega;


-- 09. Participacao percentual nas compras

SELECT
    f.nome AS fornecedor,
    v.valor_total_compras,
    ROUND(
        v.valor_total_compras * 100.0 /
        NULLIF(
            SUM(v.valor_total_compras) OVER (),
            0
        ),
        2
    ) AS participacao_percentual
FROM public.vw_desempenho_fornecedores v
JOIN public.fornecedores f
    ON f.id = v.fornecedor_id
ORDER BY participacao_percentual DESC NULLS LAST;


-- 10. Classificacao analitica dos fornecedores

SELECT
    f.nome AS fornecedor,
    v.total_pedidos,
    v.entregas_no_prazo + v.entregas_com_atraso
        AS total_entregas,
    v.taxa_pontualidade,
    CASE
        WHEN v.taxa_pontualidade IS NULL
            THEN 'SEM AVALIACAO'
        WHEN v.taxa_pontualidade >= 90
            THEN 'EXCELENTE'
        WHEN v.taxa_pontualidade >= 75
            THEN 'BOM'
        WHEN v.taxa_pontualidade >= 50
            THEN 'REGULAR'
        ELSE 'CRITICO'
    END AS classificacao
FROM public.vw_desempenho_fornecedores v
JOIN public.fornecedores f
    ON f.id = v.fornecedor_id
ORDER BY v.taxa_pontualidade DESC NULLS LAST;


-- 11. Distribuicao geografica dos fornecedores

SELECT
    f.estado,
    COUNT(*) AS total_fornecedores,
    COUNT(*) FILTER (
        WHERE f.ativo = TRUE
    ) AS fornecedores_ativos,
    SUM(v.total_pedidos) AS total_pedidos,
    ROUND(
        SUM(v.valor_total_compras),
        2
    ) AS valor_total_compras
FROM public.fornecedores f
JOIN public.vw_desempenho_fornecedores v
    ON v.fornecedor_id = f.id
GROUP BY f.estado
ORDER BY valor_total_compras DESC;


-- 12. Resumo gerencial dos fornecedores

SELECT
    COUNT(*) AS total_fornecedores,
    SUM(total_pedidos) AS total_pedidos,
    ROUND(
        SUM(valor_total_compras),
        2
    ) AS valor_total_compras,
    SUM(total_unidades) AS total_unidades,
    SUM(entregas_no_prazo) AS entregas_no_prazo,
    SUM(entregas_com_atraso) AS entregas_com_atraso,
    SUM(pedidos_atrasados) AS pedidos_atrasados,
    ROUND(
        SUM(entregas_no_prazo) * 100.0 /
        NULLIF(
            SUM(entregas_no_prazo) +
            SUM(entregas_com_atraso),
            0
        ),
        2
    ) AS taxa_pontualidade_geral
FROM public.vw_desempenho_fornecedores;


-- =====================================================
-- FIM DO ARQUIVO
-- =====================================================
