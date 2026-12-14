
-- =====================================================
-- PROJETO: SupplyFlow
-- Banco de dados: PostgreSQL
-- Arquivo: 01_schema.sql
-- Objetivo: Estrutura inicial do banco de dados
-- =====================================================

BEGIN;

-- 1. Categorias
CREATE TABLE categorias (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Fornecedores
CREATE TABLE fornecedores (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    cnpj VARCHAR(14) UNIQUE,
    email VARCHAR(150),
    telefone VARCHAR(20),
    cidade VARCHAR(100),
    estado CHAR(2),
    ativo BOOLEAN DEFAULT TRUE,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Produtos
CREATE TABLE produtos (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    categoria_id INTEGER NOT NULL REFERENCES categorias(id),
    sku VARCHAR(50) NOT NULL UNIQUE,
    nome VARCHAR(150) NOT NULL,
    descricao TEXT,
    unidade_medida VARCHAR(20) DEFAULT 'UN',
    custo_unitario NUMERIC(12,2) NOT NULL CHECK (custo_unitario >= 0),
    estoque_minimo INTEGER DEFAULT 0 CHECK (estoque_minimo >= 0),
    ativo BOOLEAN DEFAULT TRUE,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Armazens
CREATE TABLE armazens (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    endereco TEXT,
    cidade VARCHAR(100),
    estado CHAR(2),
    ativo BOOLEAN DEFAULT TRUE
);

-- 5. Usuarios
CREATE TABLE usuarios (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    senha_hash TEXT NOT NULL,
    perfil VARCHAR(30) NOT NULL CHECK (
        perfil IN ('ADMIN', 'GESTOR', 'OPERADOR', 'ANALISTA')
    ),
    ativo BOOLEAN DEFAULT TRUE,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 6. Estoques
CREATE TABLE estoques (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    produto_id INTEGER NOT NULL REFERENCES produtos(id),
    armazem_id INTEGER NOT NULL REFERENCES armazens(id),
    quantidade INTEGER NOT NULL DEFAULT 0 CHECK (quantidade >= 0),
    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (produto_id, armazem_id)
);

-- 7. Movimentacoes
CREATE TABLE movimentacoes (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    produto_id INTEGER NOT NULL REFERENCES produtos(id),
    armazem_id INTEGER NOT NULL REFERENCES armazens(id),
    usuario_id INTEGER REFERENCES usuarios(id),
    tipo VARCHAR(10) NOT NULL CHECK (
        tipo IN ('ENTRADA', 'SAIDA')
    ),
    quantidade INTEGER NOT NULL CHECK (quantidade > 0),
    motivo TEXT,
    data_movimentacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 8. Pedidos de compra
CREATE TABLE pedidos_compra (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fornecedor_id INTEGER NOT NULL REFERENCES fornecedores(id),
    usuario_id INTEGER REFERENCES usuarios(id),
    armazem_id INTEGER NOT NULL REFERENCES armazens(id),
    data_pedido DATE NOT NULL DEFAULT CURRENT_DATE,
    data_prevista DATE,
    data_entrega DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDENTE' CHECK (
        status IN (
            'PENDENTE',
            'APROVADO',
            'ENVIADO',
            'RECEBIDO',
            'CANCELADO'
        )
    ),
    observacoes TEXT,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 9. Itens dos pedidos
CREATE TABLE itens_pedido (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pedido_id INTEGER NOT NULL REFERENCES pedidos_compra(id),
    produto_id INTEGER NOT NULL REFERENCES produtos(id),
    quantidade INTEGER NOT NULL CHECK (quantidade > 0),
    preco_unitario NUMERIC(12,2) NOT NULL CHECK (preco_unitario >= 0),
    valor_total NUMERIC(16,2) GENERATED ALWAYS AS (
        quantidade * preco_unitario
    ) STORED,
    UNIQUE (pedido_id, produto_id)
);

-- Indices para desempenho
CREATE INDEX idx_produtos_categoria
    ON produtos(categoria_id);

CREATE INDEX idx_movimentacoes_produto
    ON movimentacoes(produto_id);

CREATE INDEX idx_movimentacoes_data
    ON movimentacoes(data_movimentacao);

CREATE INDEX idx_pedidos_fornecedor
    ON pedidos_compra(fornecedor_id);

CREATE INDEX idx_pedidos_status
    ON pedidos_compra(status);

COMMIT;
