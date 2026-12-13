-- User feedback and lesson revision reports.
-- Run once in the Supabase SQL Editor for this project.

CREATE TABLE IF NOT EXISTS public.lesson_revision_flags (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  lesson_key text NOT NULL REFERENCES public.lessons(key) ON DELETE CASCADE,
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'resolved')),
  author_label text,
  username text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  resolved_at timestamptz,
  resolved_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  UNIQUE (user_id, lesson_key)
);

CREATE TABLE IF NOT EXISTS public.feedback_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  lesson_key text REFERENCES public.lessons(key) ON DELETE SET NULL,
  category text NOT NULL CHECK (category IN ('content', 'loading', 'usability', 'other')),
  subject text,
  message text NOT NULL CHECK (length(trim(message)) >= 4),
  status text NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'reviewing', 'resolved')),
  admin_note text,
  author_label text,
  username text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS lesson_revision_flags_status_created_idx
  ON public.lesson_revision_flags (status, created_at DESC);
CREATE INDEX IF NOT EXISTS feedback_submissions_status_created_idx
  ON public.feedback_submissions (status, created_at DESC);

-- Keep role checks in the database so clients cannot grant themselves access.
CREATE OR REPLACE FUNCTION public.feedback_app_role_allowed(allowed_roles text[])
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
      AND p.role = ANY (allowed_roles)
  );
$$;

REVOKE ALL ON FUNCTION public.feedback_app_role_allowed(text[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.feedback_app_role_allowed(text[]) TO authenticated;

ALTER TABLE public.lesson_revision_flags ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feedback_submissions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "revision_flags_read_own_or_reviewers" ON public.lesson_revision_flags;
CREATE POLICY "revision_flags_read_own_or_reviewers"
  ON public.lesson_revision_flags FOR SELECT TO authenticated
  USING (
    user_id = (SELECT auth.uid())
    OR public.feedback_app_role_allowed(ARRAY['editor', 'admin'])
  );

DROP POLICY IF EXISTS "revision_flags_create_eligible_users" ON public.lesson_revision_flags;
CREATE POLICY "revision_flags_create_eligible_users"
  ON public.lesson_revision_flags FOR INSERT TO authenticated
  WITH CHECK (
    user_id = (SELECT auth.uid())
    AND status = 'open'
    AND public.feedback_app_role_allowed(ARRAY['reader', 'editor', 'admin'])
  );

DROP POLICY IF EXISTS "revision_flags_remove_own_or_reviewers" ON public.lesson_revision_flags;
CREATE POLICY "revision_flags_remove_own_or_reviewers"
  ON public.lesson_revision_flags FOR DELETE TO authenticated
  USING (
    (user_id = (SELECT auth.uid()) AND public.feedback_app_role_allowed(ARRAY['reader', 'editor', 'admin']))
    OR public.feedback_app_role_allowed(ARRAY['editor', 'admin'])
  );

DROP POLICY IF EXISTS "revision_flags_update_reviewers" ON public.lesson_revision_flags;
CREATE POLICY "revision_flags_update_reviewers"
  ON public.lesson_revision_flags FOR UPDATE TO authenticated
  USING (public.feedback_app_role_allowed(ARRAY['editor', 'admin']))
  WITH CHECK (public.feedback_app_role_allowed(ARRAY['editor', 'admin']));

DROP POLICY IF EXISTS "feedback_read_own_or_reviewers" ON public.feedback_submissions;
CREATE POLICY "feedback_read_own_or_reviewers"
  ON public.feedback_submissions FOR SELECT TO authenticated
  USING (
    user_id = (SELECT auth.uid())
    OR public.feedback_app_role_allowed(ARRAY['editor', 'admin'])
  );

DROP POLICY IF EXISTS "feedback_create_active_users" ON public.feedback_submissions;
CREATE POLICY "feedback_create_active_users"
  ON public.feedback_submissions FOR INSERT TO authenticated
  WITH CHECK (
    user_id = (SELECT auth.uid())
    AND status = 'new'
    AND public.feedback_app_role_allowed(ARRAY['guest', 'reader', 'editor', 'admin'])
  );

DROP POLICY IF EXISTS "feedback_update_reviewers" ON public.feedback_submissions;
CREATE POLICY "feedback_update_reviewers"
  ON public.feedback_submissions FOR UPDATE TO authenticated
  USING (public.feedback_app_role_allowed(ARRAY['editor', 'admin']))
  WITH CHECK (public.feedback_app_role_allowed(ARRAY['editor', 'admin']));

GRANT SELECT, INSERT, UPDATE, DELETE ON public.lesson_revision_flags TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.feedback_submissions TO authenticated;
REVOKE ALL ON public.lesson_revision_flags, public.feedback_submissions FROM anon;
