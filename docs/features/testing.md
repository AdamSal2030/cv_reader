# Testing

**What it does** — The project uses **RSpec** (Rails' default Minitest was
removed). Specs live in `spec/`; run the suite with `bundle exec rspec`.

## Stack

| Gem | Purpose |
|-----|---------|
| `rspec-rails` | The test framework |
| `factory_bot_rails` | Test data via factories (replaces fixtures) — `spec/factories/` |
| `shoulda-matchers` | Concise one-line matchers (`validate_presence_of`, `have_many`, …) |

## Layout

```
spec/
  rails_helper.rb      # Rails-aware config (factory_bot + shoulda-matchers wired here)
  spec_helper.rb       # framework config
  factories/           # FactoryBot definitions, one file per model
  models/              # model specs
```

Generators are configured (in `config/application.rb`) to emit RSpec specs and
FactoryBot factories — `rails g model Foo` creates `spec/models/foo_spec.rb`
and `spec/factories/foos.rb`, not Minitest files.

## Conventions

- One factory file per model; use `sequence` for unique fields.
- Model specs: validations + associations via shoulda-matchers, plus any
  custom logic. Example: `spec/models/skill_group_spec.rb`.
- Each module adds its own specs as it's built.

## Running

```bash
bundle exec rspec               # whole suite
bundle exec rspec spec/models   # a directory
bundle exec rspec spec/models/skill_group_spec.rb:12   # one example
```

## CI

The GitHub Actions `test` job runs `bin/rails db:test:prepare && bundle exec rspec`.
Browser-based system specs (Capybara) will be added with the UI modules, along
with the headless-browser setup in CI.
