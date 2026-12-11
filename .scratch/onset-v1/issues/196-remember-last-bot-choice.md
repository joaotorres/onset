# 196: Remember a logged in player's last bot choice on Start a game

Status: deployed
Kind: behavioural
Blocked by: 195, 197
Priority: normal
Feature: Game options
Model:
Effort:
Changelog: When you're logged in, Start a game's A bot choice comes set the way you last picked it.

## Request

Deferred from 195. Remember a logged in player's last bot choice on the Start a game screen, with the other last game options (Accounts, Last game options), once ticket 194 has added the bot choice there. Blocked by 194 and 195.

## Spec references

- Accounts, Last game options (What is kept, When they are written, Where they show, Read leniently, Telemetry)
- AI opponent, Adding a bot from the landing (Remembered)
- 8. Landing (`/`), A logged-in player's last choices
- Shared: 4. Data Model, Account tables (`users.last_game_options`)
- Shared: 5. Routes, `POST /games`

## Scope

- No migration: the `bot_level` key goes into the `users.last_game_options` json column ticket 195 adds
- `User`: the last game options reader gains the bot choice, read leniently (anything but `easy`, `medium` or `hard` is No bot); the writer stores `bot_level` with the three options, the level of the bot the room was started with or `"none"`
- `GamesController#create`: for a logged-in browser, write the landing's bot choice with the three options, every time, from the `bot_level` that actually added a bot (an invalid or missing `bot_level` is stored as `"none"`). A guest writes nothing; a create refused by the rate limit writes nothing
- The landing view (`lobbies/new`), and its rate-limited re-render: the bot choice built by ticket 194 (No bot, Easy, Medium, Hard) takes its checked state from the logged-in User's last game options; a guest and a User with no saved bot choice get No bot
- Must not touch: the bot choice's markup and look beyond its checked state, the add-bot, level and remove controls, `Game#add_bot!` / `change_bot_level!` / `remove_bot!` (they never write the User), `game_created` telemetry, the join page

## Acceptance criteria

- A logged-in User's `POST /games` with `bot_level=hard` (and any of the three options) stores `"bot_level" => "hard"` in `last_game_options`, alongside `mode`, `hide_scores` and `deck_levels`
- A later `POST /games` with no `bot_level`, or with `bot_level=bogus`, stores `"bot_level" => "none"`: No bot is remembered
- A guest's `POST /games` with `bot_level=easy` creates the room with its bot as before and writes no User; a `429` create leaves `last_game_options` unchanged
- For a logged-in User whose saved `bot_level` is `easy`, `medium` or `hard`, `GET /` renders that level checked and No bot unchecked; with `"none"`, No bot checked
- For a guest, a User with `{}`, a User with options saved before this ticket (no `bot_level` key) and one with an unexpected value (`"bogus"`, `true`), `GET /` renders No bot checked
- Adding, changing the level of or removing a bot on the waiting screen leaves the User's saved `bot_level` unchanged
- After logout `GET /` renders No bot; logging in again brings the saved bot choice back
- No JS: the checked state comes from the server render

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: extend ticket 195's `User` model spec (reader leniency for `bot_level`, writer storing the level or `"none"`); request specs in `spec/requests/games/create_spec.rb` (logged-in write of each level and of `"none"`, guest no write, 429 no write) and `spec/requests/lobbies_spec.rb` (the bot choice's checked state for each saved value, `{}`, a pre-196 hash, unexpected values and a guest), using the login helpers in `spec/support/login_steps.rb`; one request spec that a bot add, level change and removal leave `last_game_options` as it was.

## Out of scope

- Remembering bots added, changed or removed on the waiting screen, or how many bots a room ended with
- Remembering the choice for guests or per browser
- Any "remembered" note, reset control or new telemetry event or property
- Changing the bot choice's look or place on the landing (ticket 194's design pass)

## Comments

Decided: no migration, the bot choice is a `bot_level` key in ticket 195's `users.last_game_options` json column, because 195 chose json so this needs no second migration. Instead of: a `users.last_bot_level` column.

Decided: only the landing's choice is remembered, stored as the level of the bot the room was started with or `"none"`, written by `POST /games` alone, because the request asks for the choice on the Start a game screen and Last game options says nothing else writes them. Instead of: remembering the waiting room's bots as the room started, which a waiting screen add or removal would change.

Decided: No bot is remembered as `"none"`, written every time as the other options are, so a User who drops the bot gets No bot next time. Instead of: keeping the last level until another is picked.

Decided: a missing or unexpected `bot_level` reads as No bot, so options saved before this ticket and odd values fall back to the default, as the other three options read. Instead of: validating the stored value.

Decided: Priority normal, because the owner asked for the bot choice in ticket 195's request, so this follow-up is the user's own request, not a low one. Instead of: low, as a Deferred from ticket.

Decided: Blocked by 194 and 195, because the bot choice and the `last_game_options` column it extends are built there. Instead of: building it alongside either.

Decided: Blocked by 195 and 197, because ticket 194 was split and 197 builds the landing's bot choice, while 194 stays `split` and would never unblock it. Instead of: keeping 194, or waiting on 198 too.

Decided: the spec that waiting screen bot changes leave the saved choice alone covers adding and removing a bot only, because the level change is ticket 198's and not built yet, and it never writes the User. Instead of: waiting on 198 to test it.

Deferred (minor): Test that changing a waiting bot's level (`PATCH /games/:code/bots/:id`) leaves a logged-in User's saved `bot_level` unchanged, beside the add and remove cases in `spec/requests/games/create_spec.rb`, now that ticket 198 built the level change; the code already leaves it alone. From quick review 20261210-183841. Filed as 201.
