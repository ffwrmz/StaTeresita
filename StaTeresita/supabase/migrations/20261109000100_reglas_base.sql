-- Santa Teresita: reglas base de perfiles, clientes, ventas_pedidos, pagos y auditoria_movimientos
-- (creadas a mano al inicio del proyecto; exportadas desde Supabase el 2026-12-12).
-- Va justo después de 20261109000000_esquema_base.sql. Se puede correr más de una vez.
-- No incluye lo que ya crean migraciones posteriores: auditoría por triggers (_auditar, aud_leer_dueno)
-- en 20261125241000_auditoria.sql y normalización del RUT en 20261124210000_normalizar_rut.sql.

-- ---------------------------------------------------------------------
-- 1) Rol del usuario conectado (lo usan todas las reglas). Solo cuentan usuarios activos.
-- ---------------------------------------------------------------------
create or replace function public.get_rol_usuario()
returns text
language sql stable security definer
set search_path to 'public'
as $function$
  select rol from public.perfiles where id = auth.uid() and activo;
$function$;

-- ---------------------------------------------------------------------
-- 2) Al registrar un pago, baja el saldo de la venta y la marca 'pagada' si llega a 0
-- ---------------------------------------------------------------------
create or replace function public.actualizar_saldo_venta()
returns trigger
language plpgsql security definer
set search_path to 'public'
as $function$
begin
  update ventas_pedidos
     set saldo_pendiente = saldo_pendiente - new.monto_abonado,
         estado_pago = case when saldo_pendiente - new.monto_abonado <= 0 then 'pagada' else estado_pago end
   where id = new.venta_pedido_id;
  return new;
end $function$;

drop trigger if exists trigger_actualizar_saldo on public.pagos;
create trigger trigger_actualizar_saldo after insert on public.pagos
  for each row execute function public.actualizar_saldo_venta();

-- ---------------------------------------------------------------------
-- 3) Reglas de acceso (RLS)
-- ---------------------------------------------------------------------

-- perfiles (trabajadores)
drop policy if exists "Permitir lectura de perfil propio" on public.perfiles;
create policy "Permitir lectura de perfil propio" on public.perfiles
  for select to public using (auth.uid() = id);
drop policy if exists "perfiles_dueno_leer" on public.perfiles;
create policy "perfiles_dueno_leer" on public.perfiles
  for select to authenticated using (get_rol_usuario() = 'dueno');
drop policy if exists "perfiles_vendedor_leer_equipo" on public.perfiles;
create policy "perfiles_vendedor_leer_equipo" on public.perfiles
  for select to authenticated using (get_rol_usuario() = 'vendedor' and rol in ('dueno', 'vendedor'));
drop policy if exists "perfiles_dueno_modificar" on public.perfiles;
create policy "perfiles_dueno_modificar" on public.perfiles
  for update to authenticated using (get_rol_usuario() = 'dueno') with check (get_rol_usuario() = 'dueno');

-- clientes
drop policy if exists "Lectura de clientes según rol" on public.clientes;
create policy "Lectura de clientes según rol" on public.clientes
  for select to authenticated using (get_rol_usuario() in ('dueno', 'vendedor') or auth.uid() = usuario_id);
drop policy if exists "Registro de clientes" on public.clientes;
create policy "Registro de clientes" on public.clientes
  for insert to authenticated with check (get_rol_usuario() in ('dueno', 'vendedor'));
drop policy if exists "Dueño modifica clientes" on public.clientes;
create policy "Dueño modifica clientes" on public.clientes
  for update to authenticated using (get_rol_usuario() = 'dueno');
drop policy if exists "Dueño elimina clientes" on public.clientes;
create policy "Dueño elimina clientes" on public.clientes
  for delete to authenticated using (get_rol_usuario() = 'dueno');

-- ventas_pedidos
drop policy if exists "Lectura de ventas según rol" on public.ventas_pedidos;
create policy "Lectura de ventas según rol" on public.ventas_pedidos
  for select to authenticated using (
    get_rol_usuario() in ('dueno', 'vendedor')
    or auth.uid() in (select c.usuario_id from clientes c where c.id = ventas_pedidos.cliente_id));
drop policy if exists "Registro de ventas" on public.ventas_pedidos;
create policy "Registro de ventas" on public.ventas_pedidos
  for insert to authenticated with check (get_rol_usuario() in ('dueno', 'vendedor'));
drop policy if exists "Dueño modifica ventas" on public.ventas_pedidos;
create policy "Dueño modifica ventas" on public.ventas_pedidos
  for update to authenticated using (get_rol_usuario() = 'dueno');
drop policy if exists "Dueño elimina ventas" on public.ventas_pedidos;
create policy "Dueño elimina ventas" on public.ventas_pedidos
  for delete to authenticated using (get_rol_usuario() = 'dueno');

-- pagos
drop policy if exists "Lectura de pagos según rol" on public.pagos;
create policy "Lectura de pagos según rol" on public.pagos
  for select to authenticated using (
    get_rol_usuario() in ('dueno', 'vendedor')
    or auth.uid() in (select c.usuario_id from clientes c join ventas_pedidos v on v.cliente_id = c.id
                      where v.id = pagos.venta_pedido_id));
drop policy if exists "Registro de pagos" on public.pagos;
create policy "Registro de pagos" on public.pagos
  for insert to authenticated with check (get_rol_usuario() in ('dueno', 'vendedor'));
drop policy if exists "Dueño modifica pagos" on public.pagos;
create policy "Dueño modifica pagos" on public.pagos
  for update to authenticated using (get_rol_usuario() = 'dueno');

-- auditoria_movimientos (la lectura del gerente la agrega también 20261125241000_auditoria.sql)
drop policy if exists "Dueño lee auditoría" on public.auditoria_movimientos;
create policy "Dueño lee auditoría" on public.auditoria_movimientos
  for select to authenticated using (get_rol_usuario() = 'dueno');
drop policy if exists "Registro de auditoría" on public.auditoria_movimientos;
create policy "Registro de auditoría" on public.auditoria_movimientos
  for insert to authenticated with check (auth.uid() = usuario_id);

