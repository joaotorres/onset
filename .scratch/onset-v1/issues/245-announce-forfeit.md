# 245: Announce a forfeit to the other players

Status: deployed
Kind: visual
Blocked by: 246, 191
Priority: low
Feature: Forfeit
Model:
Effort:
Changelog: The other players see "Alex forfeited" for 5 seconds on the big screen and on their own screens, read out by screen readers.

## Request

Deferred from 241. Announce a forfeit to the other players: a short "Alex forfeited" on the big screen's announcement band and the other player screens, read out by a screen reader through each screen's live region.

## Spec references

- SPEC Forfeit > The notice (the rule this builds), The forfeiter's screen
- SPEC 8. Big screen (`/games/:code`) > Announcement band, Forfeited
- SPEC 8. Player screen (`/games/:code/controller`) > Forfeit
- SPEC `## Shared: 8. Views & UX` > Announcements ("A forfeit is read on both screens"), Reduced motion
- SPEC `## Shared: 10. Cards and visual system` > Visual system (`.forfeit-notice-fade`; Animations keep their clock)
- SPEC `## Shared: 4. Data Model` > `Game` Methods (`forfeit_notice`); `## Shared: 6. Round State Machine` > Server-side timers; `## Shared: 7. Realtime` > Screens ignore broadcasts older than what they show (`ClearForfeitNoticeJob` rebroadcasts with no write); `## Shared: 12. Background Jobs` > `ClearForfeitNoticeJob`
- DESIGN v29: Shared: Rules added in v29 (place, colors, flag, timing, boards); Components > Forfeit notice (the band panel's size table and the status slot panel per layout), `games/_announcement` (Forfeited), `players/controller/_status_panel` (idle, forfeit notice, while the viewer has forfeited), Forfeited state (v29 line); Screens > Big screen and Player screen, during play (the Forfeit notice lines). Boards `notice-big-light`, `notice-big1080-dark`, `notice-small-big-p-dark`, `notice-p8-dark`, `notice-l-light`, `notice-c-dark`

## Scope

1. **`Game#forfeit_notice`**: while the room is `playing`, the player with the latest `forfeited_at` less than `Game::RESULT_TIME` ago, nil otherwise (no forfeit, all older than 5 s, or the room waiting or ended). Read from the room's players, no new column
2. **`ClearForfeitNoticeJob`**: enqueued with `wait: Game::RESULT_TIME` by `Game#forfeit!` (ticket 246) after a forfeit that leaves the room playing, never after one that ends it. `perform(game)` reloads and, if the room is still playing, calls `broadcast_game_state` with no write, as `UnblockNoSetJob` does; otherwise nothing. Two forfeits enqueue two jobs; the first one's redraw shows the later notice on, since `forfeit_notice` reads the clock
3. **CSS** (`app/assets/tailwind/application.css`, beside `.found-set-flash`): `.forfeit-notice-fade`, 5 s, opaque for 4 s and fading to 0 over the last 1 s, opacity only, `forwards`. It may reuse `found-set-fade-out`'s keyframes or have its own; its length never follows `Game::FOUND_SET_TIME`. No `prefers-reduced-motion` rule turns it off (SPEC §8 Reduced motion)
4. **Big screen band** (`games/_announcement`): a `data-band-panel="forfeited"` branch in place of the empty-band text only, when `game.forfeit_notice` is set: every existing branch (a flash claim's result, claiming, No Set, refused) still comes first, so the notice shows only where the idle text would. The band panel per DESIGN Components > Forfeit notice: the Notice pair fill and inset ring, the gray flag circle (`aria-hidden`, Lucide flag, the Forfeited state's) where the other panels have their ring, the headline "NAME forfeited" in Bricolage 700, the name in primary text and " forfeited" in body text, at most 2 lines (balanced, clamped) on the wide band, the 1280 and 1920 sizes of the table; the compact band's P1 and L1 sizes through the existing `data-band-*` hooks and small-window rules, the name an inline-block cut with an ellipsis as every compact headline's name (DESIGN v22), the 112 px step sized between them as for the other compact panels. No bot mark, no number, no subline
5. **Player screen status slot** (`players/controller/_status_panel`, and where `players/_controller_status` picks the variant): a `:forfeit_notice` variant shown where the slot would render idle (empty), when `game.forfeit_notice` is set and is not the viewer. On a forfeited viewer's screen (ticket 246's Forfeited state) the same rule holds: the notice shows in the slot above the Forfeited state where the slot would otherwise be empty, and the Forfeited state does not move. Every other variant keeps the slot first: claim bar, someone else claiming, No Set, refused, Set found, the viewer's own locked out panel. The panel per DESIGN Components > Forfeit notice, Status slot panel: the Set found panel's layout and radius 14, the Notice pair with its 2px edge, the forfeiter's dot, the name bold in primary text cut with an ellipsis, "forfeited" in body text, per layout (portrait 64 px row, landscape 144×104 centred column, computer 248×76 row). No `role="status"` on it. SET!, the pill slot, the board and the Forfeit control stay exactly as the underlying state draws them
6. **Both panels** carry `.forfeit-notice-fade` with 191's clock helper (`animation-delay` from the forfeiter's `forfeited_at`), so a redraw keeps the fade's place and a notice that waited behind another panel comes in part way through
7. **Announcements** (ticket 232's live region): the band panel's and the status slot panel's sentence (`data-announce`) is "NAME forfeited"; nothing else changes in how the region reads
8. Every place that renders the empty band or the empty slot gets the notice, none that shows a panel does: the band's one `data-band-idle` branch, and in `players/_controller_status` each call of `_status_panel` that can render with no variant (today the idle call, `variant: (:refused if blocked)`, when not blocked) plus the forfeited viewer's empty slot from 246
9. Does not touch: `Game#forfeit!`'s rules, the Forfeited state and the Forfeit control and confirm (246), the Forfeited tag (247), `.found-set-flash` and `Game::FOUND_SET_TIME` (243), the scoreboards, game over, telemetry, the meaning colors, `docs/design-system.md`

## Acceptance criteria

1. `Game#forfeit_notice` returns the forfeiter for 5 s after a forfeit in a playing room; nil after 5 s, with no forfeit, and once the room has ended; with two forfeits 2 s apart it returns the later one until 5 s after its own `forfeited_at`
2. A forfeit that leaves the room playing enqueues `ClearForfeitNoticeJob` to run 5 s later; one that ends the room enqueues none. The job broadcasts the game state without changing `updated_at` while the room plays, and does nothing for an ended room
3. With no claim, call, block or result running, the big screen's band shows the Forfeited panel, "Alex forfeited", with the flag circle and no ring, bot mark or number; with a claim running it shows the Claiming panel, and once that claim's result ends within the 5 s, the Forfeited panel for what is left
4. On every other player screen in the idle state, in portrait, landscape and computer, the status slot shows the notice with Alex's dot and "Alex forfeited"; SET!, the No Set pill, the board and the Forfeit control are as on idle. A viewer locked out sees their own locked out panel, not the notice
5. A forfeited viewer whose slot is empty sees a later forfeiter's notice above their Forfeited state, which keeps its place; the forfeiter never sees a notice of their own forfeit
6. A forfeit that ends the room shows game over at once on every screen, with no notice
7. Both panels carry `forfeit-notice-fade` and `style="animation-delay: -N.NNNs"` for the seconds since `forfeited_at`; the CSS holds full opacity to 4 s and reaches 0 at 5 s, and under reduced motion the animation still runs
8. Each screen's live region reads "Alex forfeited" when the notice appears, and nothing more when it goes; in a Hide scores room the notice and the sentence are the same
9. Big screen at 1280×800 and 1920×1080 and the compact band at 375×667 and 667×375: a 20-character name keeps the headline within 2 lines and inside the band; the 1280×720 fit and the small windows' no page scroll hold as before

## Verification

`bin/test-all && bundle exec standardrb`

Write first: `Game#forfeit_notice` examples in `spec/models/game_spec.rb` (criterion 1, with `travel`); `spec/jobs/clear_forfeit_notice_job_spec.rb` beside `unblock_no_set_job_spec.rb` (criterion 2); request or view specs for the band and the status slot's variants and their priority (criteria 3 to 7, `data-band-panel="forfeited"`, the `animation-delay` style, the sentence); one system spec file under `spec/system/big_screen/` or `spec/system/player_screen/` for the live region and the fit with a 20-character name (criteria 8 and 9). Keep each file under 8 s.

## Out of scope

- A notice on game over, or for a bot (which never forfeits)
- A subline, a score, a ring or a sound
- Any change to the Forfeit control, confirm, Forfeited state or tag, or to how a forfeit plays out
- Redrawing any board on the canvas, or changing `docs/design-system.md`
- Shortening or reusing `.found-set-flash`

## Comments

Decided: filed as its own ticket next to 241 (the forfeit) and 232/238 (the live region and its announcements), which it builds on, because it was deferred from 241 on purpose. Instead of: merging it into 241, 232 or 238.

Decided: Kind visual, because a forfeit panel on the big screen's band is a new state 241's design does not draw. Instead of: behavioural.

Decided: held for the next design round, over the 6-board round: 241's Forfeit control, confirm, Forfeited state and Forfeited tag fill brief 20261214-241's six boards, and this ticket's band panel builds on them. Its round meets SPEC Forfeit's "Nothing else announces it: no band panel and no sentence", which triage changes first. Instead of: briefing both in one round over the cap.

Decided: SPEC Forfeit's "Nothing else announces it: no band panel and no sentence" gives way to a new bullet, The notice, without asking, because that line was 241's triage deferring this very request (241's Decided and Deferred lines), not the owner's choice, so the request contradicts no decision of the owner. Instead of: asking which wins.

Decided: the notice reads "Alex forfeited", the headline alone with no second line, on the big screen's band and in every other player screen's status slot with the forfeiter's dot, and the same words go to each screen's live region, because the request asks for "a short 'Alex forfeited'" and the scoreboard's Forfeited tag already shows the frozen score. Instead of: a second line such as "Their score stays at P", which a Hide scores room could not show.

Decided: the notice shows for `Game::RESULT_TIME` (5 seconds) from the player's `forfeited_at`, ended by a new `ClearForfeitNoticeJob` that rebroadcasts with no write, as `UnblockNoSetJob` does, and `Game#forfeit_notice` names the player from `players.forfeited_at`, so no migration, because a forfeit is a result the room reads at a glance like a Wrong panel, and 246's column already stamps it. Instead of: a new games column naming the forfeiter, or a client-side timer.

Decided: the notice is the quietest panel: it takes the band or the status slot only where they would show nothing of the room's (the empty-band text, the idle slot), every running claim, call, refused block, found Set, result and the player's own lockout keeping the place, and it shows the rest of its 5 seconds once they end; a later forfeit within 5 seconds replaces it, because a forfeit changes nobody's next move while a claim or call needs the room's eyes now. Instead of: the notice cutting in over a running panel, or queueing a full 5 seconds after it.

Decided: a forfeit that ends the room shows no notice, only the game over screens, and the forfeiter's own screen never shows their own notice, because game over already replaces the band and the status slot and the forfeiter has the Forfeited state. Instead of: an "Alex forfeited" line on game over.

Decided: a forfeited player's own screen shows another player's later notice in its status slot, as it shows the room's other panels without their actions (SPEC Forfeit, The forfeiter's screen), because it still watches the room. Instead of: hiding notices from a forfeited player.

Decided: the band's Forfeited panel takes no red, green or purple and no bot mark, and any fade it gets runs from `forfeited_at` (SPEC §10 Animations keep their clock), the tint and the rest of its look left to the design pass, because those colors mean a claim's result and No Set (SPEC §10 meaning table) and a bot never forfeits. Instead of: naming a tint in triage.

Waits for the design pass: no DESIGN changelog entry after this ticket covers the forfeit notice (checked through a2144b5, design-entry 241: v27, whose Forfeit parts are the control, the confirm, the Forfeited state and the Forfeited tag only). Missing: the big screen band's Forfeited panel ("Alex forfeited", its tint in both themes, at 1280×800, 1920×1080 and the small windows' compact band, a 20-character name truncated within two lines) and the player screen's forfeit notice in the status slot with the forfeiter's dot, in portrait, landscape and computer, both themes, on an in-play screen in idle and on a forfeited player's screen beside the Forfeited state. SPEC Forfeit, The notice, is written, so the round has no spec gap.

Decided: held for the next design round, over the 6-board round: brief 20261215-242-244 takes 242's four boards (the landing's Win by 2 checkbox and the three-option waiting lines) and 244's two (the arrival outline's own color), tickets taken in number order, and this ticket's band panel and status-slot notice need about six boards of their own. Brief 20261214-241 has returned, so the old hold on it ends. Instead of: briefing all three in one round over the cap.

Decided: no longer held: brief 20261215-242-244 has returned (its return.md is saved and design-entry made v28), so this round, brief 20261215-245, takes this ticket alone in six boards (`notice-big-light`, `notice-big1080-dark`, `notice-small-big-p-dark`, `notice-p8-dark`, `notice-l-light`, `notice-c-dark`). Instead of: keeping the hold.

Decided: the built big screen and player screen play boards are left as they are and the notice gets six new boards, the code the truth for every part the notice does not touch (`cog-big-play720-light` and `small-big-*` from 215 and 205, `top-play-*` from 214, `result-p8-found-dark` from 185, `arrive-big-light` from 244), because the notice fills only the empty band and the idle status slot, which nothing since those boards has changed; the `forfeit-*` boards (241, exploring, unbuilt) are built on, not redrawn. Instead of: redrawing those boards from the code first.

Design proposes: the notice holds 4 s and fades out over its last 1 s, opacity only, run from `forfeited_at` by a negative `animation-delay`, and keeps the fade under reduced motion as a fade that only changes opacity; an animation of its own at 5 s, since ticket 243 shortens `.found-set-flash` to 3 s. For triage to name it beside `.found-set-flash` in SPEC §10 Visual system (the animations list and Animations keep their clock) and in §8 Views & UX, Reduced motion, which lists the fades that stay (DESIGN v29, Shared: Rules added in v29).

Decided: design-entry 245 makes DESIGN v29 from the six `notice-*` boards, the canvas and the return agreeing (six boards added in row 30, none moved or changed). It amends, as the request and SPEC Forfeit, The notice ask, `players/controller/_status_panel`'s idle variant (empty, now giving way to the notice for 5 s), the v27 Forfeited state (another player's notice shows in the slot above it) and `games/_announcement` (the Forfeited panel in place of the empty-band text); the Notice pair of v17 gains its second use. No other rule or token changes. Instead of: asking first.

Decided: the L1 callout draws the 20-character name "MAXIMILIANO WOLFGANG" whole at 17px, with no ellipsis, where the brief asked for its first line cut with one: the name fits the 80px band, so v29 keeps the compact band's inline-block ellipsis rule for a name that does not fit, as the canvas draws it. Instead of: a redraw that forces the ellipsis.

Design pass done: DESIGN v29 (8f2258f, design-entry 245), after this ticket was filed, covers the big screen band's Forfeited panel at every size and the player screen's status slot notice in portrait, landscape and computer, light and dark. Its one Design proposes line is settled in SPEC below; no Design conflicts or questions. Gate 5: the SPEC changes since deploy-20261214-0046 (243's 3 s `.found-set-flash`, 191's Animations keep their clock, 236's Reduced motion, 246's Forfeit) agree with the notice's own 5 s fade, which is why it is an animation of its own.

Decided: the Design proposes line is settled in SPEC: §10 Visual system names `.forfeit-notice-fade` (5 s, holds 4 s, fades over the last 1 s, opacity only, never following `Game::FOUND_SET_TIME`), Animations keep their clock adds the notice's fade from `forfeited_at`, §8 Reduced motion adds it to the fades that stay, and the big screen's Forfeited bullet states the fade in place of "if the design gives it one". Instead of: reusing `.found-set-flash`, which 243 shortens to 3 s.

Decided: blocked by 246 (`players.forfeited_at`, `Game#forfeit!` and the Forfeited state this builds beside) and 191 (the animation clock helper the fade uses); not by 247, the tag, which touches neither partial's slot. No migration: the notice reads `forfeited_at`, which 246 adds.

Decided: `ClearForfeitNoticeJob` is enqueued by `forfeit!` only when the room stays playing, and redraws with no write as `UnblockNoSetJob` does; two forfeits close together enqueue two jobs and the clock in `forfeit_notice` decides what shows. Instead of: one job rescheduled per room, which Solid Queue gives no cheap way to do.

Decided: Priority low, Feature Forfeit, no Model, because it is a Deferred follow-up adding news, not fixing broken play, and the build is view work with a small query and a job, nothing logic-dense; no Security, it touches no auth or privacy. No split: one partial branch, one variant, one job, one CSS class.

Decided: the notice on a forfeited viewer's status slot carries no `data-announce`, as their other panels carry none, so their screen keeps reading "You forfeited" and nothing more when the notice goes. Instead of: announcing "Alex forfeited" on a forfeited viewer's screen too, which would re-read "You forfeited" when the notice ended.

Decided: the band's flag circle reuses `data-band-ring` for the compact sizes (80, 68 and 56 px) and the flag is 40% of it by one CSS rule. Instead of: three sizes of its own.

Deferred (batch spec-helpers): Move `later(seconds, &)`, the `travel_to(Time.current + seconds, with_usec: true)` helper defined twice in spec/models/forfeit_notice_spec.rb and spec/requests/forfeit_notice_spec.rb, into spec/support, and use it wherever a spec copies it (CLAUDE.md, Testing: never a second copy). Filed as 251.

Deferred (batch records): Make SPEC say what the Decided line above built: SPEC Forfeit, The notice and Shared: 8. Views & UX, Announcements say the notice is read out "on every other player screen, a forfeited one's included", but a forfeited viewer's notice carries no sentence and their screen keeps reading "You forfeited". Reword both so a forfeited viewer sees the notice and hears nothing new. Filed as 252.

Deferred (low): On the player screen, ask `Game#forfeit_notice` once per render and pass the forfeiter along: `app/views/players/_controller_status.html.erb` already holds it as `notice`, but `app/views/players/controller/_status_panel.html.erb` (the `:forfeit_notice` panel) and `status_announcement` in `app/helpers/announcements_helper.rb` each call `game.forfeit_notice` again and use the result with no nil guard, so a render that straddles the end of the notice's 5 seconds raises on nil. Hand the forfeiter to the panel as a local and to `status_announcement`, as `band_panel` in `app/helpers/band_helper.rb` does for the band, with a spec that renders the panel when the second ask would return nil. Parked in docs/tidy-backlog.md.
