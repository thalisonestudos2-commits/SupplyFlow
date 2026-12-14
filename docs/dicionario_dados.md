# Dicionário de dados — SupplyFlow

Banco: `supplyflow` | Esquema: `public` | PostgreSQL 18

Inventário: 9 tabelas, 65 colunas e 70 restrições.

Fonte: extrações dos catálogos do PostgreSQL e teste de coluna gerada de 13/12/2026.

## Convenções

- Nulo: indica se a coluna aceita NULL.
- `—`: nenhum valor padrão explícito.
- IDENTITY: `GENERATED ALWAYS AS IDENTITY`, com sequência associada.
- As descrições das tabelas são interpretações funcionais dos nomes e campos.

## `armazens`

Cadastro de armazéns.

| Coluna | Tipo SQL | Nulo | Padrão | Geração |
|---|---|---|---|---|
| `id` | `integer` | Não | — | IDENTITY |
| `nome` | `varchar(100)` | Não | — | — |
| `endereco` | `text` | Sim | — | — |
| `cidade` | `varchar(100)` | Sim | — | — |
| `estado` | `char(2)` | Sim | — | — |
| `ativo` | `boolean` | Sim | `true` | — |

### Restrições

| Nome | Tipo | Definição |
|---|---|---|
| `armazens_id_not_null` | NOT NULL | `NOT NULL id` |
| `armazens_nome_not_null` | NOT NULL | `NOT NULL nome` |
| `armazens_pkey` | PRIMARY KEY | `PRIMARY KEY (id)` |

## `categorias`

Classificação de produtos.

| Coluna | Tipo SQL | Nulo | Padrão | Geração |
|---|---|---|---|---|
| `id` | `integer` | Não | — | IDENTITY |
| `nome` | `varchar(100)` | Não | — | — |
| `descricao` | `text` | Sim | — | — |
| `criado_em` | `timestamp without time zone` | Sim | `CURRENT_TIMESTAMP` | — |

### Restrições

| Nome | Tipo | Definição |
|---|---|---|
| `categorias_id_not_null` | NOT NULL | `NOT NULL id` |
| `categorias_nome_not_null` | NOT NULL | `NOT NULL nome` |
| `categorias_pkey` | PRIMARY KEY | `PRIMARY KEY (id)` |
| `categorias_nome_key` | UNIQUE | `UNIQUE (nome)` |

## `estoques`

Saldo por produto e armazém.

| Coluna | Tipo SQL | Nulo | Padrão | Geração |
|---|---|---|---|---|
| `id` | `integer` | Não | — | IDENTITY |
| `produto_id` | `integer` | Não | — | — |
| `armazem_id` | `integer` | Não | — | — |
| `quantidade` | `integer` | Não | `0` | — |
| `atualizado_em` | `timestamp without time zone` | Sim | `CURRENT_TIMESTAMP` | — |

### Restrições

| Nome | Tipo | Definição |
|---|---|---|
| `estoques_quantidade_check` | CHECK | `CHECK ((quantidade >= 0))` |
| `estoques_armazem_id_fkey` | FOREIGN KEY | `FOREIGN KEY (armazem_id) REFERENCES armazens(id)` |
| `estoques_produto_id_fkey` | FOREIGN KEY | `FOREIGN KEY (produto_id) REFERENCES produtos(id)` |
| `estoques_armazem_id_not_null` | NOT NULL | `NOT NULL armazem_id` |
| `estoques_id_not_null` | NOT NULL | `NOT NULL id` |
| `estoques_produto_id_not_null` | NOT NULL | `NOT NULL produto_id` |
| `estoques_quantidade_not_null` | NOT NULL | `NOT NULL quantidade` |
| `estoques_pkey` | PRIMARY KEY | `PRIMARY KEY (id)` |
| `estoques_produto_id_armazem_id_key` | UNIQUE | `UNIQUE (produto_id, armazem_id)` |

## `fornecedores`

Cadastro de fornecedores.

| Coluna | Tipo SQL | Nulo | Padrão | Geração |
|---|---|---|---|---|
| `id` | `integer` | Não | — | IDENTITY |
| `nome` | `varchar(150)` | Não | — | — |
| `cnpj` | `varchar(14)` | Sim | — | — |
| `email` | `varchar(150)` | Sim | — | — |
| `telefone` | `varchar(20)` | Sim | — | — |
| `cidade` | `varchar(100)` | Sim | — | — |
| `estado` | `char(2)` | Sim | — | — |
| `ativo` | `boolean` | Sim | `true` | — |
| `criado_em` | `timestamp without time zone` | Sim | `CURRENT_TIMESTAMP` | — |

### Restrições

| Nome | Tipo | Definição |
|---|---|---|
| `fornecedores_id_not_null` | NOT NULL | `NOT NULL id` |
| `fornecedores_nome_not_null` | NOT NULL | `NOT NULL nome` |
| `fornecedores_pkey` | PRIMARY KEY | `PRIMARY KEY (id)` |
| `fornecedores_cnpj_key` | UNIQUE | `UNIQUE (cnpj)` |

## `itens_pedido`

Itens dos pedidos de compra.

| Coluna | Tipo SQL | Nulo | Padrão | Geração |
|---|---|---|---|---|
| `id` | `integer` | Não | — | IDENTITY |
| `pedido_id` | `integer` | Não | — | — |
| `produto_id` | `integer` | Não | — | — |
| `quantidade` | `integer` | Não | — | — |
| `preco_unitario` | `numeric(12,2)` | Não | — | — |
| `valor_total` | `numeric(16,2)` | Sim | — | `quantidade * preco_unitario` |

### Restrições

| Nome | Tipo | Definição |
|---|---|---|
| `itens_pedido_preco_unitario_check` | CHECK | `CHECK ((preco_unitario >= (0)::numeric))` |
| `itens_pedido_quantidade_check` | CHECK | `CHECK ((quantidade > 0))` |
| `itens_pedido_pedido_id_fkey` | FOREIGN KEY | `FOREIGN KEY (pedido_id) REFERENCES pedidos_compra(id)` |
| `itens_pedido_produto_id_fkey` | FOREIGN KEY | `FOREIGN KEY (produto_id) REFERENCES produtos(id)` |
| `itens_pedido_id_not_null` | NOT NULL | `NOT NULL id` |
| `itens_pedido_pedido_id_not_null` | NOT NULL | `NOT NULL pedido_id` |
| `itens_pedido_preco_unitario_not_null` | NOT NULL | `NOT NULL preco_unitario` |
| `itens_pedido_produto_id_not_null` | NOT NULL | `NOT NULL produto_id` |
| `itens_pedido_quantidade_not_null` | NOT NULL | `NOT NULL quantidade` |
| `itens_pedido_pkey` | PRIMARY KEY | `PRIMARY KEY (id)` |
| `itens_pedido_pedido_id_produto_id_key` | UNIQUE | `UNIQUE (pedido_id, produto_id)` |

## `movimentacoes`

Histórico de movimentações.

| Coluna | Tipo SQL | Nulo | Padrão | Geração |
|---|---|---|---|---|
| `id` | `integer` | Não | — | IDENTITY |
| `produto_id` | `integer` | Não | — | — |
| `armazem_id` | `integer` | Não | — | — |
| `usuario_id` | `integer` | Sim | — | — |
| `tipo` | `varchar(10)` | Não | — | — |
| `quantidade` | `integer` | Não | — | — |
| `motivo` | `text` | Sim | — | — |
| `data_movimentacao` | `timestamp without time zone` | Sim | `CURRENT_TIMESTAMP` | — |

### Restrições

| Nome | Tipo | Definição |
|---|---|---|
| `movimentacoes_quantidade_check` | CHECK | `CHECK ((quantidade > 0))` |
| `movimentacoes_tipo_check` | CHECK | `CHECK (((tipo)::text = ANY ((ARRAY['ENTRADA'::character varying, 'SAIDA'::character varying])::text[])))` |
| `movimentacoes_armazem_id_fkey` | FOREIGN KEY | `FOREIGN KEY (armazem_id) REFERENCES armazens(id)` |
| `movimentacoes_produto_id_fkey` | FOREIGN KEY | `FOREIGN KEY (produto_id) REFERENCES produtos(id)` |
| `movimentacoes_usuario_id_fkey` | FOREIGN KEY | `FOREIGN KEY (usuario_id) REFERENCES usuarios(id)` |
| `movimentacoes_armazem_id_not_null` | NOT NULL | `NOT NULL armazem_id` |
| `movimentacoes_id_not_null` | NOT NULL | `NOT NULL id` |
| `movimentacoes_produto_id_not_null` | NOT NULL | `NOT NULL produto_id` |
| `movimentacoes_quantidade_not_null` | NOT NULL | `NOT NULL quantidade` |
| `movimentacoes_tipo_not_null` | NOT NULL | `NOT NULL tipo` |
| `movimentacoes_pkey` | PRIMARY KEY | `PRIMARY KEY (id)` |

## `pedidos_compra`

Pedidos de compra.

| Coluna | Tipo SQL | Nulo | Padrão | Geração |
|---|---|---|---|---|
| `id` | `integer` | Não | — | IDENTITY |
| `fornecedor_id` | `integer` | Não | — | — |
| `usuario_id` | `integer` | Sim | — | — |
| `armazem_id` | `integer` | Não | — | — |
| `data_pedido` | `date` | Não | `CURRENT_DATE` | — |
| `data_prevista` | `date` | Sim | — | — |
| `data_entrega` | `date` | Sim | — | — |
| `status` | `varchar(20)` | Não | `'PENDENTE'::character varying` | — |
| `observacoes` | `text` | Sim | — | — |
| `criado_em` | `timestamp without time zone` | Sim | `CURRENT_TIMESTAMP` | — |

### Restrições

| Nome | Tipo | Definição |
|---|---|---|
| `pedidos_compra_status_check` | CHECK | `CHECK (((status)::text = ANY ((ARRAY['PENDENTE'::character varying, 'APROVADO'::character varying, 'ENVIADO'::character varying, 'RECEBIDO'::character varying, 'CANCELADO'::character varying])::text[])))` |
| `pedidos_compra_armazem_id_fkey` | FOREIGN KEY | `FOREIGN KEY (armazem_id) REFERENCES armazens(id)` |
| `pedidos_compra_fornecedor_id_fkey` | FOREIGN KEY | `FOREIGN KEY (fornecedor_id) REFERENCES fornecedores(id)` |
| `pedidos_compra_usuario_id_fkey` | FOREIGN KEY | `FOREIGN KEY (usuario_id) REFERENCES usuarios(id)` |
| `pedidos_compra_armazem_id_not_null` | NOT NULL | `NOT NULL armazem_id` |
| `pedidos_compra_data_pedido_not_null` | NOT NULL | `NOT NULL data_pedido` |
| `pedidos_compra_fornecedor_id_not_null` | NOT NULL | `NOT NULL fornecedor_id` |
| `pedidos_compra_id_not_null` | NOT NULL | `NOT NULL id` |
| `pedidos_compra_status_not_null` | NOT NULL | `NOT NULL status` |
| `pedidos_compra_pkey` | PRIMARY KEY | `PRIMARY KEY (id)` |

## `produtos`

Cadastro de produtos.

| Coluna | Tipo SQL | Nulo | Padrão | Geração |
|---|---|---|---|---|
| `id` | `integer` | Não | — | IDENTITY |
| `categoria_id` | `integer` | Não | — | — |
| `sku` | `varchar(50)` | Não | — | — |
| `nome` | `varchar(150)` | Não | — | — |
| `descricao` | `text` | Sim | — | — |
| `unidade_medida` | `varchar(20)` | Sim | `'UN'::character varying` | — |
| `custo_unitario` | `numeric(12,2)` | Não | — | — |
| `estoque_minimo` | `integer` | Sim | `0` | — |
| `ativo` | `boolean` | Sim | `true` | — |
| `criado_em` | `timestamp without time zone` | Sim | `CURRENT_TIMESTAMP` | — |

### Restrições

| Nome | Tipo | Definição |
|---|---|---|
| `produtos_custo_unitario_check` | CHECK | `CHECK ((custo_unitario >= (0)::numeric))` |
| `produtos_estoque_minimo_check` | CHECK | `CHECK ((estoque_minimo >= 0))` |
| `produtos_categoria_id_fkey` | FOREIGN KEY | `FOREIGN KEY (categoria_id) REFERENCES categorias(id)` |
| `produtos_categoria_id_not_null` | NOT NULL | `NOT NULL categoria_id` |
| `produtos_custo_unitario_not_null` | NOT NULL | `NOT NULL custo_unitario` |
| `produtos_id_not_null` | NOT NULL | `NOT NULL id` |
| `produtos_nome_not_null` | NOT NULL | `NOT NULL nome` |
| `produtos_sku_not_null` | NOT NULL | `NOT NULL sku` |
| `produtos_pkey` | PRIMARY KEY | `PRIMARY KEY (id)` |
| `produtos_sku_key` | UNIQUE | `UNIQUE (sku)` |

## `usuarios`

Cadastro de usuários.

| Coluna | Tipo SQL | Nulo | Padrão | Geração |
|---|---|---|---|---|
| `id` | `integer` | Não | — | IDENTITY |
| `nome` | `varchar(150)` | Não | — | — |
| `email` | `varchar(150)` | Não | — | — |
| `senha_hash` | `text` | Não | — | — |
| `perfil` | `varchar(30)` | Não | — | — |
| `ativo` | `boolean` | Sim | `true` | — |
| `criado_em` | `timestamp without time zone` | Sim | `CURRENT_TIMESTAMP` | — |

### Restrições

| Nome | Tipo | Definição |
|---|---|---|
| `usuarios_perfil_check` | CHECK | `CHECK (((perfil)::text = ANY ((ARRAY['ADMIN'::character varying, 'GESTOR'::character varying, 'OPERADOR'::character varying, 'ANALISTA'::character varying])::text[])))` |
| `usuarios_email_not_null` | NOT NULL | `NOT NULL email` |
| `usuarios_id_not_null` | NOT NULL | `NOT NULL id` |
| `usuarios_nome_not_null` | NOT NULL | `NOT NULL nome` |
| `usuarios_perfil_not_null` | NOT NULL | `NOT NULL perfil` |
| `usuarios_senha_hash_not_null` | NOT NULL | `NOT NULL senha_hash` |
| `usuarios_pkey` | PRIMARY KEY | `PRIMARY KEY (id)` |
| `usuarios_email_key` | UNIQUE | `UNIQUE (email)` |

## Observações

- `itens_pedido.valor_total` é uma coluna gerada automaticamente, distinta das nove colunas IDENTITY.
- Um valor padrão não implica obrigatoriedade; a nulabilidade está indicada separadamente.
- Restrições CHECK não impedem NULL por si só.
- O modo de armazenamento da coluna gerada (STORED ou VIRTUAL) não foi verificado nesta extração.
