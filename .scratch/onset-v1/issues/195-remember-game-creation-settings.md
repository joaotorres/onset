# 195: Remember a logged in player's last game creation settings

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Game options
Model:
Effort:
Changelog: When you're logged in, Start a game comes set the way you last started one: Standard or First to 5, Hide scores and Show the deck as levels.

## Request

The game should remember the last picked game creation settings from a logged in player: Standard / First to 5, Hide scores until the end, Show deck as levels and the now added bot player from this screen.

## Spec references

- Accounts, Last game options (new)
- 8. Landing (`/`), A logged-in player's last choices
- Shared: 4. Data Model, Account tables (`users.last_game_options`)
- Shared: 5. Routes, `POST /games`
- Accounts, Where an account shows, Landing
- GLOSSARY: Account

## Scope

- One additive migration: `users.last_game_options`, json, default `{}`, not null
- `User`: a small reader for the three options, read leniently (a mode other than `quick` is standard; anything but `true` is off), and a writer from a created `Game`
- `GamesController#create`: for a logged-in browser (`current_user`), write the created room's `mode`, `hide_scores` and `deck_levels` to the User, all three every time. A guest writes nothing. A create refused by the rate limit writes nothing (it never reaches the action)
- The landing view (`lobbies/new`): the Standard / First to 5 radios and the Hide scores and Deck levels checkboxes take their checked state from the logged-in User's last game options; a guest and a User with `{}` get today's defaults (Standard, both unchecked). The rate-limited re-render of the landing reads them the same way
- Must not touch: the join page, the name and colors page, the stats page, `game_created` telemetry, the form's markup and look beyond the checked state, the bot controls

## Acceptance criteria

- A logged-in User's `POST /games` with `mode=quick&hide_scores=1&deck_levels=1` stores `{"mode" => "quick", "hide_scores" => true, "deck_levels" => true}` in `last_game_options`
- A later `POST /games` with no options stores `{"mode" => "standard", "hide_scores" => false, "deck_levels" => false}`: an option turned off is remembered off
- A guest's `POST /games` creates the room as before and writes no User
- A `POST /games` refused with `429` leaves `last_game_options` unchanged
- For a logged-in User with saved options, `GET /` renders First to 5 checked (Standard not), and Hide scores and Show the deck as levels checked, matching what was saved; each combination of the three reads back as saved
- For a guest, a logged-in User with `{}`, and a User whose stored values are unexpected (a mode of `"bogus"`, a `"1"` string), `GET /` renders Standard checked and both checkboxes unchecked
- After logout `GET /` renders the defaults; logging in again brings the saved options back
- Joining a room, Play again and saving the name and colors page do not change `last_game_options`
- Deleting the account removes the row and so the options (no extra code; covered by the existing deletion)
- No JS: the form still submits with scripts off, the checked state coming from the server render

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: a `User` model spec for the lenient reader and the writer; request specs in `spec/requests/games/create_spec.rb` (logged-in write, guest no write, 429 no write) and `spec/requests/lobbies_spec.rb` (the landing's checked state for logged-in with saved options, `{}`, unexpected values, and a guest), using the login helpers in `spec/support/login_steps.rb`.

## Out of scope

- The bot choice on the Start a game screen: ticket 194 has not settled its form yet (see Deferred below)
- Remembering the options for guests or per browser (a cookie)
- Any note on the landing that the choices were remembered, a reset control, or showing the options on the stats or name and colors pages
- A new telemetry event or property

## Comments

Decided: store the options on the account in one additive json column, `users.last_game_options` (json, default `{}`, not null), because the request asks for a logged-in player's settings and a json value takes the bot choice later with no second migration. Instead of: three typed columns, or a per-browser cookie that would not follow the User across browsers.

Decided: write all three options on every `POST /games` from a logged-in browser, and nowhere else (not a join, Play again or the name and colors page), because "the last picked game creation settings" are the ones a room was started with. Instead of: saving each toggle as it changes on the landing, which would need JS and a new route.

Decided: guests keep today's defaults, and logging out shows the defaults again, because the request names a logged-in player only. Instead of: a cookie for guests too.

Decided: read the stored values leniently (mode other than `quick` is Standard, anything but `true` is off), so a missing or odd value falls back to the defaults. Instead of: validating the column, which only the server writes.

Decided: no telemetry event and no "remembered" note on the landing, because `game_created` already carries the three options and the form's own state shows them. Instead of: a `game_options_restored` event or a note under Start a game.

Decided: Kind stays behavioural, because only the existing toggle and checkboxes change their checked state, with no new token, component or state. Instead of: visual.

Decided: the bot part of the request goes to a follow-up blocked by ticket 194, because 194's design gap has not settled whether the landing offers one bot or several, nor the parameter `POST /games` takes, so what to remember is not yet defined, and the three options need not wait for it. Instead of: blocking this whole ticket on 194.

Deferred: Remember a logged in player's last bot choice on the Start a game screen, with the other last game options (Accounts, Last game options), once ticket 194 has added the bot choice there. Blocked by 194 and 195. Filed as 196.
