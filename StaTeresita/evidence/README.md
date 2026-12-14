# Evidencias — Santa Teresita v1.0.0

Qué se probó, cómo y dónde está la prueba. Versión evaluada: tag `v1.0.0` (commit `ce9706f` en `main`).
Las pruebas y el checklist se recolectaron el 13-12-2026 sobre `mejoras-ajustes` (`0e12d80`) y se repitieron en `main` antes del tag.

| Carpeta | Qué respalda | Método | Estado |
|---|---|---|---|
| [pruebas/](pruebas/) | Reglas de negocio y seguridad de la base (68 pruebas automáticas) | `select * from pruebas.todas();` en Supabase | Listo (`pruebas_todas.csv`, `resumen_68_pasa.png`) |
| [regresion/](regresion/) | Que lo del Incremento 1 y 2 sigue funcionando | Mismas 68 pruebas, agrupadas por funcionalidad | Listo (tabla) + CSV de pruebas/ |
| [aceptacion/](aceptacion/) | Flujos completos en el celular | Prueba manual con checklist | Listo: 9/9 en Pasa, con fotos |
| [seguridad/](seguridad/) | Sin inserción directa de ventas/pagos, sin secretos en el repo, RLS | Consultas a `pg_policies`, búsqueda en git, pruebas R/T/V | Listo (`politicas.png`) |
| [auditoria/](auditoria/) | RNF-AUD-02: los cambios quedan registrados (incluye rutas) | Consulta a `auditoria_movimientos` | Listo (`auditoria.png`, `auditoria.csv`: 7 de 7 cambios con usuario) |
| [calidad/](calidad/) | Atributos de calidad (RNF) y accesibilidad | Cronómetro, pruebas automáticas, revisión de contraste y tamaños | Listo: medido con `adb` el 13-12-2026 (5 de 6 cumplen; inicio en frío 3,7 s y APK 105 MB no cumplen) y 4 mejoras de accesibilidad corregidas |
| [ci/](ci/) | DEF-05: revisión automática al subir cambios | GitHub Actions (`npm ci` + TypeScript) | Listo (`ci_verde.png`) |
| [despliegue/](despliegue/) | GATE-03 / TRF-02: la base se monta desde cero siguiendo la documentación (DEF-10) | Despliegue en un Supabase vacío por un integrante que no escribió el código | Listo: Cumple (Benjamin Garrido, 13-12-2026; 4 fallos encontrados y corregidos) |
| [transferencia/](transferencia/) | Entrega del sistema a quien lo opera | Checklist de accesos y documentos | Listo: TRF-01 a TRF-05 en Pasa (Felipe Orostica y Benjamin Garrido, sin intervención del equipo) |

## Defectos y su prueba de cierre

| ID | Problema | Corrección | Prueba que lo demuestra | Estado |
|---|---|---|---|---|
| DEF-01 | El pago se guardaba pero el saldo no bajaba | `registrar_pago` en el servidor (una transacción) | P-01 a P-15 | Cerrado |
| DEF-02 | Auditoría vacía | Triggers `_auditar` (incluye rutas, migración 20261212200000) | AU-01, AU-02, [auditoria/](auditoria/) | Cerrado |
| DEF-03 | La ruta desaparecía al reabrir la app | Rutas en la base (`jornadas`, `ruta_paradas`) | R-01, R-02; checklist A-04 | Cerrado |
| DEF-04 | Había que iniciar sesión cada vez | Sesión persistente (`persistSession`) | Checklist A-01 | Cerrado |
| DEF-05 | Sin control automático al hacer push | Workflow de CI (`.github/workflows/ci.yml`) | [ci/](ci/) | Cerrado |
| DEF-06 | README de plantilla | README con base desde cero, usuarios de prueba y demo | `README.md` | Cerrado |
| DEF-07 | Pago exacto no dejaba la venta "pagada" | Trigger de saldo | P-02 | Cerrado |
| DEF-10 | En un Supabase vacío, las migraciones fallaban: no existían `clientes`, `ventas_pedidos` ni `pagos` (Alta/P0) | Migraciones `20261109000000_esquema_base.sql` y `20261109000100_reglas_base.sql` (commits `dbc638d`, `dcaaf36`), más inventario, ventas_productos, `permisos_api` y `permisos_servicio` (rc2 a rc4) | GATE-03: [despliegue/](despliegue/) | Cerrado (GATE-03 Cumple, 13-12-2026) |
| DEF-12 | TypeScript con 2 errores de tipos (`(tabs)/_layout.tsx`, `cliente/[id].tsx`) | Corregidos en `fd98995` | [ci/](ci/): CI en verde | Cerrado |
| DEF-13 | Android (Play Protect) advierte al instalar la APK fuera de Play Store | Limitación aceptada: "Instalar de todas formas"; a futuro, Play Store en prueba interna | — | Abierto (aceptado) |
