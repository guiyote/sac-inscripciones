-- ============================================================
-- SAC Inscripciones - Precios 2027: descuento para socios
-- Ejecutar en Supabase SQL Editor (después de supabase_recargo_tardio.sql)
-- ============================================================
-- El inscripto declara si es socio del SAC; el admin lo verifica
-- (y puede corregirlo desde "Modificar") antes de cobrar.
-- Aplica a karting (todas menos niños), turismo y regularidad.

ALTER TABLE inscripciones_karting
  ADD COLUMN IF NOT EXISTS es_socio BOOLEAN DEFAULT FALSE;

ALTER TABLE inscripciones_turismo
  ADD COLUMN IF NOT EXISTS es_socio BOOLEAN DEFAULT FALSE;

ALTER TABLE inscripciones_regularidad
  ADD COLUMN IF NOT EXISTS es_socio BOOLEAN DEFAULT FALSE;
