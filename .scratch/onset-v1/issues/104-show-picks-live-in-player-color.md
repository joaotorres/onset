# 104: Show a player's picks in real time, in their color

Status: needs-triage
Kind: visual
Blocked by:
Priority: high
Feature:
Model:
Effort:
Changelog:

## Request

Show players' picks in real time, using the player's color.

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
