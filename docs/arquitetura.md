# Arquitetura do SupplyFlow

## 1. Visão geral

O SupplyFlow é um projeto de gestão de cadeia de suprimentos
(Supply Chain Management), desenvolvido para integrar operações
de estoque, compras, fornecedores, armazenagem e análise de dados.

O projeto adota uma arquitetura modular, separando a persistência
dos dados, as regras de negócio, a interface de usuário e a
inteligência analítica.

## 2. Objetivos

- Centralizar informações operacionais.
- Controlar estoques e movimentações de produtos.
- Gerenciar fornecedores e pedidos de compra.
- Garantir a integridade dos dados.
- Disponibilizar indicadores gerenciais.
- Apoiar a tomada de decisões baseada em dados.

## 3. Arquitetura de componentes

| Componente | Responsabilidade |
|---|---|
| Database | Persistência e integridade dos dados |
| Backend | API e regras de negócio |
| Frontend | Interface de interação com o usuário |
| Analytics | Consultas e análises de dados |
| Power BI | Visualização de indicadores gerenciais |
| Data | Armazenamento de arquivos de dados |
| Docs | Documentação técnica e evidências |

## 4. Banco de dados

O projeto utiliza PostgreSQL 18 como sistema gerenciador
de banco de dados relacional.

A estrutura implementada possui:

- 9 tabelas relacionais.
- 5 views.
- 20 índices.
- 1 trigger.
- 1 função.
- 9 sequências associadas a colunas IDENTITY.
- Chaves primárias e restrições de unicidade.
- Identificadores gerados automaticamente.

O banco principal é denominado `supplyflow`.

O banco `supplyflow_teste` foi utilizado para validar
o processo de restauração do backup.

## 5. Volume de dados

| Entidade | Registros |
|---|---:|
| Armazéns | 5 |
| Categorias | 10 |
| Estoques | 1000 |
| Fornecedores | 30 |
| Itens de pedido | 1500 |
| Movimentações | 5000 |
| Pedidos de compra | 500 |
| Produtos | 200 |
| Usuários | 10 |
| **Total** | **8255** |

O tamanho total observado no banco principal foi de
aproximadamente 10 MB.

## 6. Organização do projeto

    SupplyFlow/
    ├── analytics/
    ├── backend/
    ├── data/
    ├── database/
    ├── docs/
    │   └── evidencias/
    ├── frontend/
    ├── powerbi/
    ├── .gitignore
    └── README.md

## 7. Tecnologias

### Tecnologias utilizadas

- PostgreSQL 18
- SQL
- PL/pgSQL
- pgAdmin 4
- Visual Studio Code
- Git
- Markdown

### Componentes previstos

- API de integração.
- Interface web.
- Camada de análise de dados.
- Dashboards em Power BI.

## 8. Qualidade e confiabilidade

O banco de dados foi submetido a verificações de estrutura,
testes de trigger, análise de planos de execução de consultas
e validação de backup e restauração.

A arquitetura modular permite a evolução independente
dos componentes e facilita a manutenção do sistema.

## 9. Estado atual

A camada de banco de dados encontra-se implementada e
submetida aos testes iniciais de validação.

As demais camadas serão desenvolvidas nas próximas
etapas do projeto.