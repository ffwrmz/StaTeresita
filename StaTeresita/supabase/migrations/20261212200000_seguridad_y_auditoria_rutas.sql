-- =====================================================================
-- Santa Teresita: cierre de seguridad y auditoría de rutas (Semana 16)
-- 1) Ventas y pagos solo se registran por las funciones registrar_venta / registrar_pago
--    (que revisan ruta asignada, stock, permisos y descuentos). Se quita la inserción directa.
-- 2) Los cambios de jornadas y ruta_paradas quedan en auditoria_movimientos (RNF-AUD-02).
-- Supabase > SQL Editor > Run. Se puede correr más de una vez.
-- Después: select resultado, count(*) from pruebas.todas() group by 1;  (deben seguir 68 PASA)
-- =====================================================================

-- 1) Sin inserción directa en ventas_pedidos ni pagos desde la app
--    (las funciones SECURITY DEFINER no necesitan estas reglas para insertar)
drop policy if exists "Registro de ventas" on public.ventas_pedidos;
drop policy if exists "Registro de pagos" on public.pagos;
-- Regla antigua sin uso: la auditoría la escriben los triggers (SECURITY DEFINER), no la app
drop policy if exists "Registro de auditoría" on public.auditoria_movimientos;
-- Duplicada con aud_leer_dueno
drop policy if exists "Dueño lee auditoría" on public.auditoria_movimientos;

-- 2) Auditoría de rutas
drop trigger if exists auditar on public.jornadas;
create trigger auditar after insert or update or delete on public.jornadas
  for each row execute function public._auditar();
drop trigger if exists auditar on public.ruta_paradas;
create trigger auditar after insert or update or delete on public.ruta_paradas
  for each row execute function public._auditar();

