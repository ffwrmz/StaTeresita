# Uso de inteligencia artificial — Santa Teresita

Declaración de cómo se usó IA en el proyecto, cómo se verificó lo que produjo y qué decidió el equipo.

## Herramienta
- **Claude** (Anthropic), usado como asistente de programación (Claude Code) sobre el repositorio.
- Período: [Completar: desde qué semana] hasta la Semana 16.
- Quién la usó: [Completar].

## Para qué se usó

| Área | Uso | Ejemplos en el repo |
|---|---|---|
| Código de la app | Escribir y modificar pantallas y lógica según lo pedido por el equipo | `src/app/ajustes.tsx`, `src/lib/offline/`, `src/components/CambiarClave.tsx` |
| Base de datos | Funciones RPC, reglas RLS, triggers de auditoría y migraciones | `supabase/migrations/` |
| Pruebas | Casos de prueba SQL (68) a partir de los criterios de aceptación y defectos | `pruebas.todas()` |
| Seguridad | Revisión de reglas RLS, búsqueda de secretos, hallazgo de inserción directa de ventas/pagos | `evidence/seguridad/` |
| Diagnóstico | Errores de la APK (cierres al abrir, clave de Maps), fallas de pruebas | Historial de commits |
| Documentación | Redacción de README, release notes, deploy, runbook, recovery, arquitectura, guía de uso y evidencias | `README.md`, `docs/`, `evidence/` |

## Cómo se verificó
- **68 pruebas automáticas** en la base de datos, ejecutadas por el equipo en Supabase después de cada cambio (resultado **PASA 68**).
- **Revisión de tipos** con `npx tsc --noEmit` (sin errores nuevos).
- **Pruebas manuales en el celular** con la APK ([evidence/aceptacion](evidence/aceptacion/)).
- Revisión por el equipo de cada cambio antes de subirlo a GitHub (`git diff`) y de cada documento ([Completar: cómo se revisó]).
- Los datos que la IA no podía saber (nombres, fechas, resultados medidos) se dejaron como `[Completar]` para que los llene el equipo.

## Qué decidió el equipo
- Alcance y prioridades del backlog (qué se hace, qué se posterga o descarta, ej. PBI-04 y PBI-09).
- Reglas del negocio: solo vender a clientes asignados, furgón con 2 trabajadores, descuentos y permisos, inicio con RUT.
- Distribución por APK y actualizaciones por internet; no publicar en Google Play por ahora.
- Aceptar o rechazar cada propuesta de la IA (ej. se descartó arreglar la versión web).
- [Completar: otras decisiones]

## Límites y riesgos considerados
- La IA puede equivocarse: por eso todo cambio de base de datos se validó con las pruebas y todo cambio de la app en el teléfono.
- No se entregaron a la IA claves secretas (service_role, contraseñas reales); solo la clave pública que ya está en la app.
- La responsabilidad del resultado es del equipo.
- [Completar: reflexión del equipo sobre qué aprendió y qué haría distinto]
