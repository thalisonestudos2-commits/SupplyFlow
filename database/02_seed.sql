BEGIN;

INSERT INTO categorias (nome, descricao)
SELECT nome, 'Categoria de materiais para operacao logistica'
FROM unnest(ARRAY[
    'Eletronicos', 'Embalagens', 'Ferramentas',
    'Escritorio', 'Limpeza', 'Seguranca',
    'Componentes', 'Manutencao', 'Insumos',
    'Acessorios'
]) AS nome;

INSERT INTO armazens (nome, cidade, estado)
VALUES
    ('CD Manaus', 'Manaus', 'AM'),
    ('CD Sao Paulo', 'Sao Paulo', 'SP'),
    ('CD Recife', 'Recife', 'PE'),
    ('CD Curitiba', 'Curitiba', 'PR'),
    ('CD Belem', 'Belem', 'PA');

INSERT INTO fornecedores (nome, email, cidade, estado)
SELECT
    'Fornecedor Demo ' || n,
    'fornecedor' || n || '@example.com',
    (ARRAY['Manaus','Sao Paulo','Recife',
           'Curitiba','Belem'])[1 + (n-1)%5],
    (ARRAY['AM','SP','PE','PR','PA'])[1 + (n-1)%5]
FROM generate_series(1,30) AS n;

INSERT INTO usuarios (nome, email, senha_hash, perfil, ativo)
SELECT
    'Usuario Demo ' || n,
    'usuario' || n || '@example.com',
    'LOGIN_DESABILITADO',
    (ARRAY['ADMIN','GESTOR','OPERADOR',
           'ANALISTA'])[1 + (n-1)%4],
    false
FROM generate_series(1,10) AS n;

INSERT INTO produtos (
    categoria_id, sku, nome,
    unidade_medida, custo_unitario, estoque_minimo
)
SELECT
    c.id,
    'SKU-' || lpad(c.id::text,3,'0')
           || '-' || lpad(n::text,3,'0'),
    c.nome || ' - Modelo ' || n,
    'UN',
    round((10 + random()*990)::numeric,2),
    10 + floor(random()*40)::integer
FROM categorias c
CROSS JOIN generate_series(1,20) AS n;

COMMIT;