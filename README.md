# SAC Inscripciones

Sitio de inscripciones y gestión del Campeonato 2027 del Salto Automóvil Club.

## Estructura de archivos

```
sac-inscripciones/
├── index.html                    ← Landing con las 3 categorías
├── karting.html                  ← Inscripción Karting (Copa Nuevo Uruguay)
├── turismo.html                  ← Inscripción Turismo TNS/TMZ
├── regularidad.html              ← Inscripción Regularidad
├── admin.html                    ← Panel de administración (requiere login)
├── stock.html                    ← Gestión de stock de repuestos (requiere login)
├── reset-password.html           ← Restablecer contraseña (link enviado por email)
├── logo.jpeg                     ← Logo SAC
└── sql/
    ├── supabase_setup.sql            ← Tablas base + RLS inicial
    ├── supabase_admin_policies.sql   ← Políticas de lectura para admin
    ├── supabase_pago_baja.sql        ← Columnas de pago y baja
    ├── supabase_cedula_celular.sql   ← Columnas cédula y celular
    ├── supabase_fix_rls.sql          ← Corrección políticas INSERT
    ├── supabase_stock.sql            ← Tablas de stock de repuestos
    └── supabase_limpiar_datos.sql    ← Limpieza de datos de prueba
```

## Stack

- **Frontend**: HTML/CSS/JS estático
- **Base de datos**: Supabase (PostgreSQL)
- **Hosting**: GitHub Pages
- **Autenticación admin**: Supabase Auth

## Setup inicial

### 1. Supabase — ejecutar SQL en orden

Ir a **SQL Editor** en el dashboard de Supabase y ejecutar los archivos en este orden:

1. `supabase_setup.sql` — crea las 3 tablas de inscripciones y políticas RLS
2. `supabase_admin_policies.sql` — permisos de lectura para el admin autenticado
3. `supabase_pago_baja.sql` — columnas de pago y baja en las 3 tablas
4. `supabase_cedula_celular.sql` — columnas cédula y celular
5. `supabase_fix_rls.sql` — corrección de políticas INSERT para la publishable key
6. `supabase_stock.sql` — tablas de stock + carga inicial de los 4 artículos

### 2. Usuario admin

En Supabase → **Authentication → Users → Add user → Create new user**. Ese mismo usuario sirve para el admin y el stock.

### 3. Emails de Auth (reset de contraseña) — SMTP con Mailgun

Por defecto Supabase envía los emails de Auth (reset de contraseña, invitaciones) con su propio servicio, que tiene límites muy bajos y no es confiable para producción. Para que salgan desde `sac.uy` vía Mailgun:

1. Supabase Dashboard → **Project Settings → Authentication → SMTP Settings** → activar "Enable Custom SMTP".
2. Completar con los datos de Mailgun para el dominio `sac.uy`:
   - **Host**: `smtp.mailgun.org`
   - **Port**: `587`
   - **Username**: el usuario SMTP de Mailgun (ej. `postmaster@sac.uy` o el que figure en Mailgun → Sending → Domain settings → SMTP credentials)
   - **Password**: la contraseña SMTP de ese usuario
   - **Sender email**: una dirección del dominio `sac.uy` (ej. `no-reply@sac.uy`)
   - **Sender name**: `SAC`
3. Supabase Dashboard → **Authentication → URL Configuration**:
   - **Site URL**: `https://sac.uy`
   - **Redirect URLs**: agregar `https://sac.uy/reset-password.html`
4. (Opcional) **Authentication → Emails → Reset Password** para personalizar el template del mail en español.

Sin este paso, el flujo de "¿Olvidaste tu contraseña?" funciona igual pero los mails salen del servicio default de Supabase (poco confiable / puede ir a spam).

### 4. GitHub Pages

```bash
git init
git add .
git commit -m "SAC inscripciones v1"
git branch -M main
git remote add origin https://github.com/guiyote/sac-inscripciones.git
git push -u origin main
```

En el repo → **Settings → Pages → Deploy from branch → main / root → Save**.

El sitio queda en: `https://guiyote.github.io/sac-inscripciones`

## Credenciales Supabase

- **Project URL**: `https://qpveivsqkudlqjbxcxzh.supabase.co`
- **Publishable key**: incluida en todos los archivos HTML

## Formularios de inscripción

### Campos comunes a los 3 formularios
- Fecha de carrera (selector con las 7 fechas del campeonato, preseleccionada según mes actual)
- Nombre y apellido (obligatorio)
- Cédula de identidad (obligatorio)
- Celular (opcional)

### Karting
- Departamento (combo con los 19 departamentos de Uruguay)
- Fecha de nacimiento
- Cilindrada motor (radio button — una sola opción): SHIFTER 4T 200CC standard / precintados · SHIFTER 4T libre · Escuelita Kart (menores)
- Número de kart

### Turismo TNS/TMZ
- Fecha de nacimiento
- Categoría: TNS (Turismo N SAC) / TMZ (Turismo Multimarca SAC)
- Número de auto
- Marca y modelo
- Nombre del concurrente
- Nombre del equipo
- Cantidad de gomas, pastillas de freno, discos de freno

### Regularidad
- Piloto: nombre, fecha de nacimiento
- Navegante: nombre, fecha de nacimiento
- Vehículo: marca, modelo, año, número de auto (opcional)

### Validaciones
- No se permiten inscripciones duplicadas: mismo nombre + número de kart/auto para la misma fecha y categoría (insensible a mayúsculas)
- Solo se muestra la fecha del mes corriente habilitada (JS dinámico)

## Panel de administración — admin.html

Acceso: `https://guiyote.github.io/sac-inscripciones/admin.html`

Login con usuario Supabase Auth. La sesión se comparte con stock.html.

### Funcionalidades
- Ver inscripciones de las 3 categorías
- Filtrar por fecha de carrera, categoría, estado de pago y bajas
- Registrar pago por piloto: monto (UYU), fecha, medio (efectivo / transferencia)
- Registrar baja con motivo
- Dar de alta a un piloto dado de baja
- Resumen con totales por categoría y recaudado en UYU
- Tabla de inscripciones por fecha con desglose TNS/TMZ, pagados y recaudado
- Link directo al módulo de stock

## Módulo de stock — stock.html

Acceso: desde el link "Stock" en el header del admin.

Solo para repuestos TNS/TMZ. Artículos fijos con precio en dólares:

| Artículo | Precio |
|---|---|
| Pastillas | U$S 120 |
| Cubiertas | U$S 60 |
| Discos de freno | U$S 70 |
| Difusores (TNS) | U$S 120 |

### Funcionalidades
- Cards de stock actual por artículo (verde / amarillo si queda poco / rojo si no hay)
- Entrada de mercadería: cantidad, proveedor opcional, notas
- Salida: cantidad, piloto, pago (con monto automático según precio × cantidad, medio, fecha)
- Botón de pago en historial para salidas pendientes de cobro
- Historial de movimientos con filtros por artículo, tipo y estado de pago

## Fechas del campeonato 2027 (tentativo)

| # | Fechas | |
|---|---|---|
| 1º | 17 / 18 Abril | sáb-dom |
| 2º | 8 / 9 Mayo | sáb-dom |
| 3º | 19 / 20 Junio | sáb-dom |
| 4º | 21 / 22 Agosto | sáb-dom |
| 5º | 18 / 19 Setiembre | sáb-dom |
| 6º | 15 / 16 Octubre | vie-sáb, nocturna |
| 7º | 12 / 13 Noviembre | vie-sáb, nocturna |

## Desarrollo local

**Opción 1 — VS Code + Live Server:**
Instalar extensión Live Server → click derecho en `index.html` → Open with Live Server → `http://127.0.0.1:5500`

**Opción 2 — Python:**
```bash
cd sac-inscripciones
python3 -m http.server 8080
```
Abrir `http://localhost:8080`

Los formularios conectan a Supabase real en ambos casos — no hay entorno local separado.

## Ver y exportar inscripciones

Supabase → **Table Editor** → seleccionar tabla → botón **Export** para descargar CSV.
