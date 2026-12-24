# 257: Big screen for old TVs

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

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
