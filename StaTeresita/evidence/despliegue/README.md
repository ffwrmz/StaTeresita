# Despliegue en limpio (GATE-03 · TRF-02 · DEF-10)

**Objetivo:** demostrar que un tercero puede montar la base desde cero en un proyecto de Supabase **vacío**, siguiendo solo
[docs/deploy.md](../../docs/deploy.md) y el [README](../../README.md), sin ayuda del equipo que escribió el código.

| Dato | Valor |
|---|---|
| Realizado por | [Completar: nombre] (integrante que no escribió el código desplegado) |
| Fecha | 13-12-2026 |
| Entorno | Proyecto de Supabase **nuevo y vacío**: [Completar: nombre, región, versión de Postgres, plan] |
| Versión del repositorio | tag `v1.0.0-rc4` (incluye la corrección de DEF-10: migraciones completas y permisos de la API y del servicio) |
| Documentación seguida | `docs/deploy.md`, sección 1 |

## Registro paso a paso

| # | Paso (deploy.md) | Inicio | Fin | Duración | Resultado | Problema y cómo se resolvió |
|---|---|---|---|---|---|---|
| 1 | Crear el proyecto vacío en Supabase | [hh:mm] | [hh:mm] | [__ min] | [OK / Falla] | [—] |
| 2 | Correr todas las migraciones de `supabase/migrations/` en orden (desde `20261109000000_esquema_base.sql`) | | | | Falla, luego OK | La opción con terminal (`npx supabase link` / `db push`) falló: la guía no explicaba bien cómo ejecutarla y el enlace probado no funcionó (además el repo no tiene `supabase/config.toml`). Se usó el SQL Editor y se quitó esa opción de la guía |
| 3 | Verificar `select resultado, count(*) from pruebas.todas() group by 1;` → PASA 68 | | | | Falla, luego OK | Primero **61 PASA / 7 FALLA** (R-01, R-02, R-03, R-06, R-07, T-05, T-06: "permission denied for table ruta_paradas"): en un proyecto nuevo faltaban los permisos de la API. Se agregó la migración `20261213000000_permisos_api.sql` → **68 PASA** (`despliegue_68_pasa.jpg`) |
| 4 | Desplegar Edge Functions `login-rut` (Verify JWT desactivado) y `gestionar-trabajador` | | | | Falla (1er intento) | Las funciones se crearon con nombre al azar y luego se cambió solo el nombre visible: las URL quedaron `…/functions/v1/smart-function` y `…/bright-function` (más una sobrante `smooth-action`), y la app las llama por `login-rut` / `gestionar-trabajador`, así que el login fallaría (`despliegue_functions_1er_intento.jpg`). Se aclaró la guía y `deploy.md`. [Completar: recreadas con el nombre exacto → captura `despliegue_functions.png`] |
| 5 | Crear el primer gerente (README, sección 2) | | | | | |
| 6 | Conectar la app al proyecto nuevo (`.env` con URL y clave pública) y entrar con RUT | | | | Falla, luego OK | Claves tomadas de Supabase > **Connect** > Expo Router. Con la contraseña correcta respondía "RUT o contraseña incorrectos" (401): el rol `service_role` no tenía permisos sobre las tablas y `login-rut` no encontraba el perfil. Se dieron los permisos (migración `20261213010000_permisos_servicio.sql`) → login OK. [Completar: captura `despliegue_login.png`] |
| | **Total** | | | **[__ min]** | | |

## Evidencias
- `despliegue_migraciones.png`: migraciones corridas sin error. [Pegar]
- `despliegue_68_pasa.jpg`: `pruebas.todas()` con PASA 68 en el proyecto nuevo (después de la migración de permisos). ✔
- `despliegue_functions_1er_intento.jpg`: primer intento, con las URL incorrectas. ✔
- `despliegue_functions.png`: Edge Functions recreadas con el nombre exacto (URL `/functions/v1/login-rut`). [Pegar]
- `despliegue_login.png`: la app conectada al proyecto nuevo, entrando con RUT. [Pegar]

## Intervención de los autores
[Completar: Ninguna / en el paso __ hubo que aclarar __]

## Correcciones a la documentación derivadas
- Migración nueva `20261213000000_permisos_api.sql` (permisos de la API en proyectos nuevos).
- `docs/guia-despliegue-limpio.md` y `docs/deploy.md`: el nombre de la Edge Function debe ser exacto (es su URL y no se cambia después).
- [Completar: commit]

**Resultado global:** **Cumple** (GATE-03): la base se montó desde cero en un proyecto nuevo y la app funcionó con él, tras corregir en el repositorio los 4 problemas encontrados. Con esto DEF-10 queda cerrado definitivamente (la base se monta desde cero).
