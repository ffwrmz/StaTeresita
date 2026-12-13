# Transferencia

Qué se entrega y a quién, para que el sistema se pueda operar y mantener sin el equipo de desarrollo.

| Elemento | Dónde está | Entregado a | Verificado (fecha) |
|---|---|---|---|
| Código fuente | GitHub `ffwrmz/StaTeresita` (tag `v1.0.0`) | [Completar] | [Completar] |
| Base de datos y Edge Functions | Proyecto de Supabase | [Completar] | [Completar] |
| Builds y actualizaciones | Cuenta de Expo (`ffwr`, proyecto `stateresita`), incluye la clave de firma | [Completar] | [Completar] |
| Clave de Google Maps | Google Cloud Console + variable secreta en EAS | [Completar] | [Completar] |
| APK instalada en los teléfonos | Trabajadores | [Completar] | [Completar] |
| Primer gerente creado y probado | App | [Completar] | [Completar] |
| Documentación | `README.md`, `RELEASE_NOTES.md`, `docs/` | [Completar] | [Completar] |
| Respaldo inicial de la base (`pg_dump`) | [Completar: dónde se guardó] | [Completar] | [Completar] |

## Pruebas de transferencia (GATE-06)
Las ejecuta una persona que no desarrolló la app, siguiendo solo la documentación.

| Prueba | Criterio | Persona | Fecha | Resultado | Evidencia |
|---|---|---|---|---|---|
| TRF-01 | Instalar la APK y entrar con RUT, sin ayuda, en menos de 10 minutos | [Completar] | [Completar] | [Completar] | [Completar] |
| TRF-02 | Montar la base en un Supabase vacío siguiendo [deploy.md](../../docs/deploy.md): `pruebas.todas()` en PASA sin intervención del equipo | [Completar] | [Completar] | [Completar] | [Completar] |
| TRF-03 | Como casero: iniciar la ruta, vender a crédito y cobrar un abono (saldo correcto) | [Completar] | [Completar] | [Completar] | [Completar] |
| TRF-04 | Como gerente: asignar clientes y aprobar un descuento | [Completar] | [Completar] | [Completar] | [Completar] |
| TRF-05 | Generar una APK nueva con `eas build` e instalarla encima sin perder datos | [Completar] | [Completar] | [Completar] | [Completar] |

## Sesión de traspaso
- Fecha y duración: [Completar]
- Participantes: [Completar]
- Se mostró: instalación (deploy.md), operación diaria (runbook.md), recuperación (recovery.md), demo (README sección 6).
- Dudas o pendientes acordados: [Completar]
