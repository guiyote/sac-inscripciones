-- ============================================================
-- SAC Inscripciones - Copiloto: día viernes para fechas nocturnas
-- Ejecutar en Supabase SQL Editor
-- Prerequisito: supabase_copiloto_cupos.sql
--
-- Cada fecha tiene dos días. Diurnas: sábado y domingo. Nocturnas
-- (vie-sáb): viernes y sábado. Una fecha es nocturna si su
-- fecha_carrera (el último día) cae sábado.
--
-- Los cupos siguen siendo dos, por posición del día, sin importar
-- si la fecha es nocturna o diurna:
--   1º día -> configuracion 'cupos_copiloto_sabado'
--   2º día -> configuracion 'cupos_copiloto_domingo'
-- ============================================================

ALTER TABLE public.inscripciones_copiloto
  DROP CONSTRAINT IF EXISTS inscripciones_copiloto_dia_check;

ALTER TABLE public.inscripciones_copiloto
  ADD CONSTRAINT inscripciones_copiloto_dia_check
  CHECK (dia IN ('viernes', 'sabado', 'domingo'));

CREATE OR REPLACE FUNCTION public.check_cupo_copiloto()
RETURNS TRIGGER AS $$
DECLARE
  nocturna BOOLEAN;
  clave_cupo TEXT;
  cupo_max INTEGER;
  ocupados INTEGER;
BEGIN
  IF NEW.dia IS NULL OR NEW.baja THEN
    RETURN NEW;
  END IF;

  -- Solo recalcular cupo si cambia el día, la fecha o se reactiva (alta);
  -- así no bloquea ediciones de pago sobre una inscripción ya válida.
  IF TG_OP = 'UPDATE'
     AND NEW.dia IS NOT DISTINCT FROM OLD.dia
     AND NEW.fecha_carrera IS NOT DISTINCT FROM OLD.fecha_carrera
     AND NEW.baja IS NOT DISTINCT FROM OLD.baja THEN
    RETURN NEW;
  END IF;

  nocturna := EXTRACT(DOW FROM NEW.fecha_carrera) = 6;

  IF nocturna AND NEW.dia = 'domingo' OR NOT nocturna AND NEW.dia = 'viernes' THEN
    RAISE EXCEPTION 'Día % no corresponde a esta fecha', NEW.dia;
  END IF;

  -- 1º día (viernes en nocturna / sábado en diurna) o 2º día
  clave_cupo := CASE
    WHEN (nocturna AND NEW.dia = 'viernes') OR (NOT nocturna AND NEW.dia = 'sabado')
      THEN 'cupos_copiloto_sabado'
    ELSE 'cupos_copiloto_domingo'
  END;

  SELECT valor::INTEGER INTO cupo_max
    FROM configuracion WHERE clave = clave_cupo;

  SELECT COUNT(*) INTO ocupados
    FROM public.inscripciones_copiloto
    WHERE fecha_carrera = NEW.fecha_carrera
      AND dia = NEW.dia
      AND baja = FALSE
      AND id IS DISTINCT FROM NEW.id;

  IF ocupados >= COALESCE(cupo_max, 0) THEN
    RAISE EXCEPTION 'Cupo lleno para el día %', NEW.dia;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
