-- Adds review states and reviewer guidance to lessons.
-- Run once in the Supabase SQL Editor for this project.
DO $$
DECLARE
  had_status boolean;
BEGIN
  SELECT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'lessons'
      AND column_name = 'verification_status'
  ) INTO had_status;

  ALTER TABLE public.lessons
    ADD COLUMN IF NOT EXISTS verification_status text NOT NULL DEFAULT 'unverified',
    ADD COLUMN IF NOT EXISTS verification_note text,
    ADD COLUMN IF NOT EXISTS verification_updated_at timestamptz,
    ADD COLUMN IF NOT EXISTS verification_updated_by uuid;

  -- Preserve lessons already marked verified before the workflow was added.
  IF NOT had_status THEN
    UPDATE public.lessons
    SET verification_status = CASE
      WHEN COALESCE(to_jsonb(lessons)->>'verified', 'false') = 'true' THEN 'verified'
      ELSE 'unverified'
    END;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'lessons_verification_status_check'
      AND conrelid = 'public.lessons'::regclass
  ) THEN
    ALTER TABLE public.lessons
      ADD CONSTRAINT lessons_verification_status_check
      CHECK (verification_status IN ('unverified', 'verified', 'reverify', 'attention'));
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS lessons_verification_status_series_idx
  ON public.lessons (verification_status, series_id);
