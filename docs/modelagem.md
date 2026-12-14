# Modelagem de Dados — SupplyFlow

## 1. Introdução

O banco de dados do SupplyFlow utiliza o modelo relacional
para representar as operações de uma cadeia de suprimentos.

A modelagem organiza informações de produtos, fornecedores,
armazéns, estoques, compras, movimentações e usuários.

## 2. Entidades do sistema

| Entidade | Responsabilidade |
|---|---|
| categorias | Classificação dos produtos |
| produtos | Cadastro dos produtos |
| fornecedores | Cadastro dos fornecedores |
| armazens | Cadastro dos locais de armazenamento |
| estoques | Controle das quantidades armazenadas |
| pedidos_compra | Registro dos pedidos de compra |
| itens_pedido | Detalhamento dos produtos dos pedidos |
| movimentacoes | Histórico de movimentações de estoque |
| usuarios | Cadastro dos usuários do sistema |

## 3. Relacionamentos lógicos

- Uma categoria pode possuir vários produtos.
- Um produto pode estar presente em vários armazéns.
- Um armazém pode armazenar vários produtos.
- Um fornecedor pode estar associado a vários pedidos.
- Um pedido de compra pode possuir vários itens.
- Um produto pode participar de vários itens de pedido.
- Um produto pode possuir várias movimentações.
- Um armazém pode possuir várias movimentações.
- Um usuário pode estar associado a várias movimentações.

## 4. Entidades associativas

### Estoques

A tabela `estoques` representa a associação entre
produtos e armazéns.

A combinação de `produto_id` e `armazem_id` possui
uma restrição de unicidade, evitando registros
duplicados de estoque para o mesmo produto e armazém.

### Itens de pedido

A tabela `itens_pedido` representa a associação
entre pedidos de compra e produtos.

A combinação de `pedido_id` e `produto_id` possui
uma restrição de unicidade.

## 5. Identificação dos registros

As nove tabelas possuem uma coluna `id` do tipo INTEGER,
configurada como:

    GENERATED ALWAYS AS IDENTITY

Cada tabela possui sua própria sequência de identificação.

Essa estratégia permite a geração automática dos
identificadores dos registros.

## 6. Organização e normalização

A modelagem utiliza a separação de entidades cadastrais,
operacionais e associativas para reduzir redundâncias
e facilitar a manutenção dos dados.

### Entidades cadastrais

- categorias
- produtos
- fornecedores
- armazens
- usuarios

### Entidades operacionais

- pedidos_compra
- movimentacoes

### Entidades associativas

- estoques
- itens_pedido

## 7. Integridade dos dados

A estrutura utiliza mecanismos relacionais para
preservar a consistência das informações:

- Chaves primárias.
- Chaves estrangeiras.
- Restrições de unicidade.
- Identificadores automáticos.
- Índices.
- Trigger de atualização de timestamp.

## 8. Modelo físico

O modelo físico foi implementado no PostgreSQL 18.

| Objeto | Quantidade |
|---|---:|
| Tabelas | 9 |
| Views | 5 |
| Índices | 20 |
| Triggers | 1 |
| Funções | 1 |
| Sequências | 9 |
| Total de objetos contabilizados | 45 |

## 9. Benefícios da modelagem

- Organização estruturada das informações.
- Redução de duplicidade de registros.
- Rastreabilidade das operações.
- Controle de estoque por produto e armazém.
- Integração entre compras e gestão de estoque.
- Suporte a consultas analíticas.
- Facilidade de manutenção e expansão.

## 10. Considerações finais

A modelagem relacional constitui a base estrutural
do SupplyFlow e oferece suporte ao desenvolvimento
das futuras camadas de aplicação e inteligência
de negócios.