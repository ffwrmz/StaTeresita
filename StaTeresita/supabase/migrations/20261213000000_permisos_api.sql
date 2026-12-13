-- Santa Teresita: permisos de la API para los usuarios de la app (DEF-10, despliegue en limpio).
-- En un proyecto de Supabase nuevo, las tablas creadas por SQL pueden quedar sin permisos para el rol
-- "authenticated" (la app y las pruebas con "set role authenticated" fallan con "permission denied").
-- Aquí se dan los permisos de tabla; QUÉ filas ve o cambia cada usuario lo siguen decidiendo las reglas RLS.
-- Va al final para cubrir todas las tablas. Se puede correr más de una vez.

grant usage on schema public to anon, authenticated;

grant select, insert, update, delete on all tables in schema public to authenticated;
grant usage, select on all sequences in schema public to authenticated;
grant execute on all functions in schema public to authenticated;

-- Tablas y funciones que se creen después con el mismo dueño
alter default privileges in schema public grant select, insert, update, delete on tables to authenticated;
alter default privileges in schema public grant usage, select on sequences to authenticated;
alter default privileges in schema public grant execute on functions to authenticated;

-- Las funciones internas siguen cerradas (no se exponen a la app)
do $$ begin
  if to_regprocedure('public._auditar()') is not null then
    revoke all on function public._auditar() from public, anon, authenticated;
  end if;
end $$;
