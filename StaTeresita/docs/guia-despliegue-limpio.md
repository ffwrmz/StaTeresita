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
Opción A (recomendada, con terminal):
```bash
git clone https://github.com/ffwrmz/StaTeresita.git
cd StaTeresita/StaTeresita
git checkout v1.0.0-rc3      # versión con las migraciones corregidas
npx supabase login
npx supabase link --project-ref TU_REF      # TU_REF está en la URL del proyecto: https://TU_REF.supabase.co
npx supabase db push                        # corre supabase/migrations/ en orden; pide la contraseña del paso 1
```
Si la opción A da algún error (por ejemplo, que falta `config.toml`), anótalo y usa la opción B.

Opción B (sin terminal): en **SQL Editor**, abre cada archivo de `supabase/migrations/` **en orden de nombre**
(el primero es `20261109000000_esquema_base.sql`), pega su contenido y aprieta **Run**. Son 37 archivos.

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
En **Edge Functions → Deploy a new function → Via Editor**:
1. Nombre `login-rut`: pega el contenido de `supabase/functions/login-rut/index.ts` → **Deploy**. Después, en su configuración, **desactiva "Verify JWT"**.
2. Nombre `gestionar-trabajador`: pega `supabase/functions/gestionar-trabajador/index.ts` → **Deploy** (deja "Verify JWT" activado).

📸 Captura: `despliegue_functions.png` (las dos funciones activas).

## Paso 5 — Conectar la app y entrar con RUT
1. En la carpeta del proyecto:
```bash
npm install
cp .env.example .env
```
2. Abre `.env` y pon la **Project URL** y la **clave pública** del paso 1.
3. Ejecuta `npx expo start` y escanea el QR con **Expo Go**.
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
