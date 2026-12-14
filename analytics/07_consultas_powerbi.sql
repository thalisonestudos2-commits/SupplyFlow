-- =====================================================
-- PROJETO: SupplyFlow
-- MODULO: Analytics
-- ARQUIVO: 07_consultas_powerbi.sql
-- OBJETIVO: Preparacao dos dados para Power BI
-- SGBD: PostgreSQL 18
-- =====================================================


-- 01. Dimensao de produtos (dim_produtos)

SELECT
    p.id AS produto_id,
    p.sku,
    p.nome AS produto,
    p.descricao,
    p.categoria_id,
    c.nome AS categoria,
    p.unidade_medida,
    p.custo_unitario,
    p.estoque_minimo,
    p.ativo,
    p.criado_em
FROM public.produtos p
JOIN public.categorias c
    ON c.id = p.categoria_id;


-- 02. Dimensao de fornecedores (dim_fornecedores)

SELECT
    id AS fornecedor_id,
    nome AS fornecedor,
    cidade,
    estado,
    ativo,
    criado_em
FROM public.fornecedores;


-- 03. Dimensao de armazens (dim_armazens)

SELECT
    id AS armazem_id,
    nome AS armazem,
    cidade,
    estado,
    ativo
FROM public.armazens;


-- 04. Dimensao de categorias (dim_categorias)

SELECT
    id AS categoria_id,
    nome AS categoria,
    descricao,
    criado_em
FROM public.categorias;


-- 05. Dimensao de usuarios (dim_usuarios)

SELECT
    id AS usuario_id,
    nome AS usuario,
    perfil,
    ativo
FROM public.usuarios;


-- 06. Dimensao calendario (dim_calendario)

WITH datas AS (
    SELECT data_pedido AS data
    FROM public.pedidos_compra

    UNION ALL

    SELECT data_prevista
    FROM public.pedidos_compra

    UNION ALL

    SELECT data_entrega
    FROM public.pedidos_compra

    UNION ALL

    SELECT data_movimentacao::date
    FROM public.movimentacoes
),
limites AS (
    SELECT
        DATE_TRUNC('year', MIN(data))::date
            AS data_inicial,
        (
            DATE_TRUNC('year', MAX(data))
            + INTERVAL '1 year'
            - INTERVAL '1 day'
        )::date AS data_final
    FROM datas
),
calendario AS (
    SELECT
        GENERATE_SERIES(
            data_inicial,
            data_final,
            INTERVAL '1 day'
        )::date AS data
    FROM limites
)
SELECT
    data,
    TO_CHAR(data, 'YYYYMMDD')::integer AS data_id,
    EXTRACT(YEAR FROM data)::integer AS ano,
    EXTRACT(MONTH FROM data)::integer AS mes,
    EXTRACT(DAY FROM data)::integer AS dia,
    EXTRACT(QUARTER FROM data)::integer AS trimestre,
    EXTRACT(WEEK FROM data)::integer AS semana,
    EXTRACT(ISOYEAR FROM data)::integer AS ano_iso,
    EXTRACT(ISODOW FROM data)::integer AS dia_semana,
    TO_CHAR(data, 'YYYY-MM') AS ano_mes,
    CASE EXTRACT(MONTH FROM data)
        WHEN 1 THEN 'Janeiro'
        WHEN 2 THEN 'Fevereiro'
        WHEN 3 THEN 'Marco'
        WHEN 4 THEN 'Abril'
        WHEN 5 THEN 'Maio'
        WHEN 6 THEN 'Junho'
        WHEN 7 THEN 'Julho'
        WHEN 8 THEN 'Agosto'
        WHEN 9 THEN 'Setembro'
        WHEN 10 THEN 'Outubro'
        WHEN 11 THEN 'Novembro'
        WHEN 12 THEN 'Dezembro'
    END AS nome_mes,
    CASE
        WHEN EXTRACT(ISODOW FROM data) IN (6, 7)
            THEN FALSE
        ELSE TRUE
    END AS dia_util
FROM calendario
ORDER BY data;


-- 07. Fato de estoques (fato_estoques)

SELECT
    estoque_id,
    produto_id,
    armazem_id,
    quantidade,
    estoque_minimo,
    custo_unitario,
    valor_estoque,
    status_estoque
FROM public.vw_estoque_detalhado;


-- 08. Fato de pedidos de compra (fato_pedidos)

SELECT
    pedido_id,
    fornecedor_id,
    armazem_id,
    usuario_id,
    data_pedido,
    data_prevista,
    data_entrega,
    status,
    total_itens,
    total_unidades,
    valor_pedido,
    prazo_entrega_dias,
    CASE
        WHEN status = 'CANCELADO'
            THEN 'CANCELADO'
        WHEN data_entrega IS NOT NULL
             AND data_entrega <= data_prevista
            THEN 'ENTREGUE NO PRAZO'
        WHEN data_entrega IS NOT NULL
             AND data_entrega > data_prevista
            THEN 'ENTREGUE COM ATRASO'
        WHEN data_entrega IS NULL
             AND data_prevista < CURRENT_DATE
            THEN 'ATRASADO'
        ELSE 'EM ANDAMENTO'
    END AS situacao_entrega
FROM public.vw_pedidos_compra;


-- 09. Fato de itens de compra (fato_itens_compra)

SELECT
    ip.id AS item_id,
    ip.pedido_id,
    ip.produto_id,
    pc.fornecedor_id,
    pc.armazem_id,
    pc.usuario_id,
    pc.data_pedido,
    pc.status,
    ip.quantidade,
    ip.preco_unitario,
    ip.valor_total
FROM public.itens_pedido ip
JOIN public.pedidos_compra pc
    ON pc.id = ip.pedido_id;


-- 10. Fato de movimentacoes (fato_movimentacoes)

SELECT
    m.id AS movimentacao_id,
    m.produto_id,
    m.armazem_id,
    m.usuario_id,
    m.data_movimentacao::date AS data,
    m.data_movimentacao,
    m.tipo,
    m.quantidade,
    p.custo_unitario,
    m.quantidade * p.custo_unitario
        AS valor_movimentacao,
    CASE
        WHEN m.tipo = 'ENTRADA'
            THEN m.quantidade
        WHEN m.tipo = 'SAIDA'
            THEN -m.quantidade
    END AS quantidade_liquida,
    m.motivo
FROM public.movimentacoes m
JOIN public.produtos p
    ON p.id = m.produto_id;


-- 11. Indicadores consolidados de fornecedores

SELECT *
FROM public.vw_desempenho_fornecedores;


-- 12. Indicadores gerenciais consolidados

SELECT *
FROM public.vw_kpis_gerenciais;


-- =====================================================
-- FIM DO ARQUIVO
-- =====================================================
