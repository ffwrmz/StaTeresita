# Despliegue en limpio (GATE-03 · TRF-02 · DEF-10)

**Objetivo:** demostrar que un tercero puede montar la base desde cero en un proyecto de Supabase **vacío**, siguiendo solo
[docs/deploy.md](../../docs/deploy.md) y el [README](../../README.md), sin ayuda del equipo que escribió el código.

| Dato | Valor |
|---|---|
| Realizado por | [Completar: nombre] (integrante que no escribió el código desplegado) |
| Fecha | [Completar: dd-mm-2026] |
| Entorno | Proyecto de Supabase **nuevo y vacío**: [Completar: nombre, región, versión de Postgres, plan] |
| Versión del repositorio | tag `v1.0.0-rc3` (incluye la corrección de DEF-10: migraciones completas y permisos de la API) |
| Documentación seguida | `docs/deploy.md`, sección 1 |

## Registro paso a paso

| # | Paso (deploy.md) | Inicio | Fin | Duración | Resultado | Problema y cómo se resolvió |
|---|---|---|---|---|---|---|
| 1 | Crear el proyecto vacío en Supabase | [hh:mm] | [hh:mm] | [__ min] | [OK / Falla] | [—] |
| 2 | Correr todas las migraciones de `supabase/migrations/` en orden (desde `20261109000000_esquema_base.sql`) | | | | | |
| 3 | Verificar `select resultado, count(*) from pruebas.todas() group by 1;` → PASA 68 | | | | | |
| 4 | Desplegar Edge Functions `login-rut` (Verify JWT desactivado) y `gestionar-trabajador` | | | | | |
| 5 | Crear el primer gerente (README, sección 2) | | | | | |
| 6 | Conectar la app al proyecto nuevo (`.env` con URL y clave pública) y entrar con RUT | | | | | |
| | **Total** | | | **[__ min]** | | |

## Evidencias
- `despliegue_migraciones.png`: migraciones corridas sin error. [Pegar]
- `despliegue_68_pasa.png`: `pruebas.todas()` con PASA 68 en el proyecto nuevo. [Pegar]
- `despliegue_functions.png`: Edge Functions desplegadas (login-rut sin Verify JWT). [Pegar]
- `despliegue_login.png`: la app conectada al proyecto nuevo, entrando con RUT. [Pegar]

## Intervención de los autores
[Completar: Ninguna / en el paso __ hubo que aclarar __]

## Correcciones a la documentación derivadas
[Completar: Ninguna / qué se cambió en `docs/deploy.md` o README y en qué commit]

**Resultado global:** [Completar: Cumple / No cumple] (GATE-03). Con esto DEF-10 queda cerrado definitivamente (la base se monta desde cero).
