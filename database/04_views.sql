BEGIN;
SET LOCAL search_path TO public;

CREATE OR REPLACE VIEW public.vw_estoque_detalhado AS
SELECT e.id AS estoque_id,
    p.id AS produto_id,
    p.sku,
    p.nome AS produto,
    c.nome AS categoria,
    a.id AS armazem_id,
    a.nome AS armazem,
    p.unidade_medida,
    e.quantidade,
    p.estoque_minimo,
    p.custo_unitario,
    round(((e.quantidade)::numeric * p.custo_unitario), 2) AS valor_estoque,
        CASE
            WHEN (e.quantidade = 0) THEN 'SEM ESTOQUE'::text
            WHEN (e.quantidade < p.estoque_minimo) THEN 'CRITICO'::text
            WHEN (e.quantidade = p.estoque_minimo) THEN 'ATENCAO'::text
            ELSE 'ADEQUADO'::text
        END AS status_estoque,
    e.atualizado_em
   FROM (((estoques e
     JOIN produtos p ON ((p.id = e.produto_id)))
     JOIN categorias c ON ((c.id = p.categoria_id)))
     JOIN armazens a ON ((a.id = e.armazem_id)));

CREATE OR REPLACE VIEW public.vw_pedidos_compra AS
SELECT pc.id AS pedido_id,
    pc.fornecedor_id,
    pc.armazem_id,
    a.nome AS armazem,
    pc.usuario_id,
    pc.data_pedido,
    pc.data_prevista,
    pc.data_entrega,
    pc.status,
    count(ip.id) AS total_itens,
    COALESCE(sum(ip.quantidade), (0)::bigint) AS total_unidades,
    COALESCE(sum(ip.valor_total), (0)::numeric) AS valor_pedido,
    (pc.data_entrega - pc.data_pedido) AS prazo_entrega_dias,
        CASE
            WHEN ((pc.status)::text = 'CANCELADO'::text) THEN 'CANCELADO'::text
            WHEN ((pc.data_entrega IS NOT NULL) AND (pc.data_entrega <= pc.data_prevista)) THEN 'ENTREGUE NO PRAZO'::text
            WHEN (pc.data_entrega > pc.data_prevista) THEN 'ENTREGUE COM ATRASO'::text
            WHEN (CURRENT_DATE > pc.data_prevista) THEN 'ATRASADO'::text
            ELSE 'EM ANDAMENTO'::text
        END AS situacao_entrega
   FROM ((pedidos_compra pc
     JOIN armazens a ON ((a.id = pc.armazem_id)))
     LEFT JOIN itens_pedido ip ON ((ip.pedido_id = pc.id)))
  GROUP BY pc.id, a.nome;

CREATE OR REPLACE VIEW public.vw_movimentacoes AS
SELECT m.id AS movimentacao_id,
    m.produto_id,
    p.sku,
    p.nome AS produto,
    c.id AS categoria_id,
    c.nome AS categoria,
    m.armazem_id,
    m.usuario_id,
    m.tipo,
    m.quantidade,
    p.custo_unitario,
    round(((m.quantidade)::numeric * p.custo_unitario), 2) AS valor_movimentacao,
        CASE
            WHEN ((m.tipo)::text = 'ENTRADA'::text) THEN m.quantidade
            WHEN ((m.tipo)::text = 'SAIDA'::text) THEN (- m.quantidade)
            ELSE NULL::integer
        END AS quantidade_liquida,
    m.motivo,
    m.data_movimentacao,
    (m.data_movimentacao)::date AS data,
    (EXTRACT(year FROM m.data_movimentacao))::integer AS ano,
    (EXTRACT(month FROM m.data_movimentacao))::integer AS mes,
    (date_trunc('month'::text, m.data_movimentacao))::date AS mes_referencia
   FROM ((movimentacoes m
     JOIN produtos p ON ((p.id = m.produto_id)))
     JOIN categorias c ON ((c.id = p.categoria_id)));

CREATE OR REPLACE VIEW public.vw_desempenho_fornecedores AS
SELECT f.id AS fornecedor_id,
    count(v.pedido_id) AS total_pedidos,
    COALESCE(sum(v.valor_pedido), (0)::numeric) AS valor_total_compras,
    COALESCE(sum(v.total_unidades), (0)::numeric) AS total_unidades,
    count(v.pedido_id) FILTER (WHERE (v.situacao_entrega = 'ENTREGUE NO PRAZO'::text)) AS entregas_no_prazo,
    count(v.pedido_id) FILTER (WHERE (v.situacao_entrega = 'ENTREGUE COM ATRASO'::text)) AS entregas_com_atraso,
    count(v.pedido_id) FILTER (WHERE (v.situacao_entrega = 'ATRASADO'::text)) AS pedidos_atrasados,
    count(v.pedido_id) FILTER (WHERE (v.situacao_entrega = 'EM ANDAMENTO'::text)) AS pedidos_em_andamento,
    round(avg(v.prazo_entrega_dias) FILTER (WHERE (v.situacao_entrega = ANY (ARRAY['ENTREGUE NO PRAZO'::text, 'ENTREGUE COM ATRASO'::text]))), 2) AS prazo_medio_entrega,
    round(((100.0 * (count(v.pedido_id) FILTER (WHERE (v.situacao_entrega = 'ENTREGUE NO PRAZO'::text)))::numeric) / (NULLIF(count(v.pedido_id) FILTER (WHERE (v.situacao_entrega = ANY (ARRAY['ENTREGUE NO PRAZO'::text, 'ENTREGUE COM ATRASO'::text]))), 0))::numeric), 2) AS taxa_pontualidade
   FROM (fornecedores f
     LEFT JOIN vw_pedidos_compra v ON ((v.fornecedor_id = f.id)))
  GROUP BY f.id;

CREATE OR REPLACE VIEW public.vw_kpis_gerenciais AS
WITH estoque AS (
         SELECT count(*) AS registros_estoque,
            sum(vw_estoque_detalhado.quantidade) AS unidades_estoque,
            round(sum(vw_estoque_detalhado.valor_estoque), 2) AS valor_estoque,
            count(*) FILTER (WHERE (vw_estoque_detalhado.status_estoque = 'CRITICO'::text)) AS estoques_criticos,
            count(*) FILTER (WHERE (vw_estoque_detalhado.status_estoque = 'SEM ESTOQUE'::text)) AS estoques_zerados
           FROM vw_estoque_detalhado
        ), compras AS (
         SELECT count(*) AS total_pedidos,
            round(sum(vw_pedidos_compra.valor_pedido), 2) AS valor_total_compras,
            round(avg(vw_pedidos_compra.valor_pedido), 2) AS ticket_medio,
            count(*) FILTER (WHERE (vw_pedidos_compra.situacao_entrega = 'ATRASADO'::text)) AS pedidos_atrasados,
            count(*) FILTER (WHERE (vw_pedidos_compra.situacao_entrega = 'ENTREGUE NO PRAZO'::text)) AS entregas_no_prazo,
            count(*) FILTER (WHERE (vw_pedidos_compra.situacao_entrega = 'ENTREGUE COM ATRASO'::text)) AS entregas_com_atraso
           FROM vw_pedidos_compra
        ), movimentos AS (
         SELECT count(*) AS total_movimentacoes,
            sum(vw_movimentacoes.quantidade) FILTER (WHERE ((vw_movimentacoes.tipo)::text = 'ENTRADA'::text)) AS unidades_entrada,
            sum(vw_movimentacoes.quantidade) FILTER (WHERE ((vw_movimentacoes.tipo)::text = 'SAIDA'::text)) AS unidades_saida,
            sum(vw_movimentacoes.quantidade_liquida) AS saldo_movimentado
           FROM vw_movimentacoes
        )
 SELECT ( SELECT count(*) AS count
           FROM produtos) AS total_produtos,
    ( SELECT count(*) AS count
           FROM fornecedores) AS total_fornecedores,
    ( SELECT count(*) AS count
           FROM armazens) AS total_armazens,
    e.registros_estoque,
    e.unidades_estoque,
    e.valor_estoque,
    e.estoques_criticos,
    e.estoques_zerados,
    c.total_pedidos,
    c.valor_total_compras,
    c.ticket_medio,
    c.pedidos_atrasados,
    c.entregas_no_prazo,
    c.entregas_com_atraso,
    m.total_movimentacoes,
    m.unidades_entrada,
    m.unidades_saida,
    m.saldo_movimentado,
    round(((100.0 * (c.entregas_no_prazo)::numeric) / (NULLIF((c.entregas_no_prazo + c.entregas_com_atraso), 0))::numeric), 2) AS taxa_pontualidade,
    round(((100.0 * (c.pedidos_atrasados)::numeric) / (NULLIF(c.total_pedidos, 0))::numeric), 2) AS taxa_pedidos_atrasados
   FROM ((estoque e
     CROSS JOIN compras c)
     CROSS JOIN movimentos m);

COMMIT;
