# Guía: montar Santa Teresita desde cero (despliegue en limpio)

**Para quién:** un integrante que **no** escribió el código. La idea es comprobar que cualquiera puede levantar el sistema
siguiendo solo la documentación. **No pidas ayuda al resto del equipo**; si te trabas, anótalo (eso también es evidencia).

**Qué vas a necesitar:** un computador con Node.js 20+ y Git, una cuenta en <https://supabase.com> (gratis) y un celular Android
con la app instalada **o** Expo Go.

**Mientras avanzas, anota en la tabla del final:** la hora en que empiezas y terminas cada paso, si funcionó a la primera
y cualquier problema o duda.

---

## Paso 1 — Crear un proyecto vacío en Supabase
1. Entra a supabase.com → **New project**. Nombre sugerido: `stateresita-prueba-limpia`. Anota la **región** y el **plan**.
2. Guarda la **contraseña de la base** que te pide (la necesitas en el paso 2).
3. Cuando termine de crearse, en **Project Settings → API** copia la **Project URL** y la **clave pública** (`anon` / `publishable`).

## Paso 2 — Crear la base (todas las migraciones, en orden)
1. Descarga el código:
```bash
git clone https://github.com/ffwrmz/StaTeresita.git
cd StaTeresita/StaTeresita
git checkout v1.0.0-rc4      # versión con las migraciones y permisos corregidos
```
2. En Supabase, **SQL Editor**: abre cada archivo de `supabase/migrations/` **en orden de nombre**
   (el primero es `20261109000000_esquema_base.sql` y los dos últimos son los de **permisos**:
   `20261213000000_permisos_api.sql` y `20261213010000_permisos_servicio.sql`), pega su contenido y aprieta **Run**. Son 38 archivos.
   Si Supabase muestra un aviso de "destructive" o de RLS, aprieta **Run** igual (o "Run without RLS").

> No uses `npx supabase link` / `db push`: el repositorio no tiene `supabase/config.toml` y el comando falla
> (se probó en el despliegue en limpio del 13-12-2026).

📸 Captura: `despliegue_migraciones.png` (el final sin errores).

## Paso 3 — Comprobar con las pruebas automáticas
En **SQL Editor**, primero crea dos usuarios de prueba (necesarios para las pruebas):
1. **Authentication → Users → Add user**: `gerente@prueba.cl` y `casero@prueba.cl` (con cualquier contraseña de 6+ caracteres; marca "Auto confirm").
2. En **SQL Editor**:
```sql
insert into perfiles (id, nombre, rol, rut)
select id, 'Gerente Prueba', 'dueno', '11111111-1' from auth.users where email = 'gerente@prueba.cl';
insert into perfiles (id, nombre, rol, rut)
select id, 'Casero Prueba', 'vendedor', '22222222-2' from auth.users where email = 'casero@prueba.cl';
```
3. Corre:
```sql
select resultado, count(*) from pruebas.todas() group by 1;
```
Debe dar **PASA 68**. Si hay FALLA, corre `select * from pruebas.todas() where resultado = 'FALLA';` y anótalo.

📸 Captura: `despliegue_68_pasa.png`.

## Paso 4 — Funciones del servidor (Edge Functions)
⚠️ **El nombre que escribes al crear la función es su dirección (slug) y no se puede cambiar después.** La app las llama
exactamente como `login-rut` y `gestionar-trabajador`. Si la creas con otro nombre (o el que Supabase propone al azar,
como "smart-function") y luego le cambias solo el nombre visible, la app **no la encuentra**: hay que borrarla y crearla de nuevo.

En **Edge Functions → Deploy a new function → Via Editor**:
1. En el **primer campo (Function name)** escribe exactamente `login-rut`. Pega el contenido de `supabase/functions/login-rut/index.ts` → **Deploy**.
   Después, en su configuración, **desactiva "Verify JWT"**.
2. Igual con el nombre exacto `gestionar-trabajador` y el contenido de `supabase/functions/gestionar-trabajador/index.ts` → **Deploy** (deja "Verify JWT" activado).
3. **Verifica** en la lista que las URL terminen en `/functions/v1/login-rut` y `/functions/v1/gestionar-trabajador`. Borra cualquier otra función de prueba.

📸 Captura: `despliegue_functions.png` (las dos funciones con sus URL completas).

## Paso 5 — Conectar la app y entrar con RUT
1. En la carpeta del proyecto:
```bash
npm install
cp .env.example .env
```
2. Abre `.env` y pon la **Project URL** y la **clave pública** de tu proyecto. La forma más fácil de obtenerlas:
   botón **Connect** (arriba en Supabase) → pestaña **Mobile Frameworks** → framework **Expo Router** → copia los valores
   de `EXPO_PUBLIC_SUPABASE_URL` y de la clave (`…_ANON_KEY` o `…_PUBLISHABLE_KEY`) a `EXPO_PUBLIC_SUPABASE_URL` y
   `EXPO_PUBLIC_SUPABASE_KEY` del `.env`. **No** edites `src/lib/supabase.ts`: lee estos valores del `.env`.
3. Ejecuta `npx expo start -c` y escanea el QR con **Expo Go** (la `-c` limpia la caché para que tome el `.env` nuevo).
   - Si dice "RUT o contraseña incorrectos" con la contraseña correcta: falta correr la migración de permisos
     `20261213010000_permisos_servicio.sql` (la función de login no puede leer los perfiles). Mira el motivo en
     *Edge Functions → login-rut → Logs* (líneas que empiezan con `[login-rut]`).
4. Entra con el RUT `11111111-1` y la contraseña que le pusiste a `gerente@prueba.cl`.

📸 Captura: `despliegue_login.png` (el inicio de la app con "Hola, Gerente Prueba").

---

## Registro (llénalo y devuélveselo a Fer)

| Dato | Valor |
|---|---|
| Nombre | |
| Fecha | |
| Proyecto Supabase (nombre, región, plan) | |

| # | Paso | Hora inicio | Hora fin | ¿Funcionó a la primera? | Problema / duda y cómo lo resolviste |
|---|---|---|---|---|---|
| 1 | Crear proyecto | | | | |
| 2 | Migraciones (opción A o B: ___) | | | | |
| 3 | Pruebas → PASA 68 | | | | |
| 4 | Edge Functions | | | | |
| 5 | App + entrar con RUT | | | | |

- ¿Tuviste que preguntarle algo al equipo? ___
- ¿Algo de la guía estaba mal o poco claro? ___

Envía a Fer esta tabla y las 4 capturas. Cuando termines, puedes borrar el proyecto de prueba en Supabase.
