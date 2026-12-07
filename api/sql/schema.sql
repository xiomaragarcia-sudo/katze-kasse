-- Katze Kasse - esquema de base de datos (PostgreSQL / Supabase)

create table if not exists categorias (
  id        serial primary key,
  nombre    varchar(50) not null,
  icono     varchar(40) not null default 'category',
  color     varchar(9)  not null default '#F2A65A',
  tipo      varchar(10) not null check (tipo in ('gasto','ingreso')),
  creado_en timestamptz not null default now()
);

create table if not exists metas (
  id             serial primary key,
  nombre         varchar(80) not null,
  icono          varchar(40) not null default 'savings',
  monto_objetivo numeric(12,2) not null check (monto_objetivo > 0),
  fecha_limite   date,
  creado_en      timestamptz not null default now()
);

create table if not exists movimientos (
  id           serial primary key,
  tipo         varchar(10) not null check (tipo in ('ingreso','gasto','ahorro')),
  monto        numeric(12,2) not null check (monto > 0),
  categoria_id int references categorias(id) on delete set null,
  meta_id      int references metas(id) on delete cascade,
  nota         varchar(200),
  fecha        timestamptz not null default now(),
  creado_en    timestamptz not null default now(),
  constraint ahorro_con_meta check (tipo <> 'ahorro' or meta_id is not null)
);

create index if not exists idx_mov_fecha on movimientos(fecha);
create index if not exists idx_mov_categoria on movimientos(categoria_id);
create index if not exists idx_mov_meta on movimientos(meta_id);
