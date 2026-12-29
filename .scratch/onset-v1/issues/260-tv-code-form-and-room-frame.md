# 260: TV screen: the code form and the room's frame

Status: deployed
Kind: visual
Blocked by:
Priority: high
Feature: TV screen
Model:
Effort:
Changelog: Open onset.joaotorr.es/tv in a TV's own browser, old smart TVs included, and enter a room's code to see its scoreboard.

## Request

Split from 257, part 1 of 5. `/tv` asks for a room's code in any browser, old TVs included, and `/tv/:code` opens that room's screen with its scoreboard. The TV pages get their own layout, plain CSS file and the spec that keeps features old browsers lack out of it. The waiting room, the board, the band and the ended state come in 261 to 264; no browser is sent to `/tv` before 264.

## Spec references

- SPEC.md, TV screen (`/tv`) > Getting there; What it shows (the scoreboard, Hide scores, no control); How it is built and drawn
- SPEC.md, §5, the route block and table rows for `/tv`, and `406`
- SPEC.md, §8 Views & UX, Page titles and headings; Search engines
- SPEC.md, §10 Palette (the `card_colors` cookie); Themes (dark)
- SPEC.md, §17 Setup (no telemetry on the TV pages)
- DESIGN (`docs/design-system.md`, v30, ticket 257): Shared: Tokens (`tv-focus`, `muted`); Shared: Rules added in v30; Components > TV code form; Screens > TV screen (rows Code form; Room, every state). Boards `tv-code-1080-dark`, and the rail of `tv-play-720-dark` and `tv-ended-1080-dark`

## Scope

**The gate.**

- `ApplicationController`'s `allow_browser` takes an `unless:` naming a predicate, false by default, that `TvsController` and `ClocksController` override. Rails registers the gate as an anonymous `before_action`, so it cannot be skipped by name. Every other route keeps `versions: :modern` and today's 406

**Routes and controller.**

- `get "tv" => "tvs#new"` (`:tv`) and `get "tv/:code" => "tvs#show"` (`:tv_room`), as SPEC §5's block has them. `tv/:code/state` is ticket 261's
- `/tv` with no `code` param shows the form and leaves the cookies alone. With one, blank included, it writes `card_colors` for Color-blind or deletes it for Classic, then redirects to `/tv/:code` or shows the form again with "Room not found", the field empty and the choice kept. The code is stripped and upcased as `LobbiesController#join` does. Write and delete the cookie the way `DisplayPreferencesController` does, through one shared place, never a second copy
- `/tv/:code` with an unknown code redirects to `/tv`, which shows "Room not found"
- Both pages stay noindex and renew the display cookies as the application layout does (`renew_display_cookies`)

**Layout and CSS.**

- A layout of its own for the TV pages: title, viewport, the display font's link, the icons the application layout links, `lang`, one stylesheet. No Tailwind, importmap, Turbo, Stimulus or telemetry tags
- One plain CSS file served by Propshaft, for example `app/assets/stylesheets/tv.css`, with the dark colors as fixed hex or `rgba()`. Tickets 261 to 264 add to this file
- No script yet: the form needs none

**The code form.** As Components > TV code form: a plain GET form to `/tv`, **Room code** with `autofocus` in every showing, the two Card colors as radio inputs a remote can move between, the marked one with its tick, the error line's height always kept.

**The room's frame.** `/tv/:code` in every state: hidden h1 "Room CODE", the left column (empty for now but for the 4.5vh status row) and the rail. The rail has the room tile (code and host, playing and ended only), "Players" with "Scores hidden" at its right where it applies, and a row per player as `games/_scoreboard` shows them in the same state: dot, name, bot mark, score or hidden mark, claiming row, Locked and Forfeited tags, Win by 2's mark. Reuse the helpers and model methods the big screen's partials use, so the two agree; the markup is the TV's own. The whole room is one partial, so ticket 261 can serve it as the polled fragment.

**The banned-features spec.** In `spec/assets/`: it reads every TV CSS and JS file, found by a pattern so a later file is covered, and fails naming the file, line and feature for each item of SPEC's "Not used in its CSS or script" list. Flex `gap` fails; `gap` in a grid rule passes. `min(`, `max(` and `clamp(` fail in CSS, `minmax(` passes. In JS, `Math.min(` and `Math.max(` pass. An example per item, on an inline sample, proves the check catches it.

Must not touch: the big screen, the player screen, `public/406-unsupported-browser.html`, and the big screen's fit rules ticket 258 changes.

## Acceptance criteria

- With a Samsung TV user agent (Tizen 5.5, Chrome 69), an old desktop Chrome and a current Chrome, `GET /tv`, `GET /tv/:code` and `GET /clock` answer `200`; `GET /` and `GET /games/:code` still answer `406` to the first two
- `/tv?code=` with a room's code in lower case with spaces around it redirects to `/tv/CODE`
- `/tv?code=` blank or unknown answers with the form, "Room not found", an empty Room code field and the submitted card colors marked
- Submitting Color-blind sets `card_colors` for a year; submitting Classic deletes it; `/tv` with no params changes nothing
- `/tv/NOPE` redirects to `/tv` and the page then shows "Room not found"; opening `/tv` again no longer does
- Titles are "TV screen · Onset" and "TV screen · Room CODE · Onset"; both pages send noindex
- The TV pages' HTML holds no importmap, Turbo, Stimulus, Tailwind or telemetry tag, and no link or control on `/tv/:code`
- Room code has focus when `/tv` opens and when it shows "Room not found". Keyboard alone fills the form, changes the card colors and submits it. Each control's focus ring is the `tv-focus` ring, and it differs from the marked option's look
- The scoreboard shows what the big screen's does: scores hidden with Hide scores while playing and shown once ended, Locked, Forfeited, the claiming row, bots marked
- At 1920×1080, 1920×980, 1536×780 and 1280×720, measured in a real page: the form and, with 8 players of 20-character names while playing, the rail have no page scroll, stay inside the 5% margin and overlap nothing, and a long name ends in an ellipsis
- The banned-features spec passes on the TV files and fails on each sample

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: request specs for the three user agents over `/tv`, `/tv/:code`, `/clock`, `/` and `/games/:code`; request specs for the form's codes, cookie and titles; the banned-features spec with its samples; system specs for focus, keyboard use and the fit at the four sizes. Existing specs this touches: `spec/requests/{clocks,page_titles,telemetry,html_lang,display_cookie_renewal,card_colors,search_engines}_spec.rb`. `spec/support/system/play_area_fit.rb` has `LONG_NAMES` and `rect` for the fit.

## Out of scope

- The state route, the script and polling (261), the board (262), the band (263), the ended state, the redirects and the 406 message (264)
- `jtTrack` events: the TV pages have no telemetry (SPEC §17)
- Rows for the TV screen in `bin/screens`

## Comments

Decided: the TV scoreboard has no Win by 2 mark, because the big screen's scoreboard has none (it is on the waiting hero and the player screen) and no board draws one. Instead of: the "Win by 2's mark" Scope lists for the rows.

Decided: a submit whose Card colors value is missing or unknown leaves the cookie alone, as the settings menu's request does. Instead of: taking it as Classic and deleting the choice.

Decided: `bin/next-ticket --check` flags gem advisories only (bootsnap, kamal, rdoc, rubyzip), so they are left to fix-check; the importmap audit and Brakeman, run on their own, found nothing. Instead of: updating gems here.

Decided: `spec/requests/settings_sources_spec.rb`, which keeps the theme colors in one file, now excepts `tv.css`, because SPEC has the TV's colors as fixed values in its own file. Instead of: a second source for the page color hidden from the check.

Deferred (batch tv-specs): Keep one copy of `end_game`, the one-line helper that ends a room (`game.update!(status: :ended, board: [], deck: [], discard: [])`), now written the same in `spec/requests/tvs_spec.rb` and `spec/requests/games/forfeited_tag_spec.rb`: move it to a module in `spec/support/` that request specs include, and call it from both files. Also in: the same update written inline in `spec/requests/tvs_spec.rb:243`, `spec/requests/tv_ended_spec.rb:12`, `spec/requests/tv_state_spec.rb:47`, `spec/requests/games/main_screen_link_spec.rb:10`, `spec/system/tv_screen/end_and_replay_spec.rb:18` and `spec/system/tv_screen/leave_link_fit_spec.rb:58`.

Deferred (batch records): In `SPEC.md`, make Settings menu's opening line agree with Views & UX ("every page the app renders, all but the static error pages and the TV screen") and make Deck levels' "Where it replaces the count" name the TV screen's deck line with the big screen's, in place of "both lines".

Deferred (park): Move the facts the TV partials re-derive from the big screen's into one place both read, as 263 did for the band with `BandHelper`: a helper for a scoreboard row's state (claiming, forfeited, greyed, and which tag it wears) used by `app/views/games/_scoreboard.html.erb` and `app/views/tvs/_scoreboard.html.erb`; a `Game` method for the podium's columns in display order with each one's slot (second, first, third, missing places left out) used by `app/views/games/_board.html.erb` and `app/views/tvs/_ended.html.erb`; and the number of bars a deck level lights beside `Game#deck_level` (`app/models/game.rb`), read by `app/views/games/_deck_marker.html.erb` and `app/views/tvs/_deck_line.html.erb`. Each screen keeps its own markup and classes; nothing a viewer sees changes. Parked in docs/tidy-backlog.md.
