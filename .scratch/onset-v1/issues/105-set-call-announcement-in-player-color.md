# 105: The SET! call announcement takes the caller's color

Status: deployed
Kind: visual
Blocked by:
Priority: high
Feature: Claiming a SET
Model:
Effort:
Changelog: When a player calls SET!, the big screen's announcement and the other players' screens show the call in that player's color.

## Request

When a player calls SET!, show the announcement with the player's color.

## Spec references

- SPEC.md, 8. Big screen (`/games/:code`), Announcement band (the Claiming line) and the Scoreboard bullet (the claiming row keeps solid yellow)
- SPEC.md, 8. Player screen (`/games/:code/controller`), state 3 (Claiming, mine: stays yellow) and state 4 (Someone else claiming)
- SPEC.md, Shared: 10. Cards and visual system, Visual system (the meaning table's yellow-400 row, Player colors, Countdown rings)
- SPEC.md, AI opponent, How a bot plays (Its claim: shows on every screen as a person's)
- SPEC.md, Shared: 7. Realtime: no change (the band and the status panel render from the claim's player, whose color is fixed for the room)
- docs/design-system.md: Shared: Tokens (Caller shades); Shared: Themes (v6), tinted panels (Someone else claiming, Band Claiming) and countdown progress; Shared: Rules added in v12; Components > games/_announcement, players/controller/_status_panel, players/controller/_button_ring, Bot mark; Screens > Big screen, Player screen during play; Open questions (a hex outside the presets); Changelog v12. Boards: `claim-big-dark`, `claim-big-bot-light`, `claim-p8-dark`, `claim-l-light`, `claim-c-dark`, `claim-colors-sheet`

## Scope

While a claim runs, the announcement to everyone but the claimer shows in the caller's color instead of yellow: the big screen's Claiming band, the other players' status panel and the ring around their disabled SET!. Nothing else changes color.

**Views.** The caller is `game.claiming_player`, a bot included. Each of the three elements carries the caller's hex as an inline custom property, `--caller` (a validated `#RRGGBB`, as `style="background-color: <%= p.color %>"` already is elsewhere) and a hook attribute, `data-caller`, and takes the shades from CSS. No class names a theme or a player color, so Classic, Color-blind and both themes draw the same markup.

- `app/views/games/_announcement.html.erb`, the Claiming branch (`game.claim_active?`): the panel's `bg-yellow-400/10 ring-yellow-400 light:bg-yellow-50 light:ring-yellow-500` become the `tint` fill and the 2px `ring` edge (still `ring-2 ring-inset`, same size); the countdown ring's `stroke` and `digits`, the name and the bot mark take `strong`. "is calling SET!" stays the primary text color. The band stays 9rem tall
- `app/views/players/controller/_status_panel.html.erb`, the `:other` variant: `border-yellow-400 light:border-yellow-500` become the 2px `ring` border, the panel surface (`bg-gray-900`, `light:bg-white`) stays and takes the `tint` over it; the name takes `strong` bold; the dot stays the player's own color; "is calling SET!" stays `gray-300` dark and `gray-700` light; the bot mark stays as is (neutral, `gray-400` and `gray-600`, as `_bot_mark` defaults). The panel gets no ring of its own. The slot's sizes (64px portrait, 144×104 landscape, 248×76 computer) do not change
- `app/views/players/_controller_status.html.erb`, the "someone else is claiming" case: the SET! ring's `stroke: "stroke-yellow-400 light:stroke-yellow-600"` becomes `strong`, on the `[data-set-slot]` or the ring's own element carrying `--caller` and `data-caller`; `players/controller/_button_ring` keeps its track (`gray-800` dark, `gray-300` light). The disabled SET!'s seconds (`gray-200` dark, `gray-800` light) and its small "SET!" label stay neutral, and its `aria-label` is unchanged
- The comment at the top of `_announcement.html.erb` ("Light panels ... yellow 500") and the one above the "someone else is claiming" case ("the seconds inside the yellow ring") are rewritten, not left naming yellow

**CSS** (`app/assets/tailwind/application.css`), keyed on `<html>` like every themed value, no markup that depends on the theme.

- The Caller shades block (docs/design-system.md, Shared: Tokens): `--caller-tint`, `--caller-ring`, `--caller-strong`, derived from `--caller` with `color-mix(in srgb, ...)`: `tint` 10% alpha in dark and 12% in light (`color-mix(in srgb, C 10%, transparent)`); `ring` is `C` in dark and `C 70%` with black in light; `strong` is `C 70%` with white in dark and `C 55%` with black in light. One rule, its selector listing every element that sets `--caller` (`[data-pick-ring]` from ticket 104, `[data-caller]` from this ticket), the light values under `@variant light`. Ticket 104 adds `ring`, this ticket `tint` and `strong`: whichever builds first creates the block, the other adds its shades to it, never a second block or a second formula
- Tailwind utilities that read the shades (`bg-(--caller-tint)`, `ring-(--caller-ring)`, `border-(--caller-ring)`, `text-(--caller-strong)`, `stroke-(--caller-strong)`) or a small class each, whichever fits the build; no value copied into the markup

**Specs to change.** The examples that assert the old yellow are rewritten to the caller's shades, not deleted: `spec/requests/games/playing_spec.rb` ("fills the status slot with the caller's name ... `border-yellow-400`"), `spec/requests/games/bot_mark_in_play_spec.rb` (the band's mark `text-yellow-400 light:text-yellow-800`), `spec/system/big_screen_theme/light_values_spec.rb` (the band's `yellow-50`, `yellow-500` and the dark `mix("yellow-400", 10)`). Search `spec/` for any other example that reads the band, the panel or the SET! ring as yellow (searched: no others at triage). The scoreboard-row examples (`playing_spec.rb` line 15, `realtime_sync/claim_spec.rb`) and the claimer's bar (`playing_landscape_spec.rb`, `light_play_spec.rb`) stay as they are and must keep passing.

Searched for the same flaw (a place that shows a claim in progress as yellow): the band and the status panel and the SET! ring are the only announcements to others; the scoreboard rows and chips (`games/_scoreboard`, `players/controller/_scoreboard`) and the claimer's own bar and landscape block (`_status_panel` `:claim`, `_controller_status` `data-claim-block`) are yellow on purpose and stay; `_announcement`'s flash panels, No Set, Refused and the locked panel use meaning colors and are untouched. No other view names yellow for a claim (the end screen's ★ is a podium mark).

Must not touch: the scoreboards and the claimer's own screen, the pick ring and the board (ticket 104), the other band and panel states, the claim rules, timers and lockout, `Game#broadcast_game_state`, the streams and versions, the data model. No route, migration, column, telemetry event or new broadcast.

## Acceptance criteria

Markup (request specs):

- While a claim runs, `GET /games/:code` renders the Claiming band with `data-caller` and `--caller` set to the claiming player's color, and no `yellow` class on the band, its ring, its name or its bot mark; "is calling SET!" carries no caller class
- `GET /games/:code/controller` as another player renders the status panel and the SET! ring's element with `data-caller` and `--caller` set to the caller's color, no `yellow` class on either, the panel's dot unchanged, "is calling SET!" and the disabled SET!'s seconds and label in their neutral classes
- A bot caller: the same, with the bot's own color, and the band's bot mark in the name's shade; the panel's bot mark neutral
- Each of the 8 presets renders its own hex as `--caller`; the markup carries no preset hex or shade value anywhere else
- Unchanged: the claiming player's row on the big screen's and the player screen's scoreboards is solid `yellow-400` with `gray-950` text; the claimer's own screen (the "Your SET!" bar, the landscape and computer block, the ring, the n/3 count) is yellow, and has no `data-caller`; the No Set, Refused, Correct, Wrong, Time's up and locked-out panels have neither `data-caller` nor `--caller`
- The band and the panel in a room update and in a page load carry the same color for the whole claim (the player's color does not change mid-claim), and the room update renders them with no new broadcast, stream or version

Look (system specs in headless Chrome, reading computed styles; each of 8 presets in dark and in light, `Player::PRESET_COLORS` order):

- Band: the 2px edge is the `ring` shade (dark `C`; light `#A2352A`, `#208F4F`, `#A9890A`, `#6C3E7F`, `#12846D`, `#A31545`, `#008494`, `#618834`); the fill is the `tint` (10% dark, 12% light of `C`); the name, the seconds and the countdown's progress stroke are the `strong` shade (docs/design-system.md, Shared: Tokens, tables: dark `#EE8277`, `#6DDB9C`, `#F5D657`, `#B98BCC`, `#5FD0BA`, `#F06292`, `#4DD0E1`, `#AED580`; light `#7F2A21`, `#19703E`, `#856C08`, `#553164`, `#0E6756`, `#801036`, `#006775`, `#4C6B29`); the track stays `gray-700` dark and `gray-300` light
- Status panel: the 2px border is `ring`, the fill is the `tint` over `gray-900` (dark) or white (light), the name is `strong`, "is calling SET!" is `gray-300` dark and `gray-700` light, the dot is `C` in both themes. The SET! ring's progress is `strong` and its track `gray-800` dark and `gray-300` light
- Contrast, computed from the rendered colors with the tint composited on what is under it: the name and the seconds 4.5:1 or more on the tint (the tightest, light yellow in light, is 4.59:1); the edge and the border 3:1 or more against the page and the tint; the progress 3:1 or more against its track. These hold for all 8 presets in both themes
- The same rendered markup takes the dark values and the light values: switching the theme on the open page (the way the settings menu does, no new render of the band or the panel) changes every value above
- The band stays 9rem tall, and the status slot, the SET! ring and the board keep their rectangles, in every layout (375×667, 667×375, 1024×640 and the big screen at 1920×1080 and 1280×720), before and after the claim starts
- A color that is not a preset (a hex set directly on the player) gets the same formula with no error and no clamping
- The claiming rows of both scoreboards and the claimer's own bar compute `yellow-400` as before, in both themes

## Verification

`bin/test-all && bundle exec standardrb`

Write first, and run them red before the code: the request examples for `data-caller` and `--caller` on the three elements and for the unchanged yellow rows and states; then the system specs for the computed shades (both themes, the 8 presets), the contrast ratios, the theme switch and the unchanged rectangles. Each system spec file stays under 8 s: split the dark and light examples into files of their own if the 8 presets in both themes run longer. Shared helpers (a contrast ratio, the preset shade tables, a color-mix reader) go in `spec/support/system/`, reusing what ticket 104's specs already put there.

## Out of scope

- The pick ring on the cards and the broadcast of picks (ticket 104)
- Scoreboard rows and chips on both screens, and the claimer's own "Your SET!" bar, block and ring: they stay yellow
- The No Set, Refused, Correct, Wrong, Time's up and locked-out panels
- A ring of its own on the status panel
- Clamping the lightness of a player color that is not a preset
- Redrawing the older claiming boards on the canvas, or editing `docs/design-system.md` beyond what this build's commit changes in the code it describes (none expected)
- A new telemetry event, route, column or migration

## Comments

Decided: Priority high, the owner asked for 104 and 105 first (2026-12-02). Triage keeps it. Instead of: priority set by triage.

Design gap: SPEC §10's meaning table gives yellow to "a claim in progress" (the big screen's Claiming band, scoreboard entries, the claim bar), and §8 Big screen and §8 Player screen state 4 draw the call in yellow, so the request contradicts the spec until it says which places leave yellow and how much of each takes the caller's color. Triage settles each in SPEC (§8 Big screen Announcement band, §8 Player screen state 4, §10 meaning table) before the design pass.

**Which places show the call in the caller's color.** The call is announced on the big screen's Claiming band ("Alex is calling SET!") and on every other player's screen (status panel "Alex is calling SET!", the disabled SET!'s yellow ring); the caller's row on both scoreboards turns solid yellow.

**1.** The big screen's band and the other players' status panel, scoreboards keep yellow (recommended: they are the two announcements, and yellow stays the one sign of whose row is claiming)

**2.** The big screen's band only

**3.** The band, the status panel and the claimer's scoreboard row on both screens

**How much of the announcement takes the color.** The player colors include a yellow, a light green and a light teal, so a tint and text in the caller's color would need shades that read in both themes, which the design pass picks.

**4.** The panel's ring, tint, countdown and name take the caller's color, the other words stay in the neutral text colors (recommended: reads as the caller's announcement at a glance)

**5.** Only the ring and the name take it, the panel keeps its yellow tint

**The caller's own "Your SET!" bar.** It is yellow today, with the ring and n/3 count.

**6.** Stays yellow (recommended: it is the player's own state, not an announcement to others)

**7.** Takes the player's own color too

Decided: the call's announcement takes the caller's color on the big screen's Claiming band and on every other player's screen, the status panel and the ring around the disabled SET! (SPEC §8 Big screen Announcement band, §8 Player screen state 4, §10 meaning table and Player colors), because they are the two places the room is told who is calling and the ring is the same countdown the panel shows. Instead of: the big screen's band only, or the band, the panel and the scoreboard rows. Both scoreboards keep solid yellow for the claiming row, so yellow stays the one sign of whose row is claiming, and the yellow row in the meaning table now names the scoreboard entries and the claimer's own bar.

Decided: the panel's tint, its ring and countdown, the seconds and the name take the caller's color, and the other words stay in the neutral text colors (SPEC §8 Big screen Announcement band), because the panel then reads as the caller's at a glance. Instead of: only the ring and the name, the tint staying yellow. The shades are the design pass's, one per player color and theme, so the name and the seconds hold the §10 text contrast on the tint for all 8 colors, light yellow, green and teal included.

Decided: a bot caller shows in its own color like a person, and a player color near a meaning color (red, green, purple) leaves the panel's meaning to its words, because every player has a color and the words say whether it is a call, a find or a miss (SPEC §8). Instead of: a bot's claim keeping yellow, or keeping the preset colors away from the meaning colors.

Decided: the caller's own "Your SET!" bar stays yellow, with its ring and n/3 count (SPEC §8 Player screen state 3, §10 Player colors), because it is the player's own state, not an announcement to others. Instead of: the bar taking the player's own color too.

Decided: no change to realtime (SPEC §7) or the data model: the band and the status panel already render from the claim's player, whose color is fixed for the room, and a pick broadcast never redraws them, because the color cannot change during a claim. Instead of: a new version field or stream.

Decided: briefed with 104 in one round (brief 20261202-104-105), on the same six boards, because both change what the room sees while one claim runs, on the same two screens; the existing claiming boards are left as drawn, as 104's `Decided:` line says. Instead of: a round of its own.

Decided: design entry v12 replaces these existing rules in docs/design-system.md, each one the request or the brief asked for: the tinted panels table's "Band, Claiming" and "Someone else claiming" rows, the countdown progress row's yellow entries, the bot mark's band name color in Claiming (was `yellow-400` dark and `yellow-800` light), the `_status_panel` someone-else-claiming variant, the "yellow-400" row of the quoted SPEC §10 meaning table and the quoted player colors line (both corrected to SPEC), and the v6 notes that gave light yellow panels a 500 border. No `done` or `deployed` screen is left breaking a new rule: the older claiming boards are left as drawn and the design system says the v12 boards win. Instead of: asking, since nothing went beyond the request.

Decided: SPEC §8 Player screen state 4 lists "its countdown ring" among what takes the caller's color. The design reads it as the SET! ring, the only countdown on that screen, and gives the status panel no ring of its own, because the panel has none today. Instead of: adding a second ring to the panel. Triage may reword that sentence of the spec.

Design question: the shades are checked on the 8 presets only; a pre-54 room's player may hold any hex (`Player#color` is checked on create only). A very light hex (near white) fails the dark tint's visibility and the light ring's 3:1, and a very dark one fails the dark ring's 3:1 on `gray-950`. Triage: decide whether the build clamps the lightness of an off-preset color before the formula, or leaves such a room as it is. The same hex draws the pick rings of ticket 104.

Decided: SPEC §8 Player screen state 4 now reads "the panel's tint, its border and its name, and the SET! ring's progress (the panel has no ring of its own: the SET! ring is the screen's one countdown)", settling the design's reading of "its countdown ring", because the panel has no ring today and the design adds none. Instead of: a second ring on the status panel.

Decided: a player color that is not a preset is not clamped, the build applies the formula as it is (design system, Open questions), the same as ticket 104, because every room from before ticket 54 is long gone, the idle cleanup removes a room 24 hours after its last update, and a new player or bot takes a preset (SPEC §4). Instead of: clamping the lightness of an off-preset hex before the formula.

Decided: the Caller shades block in `app/assets/tailwind/application.css` is shared with 104: this ticket adds `tint` and `strong`, 104 adds `ring`, whichever builds first creating the block, its selector listing `[data-pick-ring]` and `[data-caller]`, because the two tickets use one formula and no `Blocked by:` is needed. Instead of: a block per ticket, or blocking one on the other.

Decided: the elements take the shades from CSS custom properties on the element (`--caller` inline, `data-caller` as the hook), no class naming a theme or a player color, because the player's color is data and the theme is a CSS variant on `<html>` (SPEC §10 Themes). Instead of: a class per preset color.

Decided: the existing specs that assert the yellow band, status panel and SET! ring (`playing_spec`, `bot_mark_in_play_spec`, `big_screen_theme/light_values_spec`) are rewritten to the caller's shades in this ticket, because the spec changed under them (SPEC §8, §10). Instead of: deleting them or leaving them failing for a later ticket.

Decided: gate 2 holds, because the design entry v12 (commit 2b280d7) is newer than this ticket, the entry covers the request (Caller shades, Components, Screens, Changelog v12) and no `Design proposes` or `Design conflicts` line is open. The `Design question` on off-preset hexes and the one on the panel's ring are settled above. Gate 5 holds: ticket 104 (the pick ring on the same two screens) keeps the picks and shares only the shade block above, 109 (Hide scores) and 110 (Deck levels) touch scores and the deck line, and no undeployed spec change conflicts (the SPEC edits since the last deploy are the 104 and 105 design gaps, which agree). Instead of: asking.

Decided: no Security flag, no Model, because the change recolors two announcements from data the room already shows, with no auth, session, permission or privacy change, and the logic is CSS and markup. Priority stays high, the owner's order of 2026-12-02. Instead of: Security: yes.

Decided: the status panel's tint over its surface is a small class, `caller-tint-over` (a one-color gradient as background-image), and the hook and `--caller` come from one helper, `caller_attributes`, because a Tailwind utility cannot lay an alpha fill over the panel's own background color. Instead of: an arbitrary `bg-[image:...]` value in the markup.
