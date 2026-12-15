# 230: Set lang on the html tag

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Accessibility
Model:
Effort:
Changelog: Screen readers read every page with English pronunciation, whatever the device's language.

## Request

Set lang="en" on the <html> tag in the application layout (.scratch/onset-v1/reviews/a11y-20261214.md §2)

From the accessibility audit a11y-20261214 (WCAG 3.1.1, Level A). `public/404.html` and `public/500.html` already set it.

## Spec references

- Shared: 8. Views & UX, "Language" (new, this ticket)
- Shared: 10. Cards and visual system > Themes, "The static error pages" (already set `lang="en"`: unchanged)

## Scope

- `app/views/layouts/application.html.erb`: the `tag.html` call gains `lang: "en"` beside its existing `data:` attributes (`data-theme`, `data-card-colors` stay as they are). Every page the app renders goes through this layout, so this one change covers the landing, How to play, the join page, the player screen, the big screen, the stats page and the account pages
- `app/views/layouts/mailer.html.erb`: `<html>` becomes `<html lang="en">`. No mail renders it today (the login mail is plain text only, Accounts, The email); it is set so a future HTML mail does not repeat the flaw
- Must not touch: `public/*.html` (all five already set `lang="en"`), the `<head>` contents, titles and headings (231), anything else in either layout

## Acceptance criteria

- `GET /`, `/how-to-play`, `/games/:code`, `/games/:code/players/join` and `/games/:code/controller` (with a player cookie) each answer with an `<html>` element whose `lang` is `en`
- The same `<html>` element keeps `data-theme` and `data-card-colors` with the values it had before
- The mail layout's `<html>` carries `lang="en"`; the login mail stays plain text only (the existing `spec/mailers/login_mailer_spec.rb` stays green)

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- A request spec, `spec/requests/html_lang_spec.rb`, that GETs the landing, How to play, the big screen, the join page and the player screen and asserts `Nokogiri::HTML(response.body).at_css("html")["lang"] == "en"`, and on one of them that `data-theme` is still present

## Out of scope

- `lang` on parts of a page (names players type, the domain in the byline footer): the app is English only and a player's name is not language-tagged
- Translations, a language switch or hreflang (§8, Search engines: English only)
- The static error pages in `public/`, already done

## Comments

Decided: SPEC Shared: 8. Views & UX gains a "Language" paragraph naming `lang="en"` on every page the layout renders, because a screen reader user notices the pronunciation, so gate 1 wants it in the spec. Instead of: "No spec change".

Decided: the scope adds `lang="en"` to the mail layout `layouts/mailer.html.erb` beside the application layout, because it is the only other `<html>` in the app without one (loop-rules, a fix covers the whole flaw); no mail renders it today, so it has no spec of its own. Instead of: the application layout alone.

Decided: Priority normal, because screen readers fall back to the device's language, which reads correctly for most users of an English-only app, but WCAG Level A requires it. Instead of: high, kept for 229 where a screen reader user cannot play at all.

Decided: Feature "Accessibility", shared with 229 and the other audit tickets. Instead of: "Page layout".
