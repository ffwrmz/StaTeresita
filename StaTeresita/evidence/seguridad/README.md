# Seguridad

## 1. Ventas y pagos solo por funciones del servidor

| | Antes | Después |
|---|---|---|
| Hallazgo | Las reglas RLS "Registro de ventas" y "Registro de pagos" permitían a un casero insertar ventas o pagos directo por la API, saltándose las validaciones (ruta, stock, permisos, deuda) | Reglas eliminadas. Solo `registrar_venta` / `registrar_pago` (`SECURITY DEFINER`) pueden insertar |
| Cambio | — | `supabase/migrations/20261212200000_seguridad_y_auditoria_rutas.sql` |
| Impacto en la app | — | Ninguno: la app ya usaba solo esas funciones (revisado en `src/` y `src/lib/offline`). 68 pruebas siguen en PASA |

Verificación (SQL Editor) — no debe aparecer ninguna regla de INSERT en esas tablas:
```sql
select tablename, policyname, cmd from pg_policies
where schemaname = 'public' and tablename in ('ventas_pedidos', 'pagos') order by 1, 3;
```
Resultado: `politicas.png` (sin reglas de INSERT en `ventas_pedidos` ni `pagos`)

## 2. Permisos por rol (RLS) probados automáticamente
- Un casero no ve ni marca la ruta de otro: R-03, T-06.
- Un usuario sin rol de trabajador no vende ni cobra: V-09, P-08, R-07.
- Un trabajador desactivado pierde el acceso: V-13, P-09.
- El casero no aprueba sus propias solicitudes: C-03, I-02.

## 3. Secretos
| Control | Comprobación | Resultado (12-12-2026) |
|---|---|---|
| `.env` fuera del repositorio | `.gitignore` incluye `.env` y `.env*.local` | OK |
| Plantilla sin valores | `.env.example` con las 3 variables | OK |
| Sin claves secretas en el código ni en el historial | `git grep` / `git log -p` buscando `sb_secret_`, JWT (`eyJhbGciOi`), claves de Google (`AIza…`) | 0 coincidencias |
| Clave de servicio solo en Supabase | Solo la usan las Edge Functions (`Deno.env`) | OK |
| Clave de Google Maps | Variable secreta en EAS (`GOOGLE_MAPS_API_KEY`) | OK |
| Inicio de sesión | `login-rut` bloquea tras varios intentos fallidos (10 min) | OK |

## 4. Dependencias (`npm audit`, 12-12-2026)
7 avisos: 1 crítico (`cross-spawn`, solo Windows), 1 alto (`ws`, herramientas de desarrollo), 4 moderados, 1 bajo.
Ninguno va dentro de la APK. Pendiente: actualizar dependencias de desarrollo.
