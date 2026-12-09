# 133: Claim profile: join logged in, Continue as NAME, claim at login

Status: deployed
Kind: visual
Blocked by: 130
Priority: normal
Feature: Accounts
Model: fable
Security: yes
Effort:
Changelog: On the join page you can log in to count the game in your stats or continue as your player from a second browser, and logging in keeps the player you already joined with.

## Request

Split from 128. A logged-in player's Player belongs to their account: joining logged in sets it, the join page shows the account line and prefills the last name, a second browser of the same account continues as that Player, and logging in claims the guest Player this browser already holds.

## Spec references

- SPEC Accounts, Where an account shows (Join page), Claim profile
- SPEC Shared: 4. Data Model, `Player` (`user_id` and its unique index), Account tables (`users.last_player_name`)
- SPEC Shared: 5. Routes (`POST /games/:code/players/continue`; Rate limits, Joining)
- SPEC 8. Join page (the Accounts paragraph)
- `docs/design-system.md` v16: Components > Account line; Screens > Join page (Account line, Continue)

## Scope

- One migration: a unique index on `players (game_id, user_id)` where `user_id` is not null (the column exists)
- Joining logged in: the new Player gets the User's `user_id` and the join writes the name to `User#last_player_name`; the name field comes prefilled from it when the User has one
- The join page's account line under Join (after "Use this screen as the big screen instead" for the creating browser): for a guest, "Log in to count this game in your stats", to `/login?return_to=` the join page; logged in, "Playing as EMAIL." and "This game counts in your stats."
- When the User already has a Player in the room: "You're in this room as NAME" and **Continue as NAME** in place of the form, in any status; `POST /games/:code/players/continue` gives this browser that Player's `player_token` and opens its player screen, adding no player (the 8-player cap and the late-join block do not apply), counted with joins in the joining rate limit. Anyone else posting there gets the join page back
- A join that would give the User a second Player in the room, a race at the index included, is refused the same way (the Continue page)
- At every login, by code or by the login link (132), through the one step both logins share: the guest Player this browser's `player_token` names, a person with no `user_id` in a room that still exists, becomes the User's, silently, unless the User already has a Player in that room
- Must not touch: the game logic, broadcasts, the player screen and big screen, which show nothing of accounts

## Acceptance criteria

- A logged-in join creates a Player with the User's `user_id` and sets `last_player_name`; the next join page for that User comes with the name prefilled, still editable
- A guest sees "Log in to count this game in your stats", which returns to the same join page after login
- Logged in, the join page shows "Playing as EMAIL." and "This game counts in your stats.", the email on one line with an ellipsis and the full email in `title`
- From a second browser, the same User sees "You're in this room as NAME" and **Continue as NAME**, in a waiting, playing, ended or full room; pressing it opens that Player's screen and both browsers act as that Player
- A direct `POST /games/:code/players` by a User already in the room adds no player
- `POST /games/:code/players/continue` from a guest, or a User with no Player in the room, gets the join page back and changes nothing
- Logging in on a browser holding a guest Player's cookie sets that Player's `user_id`; it does not when the User already has a Player in that room, and never touches a bot or another User's Player
- No game screen, broadcast or telemetry event carries the email

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: a request spec for the logged-in join, the second-Player refusal, Continue in each status and from a guest, and the claim at login; a system spec of the join page logged in and the Continue page.

## Out of scope

- Writing `game_results` for a claimed Player whose room has ended (the stats ticket)
- Claiming any Player but the one in this browser's cookie, or asking before claiming
- Any account mark on the game screens

## Comments

Design: v16 (design-entry 128, 435da1e) covers the join page account lines and the Continue page.

Decided: the join page answers 422 when a join or a Continue is refused (a second Player for the User, Continue from a guest or a User with no Player there), because a Turbo form needs a non-2xx render to show it. Instead of: 200.

Decided: no `jtTrack` event for Continue, because neither the ticket nor SPEC §17 lists one. Instead of: inventing a `player_continued` event.

Decided: the migration adds only the partial unique index `index_players_on_game_id_and_user_id` on `players (game_id, user_id)` where `user_id IS NOT NULL`, because the ticket's scope names it and SPEC §4 specifies it; no table or column added.

Security note: the claim at login (`Player.claim_for`) takes only the guest person Player named by this browser's encrypted `player_token`, never a bot or another User's Player, and skips callbacks so no broadcast carries anything.

Deferred: on the join page, a logged-in player who already has a Player in the room sees join-refusal errors above **Continue as NAME**, which still works: "This room is full" shows for a full room (`app/views/players/new.html.erb` adds it before the Continue branch), though SPEC Claim profile says the cap does not apply to Continue. Every base error that only refuses a new join (the full room, and any other such message the page puts in that box) is left out when the page shows Continue; errors that apply to Continue too, such as the join rate limit's, stay. A request spec covers a full room with Continue. Filed as 138.

Deferred (minor): tidy-ups left by the account builds. In `app/controllers/players_controller.rb` the comment "SPEC.md, §8 Join page: the host browser's newest player is the host player..." is glued onto the end of the `current_user&.update!(last_player_name: ...)` line; it goes back on a line of its own above the host line. GLOSSARY.md's Account and Stats entries list `_Avoid_: Profile` while SPEC Accounts has a `### Claim profile` heading: the glossary and SPEC agree on one word. Filed as 139.

Deferred (minor): spec helpers copied between spec files, against CLAUDE.md Testing ("A helper two spec files use lives in `spec/support/` ... never as a second copy"): `log_in_as(email)`, the same in `spec/system/claim_profile_spec.rb` and `spec/system/login_layout_spec.rb`; the cookie expiry parser, `cookie_expiry` in `spec/requests/known_browsers_spec.rb` and `session_cookie_expiry` in `spec/requests/sessions_spec.rb`, which differ only in the cookie name; and `lock_email` in `spec/requests/known_browsers_spec.rb`, whose opening lines `spec/requests/login_links_spec.rb` repeats. Each moves to `spec/support/` (`LoginSteps` or a shared context its callers include) and both callers use it; assertions stay as they are. Filed as 140.

Decided: these are left out of 133 and filed as follow-ups by quick review 20261208-221001, because 133's other criteria are met. Instead of: reopening 133.
