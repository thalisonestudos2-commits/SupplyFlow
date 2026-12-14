# Backup e Restauração — SupplyFlow

## 1. Objetivo

Este documento apresenta os procedimentos de backup,
restauração e validação do banco de dados SupplyFlow.

O objetivo é garantir a possibilidade de recuperação
da estrutura e dos dados em situações de falha,
perda de informações ou necessidade de migração.

## 2. Ambiente

| Componente | Especificação |
|---|---|
| SGBD | PostgreSQL 18 |
| Ferramenta | pgAdmin 4 |
| Banco original | supplyflow |
| Banco de restauração | supplyflow_teste |
| Esquema | public |
| Data dos testes | 13/12/2026 |
| Tipo de dados | Simulados |

## 3. Estratégia de backup

O backup lógico permite preservar a estrutura
e os dados do banco de dados.

O procedimento contempla objetos como:

- Tabelas.
- Registros.
- Chaves primárias.
- Chaves estrangeiras.
- Restrições.
- Índices.
- Views.
- Funções.
- Triggers.
- Sequências.

## 4. Procedimento de backup

O backup foi realizado utilizando o pgAdmin 4.

### Etapas para reprodução

1. Acessar o servidor PostgreSQL.
2. Localizar o banco supplyflow.
3. Clicar com o botão direito sobre o banco.
4. Selecionar Backup.
5. Definir o local de armazenamento.
6. Selecionar o formato Custom.
7. Configurar a exportação da estrutura e dos dados.
8. Executar o backup.
9. Verificar as mensagens de conclusão.

O formato Custom permite a utilização do pg_restore
e oferece flexibilidade na recuperação dos objetos.

## 5. Procedimento de restauração

A restauração foi realizada em um banco separado,
denominado supplyflow_teste.

Essa estratégia permite validar o backup sem
sobrescrever ou comprometer o banco original.

### Etapas para reprodução

1. Criar o banco supplyflow_teste.
2. Clicar com o botão direito sobre o banco.
3. Selecionar Restore.
4. Localizar o arquivo de backup.
5. Configurar a restauração da estrutura e dos dados.
6. Executar a restauração.
7. Verificar as mensagens de conclusão.
8. Validar os objetos e registros restaurados.

## 6. Validação dos registros restaurados

Após a restauração, foram verificadas as
quantidades de registros das nove tabelas.

| Tabela | Original | Restaurado |
|---|---:|---:|
| armazens | 5 | 5 |
| categorias | 10 | 10 |
| estoques | 1000 | 1000 |
| fornecedores | 30 | 30 |
| itens_pedido | 1500 | 1500 |
| movimentacoes | 5000 | 5000 |
| pedidos_compra | 500 | 500 |
| produtos | 200 | 200 |
| usuarios | 10 | 10 |
| Total | 8255 | 8255 |

As contagens apresentaram correspondência entre
o banco original e o banco restaurado.

A igualdade das contagens não substitui uma
comparação integral do conteúdo dos registros.

## 7. Validação dos objetos

A estrutura de referência do banco contempla:

| Objeto | Quantidade |
|---|---:|
| Tabelas | 9 |
| Views | 5 |
| Índices | 20 |
| Funções | 1 |
| Triggers | 1 |
| Sequências IDENTITY | 9 |

As consultas aos catálogos do PostgreSQL permitem
verificar a presença dos objetos após a restauração.

## 8. Validação dos indicadores gerenciais

A view vw_kpis_gerenciais foi consultada
no banco restaurado.

### Consulta utilizada

```sql
SELECT *
FROM public.vw_kpis_gerenciais;
```

### Indicadores verificados

| Indicador | Resultado |
|---|---:|
| Produtos | 200 |
| Fornecedores | 30 |
| Armazéns | 5 |
| Unidades em estoque | 210950 |
| Valor do estoque | R$ 108.574.811,72 |
| Pedidos de compra | 500 |
| Valor total de compras | R$ 40.917.755,30 |
| Ticket médio | R$ 81.835,51 |

Os indicadores apresentados foram consistentes
com os resultados observados no banco original.

## 9. Validação do trigger

Foi realizado um teste de atualização na tabela
estoques do banco supplyflow_teste.

O objetivo foi verificar o funcionamento
da atualização automática da coluna atualizado_em.

### Resultado observado

| Campo | Resultado |
|---|---|
| Registro de estoque | 1 |
| Produto | 35 |
| Armazém | 1 |
| Quantidade após atualização | 251 |
| Funcionamento do trigger | Confirmado |

O teste confirmou o funcionamento do mecanismo
de atualização automática do timestamp
no ambiente restaurado.

## 10. Segurança e armazenamento

Recomendações para o armazenamento dos backups:

- Manter cópias em locais diferentes.
- Restringir o acesso aos arquivos.
- Utilizar criptografia quando necessário.
- Evitar armazenar credenciais em arquivos públicos.
- Realizar testes periódicos de restauração.
- Definir políticas de retenção.
- Registrar as datas de criação dos backups.

Arquivos de backup contendo informações sensíveis
não devem ser publicados em repositórios públicos.

## 11. Política de backup recomendada

| Atividade | Frequência sugerida |
|---|---|
| Backup completo | Diária |
| Cópia em armazenamento separado | Diária |
| Teste de restauração | Mensal |
| Revisão da política de backup | Trimestral |

As frequências representam recomendações
para uma futura implantação em produção.

A execução automatizada dessas atividades
ainda não foi implementada.

## 12. Recuperação de desastres

Em situações de indisponibilidade ou perda de dados,
recomenda-se:

1. Identificar a causa do incidente.
2. Localizar o backup válido mais recente.
3. Preparar um ambiente de recuperação.
4. Restaurar o banco de dados.
5. Validar os objetos e registros.
6. Verificar os indicadores gerenciais.
7. Testar as funcionalidades essenciais.
8. Autorizar a retomada das operações.

## 13. Limitações

Os testes foram realizados em ambiente local,
com dados simulados.

Não foram mensurados formalmente:

- RTO: objetivo de tempo de recuperação.
- RPO: objetivo de ponto de recuperação.
- Tempo de recuperação em produção.
- Recuperação para um ponto específico no tempo.
- Disponibilidade em ambientes distribuídos.

## 14. Considerações finais

O procedimento de backup e restauração demonstrou
a capacidade de recuperar o banco SupplyFlow
em um ambiente independente.

A correspondência das contagens de registros,
a consulta dos indicadores gerenciais e o
funcionamento do trigger constituem evidências
da recuperação bem-sucedida no cenário testado.
