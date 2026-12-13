-- Santa Teresita: tablas base (creadas a mano al inicio del proyecto; exportadas desde Supabase el 2026-12-12).
-- Es la PRIMERA migración: las siguientes agregan columnas, reglas y funciones encima.
-- La llave clientes.direccion_id -> direcciones la agrega 20261109135000_zonas.sql (ahí se crea direcciones).

create extension if not exists "uuid-ossp" with schema extensions;

create table if not exists public.perfiles (
  id uuid not null,
  nombre text not null,
  rol character varying(20) not null,
  creado_en timestamp with time zone default now(),
  activo boolean not null default true,
  telefono character varying,
  rut text,
  puede_vender boolean not null default true,
  puede_cobrar boolean not null default true,
  puede_crear_clientes boolean not null default true,
  descuento_max numeric,
  descuento_max_monto numeric,
  puede_descontar boolean not null default true,
  tipo_venta text not null default 'ambas',
  constraint perfiles_pkey primary key (id),
  constraint perfiles_id_fkey foreign key (id) references auth.users(id) on delete cascade,
  constraint perfiles_rol_check check (rol in ('dueno', 'vendedor', 'cliente')),
  constraint perfiles_descuento_max_check check (descuento_max >= 0 and descuento_max <= 100),
  constraint perfiles_descuento_max_monto_check check (descuento_max_monto >= 0),
  constraint perfiles_tipo_venta_check check (tipo_venta in ('ambas', 'contado', 'credito'))
);

create table if not exists public.clientes (
  id uuid not null default uuid_generate_v4(),
  usuario_id uuid,
  nombre text not null,
  telefono character varying(20) not null,
  direccion text,
  creado_por uuid not null,
  creado_en timestamp with time zone default now(),
  rut character varying(15) not null,
  direccion_id uuid,
  constraint clientes_pkey primary key (id),
  constraint clientes_rut_key unique (rut),
  constraint clientes_creado_por_fkey foreign key (creado_por) references auth.users(id),
  constraint clientes_usuario_id_fkey foreign key (usuario_id) references auth.users(id) on delete set null,
  constraint telefono_formato check (telefono = '' or telefono ~ '^569[0-9]{8}$')
);

create table if not exists public.ventas_pedidos (
  id uuid not null default uuid_generate_v4(),
  cliente_id uuid not null,
  vendedor_id uuid not null,
  monto_total numeric(12,2) not null,
  saldo_pendiente numeric(12,2) not null,
  estado_pago character varying(20) default 'pendiente',
  fecha_venta timestamp with time zone default now(),
  creado_en timestamp with time zone default now(),
  descripcion text,
  descuento_tipo text not null default 'ninguno',
  descuento_valor numeric not null default 0,
  descuento_monto numeric not null default 0,
  registrado_por uuid,
  acompanante_id uuid,
  constraint ventas_pedidos_pkey primary key (id),
  constraint ventas_pedidos_cliente_id_fkey foreign key (cliente_id) references public.clientes(id) on delete cascade,
  constraint fk_vendedor_perfil foreign key (vendedor_id) references public.perfiles(id),
  constraint ventas_pedidos_registrado_por_fkey foreign key (registrado_por) references auth.users(id),
  constraint ventas_pedidos_acompanante_id_fkey foreign key (acompanante_id) references auth.users(id),
  constraint ventas_pedidos_estado_pago_check check (estado_pago in ('pendiente', 'pagada', 'anulada')),
  constraint ventas_pedidos_monto_total_check check (monto_total > 0),
  constraint ventas_pedidos_saldo_pendiente_check check (saldo_pendiente >= 0)
);

create table if not exists public.pagos (
  id uuid not null default uuid_generate_v4(),
  venta_pedido_id uuid not null,
  cobrador_id uuid not null,
  monto_abonado numeric(12,2) not null,
  metodo_pago character varying(30) default 'efectivo',
  fecha_pago timestamp with time zone default now(),
  creado_en timestamp with time zone default now(),
  registrado_por uuid,
  acompanante_id uuid,
  constraint pagos_pkey primary key (id),
  constraint pagos_venta_pedido_id_fkey foreign key (venta_pedido_id) references public.ventas_pedidos(id) on delete cascade,
  constraint pagos_cobrador_id_fkey foreign key (cobrador_id) references auth.users(id),
  constraint pagos_registrado_por_fkey foreign key (registrado_por) references auth.users(id),
  constraint pagos_acompanante_id_fkey foreign key (acompanante_id) references auth.users(id),
  constraint pagos_metodo_valido check (metodo_pago in ('efectivo', 'transferencia')),
  constraint pagos_monto_abonado_check check (monto_abonado > 0)
);

create table if not exists public.auditoria_movimientos (
  id uuid not null default uuid_generate_v4(),
  tabla_afectada character varying(50) not null,
  registro_id uuid not null,
  accion character varying(20) not null,
  usuario_id uuid,
  datos_anteriores jsonb,
  datos_nuevos jsonb,
  fecha timestamp with time zone default now(),
  constraint auditoria_movimientos_pkey primary key (id),
  constraint auditoria_movimientos_usuario_id_fkey foreign key (usuario_id) references auth.users(id),
  constraint auditoria_movimientos_accion_check check (accion in ('INSERT', 'UPDATE', 'DELETE'))
);

alter table public.perfiles enable row level security;
alter table public.clientes enable row level security;
alter table public.ventas_pedidos enable row level security;
alter table public.pagos enable row level security;
alter table public.auditoria_movimientos enable row level security;

