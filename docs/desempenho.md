# Desempenho do Banco de Dados — SupplyFlow

## 1. Objetivo

Este documento apresenta a análise de desempenho
do banco de dados SupplyFlow, considerando índices,
planos de execução, utilização de buffers e
armazenamento físico.

## 2. Ambiente de testes

| Componente | Especificação |
|---|---|
| SGBD | PostgreSQL 18 |
| Ferramenta | pgAdmin 4 |
| Banco de dados | supplyflow |
| Esquema | public |
| Tipo de dados | Simulados |
| Data dos testes | 13/12/2026 |

## 3. Estrutura do banco de dados

| Objeto | Quantidade |
|---|---:|
| Tabelas | 9 |
| Views | 5 |
| Índices | 20 |
| Triggers | 1 |
| Funções | 1 |
| Sequências IDENTITY | 9 |
| Registros nas tabelas | 8255 |

## 4. Estratégia de indexação

Os índices auxiliam na localização de registros,
na execução de consultas e na garantia de
unicidade das informações.

O PostgreSQL cria automaticamente índices
associados às restrições PRIMARY KEY e UNIQUE.

Índices adicionais podem auxiliar consultas
que utilizam filtros e relacionamentos.

### Consulta de verificação

```sql
SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;
```

## 5. Análise de planos de execução

A instrução EXPLAIN ANALYZE permite analisar
o plano utilizado pelo PostgreSQL e o tempo
real de execução de uma consulta.

A opção BUFFERS permite observar a utilização
de páginas de memória e operações de leitura.

### Consulta analisada

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM movimentacoes
WHERE produto_id = 35;
```

## 6. Métodos de varredura

### Sequential Scan

Realiza a leitura sequencial da tabela,
avaliando os registros conforme o filtro.

### Index Scan

Utiliza um índice para localizar registros
que atendem às condições da consulta.

### Bitmap Heap Scan

Utiliza um mapa de páginas para localizar
registros, podendo reduzir acessos dispersos
à tabela.

A escolha do método depende das estatísticas,
da seletividade e dos custos estimados
pelo otimizador do PostgreSQL.

## 7. Teste de varredura sequencial

Foi realizado um teste com varredura
sequencial forçada para a tabela movimentacoes.

| Métrica | Resultado |
|---|---:|
| Registros da tabela | 5000 |
| Produto pesquisado | 35 |
| Registros retornados | 23 |
| Registros removidos pelo filtro | 4977 |
| Shared buffer hits | 57 |
| Tempo de execução | 0,597 ms |
| Seletividade | 0,46% |

O filtro retornou uma pequena parcela dos
registros existentes na tabela.

O resultado demonstra a possibilidade de
benefício da indexação em consultas seletivas.

Entretanto, a vantagem efetiva deve ser
confirmada pela comparação dos planos
e tempos de execução.

## 8. Armazenamento físico

O tamanho total observado do banco de dados
foi de aproximadamente 10 MB.

### Distribuição por tabela

| Tabela | Dados (kB) | Índices (kB) | Total (kB) |
|---|---:|---:|---:|
| movimentacoes | 496 | 312 | 808 |
| estoques | 344 | 200 | 544 |
| itens_pedido | 128 | 112 | 240 |
| pedidos_compra | 88 | 64 | 152 |
| produtos | 56 | 48 | 104 |
| usuarios | 16 | 32 | 48 |
| categorias | 16 | 32 | 48 |
| fornecedores | 8 | 32 | 40 |
| armazens | 16 | 16 | 32 |
| Total | 1168 | 848 | 2016 |

O tamanho total do banco também inclui
catálogos internos e outros objetos
administrados pelo PostgreSQL.

### Consulta de armazenamento

```sql
SELECT
    relname AS tabela,
    pg_size_pretty(
        pg_table_size(relid)
    ) AS tamanho_dados,
    pg_size_pretty(
        pg_indexes_size(relid)
    ) AS tamanho_indices,
    pg_size_pretty(
        pg_total_relation_size(relid)
    ) AS tamanho_total
FROM pg_stat_user_tables
ORDER BY pg_total_relation_size(relid) DESC;
```

## 9. Recomendações de manutenção

- Monitorar consultas frequentes.
- Manter as estatísticas atualizadas.
- Avaliar a utilização dos índices.
- Evitar índices redundantes.
- Monitorar o crescimento das tabelas.
- Acompanhar o funcionamento do autovacuum.
- Reavaliar os planos de execução conforme
  o aumento do volume de dados.

## 10. Escalabilidade

O volume atual de dados é adequado para
demonstração e validação inicial do projeto.

Em ambientes com volumes maiores, recomenda-se
avaliar:

- Índices compostos.
- Otimização de consultas.
- Views materializadas.
- Particionamento de tabelas.
- Monitoramento de consultas.
- Testes de carga e concorrência.

Essas estratégias representam possibilidades
de evolução, não funcionalidades já implementadas.

## 11. Limitações dos testes

Os testes foram realizados em ambiente local,
utilizando dados simulados.

Os tempos de execução podem variar conforme
hardware, cache, concorrência e volume de dados.

Não foram estabelecidas garantias de desempenho
para ambientes de produção.

## 12. Considerações finais

A estrutura atual do SupplyFlow possui mecanismos
de indexação e recursos nativos do PostgreSQL
que auxiliam na integridade e no desempenho.

A análise dos planos de execução e do
armazenamento físico estabelece uma referência
inicial para futuras otimizações do projeto.
