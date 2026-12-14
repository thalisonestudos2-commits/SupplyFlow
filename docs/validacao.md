# Validação do Banco de Dados — SupplyFlow

## 1. Objetivo

Este documento apresenta os procedimentos de
validação do banco de dados SupplyFlow, considerando
a estrutura, a integridade, os dados operacionais
e o funcionamento dos recursos implementados.

## 2. Ambiente de validação

| Componente | Especificação |
|---|---|
| SGBD | PostgreSQL 18 |
| Ferramenta | pgAdmin 4 |
| Banco principal | supplyflow |
| Banco de testes | supplyflow_teste |
| Esquema | public |
| Data | 13/12/2026 |
| Dados | Simulados |

## 3. Validação estrutural

A estrutura do banco de dados foi verificada
por meio de consultas aos catálogos do PostgreSQL.

| Objeto | Quantidade | Resultado |
|---|---:|---|
| Tabelas | 9 | Validado |
| Views | 5 | Validado |
| Índices | 20 | Validado |
| Funções | 1 | Validado |
| Triggers | 1 | Validado |
| Sequências IDENTITY | 9 | Validado |
| Colunas | 65 | Validado |
| Colunas geradas | 1 | Validado |

## 4. Validação das restrições

Foram identificadas 70 restrições na estrutura
do banco de dados.

| Tipo de restrição | Quantidade |
|---|---:|
| PRIMARY KEY | 9 |
| FOREIGN KEY | 11 |
| UNIQUE | 6 |
| CHECK | 9 |
| NOT NULL | 35 |
| Total | 70 |

Essas restrições contribuem para a integridade,
unicidade e consistência dos dados armazenados.

A existência das restrições foi confirmada
por meio da análise dos metadados.

## 5. Validação do volume de dados

| Tabela | Registros |
|---|---:|
| armazens | 5 |
| categorias | 10 |
| estoques | 1000 |
| fornecedores | 30 |
| itens_pedido | 1500 |
| movimentacoes | 5000 |
| pedidos_compra | 500 |
| produtos | 200 |
| usuarios | 10 |
| Total | 8255 |

As quantidades foram verificadas durante
os procedimentos de validação e restauração.

## 6. Validação das chaves primárias

As nove tabelas possuem identificadores
do tipo integer, configurados como:

    GENERATED ALWAYS AS IDENTITY

Esse mecanismo permite a geração automática
dos identificadores pelo PostgreSQL.

As restrições PRIMARY KEY garantem a unicidade
dos identificadores.

## 7. Validação da integridade referencial

Foram identificadas 11 chaves estrangeiras
responsáveis pelos relacionamentos entre
as tabelas do SupplyFlow.

Esses relacionamentos contemplam entidades
como produtos, categorias, fornecedores,
armazéns, usuários e pedidos de compra.

A estrutura das chaves estrangeiras foi
confirmada no dicionário de dados.

## 8. Validação da coluna gerada

A tabela itens_pedido possui a coluna valor_total,
calculada automaticamente pelo PostgreSQL.

### Expressão

    valor_total = quantidade * preco_unitario

A expressão foi confirmada por meio da consulta
aos metadados da coluna.

### Consulta para verificação dos valores

```sql
SELECT COUNT(*) AS inconsistencias
FROM public.itens_pedido
WHERE valor_total IS DISTINCT FROM
      (quantidade * preco_unitario);
```

Resultado esperado: zero inconsistências.

## 9. Validação dos estoques

A tabela estoques possui restrições destinadas
a impedir quantidades negativas e registros
duplicados para a mesma combinação de produto
e armazém.

### Consulta para verificar saldos negativos

```sql
SELECT COUNT(*) AS estoques_negativos
FROM public.estoques
WHERE quantidade < 0;
```

Resultado esperado: zero registros.

### Consulta para verificar duplicidades

```sql
SELECT
    produto_id,
    armazem_id,
    COUNT(*) AS quantidade_registros
FROM public.estoques
GROUP BY produto_id, armazem_id
HAVING COUNT(*) > 1;
```

Resultado esperado: nenhuma linha.

## 10. Validação das movimentações

Os tipos de movimentação permitidos são:

- ENTRADA
- SAIDA

As quantidades devem ser superiores a zero.

### Consulta de verificação

```sql
SELECT COUNT(*) AS movimentacoes_invalidas
FROM public.movimentacoes
WHERE quantidade <= 0
   OR tipo NOT IN ('ENTRADA', 'SAIDA');
```

Resultado esperado: zero registros.

## 11. Validação das views

Foram identificadas cinco views no esquema public.

| View | Finalidade |
|---|---|
| vw_desempenho_fornecedores | Avaliação dos fornecedores |
| vw_estoque_detalhado | Análise dos estoques |
| vw_kpis_gerenciais | Indicadores gerenciais |
| vw_movimentacoes | Histórico de movimentações |
| vw_pedidos_compra | Acompanhamento dos pedidos |

As definições SQL foram extraídas diretamente
do PostgreSQL e registradas no documento
views_kpis.md.

## 12. Validação dos indicadores gerenciais

A consulta à view vw_kpis_gerenciais retornou
20 indicadores gerenciais.

### Principais resultados

| Indicador | Resultado |
|---|---:|
| Produtos | 200 |
| Fornecedores | 30 |
| Armazéns | 5 |
| Unidades em estoque | 210950 |
| Valor do estoque | R$ 108.574.811,72 |
| Pedidos de compra | 500 |
| Valor total das compras | R$ 40.917.755,30 |
| Ticket médio | R$ 81.835,51 |
| Pontualidade | 42,33% |

Foram conferidos os cálculos do ticket médio,
da pontualidade, da taxa de pedidos atrasados
e do saldo movimentado.

Os resultados foram consistentes com os
indicadores exportados.

## 13. Validação do trigger

Foi realizado um teste de atualização
na tabela estoques do banco supplyflow_teste.

| Campo | Resultado |
|---|---|
| Registro de estoque | 1 |
| Produto | 35 |
| Armazém | 1 |
| Quantidade após atualização | 251 |
| Atualização do timestamp | Confirmada |
| Resultado do trigger | Aprovado |

O teste confirmou a atualização automática
da coluna atualizado_em no cenário avaliado.

## 14. Validação de desempenho

Foram realizadas análises de planos de execução
utilizando EXPLAIN ANALYZE e BUFFERS.

### Resultado da varredura sequencial

| Métrica | Resultado |
|---|---:|
| Registros analisados | 5000 |
| Registros retornados | 23 |
| Registros removidos pelo filtro | 4977 |
| Shared buffer hits | 57 |
| Tempo de execução | 0,597 ms |

Os resultados detalhados estão disponíveis
no documento desempenho.md.

## 15. Validação do backup e restauração

O banco supplyflow foi restaurado em um
ambiente independente denominado supplyflow_teste.

Foram verificadas:

- Contagens de registros.
- Estrutura do banco.
- Disponibilidade dos indicadores gerenciais.
- Atualização automática do timestamp.

O banco restaurado apresentou 8255 registros,
correspondentes ao volume do banco original.

Os procedimentos estão documentados
no arquivo backup_restore.md.

## 16. Matriz de validação

| Teste | Situação |
|---|---|
| Existência das tabelas | Validado |
| Existência das views | Validado |
| Existência dos índices | Validado |
| Metadados das chaves primárias | Validado |
| Metadados das chaves estrangeiras | Validado |
| Metadados das restrições UNIQUE | Validado |
| Metadados das restrições CHECK | Validado |
| Metadados das restrições NOT NULL | Validado |
| Sequências IDENTITY | Validado |
| Volume de dados | Validado |
| Expressão da coluna gerada | Validado |
| Consistência dos valores gerados | A confirmar |
| Ausência de estoques negativos | A confirmar |
| Ausência de estoques duplicados | A confirmar |
| Consistência das movimentações | A confirmar |
| Indicadores gerenciais | Validado |
| Funcionamento do trigger | Validado |
| Análise de desempenho | Realizado |
| Backup e restauração | Validado |

## 17. Evidências

As evidências dos procedimentos de validação
deverão ser organizadas na pasta:

    docs/evidencias/

Essa pasta deverá reunir registros visuais
dos testes realizados no PostgreSQL.

## 18. Limitações

A validação foi realizada em ambiente local
com dados simulados.

A inspeção dos metadados não substitui testes
funcionais de todas as restrições.

Os testes de carga, concorrência, segurança,
autenticação e integração com aplicações
deverão ser realizados nas etapas futuras.

## 19. Considerações finais

Os resultados obtidos demonstram que a estrutura
do banco de dados SupplyFlow está implementada
e apresenta os recursos previstos para esta
fase do projeto.

A documentação estabelece uma referência
para a continuidade do desenvolvimento,
manutenção e integração das futuras camadas
do sistema.
