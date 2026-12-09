# 134: Your stats: games played, sets found, win rate, fastest claim

Status: deployed
Kind: visual
Blocked by: 133
Priority: normal
Feature: Accounts
Model:
Security: yes
Effort:
Changelog: Logged in, you can see your games played, sets found, win rate and fastest claim on your stats page.

## Request

Split from 128. When a room ends, each logged-in player's result is kept, and `/stats` shows the User their games played, sets found, win rate and fastest claim, reached from the landing's account line.

## Spec references

- SPEC Accounts, Stats; Claim profile (At login, the ended room's result); Where an account shows (Landing, Log out)
- SPEC Shared: 4. Data Model, `Game` (`started_at`), Account tables (`game_results`)
- SPEC Shared: 2. Game Rules, Round flow (Game end); Shared: 12. Background Jobs (`CleanupIdleGamesJob` never deletes `game_results`)
- SPEC Shared: 5. Routes (`GET /stats`)
- `docs/design-system.md` v16: Components > Stats block, Log out button, Account line; Screens > Stats, Landing (account line)

## Scope

- One migration: the column `games.started_at` (nullable datetime) and the table `game_results` as SPEC §4 gives it (`user_id` indexed)
- `Game#started_at` set by every change of status to `playing` (`start!`, the ready vote, `restart!`)
- When a room goes from `playing` to `ended`, the same update writes one `game_results` row per Player with a `user_id`: mode, hide_scores, deck_levels, player and bot counts, the player's sets found (correct claims started since `started_at`), `won` (sole winner by `Game#winner`), `tied` (sharing first place), `fastest_claim_ms` (shortest correct claim, `started_at` to `resolved_at`, nil with none), `finished_at`. A room with no `started_at` writes nothing
- At login, when the claimed guest Player's room has already ended, its result is written then, once
- `GET /stats` on the form page shell: "Your stats", the email (wrapping, never cut), the 2×2 stats block (Games played, Sets found, Win rate as a whole percent, Fastest claim as "2.4 s" or "None yet"), or the empty panel "No finished games yet. Your stats start with your next game.", then **Log out**. A browser not logged in goes to `/login?return_to=/stats`. Noindex
- The landing's logged-in account line gains **Your stats**, beside Log out
- Must not touch: the game's own rules, scores and broadcasts; `CleanupIdleGamesJob` keeps deleting rooms but never `users` or `game_results`

## Acceptance criteria

- Starting, ready-voting into play and restarting a room each set `started_at`
- A room ending writes one row for each logged-in Player and none for guests or bots; a restarted room's row counts only the claims of its own game
- A sole winner's row has `won` true; a tie for first has `won` false and `tied` true for each tied player
- `fastest_claim_ms` is the shortest correct claim's SET! to judged time, nil when the player found none
- Logging in on a browser whose guest Player is in an ended room writes that row once; logging in again writes no second row
- `/stats` shows the four numbers over every row: games played, sets found, win rate rounded to a whole percent, fastest claim to one decimal with " s", or "None yet" with games but no correct Set
- With no rows, `/stats` shows the empty panel in place of the numbers
- `/stats` logged out redirects to `/login?return_to=/stats` and returns there after login
- A room deleted by the idle cleanup leaves its `game_results` rows
- The landing's logged-in line shows **Your stats** linking to `/stats`
- `/stats` shows only the logged-in User's own rows

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: a model spec for the result written at game end (sole win, tie, a restarted room, a guest and a bot, no `started_at`) and at login into an ended room; a request spec for `/stats` logged in, empty, and logged out.

## Out of scope

- A public profile, a per-game history list, filters by mode or option, a link from Game over
- `duration_seconds` from `started_at` (§17 says the event does not read it yet)
- Deleting an account and its stats (129)

## Comments

Design: v16 (design-entry 128, 435da1e) covers the stats page, its empty state and the landing's Your stats link.

Decided: `game_results.user_id` has a foreign key to `users` and `User has_many :game_results, dependent: :delete_all`, because a row without its User would break the stats page and 129's delete needs the rows gone with the account. Instead of: a bare indexed column. The migration is additive: `games.started_at`, and table `game_results` with the SPEC §4 columns, `mode` a string, `hide_scores`, `deck_levels`, `won`, `tied` booleans defaulting false, and timestamps.

Decided: no `jtTrack` event for the Your stats link or the stats page, because §17 lists none for them. Instead of: a `stats_viewed` event.
