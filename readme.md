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
