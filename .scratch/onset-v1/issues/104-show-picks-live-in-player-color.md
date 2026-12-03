# 104: Show a player's picks in real time, in their color

Status: deployed
Kind: visual
Blocked by:
Priority: high
Feature: Claiming a SET
Model:
Security: yes
Effort:
Changelog: Everyone else now sees the cards a player picks while calling SET!, as they tap, ringed in that player's color.

## Request

Show players' picks in real time, using the player's color.

## Spec references

- SPEC.md, 11. Selection submission UX (decision), Everyone else sees the picks, live (the whole bullet list), and the first paragraph's "shows them to every other screen as they change"
- SPEC.md, Shared: 7. Realtime: Action Cable + Turbo Streams: Streams (a pick is the one update that is not a room update), Screens ignore broadcasts older than what they show (the playing `#board` and `#controller_status` versions)
- SPEC.md, 8. Big screen (`/games/:code`), Playing
- SPEC.md, 8. Player screen (`/games/:code/controller`), Board, and state 3 (Claiming, mine) and state 4 (Someone else claiming)
- SPEC.md, AI opponent, How a bot plays (Its claim)
- SPEC.md, Shared: 4. Data Model, `Claim` (`card_ids`), and Shared: 6. Round State Machine, Key invariants (a claim is acted on only while it is the room's current claim)
- SPEC.md, Shared: 10. Cards and visual system, Component (the wrapper sets the size, the partial is never restyled)
- docs/design-system.md, Components > Pick ring; Shared: Tokens (Caller shades, Pick ring gap); Shared: Rules added in v12; Open questions (the arrival outline and the pick ring); Changelog v12. Boards: `claim-big-dark`, `claim-big-bot-light`, `claim-p8-dark`, `claim-l-light`, `claim-c-dark`, `claim-colors-sheet`

## Scope

The picks of a running claim show to every screen but the claimer's, as a ring in the claimer's color on each picked card. Nothing else about the claim changes: the band, the status panel, the SET! ring and the scoreboards stay as built (ticket 105 recolors the announcement).

**Server.**

- `Claim` (`app/models/claim.rb`): after commit, when `card_ids` changed and the claim is still the room's current claim, read from the database at commit (not the in-memory `game`, which may be stale), broadcast the picks: the big screen's `board` to `game:#{code}`, and `players/controller_status` to `player:#{id}` of every player of the room except the claimer and bots (`Player#broadcast_controller_status` already skips bots), the `flash_claim` argument being the game's, as `Game#broadcast_game_state` passes it, so a found-set banner still showing is kept as a room update keeps it. Nothing else: no scoreboard, announcement, start button or room tile. The resolving update (`resolve_correct!`, `resolve_wrong!`) writes `card_ids` too, but the claim is no longer current at commit, so it broadcasts no picks and the room update's broadcasts carry the result. A pick request that changes nothing (the same picks, an invalid selection, a claim no longer current, a player who does not hold the claim, `429`) broadcasts nothing
- `ClaimsController#update` keeps answering 204 for the holder and 403 otherwise, and `Claim#pick!` keeps its checks (SPEC §6 Key invariants). No new route, no migration, no column
- A bot's claim: `BotMoveJob` sets the bot's three cards on the claim inside the transaction that opens it, so the room update that opens the claim already renders the three rings. Keep that (the render reads the claim at commit); the claim's own pick broadcast firing once more for the bot is harmless, equal versions render
- Versions (SPEC §7): the playing `#board` of `games/_board` carries `stream_version(game, current_claim)` while a claim runs and the game's alone otherwise; the playing `#controller_status` carries the claim's `updated_at` too while a claim runs, for every viewer, the claimer's included, so one rule holds in every state. `ApplicationHelper#stream_version` already takes any record. A pick writes the claim without touching the game, so without this a later pick broadcast would carry the same version as the one on the page and an older one could replace it

**Views.** One helper or partial both boards use for the ring, never two copies of its markup.

- `app/views/games/_board.html.erb`, the playing branch: each card whose id is in the current claim's `card_ids` gets the ring, in the claimer's color (`game.claiming_player.color`)
- `app/views/players/controller/_board_strip.html.erb`: the read-only branch only, passed the picks and the color by the "someone else is claiming" case of `app/views/players/_controller_status.html.erb` (the only state that draws another player's picks: a locked-out viewer sees it too, since that case comes first). The `:select` branch (the claimer, blue selected ring, `aria-pressed`) and the `:tap` branch are untouched
- A picked card's wrapper carries `data-pick-ring` and the claimer's hex as an inline custom property (`--caller`, a validated `#RRGGBB`, as `style="background-color: <%= p.color %>"` already is elsewhere), nothing else: no `aria-*`, no title, no text, no `aria-pressed` (the call is announced by name already, SPEC §8). The card, its SVG and its colors are never restyled, so Classic and Color-blind draw the same ring
- The wrapper of a picked card takes the card's own corner radius (the `.card-edge` radius, 6% by 4.3%) in place of `rounded-xl` (big screen) or `rounded-lg` (player screen), so the ring hugs the card at the corners

**CSS** (`app/assets/tailwind/application.css`), keyed on `<html>` like every themed value, no markup that depends on the theme.

- The Caller shades block, `ring` only: `ring` is the claimer's hex in dark and `color-mix(in srgb, <hex> 70%, black)` in light (docs/design-system.md, Shared: Tokens, Caller shades). Ticket 105 adds `tint` and `strong` to the same block: whichever of the two builds first creates it, the other adds its shades, never a second block
- The pick ring: on `[data-pick-ring]`, two `box-shadow` spreads, top first: `0 0 0 {k}px <page>, 0 0 0 {k+w}px <ring>`, `<page>` the theme's page color (`gray-950` dark, `gray-50` light), `k` and `w` by place: big screen 3 and 6px, computer player screen (`lg:`, 1024px and up) 2 and 3px, phone portrait and landscape 1 and 2px
- Light theme: on a picked card the `.card-edge` span inside the wrapper drops its 1px edge and soft shadow (the gap covers it); cards with no ring keep theirs
- The arrival outline: a card that is picked while it wears the arrival outline gets `k` plus the outline's extent while the outline shows, and `k` again at the end of the 3 seconds. The extent is what each screen builds today: 8px on the big screen (`outline-4 outline-offset-4`) and 3px on the player screen (`outline-3`). The step in must be driven by the `arrive` animation itself (for example a custom property the keyframes set, flipping at the end of the animation), never by the class's removal, because `forwards` holds the finished state and the class can stay on a card past 3 seconds. The outline itself is unchanged
- No `animate-` on the ring itself, and nothing moves or resizes: the box-shadow draws outside the wrapper, so the board never shifts

**Specs.** The existing "broadcasts nothing" example in `spec/requests/claims_spec.rb` becomes the new rule (it asserts nothing is sent to either stream); its "leaves the game alone" assertion on the game's attributes stays true. Search `spec/` for any other example that asserts a pick or a read-only board shows no rings or sends no stream.

Searched for the same flaw (a screen that shows a card state to the room from state it does not carry): the only boards rendered during play are `games/_board` and `players/controller/_board_strip`; the waiting and ended states of the big screen draw no cards, and the player screen's game over and waiting states draw none. The claim's picks reach no other view, the telemetry events (`game_events_tag`) and the scoreboards carry none.

Must not touch: the claimer's own screen (blue ring, tray, n/3 count, hint), the announcement band, the status panel, the SET! ring and every scoreboard, the claim rules and timers, the lockout, `Game#broadcast_game_state` and the data model.

## Acceptance criteria

Realtime and markup (request and job specs, `capture_turbo_stream_broadcasts`):

- A pick that changes the stored picks sends one `board` replace to `game:CODE` and one `controller_status` replace to the stream of each person in the room but the claimer; nothing to the claimer's stream, nothing to a bot's, and no scoreboard, announcement, start button or room tile replace
- A pick that changes nothing sends nothing: the same picks, an invalid selection (a card off the board, a duplicate, more than three), a claim that is no longer the room's current claim, a player who does not hold the claim (403), and a request refused with `429`
- In those replaces, every card in the picks has a wrapper with `data-pick-ring` and `--caller` set to the claimer's color, and no other card has either; the replaces carry no `aria-label`, `aria-pressed`, `aria-describedby` or text on a ringed card
- An unpick removes that ring and unpicking to none leaves no ring; three picks stay ringed after Submit is tapped, until the claim resolves
- A claim started by a tap on a card opens with no ring on the other screens (the start broadcast carries no picks), and the first pick request adds it
- Correct, wrong and time's up: the broadcasts that resolve the claim carry no ring on either screen, and no pick broadcast follows a resolved claim
- A bot's claim: after `BotMoveJob` opens it, the big screen's `board` and each person's `controller_status` in the room show the bot's three cards ringed in the bot's color; after `BotSubmitJob` none do
- A page load mid-claim (`GET /games/:code`, and `GET /games/:code/controller` as another player) shows the stored picks ringed in the claimer's color; the claimer's own `GET /games/:code/controller` shows no `data-pick-ring`, the blue selected ring and `aria-pressed="true"` on its picks, as before; a locked-out viewer sees the rings while someone else's claim runs, and every player screen state with no running claim (idle, No Set countdown, locked out) draws none
- A pick during the 3 seconds of a found-set banner re-renders the banner as the room update does; it is not dropped by the pick's redraw
- Versions: the playing `#board` and every playing `#controller_status` carry the claim's `updated_at` as microseconds when it is newer than the game's and the players', for a room with a running claim; with no running claim they carry what they carry today. A pick broadcast carries a version newer than the one before it, and a stale pick broadcast delivered after a newer one is dropped by the screen (a system spec in the style of `spec/system/stale_broadcasts_spec.rb`: the older picks do not replace the newer rings)

Look (system specs in headless Chrome, reading computed styles):

- In dark, the picked wrapper's `box-shadow` is the page-color gap `gray-950` then the ring, for each of the 8 player colors the ring is the color itself; in light the gap is `gray-50` and the ring is the "Light ring" column of docs/design-system.md, Shared: Tokens (`#A2352A`, `#208F4F`, `#A9890A`, `#6C3E7F`, `#12846D`, `#A31545`, `#008494`, `#618834` for the presets in preset order)
- The spreads are 3 and 3+6px at 1920×1080 (big screen), 2 and 2+3px at 1024×640 (computer), 1 and 1+2px at 375×667 and 667×375 (phones)
- A pick never moves or resizes any card: every card's rectangle is the same before and after the broadcast that adds a ring
- In light, a ringed card's `.card-edge` has no box-shadow and an unringed card's keeps the edge; in dark nothing changes
- A card that is picked while it wears the arrival outline (`last_dealt` set directly, no clear job): the ring's inner gap starts at the outline's extent plus `k` (big screen 8+3, player screen 3+1 on a phone and 3+2 on the computer) and, 3 seconds after load, with the class still on the card, at `k`. The unpicked card's outline is unchanged
- The same card dealt earlier than a claim and still carrying the class after the 3 seconds has its ring at `k`, not further out
- The claimer's screen draws no ring on any card in any layout and the other screens draw no blue selected ring

## Verification

`bin/test-all && bundle exec standardrb`

Write first, and run them red before the code: the request examples for the broadcast targets, the unchanged-picks cases, the `data-pick-ring` markup on `GET /games/:code` and `/controller`, the version values, and the bot opening (a request and a job spec); then the system specs for the computed shadows (both themes, the 8 presets, the four sizes), the unchanged card rectangles, the light edge and the arrival step. Each system spec file stays under 8 s: the 3-second arrival example gets its own file. Shared helpers go in `spec/support/`.

## Out of scope

- The call announcement in the caller's color: the band, the status panel's tint, ring, countdown and name, the SET! ring, and the `tint` and `strong` shades (ticket 105)
- Any change to the claimer's own screen, or to the scoreboards' yellow row
- A per-card accessible name or live region for another player's picks
- Clamping the lightness of a player color that is not a preset
- A new telemetry event, a column, a migration or a new route
- Redrawing the older claiming boards on the canvas, or editing `docs/design-system.md` beyond what this build's commit changes in the code it describes (none expected)

## Comments

Decided: Priority high, the owner asked for 104 and 105 first (2026-12-02). Triage keeps it. Instead of: priority set by triage.

Design gap: SPEC §11 says the claimer's picks are private and broadcast nothing, and no sentence says who would see them live, on which screens, how a claimer's own screen changes or when they clear, so the screens cannot be drawn. Triage settles each in SPEC (§11, §7, §8 Big screen, §8 Player screen) before the design pass.

**Who sees a claimer's picks live.** Today only the claimer does (§11). Showing them to others means a broadcast on every tap.

**1.** The big screen and every other player screen show the claimer's picked cards on their boards in the claimer's color, from the first tap (recommended: the player screen stands alone without a big screen, so a room with none still sees them)

**2.** The big screen only, player screens keep the picks private

**The claimer's own screen.** It shows its picks today with the blue selected ring and the tray.

**3.** Unchanged, blue ring and tray (recommended: blue is the selected-card color everywhere, and the player's own color is shown to the others)

**4.** The picked ring takes the player's own color too

**When the picks clear, and a bot's.** The picks follow the claim: the claim ends (Set found, wrong, time's up) and the existing result banner and arrival outline take over. A bot submits all three cards at once after 2 seconds (AI opponent, How a bot plays), so it never picks one at a time.

**5.** Show a bot's three cards in its color for its 2 seconds, as a person's picks (recommended: a bot's claim shows on every screen as a person's)

**6.** Show picks only for people, a bot's claim shows only its ring

Decided: the big screen and every other player screen show the claimer's picks live, as a ring in the claimer's color on each picked card, from the first pick the server stores (SPEC §11 Everyone else sees the picks, live), because the request asks for players' picks in real time and a player screen stands alone without a big screen (§1). Instead of: the big screen only. The picks are game state, not personal data, and the other players are locked out of calling SET! while a claim runs, so seeing them gives no advantage.

Decided: the claimer's own screen is unchanged, the blue selected ring, the tray and the n/3 count, and gets no pick broadcast (SPEC §11, §8 Player screen state 3), because blue is the selected-card color everywhere and a redraw of the claimer's screen would race the picks it has in flight. Instead of: ringing its own picks in its color too.

Decided: the picks clear with the claim, when it is found, wrong or time's up, and the existing result banner, lockout and arrival outline take over as today (SPEC §11). Instead of: a separate lifetime for the picks.

Decided: a bot's three cards show in its color for its 2 seconds, from the broadcast that opens its claim (SPEC §11, AI opponent How a bot plays), because a bot is a player everywhere else and its claim already holds the three cards at once. Instead of: showing only its ring.

Decided: a pick request that changes the stored picks redraws only the big screen's `#board` and the other players' `#controller_status`, never the scoreboard, the announcement or the claimer's own screen, and those regions' versions include the claim's `updated_at` so out-of-order pick broadcasts are dropped (SPEC §7, §11), because a pick writes the Claim without touching the game and a room update on every tap would re-render every player's screen for nothing. Instead of: a full room update per tap.

Decided: the ring is a visual mark only, with no per-card text for a screen reader, because the call is already announced by name (SPEC §8). Instead of: an aria label on each of another player's picks. The ring's form and how it reads for all 8 player colors in both themes and both card palettes is the design pass's.

Decided: briefed with 105 in one round (brief 20261202-104-105, six new self-contained boards: two big screen, three player screen, one colors sheet), and the existing claiming boards (`l-big-claiming`, `play-p8-other`, `play-p3-other`, `play-l-other`, `play-c-other`, `l-play-p-other`, `l-play-l-other`, `l-play-c-other`) are left as drawn, not redrawn, because the builds since (106, 107, 108, 111) sit in lockout, the deck line's empty state and the big screen's card fit below 1920×1080, none of which a claiming board at 1920×1080 or on a player screen draws, and the new boards start from them and from the code. The `bot-big-claiming-light` and `bot-play-p8-other-dark` boards are marked `exploring` in the handoff doc and are left too, so no question is asked. Instead of: redrawing those boards from the code.

Decided: design entry v12 adds the pick ring (docs/design-system.md, Components > Pick ring, Shared: Tokens, Pick ring gap) and changes no existing rule for this ticket, because the brief and the request only asked for a new mark. Instead of: reusing the blue selected ring or the arrival outline.

Design question: the arrival outline's `animate-arrive` fades to transparent and holds (`forwards`), so its class may stay on a card after the 3 seconds. The pick ring is `k` px from the card with no outline and `3 + k` px while the outline shows, so the extra 3px must end with the animation itself, not with the class's removal, or a card dealt earlier keeps a ring 3px further out and covers more of its neighbor on a phone. Triage: take it into this ticket's scope and acceptance criteria.

Decided: the design question on the arrival outline is in this ticket's scope and acceptance criteria: the ring's extra distance past the outline ends with the `arrive` animation, not with the class, and the extent is the outline as each screen builds it, 8px on the big screen (`outline-4 outline-offset-4`, where the design system draws 3px) and 3px on the player screen, because the build keeps the outline unchanged and the ring clears it as it is. Instead of: restyling the big screen's outline to the 3px the design system draws.

Decided: the Caller shades block in `app/assets/tailwind/application.css` is shared with 105, and this ticket adds `ring` only, because 104 uses only `ring` and 105 adds `tint` and `strong` next to it, whichever builds first creating the block. Instead of: building all three shades here, or a separate block per ticket. No `Blocked by:` between the two.

Decided: a player color that is not a preset is not clamped, the ring takes the formula as it is (design system, Open questions), because every room from before ticket 54 (the last that could hold one) is long gone, the idle cleanup removes a room 24 hours after its last update, and a new player or bot takes a preset (SPEC §4). Instead of: clamping the lightness of an off-preset hex before the formula. Ticket 105 reads the same decision.

Decided: a pick's redraw of `#controller_status` passes the game's `flash_claim`, as a room update does, and the playing `#controller_status` version includes the claim's `updated_at` for every viewer, the claimer's too, because the region would otherwise drop a found-set banner still showing, and one version rule is simpler than one per viewer. Instead of: rendering the pick's redraw with no flash, or adding the claim to the other players' versions only.

Decided: the wrapper of a picked card takes the card's own corner radius (the `.card-edge` radius), because the ring is a spread around the wrapper and a larger wrapper radius would leave a notch at each corner. Instead of: keeping `rounded-xl` (big screen) and `rounded-lg` (player screen) under the ring.

Decided: a picked wrapper carries `data-pick-ring` and the claimer's hex as `--caller` and nothing a screen reader reads, because the specs need a hook and SPEC §11 says the ring is a visual mark only. Instead of: an aria label or `aria-pressed` on each of another player's picks.

Decided: Security: yes, because the build changes who sees what (the claimer's picks go to the whole room, SPEC §11 Privacy), though the request and the earlier decision settle it, so the owner reviews the build before it runs unattended. Priority stays high and Model stays empty: the logic is a broadcast and a render, not code others depend on.

Decided: gate 2 holds, because the design entry v12 (commit 2b280d7) is newer than this ticket, no `Design proposes` or `Design conflicts` line is open and the one `Design question` is settled above. Gate 5 holds: no undeployed spec change or open ticket's request conflicts (105 recolors the announcement on the same screens and keeps the picks to this ticket, 109 and 110 touch scores and the deck line).

Deferred: Behind the scenes: the system specs' `page_version(id)` helper (`find("##{id}")["data-version"].to_i`) is defined in both `spec/system/stale_broadcasts_spec.rb` and `spec/system/pick_ring/stale_picks_spec.rb`; move it to one home under `spec/support/system/` that both include, and check every other system spec for a copy of the same helper. Filed as 121.

Decided: the duplicated `page_version` helper is left to a follow-up, because the quick review found it after the build closed and CLAUDE.md says a helper two spec files use lives in `spec/support/`. Instead of: reopening 104.
