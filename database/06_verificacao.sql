-- Consultas somente leitura
SELECT count(*) AS tabelas FROM information_schema.tables WHERE table_schema='public' AND table_type='BASE TABLE';
SELECT count(*) AS views FROM information_schema.views WHERE table_schema='public';
SELECT count(*) AS indices FROM pg_indexes WHERE schemaname='public';
SELECT count(*) AS triggers FROM information_schema.triggers WHERE trigger_schema='public';
SELECT count(*) AS funcoes FROM information_schema.routines WHERE routine_schema='public' AND routine_type='FUNCTION';
SELECT * FROM public.vw_kpis_gerenciais;
