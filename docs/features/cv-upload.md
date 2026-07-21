# CV Upload (Onboarding Step 1)

**What it does** — A signed-in candidate uploads a CV. It's stored privately via
Active Storage, a background parse job is enqueued, and the candidate sees a
processing state until parsing finishes, then continues to the review form.

## Flow

```
Sign in → "Upload your CV" → drag/drop or browse (PDF/DOC/DOCX) + consent
       → POST → CandidateDocument saved, ParseCandidateCvJob enqueued
       → processing screen (auto-polls) → parse completes → "Continue to your profile"
```

## Key files

| File | Role |
|------|------|
| `app/controllers/candidate_documents_controller.rb` | `new` / `create` / `show` (upload + processing) |
| `app/models/candidate_document.rb` | Active Storage attachment; file type/size validation |
| `app/jobs/parse_candidate_cv_job.rb` | Background parse (stub until Module 3) |
| `app/views/candidate_documents/new.html.erb` | Upload screen (drag-drop, consent, supported types) |
| `app/views/candidate_documents/show.html.erb` | Processing / result state |
| `app/javascript/controllers/file_upload_controller.js` | Drag-and-drop (Stimulus) |
| `app/javascript/controllers/poll_controller.js` | Auto-refresh the processing screen (Stimulus) |

## Notes / decisions

- **File validation** — accepted types are PDF / DOC / DOCX; max size is
  configurable via `CV_MAX_FILE_SIZE_MB` (default 25 MB). Active Storage
  identifies the content type from the file's bytes, so renaming a file to
  `.pdf` won't bypass the check.
- **Consent** (§9) is required before upload; it's recorded on the profile.
- **Profile bootstrap** — `current_candidate_profile` (in `ApplicationController`)
  creates the candidate's profile lazily on first onboarding step; no separate
  onboarding controller.
- **Continue manually** — the processing screen always offers a manual path, so a
  failed/slow parse never blocks the candidate.
- The parse job is a **stub** (marks the document completed) until the parser
  module lands. It runs in-process (`:async`), so no worker/Redis.
