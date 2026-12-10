# 153: Specs for ticket 48's uncovered remove-bot criteria

Status: deployed
Kind: behavioural
Blocked by: 154
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: Behind the scenes: the remove control's fit, look and focus move have specs.

## Request

Deferred from 48. Behind the scenes: three of this ticket's criteria have no spec. (1) "on the big screen at 1280×800 and 1280×720 with 8 long-name players the pills, the remove controls and the add-bot control sit inside the play area, each remove control at least 24×24": `spec/system/bots/remove_bot_fit_spec.rb` covers only the host's player screen, and the big screen fit specs (`waiting_long_names_spec.rb`, `waiting_pills_spec.rb`) never look at `[id^=remove_bot_]`, so "the remove control always shows in full" (SPEC §8 Fit) is unasserted on a truncated pill. (2) "in both themes the control takes DESIGN v10's values": no spec reads the remove control's colors, as the add control and the host row have look specs. (3) `app/javascript/controllers/remove_bot_controller.js` has no test for its 3-second lapse, its "the user moved the focus" branch or its "target disabled" branch. Write the specs, one per criterion, on the big screen and the host's player screen, in both themes, and check the add-bot control's specs for any other criterion of the same kind with no assertion. No behaviour change.

## Spec references

No spec change: the behaviour is specified and built (ticket 48); this ticket only asserts it.

- SPEC.md, AI opponent > Removing a bot (Keyboard focus: the next bot's control, else the previous one's, else `add_bot_easy`; Easy disabled by a concurrent add leaves the focus to the page; an ignored removal moves nothing); Adding a bot (Levels: three presses of Enter, the focused button keeping the focus)
- SPEC.md, 8. Big screen (Fit: the dot, the ✓, the bot mark and the remove control always show in full on a truncated pill), 8. Player screen (1. Waiting, the host's own screen)
- SPEC.md, Shared: 7. Realtime > Hooks that must survive any markup change (Keyboard focus survives a redraw)
- docs/design-system.md v10: Components > Remove control (the size table, Resting, Hover, Keyboard focus); Shared: Rules added in v10; Screens > Big screen, Waiting pills (the small pill's 28×28 control)

## Scope

Specs only, under `spec/`. Each new or extended spec file stays under 8 s (`bin/test-all` names any over it): split by `describe` group where it would not.

- **Big screen fit with remove controls.** At 1280×800 and 1280×720, 8 players with 20-character names of whom 3 are bots (the "waiting fit" shared context with `LONG_NAMES` and `bot_count`): every remove control is inside its pill's box and inside the play area (`#board`), is at least 24×24 CSS px, and is the small pill's 28×28. On a bot's pill whose name is truncated (cut by the cap, as `waiting_pills_spec.rb`'s wide-name case does), the remove control still shows whole within the pill. The add-bot tile, which sits in the rail, not the play area, is wholly inside the window above the rail's rows at both sizes. Count the remove control among the pill parts the waiting fit helper holds whole (its `[data-pill-part], [data-bot-mark]` list), so every waiting fit spec with bots checks it, rather than a second measuring helper
- **Remove control look, both themes, both screens.** DESIGN v10 spot checks, as the add-bot look specs do: at rest transparent background and the glyph in secondary text (`gray-400` dark, `gray-600` light); hovered, where the device hovers (the big screen, the host's computer player screen), the raised borderless fill and primary glyph (`gray-800` with white on the big screen and `gray-50` on the player screen in dark; `gray-200` with `gray-900` in light); on keyboard focus the 2px `blue-500` outline at 2px offset; never a red or green color in any of those states. On the big screen in both themes and on the host's player screen in both themes
- **The focus controller's branches**, through system specs, each moving no focus where the code's guard says so:
  - the 3-second lapse: a pending move older than 3 s moves nothing when the pressed control later goes
  - the user moved the focus: after the press, a focus the user put on another control stays there when the pressed control goes
  - the target disabled: when the pressed control goes while `add_bot_easy` is disabled (a concurrent add took the freed color, the last bot removed), the focus is not put on Easy and falls to the page, as SPEC says
- **Add-bot, the same kind of gap.** The one criterion found unasserted: SPEC Adding a bot's "three presses of Enter, the focused button keeping the focus" is asserted on the big screen (`keyboard_focus/big_screen_spec.rb`) but not on the host's player screen's add-bot row. Add that spec: keyboard focus on the row's "Add Easy bot", Enter three times adds "Easy bot", "Easy bot 2", "Easy bot 3" and the focus stays on "Add Easy bot". Every other criterion of tickets 68 and 70 (values in both themes, disabled gray, Room full and `aria-describedby`, the focus outline, the no-page-scroll sizes, telemetry) already has an assertion
- **Set-up.** Open rooms through the one set-up helper ticket 154 puts in `spec/support/system/`, never a new copy; shared measuring helpers live in `spec/support/`, per CLAUDE.md Testing
- Must not touch: anything under `app/` or `config/`, except as the next bullet allows
- **When a new spec fails on the code:** the criteria are ticket 48's, already decided, so fix the CSS or markup to meet SPEC and DESIGN v10 in this ticket, a fix that changes nothing else a user sees. A fix that needs more than that, or that SPEC and DESIGN do not settle, becomes a `Deferred:` paragraph and the spec stays pending with its reason

## Acceptance criteria

- At 1280×800 and 1280×720 with 8 long-name players, 3 of them bots, each big screen remove control is inside its pill and `#board`, at least 24×24 and 28×28; the waiting fit helper counts the remove control among the parts a pill holds whole, and the existing waiting fit specs still pass with it
- On a bot's pill whose name ends in an ellipsis, the remove control's box lies wholly within the pill's box with a width above 0
- At both sizes the add-bot tile lies wholly inside the window, above the rail's first row
- In dark and light, on the big screen and on the host's player screen, the remove control at rest has a transparent background and the secondary text color; hovered (big screen, and the computer player screen) it takes DESIGN v10's raised fill and primary glyph; keyboard-focused it shows the 2px `blue-500` outline at 2px offset
- No computed color of the remove control, at rest, hovered or focused, is a red or green of the Tailwind palette
- A keyboard-pressed remove control whose bot goes more than 3 s after the press moves no focus
- A keyboard-pressed remove control whose bot goes after the user has focused another control leaves the focus on that control
- A keyboard-pressed remove control of the last bot that goes while `add_bot_easy` is disabled leaves the focus on the page (`document.body`), not on Easy, with no console error
- On the host's player screen, with keyboard focus on "Add Easy bot", three presses of Enter add three Easy bots and the focus stays on "Add Easy bot"
- No file under `app/` changes unless a new spec failed on the code first (Scope, last bullet), and then only CSS or markup the commit message names
- Every new or changed spec file runs under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: each spec above is the work. Write each and run it on the current code; it should pass as built. One that fails is a finding: follow Scope's last bullet.

## Out of scope

- Any change to how the remove control, the add-bot control or the focus move behaves or looks
- A JavaScript test runner or any npm tooling (CLAUDE.md, Stack guardrails: Importmap, no bundler)
- Exporting or reshaping `remove_bot_controller.js` for tests, beyond reading the page it runs in
- The bot room set-up helpers themselves (154), the add-bot partial (158), the height-step literals (161)
- Remove control sizes at 1920×1080 (44×44) and on the 24px pill (36×36), and the landscape and computer roster sizes: not among ticket 48's criteria

## Comments

Triage 153, 2026-12-10: ready. No spec change: SPEC AI opponent > Removing a bot and Adding a bot, §8 Big screen Fit and DESIGN v10 Components > Remove control already say what the specs assert. Gate 5: no spec edit to check; open tickets 154 (bot room set-up helpers), 158 (one add-bot partial) and 161 (height steps in `play_area_fit.rb`) touch the same spec files or the views these specs read, with no behaviour of their own, so none conflicts. The add-bot search: tickets 68's and 70's criteria each have an assertion but the host's player screen keeping the add-bot focus through three presses of Enter, which SPEC Adding a bot states and only the big screen asserts.

Decided: no spec change, Kind behavioural, because the ticket adds specs for behaviour SPEC and DESIGN v10 already settle and changes nothing a user sees. Instead of: a SPEC line about the 3-second lapse, an implementation guard for SPEC's "a removal the server ignores moves nothing".

Decided: Blocked by 154, so the new system specs open their rooms through the one helper 154 moves into `spec/support/system/` instead of adding a fourth copy of the host's join and the big screen's open. Instead of: building first and leaving 154 another copy to fold in.

Decided: the controller's branches are driven through system specs in Chrome, with the page's clock or focus set from the spec (for instance a big screen without the host cookie, whose refused tap leaves the pressed control in place so the spec then removes the bot itself, and `Date.now` advanced past 3 s from a script instead of a sleep), because the repo has Importmap and no JS test runner, and adding one is a stack change CLAUDE.md asks to flag. Instead of: a JS unit test runner, or exporting the controller's internals.

Decided: the scope adds the host's player screen keeping the add-bot focus through three presses of Enter, because the request asks to check the add-bot specs for any criterion of the same kind with no assertion and this is the one found. Instead of: leaving it for a request of its own.

Decided: the remove control is counted among the parts the "waiting fit" helper holds whole, because then every waiting fit spec with bots, the sweeps included, checks SPEC Fit's "the remove control always shows in full", with no second measuring helper. Instead of: a separate remove-control fit check in one file.

Decided: the 48 criterion's "the add-bot control sit inside the play area" is asserted as the add-bot tile inside the window above the rail's rows, because the tile sits in the rail, not in `#board`, as DESIGN v8 places it. Instead of: asserting the tile inside `#board`, which the layout never put it in.

Decided: a new spec that fails on the code is fixed in this ticket when the fix is CSS or markup meeting SPEC and DESIGN v10, and otherwise deferred, because the criteria are ticket 48's, already decided, and a narrow fix to meet them is the ticket's purpose. Instead of: parking the ticket on the first failing spec.

Decided: Priority low, Feature AI opponent (ticket 48's), Model and Security empty, because the work is specs for built behaviour, not logic other code depends on, and it changes no permission or data. Instead of: Priority normal.

Deferred: Make the remove-bot specs from ticket 153 able to fail. In `spec/system/big_screen_fit/waiting_remove_controls_spec.rb` (truncated bot name), the check takes the pill's last part as the remove control without checking it is one, so a missing control passes as long as the check mark sits inside the pill: find the control by its own selector and assert it exists. In `spec/system/bots/remove_bot_focus_spec.rb`, the "target disabled" example passes with or without the guard in `remove_bot_controller.js`, since a browser ignores `focus()` on a disabled button: drive the branch so the example fails when the guard is removed (for example by spying on the target's `focus` call). Check the other examples in both files for the same kind of assertion that holds whatever the code does. Filed as 168.

Deferred (minor): The waiting fit helper in `spec/support/system/play_area_fit.rb` checks the pill parts are held whole twice, once in Ruby (`expect_pill_parts_whole`) and once in the waiting misfits script, with the pill parts selector list written in both: keep one check and one selector list, as ticket 167 did for the inside-the-board check. Filed as 169.

Deferred (minor): Tidy `spec/system/big_screen_fit/waiting_remove_controls_spec.rb`: drop the first example's inside-the-board and inside-a-pill checks that `expect_waiting_fits` already makes; write the truncated-pill example's box-inside-box check (and any other four-sided containment check in the file) through one shared helper in `spec/support/system/play_area_fit.rb` with the 0.5px slack; and have the add-bot tile fit example measure the add-bot group (`[role=group][aria-label='Add a bot']`), asserting it exists, not the `#room_tile` wrapper, which is an empty div that still passes without it. Filed as 174.

Deferred (minor): Rename the example in `spec/system/bots/remove_bot_focus_spec.rb` called "moves nothing when the bot goes within 3 seconds, to confirm the lapse is what held it back": it asserts the opposite, that the focus moves to the next bot's remove control when the bot goes within 3 seconds. Check the file's other example names against what each asserts. Filed as 175.

Deferred (minor): One `tab_to` helper in `spec/support/system/keyboard_focus.rb` for the "press Tab until X has focus" loops in `spec/system/bots/remove_bot_look_spec.rb` (`focus_by_keyboard`), `spec/system/bots/host_player_screen_spec.rb` and `spec/system/bots/add_bot_look_spec.rb`, failing after a bounded number of presses instead of looping until the suite timeout when a control never takes focus. Filed as 176.

Deferred (minor): Split the system spec files `bin/test-all` names over 8 s by their describe groups, as CLAUDE.md's Testing rule asks: `spec/system/bots/host_player_screen_spec.rb` (9.8 to 10 s) and the others it names in a full run; `spec/system/big_screen_fit/waiting_remove_controls_spec.rb` sits at 7.8 s, split it too if a full run names it. Filed as 177.
