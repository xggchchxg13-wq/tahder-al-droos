-- Records who verified each lesson; more than one admin can verify the same lesson.
CREATE TABLE IF NOT EXISTS public.lesson_verifications (
  lesson_key text NOT NULL REFERENCES public.lessons(key) ON DELETE CASCADE,
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (lesson_key, user_id)
);

ALTER TABLE public.lesson_verifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS p_ver_read ON public.lesson_verifications;
CREATE POLICY p_ver_read ON public.lesson_verifications FOR SELECT TO authenticated USING (public.is_admin());
DROP POLICY IF EXISTS p_ver_insert ON public.lesson_verifications;
CREATE POLICY p_ver_insert ON public.lesson_verifications FOR INSERT TO authenticated WITH CHECK (public.is_admin() AND user_id = auth.uid());
DROP POLICY IF EXISTS p_ver_delete ON public.lesson_verifications;
CREATE POLICY p_ver_delete ON public.lesson_verifications FOR DELETE TO authenticated USING (public.is_admin() AND user_id = auth.uid());

-- The displayed name comes from the profile, not from the browser.
CREATE OR REPLACE FUNCTION public.set_verifier_name() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  SELECT COALESCE(NULLIF(display_name, ''), username) INTO NEW.name FROM public.profiles WHERE id = NEW.user_id;
  NEW.name := COALESCE(NEW.name, '');
  RETURN NEW;
END $$;
DROP TRIGGER IF EXISTS set_verifier_name ON public.lesson_verifications;
CREATE TRIGGER set_verifier_name BEFORE INSERT ON public.lesson_verifications
  FOR EACH ROW EXECUTE FUNCTION public.set_verifier_name();

-- A lesson that stops being "verified" loses its old signatures.
CREATE OR REPLACE FUNCTION public.clear_verifications() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NEW.verified IS DISTINCT FROM true OR NEW.verification_status <> 'verified' THEN
    DELETE FROM public.lesson_verifications WHERE lesson_key = NEW.key;
  END IF;
  RETURN NEW;
END $$;
DROP TRIGGER IF EXISTS clear_verifications ON public.lessons;
CREATE TRIGGER clear_verifications AFTER UPDATE OF verified, verification_status ON public.lessons
  FOR EACH ROW EXECUTE FUNCTION public.clear_verifications();

-- Lessons verified before this table existed keep their verifier.
INSERT INTO public.lesson_verifications (lesson_key, user_id, created_at)
SELECT l.key, l.verification_updated_by, COALESCE(l.verification_updated_at, now())
FROM public.lessons l JOIN auth.users u ON u.id = l.verification_updated_by
WHERE l.verified
ON CONFLICT DO NOTHING;
