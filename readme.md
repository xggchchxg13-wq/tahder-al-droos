# Tahdir Al-Droos

This is a standalone Arabic lessons app. Open `index.html` directly in a browser; no local web server or build step is required. The app connects to its configured Supabase project for sign-in, lesson data, notes, and admin features, so those features still need an internet connection.

## Verification workflow

The admin dashboard includes a **مراجعة الدروس** tab. Admins can filter lessons by review status and series, search by lesson or series name, open a lesson, set its status, and save a note for other reviewers.

Review statuses are:

- `unverified` — not yet reviewed
- `verified` — reviewed and approved
- `reverify` — should be checked again
- `attention` — has an issue that needs attention

Before using these statuses and reviewer notes, run [`verification-workflow.sql`](verification-workflow.sql) once in the Supabase SQL Editor. The migration adds the review fields to `public.lessons` and carries forward lessons already marked verified. Admins need the existing permission to update lesson verification data.

The home page shows each series as verified, unverified, or with its verified lesson count. The single-file `index.html` remains the app entry point for local use.

Admins can create a complete series from the home page with a name, description, icon, and color. The new series receives its own URL and can be selected as a destination when moving lessons. Before using this feature, run [`series-creation.sql`](series-creation.sql) once in the Supabase SQL Editor. It grants insert access only to active admins and requires row-level security to already be enabled on `public.series`.

## User feedback and revision requests

Signed-in users can send feedback about content errors, loading or display problems, usability, or other issues. Users with the `reader` permission (and higher roles) can also flag a lesson that needs revising; `guest` accounts cannot use that lesson action. Moderators (`editor`) and admins can review submissions in the **البلاغات والملاحظات** area of the admin portal and update their status. Editors are limited to that area.

Before enabling these features, run [`feedback-and-revision.sql`](feedback-and-revision.sql) once in the Supabase SQL Editor. It creates the submission tables and access rules. The app still opens directly from `index.html` without a local server; submitting or reviewing records requires the configured Supabase project.

## Merging a new recording into a lesson

Use the prompt in [`MERGE-LESSON-PROMPT.md`](MERGE-LESSON-PROMPT.md).

## Transcribing lessons in Google AI Studio

Use the prompt in [`AI-STUDIO-PROMPT.md`](AI-STUDIO-PROMPT.md).

## Preparing a new lesson from sources

Use the prompt in [`NEW-LESSON-PROMPT.md`](NEW-LESSON-PROMPT.md).
