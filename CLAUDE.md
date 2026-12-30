# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development

No build step. All files are static HTML/CSS/JS served directly.

**Run locally:**
```bash
python3 -m http.server 8080
# then open http://localhost:8080
```

All forms connect to the real Supabase project — there is no local/mock database.

**Deploy:** Push to `main` → GitHub Pages auto-deploys to `https://guiyote.github.io/sac-inscripciones`.

## Architecture

Pure static frontend — no framework, no bundler, no npm. Each page is a self-contained HTML file with inline `<style>` and `<script>` tags. There is no shared JS module; Supabase client code and business logic are duplicated across files.

**Supabase integration pattern** (same in every file):
```js
const SUPABASE_URL = 'https://qpveivsqkudlqjbxcxzh.supabase.co';
const SUPABASE_KEY = '<publishable-anon-key>';
const supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY);
```
The Supabase JS client is loaded from CDN via `<script>` tag.

**Auth pattern** (admin.html and stock.html): Pages show a login screen by default. On `supabase.auth.signInWithPassword()` success, the `#loginScreen` div is hidden and `#adminPanel` / `#stockPanel` is shown. Session is shared between admin.html and stock.html via Supabase's built-in session persistence (localStorage).

**Role system**: `user_roles` table maps `user_id → role ('admin' | 'viewer')`. The `get_my_role()` SQL function (SECURITY DEFINER) returns the role and is referenced in RLS policies. Viewers can read but cannot write to stock or update inscriptions. Users without a row in `user_roles` default to `'admin'` (see the COALESCE in the function).

## Database schema (Supabase / PostgreSQL)

Inscription tables (public INSERT via anon key, SELECT only for authenticated):
- `inscripciones_karting` — fecha_carrera, nombre, cedula, celular, departamento, fecha_nacimiento, cilindrada (2027: `SHIFTER 4T 200CC standard / precintados`, `SHIFTER 4T libre`, `Escuelita Kart (menores)`; los valores 2026 — `SHIFTER 200cc standard`, `2 Tiempos 125cc`, `Estacionarios, Shifter 200 preparados`, `Niños (hasta 14 años)`, `LIBRE (...)` — quedan solo en datos históricos, sin migrar), numero_kart, con_recargo, es_socio, transponder, pago_confirmado, pago_monto, pago_fecha, pago_medio, baja, baja_motivo. Solo para SHIFTER 4T 200CC standard (2026: SHIFTER 200cc standard): motor_precintado, numero_motor, precinto_tapa_valvula, precinto_tapa_cilindro, precinto_tapa_encendido, precinto_carburador
- `inscripciones_turismo` — same base columns + categoria (TNS; TMZ ya no corre desde 2027, queda solo en datos históricos), numero_auto, marca_modelo, nombre_concurrente, nombre_equipo, cantidad_gomas, cantidad_pastillas, cantidad_discos
- `inscripciones_regularidad` — nombre_piloto, fecha_nacimiento_piloto, nombre_navegante, fecha_nacimiento_navegante, marca, modelo, anio, numero_auto, con_recargo, es_socio

- `pedidos_autopartes` — pedidos de materiales desde `autopartes.html` (categoría siempre TNS): fecha_carrera (NULL = "sin fecha", para armar/reparar el auto), nombre, cedula, celular (obligatorio en el formulario), departamento, cantidad_gomas, cantidad_pastillas, cantidad_discos, cantidad_difusores, baja. Un piloto puede hacer varios pedidos; stock.html ("Pedidos de autopartes") los agrupa por piloto + fecha y cruza con las salidas de stock. Las columnas `cantidad_*` de `inscripciones_turismo` quedan solo como historial 2026. La página y la card del home se habilitan con `configuracion.inscripciones_autopartes`.

Stock tables (authenticated only):
- `stock_articulos` — fixed 4 items (Pastillas $120, Cubiertas $60, Discos $70, Difusores TNS $120), `stock_actual` is a legacy aggregate; real stock is in `stock_por_ubicacion`
- `stock_ubicaciones` — 3 warehouses: Todo Truck, André Lafon, El Revoltijo
- `stock_por_ubicacion` — `(articulo_id, ubicacion_id)` unique pair with `stock_actual`; this is the source of truth for current stock
- `stock_movimientos` — every entry/exit event; columns: tipo ('entrada'|'salida'), cantidad, piloto, pago_confirmado, pago_monto, pago_medio, pago_fecha, proveedor, notas, ubicacion_id, fecha_carrera

Auth:
- `user_roles` — `(user_id PK, role CHECK ('admin'|'viewer'))`

## SQL migrations

The `sql/` directory contains ordered migration scripts. When adding schema changes, create a new numbered file following the existing naming pattern and document which files must be run before it. The README lists the correct execution order for initial setup.

## Design system

Dark theme with CSS custom properties defined in `:root` on each page:
- `--rojo: #CC0000` — primary accent (borders, buttons, badges)
- `--gris: #1a1a1a` — page background
- `--gris-medio: #2d2d2d` — card/panel background
- Fonts: `Barlow Condensed` (headings, labels, uppercase UI) and `Barlow` (body), loaded from Google Fonts

## Championship dates

**2027 (tentativo, 7 fechas):** 17-18 Abr · 8-9 May · 19-20 Jun · 21-22 Ago · 18-19 Set · 15-16 Oct (nocturna, vie-sáb) · 12-13 Nov (nocturna, vie-sáb). Valor ISO en DB = último día de la fecha (`2027-04-18`, `2027-05-09`, `2027-06-20`, `2027-08-22`, `2027-09-19`, `2027-10-16`, `2027-11-13`). Las nocturnas vencen el miércoles previo (`LIMITE_ESPECIAL` en karting/turismo/regularidad y `limite` en el calendario del home); el resto, el jueves previo.

Los formularios públicos (karting, turismo, regularidad, copiloto, trackday, autopartes) solo ofrecen 2027; cada fecha se habilita 30 días antes. `admin.html` y `stock.html` ofrecen 2027 y 2026 (histórico) en filtros y selects; las etiquetas 2026 llevan el año.

Copiloto: cada fecha tiene dos días; si `fecha_carrera` cae sábado es nocturna (viernes y sábado), si cae domingo es diurna (sábado y domingo). Se detecta solo, en copiloto.html y en el trigger. Los cupos son por posición del día, iguales para nocturnas y diurnas: 1º día = `cupos_copiloto_sabado`, 2º día = `cupos_copiloto_domingo` (en inscripciones-config.html: "Cupos 1º día / 2º día"). El valor `viernes` requiere `sql/supabase_copiloto_viernes.sql` (después de `supabase_copiloto_cupos.sql`).

**2026 (histórico):** 25-26 Apr · 13-14 Jun · 8-9 Aug · 19-20 Sep · 24-25 Oct · 27-28 Nov (nocturna; DB value `2026-11-21`, rescheduled from 20-21 Nov).

## Precios 2027

Por fecha, no socio / socio: TNS $12.000 / $10.000 · Karting $6.000 / $5.000 · Escuelita Kart (menores) $1.000 fijo · Regularidad $3.000 / $2.000 · Trackday $4.000. Recargo tardío +$500 (después del jueves previo), salvo Escuelita Kart. El inscripto declara `es_socio` en el formulario (karting, turismo, regularidad; migración `sql/supabase_es_socio.sql`) y el admin lo verifica/corrige en "Modificar". Las tarifas viven en `montoEsperado()` de `admin.html`; inscripciones con `fecha_carrera` < 2027 siguen con tarifas 2026. Escuelita Kart no valida la edad por ahora (pendiente de definir).

## Duplicate prevention

Each inscription form checks for duplicates before INSERT by querying for matching `nombre` + `numero_kart`/`numero_auto` + `fecha_carrera` (case-insensitive via `.ilike()`).

## Resultados del campeonato

`resultados.html` muestra el Campeonato TNS y los resultados de cada fecha a partir de JSON estáticos en `resultados/<año>/` (sin Supabase). La temporada en curso es la primera de `ANIOS` en resultados.html (y `TEMPORADA` en index.html); `resultados.html?anio=2026` muestra una histórica. Mientras la temporada en curso no tenga fechas (`index.json` con `fechas: []`), el home muestra en la tarjeta de Resultados el campeonato final del año anterior, sin banner. Para publicar una fecha nueva: crear `fecha-N.json` a partir del PDF oficial (mismo formato que las anteriores) y agregar `N` en `index.json`. El home toma de ahí el podio (top 3) del campeonato. Totales, posiciones y lastre se copian del PDF, no se calculan. Los PDFs fuente van en `pdfs/` (ignorado por git). La última fecha de la temporada lleva `"final": true`: resultados.html oculta el lastre y muestra el campeón, y el home muestra el banner de fin de temporada (`#temporadaFin`, con el nombre completo del campo `campeon`) y el sello "Campeonato finalizado" sobre el calendario. Los pilotos pueden tener `evento` (puntos por presencia en la coronación) y puntajes con decimales.

## Reglamentos

Los reglamentos TNS (General y Mecánico) están en `reglamentos/2026/` (sí versionados) y se linkean discretamente debajo de la tarjeta de Resultados en `index.html`. En la misma línea, como botones discretos, está también la **Guía de banderas** (`reglamentos/2026/guia-banderas.pdf`), que aplica a todo turismo (TNS y TMZ). Para actualizarlos, reemplazar el PDF manteniendo el nombre de archivo.
