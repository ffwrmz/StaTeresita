# Evidencias — Santa Teresita v1.0.0

Qué se probó, cómo y dónde está la prueba. Versión evaluada: rama `mejoras-ajustes`
(antes de unir a `main` y crear el tag `v1.0.0`). Fecha de recolección: [Completar: dd-mm-2026].

| Carpeta | Qué respalda | Método | Estado |
|---|---|---|---|
| [pruebas/](pruebas/) | Reglas de negocio y seguridad de la base (68 pruebas automáticas) | `select * from pruebas.todas();` en Supabase | [Pegar CSV y captura] |
| [regresion/](regresion/) | Que lo del Incremento 1 y 2 sigue funcionando | Mismas 68 pruebas, agrupadas por funcionalidad | Listo (tabla) + CSV de pruebas/ |
| [aceptacion/](aceptacion/) | Flujos completos en el celular | Prueba manual con checklist | [Completar checklist] |
| [seguridad/](seguridad/) | Sin inserción directa de ventas/pagos, sin secretos en el repo, RLS | Consultas a `pg_policies`, búsqueda en git, pruebas R/T/V | Listo + [Pegar resultado] |
| [auditoria/](auditoria/) | RNF-AUD-02: los cambios quedan registrados (incluye rutas) | Consulta a `auditoria_movimientos` | [Pegar resultado] |
| [ci/](ci/) | DEF-05: revisión automática al subir cambios | GitHub Actions (`npm ci` + TypeScript) | [Pegar captura en verde] |
| [transferencia/](transferencia/) | Entrega del sistema a quien lo opera | Checklist de accesos y documentos | [Completar] |

## Defectos y su prueba de cierre

| ID | Problema | Corrección | Prueba que lo demuestra | Estado |
|---|---|---|---|---|
| DEF-01 | El pago se guardaba pero el saldo no bajaba | `registrar_pago` en el servidor (una transacción) | P-01 a P-15 | Cerrado |
| DEF-02 | Auditoría vacía | Triggers `_auditar` (incluye rutas, migración 20261212200000) | AU-01, AU-02, [auditoria/](auditoria/) | Cerrado |
| DEF-03 | La ruta desaparecía al reabrir la app | Rutas en la base (`jornadas`, `ruta_paradas`) | R-01, R-02; checklist A-04 | Cerrado |
| DEF-04 | Había que iniciar sesión cada vez | Sesión persistente (`persistSession`) | Checklist A-01 | Cerrado |
| DEF-05 | Sin control automático al hacer push | Workflow de CI (`.github/workflows/ci.yml`) | [ci/](ci/) | Cerrado (falta captura en verde) |
| DEF-06 | README de plantilla | README con base desde cero, usuarios de prueba y demo | `README.md` | Cerrado |
| DEF-07 | Pago exacto no dejaba la venta "pagada" | Trigger de saldo | P-02 | Cerrado |
