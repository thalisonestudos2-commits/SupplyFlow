# Regras de Negócio — SupplyFlow

## 1. Objetivo

Este documento apresenta as regras de negócio do SupplyFlow,
responsáveis por orientar o funcionamento do sistema e
preservar a integridade das informações operacionais.

## 2. Cadastro de produtos

- Cada produto possui um identificador único.
- O SKU não pode ser duplicado.
- Cada produto está associado a uma categoria.
- O custo unitário não pode ser negativo.
- O estoque mínimo não pode ser negativo.

## 3. Cadastro de fornecedores

- Cada fornecedor possui um identificador único.
- O CNPJ não pode ser duplicado.
- Um fornecedor pode estar associado a vários pedidos
  de compra.

## 4. Gestão de estoque

- Cada estoque está associado a um produto e um armazém.
- Não podem existir registros duplicados para a mesma
  combinação de produto e armazém.
- A quantidade armazenada não pode ser negativa.
- Entradas devem aumentar o saldo disponível.
- Saídas devem diminuir o saldo disponível.
- Uma saída não deve ultrapassar a quantidade disponível.

## 5. Classificação dos estoques

A view vw_estoque_detalhado classifica os registros
conforme as seguintes condições:

| Status | Condição |
|---|---|
| SEM ESTOQUE | Quantidade igual a zero |
| CRITICO | Quantidade positiva abaixo do estoque mínimo |
| ATENCAO | Quantidade positiva igual ao estoque mínimo |
| ADEQUADO | Quantidade acima do estoque mínimo |

O estoque mínimo do produto é utilizado como referência
individual para cada armazém.

## 6. Pedidos de compra

Os pedidos de compra podem apresentar os seguintes status:

- PENDENTE
- APROVADO
- ENVIADO
- RECEBIDO
- CANCELADO

Cada pedido pode possuir vários itens.

Os pedidos simulados possuem três produtos distintos,
mas essa quantidade não representa uma limitação
obrigatória para futuras operações.

## 7. Itens de pedido

- A quantidade solicitada deve ser maior que zero.
- O preço unitário não pode ser negativo.
- Um produto não pode ser duplicado dentro do mesmo pedido.
- O valor total é calculado automaticamente pelo banco.

### Fórmula

    valor_total = quantidade * preco_unitario

## 8. Movimentações de estoque

Os tipos de movimentação permitidos são:

| Tipo | Finalidade |
|---|---|
| ENTRADA | Recebimento ou reposição de mercadorias |
| SAIDA | Distribuição ou retirada de mercadorias |

Cada movimentação deve possuir uma quantidade positiva.

As movimentações são associadas a produtos, armazéns
e usuários, permitindo a rastreabilidade das operações.

## 9. Controle de entregas

A situação das entregas é classificada pela view
vw_pedidos_compra.

| Situação | Regra |
|---|---|
| CANCELADO | Pedido cancelado |
| ENTREGUE NO PRAZO | Entrega realizada até a data prevista |
| ENTREGUE COM ATRASO | Entrega realizada após a data prevista |
| ATRASADO | Pedido sem entrega e com prazo vencido |
| EM ANDAMENTO | Demais pedidos não cancelados |

## 10. Avaliação de fornecedores

A pontualidade dos fornecedores é calculada considerando
somente os pedidos classificados como entregues.

    Pontualidade (%) =
    (Entregas no prazo / Total de entregas) * 100

Fornecedores sem entregas realizadas apresentam
taxa de pontualidade nula.

O volume de entregas também deve ser considerado
na avaliação de desempenho.

## 11. Controle de usuários

- Cada usuário possui um identificador único.
- O endereço de e-mail não pode ser duplicado.
- Os perfis devem respeitar os valores permitidos
  pelas restrições do banco de dados.

A autenticação e o controle de permissões da aplicação
serão implementados na camada de backend.

## 12. Automação do banco de dados

### Função

    fn_atualizar_timestamp()

### Trigger

    trg_estoques_atualizado_em

O trigger atualiza automaticamente a coluna atualizado_em
antes de uma alteração na tabela estoques.

## 13. Integridade referencial

As chaves estrangeiras garantem a associação entre
os registros relacionados, conforme as restrições
definidas no modelo físico do banco de dados.

As chaves primárias garantem a identificação única
dos registros.

## 14. Estado de implementação

| Regra | Implementação |
|---|---|
| Identificadores automáticos | IDENTITY |
| Integridade referencial | FOREIGN KEY |
| Unicidade de registros | UNIQUE |
| Validação de valores | CHECK |
| Campos obrigatórios | NOT NULL |
| Cálculo do valor dos itens | Coluna gerada |
| Atualização de timestamp | Trigger |
| Classificação dos estoques | View SQL |
| Classificação das entregas | View SQL |
| Indicadores de fornecedores | View SQL |
| Atualização dos saldos na geração de dados | Script SQL |
| Automação das futuras movimentações | Pendente |
| Autenticação e autorização | Pendente |

## 15. Considerações finais

As regras de negócio constituem a base operacional
do SupplyFlow e orientam o desenvolvimento das
camadas de aplicação e análise de dados.

Os dados atualmente cadastrados são fictícios
e destinados à demonstração e aos testes do projeto.