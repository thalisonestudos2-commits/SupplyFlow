-- =====================================================
-- PROJETO: SupplyFlow
-- MODULO: Analytics
-- ARQUIVO: 05_analise_produtos.sql
-- OBJETIVO: Analise estrategica dos produtos
-- SGBD: PostgreSQL 18
-- =====================================================


-- 01. Visao geral dos produtos

SELECT
    p.id AS produto_id,
    p.sku,
    p.nome AS produto,
    c.nome AS categoria,
    p.unidade_medida,
    p.custo_unitario,
    p.estoque_minimo,
    p.ativo
FROM public.produtos p
JOIN public.categorias c
    ON c.id = p.categoria_id
ORDER BY p.nome;


-- 02. Distribuicao dos produtos por categoria

SELECT
    c.nome AS categoria,
    COUNT(p.id) AS total_produtos,
    COUNT(p.id) FILTER (
        WHERE p.ativo = TRUE
    ) AS produtos_ativos,
    ROUND(AVG(p.custo_unitario), 2) AS custo_medio
FROM public.categorias c
LEFT JOIN public.produtos p
    ON p.categoria_id = c.id
GROUP BY c.id, c.nome
ORDER BY total_produtos DESC;


-- 03. Ranking financeiro dos produtos em estoque

SELECT
    produto_id,
    sku,
    produto,
    categoria,
    SUM(quantidade) AS estoque_total,
    ROUND(SUM(valor_estoque), 2) AS valor_total,
    DENSE_RANK() OVER (
        ORDER BY SUM(valor_estoque) DESC
    ) AS ranking
FROM public.vw_estoque_detalhado
GROUP BY produto_id, sku, produto, categoria
ORDER BY ranking, produto_id;


-- 04. Classificacao ABC pelo valor em estoque

WITH valores AS (
    SELECT
        produto_id,
        sku,
        produto,
        SUM(valor_estoque) AS valor_total
    FROM public.vw_estoque_detalhado
    GROUP BY produto_id, sku, produto
),
acumulado AS (
    SELECT
        *,
        SUM(valor_total) OVER () AS valor_geral,
        SUM(valor_total) OVER (
            ORDER BY valor_total DESC, produto_id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS valor_acumulado
    FROM valores
)
SELECT
    produto_id,
    sku,
    produto,
    ROUND(valor_total, 2) AS valor_total,
    ROUND(
        valor_total * 100.0 /
        NULLIF(valor_geral, 0),
        2
    ) AS participacao_percentual,
    ROUND(
        valor_acumulado * 100.0 /
        NULLIF(valor_geral, 0),
        2
    ) AS percentual_acumulado,
    CASE
        WHEN valor_geral = 0 THEN 'SEM VALOR'
        WHEN valor_acumulado <= valor_geral * 0.80
            THEN 'A'
        WHEN valor_acumulado <= valor_geral * 0.95
            THEN 'B'
        ELSE 'C'
    END AS classe_abc
FROM acumulado
ORDER BY valor_total DESC, produto_id;


-- 05. Participacao financeira por produto

SELECT
    produto_id,
    sku,
    produto,
    ROUND(SUM(valor_estoque), 2) AS valor_total,
    ROUND(
        SUM(valor_estoque) * 100.0 /
        NULLIF(SUM(SUM(valor_estoque)) OVER (), 0),
        2
    ) AS participacao_percentual
FROM public.vw_estoque_detalhado
GROUP BY produto_id, sku, produto
ORDER BY valor_total DESC;


-- 06. Produtos sem movimentacao registrada

SELECT
    p.id AS produto_id,
    p.sku,
    p.nome AS produto
FROM public.produtos p
WHERE NOT EXISTS (
    SELECT 1
    FROM public.movimentacoes m
    WHERE m.produto_id = p.id
)
ORDER BY p.nome;


-- 07. Produtos sem saidas nos ultimos 90 dias

SELECT
    p.id AS produto_id,
    p.sku,
    p.nome AS produto
FROM public.produtos p
WHERE p.ativo = TRUE
  AND NOT EXISTS (
      SELECT 1
      FROM public.movimentacoes m
      WHERE m.produto_id = p.id
        AND m.tipo = 'SAIDA'
        AND m.data_movimentacao >= CURRENT_DATE - 90
        AND m.data_movimentacao < CURRENT_DATE + 1
  )
ORDER BY p.nome;


-- 08. Consumo medio diario nos ultimos 90 dias

SELECT
    p.id AS produto_id,
    p.sku,
    p.nome AS produto,
    COALESCE(SUM(m.quantidade), 0) AS saidas_90_dias,
    ROUND(
        COALESCE(SUM(m.quantidade), 0) / 90.0,
        2
    ) AS consumo_medio_diario
FROM public.produtos p
LEFT JOIN public.movimentacoes m
    ON m.produto_id = p.id
   AND m.tipo = 'SAIDA'
   AND m.data_movimentacao >= CURRENT_DATE - 90
   AND m.data_movimentacao < CURRENT_DATE
GROUP BY p.id, p.sku, p.nome
ORDER BY consumo_medio_diario DESC;


-- 09. Cobertura estimada de estoque em dias

WITH estoque AS (
    SELECT
        produto_id,
        SUM(quantidade) AS estoque_atual
    FROM public.estoques
    GROUP BY produto_id
),
consumo AS (
    SELECT
        produto_id,
        SUM(quantidade) AS saidas_90_dias
    FROM public.movimentacoes
    WHERE tipo = 'SAIDA'
      AND data_movimentacao >= CURRENT_DATE - 90
      AND data_movimentacao < CURRENT_DATE
    GROUP BY produto_id
)
SELECT
    p.id AS produto_id,
    p.sku,
    p.nome AS produto,
    COALESCE(e.estoque_atual, 0) AS estoque_atual,
    COALESCE(c.saidas_90_dias, 0) AS saidas_90_dias,
    ROUND(
        COALESCE(e.estoque_atual, 0) * 90.0 /
        NULLIF(c.saidas_90_dias, 0),
        2
    ) AS cobertura_dias
FROM public.produtos p
LEFT JOIN estoque e
    ON e.produto_id = p.id
LEFT JOIN consumo c
    ON c.produto_id = p.id
ORDER BY cobertura_dias ASC NULLS LAST;


-- 10. Indicador aproximado de giro de estoque

WITH estoque AS (
    SELECT
        produto_id,
        SUM(quantidade) AS estoque_atual
    FROM public.estoques
    GROUP BY produto_id
),
saidas AS (
    SELECT
        produto_id,
        SUM(quantidade) AS total_saidas
    FROM public.movimentacoes
    WHERE tipo = 'SAIDA'
      AND data_movimentacao >= CURRENT_DATE - 90
      AND data_movimentacao < CURRENT_DATE
    GROUP BY produto_id
)
SELECT
    p.id AS produto_id,
    p.sku,
    p.nome AS produto,
    COALESCE(e.estoque_atual, 0) AS estoque_atual,
    COALESCE(s.total_saidas, 0) AS saidas_90_dias,
    ROUND(
        COALESCE(s.total_saidas, 0) * 1.0 /
        NULLIF(e.estoque_atual, 0),
        2
    ) AS giro_aproximado
FROM public.produtos p
LEFT JOIN estoque e
    ON e.produto_id = p.id
LEFT JOIN saidas s
    ON s.produto_id = p.id
ORDER BY giro_aproximado DESC NULLS LAST;


-- 11. Necessidade consolidada de reposicao

SELECT
    produto_id,
    sku,
    produto,
    COUNT(*) AS armazens_com_deficit,
    SUM(estoque_minimo - quantidade) AS unidades_repor,
    ROUND(
        SUM(
            (estoque_minimo - quantidade)
            * custo_unitario
        ),
        2
    ) AS custo_estimado_reposicao
FROM public.vw_estoque_detalhado
WHERE quantidade < estoque_minimo
GROUP BY produto_id, sku, produto
ORDER BY custo_estimado_reposicao DESC;


-- 12. Produtos com maior volume financeiro de saidas

SELECT
    produto_id,
    sku,
    produto,
    SUM(quantidade) AS unidades_saida,
    ROUND(SUM(valor_movimentacao), 2) AS valor_total
FROM public.vw_movimentacoes
WHERE tipo = 'SAIDA'
GROUP BY produto_id, sku, produto
ORDER BY valor_total DESC
LIMIT 10;


-- 13. Produtos ativos e inativos

SELECT
    CASE
        WHEN ativo = TRUE THEN 'ATIVO'
        WHEN ativo = FALSE THEN 'INATIVO'
        ELSE 'NAO INFORMADO'
    END AS situacao,
    COUNT(*) AS total_produtos
FROM public.produtos
GROUP BY ativo
ORDER BY total_produtos DESC;


-- 14. Resumo gerencial dos produtos

SELECT
    COUNT(*) AS total_produtos,
    COUNT(*) FILTER (
        WHERE ativo = TRUE
    ) AS produtos_ativos,
    COUNT(*) FILTER (
        WHERE ativo = FALSE
    ) AS produtos_inativos,
    COUNT(DISTINCT categoria_id) AS total_categorias,
    ROUND(AVG(custo_unitario), 2) AS custo_medio,
    MIN(custo_unitario) AS menor_custo,
    MAX(custo_unitario) AS maior_custo
FROM public.produtos;


-- =====================================================
-- FIM DO ARQUIVO
-- =====================================================
