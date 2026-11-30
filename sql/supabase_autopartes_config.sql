-- Toggle de la card "Autopartes" del home (inscripciones-config.html).
-- Requiere: supabase_configuracion.sql (tabla configuracion + RLS).
-- Arranca en 'false': el home muestra la card como "Próximamente".
-- La app solo hace UPDATE sobre configuracion, así que la fila tiene que existir.
INSERT INTO configuracion (clave, valor)
VALUES ('inscripciones_autopartes', 'false')
ON CONFLICT (clave) DO NOTHING;
