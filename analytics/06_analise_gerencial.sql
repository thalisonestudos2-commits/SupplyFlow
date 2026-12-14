-- =====================================================
-- PROJETO: SupplyFlow
-- MODULO: Analytics
-- ARQUIVO: 06_analise_gerencial.sql
-- OBJETIVO: Analise estrategica e indicadores gerenciais
-- SGBD: PostgreSQL 18
-- =====================================================


-- 01. Painel geral de indicadores

SELECT *
FROM public.vw_kpis_gerenciais;


-- 02. Indicadores de risco de abastecimento

SELECT
    COUNT(*) AS registros_estoque,
    COUNT(*) FILTER (
        WHERE quantidade = 0
    ) AS estoques_zerados,
    COUNT(*) FILTER (
        WHERE quantidade < estoque_minimo
    ) AS estoques_abaixo_minimo,
    ROUND(
        COUNT(*) FILTER (
            WHERE quantidade < estoque_minimo
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS taxa_risco_abastecimento
FROM public.vw_estoque_detalhado;


-- 03. Investimento necessario para reposicao

SELECT
    armazem,
    COUNT(*) AS registros_com_deficit,
    SUM(estoque_minimo - quantidade)
        AS unidades_repor,
    ROUND(
        SUM(
            (estoque_minimo - quantidade)
            * custo_unitario
        ),
        2
    ) AS investimento_estimado
FROM public.vw_estoque_detalhado
WHERE quantidade < estoque_minimo
GROUP BY armazem
ORDER BY investimento_estimado DESC;


-- 04. Desempenho consolidado das entregas

SELECT
    SUM(total_pedidos) AS total_pedidos,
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
    ) AS taxa_pontualidade
FROM public.vw_desempenho_fornecedores;


-- 05. Fornecedores prioritarios para avaliacao

SELECT
    f.id AS fornecedor_id,
    f.nome AS fornecedor,
    v.total_pedidos,
    v.valor_total_compras,
    v.pedidos_atrasados,
    v.taxa_pontualidade
FROM public.vw_desempenho_fornecedores v
JOIN public.fornecedores f
    ON f.id = v.fornecedor_id
WHERE v.taxa_pontualidade < 50
   OR v.pedidos_atrasados > 0
ORDER BY
    v.pedidos_atrasados DESC,
    v.valor_total_compras DESC;


-- 06. Concentracao financeira dos estoques

WITH valores AS (
    SELECT
        produto_id,
        SUM(valor_estoque) AS valor_total
    FROM public.vw_estoque_detalhado
    GROUP BY produto_id
),
ranking AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            ORDER BY valor_total DESC, produto_id
        ) AS posicao
    FROM valores
)
SELECT
    ROUND(SUM(valor_total), 2)
        AS valor_geral_estoque,
    ROUND(
        SUM(valor_total) FILTER (
            WHERE posicao <= 10
        ),
        2
    ) AS valor_top_10_produtos,
    ROUND(
        SUM(valor_total) FILTER (
            WHERE posicao <= 10
        ) * 100.0 /
        NULLIF(SUM(valor_total), 0),
        2
    ) AS concentracao_percentual
FROM ranking;


-- 07. Concentracao das compras por fornecedor

WITH ranking AS (
    SELECT
        fornecedor_id,
        valor_total_compras,
        ROW_NUMBER() OVER (
            ORDER BY valor_total_compras DESC,
                     fornecedor_id
        ) AS posicao
    FROM public.vw_desempenho_fornecedores
)
SELECT
    ROUND(SUM(valor_total_compras), 2)
        AS valor_total_compras,
    ROUND(
        SUM(valor_total_compras) FILTER (
            WHERE posicao <= 5
        ),
        2
    ) AS valor_top_5_fornecedores,
    ROUND(
        SUM(valor_total_compras) FILTER (
            WHERE posicao <= 5
        ) * 100.0 /
        NULLIF(SUM(valor_total_compras), 0),
        2
    ) AS concentracao_percentual
FROM ranking;


-- 08. Painel integrado por armazem

WITH estoque AS (
    SELECT
        armazem_id,
        SUM(quantidade) AS unidades_estoque,
        SUM(valor_estoque) AS valor_estoque,
        COUNT(*) FILTER (
            WHERE quantidade < estoque_minimo
        ) AS registros_com_deficit
    FROM public.vw_estoque_detalhado
    GROUP BY armazem_id
),
compras AS (
    SELECT
        armazem_id,
        COUNT(*) AS total_pedidos,
        SUM(valor_pedido) AS valor_compras
    FROM public.vw_pedidos_compra
    GROUP BY armazem_id
),
movimentos AS (
    SELECT
        armazem_id,
        COUNT(*) AS total_movimentacoes,
        SUM(quantidade) FILTER (
            WHERE tipo = 'ENTRADA'
        ) AS entradas,
        SUM(quantidade) FILTER (
            WHERE tipo = 'SAIDA'
        ) AS saidas
    FROM public.movimentacoes
    GROUP BY armazem_id
)
SELECT
    a.id AS armazem_id,
    a.nome AS armazem,
    COALESCE(e.unidades_estoque, 0)
        AS unidades_estoque,
    ROUND(COALESCE(e.valor_estoque, 0), 2)
        AS valor_estoque,
    COALESCE(e.registros_com_deficit, 0)
        AS registros_com_deficit,
    COALESCE(c.total_pedidos, 0)
        AS total_pedidos,
    ROUND(COALESCE(c.valor_compras, 0), 2)
        AS valor_compras,
    COALESCE(m.total_movimentacoes, 0)
        AS total_movimentacoes,
    COALESCE(m.entradas, 0) AS entradas,
    COALESCE(m.saidas, 0) AS saidas
FROM public.armazens a
LEFT JOIN estoque e
    ON e.armazem_id = a.id
LEFT JOIN compras c
    ON c.armazem_id = a.id
LEFT JOIN movimentos m
    ON m.armazem_id = a.id
ORDER BY valor_estoque DESC;


-- 09. Painel integrado por categoria

WITH estoque AS (
    SELECT
        p.categoria_id,
        SUM(e.quantidade) AS unidades_estoque,
        SUM(e.quantidade * p.custo_unitario)
            AS valor_estoque
    FROM public.estoques e
    JOIN public.produtos p
        ON p.id = e.produto_id
    GROUP BY p.categoria_id
),
compras AS (
    SELECT
        p.categoria_id,
        SUM(ip.valor_total) AS valor_compras
    FROM public.itens_pedido ip
    JOIN public.produtos p
        ON p.id = ip.produto_id
    JOIN public.pedidos_compra pc
        ON pc.id = ip.pedido_id
    WHERE pc.status <> 'CANCELADO'
    GROUP BY p.categoria_id
),
movimentos AS (
    SELECT
        p.categoria_id,
        SUM(m.quantidade) AS unidades_saida
    FROM public.movimentacoes m
    JOIN public.produtos p
        ON p.id = m.produto_id
    WHERE m.tipo = 'SAIDA'
    GROUP BY p.categoria_id
)
SELECT
    c.id AS categoria_id,
    c.nome AS categoria,
    COALESCE(e.unidades_estoque, 0)
        AS unidades_estoque,
    ROUND(COALESCE(e.valor_estoque, 0), 2)
        AS valor_estoque,
    ROUND(COALESCE(cp.valor_compras, 0), 2)
        AS valor_compras,
    COALESCE(m.unidades_saida, 0)
        AS unidades_saida
FROM public.categorias c
LEFT JOIN estoque e
    ON e.categoria_id = c.id
LEFT JOIN compras cp
    ON cp.categoria_id = c.id
LEFT JOIN movimentos m
    ON m.categoria_id = c.id
ORDER BY valor_estoque DESC;


-- 10. Evolucao mensal integrada

WITH compras AS (
    SELECT
        DATE_TRUNC('month', data_pedido)::date AS mes,
        COUNT(*) AS total_pedidos,
        SUM(valor_pedido) AS valor_compras
    FROM public.vw_pedidos_compra
    GROUP BY DATE_TRUNC('month', data_pedido)
),
movimentos AS (
    SELECT
        DATE_TRUNC(
            'month', data_movimentacao
        )::date AS mes,
        SUM(quantidade) FILTER (
            WHERE tipo = 'ENTRADA'
        ) AS entradas,
        SUM(quantidade) FILTER (
            WHERE tipo = 'SAIDA'
        ) AS saidas
    FROM public.movimentacoes
    GROUP BY DATE_TRUNC('month', data_movimentacao)
)
SELECT
    COALESCE(c.mes, m.mes) AS mes,
    COALESCE(c.total_pedidos, 0) AS total_pedidos,
    ROUND(COALESCE(c.valor_compras, 0), 2)
        AS valor_compras,
    COALESCE(m.entradas, 0) AS entradas,
    COALESCE(m.saidas, 0) AS saidas,
    COALESCE(m.entradas, 0) -
    COALESCE(m.saidas, 0) AS saldo_movimentado
FROM compras c
FULL OUTER JOIN movimentos m
    ON m.mes = c.mes
ORDER BY mes;


-- 11. Prioridades operacionais de reposicao

SELECT
    sku,
    produto,
    categoria,
    armazem,
    quantidade,
    estoque_minimo,
    estoque_minimo - quantidade AS deficit,
    CASE
        WHEN quantidade = 0 THEN 'URGENTE'
        WHEN quantidade < estoque_minimo * 0.50
            THEN 'ALTA'
        ELSE 'MODERADA'
    END AS prioridade
FROM public.vw_estoque_detalhado
WHERE quantidade < estoque_minimo
ORDER BY
    CASE
        WHEN quantidade = 0 THEN 1
        WHEN quantidade < estoque_minimo * 0.50
            THEN 2
        ELSE 3
    END,
    deficit DESC;


-- 12. Painel executivo de metas operacionais

WITH estoque AS (
    SELECT
        ROUND(
            COUNT(*) FILTER (
                WHERE quantidade < estoque_minimo
            ) * 100.0 / NULLIF(COUNT(*), 0),
            2
        ) AS taxa_risco
    FROM public.vw_estoque_detalhado
),
entregas AS (
    SELECT
        ROUND(
            SUM(entregas_no_prazo) * 100.0 /
            NULLIF(
                SUM(entregas_no_prazo) +
                SUM(entregas_com_atraso),
                0
            ),
            2
        ) AS taxa_pontualidade
    FROM public.vw_desempenho_fornecedores
)
SELECT
    'RISCO DE ABASTECIMENTO' AS indicador,
    taxa_risco AS resultado_percentual,
    5.00 AS meta_percentual,
    CASE
        WHEN taxa_risco IS NULL THEN 'SEM DADOS'
        WHEN taxa_risco <= 5 THEN 'META ATINGIDA'
        ELSE 'FORA DA META'
    END AS situacao
FROM estoque

UNION ALL

SELECT
    'PONTUALIDADE DAS ENTREGAS',
    taxa_pontualidade,
    90.00,
    CASE
        WHEN taxa_pontualidade IS NULL
            THEN 'SEM DADOS'
        WHEN taxa_pontualidade >= 90
            THEN 'META ATINGIDA'
        ELSE 'FORA DA META'
    END
FROM entregas;


-- =====================================================
-- FIM DO ARQUIVO
-- =====================================================
