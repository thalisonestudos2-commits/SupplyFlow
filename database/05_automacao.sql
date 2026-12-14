-- Complemento para banco novo. Os 20 índices já são previstos pelo schema (15 de restrições e 5 explícitos).
BEGIN;
SET LOCAL search_path TO public;
CREATE OR REPLACE FUNCTION public.fn_atualizar_timestamp()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    NEW.atualizado_em := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS trg_estoques_atualizado_em ON public.estoques;
CREATE TRIGGER trg_estoques_atualizado_em BEFORE UPDATE ON public.estoques
FOR EACH ROW EXECUTE FUNCTION public.fn_atualizar_timestamp();
COMMIT;
