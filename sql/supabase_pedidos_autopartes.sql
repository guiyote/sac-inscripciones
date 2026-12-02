-- ============================================================
-- SAC Inscripciones - Pedidos de autopartes (autopartes.html)
-- Ejecutar en Supabase SQL Editor
-- Requiere: supabase_roles.sql (get_my_role) y supabase_autopartes_config.sql
-- ============================================================
-- Reemplaza la sección "Logística — materiales a necesitar" de la
-- inscripción de turismo. Un piloto puede hacer todos los pedidos que
-- quiera; fecha_carrera es NULL cuando el pedido es "sin fecha"
-- (para armar o reparar el auto). Categoría siempre TNS.

CREATE TABLE IF NOT EXISTS public.pedidos_autopartes (
  id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
  fecha_carrera      DATE,
  nombre             TEXT NOT NULL,
  cedula             TEXT NOT NULL,
  celular            TEXT,
  departamento       TEXT,
  cantidad_gomas     INTEGER CHECK (cantidad_gomas     BETWEEN 0 AND 25),
  cantidad_pastillas INTEGER CHECK (cantidad_pastillas BETWEEN 0 AND 25),
  cantidad_discos    INTEGER CHECK (cantidad_discos    BETWEEN 0 AND 25),
  cantidad_difusores INTEGER CHECK (cantidad_difusores BETWEEN 0 AND 25),
  baja               BOOLEAN NOT NULL DEFAULT FALSE
);

ALTER TABLE public.pedidos_autopartes ENABLE ROW LEVEL SECURITY;

-- Público: solo puede crear pedidos
DROP POLICY IF EXISTS "anon insert pedidos_autopartes" ON public.pedidos_autopartes;
CREATE POLICY "anon insert pedidos_autopartes" ON public.pedidos_autopartes
  FOR INSERT TO anon, authenticated WITH CHECK (true);

-- Logueados: leen todo
DROP POLICY IF EXISTS "auth select pedidos_autopartes" ON public.pedidos_autopartes;
CREATE POLICY "auth select pedidos_autopartes" ON public.pedidos_autopartes
  FOR SELECT TO authenticated USING (true);

-- Solo admin modifica / borra
DROP POLICY IF EXISTS "admin update pedidos_autopartes" ON public.pedidos_autopartes;
CREATE POLICY "admin update pedidos_autopartes" ON public.pedidos_autopartes
  FOR UPDATE TO authenticated USING (get_my_role() = 'admin') WITH CHECK (get_my_role() = 'admin');

DROP POLICY IF EXISTS "admin delete pedidos_autopartes" ON public.pedidos_autopartes;
CREATE POLICY "admin delete pedidos_autopartes" ON public.pedidos_autopartes
  FOR DELETE TO authenticated USING (get_my_role() = 'admin');

-- GRANTs explícitos (obligatorios para tablas nuevas en Supabase)
GRANT INSERT ON public.pedidos_autopartes TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.pedidos_autopartes TO authenticated;
GRANT ALL ON public.pedidos_autopartes TO service_role;
