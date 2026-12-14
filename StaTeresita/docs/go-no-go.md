# Acta de liberación (Go / No-Go) — Santa Teresita v1.0.0

**Alcance de la decisión:** liberar v1.0.0 como **piloto controlado** con el negocio, no como producción abierta.
**Versión evaluada:** rama `mejoras-ajustes`, commit `0e12d80` (tag `v1.0.0-rc1` tras unir el PR #2 a `main`; `v1.0.0` al firmar esta acta).
**Fecha de evaluación:** 13-12-2026 · **Fecha de la decisión:** [Completar]

## Criterios (GATE)

| ID | Criterio | Evidencia | Estado (13-12-2026) |
|---|---|---|---|
| GATE-01 | Las 68 pruebas SQL pasan sobre v1.0.0 (`pruebas.todas()` 68/68) | [evidence/pruebas](../evidence/pruebas/) (`resumen_68_pasa.png`, `pruebas_todas.csv`) | **Cumple.** Repetir sobre el tag si cambia la base |
| GATE-02 | CI en verde en el commit del tag (tsc + lint) | [evidence/ci](../evidence/ci/) (`ci_verde.png`, ejecución 49126158304 de `0e12d80`) | **Cumple parcial.** TypeScript en verde. **Desviación:** lint no se ejecuta (ESLint no instalado) |
| GATE-03 | La base se monta desde cero en un Supabase vacío siguiendo la documentación (registro con tiempos y fallos) | [evidence/despliegue](../evidence/despliegue/) (registro con tiempos y fallos) | **Cumple** (13-12-2026): montada desde cero en un proyecto nuevo; 4 fallos encontrados y corregidos en el repositorio (DEF-10) |
| GATE-04 | La APK v1.0.0 instala y abre en un teléfono limpio, con mapa visible y login con RUT (build EAS + video corto) | [evidence/aceptacion](../evidence/aceptacion/) A-01 a A-09 | **Parcial.** APK nueva instalada y probada (9/9); falta teléfono limpio y video |
| GATE-05 | Sin defectos de severidad Alta abiertos en venta, pago o permisos | [evidence/README.md](../evidence/README.md) (tabla de defectos) | **Cumple.** DEF-01 y DEF-03 (Alta) cerrados con prueba; DEF-10 cerrado con la migración del esquema base; sin defectos Alta abiertos |
| GATE-06 | Transferencia TRF-01 a TRF-05 aprobada | [evidence/transferencia](../evidence/transferencia/) | **Pendiente** (Semana 17) |

## Plan para cerrar los pendientes (Semana 17)

| Día | Actividad | Responsable | Apoyo |
|---|---|---|---|
| Miércoles | Despliegue en limpio (GATE-03, TRF-02) | Mateo González | Javier Cornejo |
| Jueves | Transferencia TRF-01 a TRF-05 (GATE-06) | Javier Cornejo | Mateo González |
| Viernes | Tag final `v1.0.0` y firma de esta acta | Vicente Herrera | Todo el equipo |

## Limitaciones aceptadas para el piloto
(Detalle en [RELEASE_NOTES.md](../RELEASE_NOTES.md), sección "Limitaciones conocidas", y en el [registro de riesgos](../risk/registro-final.md).)
- Solo Android probado; la versión web no se usa.
- Lint no configurado (desviación de GATE-02); TypeScript sin errores.
- `npm audit`: avisos en herramientas de desarrollo que no van en la APK.
- Cálculo de caminos con el servidor público de OSRM (RSK-13).
- Supabase en plan gratis: pausa por inactividad y sin respaldos automáticos (RSK-12); respaldo semanal con `pg_dump`.
- APK fuera de Play Store (aviso de Play Protect al instalar).
- Antes de operar con datos reales, borrar los datos de prueba (RSK-14).

## Decisión
- **Decisión:** [Completar: Go / No-Go]
- **Condiciones:** [Completar: ej. Go condicionado a cerrar GATE-03 y GATE-06]

## Firmas

| Nombre | Rol | Firma | Fecha |
|---|---|---|---|
| Javier Cornejo | [Completar] | [Completar] | [Completar] |
| Mateo González | [Completar] | [Completar] | [Completar] |
| Vicente Herrera | [Completar] | [Completar] | [Completar] |
| Fernanda Ramírez | [Completar] | [Completar] | [Completar] |
| Dueño del negocio | Cliente | [Completar] | [Completar] |
