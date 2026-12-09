-- Allows active admins to create complete lesson series from the home page.
-- Run once in the Supabase SQL Editor for this project.

CREATE OR REPLACE FUNCTION public.series_creation_allowed()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles p
    WHERE p.id = (SELECT auth.uid())
      AND p.active IS TRUE
      AND p.role = 'admin'
  );
$$;

REVOKE ALL ON FUNCTION public.series_creation_allowed() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.series_creation_allowed() TO authenticated;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public'
      AND c.relname = 'series'
      AND c.relrowsecurity IS TRUE
  ) THEN
    RAISE EXCEPTION 'Enable row-level security on public.series before installing series-creation.sql.';
  END IF;
END $$;

GRANT INSERT ON TABLE public.series TO authenticated;

DROP POLICY IF EXISTS "series_admin_create" ON public.series;
CREATE POLICY "series_admin_create"
  ON public.series
  FOR INSERT
  TO authenticated
  WITH CHECK (public.series_creation_allowed());
