# 257: Big screen for old TVs

Status: split
Kind: visual
Blocked by:
Priority: high
Feature: TV screen
Model:
Effort:
Changelog:
Split: yes

## Request

Un-park "Big screen for old TVs" (`docs/future-direction.md`). Replaces ticket 255, on hold: its 406 message change is part of this one, with new words (Docs, below).

Goal: Onset's big screen works on smart TV browsers with an old Chromium. Target: Chromium 69 (Samsung Internet 3, Tizen 5.5).

Already tested by the owner in Chromium 70: the current big screen breaks (Tailwind 4 output is ignored, no import maps). A page with plain CSS, one SVG for the whole board and ES5 polling works at 1920x980 and 1536x780, with 12 and 18 cards.

### Scope asked for

1. Routes: `GET /tv` (room code form), `GET /tv/:code` (the screen) and `GET /tv/:code/state` (the HTML fragment the screen polls). Only these skip `allow_browser`. Everything else stays `:modern`.
2. Unsupported browsers whose user agent contains `SMART-TV`, `SmartTV`, `Tizen` or `Web0S` are redirected instead of getting the 406: `/games/:code` goes to `/tv/:code`, any other GET page goes to `/tv`. All other unsupported browsers still get the 406.
3. The TV pages have their own layout: no Tailwind, no importmap, no Turbo, no Stimulus and no telemetry tags. One plain CSS file and one ES5 script, both served by Propshaft.
4. The screen is display only and covers the same states as the big screen: waiting (QR, room code, players and who is ready), playing (board, scoreboard and the announcement band in all its states) and ended (standings and winner). It respects `hide_scores`, `deck_levels` and `win_by_two`. No host or bot controls: the host starts and restarts from the player screen. Check that this is possible in every state and flag it if not.
5. The board is a single `<svg>` with a `viewBox`, each card in a `<g transform="translate(x y)">`, so it scales with no CSS maths. Reuse the shapes in `cards/_card` by extracting them, never a second copy. Pattern ids must be deterministic in the TV fragment (`cards/_card` uses `SecureRandom`), otherwise every poll looks like a change.
6. Polling: `XMLHttpRequest` to `/tv/:code/state`, the next request 1 s after the last one finishes, with a timeout, and it carries on after errors. Swap the HTML only when it changed. Countdowns run in the browser from `started_at` and duration, corrected with `/clock`.
7. Dark theme only. Card colors: classic by default, with a color-blind choice on the `/tv` form.
8. Size everything in `vw` and `vh`, with a margin at the edges for TV overscan. The form must work with a TV remote: large input, large button, visible focus.

Do not use in the TV CSS or JS: flex `gap`, `aspect-ratio`, `min()`/`max()`/`clamp()`, `inset`, `:is()`, `:where()`, `:has()`, `:focus-visible`, `@layer`, container queries, `oklch()`, `color-mix()`, CSS nesting, `dvh`, optional chaining, `??`, private fields, ES modules.

### Tests asked for

- Request specs with a Samsung TV user agent, an old desktop Chrome and a current Chrome, for the redirects, the 406 and the three TV routes
- A spec that fails if the TV CSS or JS contains anything from the list above
- Two `/tv/:code/state` requests with no game change return an identical body
- A manual check in an old Chromium: the npm package `chrome-aws-lambda@1.7.0` contains a Linux x64 build of Chromium 70 (brotli compressed, in `bin/`). Run it in Docker with `puppeteer-core@1.11.0`, outside the repo. Do not add either as a dependency

### Docs asked for

Update SPEC (big screen, browser support, the 406 text), the design system, future-direction and the changelog. The 406 text should now say: "Your browser is not supported. On a phone or computer, update your browser. On a TV, open onset.joaotorr.es/tv."

### Checked against the code when filing

- **`/clock` answers 406 to the TV today** (`ClocksController` inherits the gate), so items 1 and 6 conflict as written. See the Decided line.
- **Start and restart (item 4).** The player screen has no Start game or Play again button for the host, only the ready vote. Once ended, the vote waits for active players only (seen in the last 30 s), so it always completes. While waiting, `Game#ready_waiting_count` counts every person who joined, active or not: one who joined and left without tapping ready blocks the start, and nobody can remove a person. The way out that exists: the host's own phone opens **Show on a big screen →** from the player screen, which holds Start game. So it is possible in every state, on the host's phone or computer, not always from the player screen alone.
- **The spec and design system already carry 255's message** (315357a, SPEC §10 Themes and Static error pages): both need the new words. SPEC §5 `406` says such a browser "never shows a screen to tap", which stops being true.
- **A new way to read a room by code.** `/tv/:code` and its state show what `/games/:code` shows to anyone with the code, nothing more. Their rate limit is not settled: a TV polls about 60 times a minute and shares its IP with the table.
- **The Chromium 70 build is x64** and this Mac's Docker is arm64, so the container needs `--platform linux/amd64`.

## Comments

Decided: `/clock` skips `allow_browser` too, because the request's countdowns read it and it returns only the server's time. Instead of: only the three TV routes skipping it, with the time carried another way.

Decided: this replaces 255 whole, message included, and 255 stays `held` rather than `wontfix`, because the owner asked for it on hold. Instead of: merging into 255, a text-only behavioural ticket.

Design gap: SPEC says nothing about the TV pages: a search for `/tv`, TV redirects, polling, overscan and a lost connection finds none of them, and the screen exists only in this ticket's Request. Two SPEC sentences contradict it: §5 `406` ("such a browser never shows a screen to tap") and §10 Themes, which quotes 255's message. The Request settles the routes, the redirects, the dark theme, display only, the three states and the polling; those need writing into SPEC, not asking. What neither the Request nor SPEC decides, for triage, so that a brief does not have the design tool invent it:

**The code form's error.** `/tv` takes a room code. SPEC §8 Landing gives the landing's own code field "Room not found", the field emptied with a red border.

**1.** `/tv` does the same for a blank or unknown code, keeping the card color choice made (recommended): one behavior for one kind of field.

**2.** The code stays in the field to be corrected: less typing with a remote, but different from the landing.

**The card colors.** The Request puts the color-blind choice on the form, but a TV redirected from `/games/:code` lands on `/tv/:code` and never sees the form.

**3.** The form writes the existing `card_colors` cookie and `/tv/:code` reads it, classic without one (recommended): survives a reload and a redirect. A redirected TV opens `/tv` once to change it.

**4.** The choice travels in the address: no cookie, but it is lost on a redirect.

**A room that is not there.** `/tv/:code` with an unknown code, or a room the 24-hour cleanup deletes while the TV is open (the state request then answers `404`).

**5.** Both lead to `/tv` with "Room not found" (recommended): the TV is never left on a dead screen, and the next code can be typed.

**6.** A full-screen "Room not found" with a link to `/tv`: one more screen to draw and one more press.

**A lost connection.** Polling carries on after errors, and nothing says what the room sees meanwhile.

**7.** The last screen stays, and after several failed requests in a row a small "Reconnecting" line shows until one succeeds (recommended): a frozen board otherwise looks like a live one. Triage names the count and the words, and whether a `429` counts as a failure.

**8.** Nothing shows: simpler, but players cannot tell a stale board.

**Waiting, where Start game stands.** With no controls on the TV, SPEC §8's Start game, add-bot, level and remove controls, Join from this computer link and settings button have no place, and no text says how the game starts.

**9.** All of them go, and in Start game's place one line gives the count of players ready and says to tap I'm ready on each phone, with the existing reasons a room cannot start (too few players, no person) shown there when they apply (recommended). Triage writes the exact words.

**10.** They go with nothing in their place: the room has to work out how to start.

**A start blocked by someone who left.** One who joined and left without tapping ready blocks the ready vote (Checked against the code). The way out is Show on a big screen on the host's own phone, then Start game.

**11.** The TV does not mention it, and it is told to the owner as the limit item 4 asked to flag (recommended): rare, and a line for it would crowd every waiting screen.

**12.** The waiting line names the way out as well.

**Ended, where Play again and Back to the main screen stand.**

**13.** Neither shows, and one line says to tap Play again on each phone, with the vote's count (recommended): the same pattern as waiting.

**14.** That line, plus a link to `/tv` for another room: the one control on the screen, reachable by remote.

**What carries over while playing.** SPEC §8 and §11 give the big screen claim and result borders, the arrival outline, the Forfeited panel and tag, the bot mark, the deck line and panel fades. The Request names only the board, the scoreboard and the band in all its states.

**15.** All carry over in the dark theme's colors, except that motion is a change of opacity or nothing (recommended): the borders tell the room what happened, and old TVs are slow.

**16.** The borders and panels carry over with no motion at all: simplest, but a panel disappears abruptly.

**Sizes and overscan.** SPEC's Fit and Small windows rules start from pixel windows and name no TV margin. The owner tested 1920×980 and 1536×780.

**17.** Landscape only, one layout in `vw` and `vh`, which must fit 1920×1080, 1920×980, 1536×780 and 1280×720 with 18 cards, 8 players and 20-character names, inside a margin of 5% on every side (recommended): 5% is the usual TV safe area.

**18.** The same with a margin of 2.5%: larger cards, but a TV that crops more cuts the edges.

Also for triage, no choice for the design: the state route's rate limit, high enough for a TV polling about 60 times a minute behind the same IP as the players; the page titles; what shows with scripts off; and a glossary term for this screen, since GLOSSARY's Big screen entry says to avoid "TV".

Triage, 2026-12-24: the gap is settled in SPEC, TV screen, with the §1, §5, §8, §10 and §17 lines it touches, the glossary and future-direction. Options 1, 3, 5, 7, 9, 11, 13, 15 and 17 taken. The design entry still has to update the design system's Static error pages, which names ticket 255 for the 406 message.

Decided for you: a wrong or blank code brings `/tv`'s form back with "Room not found", the field empty and the card colors choice kept, because the landing's code field does the same. Instead of: leaving the code in the field to correct.

Decided: the form writes the existing `card_colors` cookie and `/tv/:code` reads it, because it survives a reload and a redirect. Instead of: carrying the choice in the address.

Decided: an unknown code, or a room deleted while its screen is open, leads to `/tv` with "Room not found", because the next code can be typed there. Instead of: a full-screen message.

Decided for you: "Reconnecting…" shows over the last screen after 3 failed requests in a row (no connection, 5 s without an answer, or any answer but 200 and 404, so a 429 counts) and goes at the next success, because a frozen board looks like a live one. Instead of: showing nothing.

Decided for you: while waiting, "n of m ready" and "Tap I'm ready on your screen to start" stand where Start game does, or the reason the room cannot start; once ended, "Tap Play again on your screen", then "waiting for n more" once someone has voted. It says "your screen", not "your phone", because SPEC §1 Terms does. Instead of: nothing in their place.

Decided for you: the TV screen does not mention that a person who joined and left without tapping I'm ready blocks the start; the host starts from Show on a big screen on their own device. Because it is rare and a line for it would crowd every waiting screen. Instead of: naming the way out on the screen.

Decided: no link or control on the room's screen, a link to `/tv` included, because the request says display only. Instead of: one link to open another room.

Decided: borders, arrival outline, tags, bot mark, deck line and every band panel carry over, with a change of opacity as the only motion, because they tell the room what happened. Instead of: dropping them or the fades.

Decided: landscape only, one `vw` and `vh` layout inside a 5% margin on every side, fitting 1920×1080, 1920×980, 1536×780 and 1280×720 with 18 cards and 8 players, because 5% is the usual TV safe area. Instead of: a 2.5% margin.

Decided: the state route takes 300 requests a minute per IP, a count of its own, because one TV sends at most 60 and shares its IP with the table. Instead of: no limit, or one a second TV would meet.

Decided: it is called the TV screen, titled "TV screen · Onset" and "TV screen · Room CODE · Onset", because the address is `/tv` and it must read apart from the big screen. Instead of: calling both the big screen.

Decided: with scripts off the page shows the room as loaded with "This screen needs JavaScript to update.", it has no live region for screen readers, and it loads the display font as the other pages do, with the system sans as fallback. Instead of: an automatic page refresh, a live region of its own, or the system font alone.

Decided: the brief draws new `tv-*` boards only and leaves every big screen board as it is, named there as a reference, because the big screen does not change. Instead of: redrawing `win-big-wait720-dark`, `claim-big-dark`, `back-big-ended-1920-dark` and the other dark ones from the code first.

Design proposes: "Reconnecting…" and "This screen needs JavaScript to update." show in a place of their own, a row kept empty at the top left of the room, so they cover nothing. SPEC's TV screen says the line "shows over" the last screen.

Design proposes: the room tile with the code and the address also shows once ended, above "Players", as on the big screen. SPEC's TV screen names the tile only while playing.

Design question: does Room code take focus as `/tv` opens? The board draws it focused. Focused, a TV may open its on-screen keyboard at once, so the code can be typed straight away; not focused, the first press of the remote goes to it. SPEC is silent. The join page's name field does take focus.

Decided: focus on the TV code form is a 0.6vh ring in a new token, `tv-focus` (`#93C5FD`), past a 0.5vh gap, on `:focus`, because 2px of `blue-500` does not read from across a room. It changes the focus outline rule on this page only. Instead of: the 2px `blue-500` outline.

Decided: the marked Card colors option on the TV code form carries a tick, so marked and focused never read as one. Instead of: the plain `gray-500` segment, which every other segmented control keeps.

Decided: on the TV screen the arrival outline touches the card and the borders are sized in card units, because they are drawn inside the board's one `<svg>` and must fit half the gap at every size. Instead of: the big screen's outline 4px off the card and its px widths, which stay there.

Decided: the TV screen's caller shades are fixed hex and `rgba()`, any color outside the 8 presets mixed on the server at the same 70 to 30, because Chromium 69 has no `color-mix()`. Instead of: the big screen's `color-mix()`.

Decided: waiting pills on the TV screen are always two columns at one size, and the ended headline has two sizes picked by the server from the name's length, because that layout has no steps by window size. Instead of: the big screen's steps by player count and window height.

Triage, 2026-12-24: the two Design proposes and the Design question above are settled in SPEC, TV screen, and the work is split.

Decided for you: Room code takes focus as `/tv` opens, also after "Room not found", because the code can then be typed at once and the join page's name field does the same. On some TVs the on-screen keyboard may open by itself. Instead of: the first press of the remote going to the field.

Decided: "Reconnecting…" and "This screen needs JavaScript to update." have a row of their own at the top left, kept empty otherwise, as the design proposes, because they then cover nothing and move nothing. Instead of: showing over the last screen.

Decided: the room tile also shows once ended, above "Players", as the design proposes, because the big screen shows it there. Instead of: only while playing.

Decided: each card on the TV screen has its name for a screen reader, in the words of the card colors shown, because SPEC §10 gives one to every card. Instead of: an unnamed drawing.

Decided: Priority high, because the big screen does not work at all on these TVs and the owner un-parked it mid-run. Instead of: normal.

Decided: split into five, each built on the one before (code form and scoreboard, waiting and live updates, board, band, ended), because it is more than one session can hold and they share one CSS file and one script. Instead of: one ticket, or parts built side by side.

Decided: old TVs are redirected, and the 406 message changes, only in the last part, because no one should be sent to a half-built screen. Instead of: the redirects first, in the request's order.

Split into 260, 261, 262, 263, 264.
