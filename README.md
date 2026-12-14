
# 📦 SupplyFlow

Sistema de Monitoramento e Gestão Operacional | SQL, Data Analytics & Business Intelligence

## 📋 Sobre o projeto

O SupplyFlow é um projeto de portfólio voltado à análise de operações logísticas, controle de estoque, acompanhamento de fornecedores, compras e indicadores de desempenho operacional.

O projeto simula um ambiente empresarial de distribuição, integrando banco de dados relacional, consultas analíticas, modelagem de dados e dashboards interativos.

Seu objetivo é transformar dados operacionais em informações estratégicas para apoiar a tomada de decisões.

## 🎯 Objetivos

- Monitorar níveis e valores de estoque.
- Identificar posições de estoque abaixo do mínimo.
- Avaliar o desempenho de fornecedores.
- Acompanhar pedidos, compras e entregas.
- Analisar movimentações de entrada e saída.
- Monitorar indicadores de desempenho operacional.
- Apoiar decisões gerenciais por meio de Business Intelligence.

## 🛠️ Tecnologias utilizadas

| Tecnologia | Aplicação |
|---|---|
| PostgreSQL 18 | Banco de dados relacional |
| SQL | Consultas, views e análises |
| pgAdmin 4 | Administração do banco de dados |
| Power BI Desktop | Dashboards interativos |
| Power Query | Extração e transformação de dados |
| DAX | Medidas e indicadores de desempenho |
| Visual Studio Code | Desenvolvimento e documentação |

## 🗄️ Banco de dados

O banco de dados foi estruturado para representar operações logísticas utilizando dados simulados.

### Estrutura implementada

- 9 tabelas relacionais.
- 5 views.
- 20 índices.
- 1 trigger.
- 1 função.
- 9 sequências de identidade.
- Chaves primárias e estrangeiras.
- Regras de integridade referencial.
- Procedimentos de backup e restauração.

### Volume de dados

| Entidade | Registros |
|---|---:|
| Produtos | 200 |
| Categorias | 10 |
| Fornecedores | 30 |
| Armazéns | 5 |
| Posições de estoque | 1.000 |
| Pedidos de compra | 500 |
| Itens de pedidos | 1.500 |
| Movimentações | 5.000 |
| Usuários | 10 |
| **Total** | **8.255** |

## 📊 Principais indicadores da base original

| Indicador | Resultado |
|---|---:|
| Valor total do estoque | R$ 108.574.811,72 |
| Valor total de compras | R$ 40.917.755,30 |
| Ticket médio | R$ 81.835,51 |
| Taxa de pontualidade | 42,33% |
| Unidades em estoque | 210.950 |
| Total de pedidos | 500 |
| Posições abaixo do mínimo | 49 |
| Pedidos atrasados | 198 |

Os indicadores registram a base original demonstrada nas imagens. Os scripts usam random() e CURRENT_DATE; uma nova geração pode produzir valores diferentes.

## 📈 Dashboard Power BI

O relatório é composto por seis páginas interativas, com menu lateral personalizado, filtros, indicadores gerenciais e visualizações integradas ao modelo de dados.

### 01 — Visão Executiva

Visão consolidada dos principais indicadores operacionais e financeiros.

![Visão Executiva](docs/evidencias/01_visao_executiva.png)

### 02 — Análise de Estoques

Monitoramento de valores, quantidades, distribuição por armazém e posições abaixo do estoque mínimo.

![Análise de Estoques](docs/evidencias/02_estoques.png)

### 03 — Análise de Compras

Acompanhamento de valores comprados, pedidos, ticket médio e evolução mensal das compras.

![Análise de Compras](docs/evidencias/03_compras.png)

### 04 — Análise de Fornecedores

Avaliação de pontualidade, volume de compras, pedidos atrasados e prazo médio de entrega.

![Análise de Fornecedores](docs/evidencias/04_fornecedores.png)

### 05 — Análise de Movimentações

Monitoramento de entradas, saídas, volumes e valores movimentados.

![Análise de Movimentações](docs/evidencias/05_movimentacoes.png)

### 06 — Análise de Produtos

Análise de disponibilidade, distribuição por categoria, quantidades e valores por produto.

![Análise de Produtos](docs/evidencias/06_produtos.png)

## 🧠 Competências técnicas aplicadas

### Banco de dados e SQL

- Modelagem relacional.
- Normalização de dados.
- DDL e DML.
- JOINs e agregações.
- Subconsultas e consultas analíticas.
- Views e índices.
- Triggers e funções.
- Integridade referencial.
- Análise de desempenho.
- Backup e restauração.

### Business Intelligence

- Extração e transformação de dados.
- Integração entre PostgreSQL e Power BI.
- Modelagem dimensional.
- Tabelas fato e dimensão.
- Relacionamentos entre tabelas.
- Criação de calendário.
- Desenvolvimento de medidas DAX.
- Construção de KPIs.
- Visualização e análise de dados.
- Navegação interativa entre páginas.

## 📁 Estrutura do projeto

```text
SupplyFlow/
├── analytics/
├── backend/
├── data/
├── database/
├── docs/
│   └── evidencias/
├── frontend/
├── powerbi/
│   ├── SupplyFlow.Report/
│   ├── SupplyFlow.SemanticModel/
│   └── SupplyFlow.pbip
├── .gitignore
└── README.md
```

## Como executar

Consulte o [guia de instalação e reprodução](docs/instalacao.md).

## 📚 Documentação técnica

- [Arquitetura](docs/arquitetura.md)
- [Modelagem de dados](docs/modelagem.md)
- [Dicionário de dados](docs/dicionario_dados.md)
- [Regras de negócio](docs/regras_negocio.md)
- [Views e indicadores](docs/views_kpis.md)
- [Desempenho](docs/desempenho.md)
- [Backup e restauração](docs/backup_restore.md)
- [Validação](docs/validacao.md)

## 🚀 Evoluções futuras

- Desenvolvimento de API com Node.js.
- Interface web com React e TypeScript.
- Automação de análises com Python e Pandas.
- Integração com Microsoft Excel.
- Implementação de alertas automatizados.
- Publicação da aplicação web na Vercel.

## 📌 Status do projeto

### Etapas concluídas

- [x] Planejamento e estruturação.
- [x] Modelagem do banco de dados.
- [x] Geração de dados simulados.
- [x] Consultas e análises SQL.
- [x] Views e indicadores gerenciais.
- [x] Testes de integridade.
- [x] Backup e restauração.
- [x] Integração com Power BI.
- [x] Modelagem dimensional.
- [x] Desenvolvimento de medidas DAX.
- [x] Dashboard com seis páginas.
- [x] Menu lateral interativo.
- [x] Validação dos indicadores.
- [x] Exportação das evidências.

### Próximas etapas

- [ ] Revisão final da documentação.
- [ ] Publicação no GitHub.
- [ ] Desenvolvimento do backend.
- [ ] Desenvolvimento do frontend.

---

Projeto desenvolvido para portfólio profissional, com foco em SQL, análise de dados, Business Intelligence e gestão operacional.
