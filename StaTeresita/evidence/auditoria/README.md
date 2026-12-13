# Auditoría (RNF-AUD-02)

**Escenario:** el gerente edita el perfil de un trabajador y modifica una ruta.
**Medida:** 100 % de los cambios guardan usuario, fecha y estado previo.
**Método:** consulta SQL a la tabla de auditoría después de hacer los cambios en la app.

## Pasos
1. En la app, como gerente: cambiar un permiso de un casero en **Ajustes** y asignar un cliente en **Asignar clientes**.
2. En Supabase > SQL Editor:
```sql
select tabla_afectada, accion, usuario_id, fecha,
       datos_anteriores is not null as tiene_antes
from auditoria_movimientos
where tabla_afectada in ('perfiles', 'jornadas', 'ruta_paradas')
order by fecha desc limit 10;
```

## Resultado
- Fecha: 13-12-2026
- Captura `auditoria.png`
- CSV `auditoria.csv`
- Cumple: sí. Todas las filas tienen usuario y fecha; los UPDATE de `perfiles` tienen `tiene_antes = true`.
