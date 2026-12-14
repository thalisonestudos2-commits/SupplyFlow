-- =============================================
-- PROJETO: SupplyFlow
-- Arquivo: 03_seed_operacional.sql
-- Objetivo: Geracao de dados operacionais
-- =============================================

BEGIN;

-- 1. Estoques iniciais

INSERT INTO estoques (
    produto_id,
    armazem_id,
    quantidade,
    atualizado_em
)
SELECT
    p.id,
    a.id,
    floor(random() * 300)::integer,
    CURRENT_TIMESTAMP
FROM produtos p
CROSS JOIN armazens a
WHERE NOT EXISTS (
    SELECT 1
    FROM estoques e
    WHERE e.produto_id = p.id
      AND e.armazem_id = a.id
);

COMMIT;

-- =============================================
-- 2. Geracao de pedidos de compra
-- =============================================

BEGIN;

WITH dados AS (
    SELECT
        n,
        CURRENT_DATE - (10 + floor(random() * 355)::integer)
            AS data_pedido,
        5 + floor(random() * 25)::integer AS prazo,
        CASE
            WHEN n <= 300 THEN 'RECEBIDO'
            WHEN n <= 400 THEN 'ENVIADO'
            WHEN n <= 460 THEN 'APROVADO'
            ELSE 'PENDENTE'
        END AS status
    FROM generate_series(1, 500) AS n
)
INSERT INTO pedidos_compra (
    fornecedor_id,
    usuario_id,
    armazem_id,
    data_pedido,
    data_prevista,
    data_entrega,
    status,
    observacoes
)
SELECT
    (SELECT id FROM fornecedores
     ORDER BY random() + d.n * 0.0 LIMIT 1),

    (SELECT id FROM usuarios
     ORDER BY random() + d.n * 0.0 LIMIT 1),

    (SELECT id FROM armazens
     ORDER BY random() + d.n * 0.0 LIMIT 1),

    d.data_pedido,
    d.data_pedido + d.prazo,

    CASE
        WHEN d.status = 'RECEBIDO' THEN
            LEAST(
                CURRENT_DATE,
                d.data_pedido + d.prazo
                + floor(random() * 15)::integer - 5
            )
        ELSE NULL
    END,

    d.status,
    'Pedido simulado SupplyFlow'
FROM dados d
WHERE NOT EXISTS (
    SELECT 1 FROM pedidos_compra
);

COMMIT;

-- =============================================
-- 3. Geracao de itens dos pedidos de compra
-- =============================================

BEGIN;

INSERT INTO itens_pedido (
    pedido_id,
    produto_id,
    quantidade,
    preco_unitario
)
SELECT
    pc.id,
    p.id,
    5 + floor(random() * 96)::integer,
    round(
        p.custo_unitario *
        (0.90 + random() * 0.20)::numeric,
        2
    )
FROM pedidos_compra pc
CROSS JOIN LATERAL (
    SELECT
        id,
        custo_unitario
    FROM produtos
    ORDER BY random() + pc.id * 0.0
    LIMIT 3
) p
WHERE NOT EXISTS (
    SELECT 1
    FROM itens_pedido ip
    WHERE ip.pedido_id = pc.id
);

COMMIT;

-- =============================================
-- 4. Geracao de movimentacoes de estoque
-- =============================================

BEGIN;

DO $$
DECLARE
    i INTEGER;
    v_estoque RECORD;
    v_usuario INTEGER;
    v_tipo VARCHAR(10);
    v_quantidade INTEGER;
    v_motivo TEXT;
    v_data TIMESTAMP;
BEGIN
    IF EXISTS (SELECT 1 FROM movimentacoes) THEN
        RAISE EXCEPTION 'Ja existem movimentacoes cadastradas.';
    END IF;

    FOR i IN 1..5000 LOOP

        SELECT id, produto_id, armazem_id, quantidade
        INTO STRICT v_estoque
        FROM estoques
        ORDER BY random()
        LIMIT 1
        FOR UPDATE;

        SELECT id
        INTO STRICT v_usuario
        FROM usuarios
        ORDER BY random()
        LIMIT 1;

        v_data := CURRENT_TIMESTAMP
            - INTERVAL '365 days'
            + (i / 5000.0) * INTERVAL '365 days';

        IF random() < 0.45
            OR v_estoque.quantidade = 0 THEN

            v_tipo := 'ENTRADA';
            v_quantidade := 10 + floor(random() * 91)::integer;
            v_motivo := 'Reposicao de estoque';

            UPDATE estoques
            SET quantidade = quantidade + v_quantidade,
                atualizado_em = CURRENT_TIMESTAMP
            WHERE id = v_estoque.id;

        ELSE

            v_tipo := 'SAIDA';
            v_quantidade := LEAST(
                v_estoque.quantidade,
                1 + floor(random() * 50)::integer
            );

            v_motivo := 'Distribuicao de mercadorias';

            UPDATE estoques
            SET quantidade = quantidade - v_quantidade,
                atualizado_em = CURRENT_TIMESTAMP
            WHERE id = v_estoque.id;

        END IF;

        INSERT INTO movimentacoes (
            produto_id,
            armazem_id,
            usuario_id,
            tipo,
            quantidade,
            motivo,
            data_movimentacao
        )
        VALUES (
            v_estoque.produto_id,
            v_estoque.armazem_id,
            v_usuario,
            v_tipo,
            v_quantidade,
            v_motivo,
            v_data
        );

    END LOOP;
END $$;

COMMIT;