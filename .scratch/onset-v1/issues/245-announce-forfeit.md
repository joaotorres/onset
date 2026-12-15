# 245: Announce a forfeit to the other players

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 241. Announce a forfeit to the other players: a short "Alex forfeited" on the big screen's announcement band and the other player screens, read out by a screen reader through each screen's live region.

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
