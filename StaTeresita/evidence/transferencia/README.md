# Transferencia

Qué se entrega y a quién, para que el sistema se pueda operar y mantener sin el equipo de desarrollo.

| Elemento | Dónde está | Entregado a | Verificado (fecha) |
|---|---|---|---|
| Código fuente | GitHub `ffwrmz/StaTeresita` (tag `v1.0.0`) | Dueño del negocio | Pendiente: al iniciar el piloto |
| Base de datos y Edge Functions | Proyecto de Supabase | Dueño del negocio | Pendiente: al iniciar el piloto |
| Builds y actualizaciones | Cuenta de Expo (`ffwr`, proyecto `stateresita`), incluye la clave de firma | Dueño del negocio | Pendiente: al iniciar el piloto |
| Clave de Google Maps | Google Cloud Console + variable secreta en EAS | Dueño del negocio | Pendiente: al iniciar el piloto |
| APK instalada en los teléfonos | Trabajadores | Dueño del negocio | Pendiente: al iniciar el piloto |
| Primer gerente creado y probado | App | Dueño del negocio | Pendiente: al iniciar el piloto |
| Documentación | `README.md`, `RELEASE_NOTES.md`, `docs/` | Dueño del negocio | Pendiente: al iniciar el piloto |
| Respaldo inicial de la base (`pg_dump`) | Se hace al iniciar el piloto (ver [recovery.md](../../docs/recovery.md)) | Dueño del negocio | Pendiente: al iniciar el piloto |

## Pruebas de transferencia (GATE-06)
Las ejecuta una persona que no desarrolló la app, siguiendo solo la documentación.

| Prueba | Criterio | Persona | Fecha | Resultado | Evidencia |
|---|---|---|---|---|---|
| TRF-01 | Instalar la APK y entrar con RUT, sin ayuda, en menos de 10 minutos | Felipe Orostica | 13-12-2026 | Pasa: "todo correcto y todo es intuitivo" | Registro de Felipe Orostica |
| TRF-02 | Montar la base en un Supabase vacío siguiendo [deploy.md](../../docs/deploy.md): `pruebas.todas()` en PASA sin intervención del equipo | Benjamin Garrido | 13-12-2026 | Pasa, tras corregir en el repositorio 4 fallos que encontró (DEF-10) | [../despliegue](../despliegue/) |
| TRF-03 | Como casero: iniciar la ruta, vender a crédito y cobrar un abono (saldo correcto) | Felipe Orostica | 13-12-2026 | Pasa: "todo correcto y todo es intuitivo" | Registro de Felipe Orostica |
| TRF-04 | Como gerente: asignar clientes y aprobar un descuento | Felipe Orostica | 13-12-2026 | Pasa: "todo correcto y todo es intuitivo" | Registro de Felipe Orostica |
| TRF-05 | Generar una APK nueva con `eas build` e instalarla encima sin perder datos | Felipe Orostica | 13-12-2026 | Pasa: "todo correcto y todo es intuitivo". Además, en el teléfono del equipo la APK 1.0.0 (build `8482bf17`) se instaló encima de la anterior sin perder la sesión (A-01) | Registro de Felipe Orostica; [../aceptacion](../aceptacion/) A-01 |

## Sesión de traspaso
- Fecha: 13-12-2026
- Participantes: Felipe Orostica (TRF-01, 03, 04 y 05), Benjamin Garrido (despliegue en limpio, TRF-02), Fernanda Ramírez
- Se mostró: instalación (deploy.md), operación diaria (runbook.md), recuperación (recovery.md), demo (README sección 6).
- Resultado: "todo está correcto y todo es intuitivo" (Felipe Orostica). Pendientes: ninguno bloqueante; ver limitaciones aceptadas en [docs/go-no-go.md](../../docs/go-no-go.md).
