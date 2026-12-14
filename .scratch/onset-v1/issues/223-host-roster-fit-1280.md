# 223: All 8 host roster rows fit at 1280x800

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Waiting room
Model:
Effort:
Changelog: Behind the scenes: a test now checks that all 8 host roster rows fit without scrolling at 1280x800.

## Request

Deferred from 213. On the host's player screen Waiting at 1280×800, with 8 players (the host and 3 bots among them) and both option lines, all 8 roster rows show with no scroll inside the roster, as 213's criterion and DESIGN v23's fit ask; 213 left it until 214's top row and 218's 36px add-bot row were built, and both now are, but no spec checks it (`spec/system/waiting_invite/qr_on_screen_fit_spec.rb` checks only the invite, `eight_players_tall_spec.rb` a guest's room). Add the check beside `eight_players_tall_spec.rb` and, if the roster still falls short, trim the roster column's parts within DESIGN v23 until it fits, keeping no page scroll at 1024×720 and 1280×800.

## Spec references

No spec change. Covered by:

- `SPEC.md` "## 8. Player screen (`/games/:code/controller`)", state 1 Waiting: the roster paragraph (the roster scrolls inside itself only where its rows do not fit) and the no-page-scroll paragraph ("With 8 players and the invite...", which leaves at which windows the roster scrolls to the design pass)
- `docs/design-system.md` "## Shared: Rules added in v23", the "What shows without scrolling, 8 players" bullet (1280×800 all 8) and the roster list bullet (`flex: 0 1 auto; min-height: 0; overflow-y: auto`); "## Shared: Rules added in v24", the "1280×800 Waiting" bullet and the computer header bullet (the footer's 32px goes to the body); the add-bot row at 36px on computer (v23, ticket 218)

## Scope

- Tests only, expected: a probe at triage (host, 4 guests, 3 bots, Hide scores and Deck levels on, so both option lines) measured the host's roster at 1280×800 with `scrollHeight` 352 and `clientHeight` 352 and no page scroll, so the 8 rows already fit since 214 and 218 were built
- `spec/system/waiting_invite/qr_on_screen_fit_spec.rb`, the example that already builds this room ("keeps no page scroll with 8 players, host, 3 bots and both option lines at 1024x720 and 1280x800"): at 1280×800, also expect the roster not to scroll inside itself (`roster_scrolls?` false), and replace the comment that says the 8 host rows wait on 214 and 218 with one naming DESIGN v23's 1280×800 fit as checked here. 1024×720 keeps no row-count check (DESIGN says "about 7" there)
- Only if that check fails: trim the roster column's parts on the computer Waiting within DESIGN v23 and v24's numbers (row heights, the part gap, the add-bot row, the option lines, the header) until all 8 rows fit, with no new token or size outside DESIGN; then the views `app/views/players/_controller_status.html.erb` and the roster partial may change, and nothing else
- Must not touch: the guests' roster gap (ticket 203), the invite and the QR stack (213), the top row (214), the pressed and pending looks (219), the shared helpers ticket 224 moves

## Acceptance criteria

- On the host's player screen Waiting at 1280×800, with 8 players (the host, 4 people and 3 bots, one of each level) and both option lines (Hide scores and Deck levels on), all 8 roster rows show with the roster's `scrollHeight` not over its `clientHeight`
- In that room there is no page scroll at 1024×720 and 1280×800, and the QR tile, Copy link, the big screen link and I'm ready stay inside the viewport, as the spec already checks
- `eight_players_tall_spec.rb` (a guest's room at 1280×800), `eight_players_spec.rb` and `roster_scroll_host_spec.rb` pass unchanged
- `qr_on_screen_fit_spec.rb` stays under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: the `roster_scrolls?` false expectation at 1280×800 in `spec/system/waiting_invite/qr_on_screen_fit_spec.rb`. Expected green on first run (triage measured a fit); if red, it is the failing test the trim makes pass.

## Out of scope

- A row-count check at 1024×720 or 1024×640 (DESIGN gives "about 7" and "about 5")
- Moving the copied "host room of eight" setup (here and in `roster_scroll_host_spec.rb`) into a shared helper
- Any change to the guest's roster, the invite or the QR

## Comments

Decided: no spec change, because SPEC §8 leaves at which windows the roster scrolls to the design pass and DESIGN v23 already says all 8 rows show at 1280×800; this ticket adds the check. Instead of: writing the 1280×800 fit into SPEC.

Decided: the check goes into `qr_on_screen_fit_spec.rb`'s 1280×800 pass, which already builds this exact room, beside `eight_players_tall_spec.rb` in `spec/system/waiting_invite/`, because a new example there would copy the room's setup a third time (CLAUDE.md Testing) and add a slow system example. Instead of: a new host example in `eight_players_tall_spec.rb`.

Decided: Priority low, because the fit already holds (a probe at triage measured 352 of 352 at 1280×800, no page scroll) and this only adds its check, deferred from 213. Instead of: normal.

Decided: no view trim, because the new `roster_scrolls?` check passed on its first run (the fit already held, as triage measured), so the test was never red. Instead of: trimming the roster column.
