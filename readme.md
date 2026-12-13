# Tahdir Al-Droos

This is a standalone Arabic lessons app. Open `index.html` directly in a browser; no local web server or build step is required. The app connects to its configured Supabase project for sign-in, lesson data, notes, and admin features, so those features still need an internet connection.

## Verification workflow

The admin dashboard includes a **مراجعة الدروس** tab. Admins can filter lessons by review status and series, search by lesson or series name, open a lesson, set its status, and save a note for other reviewers.

Review statuses are:

- `unverified` — not yet reviewed
- `verified` — reviewed and approved
- `reverify` — should be checked again
- `attention` — has an issue that needs attention

Before using these statuses and reviewer notes, run [`sql/verification-workflow.sql`](sql/verification-workflow.sql) once in the Supabase SQL Editor. The migration adds the review fields to `public.lessons` and carries forward lessons already marked verified. Admins need the existing permission to update lesson verification data.

The home page shows each series as verified, unverified, or with its verified lesson count. The single-file `index.html` remains the app entry point for local use.

Admins can create a complete series from the home page with a name, description, icon, and color. The new series receives its own URL and can be selected as a destination when moving lessons. Before using this feature, run [`sql/series-creation.sql`](sql/series-creation.sql) once in the Supabase SQL Editor. It grants insert access only to active admins and requires row-level security to already be enabled on `public.series`.

## User feedback and revision requests

Signed-in users can send feedback about content errors, loading or display problems, usability, or other issues. Users with the `reader` permission (and higher roles) can also flag a lesson that needs revising; `guest` accounts cannot use that lesson action. Moderators (`editor`) and admins can review submissions in the **البلاغات والملاحظات** area of the admin portal and update their status. Editors are limited to that area.

Before enabling these features, run [`sql/feedback-and-revision.sql`](sql/feedback-and-revision.sql) once in the Supabase SQL Editor. It creates the submission tables and access rules. The app still opens directly from `index.html` without a local server; submitting or reviewing records requires the configured Supabase project.

## Prompts

| الاستخدام | الملف |
| --- | --- |
| تفريغ فيديوهات يوتيوب (Google AI Studio) | [`prompts/transcribe-youtube.md`](prompts/transcribe-youtube.md) |
| تفريغ تسجيلات وملفات PDF (Google AI Studio) | [`prompts/transcribe-recordings.md`](prompts/transcribe-recordings.md) |
| كتابة درس جديد من المصادر | [`prompts/new-lesson.md`](prompts/new-lesson.md) |
| نشر درس مكتوب على الموقع (Claude) | [`prompts/publish-lesson.md`](prompts/publish-lesson.md) |
| دمج تسجيل جديد في درس موجود (Claude) | [`prompts/merge-lesson.md`](prompts/merge-lesson.md) |

## Repository layout

- `index.html`, `manifest.webmanifest`, `CNAME` — the app. They stay at the root because GitHub Pages serves it from there.
- `icons/` — app icons.
- `prompts/` — prompts for transcribing and preparing lessons.
- `sql/` — Supabase migrations.
- `docs/` — other documents.

Lesson content lives in Supabase and is not committed to this repository.
