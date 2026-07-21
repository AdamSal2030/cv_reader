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

## Status

- [x] Reference tables (job_functions, skill_groups, skills, regions, employment_types, languages)
- [ ] `candidate_profile` (belongs_to user)
- [ ] `candidate_document` (Active Storage)
- [ ] `education`, `work_experience`
- [ ] Join tables (candidate_skills, candidate_languages, candidate_regions, candidate_employment_types)
