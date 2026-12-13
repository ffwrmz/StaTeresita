# Pruebas automáticas de la base de datos (68)

Las pruebas viven en el esquema `pruebas` de Supabase (definidas en `supabase/migrations/`).
Cada caso se ejecuta dentro de una subtransacción que se deshace al final: **no dejan datos**.

## Cómo ejecutarlas
En Supabase > SQL Editor:
```sql
select resultado, count(*) from pruebas.todas() group by 1;   -- resumen: debe dar PASA 68
select * from pruebas.todas();                                -- detalle (id, caso, esperado, obtenido, resultado)
```

## Qué cubre cada grupo

| Grupo | Función | Casos | Qué verifica |
|---|---|---|---|
| P | `pruebas.pagos()`, `pruebas.pagos_extra()` | 15 | Abonos, pago exacto (DEF-07), FIFO, montos inválidos, permisos, doble pago (AC-PAG-01), falla a mitad (RNF-INT-02), 30 pagos sin diferencias (RNF-EXA-02) |
| V | `pruebas.ventas()` | 13 | Venta a crédito/contado/con pie, stock insuficiente (AC-03 ERR), descuentos, vender solo desde el furgón, roles y trabajador desactivado |
| R | `pruebas.rutas()` | 8 | Iniciar y marcar la ruta (AC-RUT-01, AC-RUT-02), privacidad entre caseros (AC-SEC-RUT-01), ruta en curso protegida (AC-RUT-03) |
| C | `pruebas.correcciones()` | 5 | Solicitudes de corrección: aprobar, rechazar, no aprobar la propia |
| D | `pruebas.descuentos()` | 5 | Descuento sobre el total, límites, permisos, tipo de venta |
| F | `pruebas.fuera_de_ruta_e_inventario()` | 3 | Venta/cobro del gerente a nombre de un casero |
| I | `pruebas.fuera_de_ruta_e_inventario()` | 5 | Solicitudes de inventario del casero |
| A | `pruebas.asignados()` | 4 | Solo se vende/cobra a clientes de la ruta de hoy |
| T | `pruebas.furgones()` | 8 | Furgón con 2 trabajadores, ruta compartida, máximo 2 |
| AU | `pruebas.auditoria()` | 2 | Ventas y pagos quedan en la auditoría |
| | **Total** | **68** | |

## Integridad: invariantes y cómo se prueban

| Invariante | Mecanismo | Prueba |
|---|---|---|
| Saldo de la venta = total − pagos; nunca negativo | `registrar_pago` en una transacción + trigger `trigger_actualizar_saldo`; `check (saldo_pendiente >= 0)` | P-01 a P-04, P-12; P-15 (30 pagos parciales, repetidos y excesivos: 0 diferencias) |
| Abono a la deuda más antigua primero (FIFO) | `registrar_pago` reparte por fecha de compra | P-03, P-12; A-03 en el celular |
| Todo o nada | Cada venta/pago es una sola transacción en el servidor | P-14: falla inyectada en la 2ª parte de un abono → 0 pagos y saldos sin cambio (RNF-INT-02) |
| No pagar dos veces la misma deuda | Validación de deuda dentro de la transacción | P-13: pago de $50.000 dos veces sobre deuda de $50.000 → el 2º se rechaza (AC-PAG-01) |
| Cobros simultáneos no se pisan | `select … for update` sobre las ventas con deuda en `registrar_pago` (bloquea las filas hasta terminar) | Por diseño (revisado en `20261125230000_furgon_dos_trabajadores.sql`) |
| Stock nunca negativo | `check (cantidad >= 0)` en `inventario_stock` + validación en `registrar_venta` | V-04 (pide 6 con 5 en el furgón → rechazado), V-12 |
| Reintentos sin duplicar (sin conexión) | Cada acción lleva un id del teléfono; `ejecutar_accion_offline` guarda el id y no la aplica dos veces | A-05: el pago hecho en modo avión se subió **una sola vez** (verificado en la base: saldo $24.000 → $4.000) |

## Evidencia
- `pruebas_todas.csv`: resultado de `select * from pruebas.todas();` (68 filas, todas PASA)
- `resumen_68_pasa.png`: captura del resumen `PASA | 68`
- Fecha de ejecución: 13-12-2026
