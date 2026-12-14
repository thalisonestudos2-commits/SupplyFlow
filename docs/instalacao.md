# Instalação e reprodução — SupplyFlow

## Requisitos
PostgreSQL 18, pgAdmin 4 e Power BI Desktop (Windows).

## Banco de dados
Crie um banco vazio chamado `supplyflow` (ou `supplyflow_revisao` para testes sem alterar o original). No Query Tool do pgAdmin, conectado ao banco novo, execute cada arquivo completo, uma única vez, nesta ordem:

1. `database/01_schema.sql`
2. `database/02_seed.sql`
3. `database/03_seed_operacional.sql`
4. `database/04_views.sql`
5. `database/05_automacao.sql`
6. `database/06_verificacao.sql` (somente leitura)

Não execute os seeds no banco existente: podem ocorrer duplicações ou erros de unicidade. Se houver erro, interrompa a sequência. Os dados são fictícios e aleatórios; datas e indicadores podem diferir das evidências. A função e o trigger foram reconstruídos conforme a documentação; atualizam apenas o timestamp, não automatizam saldos futuros.

## Power BI
Abra `powerbi/SupplyFlow.pbip` no Power BI Desktop. Em Transformar dados > Configurações da fonte de dados, confira o servidor `localhost:5432` e o banco `supplyflow`. Se utilizar outro banco, ajuste a fonte das consultas PostgreSQL conforme necessário. Informe suas credenciais localmente e atualize os dados. Não publique credenciais nem cache `.pbi`. O relatório e o modelo devem permanecer juntos. Os arquivos em `analytics` são consultas de referência; o modelo possui suas próprias consultas Power Query.

## Validação
Confira as contagens de objetos e registros e execute as consultas analíticas. Os números das imagens são da base original, não metas obrigatórias para uma nova geração. A revisão dos novos scripts foi estática; a execução deve ser confirmada no PostgreSQL.
