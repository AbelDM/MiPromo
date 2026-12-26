-- ============================================================================
-- MiPromo v2.0 — Migración SQL (ya aplicada en el proyecto Supabase)
-- Incluye: rol_global, Colegio detallado + redes sociales, Promociones con logo
-- y rango de años, Secciones con grupo WhatsApp y tabla publicaciones (Muros) + RLS.
-- ============================================================================

-- 1. USUARIOS: rol_global ('usuario' | 'admin')
alter table public.usuarios
  add column if not exists rol_global text not null default 'usuario'
  check (rol_global in ('usuario', 'admin'));

update public.usuarios
set rol_global = 'admin'
where es_admin = true or correo = 'admin@mipromo.pe';

create or replace function private.es_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.usuarios u
    where u.id = (select auth.uid())
      and (u.rol_global = 'admin' or u.es_admin = true)
  );
$$;

create or replace function private.es_miembro_aprobado_de_seccion(p_seccion_id uuid)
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
      and u.estado_verificacion = 'aprobado'
  );
$$;

create or replace function private.es_miembro_aprobado_de_colegio(p_colegio_id uuid)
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
    join public.promociones p on p.id = s.promocion_id
    join public.usuarios u on u.id = ms.usuario_id
    where p.colegio_id = p_colegio_id
      and ms.usuario_id = (select auth.uid())
      and u.estado_verificacion = 'aprobado'
  );
$$;

revoke execute on function private.es_miembro_aprobado_de_seccion(uuid) from public, anon;
grant execute on function private.es_miembro_aprobado_de_seccion(uuid) to authenticated;
revoke execute on function private.es_miembro_aprobado_de_colegio(uuid) from public, anon;
grant execute on function private.es_miembro_aprobado_de_colegio(uuid) to authenticated;

-- 2. COLEGIOS: ficha detallada + redes sociales
alter table public.colegios
  add column if not exists descripcion text,
  add column if not exists direccion text,
  add column if not exists anio_fundacion integer check (anio_fundacion is null or anio_fundacion between 1500 and 2100),
  add column if not exists telefono text,
  add column if not exists correo_contacto text,
  add column if not exists facebook_url text,
  add column if not exists instagram_url text,
  add column if not exists tiktok_url text,
  add column if not exists youtube_url text,
  add column if not exists web_url text;

drop policy if exists colegios_insert_authenticated on public.colegios;
drop policy if exists colegios_insert_admin on public.colegios;
create policy colegios_insert_admin
  on public.colegios for insert
  to authenticated
  with check ((select private.es_admin()));

drop policy if exists colegios_update_admin on public.colegios;
create policy colegios_update_admin
  on public.colegios for update
  to authenticated
  using ((select private.es_admin()))
  with check ((select private.es_admin()));

-- 3. PROMOCIONES: logo y rango de años
alter table public.promociones
  add column if not exists logo_url text,
  add column if not exists anio_inicio integer check (anio_inicio is null or anio_inicio between 1930 and 2100);

drop policy if exists promociones_update_admin on public.promociones;
create policy promociones_update_admin
  on public.promociones for update
  to authenticated
  using ((select private.es_admin()))
  with check ((select private.es_admin()));

-- 4. SECCIONES: enlace de grupo WhatsApp
alter table public.secciones
  add column if not exists whatsapp_group_url text;

-- 5. PUBLICACIONES (Muros en 3 niveles)
create table if not exists public.publicaciones (
  id uuid primary key default gen_random_uuid(),
  colegio_id uuid not null references public.colegios(id) on delete cascade,
  promocion_id uuid references public.promociones(id) on delete cascade,
  seccion_id uuid references public.secciones(id) on delete cascade,
  usuario_id uuid not null references public.usuarios(id) on delete cascade,
  alcance text not null check (alcance in ('colegio', 'promocion', 'seccion')),
  tipo text not null default 'publicacion' check (tipo in ('publicacion', 'anuncio')),
  es_fijado boolean not null default false,
  contenido text not null,
  imagen_url text,
  created_at timestamptz not null default now()
);

create index if not exists idx_publicaciones_colegio_alcance
  on public.publicaciones (colegio_id, alcance, es_fijado desc, created_at desc);

create index if not exists idx_publicaciones_promocion
  on public.publicaciones (promocion_id, es_fijado desc, created_at desc);

create index if not exists idx_publicaciones_seccion
  on public.publicaciones (seccion_id, es_fijado desc, created_at desc);

create index if not exists idx_publicaciones_usuario_id
  on public.publicaciones (usuario_id);

alter table public.publicaciones enable row level security;

drop policy if exists publicaciones_select_policy on public.publicaciones;
create policy publicaciones_select_policy
  on public.publicaciones for select
  to authenticated
  using (
    (select private.es_admin())
    or (
      alcance = 'seccion'
      and seccion_id is not null
      and (select private.es_miembro_aprobado_de_seccion(seccion_id))
    )
    or (
      alcance in ('colegio', 'promocion')
      and (select private.es_miembro_aprobado_de_colegio(colegio_id))
    )
  );

drop policy if exists publicaciones_insert_policy on public.publicaciones;
create policy publicaciones_insert_policy
  on public.publicaciones for insert
  to authenticated
  with check (
    usuario_id = (select auth.uid())
    and (
      (select private.es_admin())
      or (
        (
          (alcance = 'seccion' and seccion_id is not null and (select private.es_miembro_aprobado_de_seccion(seccion_id)))
          or (alcance in ('colegio', 'promocion') and (select private.es_miembro_aprobado_de_colegio(colegio_id)))
        )
        and (
          (tipo = 'publicacion' and es_fijado = false)
          or (seccion_id is not null and (select private.es_delegado_de_seccion(seccion_id)))
          or (promocion_id is not null and (select private.es_delegado_de_promocion(promocion_id)))
        )
      )
    )
  );

drop policy if exists publicaciones_delete_policy on public.publicaciones;
create policy publicaciones_delete_policy
  on public.publicaciones for delete
  to authenticated
  using (
    usuario_id = (select auth.uid())
    or (select private.es_admin())
    or (seccion_id is not null and (select private.es_delegado_de_seccion(seccion_id)))
  );
