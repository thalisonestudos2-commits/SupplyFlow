# Views e KPIs — SupplyFlow

## 1. Objetivo

Documentar as cinco views do esquema `public` do PostgreSQL, conforme as definições exportadas de `pg_views`. As views oferecem uma camada de consulta para análise operacional e gerencial.

## 2. Estoque detalhado — `vw_estoque_detalhado`

Uma linha por registro de estoque, com junções internas entre estoques, produtos, categorias e armazéns. Expõe identificação, SKU, produto, categoria, armazém, unidade de medida, quantidade, estoque mínimo, custo unitário e atualização.

- Valor do estoque: `ROUND(quantidade * custo_unitario, 2)`.
- `SEM ESTOQUE`: quantidade igual a zero (prioridade sobre as demais condições).
- `CRITICO`: quantidade abaixo do mínimo, após a condição anterior.
- `ATENCAO`: quantidade igual ao mínimo, após a condição anterior.
- `ADEQUADO`: demais casos.

## 3. Pedidos de compra — `vw_pedidos_compra`

Uma linha por pedido. Junção interna com armazéns e junção à esquerda com itens_pedido. Expõe identificadores, datas, status e agregações dos itens.

- Total de itens: contagem de registros de itens.
- Total de unidades: soma das quantidades, com zero na ausência de itens.
- Valor do pedido: soma de valor_total dos itens, com zero na ausência de itens.
- Prazo de entrega: data_entrega menos data_pedido, em dias; nulo sem entrega.

| Situação | Condição, em ordem de prioridade |
|---|---|
| CANCELADO | Status CANCELADO |
| ENTREGUE NO PRAZO | Data de entrega preenchida e menor ou igual à prevista |
| ENTREGUE COM ATRASO | Data de entrega maior que a prevista |
| ATRASADO | Data atual maior que a prevista, após as condições anteriores |
| EM ANDAMENTO | Demais casos |

## 4. Movimentações — `vw_movimentacoes`

Uma linha por movimentação, com junções internas a produtos e categorias. Expõe identificadores, SKU, produto, categoria, armazém, usuário, tipo, quantidade, custo, motivo e data.

- Valor da movimentação: quantidade multiplicada pelo custo unitário atual do produto, arredondado a duas casas.
- Quantidade líquida: positiva para ENTRADA, negativa para SAIDA e nula nos demais casos.
- Dimensões temporais: data, ano, mês e primeiro dia do mês de referência.

## 5. Desempenho de fornecedores — `vw_desempenho_fornecedores`

Uma linha por fornecedor, inclusive sem pedidos, por meio de LEFT JOIN com vw_pedidos_compra.

| Indicador | Cálculo |
|---|---|
| total_pedidos | Contagem de pedidos |
| valor_total_compras | Soma dos valores dos pedidos, ou zero |
| total_unidades | Soma das unidades, ou zero |
| entregas_no_prazo | Contagem de ENTREGUE NO PRAZO |
| entregas_com_atraso | Contagem de ENTREGUE COM ATRASO |
| pedidos_atrasados | Contagem de ATRASADO |
| pedidos_em_andamento | Contagem de EM ANDAMENTO |
| prazo_medio_entrega | Média dos dias de entrega dos pedidos classificados como entregues, duas casas decimais |
| taxa_pontualidade | 100 × entregas no prazo / total de entregas, duas casas decimais |

Sem entregas, a taxa e o prazo médio são nulos. Pedidos cancelados integram os totais gerais, mas não as contagens de entregas.

## 6. KPIs gerenciais — `vw_kpis_gerenciais`

Retorna uma linha consolidada. Utiliza três CTEs (estoque, compras e movimentos), combinadas por CROSS JOIN, e contagens diretas dos cadastros.

| Indicador | Cálculo |
|---|---|
| total_produtos | Contagem de produtos |
| total_fornecedores | Contagem de fornecedores |
| total_armazens | Contagem de armazéns |
| registros_estoque | Contagem de registros de estoque |
| unidades_estoque | Soma das quantidades em estoque |
| valor_estoque | Soma dos valores de estoque, duas casas decimais |
| estoques_criticos | Contagem de CRITICO |
| estoques_zerados | Contagem de SEM ESTOQUE |
| total_pedidos | Contagem de pedidos |
| valor_total_compras | Soma dos valores dos pedidos, duas casas decimais |
| ticket_medio | Média dos valores dos pedidos, duas casas decimais |
| pedidos_atrasados | Contagem de ATRASADO |
| entregas_no_prazo | Contagem de ENTREGUE NO PRAZO |
| entregas_com_atraso | Contagem de ENTREGUE COM ATRASO |
| total_movimentacoes | Contagem de movimentações |
| unidades_entrada | Soma das quantidades de ENTRADA |
| unidades_saida | Soma das quantidades de SAIDA |
| saldo_movimentado | Soma das quantidades líquidas |
| taxa_pontualidade | 100 × entregas no prazo / (entregas no prazo + entregas com atraso) |
| taxa_pedidos_atrasados | 100 × pedidos atrasados / total de pedidos |

As taxas são arredondadas a duas casas e retornam NULL quando o denominador é zero, por meio de NULLIF.

## 7. Dependências

```mermaid
graph TD
  E[estoques, produtos, categorias, armazens] --> V1[vw_estoque_detalhado]
  P[pedidos_compra, armazens, itens_pedido] --> V2[vw_pedidos_compra]
  M[movimentacoes, produtos, categorias] --> V3[vw_movimentacoes]
  F[fornecedores] --> V4[vw_desempenho_fornecedores]
  V2 --> V4
  V1 --> V5[vw_kpis_gerenciais]
  V2 --> V5
  V3 --> V5
  C[produtos, fornecedores, armazens] --> V5
```

## 8. Considerações e limitações

- As contagens de cadastros não filtram registros inativos.
- Totais de compras e ticket médio incluem pedidos cancelados; não representam necessariamente compras efetivamente realizadas.
- A taxa de pedidos atrasados usa todos os pedidos no denominador, inclusive cancelados.
- O atraso de pedidos em aberto depende de CURRENT_DATE.
- Valores de movimentação utilizam o custo atual do produto, não um custo histórico registrado na movimentação.
- Saldo movimentado não equivale necessariamente ao estoque atual, pois não incorpora automaticamente saldos iniciais ou outros ajustes.
- Somas sem registros correspondentes podem retornar NULL na view gerencial.
- A soma de unidades agrega produtos com diferentes unidades de medida; deve ser interpretada com cautela.

## 9. Consultas de validação

```sql
SELECT * FROM public.vw_kpis_gerenciais;
SELECT status_estoque, COUNT(*) FROM public.vw_estoque_detalhado GROUP BY status_estoque;
SELECT situacao_entrega, COUNT(*) FROM public.vw_pedidos_compra GROUP BY situacao_entrega;
SELECT tipo, SUM(quantidade) FROM public.vw_movimentacoes GROUP BY tipo;
SELECT * FROM public.vw_desempenho_fornecedores ORDER BY fornecedor_id;
```

Os resultados numéricos atuais devem ser registrados após a execução das consultas no banco original. O CSV exportado contém definições, não resultados dos indicadores.

## 10. Definições SQL exportadas

As consultas abaixo reproduzem as definições retornadas pelo PostgreSQL.

### `vw_desempenho_fornecedores`

```sql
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
```

### `vw_estoque_detalhado`

```sql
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
```

### `vw_kpis_gerenciais`

```sql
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
```

### `vw_movimentacoes`

```sql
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
```

### `vw_pedidos_compra`

```sql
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
```

## Apêndice — Resultados dos KPIs gerenciais

Resultados exportados do banco original `supplyflow` em 13/12/2026. Dados fictícios de demonstração.

| Indicador | Valor observado |
|---|---:|
| `total_produtos` | 200 |
| `total_fornecedores` | 30 |
| `total_armazens` | 5 |
| `registros_estoque` | 1.000 |
| `unidades_estoque` | 210.950 |
| `valor_estoque` | R$ 108.574.811,72 |
| `estoques_criticos` | 33 |
| `estoques_zerados` | 16 |
| `total_pedidos` | 500 |
| `valor_total_compras` | R$ 40.917.755,30 |
| `ticket_medio` | R$ 81.835,51 |
| `pedidos_atrasados` | 197 |
| `entregas_no_prazo` | 127 |
| `entregas_com_atraso` | 173 |
| `total_movimentacoes` | 5.000 |
| `unidades_entrada` | 127.485 |
| `unidades_saida` | 66.349 |
| `saldo_movimentado` | 61.136 |
| `taxa_pontualidade` | 42,33% |
| `taxa_pedidos_atrasados` | 39,40% |

Conferências: ticket médio = 40.917.755,30 / 500 = 81.835,51 (arredondado); pontualidade = 127 / 300 × 100 = 42,33%; pedidos atrasados = 197 / 500 × 100 = 39,40%; saldo movimentado = 127.485 − 66.349 = 61.136. Essas conferências não substituem a validação independente dos dados de origem. Indicadores dependentes de CURRENT_DATE podem variar com o tempo.
