# Acta de liberación (Go / No-Go) — Santa Teresita v1.0.0

**Alcance de la decisión:** liberar v1.0.0 como **piloto controlado** con el negocio, no como producción abierta.
**Versión evaluada:** `main` (PR #2 unido; candidatas `v1.0.0-rc1` a `v1.0.0-rc4`), tag `v1.0.0`.
**Fecha de evaluación:** 13-12-2026 · **Fecha de la decisión:** 13-12-2026

## Criterios (GATE)

| ID | Criterio | Evidencia | Estado (13-12-2026) |
|---|---|---|---|
| GATE-01 | Las 68 pruebas SQL pasan sobre v1.0.0 (`pruebas.todas()` 68/68) | [evidence/pruebas](../evidence/pruebas/) (`resumen_68_pasa.png`, `pruebas_todas.csv`) | **Cumple.** Repetir sobre el tag si cambia la base |
| GATE-02 | CI en verde en el commit del tag (tsc + lint) | [evidence/ci](../evidence/ci/) (ejecución [49186484167](https://github.com/ffwrmz/StaTeresita/actions/runs/49186484167) en verde sobre `ce9706f`, el commit del tag; captura `ci_verde.png` de `0e12d80`) | **Cumple parcial.** TypeScript en verde. **Desviación:** lint no se ejecuta (ESLint no instalado) |
| GATE-03 | La base se monta desde cero en un Supabase vacío siguiendo la documentación (registro con tiempos y fallos) | [evidence/despliegue](../evidence/despliegue/) (registro con tiempos y fallos) | **Cumple** (13-12-2026): montada desde cero en un proyecto nuevo; 4 fallos encontrados y corregidos en el repositorio (DEF-10) |
| GATE-04 | La APK v1.0.0 instala y abre en un teléfono limpio, con mapa visible y login con RUT (build EAS + video corto) | [evidence/aceptacion](../evidence/aceptacion/) A-01 a A-09 | **Parcial.** APK nueva instalada y probada (9/9); falta teléfono limpio y video |
| GATE-05 | Sin defectos de severidad Alta abiertos en venta, pago o permisos | [evidence/README.md](../evidence/README.md) (tabla de defectos) | **Cumple.** DEF-01 y DEF-03 (Alta) cerrados con prueba; DEF-10 cerrado con la migración del esquema base; sin defectos Alta abiertos |
| GATE-06 | Transferencia TRF-01 a TRF-05 aprobada | [evidence/transferencia](../evidence/transferencia/) | **Cumple** (13-12-2026): TRF-01, 03, 04 y 05 por Felipe Orostica ("todo correcto e intuitivo") y TRF-02 por Benjamin Garrido, ambos sin intervención del equipo |

## Cierre de los pendientes

| Actividad | Realizado por | Fecha | Resultado |
|---|---|---|---|
| Despliegue en limpio (GATE-03, TRF-02) | Benjamin Garrido (externo al equipo) | 13-12-2026 | Cumple, con 4 fallos corregidos (DEF-10) |
| Transferencia TRF-01, 03, 04 y 05 (GATE-06) | Felipe Oróstica (externo al equipo) | 13-12-2026 | Cumple |
| Tag final `v1.0.0` y firma de esta acta | Todo el equipo | 13-12-2026 | Hecho |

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
- **Decisión:** **Go** — liberar v1.0.0 como piloto controlado con el negocio.
- **Condiciones:** borrar los datos de prueba antes de operar (`supabase/seeds/borrar_datos_prueba_total.sql`, RSK-14); respaldo semanal con `pg_dump` (RSK-12); transferir las cuentas (GitHub, Supabase, Expo, Google) al dueño (RSK-16); desviaciones aceptadas: lint sin configurar (GATE-02) y sin video en teléfono limpio (GATE-04).

## Firmas

| Nombre | Rol | Firma | Fecha |
|---|---|---|---|
| Javier Cornejo | Confiabilidad y seguridad: modo sin conexión y acceso a rutas (RSK-06, RSK-09); coordinación de la transferencia | [Javier Cornejo] | 13-12-2026 |
| Mateo González | Integración con la base y regresión (RSK-01, RSK-07); despliegue en limpio | [Mateo González] | 13-12-2026 |
| Vicente Herrera | Protección de datos, rendimiento y calendario (RSK-04, RSK-05, RSK-10); tag final | [Vicente Herrera] | 13-12-2026 |
| Fernanda Ramírez | Integridad de pagos y producto (RSK-02, RSK-08); desarrollo, evidencias y documentación de la versión | [Fernanda Ramírez] | 13-12-2026 |
| Dueño del negocio | Cliente | [Gonzalo Salas] | 13-12-2026 |
