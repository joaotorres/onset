# CLAUDE.md

The full design lives in `SPEC.md`. Read it before starting any non-trivial task. Section numbers in this file (e.g. §15) refer to that spec.

`docs/future-direction.md` lists later directions; nothing in it is built until a ticket asks.

## Workflow

Work moves from request to deploy through the skills-loop plugin. Config in
`docs/agents/skills-loop.conf`. The commands and what each does are in the
plugin's `README.md`, the contract in its `docs/workflow.md`
(`${SKILLS_LOOP:-~/Projects/skills-loop}`); neither is copied here, so a
plugin change never leaves this file stale. `docs/loop-log.md` records each
step, newest first.

When triaging, splitting, implementing, reviewing or designing a ticket, call
the Skill tool with `loop-rules`: the gates, the implement loop, the headless
exit, the design pass, the chain and the log live there. Before making a
change a user would notice outside a ticket, call `loop-rules` too: section 11
says how it enters the loop. If it is not available in this session, stop and
say so.

## Stack guardrails

The spec is intentionally minimal. Do not add the following without flagging in chat first:

- Redis, Sidekiq, or any external broker. Use Solid Queue and Solid Cable (SQLite-backed), already wired up.
- PostgreSQL, MySQL, or any managed DB. SQLite for primary, cable, queue, cache — all on the mounted disk.
- Devise or any auth gem. v1 is guests-only; the v1.5 plan in §14 uses Rails 8's built-in auth + magic links.
- esbuild, webpack, bun, or any JS bundler. Stay on Importmap.
- React, Vue, or any SPA framework. Hotwire (Turbo + Stimulus) is the rule.
- View component libraries (ViewComponent, Phlex). Plain ERB partials.
- Sass, PostCSS plugins, etc. Tailwind only.

## Testing

- Use RSpec (`rspec-rails`) for all tests: unit, request, and system specs.
- Specs live in `spec/`. The full suite runs with `bin/test-all` (parallel); single files and examples still run with `bundle exec rspec <path>`. A ticket's Verification command is `bin/test-all && bundle exec standardrb`.
- Keep each spec file under 8 s: `bin/test-all` names any file over it. Split such a file by its `describe` groups.
- A helper two spec files use lives in `spec/support/`, in the shared context its callers include or a module included for their spec type, never as a second copy.
- System specs use the default headless Chrome driver (Capybara + Selenium).

## Rails 8 conventions

- Use `bin/rails`, not `bundle exec rails`.
- Stimulus controllers in `app/javascript/controllers/`, auto-registered.
- Turbo Stream broadcasts via `broadcasts_to` model callbacks per §7. Avoid custom Action Cable channels unless §7 says otherwise.
- ERB partials in `app/views/<resource>/_partial.html.erb`. Cards in `app/views/cards/_card.html.erb` per §10.
- System specs (RSpec + Capybara) with the default headless Chrome driver. Worth writing for the realtime sync step (Step 9).

## Code style

- Format with `bundle exec standardrb --fix` before commit.
- Ruby idioms: prefer guard clauses over nested conditionals; small methods on rich models; service objects only when a model gets unwieldy.
- Database changes are migrations, never schema edits. One migration per ticket that needs schema changes.

## When in doubt

Re-read the relevant spec section. Do not invent details that drift from the spec.

## Shared conventions

Conventions shared across my apps (SEO, telemetry, verify after deploy, the
new app checklist) live in `~/Projects/jt-playbook`. A change here to a shared
convention updates jt-playbook in the same piece of work.

- **New pages are private.** Every response is noindex unless its controller
  skips `keep_out_of_search_results`. A page made public is added to
  `public/sitemap.xml` with a canonical link. See §8, Search engines
- **A new user-facing action gets a `jtTrack` event**, named `object_action`
  in snake_case, and is added to the table in §17, Custom events. An event
  fired right before the page navigates away passes `{ beacon: true }`
- **A new URL that carries a secret is declared in `redact_paths`**
  (`config/application.rb`). None does today. See the jt-telemetry README,
  Secrets in paths

## Agent skills

### Issue tracker

Issues live as local markdown files under `.scratch/<feature>/`. See `docs/agents/issue-tracker.md`.

### Triage labels

Default five-role vocabulary (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`), recorded as a `Status:` line in each issue file. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.
