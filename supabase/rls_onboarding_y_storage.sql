-- ============================================================================
-- MiPromo — Parche RLS para Onboarding (buscar/crear Promo y Sección)
-- y permisos de subida a los buckets públicos `fotos_perfil` y `galeria_recuerdos`.
-- Ejecuta este script en el SQL Editor de Supabase si ya ejecutaste schema.sql.
-- ============================================================================

-- 1. Permitir a usuarios autenticados buscar promociones y secciones durante el onboarding
--    (Los datos privados: usuarios, eventos, asistencias y galería siguen protegidos solo
--     para miembros APROBADOS de la misma promoción).
drop policy if exists promociones_select_members on public.promociones;
create policy promociones_select_authenticated
  on public.promociones for select
  to authenticated
  using (true);

drop policy if exists secciones_select_members on public.secciones;
create policy secciones_select_authenticated
  on public.secciones for select
  to authenticated
  using (true);

-- 2. Políticas de Storage para los buckets públicos `fotos_perfil` y `galeria_recuerdos`
drop policy if exists storage_fotos_perfil_select on storage.objects;
create policy storage_fotos_perfil_select
  on storage.objects for select
  to public
  using (bucket_id = 'fotos_perfil');

drop policy if exists storage_fotos_perfil_insert on storage.objects;
create policy storage_fotos_perfil_insert
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'fotos_perfil'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists storage_fotos_perfil_update on storage.objects;
create policy storage_fotos_perfil_update
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'fotos_perfil'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists storage_galeria_recuerdos_select on storage.objects;
create policy storage_galeria_recuerdos_select
  on storage.objects for select
  to public
  using (bucket_id = 'galeria_recuerdos');

drop policy if exists storage_galeria_recuerdos_insert on storage.objects;
create policy storage_galeria_recuerdos_insert
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'galeria_recuerdos'
    and (storage.foldername(name))[2] = (select auth.uid())::text
  );
