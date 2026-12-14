-- Santa Teresita: permisos para las Edge Functions (rol service_role) en proyectos nuevos (DEF-10).
-- login-rut y gestionar-trabajador usan la clave de servicio para leer "perfiles" y administrar cuentas.
-- En un proyecto de Supabase nuevo ese rol puede no tener permisos sobre las tablas creadas por SQL:
-- la consulta del perfil vuelve vacía y el inicio de sesión responde "RUT o contraseña incorrectos"
-- aunque la contraseña esté bien. La clave de servicio nunca está en la app; solo dentro de Supabase.
-- Se puede correr más de una vez.

grant usage on schema public to service_role;
grant all on all tables in schema public to service_role;
grant all on all sequences in schema public to service_role;
grant execute on all functions in schema public to service_role;

alter default privileges in schema public grant all on tables to service_role;
alter default privileges in schema public grant all on sequences to service_role;
alter default privileges in schema public grant execute on functions to service_role;
