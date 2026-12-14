# Notas de versión — Santa Teresita

## v1.0.0 (candidata) — diciembre 2026

Primera versión para uso del negocio. Corresponde al tag `v1.0.0` del repositorio
`ffwrmz/StaTeresita` (rama `main`, después de unir el PR #2).

- **Artefacto:** APK v1.0.0 (EAS Build, perfil `preview`, 13-12-2026): build `8482bf17-a5c0-4839-8c17-4d639d690462` — https://expo.dev/accounts/ffwr/projects/stateresita/builds/8482bf17-a5c0-4839-8c17-4d639d690462
- **Actualización publicada (EAS Update, canal `preview`, runtime 1.0.0):** grupo `b7e6b869-f6eb-4be0-9340-a796d0f0157b`, commit `746b5aa` — "Accesibilidad y arreglo en Registrar pago"

### Requisitos
- Android 8 o superior (APK generada con EAS Build, perfil `preview`).
- Proyecto Supabase con todas las migraciones de `supabase/migrations/` aplicadas en orden
  y las Edge Functions `login-rut` y `gestionar-trabajador` desplegadas.
- Conexión a internet para iniciar sesión por primera vez; después funciona sin conexión.

### Funcionalidades incluidas
**Acceso**
- Inicio de sesión con RUT y contraseña (con límite de intentos fallidos).
- La sesión queda guardada; un trabajador desactivado sale de la app automáticamente.

**Rutas del día**
- El gerente asigna clientes a cada trabajador; el trabajador ordena, inicia y finaliza su ruta.
- Mapa con camino en auto y modo "Seguirme".
- Al finalizar, los clientes no visitados pueden pasar al día siguiente ("De ayer").
- Calendario con preasignaciones, listas fijas y resumen de días pasados.
- Un trabajador solo puede vender o cobrar a los clientes de su ruta de hoy.

**Ventas, cobros e inventario**
- Venta desde el stock del furgón, al contado o a crédito, con descuento sobre el total.
- Cobros con abono a la deuda más antigua primero (FIFO), en efectivo o transferencia.
- Furgones con hasta 2 trabajadores; las ventas muestran "Trabajador - Trabajador".
- El gerente puede registrar ventas o cobros fuera de ruta a nombre de un trabajador.
- "Mi inventario" del trabajador con solicitudes de cambio aprobadas por el gerente.

**Gestión**
- **Cambio de contraseña:** cada usuario cambia la suya en Ajustes (pide la actual); el gerente puede ponerle una nueva a un trabajador que la olvidó.
- Ajustes de permisos por trabajador (vender, cobrar, crear clientes, descuentos, contado/crédito).
- Solicitudes de corrección, descuento e inventario con aprobación del gerente.
- Historial en formato planilla; seguimiento de la posición de los trabajadores.
- Auditoría de ventas, pagos, clientes, trabajadores, productos, furgones, ajustes y rutas.

**Operación**
- Modo sin conexión: las acciones se guardan en orden y se envían al volver la señal, sin duplicarse.
- Actualizaciones por internet (EAS Update) con aviso "Hay una actualización".

### Defectos corregidos
| ID | Defecto | Prueba |
|---|---|---|
| DEF-01 | Pago en dos pasos desde la app, sin transacción | P-01 a P-15 |
| DEF-02 | La auditoría no se escribía | AU-01, AU-02 |
| DEF-03 | La ruta se perdía al cerrar la app | R-01 a R-08 |
| DEF-04 | Había que iniciar sesión cada vez | `persistSession: true` |
| DEF-05 | No había revisión automática al subir cambios | CI en GitHub Actions (`.github/workflows/ci.yml`): instala dependencias y revisa tipos (0 errores) |
| DEF-06 | README de plantilla | README actual |
| DEF-08 | Un trabajador desactivado podía vender | V-13 |
| DEF-09 | Se podían quitar clientes de una ruta ya iniciada | R-08 |
| DEF-10 | Montar la base desde cero fallaba (faltaban tablas base e inventario, y una regla se creaba dos veces) | Migraciones de esquema y reglas base, más inventario, responsable de furgón y ventas como migraciones; permisos de la API para `authenticated` (en un proyecto nuevo faltaban y 7 pruebas daban "permission denied") y para `service_role` (sin ellos `login-rut` no leía los perfiles y respondía "RUT o contraseña incorrectos" con la contraseña correcta); probado en una base vacía: 38 migraciones sin error y PASA 68, y en el despliegue en limpio de un integrante. Cierre definitivo con el despliegue en limpio (GATE-03) |
| DEF-12 | 2 errores de tipos en TypeScript | 0 errores; CI en verde |
| — | Accesibilidad: botones naranjas (3,6:1), texto tenue (2,8:1), íconos de 40 dp y letras de 10–11 px | Contraste 5,2:1 y 4,6:1, áreas táctiles ≥ 48 dp y letra mínima 12 px (`evidence/calidad`) |
| — | "Registrar pago" mostraba "null" en ventas sin descripción | Muestra solo el nombre del cliente y la deuda |
| — | Ventas y pagos podían insertarse sin pasar por las validaciones | 68 PASA tras el cambio |

### Verificación de esta versión
- 68 pruebas automáticas de base de datos: `select resultado, count(*) from pruebas.todas() group by 1;` → PASA 68.
- Aceptación en el celular: 9/9 pruebas en Pasa, con fotos (`evidence/aceptacion/`).
- CI en GitHub Actions en verde (instalación + TypeScript sin errores).
- Evidencias (pruebas, regresión, aceptación, seguridad, auditoría, transferencia): carpeta `evidence/` (índice en `evidence/README.md`).

### Documentación
- `README.md`: instalación, base de datos desde cero, usuarios de prueba, pruebas, APK y demo.
- `docs/user-guide.md`: guía de uso para gerente y casero, con preguntas frecuentes.
- `docs/architecture.md`: arquitectura (componentes, flujo de una venta, modelo de datos, seguridad y decisiones).
- `docs/deploy.md`: puesta en producción (antes `PUESTA_EN_MARCHA.md`).
- `docs/runbook.md`: operación del día a día (síntoma, causa, qué hacer y cómo verificar).
- `docs/recovery.md`: recuperación ante problemas (respaldos, restauración, actualización con errores).
- `docs/CAMBIOS_APP.txt`: funcionalidades explicadas en simple.
- `product/backlog-final.md`: estado final del backlog (hecho, descartado, pendiente).
- `risk/registro-final.md`: registro de riesgos final.
- `IA-USAGE.md`: uso de inteligencia artificial en el proyecto.
- `docs/go-no-go.md`: acta de liberación (criterios GATE-01 a GATE-06 y decisión).

### Cómo actualizar desde una versión anterior
1. Correr en Supabase los archivos de `supabase/migrations/` que falten, en orden de nombre.
2. Instalar la APK nueva (perfil `preview`). Desde esta versión, los cambios siguientes llegan solos por internet.

### Limitaciones conocidas
- `npm run lint` no corre (falta instalar ESLint); el paso de lint quedó comentado en el CI.
- `npm audit`: 1 vulnerabilidad crítica y 1 alta en herramientas de desarrollo (no van dentro de la APK).
- Solo Android probado (iOS no verificado).
- El cálculo de caminos usa el servidor público de OSRM (demostración); para uso intensivo conviene un servicio propio.
- Supabase en plan gratuito: el proyecto se pausa tras 7 días sin uso y no tiene respaldos automáticos.
- **DEF-13:** la APK no viene de Play Store, por eso Android muestra un aviso de Play Protect al instalar ("Más detalles" > "Instalar de todas formas").
- No hay pruebas automáticas de la interfaz (solo de base de datos y tipos).

**Hallazgo corregido:** en "Registrar pago", las ventas sin descripción aparecían como "Claudia Morales (prueba)- null (Debe: …)". Corregido el 13-12-2026 (commit `746b5aa`): ahora muestra solo el nombre y la deuda.
