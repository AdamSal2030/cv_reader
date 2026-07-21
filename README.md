# DentLink — Candidate Onboarding

A candidate-onboarding module for a **dental recruitment platform**. A dental
professional uploads their CV, the system parses it with an LLM and pre-fills a
candidate profile, and the candidate reviews, corrects, and completes it before
saving. Recruiters browse, search, and invite candidates.

> Repo folder is `cv_reader`; the product is **DentLink**.

## What it does

**Candidate (self-service):**
1. Sign up (email + password) — or accept a recruiter invitation
2. **Upload a CV** (PDF / DOC / DOCX, drag-and-drop) — or skip and fill in manually
3. A background job extracts the text and calls **Claude** (schema-enforced
   structured output) to pull out name, contact, languages, job history,
   education, skills, BIG registration, etc.
4. **Review & complete** a pre-filled, sectioned profile form with
   *Extracted / Please check / Missing* labels, conditional fields, and add/remove
   repeaters for education and work experience
5. Save — the recruitment team is notified

**Recruiter (admin):**
- Browse candidates with **search + filters** (name, job function, skill, region, status)
- **Skills overview** — how many candidates have each skill
- View a candidate's full profile; add **recruiter-only internal notes**
- **Invite candidates** manually or via **CSV import** (they set their own password)

## Tech stack

- **Ruby on Rails 8.1**, **PostgreSQL** (single database — no Redis)
- **Hotwire (Turbo + Stimulus)** for the frontend (conditional form logic,
  drag-drop upload, repeaters, processing poll)
- **Authentication:** Rails 8 built-in generator (sessions), plus registration
  and token-based invitations
- **CV parsing:** [`ruby_llm`](https://rubyllm.com) → Claude, with `pdf-reader` /
  `docx` for text extraction
- **Background jobs:** ActiveJob `:async` (in-process; no worker/Redis)
- **Testing:** RSpec + FactoryBot + shoulda-matchers

## Architecture

Thin controllers; business logic in `app/services/`; all data normalized for
matching (JSONB only for the raw parser output and the per-field extraction
metadata). Key services:

| Service | Role |
|---|---|
| `Cv::TextExtractor` | PDF/DOCX → plain text |
| `Cv::Extractor` | text → Claude (structured output) → Hash |
| `Cv::ProfileMapper` | Hash → profile fields, records, extraction metadata |
| `ParseCandidateCvJob` | orchestrates the above; fails gracefully to manual entry |
| `OnboardingCompletion` | recruiter email + optional webhook |
| `CandidateInvite` | create account + profile + invitation email |

More detail lives in [`docs/features/`](docs/features).

## Running locally

Requires Ruby 3.3, PostgreSQL, and Node (for the asset pipeline).

```bash
bin/setup                 # install gems, prepare the database
bin/rails db:seed         # reference data, admin account, sample candidates
ANTHROPIC_API_KEY=sk-... bin/dev   # start the app (key optional; parsing degrades to manual without it)
```

Then visit http://localhost:3000.

### Seeded accounts

| Role | Email | Password |
|---|---|---|
| Recruiter/admin | `admin@dentallink.com` | `12345678` |
| Sample candidates | `candidate1@example.com` … `candidate6@example.com` | `password123` |

## Testing

```bash
bundle exec rspec         # test suite
bin/rubocop               # lint (omakase)
bin/brakeman              # security scan
```

## Configuration

| Env var | Purpose |
|---|---|
| `ANTHROPIC_API_KEY` | Enables CV parsing (Claude). Without it, parsing fails to manual entry. |
| `CV_PARSER_MODEL` | Claude model (default `claude-haiku-4-5`) |
| `CV_MAX_FILE_SIZE_MB` | Max upload size (default 25) |
| `SMTP_ADDRESS`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD` | Enable real email (invites, notifications). Without them, mail is a no-op in production. |
| `APP_HOST` | Host used in email links (your deploy domain) |
| `RECRUITER_EMAIL` | Where completion notifications go |
| `ONBOARDING_WEBHOOK_URL` | Optional `candidate_onboarding_completed` webhook |

## Deployment

Runs as a single service + one Postgres (e.g. Railway). The Docker image runs
`db:prepare && db:seed` on boot, so migrations and reference data are applied
automatically. Required env vars: `SECRET_KEY_BASE` (or `RAILS_MASTER_KEY`),
`DATABASE_URL`, `ANTHROPIC_API_KEY`, `APP_HOST`.

## Notes & scope

- Legacy `.doc` (binary) files aren't text-extracted — they route to manual entry.
- Real email delivery requires an SMTP service; otherwise invites/notifications
  no-op (the rest of the app works fully without email).
- Not built (optional): saved-search alerts, external token-auth integration API.
