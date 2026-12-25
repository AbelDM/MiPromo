-- ============================================================================
-- MiPromo — Esquema relacional base y Row Level Security (RLS) para Supabase
-- Jerarquía obligatoria: Colegio > Año > Promoción > Secciones
-- Autor: Abel Daza
-- ============================================================================

-- Extensión para UUIDs (habilitada por defecto en Supabase)
create extension if not exists pgcrypto;

-- Esquema privado (no expuesto por PostgREST) para funciones auxiliares de RLS
create schema if not exists private;

-- ============================================================================
-- 1. TABLAS PRINCIPALES
-- ============================================================================

-- 1.1 Colegios
create table if not exists public.colegios (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  ciudad text not null,
  logo_url text,
  verificado boolean not null default false,
  created_at timestamptz not null default now()
);

-- 1.2 Promociones (Colegio > Año > Promoción)
create table if not exists public.promociones (
  id uuid primary key default gen_random_uuid(),
  colegio_id uuid not null references public.colegios(id) on delete cascade,
  anio_egreso integer not null check (anio_egreso between 1940 and 2100),
  nombre_promo text not null,
  himno_o_cancion text,
  foto_portada_url text,
  created_at timestamptz not null default now(),
  unique (colegio_id, anio_egreso)
);

-- 1.3 Usuarios (enlazado 1:1 con auth.users de Supabase)
create table if not exists public.usuarios (
  id uuid primary key references auth.users(id) on delete cascade,
  nombre_completo text not null,
  correo text not null unique,
  foto_actual_url text,
  foto_escolar_url text,
  ciudad_actual text,
  ocupacion text,
  telefono_publico text,
  whatsapp text,
  estado_verificacion text not null default 'pendiente'
    check (estado_verificacion in ('pendiente', 'aprobado', 'rechazado')),
  -- Controles de privacidad por diseño
  mostrar_ocupacion boolean not null default true,
  mostrar_ciudad boolean not null default true,
  mostrar_whatsapp boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 1.4 Secciones (Promoción > Secciones, ej. 5to "A")
create table if not exists public.secciones (
  id uuid primary key default gen_random_uuid(),
  promocion_id uuid not null references public.promociones(id) on delete cascade,
  nombre_seccion text not null,
  tutor_nombre text,
  delegado_user_id uuid references public.usuarios(id) on delete set null,
  created_at timestamptz not null default now(),
  unique (promocion_id, nombre_seccion)
);

-- 1.5 Miembros de sección y rol (delegado / miembro)
create table if not exists public.miembros_seccion (
  id uuid primary key default gen_random_uuid(),
  usuario_id uuid not null references public.usuarios(id) on delete cascade,
  seccion_id uuid not null references public.secciones(id) on delete cascade,
  rol text not null default 'miembro'
    check (rol in ('delegado', 'miembro')),
  created_at timestamptz not null default now(),
  unique (usuario_id, seccion_id)
);

-- 1.6 Eventos / Reencuentros
create table if not exists public.eventos (
  id uuid primary key default gen_random_uuid(),
  promocion_id uuid not null references public.promociones(id) on delete cascade,
  seccion_id uuid references public.secciones(id) on delete set null,
  titulo text not null,
  fecha timestamptz not null,
  lugar text not null,
  descripcion text not null default '',
  creado_por uuid not null references public.usuarios(id) on delete cascade,
  created_at timestamptz not null default now()
);

-- 1.7 Asistencia a eventos (Voy / Tal vez / No puedo)
create table if not exists public.asistencia_eventos (
  id uuid primary key default gen_random_uuid(),
  evento_id uuid not null references public.eventos(id) on delete cascade,
  usuario_id uuid not null references public.usuarios(id) on delete cascade,
  estado text not null check (estado in ('voy', 'tal_vez', 'no_puedo')),
  updated_at timestamptz not null default now(),
  unique (evento_id, usuario_id)
);

-- 1.8 Galería de recuerdos
create table if not exists public.galeria_recuerdos (
  id uuid primary key default gen_random_uuid(),
  promocion_id uuid not null references public.promociones(id) on delete cascade,
  seccion_id uuid references public.secciones(id) on delete set null,
  usuario_id uuid not null references public.usuarios(id) on delete cascade,
  imagen_url text not null,
  categoria text not null check (categoria in ('epoca_escolar', 'reencuentros')),
  descripcion_corta text not null,
  anio_foto integer not null check (anio_foto between 1940 and 2100),
  created_at timestamptz not null default now()
);

-- ============================================================================
-- 2. ÍNDICES PARA CLAVES FORÁNEAS Y CONSULTAS RLS
-- ============================================================================

create index if not exists idx_promociones_colegio_id
  on public.promociones (colegio_id);

create index if not exists idx_secciones_promocion_id
  on public.secciones (promocion_id);

create index if not exists idx_secciones_delegado_user_id
  on public.secciones (delegado_user_id);

create index if not exists idx_miembros_seccion_usuario_id
  on public.miembros_seccion (usuario_id);

create index if not exists idx_miembros_seccion_seccion_id
  on public.miembros_seccion (seccion_id);

create index if not exists idx_eventos_promocion_fecha
  on public.eventos (promocion_id, fecha);

create index if not exists idx_asistencia_eventos_evento_id
  on public.asistencia_eventos (evento_id);

create index if not exists idx_asistencia_eventos_usuario_id
  on public.asistencia_eventos (usuario_id);

create index if not exists idx_galeria_promocion_categoria
  on public.galeria_recuerdos (promocion_id, categoria, created_at desc);

create index if not exists idx_usuarios_estado_verificacion
  on public.usuarios (estado_verificacion);

-- ============================================================================
-- 3. FUNCIONES AUXILIARES DE SEGURIDAD (SECURITY DEFINER EN ESQUEMA PRIVADO)
-- ============================================================================

-- Verifica si el usuario autenticado es miembro APROBADO de una promoción
create or replace function private.es_miembro_aprobado_de_promocion(p_promocion_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.miembros_seccion ms
    join public.secciones s on s.id = ms.seccion_id
    join public.usuarios u on u.id = ms.usuario_id
    where s.promocion_id = p_promocion_id
      and ms.usuario_id = (select auth.uid())
      and u.estado_verificacion = 'aprobado'
  );
$$;

-- Verifica si el usuario autenticado es DELEGADO aprobado de una sección
create or replace function private.es_delegado_de_seccion(p_seccion_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.miembros_seccion ms
    join public.usuarios u on u.id = ms.usuario_id
    where ms.seccion_id = p_seccion_id
      and ms.usuario_id = (select auth.uid())
      and ms.rol = 'delegado'
      and u.estado_verificacion = 'aprobado'
  );
$$;

-- Verifica si el usuario autenticado es DELEGADO aprobado de alguna sección de la promoción
create or replace function private.es_delegado_de_promocion(p_promocion_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.miembros_seccion ms
    join public.secciones s on s.id = ms.seccion_id
    join public.usuarios u on u.id = ms.usuario_id
    where s.promocion_id = p_promocion_id
      and ms.usuario_id = (select auth.uid())
      and ms.rol = 'delegado'
      and u.estado_verificacion = 'aprobado'
  );
$$;

-- Verifica si el usuario autenticado comparte promoción con otro usuario
-- (o es delegado de la sección de un usuario pendiente)
create or replace function private.puede_ver_usuario(p_target_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    p_target_user_id = (select auth.uid())
    or exists (
      -- Compañeros aprobados de la misma promoción
      select 1
      from public.miembros_seccion ms_me
      join public.secciones s_me on s_me.id = ms_me.seccion_id
      join public.usuarios u_me on u_me.id = ms_me.usuario_id
      join public.miembros_seccion ms_other on ms_other.usuario_id = p_target_user_id
      join public.secciones s_other on s_other.id = ms_other.seccion_id
      join public.usuarios u_other on u_other.id = ms_other.usuario_id
      where ms_me.usuario_id = (select auth.uid())
        and u_me.estado_verificacion = 'aprobado'
        and s_me.promocion_id = s_other.promocion_id
        and (
          u_other.estado_verificacion = 'aprobado'
          or (ms_me.rol = 'delegado' and ms_me.seccion_id = ms_other.seccion_id)
        )
    );
$$;

-- Permisos estrictos: solo usuarios autenticados vía políticas RLS
revoke all on schema private from public;
grant usage on schema private to authenticated;
revoke execute on all functions in schema private from public, anon;
grant execute on all functions in schema private to authenticated;

-- ============================================================================
-- 4. ROW LEVEL SECURITY (RLS) EN TODAS LAS TABLAS
-- ============================================================================

alter table public.colegios enable row level security;
alter table public.promociones enable row level security;
alter table public.secciones enable row level security;
alter table public.usuarios enable row level security;
alter table public.miembros_seccion enable row level security;
alter table public.eventos enable row level security;
alter table public.asistencia_eventos enable row level security;
alter table public.galeria_recuerdos enable row level security;

-- ---- COLEGIOS ----
-- Catálogo visible para usuarios autenticados durante el onboarding
create policy colegios_select_authenticated
  on public.colegios for select
  to authenticated
  using (true);

create policy colegios_insert_authenticated
  on public.colegios for insert
  to authenticated
  with check (true);

-- ---- PROMOCIONES ----
-- Solo miembros aprobados de la promoción pueden consultar sus detalles
create policy promociones_select_members
  on public.promociones for select
  to authenticated
  using ((select private.es_miembro_aprobado_de_promocion(id)));

create policy promociones_insert_authenticated
  on public.promociones for insert
  to authenticated
  with check (true);

create policy promociones_update_delegado
  on public.promociones for update
  to authenticated
  using ((select private.es_delegado_de_promocion(id)))
  with check ((select private.es_delegado_de_promocion(id)));

-- ---- SECCIONES ----
create policy secciones_select_members
  on public.secciones for select
  to authenticated
  using ((select private.es_miembro_aprobado_de_promocion(promocion_id)));

create policy secciones_insert_authenticated
  on public.secciones for insert
  to authenticated
  with check (true);

create policy secciones_update_delegado
  on public.secciones for update
  to authenticated
  using ((select private.es_delegado_de_seccion(id)))
  with check ((select private.es_delegado_de_seccion(id)));

-- ---- USUARIOS ----
create policy usuarios_select_same_promo
  on public.usuarios for select
  to authenticated
  using ((select private.puede_ver_usuario(id)));

create policy usuarios_insert_self
  on public.usuarios for insert
  to authenticated
  with check (id = (select auth.uid()));

create policy usuarios_update_self
  on public.usuarios for update
  to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- Un delegado puede aprobar o rechazar solicitudes de su sección
create policy usuarios_update_by_delegado
  on public.usuarios for update
  to authenticated
  using (
    exists (
      select 1
      from public.miembros_seccion ms_target
      where ms_target.usuario_id = public.usuarios.id
        and (select private.es_delegado_de_seccion(ms_target.seccion_id))
    )
  );

-- ---- MIEMBROS_SECCION ----
create policy miembros_select_same_promo
  on public.miembros_seccion for select
  to authenticated
  using (
    usuario_id = (select auth.uid())
    or exists (
      select 1
      from public.secciones s
      where s.id = seccion_id
        and (select private.es_miembro_aprobado_de_promocion(s.promocion_id))
    )
  );

create policy miembros_insert_self
  on public.miembros_seccion for insert
  to authenticated
  with check (usuario_id = (select auth.uid()));

-- ---- EVENTOS ----
create policy eventos_select_members
  on public.eventos for select
  to authenticated
  using ((select private.es_miembro_aprobado_de_promocion(promocion_id)));

create policy eventos_insert_members
  on public.eventos for insert
  to authenticated
  with check (
    creado_por = (select auth.uid())
    and (select private.es_miembro_aprobado_de_promocion(promocion_id))
  );

create policy eventos_update_creator_or_delegado
  on public.eventos for update
  to authenticated
  using (
    creado_por = (select auth.uid())
    or (select private.es_delegado_de_promocion(promocion_id))
  );

-- ---- ASISTENCIA_EVENTOS ----
create policy asistencia_select_members
  on public.asistencia_eventos for select
  to authenticated
  using (
    exists (
      select 1
      from public.eventos e
      where e.id = evento_id
        and (select private.es_miembro_aprobado_de_promocion(e.promocion_id))
    )
  );

create policy asistencia_upsert_self
  on public.asistencia_eventos for insert
  to authenticated
  with check (
    usuario_id = (select auth.uid())
    and exists (
      select 1
      from public.eventos e
      where e.id = evento_id
        and (select private.es_miembro_aprobado_de_promocion(e.promocion_id))
    )
  );

create policy asistencia_update_self
  on public.asistencia_eventos for update
  to authenticated
  using (usuario_id = (select auth.uid()))
  with check (usuario_id = (select auth.uid()));

-- ---- GALERIA_RECUERDOS ----
create policy galeria_select_members
  on public.galeria_recuerdos for select
  to authenticated
  using ((select private.es_miembro_aprobado_de_promocion(promocion_id)));

create policy galeria_insert_members
  on public.galeria_recuerdos for insert
  to authenticated
  with check (
    usuario_id = (select auth.uid())
    and (select private.es_miembro_aprobado_de_promocion(promocion_id))
  );

create policy galeria_delete_owner_or_delegado
  on public.galeria_recuerdos for delete
  to authenticated
  using (
    usuario_id = (select auth.uid())
    or (select private.es_delegado_de_promocion(promocion_id))
  );

-- ============================================================================
-- 5. STORAGE PRIVADO PARA FOTOS DE RECUERDOS Y PERFILES (OPCIONAL)
-- ============================================================================
insert into storage.buckets (id, name, public)
values ('recuerdos', 'recuerdos', false)
on conflict (id) do nothing;

create policy storage_recuerdos_select
  on storage.objects for select
  to authenticated
  using (bucket_id = 'recuerdos');

create policy storage_recuerdos_insert
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'recuerdos'
    and owner = (select auth.uid())
  );
