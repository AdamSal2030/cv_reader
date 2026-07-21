# Data Model

**What it does** — Defines the database schema for candidate onboarding: the
fixed "vocabulary" tables the platform matches on, plus (added as we build) the
candidate profile and its child/join tables.

## Design principle

- **Normalized tables** for anything we **match / filter / count on** — job
  functions, skills, regions, languages, employment types, and multi-record data
  like education and work experience. Matching is the platform's whole purpose,
  and you can only query it if it's real columns and associations.
- **Columns on the profile** for single fixed values (name, city, salary,
  `search_status`, etc.).
- **JSONB only** for parser byproducts, never for matchable data:
  - `candidate_documents.raw_extraction` — raw Claude output (never shown to the candidate)
  - `candidate_profiles.extraction_metadata` — per-field Extracted / Please-check / Missing map

## Reference tables (the controlled vocabulary)

These exist so data is consistent (no `Endodontics` vs `Endo` typos), matchable
by recruiters, admin-editable without a deploy, and able to drive conditional
form logic as data.

| Table | What it holds | Notable columns |
|-------|---------------|-----------------|
| `job_functions` | The 10 fixed dental roles a candidate can want | `key` (stable code), `clinical`, `requires_big`, `skill_group_id` |
| `skill_groups` | 6 buckets of skills by role type | `name` |
| `skills` | Individual selectable skills (Endodontics, Scaling…) | `name`, `skill_group_id` |
| `regions` | Preferred work regions (NL provinces) | `name` |
| `employment_types` | Employed / self-employed / percentage-based… | `key` |
| `languages` | Language list (level stored per-link, not here) | `name` |

`clinical` and `requires_big` on `job_functions` **are** the conditional-form
rules expressed as data — a dentist shows BIG-registration fields, an assistant
doesn't. Adding a clinical role is a data change, not a code change.

## Relationships

```
job_function ──belongs_to──▶ skill_group ──has_many──▶ skills
     ▲                                                    ▲
     │ candidate picks one                                │ candidate ticks many
candidate_profile ── picks many regions / employment_types / languages (join tables)
                 └── has_many educations, work_experiences, candidate_documents
```

## Core, child & join tables

| Table | Role | Notes |
|-------|------|-------|
| `candidate_profiles` | The spine — `belongs_to :user` (unique) | Personal / prefs / comp / availability fields; enums `search_status`, `big_registration_status`, `onboarding_status`; array cols `available_days`, `transport_types`; `extraction_metadata` jsonb |
| `candidate_documents` | Uploaded CV — `has_one_attached :file` | enum `parsing_status` (pending/processing/completed/failed); `raw_extraction` jsonb |
| `educations` | Multiple education records | enum `level` (mbo/hbo/bachelor/master/doctor/course) |
| `work_experiences` | Multiple jobs | `current_job` boolean |
| `candidate_skills` | Candidate ↔ Skill | `skill_id` nullable + `custom_name` for unknown skills; enum `source` (extracted/manual) |
| `candidate_languages` | Candidate ↔ Language | `level` per link (B2/native…) |
| `candidate_regions` | Candidate ↔ Region | unique per pair |
| `candidate_employment_types` | Candidate ↔ EmploymentType | unique per pair |

**Validation strategy:** models carry data-integrity rules (FK presence, enums,
"skill or custom name" on `candidate_skills`). Business "required field" rules
(§8) run as a **completion-context** validation at final submit, so the parser
can persist partial data mid-onboarding.

## Status — data model complete ✅

- [x] Reference tables (job_functions, skill_groups, skills, regions, employment_types, languages)
- [x] `candidate_profile` (belongs_to user, enums, arrays, jsonb)
- [x] `candidate_document` (Active Storage, parsing_status, raw_extraction)
- [x] `education`, `work_experience`
- [x] Join tables (candidate_skills, candidate_languages, candidate_regions, candidate_employment_types)
- [x] Associations wired + verified (full graph persists)
- [x] Reference-data seeds (`db/seeds.rb` — idempotent: 6 skill groups, 24 skills, 10 job functions, 4 employment types, 12 regions, 11 languages)
- [ ] `api_tokens` (deferred to the external API module)
