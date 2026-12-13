-- Santa Teresita: responsable de cada furgón (parte de esquema de supabase/04_asignar_furgon.sql).
-- La asignación de un furgón a una persona se hace desde la app (Inventario), no aquí.

alter table public.ubicaciones_inventario
  add column if not exists responsable_id uuid references auth.users(id);

create unique index if not exists un_furgon_por_responsable
  on public.ubicaciones_inventario (responsable_id)
  where tipo = 'furgon' and activo and responsable_id is not null;
