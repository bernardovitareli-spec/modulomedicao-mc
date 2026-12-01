CREATE OR REPLACE FUNCTION public._sincronizar_resumo_medicao()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  SELECT COALESCE(sum(horas_informadas),0), COALESCE(sum(horas_liquidas),0),
         COALESCE(sum(horas_a_pagar),0), COALESCE(sum(valor_bruto),0),
         COALESCE(sum(valor_complementares),0), COALESCE(sum(valor_descontos),0),
         COALESCE(sum(valor_glosas),0), COALESCE(sum(valor_aditivos),0), COALESCE(sum(valor_final),0)
    INTO NEW.total_horas_informadas, NEW.total_horas_liquidas, NEW.total_horas_pagar,
         NEW.valor_bruto, NEW.valor_complementares, NEW.valor_descontos,
         NEW.valor_glosas, NEW.valor_aditivos, NEW.valor_final
    FROM public.medicao_itens WHERE medicao_id = NEW.id;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public._sincronizar_resumo_medicao() FROM PUBLIC, anon, authenticated;
CREATE TRIGGER trg_sincronizar_resumo_medicao
BEFORE UPDATE ON public.medicoes
FOR EACH ROW EXECUTE FUNCTION public._sincronizar_resumo_medicao();

CREATE OR REPLACE FUNCTION public._sincronizar_totais_apos_item()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE _id uuid;
BEGIN
  IF TG_OP = 'DELETE' THEN _id := OLD.medicao_id; ELSE _id := NEW.medicao_id; END IF;
  PERFORM id FROM public.medicoes WHERE id = _id FOR UPDATE;
  PERFORM public._recalc_medicao_totais(_id);
  IF TG_OP = 'UPDATE' AND OLD.medicao_id IS DISTINCT FROM NEW.medicao_id THEN
    PERFORM id FROM public.medicoes WHERE id = OLD.medicao_id FOR UPDATE;
    PERFORM public._recalc_medicao_totais(OLD.medicao_id);
  END IF;
  RETURN NULL;
END;
$$;
REVOKE ALL ON FUNCTION public._sincronizar_totais_apos_item() FROM PUBLIC, anon, authenticated;
CREATE TRIGGER trg_sincronizar_totais_apos_item
AFTER INSERT OR UPDATE OR DELETE ON public.medicao_itens
FOR EACH ROW EXECUTE FUNCTION public._sincronizar_totais_apos_item();