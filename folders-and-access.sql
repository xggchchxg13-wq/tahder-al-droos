-- Visibility per folder and per lesson, moving folders between series, and verification by admins and editors.
-- Run after lesson-verifications.sql.

ALTER TABLE public.lesson_groups ADD COLUMN IF NOT EXISTS visibility text NOT NULL DEFAULT 'inherit'
  CHECK (visibility IN ('inherit', 'all', 'members', 'restricted'));
ALTER TABLE public.lessons DROP CONSTRAINT IF EXISTS lessons_visibility_check;
ALTER TABLE public.lessons ADD CONSTRAINT lessons_visibility_check
  CHECK (visibility IN ('inherit', 'all', 'members', 'restricted'));

ALTER TABLE public.grants ADD COLUMN IF NOT EXISTS group_id uuid REFERENCES public.lesson_groups(id) ON DELETE CASCADE;
ALTER TABLE public.grants DROP CONSTRAINT IF EXISTS grants_check;
ALTER TABLE public.grants DROP CONSTRAINT IF EXISTS grants_one_target;
ALTER TABLE public.grants ADD CONSTRAINT grants_one_target CHECK (num_nonnulls(series_id, lesson_key, group_id) = 1);
CREATE UNIQUE INDEX IF NOT EXISTS grants_group_u ON public.grants (user_id, group_id) WHERE group_id IS NOT NULL;

-- A folder without its own setting follows the nearest parent folder, then the series.
CREATE OR REPLACE FUNCTION public.can_see_group(g uuid, s text) RETURNS boolean
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE cur uuid := g; r record; n int := 0;
BEGIN
  IF is_admin() THEN RETURN true; END IF;
  IF NOT is_active() THEN RETURN false; END IF;
  WHILE cur IS NOT NULL AND n < 20 LOOP
    SELECT visibility, parent_id INTO r FROM lesson_groups WHERE id = cur;
    EXIT WHEN NOT FOUND;
    IF r.visibility = 'restricted' THEN
      RETURN EXISTS (SELECT 1 FROM grants x WHERE x.user_id = auth.uid() AND x.group_id = cur);
    ELSIF r.visibility = 'members' THEN RETURN can_see_series(s) AND is_member();
    ELSIF r.visibility = 'all' THEN RETURN can_see_series(s);
    END IF;
    cur := r.parent_id; n := n + 1;
  END LOOP;
  RETURN can_see_series(s);
END $$;

CREATE OR REPLACE FUNCTION public.can_see_lesson(k text) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT is_admin() OR (is_active() AND EXISTS (
    SELECT 1 FROM lessons l WHERE l.key = k AND CASE l.visibility
      WHEN 'restricted' THEN EXISTS (SELECT 1 FROM grants g WHERE g.user_id = auth.uid() AND g.lesson_key = k)
      WHEN 'members' THEN can_see_series(l.series_id) AND is_member()
      WHEN 'all' THEN can_see_series(l.series_id)
      ELSE can_see_group(l.group_id, l.series_id) END))
$$;

DO $$
DECLARE p record;
BEGIN
  FOR p IN SELECT policyname FROM pg_policies WHERE schemaname = 'public' AND tablename = 'lesson_groups' AND cmd = 'SELECT' LOOP
    EXECUTE format('DROP POLICY %I ON public.lesson_groups', p.policyname);
  END LOOP;
END $$;
CREATE POLICY p_groups_read ON public.lesson_groups FOR SELECT TO authenticated USING (public.can_see_group(id, series_id));

-- Moves a folder, its sub-folders and their lessons in one transaction.
CREATE OR REPLACE FUNCTION public.move_group(g uuid, dest text, parent uuid DEFAULT NULL) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE src text; ids uuid[]; base int;
BEGIN
  IF NOT is_admin() THEN RAISE EXCEPTION 'admin only'; END IF;
  SELECT series_id INTO src FROM lesson_groups WHERE id = g;
  IF src IS NULL OR NOT EXISTS (SELECT 1 FROM series WHERE id = dest) THEN RAISE EXCEPTION 'folder or series not found'; END IF;
  WITH RECURSIVE t AS (
    SELECT id FROM lesson_groups WHERE id = g
    UNION SELECT c.id FROM lesson_groups c JOIN t ON c.parent_id = t.id)
  SELECT array_agg(id) INTO ids FROM t;
  IF parent IS NOT NULL AND (parent = ANY (ids) OR NOT EXISTS (SELECT 1 FROM lesson_groups WHERE id = parent AND series_id = dest)) THEN
    RAISE EXCEPTION 'invalid parent folder';
  END IF;
  UPDATE lesson_groups SET parent_id = parent,
    ord = (SELECT COALESCE(max(ord) + 1, 0) FROM lesson_groups x WHERE x.series_id = dest AND x.parent_id IS NOT DISTINCT FROM parent AND x.id <> g)
  WHERE id = g;
  IF src = dest THEN RETURN; END IF;
  UPDATE lesson_groups SET series_id = dest WHERE id = ANY (ids);
  SELECT COALESCE(max(idx), 0) INTO base FROM lessons WHERE series_id = dest;
  UPDATE lessons l SET series_id = dest, idx = base + m.n
    FROM (SELECT key, row_number() OVER (ORDER BY idx) AS n FROM lessons WHERE group_id = ANY (ids)) m WHERE l.key = m.key;
  UPDATE lessons l SET idx = m.n
    FROM (SELECT key, row_number() OVER (ORDER BY idx) AS n FROM lessons WHERE series_id = src) m WHERE l.key = m.key AND l.idx <> m.n;
END $$;

-- Verification: admins and editors.
CREATE OR REPLACE FUNCTION public.is_reviewer() RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('admin', 'editor') AND active)
$$;

DROP POLICY IF EXISTS p_ver_read ON public.lesson_verifications;
CREATE POLICY p_ver_read ON public.lesson_verifications FOR SELECT TO authenticated USING (public.is_reviewer());

-- Adds the caller's signature, or removes it if already there.
CREATE OR REPLACE FUNCTION public.toggle_verification(k text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT (is_reviewer() AND can_see_lesson(k)) THEN RAISE EXCEPTION 'not allowed'; END IF;
  PERFORM 1 FROM lessons WHERE key = k FOR UPDATE;
  DELETE FROM lesson_verifications WHERE lesson_key = k AND user_id = auth.uid();
  IF FOUND THEN
    IF NOT EXISTS (SELECT 1 FROM lesson_verifications WHERE lesson_key = k) THEN
      UPDATE lessons SET verified = false, verification_status = 'unverified', verification_updated_at = now(), verification_updated_by = auth.uid() WHERE key = k;
    END IF;
  ELSE
    UPDATE lessons SET verified = true, verification_status = 'verified', verification_updated_at = now(), verification_updated_by = auth.uid() WHERE key = k;
    INSERT INTO lesson_verifications (lesson_key, user_id) VALUES (k, auth.uid());
  END IF;
END $$;

-- Review status and note, from the review page.
CREATE OR REPLACE FUNCTION public.set_review(k text, status text, note text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT (is_reviewer() AND can_see_lesson(k)) THEN RAISE EXCEPTION 'not allowed'; END IF;
  UPDATE lessons SET verification_status = status, verified = (status = 'verified'), verification_note = note,
    verification_updated_at = now(), verification_updated_by = auth.uid() WHERE key = k;
  IF status = 'verified' THEN
    INSERT INTO lesson_verifications (lesson_key, user_id) VALUES (k, auth.uid()) ON CONFLICT DO NOTHING;
  END IF;
END $$;

REVOKE ALL ON FUNCTION public.move_group(uuid, text, uuid), public.toggle_verification(text), public.set_review(text, text, text) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.move_group(uuid, text, uuid), public.toggle_verification(text), public.set_review(text, text, text) TO authenticated;
