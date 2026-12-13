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

## Evidencia
- `pruebas_todas.csv`: [Pegar: exportar el resultado de `select * from pruebas.todas();` con el botón de descarga CSV del SQL Editor]
- `resumen_68_pasa.png`: [Pegar: captura del resumen `PASA | 68`]
- Fecha de ejecución: [Completar]
