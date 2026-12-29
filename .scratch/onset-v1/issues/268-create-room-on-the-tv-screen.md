# 268: Create a room on the TV screen, hosted by the first person to join

Status: deployed
Security review: done 2026-12-25
Kind: visual
Blocked by: 267
Priority: normal
Feature: TV screen
Model:
Security: yes
Effort:
Changelog: You can create a room on the TV itself with one press of the remote, and the first person to join picks the game options on their phone.

## Request

Split from 266, part 2 of 2. `/tv` opens with a **Create a room** button already focused, so one press of the remote's OK creates a room and shows its QR and code. The TV is not the host: the first person to join is, on their own device, and picks the game options there (267).

## Spec references

- SPEC.md, TV screen (`/tv`): its opening paragraph; Getting there (The start page, Creating a room, The code form, Who hosts it, Card colors); What it shows > Waiting; How it is built and drawn
- SPEC.md, §4 Data Model: `host_player_id`, `first_joiner_hosts`
- SPEC.md, §5, the `/tv` rows and `406`; Rate limits > Room creation
- SPEC.md, §8 Join page (a room created on the TV screen)
- SPEC.md, §10 Palette (the `card_colors` cookie)
- SPEC.md, Accounts > Joining straight in; Last game options
- SPEC.md, §17 Setup, Custom events (`game_created`, `player_joined`)
- DESIGN (`docs/design-system.md`, v31, ticket 266): Shared: Tokens (`tv-focus`); Shared: Rules added in v31; Components > TV code form, TV vote line; Screens > TV screen (the rows of Code form, the start page). Boards `opt-tv-start-1080-dark`, `opt-tv-empty-720-dark`

## Scope

**The migration.** `games.first_joiner_hosts`, boolean, default false, not null. Additive, the only one of this ticket.

**Creating.**

- `POST /tv` in `TvsController`, open to old browsers as the rest of it is, with the CSRF check. It creates a Standard room with every option off, no bot and `first_joiner_hosts` true, writes or deletes `card_colors` by the choice sent, sets no `host_game` cookie, leaves a logged-in User's last game options alone and redirects to `/tv/:code`
- Room creation is one count of 10 a minute per IP across `POST /games` and `POST /tv`: today `GamesController` has it alone, so the two need the same key. Over it, `/tv` comes back as `429` with "Too many new games. Try again in a minute." under Create a room, that button focused, and the card colors sent both kept and marked

**The start page.** `tvs/new` redrawn as Components > TV code form: the line "Create a room, or enter the code of one made on another device.", Create a room with its message line, the card with Room code and Show the room, then the one Card colors choice, which both ways in send. No script, and markup and CSS Chromium 69 takes. Show the room stays a GET whose address carries the code and the card colors and never a CSRF token. Enter in the Room code field shows the room, never creates one. `autofocus` is on Create a room, or on Room code after "Room not found".

**The first joiner.** In the one join (`PlayersController#join_room`, for the form and for joining straight in): while `first_joiner_hosts` is true, the join that saves first gets the room's `host_game` cookie, is recorded in `host_player_id` and clears the column, in one transaction under the game lock. Their own screen then has the host's controls, `player_joined` says `is_creator` true, and later joiners are ordinary. A refused join and an opened join page change nothing.

**The TV's line.** In a room with `first_joiner_hosts` still true the vote line is "The first to join picks the game options" alone; the first join brings the usual lines back.

**Telemetry.** `game_created` gains `created_from`: `landing` from `GamesController#create`, `tv` from the first person's player screen, sent with their `player_joined`. No telemetry on the TV pages.

Must not touch: the landing's form, the big screen, the join page's words, the TV room's other states, the idle cleanup.

## Acceptance criteria

- With a Samsung TV user agent (Tizen 5.5, Chrome 69), an old desktop Chrome and a current Chrome, `POST /tv` creates a room and redirects to its `/tv/:code`; `POST /games` still answers `406` to the first two
- The room is Standard, with every option off, no bot and no player. `GET /tv` creates nothing. `POST /tv` without a valid CSRF token creates nothing, with forgery protection on
- The browser that sent it has no `host_game` cookie: its start, restart, bots and options requests for that room answer `403`
- The first person to join by the form is host, and so is a User who joins straight in: they see the add-bot control and Game options, their requests to both work, and Start game works from their big screen. The second person has none of it
- Of two joins at once, one is host. After a refused join (a blank name, over the join limit) and after opening the join page without joining, the next person to join is host
- In a landing room whose creator has not joined, a stranger who joins first is not host
- When the host leaves, nobody else becomes host
- The first joiner's join page has no **Use this screen as the big screen instead** link
- Create a room has the focus when `/tv` opens and after a refused create, Room code after "Room not found"; one Enter on the opened page creates a room; Enter in Room code shows the room or "Room not found" and creates none
- Color-blind marked, then Create a room: the room's cards on the TV are Color-blind and the cookie lasts a year; Classic deletes it. So after a refused create
- Ten creates in a minute across the landing and `/tv` pass; the eleventh, from either, is refused with its own page's message, and creates no room
- "Show the room" leaves no token in the address
- The empty TV room says "The first to join picks the game options" and not "Need at least 2 players"; after the first join, with no reload, "Need at least 2 players". An empty landing room on the TV screen says "Need at least 2 players"
- `game_created` goes out once per TV room, from its first person's player screen, with `created_from` `tv`, `mode` `standard` and `bot_level` `none`; from the landing it has `created_from` `landing`
- A logged-in User's last game options are the same after creating on the TV
- The banned-features spec passes on the changed CSS
- Measured in a real page at 1920×1080, 1920×980, 1536×780 and 1280×720: the start page has no page scroll, stays inside the margins, the field and its message end by 43.6vh, and nothing moves when either message shows; the empty room's line is on one line. Each control's focus is the `tv-focus` ring, apart from the marked option's look

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: request specs for `POST /tv` (user agents, cookies, the shared limit, CSRF), for the first join by both ways and the refused ones, and for the two events; a model or concurrency spec for two first joins; system specs for focus, Enter and the fit at the four sizes. Existing specs this touches: `spec/requests/{tvs,tv_waiting,tv_state,lobbies,telemetry}_spec.rb`, `spec/requests/games/create_spec.rb`, `spec/requests/players/straight_in_spec.rb`, `spec/system/tv_screen/{code_form,waiting_fit}_spec.rb`, and the banned-features spec, `spec/assets/tv_browser_features_spec.rb`.

## Out of scope

- The options control itself (267)
- Any other control on the TV: Start game, Play again, options, bots
- A new host when the first joiner leaves

## Comments

Decided: the migration adds the one column the ticket names, `games.first_joiner_hosts` (boolean, default false, not null). Additive.

Decided: the start page is one GET form whose Create a room button turns it into a POST (`formmethod`, `formaction`), so the one Card colors choice goes with either button without a script. A hidden first submit button is the form's default, so Enter in Room code or on a card color shows the room and never creates one. The CSRF token travels on Create a room itself, not in a hidden field, which the GET would put in the address.

Decided: the first join and becoming the host are one model method, `Game#save_join`, added to SPEC §4 Methods. It takes the game lock only while `first_joiner_hosts` is true, so every other join saves as before.

Decided: what the landing, the TV screen and the first join share (the limit on room creation, its message, the host cookie, `game_created`) is one concern, `CreatesRooms`, not a copy in each controller.

Decided: CHECK fails on gem advisories only (bootsnap, kamal, rdoc, rubyzip), which this build did not touch, so it is committed as it is. The importmap audit and Brakeman, run on their own, find nothing.

> *Added by the quick review 20261225-193202.*

Deferred (batch spec-helpers): move `focused` and `marked_colors`, written the same in `spec/requests/tv_create_spec.rb` and `spec/requests/tvs_spec.rb`, to `spec/support/`. Filed as 251.

Deferred (low): A logged-in host who opens their room in a second browser and presses **Continue as NAME** on the join page (`PlayersController#continue`, `app/controllers/players_controller.rb`) sees the host's controls on that player screen (the add-bot row, each bot's level and remove controls, Game options: all drawn from `games.host_player_id`, `Player#shows_bot_controls?` in `app/models/player.rb`) but has no `host_game` cookie there, so every one answers 403 and nothing happens, with no message; it is so in a landing room and, since 268, for the first joiner of a room created on the TV screen. Make the two agree and say which in SPEC (Accounts, Claim profile > Joining again from another browser; §4 `host_player_id`): either Continue also gives the browser the room's `host_game` cookie when the Player it takes is the room's `host_player_id` (the User is logged in, and their first browser keeps hosting too), or that second screen shows no host controls. The first changes who can act as host, so triage decides it with the owner if unsure. Add a request spec in `spec/requests/players/` for a host User who continues from a second session: the controls drawn and the options, bots and start requests agree.

Deferred (batch spec-helpers): In `spec/requests/tv_host_spec.rb`, read a session's events and page through the shared helpers instead of parsing the body again: `events_of(session)` to call `session.tracked_events` (`spec/support/login_steps.rb`) after its `follow_redirect!`, and `page_of(session, path)` to return `session.doc` (`spec/support/requests/screens.rb`) after its `get`, dropping both `Nokogiri::HTML(session.response.body)` lines (CLAUDE.md, Testing: never a second copy). Specs only.

Deferred (park): Name the host player once: rename `Player#shows_bot_controls?` (`app/models/player.rb`) to `host?`, with a comment saying it draws the host's controls (the bot rows, Game options) and that requests are still answered by the `host_game` cookie (`ApplicationController#host?`), update its callers (`app/views/controllers/show.html.erb`, `app/views/players/_controller_status.html.erb`, `app/views/players/controller/_roster.html.erb`, the comments in `_add_bot.html.erb` and SPEC §4 `Player`), and have `join_room` in `app/controllers/players_controller.rb` ask `@player.host?` where it writes `@game.host_player_id == @player.id`. No behaviour changes. Parked in docs/tidy-backlog.md.
