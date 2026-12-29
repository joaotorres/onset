# 267: The host changes the game options while the room waits

Status: deployed
Security review: done 2026-12-25
Kind: visual
Blocked by:
Priority: normal
Feature: TV screen
Model:
Security: yes
Effort:
Changelog: The host can change the game options while the room waits, with the new Game options button on their own screen.

## Request

Split from 266, part 1 of 2. The host of any waiting room changes its game options, Standard or First to 5, Win by 2, Hide scores and Deck levels, from their own player screen, behind a **Game options** button. Rooms created on the TV screen, which has no option controls, come in 268.

## Spec references

- SPEC.md, Options while waiting (all of it)
- SPEC.md, §4 Data Model: Game's `mode`, `hide_scores`, `deck_levels`, `win_by_two` and its methods; `Game#change_options!`
- SPEC.md, §5, the `PATCH /games/:code/options` row; Rate limits > The host's options control; §6
- SPEC.md, §7, Actions answer 204; Hooks: Keyboard focus survives a redraw
- SPEC.md, §8 Views & UX, Tap feedback; §8 Player screen, state 1 (Waiting) and its no-page-scroll sizes
- SPEC.md, Hide scores, Deck levels and Win by 2 > The choice; Telling the players
- SPEC.md, §17 Setup, Custom events (`game_option_changed`)
- DESIGN (`docs/design-system.md`, v31, ticket 266): Shared: Rules added in v31; Components > Game options button, Game options sheet, Landing mode toggle, Win by 2 checkbox, Hide scores checkbox, Pressed look, Pending look; Screens > Player screen, Waiting (Game options). Boards `opt-wait-p8-dark`, `opt-open-p8-light`, `opt-open-l7-light`, `opt-wait-c8-dark`

## Scope

**The server.**

- `PATCH /games/:code/options`, as SPEC §5's row has it: any of `mode` (`standard`, `quick`), `win_by_two`, `hide_scores` and `deck_levels` (`1`, `0`). `403` without the room's `host_game` cookie; otherwise `204`, whatever was ignored. 30 a minute by `host_limit_key`, a count of its own, declared before the room lookup as the bot controls' is
- `Game#change_options!(changes)`, after the pattern of `add_bot!` and `change_bot_level!`: under the lock, from `waiting` only, writing only when a value changes. A value not sent or not one of the two leaves that option as it is. Win by 2 is taken only with First to 5, and goes off with Standard. Votes, bots and `host_player_id` stay
- The change reaches the player screens, the big screen and the TV screen by the paths they have today. Nothing is written to a User's last game options

**The button and the sheet**, on the host's own Waiting screen only (`shows_bot_controls?` finds it, as for the add-bot control):

- **Game options** at the right end of the "You're in" line on every window size, and the sheet it opens, with the sizes, colors and states of the two Components entries
- The sheet opens on the room's options and stays open through room updates, its own picks included, until Done, Escape or the start of play. The Show QR sheet closes on every update today: this one must not close, blink or lose the focus. The QR sheet stays as it is
- Opening it focuses the selected mode choice; closing it focuses the button. A tap outside does not close it. It can be closed with a pick still out
- A pick sends the one option it changes with the value it moves to, takes the pending look of DESIGN's "The Game options sheet's choices are pending" (through `pending_look.js`), and fires `game_option_changed` on the tap. A refused or failed request gives the option back as the room has it
- With Standard the Win by 2 row is absent and its 44px stay empty

Must not touch: the landing's form and its looks, the big screen's and the TV screen's markup, the settings menu, the ready vote.

## Acceptance criteria

- With the host cookie, each of the four options changes in a waiting room, one at a time, and answers `204`; without it the answer is `403` and nothing changes; an unknown room is `404`
- Win by 2 sent in a Standard room is ignored. Standard turns it off, and First to 5 picked again leaves it off. A bad value, or no option, changes nothing and answers `204`
- A change once play has started or the game has ended is ignored, `204`; one that reaches the lock after the last ready vote is ignored too. A value the room already has writes nothing and broadcasts nothing
- Ready votes and bots are the same after a change
- The 31st change in a minute answers `429` and changes nothing, and leaves the host's bot controls and Start game their own counts
- After a change, another player's Waiting screen, the big screen and `/tv/:code` show the option lines of the options now on, with no reload; a First to 5 room without Win by 2 has no line
- Only the host's own player screen has the button, in a room started on the landing; it is gone once play starts, and the sheet with it
- The sheet stays open, with its focus kept, while the host picks each option, and while another player joins or votes
- On opening, the focus is on the selected mode choice; after Done and after Escape it is on the Game options button; a tap outside leaves the sheet open
- With the keyboard alone the host opens the sheet, changes every option and closes it. The options are in a group named "Game options" and each says whether it is on
- While a pick's request is out its segment or box shows the pending look, and the label of a checkbox stays; under reduced motion the three dots stand still
- The sheet's height is the same with Standard and with First to 5
- `game_option_changed` goes out once per pick with `option` and `to`, and Standard sends no event for Win by 2
- A started game plays by the options last picked: First to 5 ends at 5, with Win by 2 only on a 2-point lead
- A logged-in host's last game options are the same after a change
- Measured in a real page as host, with 8 players of 20-character names, bots among them, and one, two and three option lines: no page scroll at 375×667, 667×375, 640×360, 1024×640 and 1280×800; the button overlaps nothing and the roster is as tall as without it. The open sheet fits each of those windows whole

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: a model spec for `change_options!` (each option, Win by 2's rule, not waiting, no change); a request spec for the route (cookie, bad values, limit, each count its own); system specs for the sheet through updates, focus, keyboard, pending look and the fit. Existing specs near this: `spec/requests/{bots,bot_level,bot_rate_limits,win_by_two,hide_scores,deck_levels}_spec.rb`, `spec/system/bots/{level_control,host_player_screen_focus}_spec.rb`, `spec/system/waiting_invite/`, `spec/support/system/host_room.rb`.

## Out of scope

- Creating a room on `/tv`, the first joiner as host and `created_from` on `game_created` (268)
- An options control on the big screen or the TV screen, and one for the bot choice
- A line for a plain First to 5 room, and a live region announcement of a change

## Comments

Decided: the sheet sits outside `#controller_status` and takes the room's options from the button each update brings, so no update closes it or moves the focus. Written into SPEC §7, Hooks.

Decided: the choices are submit buttons with `aria-pressed` or `role="checkbox"`, not native radios and checkboxes, which would show the new choice before the server took it.

Decided: each option's form has a `<turbo-frame>` of its own, since Turbo cancels a form still out when another is sent from the same page, and an earlier pick would lose its answer. Written into SPEC §7, Hooks.

Decided: a pick the server took shows in the sheet at once, not only with the room update that follows it, so the old choice never flashes back between the two.

Decided: a tap on the mode the room already has is still sent and counted as a pick; the server ignores it, as the spec says.

Decided: committed with CHECK failing on gem advisories only (bootsnap, kamal, rdoc and rubyzip among them), none from this ticket's code.

> *Added by the quick review 20261225-193202.*

Deferred (low): in the Game options sheet, a pick the server has just taken can show its old choice again for a moment. Every room update puts all four options on the sheet (`buttonTargetConnected` in `game_options_controller.js`), so one sent before the pick, by a join or by another pick just before it, that lands after the pick's `204` shows the option as it was, until the pick's own update. Solid Cable polls every 0.1 s in production, so an update can come after a later answer. The room itself is right. First reproduce it with a system spec that holds an earlier update back until after the pick's answer. Filed as 270.

Deferred (batch spec-helpers): move `options`, written the same in `spec/models/change_options_spec.rb` and `spec/requests/game_options_spec.rb`, to `spec/support/`. Filed as 251.

Deferred (park): SPEC §5's route block has `patch :options` among the room's member routes, while `config/routes.rb` has `resource :options, only: [:update]`, answered by `OptionsController`; write the block as the routes file has it. Parked in docs/tidy-backlog.md.

Deferred (batch spec-helpers): Put the "was the player screen's status area redrawn" pair in one place: move `mark_status` and `expect_redrawn` from the "game options" context (`spec/support/system/game_options.rb`) into `SystemPageHelpers` (`spec/support/system/page_helpers.rb`) and have `redraw!` there call them around its `room.update!(flash_claim_id: nil)` instead of writing the same marker script and wait itself. Specs only. Also in: the same two lines inline in `spec/system/countdown_clock_spec.rb:50,52` and `spec/system/stimulus_polish/picks_spec.rb:44,46`.

Deferred (park): Write the check box's look and the main screen link's look once each, as the parked line from 234 asks for the segment: the border, fills, checked colors and focus outline shared by the three `check_box_tag` calls in `app/views/lobbies/new.html.erb` and the `box` string in `app/views/players/controller/_options_sheet.html.erb` (a component class in `app/assets/tailwind/application.css` that takes `checked` and `aria-checked` alike, or at least one local string in `lobbies/new.html.erb` for its three), and the blue, hover, underline and focus classes shared by the Back to the main screen links in `app/views/games/show.html.erb`, `app/views/games/_board.html.erb` and `app/views/players/_controller_status.html.erb`, each place keeping its own size and position; and when the segment's look gets its home, have the sheet's `segment` string read it too. Nothing changes in how any of them looks. Parked in docs/tidy-backlog.md.
