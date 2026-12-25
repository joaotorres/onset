# Set — Online Multiplayer Spec

A web implementation of the card game **Set**, played devices-first: each player plays on their own device, a phone or a computer, and a shared big screen (a TV or laptop the whole table can see) is optional. `docs/adr/0001-devices-first-play.md` records why this replaced the Jackbox-style design, where a shared screen showed the cards and phones were only controllers.

This document is the source of truth for the v1 MVP. It is intentionally tight; favor it over guesses, but flag ambiguities back to the spec rather than inventing.

---

## Shared: 1. Overview

**What it is.** Real-time multiplayer Set. Each player plays on their own **player screen** (`/games/:code/controller`), on a phone or a computer, from which they call SET!, pick the three cards and vote. A **big screen** (`/games/:code`) is an optional shared display of the same room: the board, the scores and the announcements, for everyone at the table. Any room can open it at any time, before or during play; it is a URL, not a mode stored on the game, so every game is the same. Since the big screen is optional, the player screen is meant to stand alone; §8 says what each screen shows.

**Terms.** This spec and every user-facing text say **player screen** and **big screen** (`GLOSSARY.md`), never "phone", "controller" or "TV" for the screens. The one exception is the **TV screen** (`/tv`, TV screen), the big screen's simpler version for old smart TV browsers. **Board** means the face-up cards. Code names predate these terms and stay: `ControllersController`, the `controller` route, `#controller_status`, the `board` column and `#board`.

**Stack.** Ruby on Rails 8, SQLite, Hotwire (Turbo + Stimulus), Action Cable with Solid Cable adapter, Solid Queue, Tailwind CSS, deployed with Kamal to a VPS.

**Accounts are optional.** Playing never needs one. A player may log in by a code sent to their email so their finished games count toward their stats (Accounts); nothing in a room changes for them otherwise.

**Non-goals for v1.** No solo/practice mode, no cross-room matchmaking, no native apps. The AI opponent, once v2, has its own section (AI opponent): bots the host adds to a waiting room.

---

## Shared: 2. Game Rules

### The deck

81 unique cards, each defined by four attributes with three values:

- **Number**: 1, 2, or 3 shapes per card.
- **Shape**: oval, squiggle, diamond.
- **Color**: red, green, purple, or blue, orange, magenta with the color-blind card colors. (See palette in §10.)
- **Shading**: solid, striped, outline.

A card can be encoded as an integer `0..80`, with each base-3 digit corresponding to one attribute. This makes Set validity checkable by digit-wise sum mod 3 (see §4).

### What is a Set

Three cards form a Set if, for **each** of the four attributes, the three values are either **all the same** or **all different**. Equivalently: for cards `a`, `b`, `c` with each attribute value in `{0,1,2}`, `(a + b + c) ≡ 0 (mod 3)` digit-wise.

### Round flow

1. The board shows 12 face-up cards drawn from the deck.
2. Players race to spot a Set.
3. A player taps **"SET!"** on their player screen, or a card on the board their player screen shows (§8, Player screen), which also selects that card. Server timestamps the request and atomically locks the claim to the first arrival.
4. The claiming player has **15 seconds** (`Game::CLAIM_TIMEOUT`) to pick 3 cards on their player screen and submit them. A tap picks a card, a second tap unpicks it, and the server keeps the current picks (§11). With exactly 3 picks the player taps **Submit** and the server judges those 3 at once; if the 15 seconds run out first, the server judges the picks it holds. Either way one of three outcomes:
   - **Correct Set** (3 picks that form a Set): +1 point at once. Then the **found Set shows** for **3 seconds** (`Game::FOUND_SET_TIME`): the 3 cards stay where they are on the board, bordered green on every screen, and the board stays frozen, as during a claim: no SET!, no card tap and no No Set from anyone. When the 3 seconds end, those 3 cards are removed and 3 new cards are dealt from the deck (none on a 15 or 18-card board, Edge cases), each into the slot of a removed card, in board order, so on a 12-card board no other card moves on any screen. A removed card's slot with no new card for it (a 15 or 18-card board, or a deck down to its last 1 or 2 cards) closes up, and the cards after it shift along, keeping their order. Board unfreezes. History: until ticket 243 the found Set showed for 5 seconds, `Game::RESULT_TIME`, the length a wrong claim's result still shows, which felt long between one Set and the next. History: until ticket 189 the new cards went to the end of the board, so every card after the Set shifted along the grid. History: until ticket 185 the cards were removed and replaced in the update that judged the claim, and a banner over the player screen's board showed them for 3 seconds.
   - **Wrong Set** (3 picks that do not): −1 point, never below 0, and the claiming player is locked out (cannot claim again). The 3 picks stay on the board, as every card does, bordered red on every screen for `Game::RESULT_TIME`, or until the next claim starts (§11, The result on the board). The lockout's length depends on whether the point was lost: a player who had points (score above 0 before the −1, so the claim is `penalized`, §4) is locked out for **3 seconds** (`Game::SHORT_LOCKOUT`), since the point is the cost; a player at 0, who loses nothing, for **15 seconds**, as long as the claim window, reading `Game::CLAIM_TIMEOUT`, the same constant, so the two never drift. Board unfreezes. History: 5 seconds for everyone until ticket 20; that barely outlasted the announcement, so a wrong claim cost little more than the point. 15 seconds for everyone until ticket 106, which shortened it for a player who loses a point.
   - **Time's up** (fewer than 3 picks): same penalty as a wrong Set: −1 point, never below 0, and the same lockout, 3 or 15 seconds by the same rule, and the same red border on the picks it holds, 1 or 2 of them, none with none. Board unfreezes.
5. **No Set on the board**: any player can tap **"No Set"**. A 15-second countdown (`Game::NO_SET_TIMEOUT`) begins, visible on the big screen and every player screen. Resolution:
   - If **all currently active players** join the call before the countdown ends, it resolves immediately. A player who has forfeited (Forfeit) is no longer counted.
   - Otherwise, the countdown expires.
   - On resolution: deal 3 additional cards from the deck (board grows to 15, then 18 if called again). Hard cap at **18 cards**.
   - If anyone calls **"SET!"** during the countdown, by SET! or by a card tap (item 3), the No-Set call is **cancelled** and the claim flow begins.
   - **Refusal**: any other active player who has not agreed can tap **"There's a Set"** to refuse the call. The call is cancelled at once and nobody, the refuser included, can call No Set for **15 seconds** (`Game::NO_SET_TIMEOUT`, the countdown's own length, so the two never drift): time to find the Set the refuser says is there. SET! stays open throughout. Refusing costs nothing. One refusal per board: the next No Set call on the same board cannot be refused, and the refusal comes back once the board changes (a Set removed or cards dealt).
6. **Game end**: the game ends **once the deck is empty**, in the same update that deals its last cards: the correct Set whose replacements empty it (that Set scores its +1 first, and the deal and the end wait for its 3 seconds of showing, so the room sees the last Set too) or the No Set resolution that deals them. The cards left on the board are not played out. A deal happens only when a found Set's showing ends or a No Set call resolves, never while a claim runs, so the room never ends with a claim pending. A room still playing with an empty deck (one from before this rule) ends at its next correct Set or No Set resolution. History: until ticket 108 the game ended when the deck was empty and no Set was left on the board, and once the deck was empty every active player could also end it early with an **End game** vote. In quick mode the game ends when a player reaches 5 points (`Game::QUICK_WIN_SCORE`), once that Set's showing ends; in a Win by 2 room that player must also lead every other player by 2 points (`Game::WIN_BY_MARGIN`), so play goes on past 5 until a correct Set gives its finder that lead (Win by 2). In any mode it also ends at once when a forfeit leaves fewer than two players in play, or no person (Forfeit). The big screen shows the podium and a "Play again" button that restarts the room at once. Each player screen shows **Play again** as a ready vote: the room restarts once every active player has voted (§8, Player screen, Game over).

### Edge cases

- A player can call No Set even if they were never going to find one — that's the point.
- Wrong-claim lockout (3s with a point lost, `Game::SHORT_LOCKOUT`, else 15s, `Game::CLAIM_TIMEOUT`) only prevents that player from calling SET; they can still observe, call No Set, join No-Set votes and refuse a call.
- If the board grows beyond 12 (after No-Set draws), it stays oversized until a Set is found and removed; replacement cards only re-fill up to 12. Concretely: if board has 15 and a Set is found, board shrinks to 12 (no replacements), the other 12 keeping their order. A removed card's slot with no new card for it closes up the same way.
- The deck running out ends the game (Round flow, Game end), so no screen ever plays with an empty deck.
- A bot (AI opponent) plays only by claiming. It never calls No Set, agrees, refuses or votes to play again, and it is never active, so every vote above that counts active players counts people only. The ready vote to start counts it as voted.
- A player who forfeits (Forfeit) stops playing for the rest of that game: no SET!, No Set, agreeing or refusing, and no vote of theirs is counted, while their score stays frozen in the standings. Play again counts them as any active player, and the next game starts with everyone in play.

---

## Shared: 3. Architecture

### High-level

- **One Rails process.** Serves HTML, JSON, WebSockets, and background jobs from a single container.
- **SQLite** for primary, cable (Solid Cable), queue (Solid Queue), and cache (Solid Cache) databases. All four files live on the mounted persistent disk.
- **Turbo Streams** drive realtime UI. The server renders ERB partials and broadcasts diffs over Action Cable. Minimal custom JS.
- **Stimulus** for client-only interactions: the 3-card selection on the player screen, button countdown timers, the QR widget.

### Why this works in one container

Solid Cable removes the Redis dependency. SQLite removes the managed Postgres dependency. The whole app is one process, one disk, one deploy.

### Process model

- `web` (Puma): handles HTTP and Action Cable.
- `worker`: Solid Queue worker for cleanup jobs. On free tier, run in-process via the `SOLID_QUEUE_IN_PUMA=true` setting (Rails 8 supports this) so we don't pay for a second service.

---

## Shared: 4. Data Model

All models are top-level (no namespacing). Use Rails 8 defaults: `id` as primary key, `created_at`/`updated_at` on every table.

### `Game`

The room.

| Field | Type | Notes |
| --- | --- | --- |
| `code` | string(6) | Uppercase letters/digits, unique, indexed. URL identifier. |
| `status` | enum | `waiting`, `playing`, `ended` |
| `deck` | json | Array of remaining card ids `0..80`, in draw order |
| `board` | json | Array of card ids currently face-up (length 12, 15, or 18), in the order every screen lays them out: a No Set deal appends, a found Set's deal puts each new card in a removed card's place (§2 Round flow) |
| `discard` | json | Array of card ids already collected |
| `host_player_id` | bigint | nullable; the player who joined from the host browser, set at join, the newest one when that browser joins again (it holds one player cookie). The host is the browser that created the room, marked by its `host_game` cookie (§8 Landing), not a player: this column only tells which player screen shows the add-bot control and each bot's level and remove controls (AI opponent), and every host action still checks the cookie |
| `claim_player_id` | bigint | nullable; the player currently holding the claim lock |
| `claim_started_at` | datetime | nullable; for the 15s claim window |
| `no_set_started_at` | datetime | nullable; for 15s No-Set countdown |
| `no_set_caller_id` | bigint | nullable; the player who called No Set |
| `no_set_voters` | json | Array of player ids who joined the call (default `[]`) |
| `no_set_refuser_id` | bigint | nullable; the player who refused the No Set call on this board |
| `no_set_refused_at` | datetime | nullable; when they refused. No Set is blocked for `NO_SET_TIMEOUT` from it, and no second refusal is accepted while it is set. Both cleared when the board changes (a Set removed or cards dealt) |
| `mode` | enum | `standard`, `quick` (first to `QUICK_WIN_SCORE` points) |
| `hide_scores` | boolean | default `false`, not null; the room's Hide scores option, chosen when it is created and fixed for its life (Hide scores). Play again keeps it, as it keeps `mode` |
| `deck_levels` | boolean | default `false`, not null; the room's Deck levels option, chosen when it is created and fixed for its life, independent of `mode` and `hide_scores` (Deck levels). Play again keeps it |
| `win_by_two` | boolean | default `false`, not null; the room's Win by 2 option, chosen when it is created and fixed for its life, true only in a `quick` room (Win by 2). Play again keeps it |
| `start_voters` | json | Player ids who tapped "I'm ready" while waiting, or "Play again" once ended (default `[]`) |
| `end_game_voters` | json | unused since ticket 108, which retired the End game vote (§2 Round flow, Game end); kept rather than dropped, so no migration loses data. Nothing reads or writes it (default `[]`) |
| `flash_claim_id` | bigint | nullable; the just-resolved claim the screens announce for `Game::RESULT_TIME` (5s), or `Game::FOUND_SET_TIME` (3s) for a correct claim, its result bordering its picks on the board (§11, The result on the board). While it names a correct claim the found Set shows: its cards stay on `board` until `ClearClaimFlashJob` deals (§2 Round flow, §12). 3s until ticket 185. No migration: the column is as it was |
| `last_dealt` | json | Card ids dealt by the last replace, outlined on the big screen and every player screen for 3s from the deal (default `[]`) |
| `last_dealt_at` | datetime | nullable; when the last replace dealt, written by both deals (a found Set's and a No Set's) with `last_dealt`, never cleared: the arrival outline runs from it, so a redraw keeps its place (§10 Visual system, Animations keep their clock). Nil for a room from before it, whose outline starts at each render as before. Added by ticket 191, an additive migration |
| `last_activity_at` | datetime | unused; idle cleanup uses `updated_at` |
| `ended_at` | datetime | nullable |
| `started_at` | datetime | nullable; when the current game began: set by every change of status to `playing` (`start!`, the ready vote, `restart!`). Claims of the current game are those started at or after it, so a restarted room's stats count only its own game (Accounts, Stats). Nil for a room from before it, which then writes no results |

**Validations**: `code` present, unique, matches `/\A[A-Z2-9]{6}\z/` (no `0/O/1/I` to avoid confusion).

**Methods**: every public one, in five groups.

- **Questions**: `claim_active?`, `no_set_active?`, `no_set_blocked?` (refused less than `NO_SET_TIMEOUT` ago), `can_refuse_no_set?(player)` (a call is active, `no_set_refused_at` is nil, the player is active and in play, not the caller and has not agreed), `current_claim` (the claim running now, nil when none, §6 Key invariants), `found_set_showing?` (`flash_claim` is correct: its cards are still on the board, waiting for the deal, §2 Round flow), `just_dealt?(card_id)` (the card is in `last_dealt`), `forfeit_notice` (while the room is playing, the player with the latest `forfeited_at` less than `RESULT_TIME` ago, whose forfeit the screens announce, nil otherwise, Forfeit, The notice), `scores_visible?` (`hide_scores` is false or the status is `ended`: the one test every view that shows points uses, Hide scores), `deck_level` (`beginning`, `middle` or `end` from `deck.size`, by `Game::DECK_MIDDLE_MIN` and `Game::DECK_BEGINNING_MIN`, Deck levels), `deck_count_visible?` (`deck_levels` is false: the one test every view that shows the number of cards left uses), `quick_win?(player)` (the room is `quick`, the player has `QUICK_WIN_SCORE` points or more and, with `win_by_two`, at least `WIN_BY_MARGIN` more than every other player in the room: the one place the First to 5 win lives, read by the found Set's deal, Win by 2; the telemetry `end_reason` never reads it, since final scores do not say what ended the room, §17 Custom events), `board_cards` (`Card`s for the `board` ids).
- **The waiting room**: `free_colors` (the presets no player holds, in preset order, from a fresh query), `full?` (none free), `ready?(player)` (a bot, or a player in `start_voters`), `ready_count`, `ready_waiting_count` (the people still to vote, never a bot), `startable?` (2 or more players, bots included, at least one a person), `play_again_waiting_count` (the active players not yet in `start_voters`).
- **The standings**: `standings` (every player by score, then join order), `scoreboard_players` (the list both scoreboards and the telemetry reporter flag read: `standings` while `scores_visible?`, join order while scores are hidden, Hide scores), `winner` (nil on a tie for first place), `rank_of(player)` (competition ranking: tied players share a rank).
- **Actions**, in two groups. The first takes the lock (§6) itself and returns nil when it ignores the call: `start!` (from `waiting` only), `restart!` (from `ended` only), `vote_start!(player)` and `vote_play_again!(player)` (a repeat vote from a player already counted changes nothing and returns the room, not nil), `add_bot!(level)`, `change_bot_level!(id, level)`, `remove_bot!(id)` (AI opponent), `try_claim!(player, arrived_at:)` (refused unless the room is `playing`, no found Set shows and the player is in play and not `locked?`; a lost race is logged, §6), `call_no_set!(player)` (refused too while a found Set shows, and, as `join_no_set!` and `refuse_no_set!`, from a player who has forfeited), `refuse_no_set!(player)` and `join_no_set!(player)` (a repeat join changes nothing and returns the room, not nil), `forfeit!(player)` (refused unless the room is `playing` and the player is a person in play; it may end the room, Forfeit). The second takes no lock and ignores nothing, so its return value means nothing: `release_claim!` (clears `claim_player_id` and `claim_started_at`; no app code calls it, the specs do to end a claim), `cancel_no_set!` (clears the call: `no_set_caller_id`, `no_set_started_at` and `no_set_voters`) and `resolve_no_set!` (deals up to 3 cards, to at most 18 on the board, clears the call and the refusal, and ends the room when the deck is empty). `cancel_no_set!` and `resolve_no_set!` run only inside the lock of their caller: `try_claim!`, `join_no_set!` and `ExpireNoSetJob`.
- **Broadcasts** (§7): `broadcast_game_state` (every room hook and each player's status after any update), `broadcast_lobby_state` (the board, room tile and scoreboard, and each player's status, sent when a player joins), `broadcast_picks` (redraws the big screen's `#board` and every other player's `#controller_status` when the current claim's picks change, §11 Everyone else sees the picks, live).

### `Player`

A participant in a Game.

| Field | Type | Notes |
| --- | --- | --- |
| `game_id` | bigint | indexed |
| `user_id` | bigint | **nullable**; the `User` behind this player when they were logged in at join, or claimed it at login (Accounts, Claim profile). Nil for a guest and a bot, and set to nil when its User deletes the account. Unique per game where set: an index on `players (game_id, user_id)` for non-null `user_id`, so one account is one player in a room |
| `session_token` | string | Random hex, stored in player's cookie. Unique per game. |
| `name` | string | 1–20 chars, displayed |
| `color` | string | Hex code, chosen at join: one of the 8 presets (`Player::PRESET_COLORS`), so a room holds at most 8 players. |
| `score` | integer | default 0 |
| `locked_until` | datetime | nullable; the timestamp until which the player cannot call SET (the lockout, `Game::SHORT_LOCKOUT` or `Game::CLAIM_TIMEOUT`, §2 Round flow) |
| `last_seen_at` | datetime | updated on every player screen request via `Player#seen!`, which skips callbacks so it never broadcasts |
| `left_at` | datetime | nullable; for graceful disconnect |
| `forfeited_at` | datetime | nullable; when the player forfeited the current game (Forfeit). Set only while the room is `playing`, never on a bot; every player's is cleared by `restart!`, so a forfeit lasts one game. Added by ticket 241, an additive migration |
| `bot_level` | enum | nullable; `easy`, `medium`, `hard` for a bot (AI opponent), nil for a person |
| `bot_timer` | integer | default 0, not null; a bot's draw count, raised by each new timer draw (AI opponent, How a bot plays), so `BotMoveJob` acts only for the draw it carries when that is still the latest. Written without callbacks, as `Player#seen!` writes, since a draw shows nothing and broadcasts nothing (§7). Always 0 for a person |

A bot keeps a random `session_token` like every player, held by no browser, so no request can act as it: a nil token would match a request that carries no player cookie.

**Validations**: `name` present, length 1..20. `color` matches a hex pattern, and on create is one of `Player::PRESET_COLORS`: checked on create only, so a row from before the rule (any hex was accepted until ticket 54) still saves its score and lockout. `(game_id, name)` unique-case-insensitive (no two players in the same game can share a name), in the database too: a unique index on `players (game_id, lower(name))`, the same `LOWER` the model's check compares with, so two joins at the same moment cannot both take one name. `(game_id, color)` unique (no two players in the same game can share a color), in the database too: a unique index on `players (game_id, color)`, so two joins at the same moment cannot both take one color.

**The 8-player cap.** Eight presets, each unique in a room, cap a room at 8 players, people and bots alike (AI opponent). It is enforced on the server, never only by the join page's form: until ticket 54 the server took any hex color, so a script could add hundreds of players to one room, and every game update renders each player's screen for every player (§7), which stalls every room in the one process. A join that loses the race for a color at the index comes back as a taken color does (§8, Join page), and one that loses the race for a name, as a taken name does. A bot add that loses either race is ignored, still `204`, as an add with no color free (§5).

**Methods**: every public one. `active?` (last_seen within 30s; a bot is never seen, so never active), `seen!` (writes `last_seen_at` without callbacks), `locked?`, `lockout_claim` (the wrong or expired claim behind the current lockout, memoized per instance for the current `locked_until`, nil included; `reload` forgets it), `lockout_reason` (that claim's result, `wrong` or `expired`), `lockout_seconds` (the current lockout's length, from that claim: `Game::SHORT_LOCKOUT` when it was `penalized`, `Game::CLAIM_TIMEOUT` otherwise), `forfeited?` (`forfeited_at` is set), `in_play?` (not forfeited: a bot is always in play until the room ends, Forfeit), `shows_bot_controls?` (true for the player `Game#host_player_id` names, whose player screen shows the add-bot control, the level controls and the remove controls, AI opponent; it grants nothing, and is not `ApplicationController#host?(game)`, the `host_game` cookie check every host action makes), `bot?`, `enqueue_bot_move(number)` (the job half of a bot's draw, AI opponent, How a bot plays), `broadcast_controller_status(game:, flash_claim:)` (redraws the player's `#controller_status`; nothing for a bot, §7), the scope `Player.bots` (the players with a `bot_level`), and the class methods `Player.claim_for(user, session_token)` (the login claim, Accounts, Claim profile: the guest Player that token names becomes the User's unless the User already has a Player in its room, the User's existence checked and the claim and an ended room's result written in one transaction, so a deletion committing first leaves it unclaimed; nothing on a race with the User's own join there), `Player.bot_name(level, taken_names)` (the lowest free "Easy bot", "Easy bot 2", ..., matched case-insensitively against every name in the room) and `Player.raise_bot_timers` (the raise half of a bot's draw, AI opponent, How a bot plays: on the relation it is called on, bots only, raises each `bot_timer` by one without callbacks and returns each bot with its new number, for `enqueue_bot_move`; `Game`'s draw triggers and `BotMoveJob`'s own redraw both call it).

### `Claim`

Audit record of every claim attempt. Useful for stats, debugging, and replay.

| Field | Type | Notes |
| --- | --- | --- |
| `game_id` | bigint | indexed |
| `player_id` | bigint | indexed |
| `card_ids` | json | The current picks, 0 to 3 ints, replaced on every tap while pending (§11), and shown to the room as they change; the picks judged, at submit or at expiry, once resolved |
| `result` | enum | `pending`, `correct`, `wrong`, `expired` |
| `penalized` | boolean | set when a claim resolves `wrong` or `expired`: whether the player had a point to lose (score above 0 before the −1). The big screen's announcement and the player's locked-out panel show "−1" only when it is set, and it picks the lockout's length (§2 Round flow) |
| `started_at` | datetime | from server clock |
| `resolved_at` | datetime | nullable |

**Validations**: `card_ids`, when present, is an array of distinct integers in `0..80`: at most 3 while `pending` or `expired`, exactly 3 once `correct` or `wrong`.

### Card (PORO, no DB)

```ruby
class Card
  ATTRS = %i[number color shape shading].freeze

  attr_reader :id

  def initialize(id) = @id = id

  def number  = id / 27
  def color   = (id / 9) % 3
  def shape   = (id / 3) % 3
  def shading = id % 3

  def self.deck = (0..80).map { |i| new(i) }

  def self.valid_set?(a, b, c)
    ATTRS.all? do |attr|
      vs = [a.public_send(attr), b.public_send(attr), c.public_send(attr)]
      vs.uniq.size == 1 || vs.uniq.size == 3
    end
  end

  # Every Set among the cards, each a trio in the order `combination(3)` walks them,
  # lazily, so `any?` stops at the first. The one Set scan: `any_set_on?` and a bot's
  # move (`BotMoveJob`, which samples one) both read it.
  def self.sets_among(cards)
    cards.combination(3).lazy.select { |trio| valid_set?(*trio) }
  end

  def self.any_set_on?(cards) = sets_among(cards).any?
end
```

The board and deck columns store integer ids; instantiate `Card` objects in the views as needed.

### Account tables

The tables behind Accounts (Accounts below says what each does). None is touched by the game logic, and none is deleted with a room. Deleting an account deletes its `users`, `sessions`, `game_results` and `login_codes` rows and sets its Players' `user_id` to nil (Accounts, Deleting an account).

| Table | Fields | Notes |
| --- | --- | --- |
| `users` | `email_address` (string, not null, unique, stored trimmed and lowercased), `last_player_name` (string, nullable), `preferred_colors` (json, default `[]`, not null) | An account. `last_player_name` is the account's name: set on the name and colors page and written at each join, to prefill the join page; nil until either happens. `preferred_colors` holds 0 to 3 of `Player::PRESET_COLORS`, each at most once, in the player's order, set only on that page, to pick the join page's color (Accounts, Name and colors). `last_game_options` (json, default `{}`, not null) holds the options of the last room the User started, `{"mode", "hide_scores", "deck_levels", "win_by_two", "bot_level"}`, written by `POST /games` and read by the landing (Accounts, Last game options) |
| `sessions` | `user_id` (indexed), `ip_address`, `user_agent` | One per login, from Rails 8's authentication generator. Its `updated_at` marks its last use |
| `login_codes` | `email_address`, `code_digest`, `link_token_digest` (unique), `return_to`, `tries` (default 0), `expires_at`, `used_at` (nullable), `replaced_at` (nullable) | A code and its login link, sent together. Only digests are stored |
| `login_failures` | `key_digest` (unique), `failed_count` (default 0), `last_failed_at` | The guess limit across codes (jt-playbook `AUTH.md`): read under a row lock, never the cache |
| `login_requests` | `key_digest`, `kind` (`code_sent` or `code_try`), `created_at`; indexed on `(key_digest, kind, created_at)` | One row per code sent and per code tried, keyed by a digest of the email, of the email and a known browser's id, or of the IP address: the 10-minute counts of Codes and limits, kept in the database as dishapp keeps them, never the cache, so a count cannot fail open |
| `game_results` | `user_id` (indexed), `mode`, `hide_scores`, `deck_levels`, `win_by_two` (boolean, default `false`, not null; added with Win by 2, so older rows read false), `player_count`, `bot_count`, `sets_found`, `won` (boolean), `tied` (boolean), `fastest_claim_ms` (integer, nullable), `finished_at` | One logged-in player's result in one finished game, written when the room ends (Accounts, Stats). It holds nothing about the other players. `GameResult.write_for(game, players)` writes them, by default for the room's Players with a `user_id`, from the room's end and from the login claim of an ended room's Player (Accounts, Claim profile): nothing for a room not ended or with no `started_at`, and rows only for Players whose User still exists, checked inside the caller's write transaction, so a room always ends (Accounts, Deleting an account). `GameResult.summary(rows)` gives the stats page's four numbers over a User's rows |

---

## Shared: 5. Routes

```ruby
Rails.application.routes.draw do
  root "lobbies#new"
  get "join" => "lobbies#join", :as => :join_by_code
  get "how-to-play" => "lobbies#how_to_play", :as => :how_to_play

  resources :games, only: [:create, :show], param: :code do
    member do
      post :start
      post :restart
      post :ready
      post :forfeit
    end
    resources :players, only: [:new, :create] do
      collection do
        get :join
        post :continue
      end
    end
    resources :bots, only: [:create, :update, :destroy]
    resource :controller, only: [:show], controller: "controllers"
    resources :claims, only: [:create, :update] do
      member { post :submit }
    end
    resource :no_set, only: [:create, :update, :destroy] do
      post :refuse
    end
  end

  get "tv" => "tvs#new", :as => :tv
  get "tv/:code" => "tvs#show", :as => :tv_room
  get "tv/:code/state" => "tvs#state", :as => :tv_state

  get "clock" => "clocks#show"
  post "display_preferences" => "display_preferences#create"

  get "login" => "logins#new"
  post "login" => "logins#create"
  get "login/code" => "login_codes#new", :as => :login_code
  post "login/code" => "login_codes#create"
  get "login/link/:token" => "login_links#show", :as => :login_link
  post "login/link/:token" => "login_links#create"
  post "logout" => "logins#destroy"
  get "stats" => "stats#show"
  get "account/edit" => "accounts#edit", :as => :edit_account
  patch "account" => "accounts#update"
  get "account/delete" => "accounts#delete", :as => :delete_account
  delete "account" => "accounts#destroy"

  mount ActionCable.server => "/cable"
  get "up" => "rails/health#show", :as => :rails_health_check
end
```

URL surface. Every action a player screen or the big screen sends (a POST, or the PATCHes of a pick and of a bot's level and the DELETEs of No Set and of a bot) answers `204 No Content`, one the server ignores included; the broadcast updates the screens (§7). The other answers only a stale page or a script meets, never a person's taps on a current screen:

- `403`: a pick or a submit from a player who does not hold the claim; Start game, Play again, adding, changing the level of or removing a bot from a browser without the room's `host_game` cookie; a ready vote from a browser that is no player of the room
- `404`: a room code or a claim that does not exist (a room the idle cleanup deleted, §12), and SET!, a pick, Submit, No Set and Forfeit from a browser that is no player of the room
- `429`: a request over its limit, which changes nothing (Rate limits, below)
- `406`: any request, a page load included, from a browser older than `allow_browser versions: :modern` accepts (`ApplicationController`), which gets the static unsupported-browser page (§10, Themes) and changes nothing: such a browser never shows a screen to tap. Two exceptions (TV screen): `/tv`, `/tv/:code`, `/tv/:code/state` and `/clock` answer every browser, and an old smart TV browser's page loads are redirected to the TV screen, which has nothing to tap but its code form
- `422`: a POST, PATCH or DELETE, a form's included, whose CSRF token is missing or no longer matches the session (Rails' forgery protection, on by default), which changes nothing: a page left open after the browser dropped its session cookie, or a script

The landing's and join page's forms (`POST /games`, `POST /games/:code/players`, `POST /games/:code/players/continue`) and the login forms (Accounts) are pages, not screen actions: they redirect or render the page back with its error, as their rows and Rate limits say.

**Rate limits.** Each counts requests in a fixed one-minute window, in the app's cache store (Solid Cache in production), and a request over its limit answers `429 Too Many Requests` and changes nothing: no claim taken, no pick stored, nothing judged, no vote counted, no broadcast.

- **Room creation** (`POST /games`): 10 a minute per IP, the landing back with "Too many new games. Try again in a minute."
- **Joining** (`POST /games/:code/players` and `POST /games/:code/players/continue`, one count, and the join page's GET when it joins straight in, Accounts, Joining straight in): 20 a minute per IP, the join page back with "Too many join attempts. Try again in a minute."
- **Login** (`POST /login`, `POST /login/code`, `POST /login/link/:token`): the per-email, known-browser and per-IP limits of jt-playbook `AUTH.md`, in 10-minute windows, not this minute's, counted in the database (`login_requests` and `login_failures`, §4), not the cache store (Accounts, Codes and limits). Over a limit, the page comes back with its wait, not a `429`
- **A player's in-game actions** (ticket 60; the paths below are under `/games/:code`), each counted per player, by the `player_token` cookie, never by IP: the players at one table share one Wi-Fi address, so a count by IP would refuse a whole table for one fast player. A request with no player cookie, refused anyway (`403` or `404`), is counted by IP.
  - **Claims**: SET!, card picks and Submit (`POST /claims`, `PATCH /claims/:id`, `POST /claims/:id/submit`), one count across the three, **180 a minute**. Picks are sent one at a time (§11), so even a player tapping 8 times a second through a whole 15-second claim sends 120; normal play is about 5 a claim. A player picking fast is therefore never refused mid-claim, where a refused pick would leave the server judging older picks at expiry
  - **Ready** (`POST /ready`, I'm ready and Play again): 30 a minute
  - **No Set** (`POST`, `DELETE /no_set` and `POST /no_set/refuse`, calling, agreeing, withdrawing and There's a Set), one count: 30 a minute
  - **Forfeit** (`POST /forfeit`, Forfeit): 30 a minute, a count of its own. A player forfeits once a game, so only a script nears it
- **The host's room actions**: Start game and Play again on the big screen (`POST /start`, `POST /restart`), one count, 30 a minute, by the room the `host_game` cookie names; a request without the cookie, refused with `403` anyway, is counted by IP, so a stranger's requests never use up the host's.
- **Display preferences** (`POST /display_preferences`, the settings menu's request, §8): 120 a minute per IP, a count of its own. A browser has no player cookie on the landing or How to play, so it is counted by IP. A pick is one request at a time, so only a script nears the limit; the 120 leaves room for the players at one table sharing a Wi-Fi address. A refused request leaves the cookies as the page wrote them (§8, Settings menu).
- **The host's bot controls** (ticket 62): adding, changing the level of and removing a bot in the waiting room (`POST /bots`, `PATCH /bots/:id`, `DELETE /bots/:id`), one count across the three, 30 a minute, keyed as Start game and Play again are, by the room the `host_game` cookie names and by IP without it, but a count of its own: a host who has added and removed bots still has every Start game. A refused add adds no bot, a refused level change leaves the bot's level and a refused removal leaves the bot in the room. A bot added from the landing (AI opponent, Adding a bot from the landing) counts toward room creation's limit alone, never this one.
- **The TV screen's polling** (`GET /tv/:code/state`): 300 a minute per IP, a count of its own, answering `429` with no body. One TV asks at most 60 times a minute and shares its IP with the table, so the limit leaves room for several TVs at one address. The screen counts a `429` as a failed request and carries on (TV screen, How it updates).

A refused in-game action shows nothing on the screen: the `429` has no body, so the screen stays as it was until the next broadcast, and the next tap in the following minute is answered as usual. The limits sit far above a person's pace, so only a script meets them. Why: with the 8-player cap (§4) each update's cost is bounded, but one client could still send updates as fast as the network allows, each taking the game lock and rendering every player's screen (§7), and so slow every room in the one process.

| Method | Path | Purpose |
| --- | --- | --- |
| GET | `/` | Landing: start a game, standard or first to 5 (with or without Win by 2), with or without Hide scores, with the deck as a count or as levels, with no bot or one at a level, or join by code |
| GET | `/join?code=` | Find the room by code, redirect to its join page or back with "Room not found" |
| GET | `/how-to-play?game=` | The rules page, linked from the landing and the player screen. With `?game=` holding a room code (`Game::CODE_FORMAT`), **← Back** and the closing **Back to the game** go to that room's player screen `/games/:code/controller`; with anything else, or no code, Back goes to `/` and the closing section offers **Start a game** and **Join with a room code** instead. Only a code is ever accepted, never a path or URL, so Back cannot leave the site |
| POST | `/games` | Create room (`mode=quick` for first to 5, `win_by_two=1` for Win by 2, taken only with `mode=quick`: any other value or none, or a Standard room, is off, Win by 2; `hide_scores=1` for Hide scores: any other value or none is off, Hide scores; `deck_levels=1` for Deck levels, the same: any other value or none is off, Deck levels; `bot_level=easy`, `medium` or `hard` adds one bot at that level to the new room, any other value or none adds none, AI opponent, Adding a bot from the landing), give this browser the `host_game` cookie, save the room's three options and its bot choice as a logged-in User's last game options (Accounts, Last game options), redirect to the creator's join page `/games/:code/players/join` |
| GET | `/games/:code` | Big screen, optional: any room can open it at any time |
| GET | `/games/:code/players/join` | Join page, after starting a game, the QR scan or a code: name + color form. For a logged-in User with a saved name and at least one preferred color and no Player in the room, the request joins at once, as `POST /games/:code/players` would, and redirects to the player screen; a refused join renders the page with its error (Accounts, Joining straight in) |
| POST | `/games/:code/players` | Create player, set cookie, redirect to the player screen. Refused, the join page back with the color error, unless the color is one of the 8 presets still free in the room (§4, The 8-player cap); a room with none free is full |
| POST | `/games/:code/players/continue` | A logged-in browser whose User already has a Player in the room takes that Player: sets this browser's `player_token` to it and redirects to the player screen, in any status (Accounts, Claim profile). Anyone else gets the join page back |
| GET | `/games/:code/controller` | Player screen |
| POST | `/games/:code/ready` | A player votes to start; the game starts when every player (2+, at least one a person) has voted, a bot counting as voted (AI opponent). Once ended, a player votes to play again; the room restarts when every active player has voted |
| POST | `/games/:code/forfeit` | The player stops playing this game, their score frozen, and the room ends at once when fewer than two players, or no person, are left in play (Forfeit). Ignored, still `204`, unless the room is playing and the player is in play: a second tap, a stale page or a tap during waiting or game over changes nothing |
| POST | `/games/:code/bots` | The host (the browser holding `host_game`, `403` otherwise) adds a bot at `level` `easy`, `medium` or `hard` (AI opponent). Ignored, still `204`, unless the room is waiting, the level is one of the three and a color is free |
| PATCH | `/games/:code/bots/:id` | The host (`host_game`, `403` otherwise) changes that bot's level to `level`, `easy`, `medium` or `hard` (AI opponent, Changing a bot's level). Ignored, still `204`, unless the room is waiting, `:id` is a bot of this room and `level` is one of the three and not the bot's own: a person's level is never set, and a second tap from a stale page, sending the level the bot already has, changes nothing |
| DELETE | `/games/:code/bots/:id` | The host (`host_game`, `403` otherwise) removes that bot from the room (AI opponent, Removing a bot). Ignored, still `204`, unless the room is waiting and `:id` is a bot of this room: a person is never removed, and a second tap on a bot already gone changes nothing |
| POST | `/games/:code/start` | The host (the browser holding `host_game`, `403` otherwise) starts the game from the big screen. Ignored, still `204`, unless the room is waiting and holds 2 or more players, at least one a person (AI opponent): a tap that lands once play has begun (the last ready vote started it a moment before, a double tap, a stale button) changes nothing |
| POST | `/games/:code/restart` | Play again from the big screen (host, `host_game`, `403` otherwise): reset deck, clear scores and votes, status `playing`, at once. Ignored, still `204`, unless the room has ended: a tap that lands while the room is waiting or playing changes nothing |
| POST | `/games/:code/claims` | Try to take the claim lock; a lost race changes nothing, and one lost to a running claim is logged (§6 Lost races are logged) |
| PATCH | `/games/:code/claims/:id` | Replace the picks (`card_ids`, 0 to 3 board cards) of a held claim; nothing is judged until Submit or the time runs out (§11). A change of the picks shows on every other screen at once (§11, Everyone else sees the picks, live). Ignored, still `204`, unless it is the room's current claim (§6). `403` from a player who does not hold the claim |
| POST | `/games/:code/claims/:id/submit` | Submit the claim: `card_ids` carries the whole selection, exactly 3 board cards, and the server judges them at once under the game lock, correct or wrong (§2 Round flow). Ignored, still `204`, when the claim is no longer the room's current one (§6) or the selection is not 3 distinct board cards; `403` from a player who does not hold the claim, as the PATCH |
| POST | `/games/:code/no_set` | Initiate No-Set countdown OR join existing call |
| DELETE | `/games/:code/no_set` | Withdraw your vote (rare; no UI button v1) |
| POST | `/games/:code/no_set/refuse` | Refuse the running call: cancel it and block No Set for `NO_SET_TIMEOUT` (§2). Once per board. Ignored from the caller, from a player who agreed and once this board's refusal is used (`can_refuse_no_set?`, §4) |
| POST | `/display_preferences` | The settings menu's request after a pick (§8, Settings menu). JSON `{"theme": "device" \| "light" \| "dark", "card_colors": "classic" \| "colorblind"}`, the picks the page shows. Answers `204` with a `Set-Cookie` for each of the two cookies the request names an accepted value for: `theme` and `card_colors` as §10 gives them, a year long, deleted for `device` and `classic`. A key that is missing or holds any other value leaves that cookie as it is. Nothing is stored on the server. Every browser may send it, with no room or player needed: the cookies hold no identity (§17, Privacy). `422` for a missing or stale CSRF token, `429` over its limit (Rate limits above) |
| GET | `/login` | The email step (Accounts, Screens). `?return_to=` a path on the app; a logged-in browser goes straight there |
| POST | `/login` | Send a login code and link to the email, then the code step; the email step back with its error or wait |
| GET | `/login/code` | The code step for the email in progress; the email step when there is none |
| POST | `/login/code` | Check the code: log in and go to the return address, or the name and colors page first for a User with no name yet (Accounts, Name and colors); the code step back with its message |
| GET | `/login/link/:token` | The login link page, a **Log in** button. Signs nobody in |
| POST | `/login/link/:token` | Log in with the link, then the return address, or the name and colors page first as `POST /login/code`; the link page back with its message when the link no longer works |
| POST | `/logout` | End this browser's session, then `/` |
| GET | `/stats` | The logged-in User's stats; `/login?return_to=/stats` for anyone else |
| GET | `/account/edit` | The name and colors page (Accounts, Name and colors). `?return_to=` a path on the app, as `/login` takes it, else `/stats`; `/login?return_to=/account/edit` for anyone not logged in |
| PATCH | `/account` | Save the logged-in User's name and preferred colors, then the return address; the page back with its error. `/login`, changing nothing, for anyone not logged in |
| GET | `/account/delete` | The delete account confirm page (Accounts, Deleting an account); `/login?return_to=/account/delete` for anyone not logged in |
| DELETE | `/account` | Delete the logged-in User, its sessions, stats and login codes, then `/`; `/login`, changing nothing, for anyone not logged in |
| GET | `/tv?code=&card_colors=` | The TV screen's code form, in any browser. With a code, writes the `card_colors` cookie and redirects to `/tv/:code`, or shows the form again with "Room not found" (TV screen, Getting there) |
| GET | `/tv/:code` | The TV screen: the room, display only, in any browser. An unknown code redirects to `/tv` with "Room not found" |
| GET | `/tv/:code/state` | The HTML fragment the TV screen polls, the same body while nothing changes. `404` for an unknown code, `429` over its limit (Rate limits above) |
| GET | `/clock` | The server's current time, JSON `{"now": <milliseconds since the epoch>}`, uncached, in any browser. Screens measure their clock offset against it (§6 Server-side timers) |

---

## Shared: 6. Round State Machine

A round is the period between deals. Transitions are owned by the `Game` model and **always run inside a transaction with `game.lock!`** to serialize concurrent claim attempts.

```
                     ┌──────────────────────────────────────┐
                     │                                      │
   ┌─── (idle) ──────┼─── claim_lock_acquired ──→ claim_locked
   │                 │                              │ pick / unpick (0..3 cards, stored)
   │                 │                              │
   │                 │                              │ submit (3 picks) or 15s timeout: judge the picks
   │                 │                              ↓
   │                 │                          ┌────┐
   │                 │                          │ ✓  │ 3 picks, a Set → score+1, found Set shows 3s (frozen), deal
   │                 │                          │ ✗  │ 3 picks, no Set → score-1, lockout
   │                 │                          │ ⏰ │ timeout, fewer than 3 → score-1, lockout
   │                 │                          └────┘
   │                 │                              │
   │                 │                              ↓ (back to idle)
   │                 │
   ├─── no_set_called ──→ no_set_pending
   │                              │
   │                              ├─ refused (once per board) → cancel,
   │                              │     No Set blocked 15s (back to idle)
   │                              │
   │                              │ all_active_voted | 15s elapsed
   │                              ↓
   │                       deal 3 more (cap 18)
   │                              │
   │                              ↓ (back to idle)
   │
   ├─── a deal empties the deck ──→ ended
   │
   └─── a forfeit leaves < 2 in play, or no person ──→ ended
```

### Key invariants

- At most one of `claim_player_id` and `no_set_caller_id` is non-null at any time.
- A claim cannot be acquired while `no_set_started_at` is active. (Calling SET cancels the No-Set countdown atomically.)
- A No-Set call cannot be initiated while a claim is active, nor while the refusal block runs (`no_set_refused_at` less than `NO_SET_TIMEOUT` ago).
- While a found Set shows (`Game#found_set_showing?`, §2 Round flow), neither a claim nor a No-Set call is accepted, checked inside the lock: a SET! then is refused for that reason, not as a lost race, so it logs no `near_tie`. The deal that ends the showing is the one place its cards leave the board.
- A refusal is accepted only while a call is active and `no_set_refused_at` is nil; `no_set_refuser_id` and `no_set_refused_at` are cleared whenever the board changes.
- Lockout (`Player#locked_until`) is checked **inside** the claim acquisition transaction.
- The room's own transitions check their status **inside** the lock too: starting acts only from `waiting` and restarting only from `ended` (§17 names them `waiting` to `playing` and `ended` to `playing`), whether the host's button or the ready vote calls them, so a late or repeated Start game or Play again never deals a new board mid-game nor clears the scores (§5).
- The room ends from `playing` only in the transaction of the deal that empties the deck (or of the deal that ends the showing of the Set that wins a First to 5 game, `Game#quick_win?`, Win by 2), so it never ends with a claim pending (§2 Round flow), or in the transaction of a forfeit that leaves fewer than two players in play, or no person (Forfeit). That forfeit clears what is running in the same update: the claim lock (the claim stays `pending` and is never judged, as a claim left by an earlier game), the No Set call and the refusal, and `flash_claim_id` (a found Set's point stands, its deal never comes), so no job acts on the ended room.
- A forfeit that does not end the room drops the forfeiter's own running claim the same way, unjudged, no point lost, and the board unfreezes; any other claim, call or found Set runs on.
- A claim is acted on (a pick, a submit, its expiry, a bot's submit) only while it is the room's current claim: the room is playing, the claim is pending, `claim_player_id` is its player and it is the room's newest `Claim`, checked inside the lock. `try_claim!` creates a claim only when none runs, so the newest is the running one. A claim left pending by an earlier game is never judged: it scores nothing, costs nothing, never changes the status and never touches the new board. The claiming player's screen reads its claim the same way, so it never picks up a leftover one.

**Lost races are logged.** A SET! call that arrives while another claim runs loses the race and changes nothing (§5), but the server logs how late it was: one `info` line, `near_tie game=<code> winner=<player id> loser=<player id> late_ms=<n>`, where `late_ms` is the losing call's arrival minus the running claim's `claim_started_at`, in whole ms. Arrival is stamped as soon as the request reaches the app, before the game and player are looked up and before the lock is taken, so a wait for the lock does not inflate the gap; a negative value means the call reached the app before the winner's claim was stamped and the lock order decided. Only a call that lost on the running claim alone is logged: a call from a locked-out player, or outside play, is refused for its own reason and logs nothing. The line carries ids, never names. Why: the server already judges claims in arrival order, so the unfairness, if any, comes before it (network differences between phones, `click` firing on finger release, an occasional cold connection), and the arrival gap is the signal for whether the order could have flipped. §14 Claim fairness says what the lines are for.

### Server-side timers

Use Solid Queue jobs scheduled with `set(wait: ...)` to enforce timeouts: `ExpireClaimJob` after `Game::CLAIM_TIMEOUT`, `ExpireNoSetJob` after `Game::NO_SET_TIMEOUT`, `UnlockBroadcastJob` after the lockout's own length (`Game::SHORT_LOCKOUT` or `Game::CLAIM_TIMEOUT`, §2 Round flow), `UnblockNoSetJob` after a refusal's block (`Game::NO_SET_TIMEOUT`, broadcasting so No Set comes back on every screen), `ClearClaimFlashJob` after `Game::FOUND_SET_TIME` for a correct claim (3s, dealing for the found Set, §12) or `Game::RESULT_TIME` for a wrong or expired one (5s), `ClearForfeitNoticeJob` `Game::RESULT_TIME` after a forfeit that leaves the room playing (Forfeit, The notice) and `ClearLastDealtJob` 3s after a deal. The job re-checks state inside a transaction (claim could have been resolved already) and only acts if still applicable. Do not rely on client-side timers for correctness: they are display-only.

**Countdowns follow the server's clock.** Every ring and seconds display counts from a `started_at` the server stamped, so a device whose clock is n seconds off would show every countdown off by n seconds. To keep the rings on every screen in step, each page measures its offset from the server's clock once per page load, NTP-style: it fetches `GET /clock` a few times, keeps the sample with the shortest round trip and takes `offset = server_now - (sent + received) / 2`. Countdowns then read the time as `Date.now() + offset`. One offset per page, shared by every countdown on it and kept across the stream redraws that replace rings (§7). Until the first sample lands, countdowns use the device clock as is, and they correct on their own once it does. Tens of ms of residual error from an asymmetric network path are expected and fine: the rings are display only, the server still judges every deadline.

---

## Shared: 7. Realtime: Action Cable + Turbo Streams

Use Turbo Streams via `broadcasts_to` for almost all updates. Drop down to a custom Action Cable channel only if needed for player-specific signals.

### Streams

- **`game:#{code}`** — broadcast to everyone in the room. Used for: board state, scoreboard, claim/no-set announcements, game phase transitions.
- **`player:#{player.id}`** — broadcast to a single player screen. Used for: lockout-state UI, "your claim is active, pick 3 cards", error toasts. A bot has no player screen (AI opponent), so nothing is rendered or sent to a bot's stream: every per-player broadcast, a room update's and a player's own update's alike, skips bots. A pick (§11, Everyone else sees the picks, live) is the one update that is not a room update: it sends `board` to `game:#{code}` and `controller_status` to each person's stream but the claimer's, nothing more. Until ticket 89 each room update rendered `#controller_status` for every bot too, for a stream nobody holds.

### Pattern

In `Game`:

```ruby
after_update_commit -> {
  broadcast_replace_to "game:#{code}", target: "board",       partial: "games/board",       locals: { game: self }
  broadcast_replace_to "game:#{code}", target: "scoreboard",  partial: "games/scoreboard",  locals: { game: self }
  broadcast_replace_to "game:#{code}", target: "announcement",partial: "games/announcement",locals: { game: self }
}
```

In `Player`:

```ruby
after_update_commit -> {
  broadcast_replace_to "player:#{id}", target: "controller_status", partial: "players/controller_status", locals: { player: self }
}
```

The big screen subscribes to `game:CODE` only. The player screen subscribes to **both** `game:CODE` (so it sees the game state) **and** `player:ID`.

### Actions answer 204, broadcasts update the screen

Every action a player screen or the big screen sends (SET!, a card pick, Submit, No Set, agree, There's a Set, Forfeit, ready, Start game, Play again, adding a bot, changing its level and removing it) answers `204 No Content`. The answers a stale page or a script meets instead (`403`, `404`, `406`, `422`, `429`) are listed in §5, URL surface. Turbo leaves the page alone, and the broadcast the action triggers updates every screen, including the one that acted. Meanwhile the control tapped shows the pressed look and, once the request has been out 100 ms, the pending look, never the action's result (§8 Views & UX, Tap feedback).

Do not redirect back to the same page. A redirect reloads it, which drops its stream subscriptions for about 500 ms, and any broadcast in that window is lost. Do not send per-player broadcasts for bookkeeping either (see `last_seen_at`): a broadcast per heartbeat is traffic with nothing new to show. `Player#seen!` writes `last_seen_at` without callbacks for that reason; the guard against a stale message is the version check below, not the bookkeeping.

### Screens ignore broadcasts older than what they show

Action Cable hands each message to a pool of worker threads, so two broadcasts to one stream can reach a screen out of order: the first ready vote's `board` (still waiting) can land after the game start's and leave the big screen and every player screen on the waiting state. Each replaced region therefore carries a version, and a screen drops a replace older than what it shows.

- Every hook root listed below carries `data-version`: an `updated_at` as integer microseconds since the epoch. `#announcement`, the finished `#board` and, once play starts, `#room_tile` show game state alone and carry the game's. The playing `#board` also shows the running claim's picks (§11, Everyone else sees the picks, live), which a pick writes to the `Claim` without touching the game, so it carries the newer of the game's and that claim's `updated_at`. The others also show player state, and a lockout or a join writes the player without touching the game, so they carry the newer of the game's and every room player's: `#scoreboard` (scores, lockouts), `#controller_status` (that player's lockout, the roster while waiting, the standings during play, and, while it is playing, the running claim's picks: its version also includes that claim's `updated_at`), the waiting `#board` and `#start_button` (the roster and the player count) and the waiting `#room_tile`, which holds the big screen's add-bot control in the room tile's place (AI opponent) and is replaced on every join with the waiting `#board`, so the join that takes the last color disables the control without a reload. A join's broadcasts therefore carry the new player's version, so two joins delivered out of order cannot leave the roster or the count one join behind. Removing a bot (AI opponent) takes a player away, which can lower that newest `updated_at` below the version the screens show, so the removal also writes the game's `updated_at`, in the same transaction, and its broadcasts carry a version newer than anything shown.
- A global `turbo:before-stream-render` listener compares a `replace` stream's root `data-version` with that of the element it targets on the page and drops the stream when its version is strictly older. A stream with no version, or whose target is not on the page, renders as before.
- Equal versions render. `UnblockNoSetJob`, `UnlockBroadcastJob` and `ClearForfeitNoticeJob` rebroadcast because time passed, with no write, so their version equals the one on the page and the No Set pill, the big screen band and the SET! button come back, and the forfeit notice goes.
- The version is `updated_at`, not a counter column: SQLite's single writer and Rails 8's immediate transactions keep it monotonic within a room, and no migration is needed. A column named `lock_version` would turn on optimistic locking, so a counter is ruled out by name as well.

### Hooks that must survive any markup change

Turbo Streams replace these by id, so each stays the outermost element of its region, and each carries `data-version` (above):

- Big screen: `#board` (holds the waiting state and `#start_button`), `#scoreboard`, `#announcement`, `#start_button`, `#room_tile`
- Player screen: `#controller_status` (wraps the header or scoreboard, the deck count and the state body)

**Keyboard focus survives a redraw.** After a stream render Turbo gives the focus back only to an element with an `id` that the new markup still has (`withPreservedFocus`), so every button, link and form field inside a hook root carries a stable `id`: unique on the page, the same on every render of that control, named for what it does (`add_bot_easy`, `ready_button`). A control that a broadcast redraws, whether the viewer's own action caused it or someone else's (a join, a vote, a bot added, a claim), keeps the keyboard focus while it is still on screen and enabled, so three bots take three presses of Enter with no walk back through the page. A control the redraw removes or disables loses the focus to the page, as Turbo leaves it, unless its own section says where the focus goes (AI opponent, Removing a bot). While its request is on its way a submitting button is marked `aria-disabled`, its clicks cancelled, not `disabled` (Turbo's `config.forms.submitter`), since a disabled button loses the focus before its own redraw arrives. That state wears the pending look after 100 ms (§8 Views & UX, Tap feedback). History: until ticket 88 no control inside a hook root had an `id`, so every room update dropped a keyboard user's focus to the page.

Stimulus attributes stay on whatever element plays the role:

- `card-selection`: `card` targets with `data-card-id`, `aria-pressed` (the server renders `true` for a picked card) and `click->card-selection#toggle`, plus `slot`, `count` and `hint` targets (the tray, the n/3 count and the claim bar's hint line), the `submit` target (the Submit button, `click->card-selection#submit`, `disabled` until three picks, its look keyed on the `data-state` the controller sets, `disabled`, `enabled` or `submitted`, and its words in a `data-submit-label` child), the claim's PATCH URL in `data-card-selection-url-value` and its submit URL in `data-card-selection-submit-url-value`. Each card's face is an `<svg>`, which the tray copies into its slot, and both requests send the layout's `csrf-token` meta
- Idle board, and the No Set countdown's for a player not locked out, in every player screen layout: each card carries `data-card-id` and its tap posts the SET! claim (§8, Player screen, Idle and No Set countdown). `card-tap`: `data-controller="card-tap"` on the claim form around the cards, with `turbo:submit-end->card-tap#ended`, which gives the board back when the claim request fails (§8, Player screen, Idle), each card a submit button with `click->card-tap#tap`. It remembers the tapped card in memory, and `card-selection` selects it on connect
- Waiting invite (§8, Player screen, Waiting): `data-controller="invite"` around the invite with `url` (the join page URL) and `code` values. The Copy link / Share link button is the `link` target with `click->invite#share`, its words the `label` target and its two icons the `copyIcon` and `shareIcon` targets, one shown at a time; the QR sheet is a `<dialog>`, the `sheet` target, inside `#controller_status`, opened by Show QR with `click->invite#open` and closed by Done with `click->invite#close`
- Settings menu (§8, Settings menu): `data-controller="settings"` around the settings button and the menu, in the `layouts/_settings` partial that each page's own view renders where that page's button sits (§8, Settings menu, Opening it), outside every hook root above, so no stream replaces it. The root also carries `data-settings-theme-colors-value`, the browser bar's `theme-color` metas for each theme choice from `ThemesHelper#theme_color_values` (without it `connect()` throws), and three document actions: `keydown.esc@document->settings#escape` (Closing it), `turbo:before-cache@document->settings#dismiss` (leaving the page closes it) and `turbo:before-render@document->settings#syncFromCookies` (§10, Themes: every page load takes the picks from the cookies). Inside it: the settings button, the `button` target with `settings#toggle`, whose `aria-expanded` the controller sets; the full-screen `shield` target with `click->settings#dismiss`, which takes a tap outside; the menu, the `menu` target, with its close button on `settings#closeButton`; and the radios, `name="theme"` (`device`, `light`, `dark`) on `settings#pick` and `name="card_colors"` (`classic`, `colorblind`) on `settings#pickCardColors`. The layout keeps `<meta name="viewport">`, after which the controller writes the `theme-color` metas
- Telemetry (§17): the hidden `game-events` element (`data-controller="game-events"` with `code`, `status`, `reporter` and `props` values, all written by `game_events_tag`) stays inside `#controller_status`, so every room update re-renders it, and the layout keeps `tracked_events_tag` (a hidden `track` controller with its `events` value) at the top of `<body>`
- Announcements (§8 Views & UX, Announcements): each game screen's live region sits outside every hook root above, so no stream replaces it; each state body with a sentence carries it in a `data-announce` attribute inside its hook root (`#controller_status`, `#announcement`), from which the region takes it on each redraw, and the `invite` controller writes the copy feedback to the same region. The same hook root carries the room's status, `waiting`, `playing` or `ended`, in `data-announce-status`, from which the region tells a redraw that starts the game (ticket 238). No element inside a hook root carries `role="status"`, `role="alert"` or `aria-live`
- `countdown`: `data-controller="countdown"` with `started-at` and `duration` values, and `ring` and `display` targets, either one alone where a control shows only the ring or only the seconds. Rings keep `r="45"` and `stroke-dasharray="282.74"`. Elapsed time is measured on the server's clock, through the page's clock offset (§6 Server-side timers), which lives outside the controller instance so a redraw keeps it.

### Why this works

The server is the single source of truth. Every state change flows through model callbacks and emits HTML diffs to all subscribers. Clients have minimal logic — they apply patches and run small Stimulus controllers for input.

---

### 9. Action Cable channel (optional, only if Turbo Streams is insufficient)

For v1, **avoid a custom channel**. Turbo Streams over `broadcasts_to` covers all state changes. Only introduce `GameChannel` if we hit a use case Turbo can't express (likely: smooth countdown animations driven by ticks rather than re-renders — but those should be CSS animations triggered by data attributes, not server-driven).

---

## Shared: 10. Cards and visual system

### Palette

Two card palettes. Each browser picks one in the settings menu (§8, Settings menu), under **Card colors**:

- **Classic** (the default): Set's own red, green and purple, far apart in hue so they read at a glance. The exact shades come from the design pass (`docs/design-system.md`). Each stays clearly apart from the other two, reads on the card face, and stays apart from the player colors, which already hold a red, a green and a purple of their own (`Player::PRESET_COLORS`).
- **Color-blind**: IBM's colorblind-safe palette, the one every card used before Classic, with its blue and orange darkened to reach 3:1: **Blue**, **Orange** and **Magenta** `#DC267F`. The blue and orange shades come from the design pass (`docs/design-system.md`). Each measures at least 3:1 on the card face, the thin outline and striped shadings included, and stays apart from the other two under deuteranopia and protanopia, the palette's reason for being. Magenta, at 4.3:1, keeps IBM's value. The color words stay blue, orange and magenta. It also draws a **color mark** on every card: one small mark per color, the same on every card of that color, so the three colors can be told apart without seeing color at all. The mark never changes the shapes, their number or their shading, the card's other three features, and cannot be mistaken for one of them. It sits inside the card's SVG, so card sizes and every layout stay as they are. Its form and place come from the design pass. History: until ticket 235 the blue and orange were IBM's `#648FFF` and `#FE6100`, 2.91:1 on the card face, kept because players knew them and the color mark tells the three colors apart by form. The accessibility audit of 2026-12-14 (WCAG 1.4.11) asked for 3:1, and the user chose that.

Card color 0, 1 and 2 (§4, Card) are red, green and purple in Classic and blue, orange and magenta in Color-blind, so a Set is the same Set under both.

- **Stored per browser**, as the theme is (Themes below): a `card_colors` cookie, `colorblind`, path `/`, a year long, SameSite Lax, not HttpOnly so the settings menu can write it. Classic deletes it. Every page the layout renders sends it back with a fresh year while it holds `colorblind`, as the theme's is, and a pick sends it in the same background request as a theme's (§8, Settings menu, The year). The layout renders the choice on `<html>`, so the first paint already has the right colors
- **Never in a broadcast.** Cards render inside Turbo Stream partials shared by every screen in a room (§7), so the `_card` partial draws the same markup for every viewer: the card colors come from CSS keyed on `<html>`, and the color mark is always in the markup, shown only under Color-blind
- **Picking applies at once** to every card on the page, with no reload, as a theme does. Other open tabs take it on their next page load, every kind of page load the theme names (Themes below), from the cookie as it is then
- **Independent of the theme**: each palette, and the color mark, is the same in the dark and light themes
- **Everywhere a card renders**: the big screen board, the TV screen's, the player screen board and tray, the landing's fanned cards and the How to play diagrams. The TV screen has no settings menu: its code form holds the choice (TV screen, Getting there). Words that name a card color follow the setting the same way, both versions in the markup and CSS showing the one that matches: How to play's color captions (red, green, purple or blue, orange, magenta) and its Not a Set example ("two red, one green" or "two blue, one orange")

Card face, the same under both palettes: near-white (`#FAFAFA`). Card border: subtle, `#E5E5E5`. A claim's picks wear a **yellow border** on every screen while the claim runs, the claimer's own included, then the claim's result as a **green border** (a found Set) or a **red border** (a wrong claim, a time's up) on the same cards (§11, The result on the board). The borders' form, and how each reads apart from the others, the arrival outline (in a color of its own, §11, The result on the board, Arrival outline) and the card's edge, in both themes and both card palettes, come from the design pass. History: until ticket 185 the claimer's own picks wore `ring-4 ring-blue-400 scale-95` (`light:ring-blue-500`) and the other screens ringed them in the claimer's player color.

### Component

Single ERB partial: `app/views/cards/_card.html.erb` taking a `card:` local. Renders an SVG with a `viewBox` of `0 0 200 280`. Inside:

- Rounded rect background.
- Stack of `card.number + 1` shapes (1, 2, or 3) centered vertically.
- Each shape is one of:
  - **Oval**: ellipse.
  - **Squiggle**: a fixed `<path>` with the canonical Set squiggle curve (hardcoded).
  - **Diamond**: rotated square (rhombus path).
- Shading:
  - **Solid**: `fill=color`.
  - **Outline**: `fill=none stroke=color stroke-width=5`.
  - **Striped**: `fill="url(#stripes-#{color}-#{suffix})"`, a 40° hatch of 3.5px lines on a 7px pitch. Each SVG defines its own `<pattern>`, with an id unique to that rendered SVG, never to the card alone: the same card can appear twice on one page, and a browser resolves `url(#id)` to the first element with that id, so a duplicate inside a hidden element paints the shape empty. A copy made in the browser (the player screen tray, §11) gets fresh ids too. The TV screen draws the same shapes in one SVG for the whole board, with ids unique on its page but the same on every render (TV screen, How it updates).

The SVG fills its wrapper; wrappers set the size with a 5:7 aspect ratio. The partial is never restyled, only sized; its colors and color mark follow the card colors setting through CSS alone (Palette above).

**Text alternative** (ticket 229). Every card the partial renders carries its name for a screen reader, in the words How to play uses: number, color, shading and shape, as in "one red solid oval", "two green striped squiggles", "three purple outline diamonds". The color word follows the card colors setting the way How to play's captions do (Palette above, Everywhere a card renders): both words are in the markup, Classic's and Color-blind's, and the CSS that shows one hides the other from the screen reader too, so the name is the same markup for every viewer (Never in a broadcast) and needs no script. The drawing itself is hidden from the screen reader; the name is visually hidden text beside it, inside whatever holds the card. So a card that is a button (the player screen's idle and claiming (mine) boards, §8) is named by it, and keeps its `board_card_N` id and `aria-pressed` (§7); a read-only card (the big screen, the player screen's other states, the landing's fanned cards, How to play) is read as that text, its caption, where it has one, read after it. The claim tray's copies (§8 Player screen, state 3) are hidden from the screen reader, since the board's cards already say which are picked (`aria-pressed`) and the claim bar the n/3 count. History: until ticket 229 the cards had no text alternative, so the player screen's card buttons had no name and a screen reader user could not tell one card from another.

- **Big screen grid**: 3 rows flowing into columns, centered, no horizontal scroll at 18 cards. A card takes the largest size at which `cards / 3` columns fit the play area's width and 3 rows the height left between the deck line and the announcement band, with the 24px gap (from 1280×720 up; on small windows a smaller gap the design system names by layout step, §8 Big screen, Small windows), and never more than `15rem` tall. So the grid stays inside the play area at 12, 15 and 18 cards on every window: it never runs into the rail (the room tile and the scoreboard) or under the announcement band, and it follows the window as it is resized, with no reload. At 1920×1080 the cards keep their `15rem`. History: until ticket 107 the cards were sized by the window's height alone (`min(15rem, (100dvh - 22rem) / 3)`), so on a window narrow for its height (1280×1024 with 15 or 18 cards, 1280×800 with 18, 1280×1080 even with 12) the grid ran past the play area and its cards covered the rail's text.
- **Player screen, portrait**: in every playing state the grid fits the width (`auto-cols-fr`) and shrinks to the height left, so SET! and its pill never leave the screen.
- **Player screen, landscape**: 3 rows flowing into columns, the cards shrinking to fit the board's width and height, with no sideways scroll; at 12 cards they fill the height.
- **Player screen, computer**: 3 rows flowing into columns, sized to the board's width and height, no horizontal scroll at 18 cards.

On the player screen, in every layout, a card takes the largest size at which `cards / 3` columns fit the board's width and 3 rows its height, with a 5px gap on phones and 12px on computer.

### Visual system

Two themes, dark and light, on every page the app renders (Themes below). In the dark theme the cards are the only bright surfaces. Tailwind default palette plus these tokens in `app/assets/tailwind/application.css`:

- `font-display`: Bricolage Grotesque (Google Fonts link in the layout). Only for display text: wordmark, room code, scores, SET!, headlines, countdown digits. Body copy stays on the default sans.
- `animate-shake`: once, 0.4s. Locked-out player screen panel. Under reduced motion it does not play (§8 Views & UX, Reduced motion).
- `animate-arrive`: the arrival outline, in its own color (§11, The result on the board, Arrival outline; green until ticket 244), that holds 1.5s and fades by 3s. Cards dealt by the last replace (`Game#last_dealt`), on the big screen and the player screen board.
- `.found-set-flash`: the big screen's Correct panel and the player screen's Set found panel, shown for `Game::FOUND_SET_TIME` (3s), holding 2s and fading over the last 1s. Until ticket 243 it held 4s of `Game::RESULT_TIME`'s 5s (design pass v19). Until ticket 185 it held 1.5s and faded by 3s, on the player screen's found-set banner too.
- `.forfeit-notice-fade` (ticket 245): the big screen's Forfeited panel and the player screen's forfeit notice (Forfeit, The notice), shown for `Game::RESULT_TIME` (5s) from the forfeit, holding 4s and fading over the last 1s, opacity only. An animation of its own, not `.found-set-flash`, whose length follows `Game::FOUND_SET_TIME` (design pass v29).
- **Animations keep their clock** (ticket 191). Every room update replaces whole regions (§7), and a replaced element starts its animation again, so the one-shot animations run from the moment the server stamped for what they show, never from the render: the arrival outline from the deal (`Game#last_dealt_at`), the Correct and Set found panels' fade from the correct claim's `resolved_at`, the locked-out panel's shake from the wrong or expired claim's `resolved_at` (`Player#lockout_claim`), and the forfeit notice's fade from the forfeiter's `forfeited_at` (ticket 245), so a notice that waited behind another panel comes in already part way through, or not at all. The server renders each with a negative `animation-delay` of the time since that moment, so a redraw mid-way (another player's lockout ending, a SET! called, a pick, a recent deal's outline clearing) picks the animation up where it was: the outline and the panels still fade out on time, and the shake plays once per lockout, never again on a redraw. Like the countdowns (§6 Server-side timers) the clock is the server's; unlike them it needs no script, the delay rendered into the broadcast for every viewer alike, off by no more than the broadcast's delivery time. History: until ticket 191 each redraw restarted them, so a found Set's panel was cut off at full opacity when the showing ended, an outline redrawn within its 3 seconds vanished at full color, and the locked-out panel shook again on every room update.
- `muted` (`#7C8390`): dark muted text and dark form placeholders, the one color outside the Tailwind default palette (ticket 46). Light muted text and placeholders stay `gray-500`.

Surfaces, dark theme: page `gray-950`, panels `gray-900`, borders `gray-700`/`gray-800`. Secondary text `gray-400`. The light theme's surfaces, borders and text shades, and the dark muted text and field border shades, come from the design pass (`docs/design-system.md`). Both themes hold the same contrast:

- **Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size: body, secondary and muted text alike (the player screen's "Room CODE", the big screen's empty band text, "No one yet" and a locked player's entry on its scoreboard, the "/N" of a No Set vote count, the join page's hint under the colors, the tray slot numbers), and the placeholders in form fields, as the white-on-color rules in the meaning table below are. The labels of disabled controls are exempt, as WCAG makes them, and keep the disabled looks `docs/design-system.md` gives
- **A form field's border at rest** at least 3:1 against the field's fill and against the surface around it, because a field sits on a surface close to its fill and its border is all that shows it. Today the room code field on the landing and the name field on the join page
- **A selected segment's fill** at least 3:1 against its track, because the segment's radio is hidden and the fill is all that marks the choice; its label stays at least 4.5:1 on the fill, as text. Today the landing's mode toggle and A bot choice and the settings menu's Theme and Card colors (ticket 234)

History: until ticket 46, dark muted text was `gray-500` (4.16:1 on `gray-950`, 3.67:1 on `gray-900`) and the dark field border at rest `gray-700` (1.72:1 on `gray-900`); ticket 40 left them so, since it kept dark as built, and deferred them to ticket 46, which raises them to `muted` and `gray-500`. Until ticket 234, the dark selected segment was `gray-700` (1.95:1 on the `gray-950` track, 1.72:1 on `gray-900`); the design pass (v26) raises it to `gray-500`.

Each color means one thing everywhere:

| Color | Meaning |
|---|---|
| blue-600 | SET! and primary actions |
| violet-600 | quick game |
| yellow-400 | a claim in progress (scoreboard entries, the claimer's own claim bar on their player screen, the border on a claim's picks on every screen). The call's announcement to everyone else, the big screen's Claiming panel and the other players' status panel and SET! ring, shows in the caller's player color instead (below) |
| purple | No Set. It used to be red; red now only means wrong, locked or Delete account |
| red | wrong claim (its picks' border too), timeout, lockout, and Delete account, the one destructive action (the confirm page's filled button, Accounts, Deleting an account; decided by the owner, 2026-12-09, ticket 129) |
| green | ready, correct (a found Set's border too), start, play again (`green-700` for white text; `green-600` is only about 3.3:1) |

A card just dealt wears the arrival outline in a color of its own, none of those above, so new cards never read as a found Set (§11, The result on the board, Arrival outline; ticket 244).

Player colors are the 8 presets in `Player::PRESET_COLORS`, deliberately apart from both card palettes (Palette above). They show as dots, the player screen's top border strip, podium bars and the call's announcement, the big screen's Claiming panel and the other players' status panel and SET! ring (§8). The claimer's own "Your SET!" bar stays yellow: it is their own state, not an announcement to others.

Countdown rings: `r=45` in a 100 viewBox, gray track, colored progress with round caps, rotated -90° so they drain clockwise from the top. Seconds sit inside the ring, or inside the button the ring surrounds.

QR codes: dark modules on a white tile. Inverted codes fail on some phone cameras. To a screen reader every QR is one image named "QR code to join room CODE", the code drawing itself hidden: the big screen's join hero, the player screen's invite and its QR sheet alike (ticket 229).

Marks: the ready ✓ on the player screen's roster and on the big screen's pills reads "ready" to a screen reader, as the bot mark reads "bot" (AI opponent). The ★ on the podium and in the player screen's winner line is hidden from it, since the words beside it already say who won (ticket 229).

### Themes

**Dark** is the look every screen had before themes. **Light** puts dark text on light surfaces. Each browser picks one in the settings menu (§8, Settings menu): **Match device** (the default), **Light** or **Dark**. Match device follows the device's light or dark setting (`prefers-color-scheme`), live: switching the device's setting while a page is open switches the page with it. A device that states no preference gets dark.

- **Stored per browser**, never on `Player` or `Game`: a `theme` cookie, `light` or `dark`, path `/`, a year long, SameSite Lax, not HttpOnly so the settings menu can write it. Match device deletes it. Every page the layout renders sends the cookie back with a fresh year while it holds `light` or `dark`, so the year counts from the browser's last page load: Safari keeps a cookie a page's script writes for 7 days only, and one the server sends for its whole lifetime. A value the server does not accept is not sent back. A page's renewal is not enough for a pick made on the player screen or the big screen, which load no page again once open, so a pick also sends one small background request that has the server send the cookie with its year (§8, Settings menu, The year). It holds no identity and is read only by Onset's own pages. A player keeps their theme in every room on that browser, the big screen included; another browser or device has its own
- **No flash of the other theme.** The layout renders the chosen theme on `<html>` from the cookie, so the first paint is already right, and Match device is pure CSS (the media query), so it needs no script either. The page's `color-scheme` follows the theme, so form fields and scrollbars match it
- **Picking a theme applies at once**, to the page it is picked on, with no reload. Other open tabs of the same browser take it on their next page load, and a page load is every page Onset shows: a reload, a link or a form inside Onset, and Back or Forward to a page shown before. Each takes the theme from the cookie as it is then, the browser bar's `theme-color` and the menu's marked choice included, never the one the tab or a page it showed before had
- **The theme never reaches a broadcast.** Turbo Stream partials (§7) are rendered once for every screen in a room, so nothing in them depends on the viewer's theme: every themed color comes from CSS keyed on `<html>`, never from markup rendered per theme
- **Same in both themes:** the cards (the `_card` partial is never restyled, its near-white face and border included; on light surfaces the design pass may give the card's wrapper an edge so it reads), the card palettes (which one shows is the card colors setting, Palette above, not the theme), the player colors, what each color means (the meaning table above; the light theme may use other shades of the same color for contrast), the QR tile (dark modules on white), the layouts, sizes and animations
- **Every page the app renders** takes the theme: the landing, How to play, the join page, the form pages and the stats page (Accounts), the big screen, the player screen and the byline footer, which uses the light logo colours in the light theme and the dark ones in the dark theme (§8, Byline footer). The one exception is the TV screen, always dark (TV screen)
- **The static error pages** in `public/` (400, 404, 406 unsupported browser, 422, 500) are plain HTML files the layout never renders, so they carry the theme in their own inline CSS and script. They take Onset's own surfaces and text shades of each theme (the design pass draws them), not the generic Rails look they shipped with, which follows the device in colors of its own. With no `theme` cookie they follow the device through the media query, a device that states no preference getting dark, as on every other page. The cookie, when set, wins: a few lines of inline script in `<head>` read it before the first paint and set the theme on `<html>`, accepting only `light` or `dark`. With scripts off they follow the device. Their `color-scheme` and the browser bar's `theme-color` follow the theme they show, as on every other page. Their messages stay as they shipped, but for the unsupported-browser page's (ticket 257, whose words replace those ticket 255 planned), which says what to do on each kind of device, since a TV's browser cannot be updated on its own: "Your browser is not supported. On a phone or computer, update your browser. On a TV, open onset.joaotorr.es/tv." Every browser that gets the page gets the same text; an old TV browser the server recognizes is redirected before it (TV screen, Getting there). They have no settings menu and no byline footer: they hold no Stimulus controllers. The large status code drawn behind the status name in each page's header graphic is a backdrop graphic, not text, so the 4.5:1 text rule (Visual system above) does not reach it and it stays as faint as the shipped look: the status name drawn over it, the page title and the graphic's accessible name, the page title's own words in brackets (such as "404 Not found"), carry the code

---

## Shared: 12. Background Jobs

- **`CleanupIdleGamesJob`** — runs hourly via `recurring.yml`. Deletes Games with `updated_at < 24.hours.ago` (every gameplay action goes through `Game#update!`). Cascades to Players and Claims, never to Users or their `game_results` (Accounts, Stats).
- **`CleanupLoginRecordsJob`** — runs hourly via `recurring.yml` (Accounts). Deletes login codes past their `expires_at`, `login_requests` older than 10 minutes, `login_failures` whose last failure is 24 hours old (they read as zero by then, `AUTH.md`), or that hold no failure and are a day old (every email typed gets a row, and so does a login that cleared one), and sessions unused for a year.
- **`ExpireClaimJob`** — enqueued with `wait: Game::CLAIM_TIMEOUT` when a claim is acquired. The fallback for a claim never submitted (§11): if it is still the room's current claim (§6 Key invariants), judge the picks it holds: `correct`, `wrong` or `expired` with fewer than three. Clear the lock, broadcast. A submitted claim is already resolved, so the job no-ops.
- **`ExpireNoSetJob`** — enqueued with `wait: Game::NO_SET_TIMEOUT` when a No-Set is called. If still active, draw 3 cards, ending the game when they empty the deck (§2 Round flow, Game end), clear the call, broadcast.
- **`UnblockNoSetJob`** — enqueued with `wait: Game::NO_SET_TIMEOUT` when a call is refused. Broadcasts so the No Set pill and the big screen band return to idle; the block itself is enforced by `no_set_refused_at` at call time.
- **`ClearClaimFlashJob`** — enqueued when a claim resolves, with `wait: Game::FOUND_SET_TIME` for a correct claim and `wait: Game::RESULT_TIME` for a wrong or expired one. If the room still announces that claim (`flash_claim_id`), clear it, broadcast. For a correct claim it also ends the found Set's showing, in the same update: it removes the claim's cards from the board and deals as the correct claim dealt until ticket 185 (up to 12, `last_dealt` set and `ClearLastDealtJob` enqueued), clears the refusal, and ends the room when that deal empties the deck or the finder has `QUICK_WIN_SCORE` (§2 Round flow, Game end).
- **`ClearForfeitNoticeJob`** — enqueued with `wait: Game::RESULT_TIME` by a forfeit that leaves the room playing (Forfeit, The notice). If the room is still playing, rebroadcast its state (`broadcast_game_state`) with no write, so the notice goes from the band and every status slot; a later forfeit's notice, still inside its own 5 seconds, shows on. Otherwise it does nothing.
- **`ExpirePlayerLockoutJob`** — optional; the lockout is enforced by checking `locked_until` at claim time, but a job that broadcasts UI updates when the lockout expires is nice-to-have.

- **`BotMoveJob`** — a bot's timer (AI opponent): enqueued with the delay its level draws whenever the room starts or restarts, the board changes or a claim resolves, each replacing the bot's earlier one: the draw raises the bot's `bot_timer` (§4) and the job carries the new number. Every bot draws, except that a bot's own Set draws for that bot alone, the other bots' timers running on (AI opponent, How a bot plays). If it is the bot's latest (its number still equals `bot_timer`, read inside the game lock), the room is playing, no claim runs and no found Set shows, call SET! for the bot on a random Set on the board, or do nothing when there is none. Meeting another bot's running claim, or a found Set showing, it draws a new delay at once for itself alone; meeting a person's, it does nothing, since the claim's end draws for every bot.
- **`BotSubmitJob`** — enqueued 2 seconds after a bot's claim is acquired. If it is still the room's current claim (§6 Key invariants), submit its three cards as a Submit does (§11).

All jobs are idempotent: they re-check the relevant state inside a transaction and no-op if no longer applicable.

---

## Shared: 13. Deployment (Kamal to the Hostinger VPS)

The app deploys with Kamal to the Hostinger VPS shared with the other joaotorr.es apps, as `onset.joaotorr.es`. The runbook is `docs/deploy.md`.

### `config/deploy.yml`

- One `web` server, the VPS. kamal-proxy, already on the host, terminates SSL with a Let's Encrypt certificate and routes by hostname. Rails runs with `assume_ssl` and `force_ssl`, `/up` excluded from the redirect for the proxy health check.
- Image on GitHub Container Registry as `joaotorres/onset`, built for amd64.
- Env: `RAILS_MASTER_KEY`, `SENTRY_DSN` and the four `MAILTRAP_SMTP_*` (secret), `APP_NAME: onset`, `SOLID_QUEUE_IN_PUMA: true`, `MAIL_FROM: Onset <no-reply-onset@mail.joaotorr.es>` and `LOG_REQUESTS: false` (clear). `LOG_REQUESTS` turns off Thruster's request log, which would print the login link's token (§17 Privacy). `APP_NAME` and `SENTRY_DSN` are for telemetry (§17), the mail settings for the login email (Accounts, Mail).
- Volume `onset_storage:/rails/storage` holds the four SQLite files.
- No accessories.

### `.kamal/secrets`

Reads the registry token and the Sentry DSN from the macOS Keychain (items `onset-registry-pat` and `onset-sentry-dsn`), the mail settings from `onset-mailtrap-smtp-host`, `-port`, `-username` and `-password` (jt-playbook `MAIL.md`, Credentials), and `RAILS_MASTER_KEY` from `config/master.key`. Nothing is stored in the file.

### Notes

- `database.yml` uses four SQLite files under `storage/`: `production.sqlite3`, `production_cable.sqlite3`, `production_queue.sqlite3`, `production_cache.sqlite3`. The container entrypoint runs `db:prepare` on boot.
- The container runs Thruster in front of Puma. Solid Queue runs inside Puma, so one container serves HTML, WebSockets and jobs.
- No Redis, no Postgres, no separate worker service. All four storage concerns share one volume.
- Always on: no cold starts, unlike the Render free tier this app started on.

---

## Shared: 17. Telemetry

Analytics go to PostHog and errors to Sentry through the [`jt_telemetry`](https://github.com/joaotorres/jt-telemetry) gem, shared by the joaotorr.es apps. How it works, its settings and its defaults are in its [README](https://github.com/joaotorres/jt-telemetry#readme); this section covers only what Onset adds.

### Setup

- The layout calls `jt_telemetry_tags` in `<head>`, before the importmap tags. Telemetry is on in production only. The TV screen's own layout (TV screen) does not call it: its pages load no telemetry script and send no event.
- `APP_NAME` is `onset` (clear env, §13): the `app` property on every PostHog event and the `app` tag in Sentry.
- `SENTRY_DSN` is a secret: `.kamal/secrets` reads it from the Keychain item `onset-sentry-dsn` (§13, `docs/deploy.md`).
- The image build's `assets:precompile` needs no telemetry setting: the gem turns itself off under `SECRET_KEY_BASE_DUMMY`.

### Custom events

Every event goes through `window.jtTrack(name, props)`, which the gem defines in every environment, so app code calls it as `window.jtTrack?.(...)`. Names and properties are snake_case.

| Event | Properties | Fires |
|---|---|---|
| `game_created` | `mode` (`standard` or `quick`), `hide_scores` (boolean), `deck_levels` (boolean), `win_by_two` (boolean); every event below that carries `mode` carries `hide_scores`, `deck_levels` and `win_by_two` too. `bot_level` (`none`, `easy`, `medium` or `hard`: the bot added from the landing, AI opponent, Adding a bot from the landing), on this event only | `GamesController#create`, sent from the creator's join page, or from their player screen, with `player_joined`, when they join straight in (Accounts, Joining straight in) |
| `player_joined` | `player_count` (the room's players, the new one included), `is_creator` (this browser holds the room's `host_game` cookie), `mode`, `auto` (boolean: the join page joined straight in, Accounts, Joining straight in) | `PlayersController#create`, or the join page's GET when it joins straight in, sent from the new player's player screen |
| `invite_shared` | `method`: `web_share` (the share sheet completed), `copy` (the link was copied) or `qr` (Show QR opened) | The waiting invite (`invite` controller, §8 Player screen) |
| `bot_added` | `level`: `easy`, `medium` or `hard` | The host's add-bot control (AI opponent), on the tap, from the big screen or the host's player screen |
| `bot_level_changed` | `from` and `to`: `easy`, `medium` or `hard`, the bot's level before and after | A bot's level control (AI opponent, Changing a bot's level), on the tap, from the big screen or the host's player screen |
| `bot_removed` | `level`: `easy`, `medium` or `hard`, the removed bot's | A bot's remove control (AI opponent, Removing a bot), on the tap, from the big screen or the host's player screen |
| `game_started` | `mode`, `player_count`, `bot_count` (the bots among `player_count`) | Status `waiting` to `playing`: the host's Start game or the ready vote |
| `game_restarted` | `mode`, `player_count`, `bot_count` | Status `ended` to `playing`: the big screen's Play again or the ready vote |
| `game_forfeited` | `mode`, `player_count` (the room's players, bots included), `ends_game` (boolean: the forfeit leaves fewer than two players in play, or no person, so the room ends) | The Forfeit confirm (Forfeit), on the tap, from the forfeiting player's screen |
| `game_finished` | `mode`, `player_count`, `bot_count`, `end_reason`, what ended the room, told from the ended room's state, as no column records it: `forfeit` (fewer than two players in play, or no person in play, which only a forfeit leaves, Forfeit); else `quick_win` (a First to 5 room whose deck still holds cards: only the deal after a found Set whose finder meets `Game#quick_win?` ends a room before its deck runs out, Win by 2); else `deck_exhausted` (the deck ran out, whatever the final scores, a First to 5 win at the very deal that empties the deck included). `vote` until ticket 108 retired the End game vote. History: until ticket 249 `quick_win` read the final scores, so a Win by 2 room whose 2-point lead opened at a wrong claim, which ends nothing, and whose deck then ran out reported `quick_win`, `is_tie` (no sole winner), `duration_seconds` when known | Status `playing` to `ended` |
| `main_screen_opened` | `screen`: `big_screen` or `player`, the game over screen it was tapped on | The **Back to the main screen** link (Leaving after the game), on the tap, sent with `{ beacon: true }` since the page navigates away |
| `theme_changed` | `theme`: `device`, `light` or `dark`, the option picked | The settings menu (§8), when the player picks a theme other than the one already chosen |
| `card_colors_changed` | `card_colors`: `classic` or `colorblind`, the option picked | The settings menu (§8), when the player picks card colors other than the ones already chosen |
| `login_code_requested` | none | `LoginsController#create` when a code is sent, sent from the code step (Accounts). Not for a request refused by a limit |
| `logged_in` | `method`: `code` or `link`, `new_account` (boolean: the login created the User) | A login (Accounts), sent from the page it lands on |
| `logged_out` | none | `POST /logout`, sent from the landing it lands on |
| `name_and_colors_saved` | `first_time` (boolean: the User had no name before this save), `color_count` (0 to 3) | `PATCH /account` that saves (Accounts, Name and colors), sent from the page it lands on. Never the name or the colors |
| `account_deleted` | none | `DELETE /account` (Accounts, Deleting an account), sent from the landing it lands on |

No event carries the email, the User's id or anything else that names an account, and PostHog is never told who is logged in (no `identify`).

**Server actions ride the flash.** `game_created` and `player_joined` happen in an action that redirects, so no page is there to send them. `track_event` (`TracksEvents`, included in `ApplicationController`) appends the event to `flash[:tracked_events]`. The next page's layout renders it into a hidden `track` controller element, which sends each event once on connect and then empties its value, so a Turbo restoration visit to the cached page does not send it again. Nothing calls PostHog from the server.

**Game state events come from one player screen.** The status reaches every screen by broadcast (§7), so no request marks a game starting, restarting or finishing. `#controller_status` carries a hidden `game-events` element (`TrackingHelper#game_events_tag`) with the room code, the status, the event properties and whether this player is the reporter. On each render the `game-events` controller compares the status with the last one this tab saw for the room; an event is a change it saw. Every player screen keeps track, and only the reporter sends: the person at the top of the standings (the first player in `Game#standings`, ties in join order, who is not a bot: a bot has no screen), so each event is counted once. In a Hide scores room, while scores are hidden, the reporter is the first player in join order who is not a bot, since a reporter flag on whoever leads would give the lead away in the page (Hide scores, Never in the page); once the room has ended it is the top of the standings as in every room. If the reporter's screen is not open at that moment, the event is not sent. The big screen sends no game events.

**`duration_seconds` is measured on the screen.** Each player screen notes when it saw play start, and `game_finished` carries the seconds from then to the finish. A reporter screen opened fresh mid-game (a closed and reopened tab, another browser) did not see play start, so its `game_finished` leaves `duration_seconds` out. `Game#started_at` (§4, added for Accounts, Stats) could make the duration exact, from the server, for every game; the event does not read it yet.

**Not tracked, on purpose.**

- `start_method` on `game_started`: the screen sees only the change of status, so it cannot tell whether the host pressed Start game or everyone voted ready.
- `set_found`: it fires many times per game.
- `claim_submitted`: a Submit tap (§11) happens once per claim, many times per game, for the same reason. Whether claims are submitted or left to the timer can be read from the `Claim` records (`resolved_at` well before `started_at` plus the timeout) without an event.

### Privacy

PostHog runs with memory persistence: it sets no cookies and keeps nothing in browser storage, so there is no consent banner. Onset's own browser state is unchanged by telemetry, apart from one `sessionStorage` entry per room for the `game-events` controller (`onset.game.<code>`: the last status this tab saw and when it saw play start), which never leaves the browser. The `theme` and `card_colors` cookies (§10, Themes and Palette) are Onset's own too: each a display preference the player sets, sent only to Onset, with no identity in it, so they need no consent either. The settings menu's request (§8, Settings menu, The year) tells Onset's server the two picks and nothing else, and the server stores nothing. The login cookies (Accounts: the session and the known-browser cookie) are needed to log in and are sent only to Onset, so they need no consent either. A User's email is shown only to that User, on the login steps, the landing, the join page and their stats: never on a game screen, in a broadcast or in telemetry. A User can delete their account, which deletes the email and the stats (Accounts, Deleting an account). The login link's path carries a secret token, so `/login/link/:token` is declared in `redact_paths` (`config/application.rb`, jt-telemetry README, Secrets in paths). The server's own logs keep it out too, in every environment: each Rails line that prints a request path reads `/login/link/[FILTERED]` (parameter filtering covers only params, never the path), however many slashes come before or between its parts, since routing squeezes repeated slashes and `//login/link/TOKEN` or `/login/link//TOKEN` still opens the link (ticket 226), and Thruster's request log, which prints raw paths and cannot filter them, is off (`LOG_REQUESTS: false`, §13), so Rails' log is the one request log, as in linkpass. The mail log at the production level names only the message id. Known gap, accepted by the owner on 2026-12-09 (ticket 137): kamal-proxy, shared by the apps on the VPS, logs every request's full path and cannot hide part of it, so its log on the host holds the token. Reading it needs root or docker access to the VPS, which already controls the app, and the token works once and for 10 minutes. Moving the token out of the path (a `#` fragment) would close it, at the cost of the link shape in `AUTH.md`. Known gap, found by triage of ticket 226: jt-telemetry's `redact_paths` matches the declared path with single slashes only, so a link mangled to `/login/link//TOKEN` would reach PostHog and Sentry with its token. A link Onset sends never has the extra slash. The fix is the gem's, shared by every app that declares a path, and Onset takes it with the gem update.

---

End of spec.

## Shared: 8. Views & UX

Colors, type, animations and the two themes are in §10. Hook ids and Stimulus attributes that must survive markup changes are in §7. Every page the app renders carries the settings menu (Settings menu below), all but the static error pages (§10, Themes) and the TV screen. The TV screen has a layout of its own, and the rules here reach it only as its section says (TV screen).

**Language.** The app is English only, so every page the application layout renders declares `lang="en"` on its `<html>`, as the static error pages already do (§10, Themes), so a screen reader reads the text with English pronunciation whatever the device's language (WCAG 3.1.1, ticket 230).

**Page titles and headings.** Every page the app renders has a title of its own, which a screen reader reads first and the browser shows on its tab and in its window list, and one h1, where a screen reader's heading navigation starts (WCAG 2.4.2, 1.3.1, 2.4.6, ticket 231). Titles end "· Onset": the content and form pages name themselves ("How to play · Onset", "Your stats · Onset", "Log in · Onset"); the join page is "Join room CODE · Onset", the player screen "Room CODE · Onset" and the big screen "Big screen · Room CODE · Onset", so a computer with both game screens open tells them apart; the landing, the one page that leads with the brand, is "Onset · Set, played live in the room", its tagline's first sentence. Each h1 names the page: the landing's is the Onset wordmark; the join page's is its "Joining room" line and the code under it, one heading that looks as the two lines did; the player screen and the big screen show their room code only in some states, so each carries an h1 "Room CODE" that is hidden on screen and read by screen readers alone. The big screen's **Players** label over the scoreboard is an h2, looking as it did. A page's title and h1 render once with the page, outside every broadcast target (§7, Hooks), so a room update never changes or removes them; the headings inside the state bodies ("You're in" on the player screen's Waiting, "Alex wins" or "It's a tie" on the big screen's Ended) stay h2s under the h1.

**Announcements** (WCAG 4.1.3, ticket 232). What the player screen's status slot and the big screen's announcement band say is read out by a screen reader when it changes, without moving the focus. Each game screen holds one live region, `role="status"` (polite, so it waits for what the reader is saying rather than cutting it off), hidden on screen and read by screen readers alone, empty when the page loads and rendered once with the page, outside every broadcast target (§7, Hooks): a live region swapped in already holding its text is not read out, which is why the panels inside `#controller_status` and `#announcement` carry no live role of their own, so nothing is read twice. Each redraw of `#controller_status` or `#announcement` hands the region its state's sentence; the region reads it only when it differs from the last sentence it took, so a redraw that leaves the state as it was (a vote counted, a pick, someone else's lockout ending) reads nothing, while a sentence that comes back after another state, the silent idle one included, is read again. The sentence is the panel's own words without what moves on its own: no countdown seconds, no "n/m agreed", no pick count or hint, so a running ring never reads out a number a second. On the player screen: "Your SET! Tap 3 cards", "Alex is calling SET!", "No Set called by Alex", "Alex says there's a Set" ("You say there's a Set"), "Alex found a Set, +1" ("You found a Set, +1") and the locked panel's "Wrong! −1", "Time's up!" and so on, as it reads. On the big screen: "Alex is calling SET!", "Alex called No Set", "Alex says there's a Set", "Alex found a Set, +1", and the Wrong and Time's up panels' headline, reason and point, as in "Alex, Wrong! Not a Set, locked out for 3 seconds, −1". In a Hide scores room no "+1" or "−1" while the game runs, in the sentence or anywhere in the page (Hide scores). **The game's start and end** are read on both screens (ticket 238). A redraw that takes the room into play, from the waiting room or from game over by Play again, reads "The game has started", followed by its state's own sentence when that redraw already has one (a claim made in the same instant). Game over reads "Game over" and the winner line: on the player screen as its winner line reads, without the ★, "Game over. Alex wins with 9", "Game over. You win with 9" or "Game over. Tied for first at 9"; on the big screen as its headline reads, "Game over. Alex wins" or "Game over. It's a tie". **Play again** is read on the player screen as the waiting room's ready vote is (ticket 239): another player's vote before the player's own shows nowhere on the screen, so game over keeps its sentence and reads nothing; the player's own vote turns the sentence into the voted line, "Ready, waiting for 2 more", n as the line counts it (the active players yet to vote, §8 Player screen, state 8), so each further vote that changes n is read too, and the last one's restart reads "The game has started". The big screen reads no Play again votes: its Ended screen shows none. **The waiting room** is read on the player screen as its words change: until the player votes, the room's size, "3 players in the room" (bots counted, as the roster numbers them) or, alone, "Waiting for more players to join", so a join, a player leaving and a bot added or removed are read; once voted, "Ready, waiting for 2 more" as the voted line reads, so each further vote or join is read too. Another player's vote before the player's own shows as its ✓ alone and is not read. The big screen reads no waiting changes: its waiting room sits in `#board` and `#start_button`, outside the band. **A forfeit** is read on both screens as its notice shows (ticket 245): "Alex forfeited" on the big screen and every other player screen while the notice holds the band or the status slot, so a notice kept out by a running claim or call is read when it takes the place, and not at all when its 5 seconds end first (Forfeit, The notice); the forfeiter's own screen reads "You forfeited" (Forfeit). The idle state has no sentence. The state a page opens on is not read out, since the reader reads the page itself. The invite's **Copy link** writes "Link copied" or "Couldn't copy the link" to the player screen's region as its label changes (§8 Player screen, Waiting); a completed share sheet writes nothing. History: until ticket 232 each panel carried `role="status"` itself and, swapped in whole by Turbo, was never read out.

**Reduced motion** (WCAG 2.3.3, ticket 236). When the device asks for reduced motion (`prefers-reduced-motion: reduce`), nothing the app renders moves, on every page and both themes, and nothing it says is lost: the locked-out panel does not shake and shows red and still with its text (§8 Player screen, state 6), the pending spinner is a still three-dot glyph and a card's pending ring holds steady (Tap feedback, `docs/design-system.md` Pending look), and the byline's dot does not hop (Byline footer). Fades that only change a colour or an opacity move nothing and stay: the arrival outline (`animate-arrive`), the found-set panel's fade (`.found-set-flash`) and the forfeit notice's fade (`.forfeit-notice-fade`, §10 Visual system).

**Width.** The game screens, the big screen and the player screen, use the whole window. A content page, today How to play (`/how-to-play`, §5) and the stats page (`/stats`, Accounts, Stats), holds its content in a centred 944px box (`mx-auto max-w-[944px]`) with the side gutter on an outer wrapper (`px-5 sm:px-8 lg:px-10`: 20px, 32px from 640px, 40px from 1024px), so the gutter never narrows the box; below 1024px wide the box is the window less the two gutters. This is the width standard shared by joaotorr.es's apps (jt-playbook `LAYOUT.md`), in which a content page takes the 672px reading width: How to play keeps 944px because its card diagrams need the room, and the stats page takes the same 944px box so the two read one width beside the landing (ticket 144). Running prose on a content page (the intro under the headline, a section's intro line, the statement under What makes a Set) is capped at `max-w-[65ch]`, so its lines stay readable at any width; headings, the card diagrams and the panels that hold them use the whole box, and text inside a panel, already narrower than 65ch, takes no cap of its own. The byline footer sits in the same box (Byline footer below). A **form page**, one short task with a form (the login steps, the login link page, the name and colors page and the delete account page, Accounts), holds its content in a centred 448px box (`mx-auto max-w-md`), the form class of jt-playbook `LAYOUT.md`, inside the same gutter wrapper.

**Tap feedback** (ticket 219). A tap or click answers at once on the screen it was made on, before the request reaches the server, in two looks whose form comes from the design pass (`docs/design-system.md`), in both themes:

- **Pressed**: while a finger or the mouse is down on a control, on touch screens as with a mouse. Every control the app renders has it, on every page and both game screens: buttons, links styled as buttons, the board's cards wherever a tap on them does something (idle, the No Set countdown and claiming (mine), §8 Player screen), the settings menu's options and close button, the landing's mode toggle, checkboxes and bot choice, and the color swatches of the join page and the name and colors page. A disabled control has none. A card's look sits on its wrapper, as the pick borders do: the card itself is never restyled (§10 Component). Plain text links (**Join from this computer →**, **Show on a big screen →**, **Back to the main screen**, the byline footer) keep their hover and focus looks only
- **Pending**: while the request a tap sent is out. Every form submit and every game-screen action has it: SET! and a tap on a board's card that calls SET! (idle and the No Set countdown, on that card's wrapper), No Set, I agree, no Set, There's a Set, I'm ready, Play again on both screens, Start game, the add-bot control, a bot's level and remove controls, Start a game, the landing's and the join page's Join, Continue as NAME, the login steps, the login link page's Log in, Save, Delete account and Log out. It shows on the tapped control once its request has been out 100 ms, so an answer within 100 ms shows nothing, and it ends when the request answers: the `204` of a game-screen action, its broadcast normally landing with it, so an ignored action leaves nothing stuck; the next page, or the page back with its error, for a page form. A redraw that replaces the control ends it too, the new control at rest. A request that fails (no connection, `403`, `404`, `422`, `429`) gives the control back at rest, the screen otherwise as it was (§5, Rate limits). The look waits its 100 ms, but the control is marked `aria-disabled` with its clicks cancelled from the tap, as today (§7, Keyboard focus survives a redraw): the pending look is that state's look
- **Not pending**: Submit keeps its own "Submitted" look and freeze from the tap (§8 Player screen, state 3), with no pending look on top. A claim's picks (§11), the settings menu's picks (Settings menu), Copy link, Show QR, the QR sheet's Done, the settings button and the menu's close button show their result at once and send no form, so they have no pending look, the pressed look alone. Nor do a form's choices (the landing's mode toggle, checkboxes and bot choice, the color swatches of the join page and the name and colors page): the form's submit takes it
- **Nothing shows its result early.** What a tap changes (a ready ✓ and "Ready ✓ · waiting for n more", a bot's level, a new bot, a claim, a vote count) still waits for the server: the broadcast for a game-screen action (§7, Actions answer 204), the next page for a page form. The server stays the one source of truth (§7, Why this works), and a refused or ignored tap never shows a state that then jumps back. The two looks answer the tap meanwhile. Decided by the owner, 2026-12-12 (ticket 219)

History: until ticket 219 a few controls had a pressed look of their own and none a pending look; the add-bot, level and remove controls had neither.

## 8. Landing (`/`)

One page for phones and desktops, split at `lg:` (1024px and up): the actions card is 448px wide, and the brand column needs that much room for the wordmark and the fanned cards. Below `lg:` the phone layout stacks, tablets included. Side by side, nothing in the brand column runs past its own width into the actions card: the fanned cards and the wordmark shrink with the column at narrow desktop widths and are full size from 1280px. Brand on the left: the **Onset** wordmark, a one-line tagline and three fanned cards that form a Set, with a caption saying why. The tagline says each player plays on their own screen and a big screen is optional, in the §1 terms. Actions on the right:

- A two-option toggle, **Standard** (selected by default) and **First to 5**, above one **Start a game** button with the sub-line "Play from this screen, then invite the others". Both sit in one form, with no JS: the toggle submits `mode` (`quick` for First to 5). Start a game creates the room in that mode, gives this browser the `host_game` cookie and opens the creator's join page (Join page below). Every room is the same: nothing about a big screen is stored on it.
- **Win by 2 points**: a checkbox that belongs to First to 5, unchecked by default, inside the same form: it submits `win_by_two` (`1` when checked), which the server takes only with First to 5 (§5). It shows only while First to 5 is selected, with no JS (a CSS `:has()` on the checked radio), since it means nothing in a Standard game. A room created with it needs a 2-point lead to win (Win by 2). Its look, and where it sits by the toggle on phones and desktops, come from the design pass.
- **Hide scores until the end**: one checkbox under the toggle, unchecked by default, inside the same form (no JS): it submits `hide_scores` (`1` when checked). A room created with it hides every points number until the game ends (Hide scores). It works with both modes. A plain checkbox rather than a second toggle, since it is an on and off the words already explain; its look comes from the design pass.
- **Show the deck as levels**: a second checkbox right under Hide scores, unchecked by default, in the same form (no JS): it submits `deck_levels` (`1` when checked). A room created with it shows the deck as beginning, middle or end where it showed the number of cards left (Deck levels). It works with both modes and with Hide scores, each of the three options on its own. A plain checkbox, as Hide scores is; its label and look come from the design pass.
- **A bot**: a choice of **No bot** (selected by default), **Easy**, **Medium** or **Hard**, in the same form (no JS): it submits `bot_level`, empty for No bot, which adds none (§5). Start a game then creates the room with one bot at that level already in it (AI opponent, Adding a bot from the landing), so a player alone starts a game against it with one tap on Start a game and one on I'm ready. One bot at most here; more are added on the waiting screen as before. Its look, and where it sits among the toggle and the two checkboxes on phones and desktops, come from the design pass.
- **A logged-in player's last choices**: for a logged-in browser whose User has started a room before, the toggle, Win by 2, the two checkboxes and the bot choice come set as that User last started one, in place of the defaults above (Accounts, Last game options). A guest, and a User who has never started a room, get the defaults.
- **Have a room code?** field plus **Join**. `GET /join?code=` upcases the code and redirects to the room's join page, or back to the landing with "Room not found" under the field, which comes back empty with a red border.

- **The account links** (Accounts, Where an account shows) sit at the top of the page beside the settings button: **Log in** for a guest, **Your stats** and **Log out** for a logged-in browser. History: until ticket 165 an account line under the actions card held them.

On phones the join form comes first, since joining is what phones come here for.

## 8. Big screen (`/games/:code`)

Full screen, built for a TV at 2m, and must also fit a laptop down to 1280px wide, and a tablet or a phone, portrait and landscape (Small windows, below). From 1280×720 up, two columns: the play area (`#board` over `#announcement`) and a 26rem right rail with the room tile (room code and the site address to open, `join_host`, no QR) and the **Players** scoreboard. The room tile is hidden while waiting, since the join hero carries the code, and appears once the game starts without a reload. The join hero holds the only QR on the screen: once play starts, late joining is blocked, so nothing needs one.

**The settings button** (Settings menu) sits at the top right of the screen in every state and every layout, the two columns and the small windows alike, as on the player screen and every other page. How it shares that corner with the rail's room tile, and in the small windows with the deck line, the scoreboard and the right column, comes from the design pass; it never overlaps them, and every fit rule below (the 8-player rail, the play area's Fit, the Small windows' no page scroll) holds with it there. History: until ticket 215 it sat at the bottom right, under the rail, and the rail ended above it.

- **Scoreboard**: rows sorted by score, dot, name, big score. In a Hide scores room the rows run in join order and each score is the placeholder, with a "Scores hidden" note, until the game ends (Hide scores). The claiming player's row turns solid yellow. A locked-out player is greyed with a red **Locked** tag. A player who has forfeited keeps their row, ranked by their frozen score, greyed with a **Forfeited** tag in place of any Locked tag (Forfeit). With 8 players every row shows in full and nothing in the rail runs under the settings button at the top right (above), waiting, playing and ended alike, on laptops down to 1280×720 and 1366×768 as at 1280×800 and 1920×1080: on a screen under 1000px tall the rows and the rail's spacing shrink, the rows as the design system's 1280×800 board draws them, and under 800px tall they shrink again (shorter rows, smaller names and scores, a tighter room tile), the code choosing the sizes. History: until ticket 67 the rail kept its 1080 sizes at every height, so at 1280×800 its last rows ran under the settings button and, in play and once ended, the eighth player's row was cut off the screen; until ticket 71 the 1280×800 sizes held under 800px tall, so at 1366×768 and 1280×720 the last rows still ran under the button or off the screen.
- **Waiting**: a join hero with a 288px QR (smaller on shorter windows: Fit, below) and, under it, a **Join from this computer →** link that opens the join page in a new tab, for someone playing on the same computer as the big screen. A browser holds one player (one `player_token` cookie), so a second player on that computer needs a private window or another browser. Beside the QR, "Scan to join, or open HOST and enter" and the room code at up to 10rem, shrinking with the viewport so it never runs past the play area into the rail. In a Hide scores room the hero also says "Scores are hidden until the game ends" (Hide scores), where the design pass puts it within the Fit rules below. In a Deck levels room it also says "The deck shows as beginning, middle or end" (Deck levels), placed the same way. In a Win by 2 room it also says "First to 5, and a win needs a 2-point lead" (Win by 2), placed the same way; a room may carry all three option lines. The hero's text wraps or shrinks the same way: a room with no game option keeps the hero's text as it is, and only a room with an option line steps its text lines down to make room for it, on 1280×800 and shorter windows and on every other window where the lines at their built sizes would run past the play area (Fit, below; the design system's Screens > Big screen). Player pills with a ✓ once ready, bots included with their bot mark (AI opponent). `#start_button`: **Start game** with "n of m ready" beside it, or disabled with "Need at least 2 players", or with "Need a person to play" when every player is a bot. The **add-bot control** (AI opponent) sits in the waiting state, and each bot's pill carries a **level control** (AI opponent, Changing a bot's level) and a **remove control** (AI opponent, Removing a bot), all shown on every big screen and accepted from the host only, as Start game is.
- **Playing**: "N cards left in the deck" top right; in a Deck levels room the deck level instead, "Deck: beginning", "Deck: middle" or "Deck: end" with the three-step marker beside the words, in the same place and with no number (Deck levels). The card grid (§10). Cards dealt by the last replace get the arrival outline that fades over 3s (§10 `animate-arrive`), in its own color, not green (§11, The result on the board, Arrival outline). While a claim runs, the cards its player has picked wear the yellow border (§11, Everyone else sees the picks, live), then its result's border, green or red (§11, The result on the board).
- **Announcement band**: always 9rem tall from 1280×720 up, shorter only on short windows (Small windows, below), so the grid never jumps. Empty while playing: "Spot a Set? Hit SET! on your screen." Otherwise one tinted panel:
  - Claiming (the caller's color): countdown ring, "Alex is calling SET!". The panel takes the caller's player color (`Player#color`, a bot's included) in place of yellow: the tint, the ring and countdown, the seconds and the name; the other words stay in the neutral text colors. The shades come from the design pass, one per player color and theme, so the name and the seconds hold the text contrast of §10 on the tint for all 8 colors, light yellow, green and teal among them. A color close to a meaning color (a red, green or purple player) does not change what the panel says: the words do. The scoreboard row keeps solid yellow (Scoreboard above).
  - No Set (purple): ring, "Alex called No Set", "Agree on your screen, or find one first", and "n/m agreed".
  - Refused (purple): ring counting the block down, "Alex says there's a Set", "No Set is back when the ring runs out". The name is truncated with an ellipsis so the headline stays within two lines at 1280px wide. Shown for the `NO_SET_TIMEOUT` block after a refusal (§2) while no claim runs (a claim shows the Claiming panel instead), then the empty-band text returns.
  - Correct (green): "Alex found a Set", "+1", for the found Set's 3 seconds (`Game::FOUND_SET_TIME`), then it fades. No cards: the board shows them, bordered green.
  - Wrong / Time's up (red): "Alex · Wrong!" or "Alex · Time's up!", under it the reason with the lockout's real length, 3 or 15 seconds (§2 Round flow), and "−1" when a point was lost (`Claim#penalized`), for `Game::RESULT_TIME`. The reason: "Not a Set" for a wrong claim; for a time's up the picks it held, "2 cards picked, not 3", "1 card picked, not 3" or "No cards picked", so the line says what the red border on the board marks. As in "Not a Set · locked out for 3 seconds". No cards: the board shows the picks, bordered red. A claim started meanwhile takes the band at once with its Claiming panel, as the red border clears.
  - Forfeited (ticket 245): "Alex forfeited", the headline alone, for `Game::RESULT_TIME` from the forfeit, and only where the band would otherwise show the empty-band text: every panel above keeps the band, and the notice takes the rest of its 5 seconds once they end (Forfeit, The notice). A bot never forfeits, so it carries no bot mark. Its look comes from the design pass (`docs/design-system.md`, Forfeit notice): no red, green or purple, which say a claim's result and No Set. It holds 4s and fades over the last 1s (§10 `.forfeit-notice-fade`), the fade run from `forfeited_at`, on the player screen's notice too (§10 Visual system, Animations keep their clock). No number, so a Hide scores room shows it as it is.
  - History: until ticket 185 the Correct and Wrong panels showed the claim's three cards, for 3 seconds, and a Wrong panel held the band through a claim started meanwhile.
  - In a Hide scores room the Correct and Wrong panels carry no "+1" or "−1" while the game runs (Hide scores); every other word stays.
- **Ended**: "Game over", then "Alex wins" or "It's a tie", which a screen reader hears through the screen's live region as the game ends, as it hears "The game has started" as play begins (§8 Views & UX, Announcements). Podium in 2-1-3 order; bars carry the real rank, so a tie reads #1 #1, and only a sole winner gets the ★. **Play again**, which restarts the room at once whatever the player screens have voted. Under it the **Back to the main screen** link (Leaving after the game), shown on every big screen, the host's or not.
- **Fit**: with up to 8 players, their names up to the 20 characters a name may have (§4), the play area keeps everything inside its own box, under the top padding and above the announcement band, waiting and ended alike, on every window from 1280×720 up (1280×720, 1366×768, 1280×800, 1440×900 and 1280×1024 among them, as at 1920×1080), at every height between those too. It holds with any of the option lines on, up to all three, and with the address players really open (`onset.joaotorr.es`), which is wider than a test server's and wraps the hero's lines sooner; small windows (below) hold to the same. On a shorter window the join hero (the QR on its tile, the **Join from this computer →** link, the hero text and the room code), the player pills and `#start_button`, and once ended "Game over", the headline, the podium and **Play again**, shrink with the window's height, the code choosing the sizes; at 1280×800 the hero takes the design system's 1280×800 board sizes where they fit (an 80px room code, 24px and 20px hero text, 24px pills with 16px dots for rooms of up to 6, an 80px Start game). The QR is never under 160px, so a phone still scans it, and the link stays on one line under its tile, no wider than it, whatever the device's sans font: the link's font size is at most its tile's width divided by 13.8, room for a font 15% wider than macOS's (the link measures about 12 times its font size there, 12.7 times in Linux's fallback sans), so the fit goes by the tile's width and never by measuring the text, as the pills' rule below does. Long names do not push the hero under that floor: 8 pills of 20-character names wrap to four rows at 1280px wide, so the pills take the long-name layout the design system draws (Screens > Big screen, Waiting pills). Each pill's width is capped, at half the row under 1080px tall and a third of it from 1080px, so 8 pills take at most four rows, three from 1080px. A room with a bot, on a window 1080px tall or more but under 1440px wide, takes the 820px to 1009px pills instead (half the row, 24px text, 16px dots, 44px pills, 12px gaps, the bot's controls at their 36px size): a third of a 1280px row is about 237px, less than a bot's dot, mark, ✓, level control and remove control take at the 1080 sizes with no name at all (ticket 198). With 7 or 8 players the pills step down by the window's height whatever the names' length: under 820px tall every pill takes the small size (20px text, 14px dots), and from 820px to 1009px the 44px pill with 24px text. The rule goes by the number of players and the window's height, which the page knows without measuring any text, so 8 short names at 1280×800 get 20px pills too. Rooms of up to 6 keep the built pills, under the cap. Where the hero's height steps would leave the pills too little room between the named windows, the code moves the hero's and the pills' steps, keeping the sizes this bullet and the design system name at the named windows. Each pill shows its whole name where that layout fits it; a name that still does not fit truncates with an ellipsis, as the rail's rows do, while the dot, the ✓, the bot mark, the level control and the remove control always show in full. The fit comes first: on a window 1080px tall or more but narrower than about 1770px, a third of the row truncates a bot's name too. On these windows, from 1280×720 up, the winner's name is never cut in the headline: a long one wraps the headline to a second line, and the play area still fits. On small windows it is cut with an ellipsis (Small windows, below). On the ended podium each name takes one line and is cut with an ellipsis where it is wider than its column (14rem, 224px), the bot mark and the points always showing in full, so the podium never grows taller for a long name and the headline above is the one place the whole name shows. The Back to the main screen link (Leaving after the game) is inside this fit too, down to 1280×720 with 8 players and a wrapped headline. At 1920×1080 every size is as built for names of up to 10 characters, but for two gaps on the ended screen: the gap above the podium is 40px and the gap above **Play again** 44px wherever the play area is under 90rem (1440px) wide, which includes every 1920×1080 window (its play area is 1384px) and every narrower one, and 48px and 56px only where it is 90rem or wider; the height steps still shorten both under 1080px tall, as they do the other sizes. History: until ticket 72 the play area kept its 1080 sizes at every height, so with 8 players the waiting hero's top ran off the window at 1280×800 and shorter, as did the ended screen's "Game over" under about 950px tall; until ticket 73 the fit held for names of up to 10 characters only and at the named windows only, so 8 long names pushed the waiting hero off the window at 1280×800 and shorter, and every pill kept the 24px size at 1280×800; until ticket 103 the link's sizes were set by how wide it measured in macOS's font, so with a wider sans (Linux, Windows) it ran past its 288px tile at 1280×1024; until ticket 258 the fit was checked with option lines at 1280×720, 1366×768, 1280×800 and 1920×1080 only, so with 8 long names one line or more pushed the waiting hero past the play area on windows 900px to about 1135px tall and under about 1540px wide, by up to 75px with all three, and two by 3px at 1280×820.
- **Small windows**: a window narrower than 1280px or shorter than 720px, down to 360px on its shorter side (phones from 360×640 and 640×360, the `bin/screens` phones at 375×667, 390×844, 667×375 and 844×390, tablets at 768×1024 and 1024×768, a split laptop window), takes one of two layouts in place of the two columns, chosen by the viewport alone, as the player screen's are: **portrait** (narrower than tall, or square) and **landscape** (wider than tall). Every part the bullets above name stays, in every state: the room tile once play starts, the Players scoreboard with every player's row, the deck line, the board, the announcement band while playing (while waiting and once ended it shows nothing, so on small windows its empty box takes no room and its height goes to the hero, the pills and the podium; triage 205), the waiting hero with its QR, the **Join from this computer →** link and the option lines, the pills with their ✓, bot mark, level and remove controls, the add-bot control, Start game, the ended headline, podium, **Play again** and **Back to the main screen**, and the settings button, at the top right in both layouts (The settings button, above). Where each of the others sits and its sizes come from the design pass (the design system's Screens > Big screen), as the player screen's layouts do: the 26rem rail, the 14rem podium columns, the 288px QR and the 10rem room code are the wide layout's numbers, not floors. What holds everywhere still holds here, with 8 players of 20-character names and 18 cards, waiting, playing and ended: no page scroll, the cards shrinking to fit (§10, Component); nothing overlaps; no line breaks inside a word, so the hero's "Scan to join, or open HOST and enter" wraps between words or shrinks, never one letter per line; a name that does not fit truncates with an ellipsis, as the rail's rows do, the band's included, so each band panel's headline stays within two lines; the QR is never under 160px. The announcement band keeps one fixed height on a window, so the grid never jumps, but steps down on short windows, under 9rem only where the window is under about 500px tall, the design pass naming the steps: the band needs room for its lines and ring, the QR for a phone to scan it. A window under 360px on its shorter side is not designed for. History: until ticket 205 the big screen was decided from 1280×720 up only, and on a phone it overlapped its panels and broke the hero's text one letter per line.

## TV screen (`/tv`)

The **TV screen** (ticket 257) is a second, simpler version of the big screen for smart TV browsers too old for it: `allow_browser versions: :modern` turns them away, and the big screen's CSS and import maps do not work there. It shows a room and controls nothing. The oldest browser it must work on is Chromium 69 (Samsung Internet 3, Tizen 5.5). A TV with a browser the app supports keeps the big screen, but any browser may open the TV screen.

### Getting there

- **`GET /tv`** is the code form, **`GET /tv/:code`** the room's screen and **`GET /tv/:code/state`** the HTML fragment that screen polls. These three and `/clock` are the only routes that skip `allow_browser`
- **The redirect.** A GET page request from an unsupported browser whose user agent contains `SMART-TV`, `SmartTV`, `Tizen` or `Web0S` is redirected instead of getting the 406 page: `/games/:code` to `/tv/:code`, any other page to `/tv`. Every other unsupported browser, and any other request from an old TV, still gets the 406 (§5). A supported browser is never redirected
- **The code form.** The h1 "TV screen", the line "Enter the code of a room. Create one on a phone or computer first.", a **Room code** field, the **Card colors** choice (**Classic**, **Color-blind**) with the current one marked, and a **Show the room** button. It works with a TV remote: a large field, large controls and a visible focus on each. **Room code** takes focus as the page opens, with "Room not found" showing too, as the join page's name field does, so the code can be typed at once. It is a plain GET form to `/tv` and needs no script. The code is stripped and upcased, as `/join` does it. A code that finds a room redirects to `/tv/:code`; a blank or unknown one brings the form back with "Room not found" under the field, the field empty with a red border, as on the landing (§8 Landing), and the card colors choice kept
- **Card colors.** Submitting the form, found room or not, writes the `card_colors` cookie (§10, Palette) with its year, or deletes it for Classic, and `/tv/:code` reads it, Classic without one. A TV redirected to `/tv/:code` that wants to change them opens `/tv` once. The two pages renew the cookie as every page does; the polled state never does
- **A room that is not there.** `/tv/:code` with an unknown code redirects to `/tv` with "Room not found". When the idle cleanup deletes the room while its screen is open (§12), the state answers `404` and the screen goes to `/tv` with the same message
- **Titles** (§8 Views & UX, Page titles and headings): "TV screen · Onset" and "TV screen · Room CODE · Onset", the room's page with a hidden h1 "Room CODE" as on the big screen. Both pages are noindex by default (§8 Search engines)

### What it shows

Everything the big screen shows in the same state (§8 Big screen), with the same words, and nothing a visitor to `/games/:code` could not see. It respects Hide scores, Deck levels and Win by 2 as the big screen does. There is no control and no link on it: no Start game, Play again, add-bot, level or remove control, **Join from this computer →**, **Back to the main screen**, settings button or byline footer.

- **Waiting**: the QR, "Scan to join, or open HOST and enter" with the room code, the room's option lines and the player pills with their ✓ and bot mark. Where Start game stands, one line: "n of m ready" and "Tap I'm ready on your screen to start", or, while the room cannot start, "Need at least 2 players" or "Need a person to play" alone
- **Playing**: the room tile, the scoreboard with its claiming row and its Locked and Forfeited tags, the deck line, the board and the announcement band with every panel. The picks' yellow border, the result's green or red border and the arrival outline show on the cards (§11). Motion is a change of opacity or nothing: the panels and the outline fade as on the big screen, from the moment the server stamped
- **Ended**: "Game over", the headline and the podium, the room tile and the final scoreboard. Where Play again stands, one line: "Tap Play again on your screen", followed once someone has voted by "waiting for n more", n the active players yet to vote, left out when it is 0
- **Starting without a control.** The ready vote starts a room and restarts it. One gap, known and not mentioned on the screen: a person who joined and left without tapping I'm ready still counts as not ready, so the vote never completes. The host then opens **Show on a big screen →** on their own device and presses **Start game**

### How it updates

- **Polling.** The screen asks for `/tv/:code/state` 1 second after the last request finished, each request giving up after 5 seconds, and it carries on after any error. It holds no Action Cable connection and takes no broadcast (§7)
- **Swapped only when changed.** Two requests with no change in the room between them return the same body, byte for byte: the pattern ids are deterministic, unlike the shared card partial's (§10 Component), and the fragment carries the moment a countdown or a fade started and its length, never the time gone by. The screen replaces its content only when the body differs from the last
- **Countdowns and fades** run in the browser from those moments, corrected with `/clock` as on the other screens (§6 Server-side timers), so neither starts again on a swap
- **Lost connection.** The last screen stays. After 3 failed requests in a row a small line, "Reconnecting…", shows until a request succeeds, at the top left in a row of its own that is always there, so it covers nothing and moves nothing. A failure is no connection, a timeout or any answer but `200` and `404`, a `429` included
- **Scripts off**: the page shows the room as it was when it loaded, with the line "This screen needs JavaScript to update." in that same row
- **No live region.** The Announcements of §8 Views & UX stay with the big screen and the player screen

### How it is built and drawn

- **Its own layout**: one plain CSS file and one ES5 script, both served by Propshaft, and the display font's link (§10 Visual system), the system sans standing in where it does not load. No Tailwind, importmap, Turbo, Stimulus or telemetry (§17)
- **Not used in its CSS or script**, since Chromium 69 lacks them: flex `gap`, `aspect-ratio`, `min()`, `max()`, `clamp()`, `inset`, `:is()`, `:where()`, `:has()`, `:focus-visible`, `@layer`, container queries, `oklch()`, `color-mix()`, CSS nesting, `dvh`, optional chaining, `??`, private fields and ES modules. A spec fails when one appears
- **The board is one `<svg>`** with a `viewBox`, each card in a `<g transform="translate(x y)">`, so it scales with no CSS maths, in the big screen's order: 3 rows flowing into columns. The shapes are the shared card partial's own, extracted, never a second copy (§10 Component), and each card keeps its name for a screen reader, in the words of the card colors shown (§10, Text alternative)
- **Dark theme only**, whatever the `theme` cookie says, in the dark theme's colors (§10, Themes)
- **Size.** Landscape only, one layout sized in `vw` and `vh`, inside a margin of 5% of the screen on every side, since a TV may crop its edges. It fits 1920×1080, 1920×980, 1536×780 and 1280×720 with 18 cards and 8 players with 20-character names, in every state, with all three option lines: no page scroll, nothing overlapping, a name that does not fit cut with an ellipsis. The QR is never under 160px. The look comes from the design pass

## 8. Join page (`/games/:code/players/join`)

Portrait. "Joining room" with the code in large type, since the code is what people check. The creator sees the same page after **Start a game**. **Your name** (max 20). **Pick a color**: a 4×2 grid of swatches that select with a ring and a white ✓, no JS: the ring white in the dark theme and `gray-900` in the light theme. Taken colors are faded with the taker's initial. For a screen reader each swatch is a radio named by its place in the preset order, "Color 1" to "Color 8", as the name and colors page names them (Accounts, Name and colors), and a taken one "Color 3, taken by NAME" with the taker's whole name, since its initial and its fade are seen, not heard; the name stays the same whether it is selected, the radio's own state saying that (ticket 147). A keyboard user sees which swatch has the focus as on the name and colors page: the focus outline around a free swatch, inside the ring on the selected one (taken swatches are disabled and never take the focus). A screen reader hears the line under the grid with the group: the hint "Faded colors are taken; each one's letter shows who has it." (ticket 253) while colors are taken, or the color error in its place, and with the color error each free swatch is marked invalid, as **Your name** is with its error (WCAG 2.4.7, 1.3.1, 3.3.1, ticket 237). The first free color, in preset order, comes selected, so a player can join with a name alone. If the chosen color was taken between render and submit, a join at the same moment included (§4, The 8-player cap), the form comes back with the color error and the next free color after it selected (preset order, wrapping); any other re-render keeps the player's free choice. A name already in the room, matched case-insensitively and a join at the same moment included (§4, `Player` Validations), comes back with the name error under **Your name**. With every color taken the room is full: none is selected, the red base error box says "This room is full" and **Join** is disabled. The page does not update live as others join. **Join** sits at the bottom, under the thumb. In the browser that created the room (its `host_game` cookie matches), a **Use this screen as the big screen instead** text link sits under Join and opens the room's big screen `/games/:code` in the same tab; other browsers do not show it. A creator who joins straight in (Accounts, Joining straight in) never sees the page, so never this link: their waiting screen's **Show on a big screen →** opens the big screen in a new tab instead, and their browser holds a player of the room either way (decided by the owner, 2026-12-10, ticket 193). Hosting stays with the browser, which gets the big screen's **Start game** and **Play again**, and on player screens everyone starts and plays again by the ready vote. Joining from the host browser records that player as `host_player_id` (§4) only so their player screen shows the add-bot control and each bot's level and remove controls (AI opponent); it grants nothing else. Field errors show under their field; base errors (game already started) in a red box. Over **Continue as NAME** the box shows only what refuses Continue too (Accounts, Claim profile).

Accounts change the page for a logged-in browser only as Accounts, Where an account shows, Name and colors and Claim profile, say: the account links at the top, the account line under Join, the name prefilled from `User#last_player_name`, the color selected from the User's preferred colors, and, when the User already has a player in the room, **Continue as NAME** in place of the form. A User with a saved name and at least one preferred color does not see the form at all when the join goes through: opening the page joins them and opens their player screen, the creator after **Start a game** included (Accounts, Joining straight in); the page shows only when that join is refused, or for Continue. For a User with preferred colors, the color that comes selected is the first of them still free in the room, in the User's order, and only with none of them free the first free color in preset order; a color taken between render and submit comes back with the first of them still free selected, and only with none free the next free color after it, as above.

## 8. Player screen (`/games/:code/controller`)

Full height, no page scroll. A strip of the player's color across the top, and under it the top row (below). The player screen stands alone (§1): in every playing state it shows the board, the scoreboard and the deck line (the count, or the level in a Deck levels room), so a room needs no big screen. Waiting and game over keep a header with dot, name and score, since their bodies already list every player. In a Hide scores room the header on Waiting has no score slot, dot and name alone, in every layout: the Waiting screen's "Scores are hidden until the game ends" line, with the hidden-score mark beside it, is the one sign there (Hide scores). History: until ticket 216 the header's score on Waiting was the placeholder, so the mark showed twice on one screen, once at the header's right end and once beside that line. Three layouts, chosen by the viewport alone, whatever the input:

- **Portrait** (narrower than tall, under 1024px wide): the scoreboard across the top, the board under it at the full width, then the state's panel, SET! and its pill at the bottom, under the thumb.
- **Landscape** (wider than tall, under 1024px wide): three columns, the board on the left, a 9rem action column, a scores column.
- **Computer** (1024px wide and up, Tailwind `lg:`): a board-sized card grid on the left and a side column with the scoreboard stacked above the state's panel, SET! and its pill, so the board keeps the width.

**Top row**: in every state and every layout, "Room CODE" and the settings button (Settings menu) sit at the top of the screen, under the color strip, the settings button at the top right as on every other page. There is no footer. The code sits just before the button. On Waiting and game over in portrait and computer the two sit at the right end of the header, the score moving to right after the name, so the row adds no height and the body gains the footer's; during play in portrait they make a row of their own above the scoreboard, and in the computer layout a row across the top of the screen; in landscape they sit at the top of the right-hand column, so the board and the action column keep their height. The row never takes more height than the footer had, so the no-page-scroll windows below still hold with 8 players and 18 cards. Its sizes come from the design pass (`docs/design-system.md`, Shared: Rules added in v24). History: until ticket 214 "Room CODE" and the settings button sat in a footer at the bottom of the screen, in the computer layout during play directly under the deck line.

Shared by all three during play:

- **Scoreboard**: every player in score order, ties in join order, each a dot, the name (truncated) and the score. In a Hide scores room the order is join order and each score the placeholder, with a "Scores hidden" note, until the game ends (Hide scores). The claiming player's entry turns solid yellow and a locked-out player's is greyed with a red **Locked** tag, as on the big screen, and a forfeited player's greyed with the **Forfeited** tag (Forfeit). The player's own entry has a surface tint, as in the game over standings. Portrait fits 8 players in at most two rows.
- **Deck**: "N cards left in the deck" under the board, centred on it; in a Deck levels room "Deck: beginning", "Deck: middle" or "Deck: end" with the three-step marker, in the same place and every layout, with no number (Deck levels). Nothing sits under it: the room code is in the top row (above).
- **Board**: cards dealt by the last replace get the arrival outline that fades over 3s (§10 `animate-arrive`), in every state that shows the board. The board is read-only in every state but idle, the No Set countdown (for a player not locked out) and claiming (mine): wherever SET! can be called, a card tap calls it too (state 2). While a claim runs, its picks wear the yellow border, on the claimer's own screen (state 3) as on every other (state 4, §11, Everyone else sees the picks, live), and once it resolves its result's border, green or red, on every player screen (§11, The result on the board).
- Other players' wrong claims and time's ups show on the scoreboard (their Locked tag and score) and as the red border on their picks, with no banner or panel.
- With 8 players and 18 cards there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640 computer, in every state: the cards shrink to fit.

**Forfeit**: during play every person's player screen carries a **Forfeit** control, with a confirm step, and after forfeiting the screen shows the **Forfeited** state in place of SET! and the pill slot (Forfeit). When another player forfeits and the game goes on, the status slot shows the forfeit notice, "Alex forfeited" with their dot, for 5 seconds where it would otherwise be empty (idle, and a forfeited player's screen with nothing running), in every layout (Forfeit, The notice); SET! and the pill slot stay as they are under it. Its look comes from the design pass.

SET! sits in the same fixed slot across idle, locked out, someone else claiming and the No Set countdown, so the thumb never has to move. The pill slot under it holds the state's secondary action: **No Set** or **I agree, no Set**, with **There's a Set** (the refusal) beside it while the player may refuse.

1. **Waiting**: "You're in", the roster with "you" and ✓ marks, then **I'm ready** (the ready vote, §5 `POST /games/:code/ready`). Once voted: "Ready ✓ · waiting for n more", n counting people only, since a bot is always ready. In a Hide scores room the screen also says "Scores are hidden until the game ends" (Hide scores). In a Deck levels room it also says "The deck shows as beginning, middle or end" (Deck levels). In a Win by 2 room it also says "First to 5, and a win needs a 2-point lead" (Win by 2). Alone in the room, a player cannot vote: "Waiting for more players to join…" takes the place of I'm ready, so the voted line never reads "waiting for 0 more". A bot in the room counts as a player here, so a person with a bot can vote and play (AI opponent). Bots sit in the roster with their bot mark and no ✓: a bot is always ready (AI opponent, Ready at once), so its ✓ would never change, while a person's ✓ shows who the room still waits for. A screen reader hears the room's size as it changes and, once voted, the voted line, and "The game has started" as play begins (§8 Views & UX, Announcements).

   The **roster** lists one player per row, one under another, in every layout, so the count is plain at a glance. Each row starts with its number, then the dot, the name, "you" on the player's own row, the bot mark on a bot and, on a person's row, the ✓ once ready (and on the host's screen a bot's level and remove controls). A bot's row has no ✓ (above). The rows run in join order, bots included, numbered 1 to n down the list: a player leaving or a bot removed renumbers the rest, so the last number is always the number of players in the room. Where the window has no room for every row beside the rest of the waiting screen, the roster scrolls inside itself, never the page, as the game over standings do; the rows scroll, while "You're in", the add-bot control, the invite and I'm ready stay on screen. History: until ticket 212 the roster had two columns and no numbers, so on a wide window two players shared one line; until ticket 217 a bot's row carried a ✓ too, which never changed.

   On the host's own player screen (the player who joined from the host browser, §4 `host_player_id`) the waiting screen also carries the **add-bot control** (AI opponent), and each bot in the roster a **level control** (AI opponent, Changing a bot's level) and a **remove control** (AI opponent, Removing a bot). Other player screens show the bots, not the controls.

   Every player's waiting screen also carries the **invite**, so anyone in the room can bring in the next player; it goes once play starts, since late joining stays blocked, remote players included:
   - The room code in large type, with "or open HOST and enter the code" (`join_host`), as on the big screen.
   - **Copy link**: copies the join page URL (`/games/:code/players/join`, the URL the big screen QR encodes) and reads "Copied ✓" for 2s. Where the browser has the Web Share API and a touch screen (`pointer: coarse`), it reads **Share link** and opens the native share sheet with that URL and "Room CODE" instead. A cancelled share changes nothing; a failed copy reads "Couldn't copy" for 2s, the code and host staying on screen to share by hand. A screen reader hears "Link copied" or "Couldn't copy the link" from the screen's live region (§8 Views & UX, Announcements).
   - **The QR on screen**: in the computer layout (1024px wide and up), on a window tall enough for it, the invite shows the join URL's QR on its white tile (§10, QR codes) above the room code, with no tap, so a phone beside the computer scans it straight away. Its size comes from the design pass, never under 160px, the floor the big screen keeps so a phone still scans it. The height from which it shows is one the design pass names, chosen by the window's size alone, as the layouts are, never by measuring the page: below it the computer layout keeps Show QR, as the 1024×640 window does, where the waiting screen has no room for a QR. Where the QR is on screen there is no Show QR button and no sheet: the QR already shows, and it sends no event, since nothing is tapped. History: until ticket 213 the QR showed only behind Show QR in every layout, so the computer layout's invite panel stood mostly empty.
   - **Show QR**: in portrait, in landscape and in the computer layout below the height above, opens a sheet over the player screen with the join URL's QR on a white tile, as large as fits up to 18rem, the room code under it and **Done** to close it. The QR stays behind this tap there so the waiting screen fits without it: a phone, which is what scans, rarely needs its own QR on screen. Any room update (someone joins or votes) re-renders `#controller_status` and closes the sheet; one tap reopens it.
   - **Show on a big screen →**: a text link that opens the room's big screen `/games/:code` in a new tab, as **Join from this computer →** does, so the player screen stays open.

   With 8 players and the invite, and on the host's screen the add-bot control, the level controls and the remove controls, there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640, the roster scrolling inside itself where its 8 rows do not fit (the roster, above). The on-screen QR (above) never adds a page scroll or makes the roster scroll where it would not without it: a window with no room for it keeps Show QR. The exact layout, at which windows the roster scrolls and from which height the QR shows, come from the design pass.
2. **Idle**: round blue **SET!** with a halo, a purple **No Set** pill under it. During the block after a refusal (§2), No Set is disabled and shows the seconds left ("No Set in 12 s"), the status slot reads "Alex says there's a Set" ("You say there's a Set" on the refuser's own screen, with their own dot) and SET! stays as it is; the pill comes back on its own when the block ends. Once the block ends the refusal stays used until the board changes: No Set works again, but a call on this board cannot be refused. Tapping a card on the board, in every layout, calls SET! and, once the claim is this player's, starts it with that card selected. A card tap is the same request as SET! (`POST /games/:code/claims`), sent from the tap, so it reaches the server as soon as a SET! tap made at that moment would. Only the first tap counts until the screen changes, or until its request fails (no connection, `429`, §8 Views & UX, Tap feedback): then the board is given back and the next card tap calls SET! again, as SET! itself is given back. If someone else wins the race the tap does nothing, and it never selects a card in a later claim. Accepted risk: a stray tap starts a 15-second claim and can cost −1, the same as a stray SET!.
3. **Claiming (mine)**: a solid yellow bar with the countdown ring, "Your SET!", a hint line and an n/3 count, and the **Submit** pill in the pill slot, in every layout. Portrait puts the bar in the status slot above a tray of three slots, which fill as cards are tapped, in place of SET!; landscape and computer show the bar as one block in place of the panel and SET!. The hint follows the picks: "Tap 3 cards" at 0, 1 and 2 picks, "Tap Submit" at 3, "Judging…" from the Submit tap until the claim resolves. It says "Tap" in every layout, since the layout is chosen by the viewport, not the input. No Set is not offered during the player's own claim. The player's own picks wear the yellow border, as every other screen shows them (§10 Palette; §11, Everyone else sees the picks, live). A claim started by tapping a card opens with that card picked (1/3) if it is still on the board. Tap a card to pick it, tap again to unpick, up to three; three picks stay changeable until Submit is tapped or the time runs out. Submit is shown disabled below three picks and enabled at exactly three, whatever pick request is still in flight, in its fixed slot as SET! keeps its own. Tapping it sends the three picks and the server judges them at once (§11): correct or wrong, announced on every screen exactly as a claim judged at expiry (state 7, or state 6). From the tap the screen is frozen, Submit reading "Submitted" (its own look, never the pending look, §8 Views & UX, Tap feedback), until the broadcast that resolves the claim replaces it; a request that never reaches the server gives the screen back at 3/3 with no further cue, and the player taps again (§11). A redraw of the screen during the claim (any room update, §7) shows the picks again, tray and count included, the latest ones even with a pick still on its way to the server (§11).
4. **Someone else claiming**: caller's dot and name, "is calling SET!", a ring around the disabled SET! with the seconds inside. No Set disabled. The status panel and the ring around SET! take the caller's player color (`Player#color`, a bot's included) in place of yellow, as the big screen's Claiming panel does (§8 Big screen, Announcement band): the panel's tint, its border and its name, and the SET! ring's progress (the panel has no ring of its own: the SET! ring is the screen's one countdown, seconds inside); the other words stay in the neutral text colors, and the shades come from the design pass, per player color and theme, at the contrast of §10. The board shows the caller's picks live: each picked card wears the yellow border, from their first pick until the claim resolves (§11, Everyone else sees the picks, live). The scoreboard entry keeps solid yellow, so the one sign of whose entry is claiming stays the same everywhere.
5. **No Set countdown**: a purple status panel (ring, "No Set called by Alex", n/m agreed in every layout) above the round blue **SET!**, which cancels the call, and a purple **I agree, no Set** pill under SET!. A player who may refuse (§4 `can_refuse_no_set?`: not the caller, has not agreed, and no refusal used on this board) also gets **There's a Set**, the refusal, in the pill slot; how the two pills share it comes from the design pass. After agreeing, or for the caller, the pill slot shows "You agreed · waiting for n more". A card tap on the board calls SET! here too, as on idle (state 2), for every player who may call SET!, the caller and those who agreed included: it cancels the call and starts the claim with that card selected. History: until ticket 240 the board was read-only during the countdown, so a card tap there did nothing while SET! worked, and a player who tapped a card lost the claim to one who tapped SET! after them. Locked out, the No Set panel keeps the status slot, the board stays read-only and SET! shows the lockout countdown as in state 6 (ring, seconds, "Locked"); the refusal stays available. A refusal returns every screen to idle with No Set blocked (state 2).
6. **Locked out** (after a wrong claim or a timeout): the panel tints red and shakes once, or holds still under reduced motion (Views & UX, Reduced motion). "Wrong! −1" or "Time's up! −1" when the claim cost a point (`Claim#penalized`, §4), else "Wrong!" or "Time's up!" alone, as the big screen shows "−1" only then; in a Hide scores room never "−1" while the game runs (Hide scores). SET! becomes the lockout countdown with "Locked", counting the lockout's own length (`Player#lockout_seconds`): 3 seconds when the player lost a point, else 15, the claim ring's length. The pill slot keeps the idle secondary action, **No Set**, enabled: lockout only blocks SET! (§2 Edge cases). Locked out during the block after a refusal, the refused panel takes the status slot (state 2), SET! keeps its lockout countdown and the pill is the blocked No Set.
7. **Set found**: for the found Set's 3 seconds (`Game::FOUND_SET_TIME`, §2 Round flow) the three cards stay where they are on the board, bordered green, the board read-only. The status slot shows a green panel, "Alex found a Set" and "+1" ("You found a Set" on the finder's own screen, with their own dot), with no cards, since the board shows them; in a Hide scores room no "+1" (Hide scores). A screen reader reads it out through the screen's live region (§8 Views & UX, Announcements). SET! is disabled with no ring and the pill slot's No Set disabled, for everyone: a locked-out player's SET! keeps its lockout countdown (state 6). Then the deal replaces the three cards, which get the arrival outline, and the screen goes back to idle, or to game over when the deal ends the room. Nothing covers the board, in any layout. History: until ticket 185 a banner across the top of the screen, over the board's top in portrait, showed the cards, the name and "+1" for 3 seconds while play went on under it.
8. **Game over**: the player's rank ("2nd"), "of N players · P points", the winner line ("★ Alex wins with 9", "★ You win with 9" when the player is the sole winner, or "★ Tied for first at 9"), which a screen reader hears after "Game over" as the screen opens on it (§8 Views & UX, Announcements), the standings, then a green **Play again** button, the ready vote (§5 `POST /games/:code/ready`). Once voted: "Ready ✓ · waiting for n more", n being the active players who have not voted, which a screen reader hears as "Ready, waiting for n more" at the vote and at each further vote that changes n (§8 Views & UX, Announcements). Under Play again, whether or not the player has voted, the **Back to the main screen** link (Leaving after the game). The room restarts with the same mode, fresh deck and zero scores once every active player has voted, straight into play. Accepted risk: active means seen in the last 30s and only a player's own requests refresh it, so after 30s on this screen the first tap may restart the room alone.

   The standings list every player in the room, as many as "of N players" counts, one compact row each: rank, dot, name and score. Rows run by score, ties in join order, and tied players share a rank ("1, 1, 3"), as on the big screen podium. No ★, Locked tag or ready marks in the rows: the winner line carries the ★. A player who forfeited keeps the **Forfeited** tag on their row, ranked by their frozen score (Forfeit). Names truncate with an ellipsis. The player's own row is highlighted with a surface tint, not a color from the §10 meaning table, and says "you" after the name, as the waiting roster does. The rank is the shared one on a tie, a plain ordinal ("1st", never "=1st"): the winner line and the standings already say who tied. Portrait stacks everything; landscape and computer put the rank, the winner line and Play again in a left column and the standings on the right. With 8 players, one per preset color, the screen keeps no page scroll at 375×667 portrait, 667×375 landscape and 1024×640 computer. On a shorter screen the list scrolls inside itself, never the page. The **Back to the main screen** link keeps its full touch target (44px) in every layout, and in portrait all 8 rows show at 375×667. On a portrait screen too short for that, the 12px gap above the Play again block gives first, shrinking to nothing, and only then does the list scroll inside itself, never the link or the page. Landscape and computer have no such gap: their standings are a column of their own.

Stimulus: `card-selection` (picks sent to the server, tray, count, Submit), `countdown` (every ring and seconds display) and `invite` (shares or copies the invite link, opens the QR sheet), its attributes listed in §7.

## 8. Byline footer

A small muted footer, the same across all of joaotorr.es's apps, so its look and behaviour follow that shared design rather than this spec's palette. It must stay quiet and never compete with the Onset wordmark.

- **Where**: after `main` on the landing, How to play, the stats page, the join page and the form pages (the login steps, the login link page, the name and colors page and the delete account page, Accounts), centred in the content-page box (Views & UX, Width: the gutter wrapper and the 944px box) on all of them, so on How to play it lines up with the content; on the landing and the join page the centred line looks as it did. On the page's own ground, `gray-950` in the dark theme (§10, Themes). Nothing between it and `main`; below it 16px or the bottom safe area, whichever is bigger. It fits inside the first screen: the page is a viewport-tall column in which `main` grows and the footer comes last, so when the content fits the screen the footer sits at the bottom edge and the page does not scroll, and when the content is taller the footer follows it. The footer never overlaps content. The landing's centred content and the join page's Join button therefore sit above the footer, not at the bottom of the window. The big screen and the player screen have none: they are full-screen views with no page scroll. Static error pages and emails have none.
- **What**: "by joaotorr.es", one link to https://joaotorr.es that opens in a new tab, so the player keeps their place. A hidden "(Opens in a new tab)" completes the accessible name; the coloured copies of the domain are hidden from screen readers so it is read once. English only, like the rest of the app.
- **At rest**: `gray-400`, 14px, weight 500, the body font, with one continuous 1px red underline under the whole phrase. The link is 44px tall for touch.
- **Hover (devices with hover) or keyboard focus**: "by" and the underline stay as they are. Over 1s the dot hops up and lands with a small bounce, turning gold, while "joaotorr" fades to a green to blue gradient and "es" to a red, gold, red stripe. It stays coloured until the next page load; hovering again replays the hop. Reduced motion: no hop, the colours still fade in. Keyboard focus adds a 2px `blue-500` outline.
- **Logo colours**: the dark values in the dark theme: green `#22C35E`, blue `#5B8CFF`, red `#FF4F5E`, gold `#FFD21F`. The light values in the light theme: `#009C3B`, `#002776`, `#C60B1E`, `#E08A00`, the ones on `:root`. The at-rest `gray-400` text and the red underline take the light theme's shades from the design pass, at the same contrast.

## 8. Settings menu

One menu for the choices a player makes about how Onset looks on their browser, and, logged in, the way to the account's name and colors, on every page the app renders: the landing, How to play, the join page, the form pages and the stats page (Accounts), the big screen and the player screen. It holds two options, each with the current choice marked:

- **Theme** (§10, Themes): **Match device**, **Light** and **Dark**, Match device until the player picks
- **Card colors** (§10, Palette): **Classic** and **Color-blind**, Classic until the player picks

Later options join it the same way.

- **Name and colors**: for a logged-in browser, under the two options, a **Name and colors** link to the name and colors page (`/account/edit?return_to=`, Accounts, Name and colors), whose return address is the page it was pressed on, its own GET address as the **Log in** link takes it (Accounts, Where an account shows). It is a link, not an option: nothing about it is stored per browser, and it sends no event. On the landing, How to play, the join page, the stats page and the delete account page; not on the big screen or the player screen, which show nothing of accounts, nor on the name and colors page itself, nor for a guest. A change applies from the next join: a Player already in a room keeps its name and color. Asked for by the owner, 2026-12-10 (ticket 193)
- **Opening it**: a settings button with the accessible name "Settings", always in the same place on a screen. On the pages that carry the account links (Accounts, Where an account shows), they sit beside it. Where it sits on each screen and how the menu opens (a sheet, a popover) comes from the design pass, but for two: on the player screen it sits at the top right, in the top row (§8, Player screen), as on the pages with account links; on the big screen it sits at the top right too, in every state and layout, the two columns and the small windows alike (§8, Big screen). History: until ticket 215 the big screen's sat at the bottom right, under the rail. It never moves SET!, the pill slot or the board, and it keeps the player screen's and the big screen's no-page-scroll rules (§8, Player screen; §10 Component)
- **Picking** applies the option at once (§10, Themes and Palette) and leaves the menu open, so the player sees the result. It does not wait for the server: the settings menu's Stimulus controller writes the cookies and changes the page at once, then tells the server (The year, below). Each option is a native radio group, so the arrow keys move and pick in one step, as radios do: arrowing from Match device to Dark picks Light on the way, and each step applies its choice and sends its event, as a tap would
- **The year**: Safari keeps a cookie a page's script writes for 7 days only, and the player screen and the big screen load no page again once open (§10, Themes), so after a pick the controller also sends one small background request, `POST /display_preferences` (§5), carrying both picks as the page then shows them (`theme`: `device`, `light` or `dark`; `card_colors`: `classic` or `colorblind`). The server answers `204` with each cookie a year long, or deleted for Match device and Classic, so the year counts from the pick, wherever it was made. The request never delays the pick: the page changes and the cookies are written first, and a pick made with no connection works as ever. One request is out at a time: a pick made while one is out goes when it returns, carrying the picks as they are then, so the last answer sent is for the last pick. When a request fails (no connection, `422`, `429`, any other answer), the controller writes both cookies again from the picks the page shows, so a slow answer for an older pick never leaves an older one in a cookie; the pick then lasts until the next page load renews it, or 7 days on Safari. It sends no event of its own: the pick's event stands (Telemetry below)
- **The current choice**: with no `theme` cookie, Match device is the selected Theme option. The menu never says which theme the device resolved to: the page shows it
- **Closing it**: Escape, a tap outside it or its close button. A tap outside only closes the menu and never reaches what it lands on, so it cannot press SET!, pick a card or follow a link: a stray SET! costs a point. Escape and the close button return focus to the settings button; a tap outside leaves focus where it was. Leaving the page closes it too, so Back or Forward to that page shows it closed
- **The game carries on under it**: an open menu never pauses play. Broadcasts keep updating the board, the scores and the status panel, and the menu stays open. On the player screen it opens below its button at the top right and covers part of the board, or of the Waiting and game over body, until it is closed; in portrait during play it ends above SET!, so SET! stays in view, and a tap on SET! or on anything else outside the menu only closes it (Closing it). History: until ticket 214 the menu opened above a button at the bottom of the screen and covered SET! on the portrait player screen
- **Outside every broadcast target**: the menu and its button sit outside the regions Turbo Streams replace (§7, Hooks), so a room update never closes it or resets it, unlike the QR sheet inside `#controller_status`
- **Telemetry**: picking a theme sends `theme_changed`, picking card colors `card_colors_changed` (§17, Custom events)

## 8. Search engines

- **Public**: the landing (`/`) and How to play (`/how-to-play`), the pages meant to be found in search. Each carries a canonical link to its production URL without a query, so `/how-to-play?game=` folds into `/how-to-play`. English only, so no hreflang. `/sitemap.xml` lists the two, and `/robots.txt` allows everything and points to it, because a crawler cannot see the noindex on a page robots.txt blocks.
- **Everything else is noindex by default**, through an `X-Robots-Tag` header: the big screen, the join and player screens, `/join` and anything added later. A new public page has to opt out explicitly and be added to the sitemap.

---

## 11. Selection submission UX (decision)

A claim is judged when the claiming player submits exactly three picks, or when its 15 seconds run out, whichever comes first. Every tap on the board picks or unpicks a card, up to three, and sends the current picks to the server at once (`PATCH /games/:code/claims/:id`, §5): one request at a time, each carrying the whole selection, so a quick sequence of taps arrives in order. The server stores them on the claim while it is the room's current claim (`Claim#card_ids`, §6 Key invariants) and shows them to every other screen as they change (Everyone else sees the picks, live, below).

**Submit** (`POST /games/:code/claims/:id/submit`, §5) is an explicit tap, enabled only at three picks. Its request carries the whole selection, and the server judges that selection, not the picks it stored earlier: it validates three distinct board cards, writes them to `Claim#card_ids` and resolves the claim under the game lock, correct or wrong (§2, Round flow), with the same broadcasts as at expiry. The submit therefore never waits for an earlier pick request to land, which is what made the v1 auto-submit race a mid-claim redraw. A submit that arrives once the claim is no longer the room's current claim (§6 Key invariants: the timer got there first, a second tap, or the claim was left by an earlier game) changes nothing and answers 204 (§7); a pick that lands then is ignored the same way. **The timer stays as the fallback**: `ExpireClaimJob` judges the picks it finds when the claim is still the room's current claim (§2, Round flow; §6 Key invariants): three that form a Set score as a correct Set, three that do not as a wrong Set, fewer than three as time's up. A tap still in flight at expiry is lost. Client timers stay display-only (§6).

On the player screen each tap also copies the card into the portrait tray's next free slot and updates the n/3 count. The board never dims and three picks stay changeable until Submit is tapped or the time runs out. Submit is rendered disabled and the controller enables it at exactly three picks; on the tap it sends the submit at once, whatever pick request is in flight, and freezes the screen (no pick, no second submit) until the resolving broadcast replaces it. The freeze is lifted only when the request fails to reach the server, so the player can tap again; a response of any kind leaves the screen to the broadcast, or to the timer. The picks are server state, so a redraw of the player screen mid-claim (a room update, §7) renders the picked cards picked and the controller continues from them, refilling the tray and the count. A pick can still be on its way when the redraw lands, so the page also keeps the latest picks of the current claim in memory, and the one-at-a-time sending with them: a redrawn screen shows those latest picks rather than the rendered ones, and the pick that is sent next is the selection the screen shows. After a page reload the memory is gone and the rendered picks are the picks. The pick and submit requests are `fetch` calls carrying the page's CSRF token, not form submits, so they do not depend on `form.requestSubmit`.

**Everyone else sees the picks, live** (ticket 104). While a claim runs its picks are public to the room: the big screen and every player screen but the claimer's show the cards the claimer has picked, each wearing the yellow border, the claim-in-progress color (§10), so the room sees what is being tried; who is trying it the announcement says, in the claimer's color (§8). The claimer's own screen shows its picks with the same border. Until ticket 185 the ring was in the claimer's color (`Player#color`) and the claimer's own screen kept a blue selected ring.

- **When it shows.** From the first pick the server stores. A claim a tap started (§8, Player screen, Idle) opens with no picks on the other screens, as its start broadcast carries none, and that card's border follows with the first pick request. A pick or an unpick moves the borders at once. The three picks stay shown through Submit, until the claim resolves. A bot's claim opens already holding its three cards (How a bot plays), so they show from the broadcast that opens it, for its 2 seconds, as a person's picks do
- **When it clears.** With the claim: found, wrong or time's up, the claim stops being the room's current one (§6 Key invariants) and the yellow border turns into the result's, on the same cards (The result on the board, below), while the rest of the result shows as before (the lockout, the band, then the arrival outline)
- **What broadcasts.** A pick request that changes the stored picks, and a bot's claim opening, redraws the big screen's `#board` and the `#controller_status` of every player but the claimer, and nothing else: no scoreboard, no announcement, no per-bot render (§7). A request that changes nothing (the same picks, an invalid selection, a claim no longer current, `429`) broadcasts nothing. Each of those regions carries the claim's `updated_at` in its version (§7, Screens ignore broadcasts older than what they show), so two pick broadcasts delivered out of order never leave a screen on the older picks. A screen opened or redrawn for any other reason mid-claim shows the stored picks in the same way, from the server's state
- **The claimer's own screen** keeps its tray, n/3 count and hint (§8, Player screen, state 3), its picks wearing the same yellow border (§10 Palette). It takes no pick broadcast, since it already holds its picks and a redraw of it would race the picks it has in flight
- **What it looks like.** A yellow border on each picked card, on the card's wrapper, so the card, its shapes and its colors are never restyled (§10 Component). The cards stay where they are and keep their size: a pick never moves or shrinks the board. It is a visual mark only: the call is announced by name already (§8), and a screen reader reads no per-card state for another player's picks (the claimer's own cards keep `aria-pressed`, §7). The border's exact form, and how it reads apart from the green and red result borders, the arrival outline and the card's edge, in both themes and both card palettes, comes from the design pass
- **Privacy.** The picks are game state, not personal data, and a room already sees every claim's player and result. The room sees a claimer's picks while the claim runs, and everyone else is locked out of calling SET! meanwhile (§6), so seeing them gives no advantage; they are never stored beyond the `Claim` record (§4), as before

**The result on the board** (ticket 185). A claim's result shows on its picks, where the room was already looking, in place of a banner over the board: the yellow border turns green for a found Set and red for a wrong claim or a time's up, on the big screen and every player screen, the claimer's own included, for `Game::FOUND_SET_TIME` (3 seconds) for a found Set and `Game::RESULT_TIME` (5 seconds) for a wrong claim or a time's up (`flash_claim_id`, §4).

- **Found Set (green).** The three cards stay on the board with the green border for the 3 seconds, the board frozen, and then the deal replaces them in their own slots, no other card moving (§2 Round flow); the new cards get the arrival outline, for 3 seconds from the deal (Arrival outline, below). On a 15 or 18-card board the three cards go with no replacements, at the same moment. The Set that ends the game (the deck emptied, or `QUICK_WIN_SCORE` reached) shows its 3 seconds too, and game over follows
- **Wrong or time's up (red).** The picks stay on the board, as every card does, with the red border: the three of a wrong Set, the 1 or 2 a time's up holds, nothing when it holds none. Play is open at once, as before (§2 Round flow): a red-bordered card is an ordinary card, which anyone may claim and pick. The red border clears when `Game::RESULT_TIME`'s 5 seconds end or the next claim starts, whichever is first, so the yellow border of a new claim never sits beside an old red one
- **Nothing covers the board.** The player screen has no found-set banner (§8, Player screen, state 7), and the big screen's band panels carry no cards (§8, Big screen, Announcement band): the words, who found it and "+1" or the reason and "−1", stay in the status slot and the band
- **What broadcasts.** Nothing new: the claim's resolution and `ClearClaimFlashJob` are room updates (§7), so the borders come and go with them. A screen opened mid-showing draws them from `flash_claim_id`
- **Arrival outline** (ticket 244). The cards a deal brings, after a found Set and after a No Set draw alike (`Game#last_dealt`), wear the arrival outline on the big screen and every player screen for 3 seconds from the deal (§10 `animate-arrive`), its form and timing as before. Its color is its own: a found Set's three cards wear the green border right before the new cards take their slots, so a green outline made the new cards read as one more found Set. It is none of the claim borders' yellow, green or red, nor any other color the meaning table gives a meaning (§10 Visual system), and it holds at least 3:1 against the page in both themes, as the green did. The shade, in each theme, comes from the design pass. History: until ticket 244 the outline was green (`green-400`, `green-600` in light), told apart from the green result border only by its form and its time

History: until ticket 104 the picks were private to the claiming player and the server broadcast nothing on a pick. v1 auto-submitted 250 ms after the third tap, the board dimmed during the delay. Dropped (ticket 19): the third tap was seen not to submit on a phone, and judging only at the timeout removed the submit step and its race with a mid-claim redraw. That left every claim, a correct one included, waiting out the full 15 seconds, so ticket 37 brought a submit back as an explicit button whose request carries the whole selection: it cannot miss like the third tap did, and it does not depend on the pick requests, so the race is gone too.

---

## AI opponent

A **bot** is a player Onset plays itself (`GLOSSARY.md`), so a room can play with fewer people, a single person included. The host adds bots while the room is waiting, and each plays by the same claim rules as a person: first to reach the server wins (§6). User-facing text says "bot".

### Adding a bot

- **Who**: the host, the browser holding the room's `host_game` cookie, from the big screen's waiting state and from the host's own player screen while waiting (§8). `POST /games/:code/bots` (§5) checks the cookie, as Start game does. A first bot can also come with the room, from the landing (Adding a bot from the landing below)
- **When**: only while the room is waiting; once play starts the control goes, as late joining is blocked. Bots stay in the room for Play again, their scores reset with everyone's
- **Levels**: **Easy**, **Medium** and **Hard**, one button each in the **add-bot control**. One tap adds one bot at that level, so three bots take three taps, or three presses of Enter, since the focused button keeps the focus through the redraw (§7, Hooks: Keyboard focus survives a redraw); there is no level picker to open or close, and no bot shows while the add is on its way: the tapped button takes the pending look meanwhile (§8 Views & UX, Tap feedback) and the broadcast shows the bot (§7). A room may hold several bots, of any levels, up to its eight colors. With every color taken the three buttons are disabled, as Join is on a full room, with the reason "Room full" beside them
- **Accessible names**: the control is a group named "Add a bot", its buttons "Add Easy bot", "Add Medium bot" and "Add Hard bot", the visible level word inside each name. Disabled, the buttons point to the "Room full" reason with `aria-describedby`
- **Name and color**: "Easy bot", "Medium bot", "Hard bot"; a second bot at the same level is "Easy bot 2", and so on, so names stay unique (§4). A new bot takes the lowest free name of its level, matched case-insensitively as §4 matches names, so after a removal (Removing a bot) "Easy bot" is used again before "Easy bot 3", and a name a person already took ("easy bot") is skipped. The first free color in preset order, as the join page selects one
- **Ready at once**: a bot counts as voted in the ready vote from the moment it joins, so its ✓ shows at once on the big screen's pills; the player screen's roster gives a bot no ✓, since it never changes (§8 Player screen, Waiting). A room starts with at least 2 players, bots included, and at least one person: the ready vote starts it when every person has voted, and the big screen's Start game is disabled while every player is a bot, since nobody could call No Set or vote to play again
- **Shown everywhere a player is**: the waiting roster and pills, both scoreboards, the standings, the podium and the announcements ("Easy bot is calling SET!", "Easy bot found a Set", "Easy bot wins"), with a bot mark beside the name. The mark is not decoration: it reads "bot" to a screen reader (`role="img"`, `aria-label="bot"`), so "Easy bot, bot" is heard in every list, pill, row and announcement, and a person who named themselves "Easy bot" still reads apart from a bot. The control's look, where it sits on each screen and the bot mark come from the design pass
- **Telemetry**: each tap sends `bot_added` with its level (§17)

### Adding a bot from the landing

The landing's **A bot** choice (§8 Landing) starts a room with one bot already in it. Asked for by the owner, 2026-12-10 (ticket 194).

- **How**: `POST /games` with `bot_level` `easy`, `medium` or `hard` (§5) adds one bot at that level in the request that creates the room, after the room and before the creator joins, as an add-bot tap would add it: the same name ("Easy bot"), ready at once, shown on every screen with its bot mark. The browser is the host from that same request, so the bot is the host's like any other: its level control and remove control show on the big screen and the host's player screen (Changing a bot's level, Removing a bot below). Any other `bot_level`, or none, adds no bot, as an unknown `mode` is Standard. A room has 8 free colors when it is created, so the add is never refused for a full room
- **Its color**: the first free color in preset order that is not one of the creating User's preferred colors (Accounts, Name and colors), so a logged-in creator who joins straight in (Accounts, Joining straight in) still gets their first preferred color; for a guest, or a User with none, the first preset color. The creator's join page then shows the bot's color taken, as any taken color, and selects the first free one
- **Telemetry**: no `bot_added`, which is the add-bot control's tap. `game_created` carries `bot_level`, `none` when no bot was added (§17)
- **Remembered**: a logged-in player's choice here is kept with their other last game options and comes back set on their next landing (Accounts, Last game options; ticket 196). Only this choice is: bots added, changed or removed on the waiting screen are not

### Changing a bot's level

The host changes a waiting bot's level in place with the **level control** on the bot. Asked for by the owner, 2026-12-10 (ticket 194), over removing the bot and adding one at the new level.

- **Who and where**: the host, as for adding one (`host_game` cookie), with the level control on each bot beside its remove control: its pill on the big screen's waiting state and its row in the waiting roster of the host's own player screen (§8). On every bot, whether it was added from the landing or by the add-bot control. `PATCH /games/:code/bots/:id` (§5) checks the cookie, as Start game does
- **The control**: one button showing the bot's level, Easy, Medium or Hard: as the **level meter** on the host's player screen roster, three rising bars with one, two or three filled for Easy, Medium and Hard, so a bot's name keeps room beside it on a phone (ticket 199), and on the big screen's pill as the level meter too on the smallest windows, portrait under 600px wide and landscape under 420px tall (the design system's P1 and L1 steps, ticket 208), and as the word on every larger window. The meter is the same width at every level and hidden from assistive tech, which reads the accessible name below; the bot's name still carries the level word. One tap moves it to the next, Easy to Medium to Hard and back to Easy, so there is no level picker to open or close, as the add-bot control has none. The tap sends the level it moves to, never "the next one", so a second tap from a page the broadcast has not yet redrawn sends the same level and changes nothing. The control shows no new level while the request is on its way, only the pending look (§8 Views & UX, Tap feedback): the broadcast shows the new level (§7). Its look comes from the design pass
- **Accessible name**: "Change Easy bot to Medium", the bot's name and the level a tap gives, so it follows the bot's name and level as they change
- **When**: only while the room is waiting, as adding and removing; once play starts the control goes. The server checks the room is waiting inside the game lock, as removing does (§6 Key invariants), so a change racing the start either lands first, and the bot plays at its new level, or is ignored, and it plays at its old one. A person never has the control and the server ignores any other id
- **What changes**: the bot's level (`bot_level`, §4) and its name, which takes the lowest free name of the new level (Adding a bot above), so "Easy bot" becomes "Hard bot", or "Hard bot 2" when a "Hard bot" is in the room. Its color stays, it stays ready, and its place in the join order stays, so it keeps its place in every list. Every screen shows it by broadcast (§7), as a join shows: the bot's own row is written, so the broadcasts carry a version newer than anything shown. A change the server ignores redraws nothing
- **Keyboard focus**: each level control carries a stable `id` named for its bot's id, never its name or level (§7, Hooks), and stays on screen after the redraw, so a keyboard user's focus stays on it and repeated presses of Enter step through the levels
- **Telemetry**: the tap sends `bot_level_changed` with the levels before and after (§17)

### How a bot plays

- **Its timer.** Each bot draws a delay, uniform within its level's range, whenever the room starts or restarts, the board changes (a Set removed or cards dealt) and a claim resolves, and then every bot draws again, whoever caused it: a person's Set, a person's wrong or expired claim, a No Set deal. The one exception is a bot's own Set: it draws again for that bot alone, and the other bots' timers run on, so bots of different levels share the Sets by pace, roughly three Hard Sets to one Easy, instead of the fastest level taking them all (the levels' delays do not overlap, so a restart of every timer on every bot Set would leave the slower bots at 0 beside a faster one). Against people nothing changes: while the people keep finding Sets every bot is restarted each time. A Set's draw comes with the deal that ends its showing (§2 Round flow), not with the claim's resolution, which draws nothing, so a bot's own Set still draws for that bot alone; a timer that runs out while the found Set shows draws a new delay at once for that bot alone (When it runs out, below). Each bot keeps its own timer, and each new draw replaces the bot's earlier one, which then does nothing when it runs out. A draw count on the bot (`bot_timer`, §4) tells the latest apart, since a queued job is never cancelled

  | Level | Delay |
  |---|---|
  | Easy | 30 to 50 s |
  | Medium | 15 to 30 s |
  | Hard | 6 to 15 s |

- **When it runs out**, if it is the bot's latest timer, the room is playing and no claim runs, the bot calls SET! on a random Set among those on the board, through the same lock a person's claim takes (§6), so a person's SET! that reaches the server first wins. A running No Set countdown is cancelled, as a person's SET! cancels it. With no Set on the board it does nothing until the board changes. A timer runs out during a claim only when the claim began after it was drawn, and then does nothing. When the claim is a person's, its end draws a new one for every bot. When it is another bot's, nothing restarts this bot, so it draws a new delay at once and tries again when that runs out, never staying idle until a person acts. A timer that runs out while a found Set shows does the same, since a bot's Set redraws no other bot
- **Its claim** shows on every screen as a person's, with the ring, and its three cards wear the yellow border on every screen from the moment the claim opens (§11, Everyone else sees the picks, live): the bot holds all three at once, never picking them one at a time. After 2 seconds it submits its three cards, judged as any Submit (§11), so a bot never makes a wrong claim and is never locked out
- **It never votes** (§2 Edge cases): no No Set call, agreement or refusal, no Play again vote. A No Set call on a board that holds a Set still meets the bot's timer, and the bot claims that Set when its delay runs out
- **It cannot be impersonated**: it keeps a random `session_token` no browser holds (§4)

### Removing a bot

- **Who and where**: the host, as for adding one (`host_game` cookie), with the remove control on each bot: its pill on the big screen's waiting state and its row in the waiting roster of the host's own player screen (§8). `DELETE /games/:code/bots/:id` (§5) checks the cookie, as Start game does. Its accessible name is "Remove Easy bot", the bot's name after "Remove"; its look comes from the design pass
- **When**: only while the room is waiting, as adding; once play starts the controls go and a bot stays to Play again and beyond. The server checks the room is waiting inside the game lock, as starting does (§6 Key invariants), so a removal racing the start (the last ready vote or Start game) either lands first, and the bot never plays, or is ignored, and the bot plays. A person is never removed: the control is on bots only and the server ignores any other id
- **At once, no confirmation**: one tap removes the bot, because adding it back is one tap too. The `Player` row is deleted: a waiting bot has no claims and no timer yet, its timers start with play (How a bot plays)
- **What follows**: the bot leaves every roster, pill and count on every screen at once, by broadcast (§7), its color goes back to the free ones and its name can be taken again (Adding a bot). It leaves the ready vote with it: "n of m ready" and the player count drop, and a room left with one person reads "Need at least 2 players" on the big screen and "Waiting for more players to join…" on the player screen again. A removal never starts the game: a room in which every person had voted would already be playing. With a color free again, a disabled add-bot control comes back at once, and the join page, which does not update live (§8), offers that color on its next load
- **Keyboard focus**: the broadcast redraws the list, so the remove control a keyboard user pressed is gone after it (§7, Hooks: Keyboard focus survives a redraw). On the screen that sent the removal, when that bot's remove control had the focus, the focus goes to the remove control of the bot that now stands in the removed bot's place in the list, else the previous bot's, else the add-bot control's Easy button (`add_bot_easy`), which the freed color has enabled; if a concurrent add has taken the color and Easy is disabled, the focus falls to the page as Turbo leaves it. Each remove control carries a stable `id` named for its bot (§7, Hooks), so every other screen, and every other control on this one, keeps its focus through the redraw. A removal the server ignores redraws nothing, and the focus stays where it is. A tap that held no focus (a phone) moves none
- **Telemetry**: the tap sends `bot_removed` (§17)

---

## Hide scores

A game option, chosen when the room is created, that keeps every points number off every screen until the game ends. Players still see who is in the room and in what color, who is claiming and who is locked out; only the points are hidden.

- **The choice**: the landing's checkbox (§8, Landing), beside the Standard and First to 5 toggle, which is the room's other game option. It is stored on the room as `Game#hide_scores` (§4), fixed for its life: nothing changes it afterwards, and it is not in the settings menu, which holds the choices about how Onset looks on a browser. It is independent of the mode: a First to 5 room hides scores too, and still ends when a player reaches `QUICK_WIN_SCORE` (with Win by 2, and leads by 2, which nobody can see coming: accepted, as the Win by 2 line on the waiting screens says the rule). Play again keeps it. A room made before the option has it off.
- **When points show**: `Game#scores_visible?` (§4): the option is off, or the room has `ended`. While the room is waiting or playing in a Hide scores room, no points number shows; the broadcast that ends the room shows them all at once, in the final standings as in every room: the big screen's podium and rail and the player screen's header, winner line and standings (§8).
- **What hides**: every points number. The big screen's scoreboard scores, the player screen's scoreboard scores and its header's score on Waiting (which goes, slot and all, rather than taking a placeholder: §8, Player screen), the "+1" of the player screen's Set found panel (§8, Player screen, state 7) and of the big screen's Correct panel, and the "−1" of the big screen's Wrong or Time's up panel and of the player's locked-out panel, which then read "Wrong!" or "Time's up!" alone, as for a player with nothing to lose (§8). A "+1" or "−1" would let the room count the scores back.
- **What stays**: every player listed with their dot and color, the claiming row's yellow, the **Locked** tag, "Alex found a Set", "Alex is calling SET!", "N cards left in the deck" (or the deck level in a Deck levels room, Deck levels), the ready marks. The lockout's length stays 3 or 15 seconds by the same rule (§2 Round flow), so a watcher can tell a player had a point to lose from how long their Locked tag lasts: accepted, since the lockout is a rule of the game, not a score, and the rule stays the same in every room.
- **The placeholder**: each hidden number is replaced by a placeholder mark in the same slot and size, so rows and panels do not shift when the room ends. Its form comes from the design pass. Read aloud it says "Score hidden". The one exception is the player screen's header on Waiting, whose score slot goes instead (§8, Player screen), since the Waiting line beside "You're in" already carries the mark and every score there is 0 in any room; nothing shifts for it, since Waiting never turns straight into game over (Play again goes straight into play). Every placeholder during play stays.
- **The order**: scoreboards run in join order while scores are hidden, since score order would show who leads (§8 Big screen, Scoreboard; §8 Player screen, Scoreboard), and in score order once the room has ended, as in every room.
- **Never in the page**: the server renders no points number, no score-based order and no `Claim#penalized` sign into a screen while they are hidden, not hidden by CSS and not in an attribute, an accessible name or a hidden element, so viewing the source or a screen reader shows nothing the screen does not. Every view that shows points asks `scores_visible?`, and so does every value derived from scores that reaches a page, such as the telemetry reporter flag (§17, Custom events) in place of the leader's. The versions (§7) are unchanged, since a `data-version` is a timestamp and a score changes the same rows as before.
- **Telling the players**: the big screen's waiting hero and the player screen's Waiting screen say "Scores are hidden until the game ends", and each scoreboard (the big screen's rail, waiting and playing, and the player screen's play scoreboard, which the Waiting screen has none of) carries a short "Scores hidden" note while the room is waiting or playing, so a placeholder never looks broken. Where they sit and how they fit comes from the design pass, within the screens' no-scroll and Fit rules (§8), and never moves SET!, the pill slot or the board.
- **Telemetry**: no event of its own. `hide_scores` rides the room events that carry `mode` (§17, Custom events).

## Deck levels

A game option, chosen when the room is created, that shows how far the game is through the deck as one of three levels, beginning, middle or end, instead of the number of cards left, so players know roughly where the game stands, as with a real deck on the table, and never the count.

- **The choice**: the landing's second checkbox (§8, Landing), beside the Standard and First to 5 toggle and Hide scores. It is stored on the room as `Game#deck_levels` (§4), fixed for its life: nothing changes it afterwards, and it is not in the settings menu. It is independent of the mode and of Hide scores, any mix allowed. Play again keeps it. A room made before the option has it off.
- **The levels**: from `deck.size`, the cards left in the deck. The deck holds 69 cards after the first deal of 12 (§2 The deck, Round flow), so the levels are equal thirds of those 69: **beginning** at 47 to 69 cards left (`Game::DECK_BEGINNING_MIN`, 47), **middle** at 24 to 46 (`Game::DECK_MIDDLE_MIN`, 24) and **end** at 0 to 23. `Game#deck_level` (§4) returns the level and is the one place the cut-offs live. The end level covers the last stretch before the game ends (§2 Round flow, Game end), and in First to 5 a room that ends on points simply ends at whatever level it has reached.
- **What it says**: "Deck: beginning", "Deck: middle" or "Deck: end", with a three-step marker beside the words, one, two or three steps lit for the level. The words carry the meaning, so they read at 2 m and to a screen reader; the marker is the glance, and a screen reader skips it. The marker's form, the steps' colors and the line's size come from the design pass.
- **Where it replaces the count**: both lines that show "N cards left in the deck" today, the big screen's top-right line while playing (§8 Big screen, Playing) and the player screen's Deck line under the board in every layout (§8 Player screen, Deck), in the same place and the same slot, so nothing shifts. While the option is on, no screen shows the number of cards left, in any layout.
- **When the level changes**: with the broadcast that deals the cards that cross a cut-off, as the count changes with any deal. The waiting and game over screens show no deck line, as before.
- **Never in the page**: the server renders no number of cards left while the option is on, not hidden by CSS and not in an attribute, an accessible name or a hidden element, so viewing the source or a screen reader shows nothing the screen does not. Every view that shows the count asks `Game#deck_count_visible?` (§4). The versions (§7) are unchanged.
- **Telling the players**: the big screen's waiting hero and the player screen's Waiting screen say "The deck shows as beginning, middle or end" (§8). Once play starts nothing extra is said: the deck line itself is the explanation. Where the line sits and how it fits comes from the design pass, within the screens' no-scroll and Fit rules (§8), and never moves SET!, the pill slot or the board.
- **Telemetry**: no event of its own. `deck_levels` rides the room events that carry `mode`, as `hide_scores` does (§17, Custom events).

## Win by 2

A game option for First to 5: reaching 5 points wins only with a lead of at least 2 points, so a close game goes on past 5. Asked for by the owner, 2026-12-14 (ticket 242): "if 2 players are drawing at 4-4, to win a player would need to score two points and win 6-4. And if they draw again at 5-5, the same applies again."

- **The choice**: the landing's **Win by 2 points** checkbox, shown only while First to 5 is selected (§8, Landing). It is stored on the room as `Game#win_by_two` (§4), fixed for its life, and true only in a `quick` room: the server ignores it with Standard. Play again keeps it. It is independent of Hide scores, Deck levels and the bot choice, any mix allowed. A room made before the option has it off.
- **The rule**: a First to 5 room with Win by 2 ends at the deal that ends a correct Set's showing (§2 Round flow, Game end) when that Set's finder has `Game::QUICK_WIN_SCORE` (5) points or more and at least `Game::WIN_BY_MARGIN` (2) more than every other player in the room, bots and forfeited players included, since a forfeiter's frozen score stays in the standings (Forfeit). So 4-4 goes on to 6-4, 5-5 to 7-5, and with three or more players the lead is over the runner-up. There is no cap: the game goes on until someone has the lead or the deck runs out. `Game#quick_win?(player)` (§4) is the one place the rule lives.
- **Only at a found Set**: the win is checked where it is today, at the deal after a correct Set, never at a wrong claim or time's up. A lead that opens because the runner-up lost a point does not end the game; the leader's next correct Set does. This keeps the room ending only in a deal's or a forfeit's update (§6 Key invariants).
- **Other ends stay**: the deck running out ends the game with the standings as they stand, a tie included, and a forfeit ends it as Forfeit says.
- **Telling the players**: the big screen's waiting hero and the player screen's Waiting screen say "First to 5, and a win needs a 2-point lead" (§8), after the Hide scores and Deck levels lines when those show. How to play's line on how the game ends adds the rule, naming the mode as players see it: "The game ends when the deck runs out, or in First to 5 when someone reaches 5 points (with Win by 2, 5 points and a lead of 2). Most points wins." (ticket 253). Once play starts nothing extra is said: no band panel, no sentence, no mark on the scoreboard. In a Hide scores room the rule holds with the lead unseen (Hide scores). Where the line sits and how it fits comes from the design pass, within the screens' no-scroll and Fit rules (§8), and never moves SET!, the pill slot or the board.
- **Stats**: every finished room counts, as any First to 5 room; its `game_results` row keeps `win_by_two` (§4), so a later split by it loses nothing.
- **Telemetry**: no event of its own. `win_by_two` rides the room events that carry `mode`, as `hide_scores` does, and a game its rule ends, at a found Set's deal, reports `end_reason` `quick_win`; one the deck ends reports `deck_exhausted`, whatever the lead when it runs out (§17, Custom events).

## Leaving after the game

Once a room has ended, its game over screens offer a way out besides Play again: a link back to the main screen. The product has no screen of that name, so the words are the user's, and the main screen is the landing (`/`, §8 Landing).

- **Where**: the big screen's Ended state (§8 Big screen, Ended) and every player screen's Game over (§8 Player screen, state 8), under Play again. Whoever finishes a game, on a phone or at the TV, has the same need. Shown to anyone: leaving needs no host check, so a big screen without the `host_game` cookie shows it too, though not the Play again it sits under.
- **What it is**: a plain link, **Back to the main screen**, to `/`. A text link, quieter than Play again so Play again stays the screen's one primary action; its look and exact place come from the design pass, within the Ended state's Fit rules (§8 Big screen, Fit) and the player screen's no-scroll rules (§8 Player screen, state 8). It never changes Play again's size, look or order, or makes it less prominent; it may lift Play again by the room the link takes, since on the player screens the link sits last, at the foot of the screen in portrait and of its column in landscape and computer, and on the big screen the centred column makes room for it.
- **What it does to the room**: nothing. It is a link and sends no request to the server, so no route, no rate limit and no host rule are added (§5). A player who leaves stays a member of the room: they stay in the standings, and the host browser keeps its `host_game` cookie. The room does not wait for them: Play again counts only active players, those seen in the last 30 seconds (§8 Player screen, state 8), so a player who has gone stops holding the vote after 30 seconds. A "Leave room" action that removes a player from the room is not part of this.
- **How it opens**: in the same tab, with no confirmation, since the game is over and nothing is lost. This matches **Use this screen as the big screen instead** (§8 Join page), which also opens in the same tab. Opening a new tab would keep a finished room open behind it for no use.
- **Telemetry**: `main_screen_opened` (§17, Custom events), with `screen` saying which game over screen it was on.

## Forfeit

A person may stop playing a game before it ends. They drop out of play and their score is frozen; the others play on, and the game ends at once when the forfeit leaves only one player in play. Asked for by the owner, 2026-12-14 (ticket 241): "forfeiter drops out, if there's more than 1 player remaining the game continues and the forfeiter score is frozen but it doesn't necessarily place last if their score would place them higher".

- **Who**: a person in play, while the room is `playing`. Not a bot, which never forfeits; not during waiting or game over, which have nothing to forfeit. Any person, the host's player included: the host's controls belong to the browser's `host_game` cookie, which a forfeit leaves alone.
- **The control**: a **Forfeit** control on the player screen during play, in every playing state and every layout, quieter than SET! and No Set. Its place and look come from the design pass, within the player screen's no-page-scroll rules; it never moves SET!, the pill slot or the board. The big screen has none: it holds no player.
- **The confirm**: a tap opens a confirm step on the player screen, "Forfeit this game?" with "You stop playing. Your score stays at P." (in a Hide scores room "You stop playing. Your score stays as it is.", Hide scores, Never in the page), a **Forfeit** button that sends `POST /games/:code/forfeit` (§5) and a **Keep playing** button that closes it. Opening and closing it sends nothing; the game carries on under it, as under the settings menu, and a room update that redraws `#controller_status` closes it, as it closes the QR sheet. **Keep playing** takes the keyboard focus when it opens, so Enter or a stray tap on the focused button keeps the player in the game; Escape closes it as Keep playing does, and closing it gives the focus back to the Forfeit control (`docs/design-system.md`, Forfeit confirm, v27). Its form comes from the design pass. A confirm because one tap stops the player for the rest of the game, and in a two-player room ends it for both.
- **What it does**: `Game#forfeit!` under the game lock sets the player's `forfeited_at` (§4) and writes the game's `updated_at` in the same transaction, as removing a bot does, so every broadcast it sends carries a version newer than anything shown (§7, Screens ignore broadcasts older than what they show). Holding the running claim, the claim drops unjudged: no point lost, no lockout, the picks leave the board and it unfreezes (§6 Key invariants). Every other running thing runs on: another player's claim, a found Set's showing (the forfeiter's own point included) and a No Set call, which the forfeit checks again at once, resolving it when every active player still in play has agreed.
- **After it**: the forfeiter is out of play for the rest of the game. They cannot call SET!, tap a card to call it, call No Set, agree or refuse; the No Set count ("n/m agreed") and its resolution count only active players in play (§2 Round flow). Their score is frozen and stays in the standings, ranked by score as every player's: a forfeiter who leads may still win. Their lockout, if any, simply runs out.
- **When it ends the game**: when the forfeit leaves fewer than two players in play, or no person in play (a room of bots alone is nobody's game), the room ends in the same update (§2 Round flow, Game end; §6 Key invariants), with the standings as they stand, the forfeiter ranked by their frozen score. Game over is as every game over: the podium, the winner line, Play again, and the stats rows of its logged-in players (Accounts, Stats), the forfeiter's included, with the sets they found before forfeiting and a win when they are the sole winner.
- **The forfeiter's screen**: stays in the room and keeps updating: the board (read-only), the scoreboard and the deck line, as for everyone. In place of SET! and the pill slot it shows the **Forfeited** state, "You forfeited" with "Your score stays at P" ("Your score stays as it is" in a Hide scores room, the confirm's words without its full stop, as neither line under the heading has one, ticket 253, with no number anywhere in the page, Hide scores), and no action but the settings button. The status slot keeps showing the room's panels (someone claiming, a No Set call, a found Set) without their actions. A screen reader hears "You forfeited" through the screen's live region (§8 Views & UX, Announcements). Its look comes from the design pass.
- **Everyone else's screens**: the forfeiter's scoreboard row, on the big screen and every player screen, keeps its place by score, greyed with a **Forfeited** tag in place of any Locked tag, during play and in the game over standings and the big screen's rail; the podium carries no tag.
- **The notice** (ticket 245): a forfeit that does not end the room is announced to the others, "Alex forfeited", for `Game::RESULT_TIME` (5 seconds) from the player's `forfeited_at`: on the big screen as the announcement band's Forfeited panel (§8 Big screen, Announcement band) and on every other player screen, a forfeited one's included, as a panel in the status slot with the forfeiter's dot (§8 Player screen, Forfeit), each read out by a screen reader through the screen's live region (§8 Views & UX, Announcements). It is the quietest thing either place shows: it takes the band or the status slot only where they would otherwise show nothing of the room's (the band's empty-band text, the idle status slot), so a claim, a No Set call, the refused block, a found Set and a Wrong or Time's up result keep the place, and the notice shows for whatever of its 5 seconds is left once they end; a claim or a No Set call started meanwhile takes the place at once. On the player screen a player's own lockout panel keeps the slot too. Two forfeits within 5 seconds: the later one shows, from its own `forfeited_at`. A forfeit that ends the room has no notice: the game over screens show at once, as for any end, the forfeiter's Forfeited tag in the standings saying who. The forfeiter's own screen shows the Forfeited state, never the notice of their own forfeit. `Game#forfeit_notice` (§4) names the player; `ClearForfeitNoticeJob` (§12) redraws every screen once the 5 seconds end. Its look comes from the design pass. History: until ticket 245 nothing announced a forfeit to the others, no band panel and no sentence, the tag alone showing it.
- **Play again**: a forfeit lasts one game. On game over the forfeiter votes Play again as any active player, and `restart!` clears every player's `forfeited_at`, so the next game starts with everyone in play.
- **Telemetry**: `game_forfeited` on the confirm's Forfeit tap, from the forfeiter's screen, and `game_finished`'s `end_reason` is `forfeit` when a forfeit ended the room (§17, Custom events): an ended room with fewer than two players in play, or no person in play, which only a forfeit leaves, so no column records why the room ended.

## Accounts

An optional persistent identity behind the in-game `Player` (§4): a **User**, one per email, who logs in with a code sent to that email. Playing never needs one. Guests play exactly as before, and nothing in a room changes for a logged-in player except that their finished games count toward their **stats**. `Player` stays the in-game identity and the game logic does not change. The tables are in §4, Account tables, the routes in §5. History: the v1.5 outline (§14) planned Rails' password scaffold with magic links through the `passwordless` gem and Resend. On 2026-12-08 the owner replaced it with the shared email code login, keeping "no auth gem" (ticket 128).

### Login

Follows jt-playbook `AUTH.md` without changes, the login link beside the code included. Onset builds that link first of the apps, so its build gets a security review.

- **No passwords, and one flow for logging in and signing up**: an email, then a code. A right code, or a login link, for an email with no User creates the User. A login whose User has no name yet, a new User always, goes to the name and colors page before the return address (Name and colors below): a User is an email, with a name and up to 3 preferred colors that fill in the join page. Each `Player` keeps its own name. The screens never say whether an email has an account: the page shows only after the login. Emails are compared trimmed and ignoring case. History: until ticket 145 a first login created the User silently with nothing else asked, a User being an email and nothing more (ticket 128).
- **Built on Rails 8's authentication generator** (`bin/rails generate authentication`): its `Session` model, `Authentication` concern and `Current`, with the password parts removed (no `password_digest`, no password reset mailer). No auth gem.
- **Sessions last 1 year from last use**: the session cookie (signed, httponly, SameSite Lax) and the `sessions` row are renewed on each page a logged-in browser loads, and a session unused for a year no longer logs anyone in. Decided by the owner, 2026-12-08 (ticket 128): `AUTH.md` leaves session lifetime to each app, and this matches dishapp and the known-browser cookie. A **page load** is a GET or HEAD that asks for an HTML page, a redirect answer included. A request a page makes behind the scenes (the `/clock` fetches, §6 Server-side timers) and every POST, PATCH and DELETE renew nothing: they write neither the `sessions` row nor a cookie. HEAD stays a page load so a GET-only check never treats it apart (Brakeman's VerbConfusion check, run before each deploy). History: until ticket 226 every GET renewed, so each page's `/clock` fetches rewrote the row and both cookies.
- **The known-browser cookie** (`AUTH.md`, Lockout by someone who knows the email): encrypted, httponly, SameSite Lax, holding the email and a random browser id. It lasts 1 year from last use, is renewed on each page a logged-in browser loads, is set at every login and is kept at logout.

### Codes and limits

As `AUTH.md`, and as dishapp and media-shelf build it:

- **A code** is 6 digits. Only its digest is stored. It lasts 10 minutes and takes 5 tries. A new code for an email replaces the one before, and that one's link with it
- **Per email**: 3 codes sent in 10 minutes, and the guess limit across codes (`login_failures`, §4): no wait for the first 10 failures in a row, then 1, 5 and 30 minutes after the 10th, 11th and 12th, and 1 hour after the 13th and each one after. A login clears it, and it reads as zero once the last failure is 24 hours old. It counts every email typed, known or not. A known browser has counts of its own for its email, codes sent and failures alike, which only its own requests add to
- **Per IP address**: 10 codes sent and 30 code tries in 10 minutes, for every browser
- **Over a limit**, the screen says how long to wait, with the minutes left rounded up: "Try again in 8 minutes". It says so on the email step for codes sent, with the email kept, and on the code step for the waits after wrong codes and the per-IP try limit. It reads the same for any email. A try made during a wait is not checked and not counted: the code keeps its tries and the wait does not grow
- **Every failed code gets one message**, "That code didn't work. Check it, or get a new one.", whether the code was wrong, replaced, expired or out of tries. The typed code is kept, so the code step reveals no more than the email step
- **The login link** is exempt from the wrong-code waits, since it cannot be guessed, but its **Log in** counts toward the per-IP try limit, as every login POST does (§5 Rate limits), so a script trying tokens is bounded. It is single-use, expires with its code, and a login by it clears the failure count as a code does

### Screens

Each is a form page (§8 Views & UX, Width) but the stats page, a content page (Stats below), each with the settings menu and the byline footer. Words are as below. Look and layout come from the design pass.

- **The way back**: the "Onset" wordmark at the left of each form page's nav row is a link to `/`, as How to play's wordmark is. The form pages have no **← Back** link: the page that sent the player varies (the landing, the join page, the stats redirect), and the return address already brings them back once the task is done. The stats page has one (Stats below).
- **Email step** (`/login`): "Log in to Onset", then "Keep your stats across games. Playing never needs an account." An email field labelled "Email" and **Send code**. Errors go under the field: "Enter your email." when it is blank, "That doesn't look like an email." when it is malformed, and the wait when it is over a limit. The form takes `novalidate`, so a malformed email gets that message from the page, never the browser's own bubble. A code sent opens the code step.
- **The return address**: a path on Onset handed to `/login` as `?return_to=` by the link that opened it, stored with the code. Anything else (another host, `//`, a full URL) is ignored, and the return address is then `/`. A logged-in browser opening `/login` goes straight to it.
- **Code step** (`/login/code`): "Check your email", then "We sent a code to EMAIL. It works for 10 minutes. You can also tap the link in the email." A code field labelled "Login code" (numeric, `autocomplete="one-time-code"`) and **Log in**, which the player presses: the field never submits itself on the sixth digit, so a mistyped code can be fixed first. A failed code and a wait both keep the typed code in the field, so the player can press Log in again once the wait ends. Then a **Use a different email** link back to the email step with the email filled in. That is also how to get a new code, under the same limits, so there is no resend button and no cooldown to show. The email in progress is kept in the Rails session for 10 minutes. With none, the code step sends the visitor to the email step. A right code logs in and goes to the return address.
- **Login link page** (`/login/link/:token`): "Log in to Onset", "as EMAIL", and a **Log in** button that posts to the same path. Opening the page signs nobody in, so a mail scanner that opens the link cannot use it up. The button signs in this browser and goes to the return address stored with the code. A link that has expired, been used, been replaced or never existed shows "This login link has expired or was already used." and a **Get a new code** link to `/login`, with no email, the same for every case (status 410, for GET and POST alike). A **Log in** over the per-IP try limit comes back as the same page with the wait ("Try again in 6 minutes") in the base error box above the button, the link still usable once the wait ends. The page sends no referrer and is never cached.
- **Name and colors** (`/account/edit`, Name and colors below).
- **Stats** (`/stats`, Stats below).
- **Delete account** (`/account/delete`, Deleting an account below).

### The email

Plain text, with no design pass and no byline footer (§8 Byline footer). From `Onset <no-reply-onset@mail.joaotorr.es>` (Mail below). The subject is "123456 is your Onset login code", so the code shows in the phone's notification. The body is the code, "It works for 10 minutes.", "Or log in on this device: LINK", and "If you didn't ask for this, you can ignore this email."

### Where an account shows

- **The account links**, at the top of the page beside the settings button (§8 Settings menu), as most websites put them: on the landing, the join page, How to play, the stats page, the name and colors page and the delete account page. Not on the login steps or the login link page, which would only link to themselves, and not on the game screens (below). For a guest, one **Log in** link to `/login`, whose return address is the page it was pressed on, its path and query, so logging in from How to play or a join page brings the player back there: the page's own GET address, so a join page redrawn by a refused join (a POST) returns to `/games/:code/players/join`, and How to play from a room to `/how-to-play?game=CODE`. It goes through the same return address check as every `?return_to=`. Logged in, **Your stats** (a link to `/stats`) and **Log out**, with no email: the two fit a 375px top row beside the settings button, and the email shows in full on the stats page. On the stats page itself only **Log out**, since Your stats is that page. Their look and how they share the row with the settings button and a page's nav row come from the design pass. On How to play, below 360px wide, the nav row cannot hold **← Back**, the "Onset" wordmark, the links and the settings button, so the wordmark is left out there and the links stay beside the settings button; from 360px up the row holds all of them. A visit from a room loses most by it, since its **← Back** goes to the game and the wordmark was its only link to `/`; the browser's Back and the game screen's own way out remain, and only phones narrower than 360px are affected. A visit with no room keeps **← Back** to `/`. Decided by triage, 2026-12-10 (ticket 165), over wrapping the links to a second row, which would put them no longer beside the settings button and make the page 44px taller there. The stats page and the form pages keep their wordmark at every width. History: until ticket 165 the landing had an account line under the actions card ("Log in to keep your stats"; "Logged in as EMAIL", Your stats and Log out), Log out sat at the foot of the stats page, and How to play showed nothing of accounts.
- **Join page**: the account links at the top, and, under Join, for a guest, "Log in to count this game in your stats", which goes to `/login` and returns to the join page. Logged in, "Playing as EMAIL. This game counts in your stats." This line stays beside the account links, since it says whether this game counts. The name field comes prefilled from `User#last_player_name` (§4) when the User has one, and the color selected follows the User's preferred colors (§8 Join page, Name and colors below); the player may change either. A User with a name and at least one preferred color joins straight in and sees the page only when that join is refused (Joining straight in below).
- **Settings menu**: logged in, a **Name and colors** link (§8 Settings menu), on the pages that carry the account links, the name and colors page excepted.
- **Landing**: the account links at the top, and, logged in, the form set to the User's last game options (Last game options below).
- **Game screens** (the big screen, the player screen) show nothing of accounts. The email never shows to anyone but its User (§17 Privacy).
- **Log out**: a button posting to `/logout`, in the account links at the top, its one place. It ends this browser's session, keeps the known-browser cookie and lands on `/`. A Player stays its User's after logout.

### Claim profile

- **Joining logged in**: the new Player gets the User's `user_id`, and the join writes the name to `User#last_player_name`.
- **Joining again from another browser**: when the User already has a Player in the room, the join page shows "You're in this room as NAME" and **Continue as NAME** in place of the form. It posts to `/games/:code/players/continue`, which gives this browser that Player's `player_token` and opens its player screen, in any status: it adds no player, so the 8-player cap and the block on late joining do not apply. The page showing Continue therefore shows none of the refusals that only stop a new join, "This room is full" and "This game has already started." among them: its red base error box shows only the join rate limit's wait (§5 Rate limits), which Continue counts toward, and is absent otherwise. The first browser keeps playing as that Player too. A join that would give the User a second Player in a room is refused the same way: one account is one player in a room (§4, the unique index).
- **At login**: the guest Player this browser's `player_token` cookie names (a person, with no `user_id`, in a room that still exists) becomes the User's, silently, unless the User already has a Player in that room. If that room has already ended, its result is written then (Stats). Only that one Player can be claimed: a browser holds one player cookie, and rooms are deleted a day after their last action (§12), so earlier guest games are gone. When the login then opens the name and colors page (Name and colors below), the claimed Player's name fills its name field and its color comes marked as the first preference.

### Name and colors

What a logged-in player is asked once so that joining a room takes no tap: the name and colors the join page joins with (Joining straight in below, §8 Join page). Asked for by the owner, 2026-12-09 (ticket 145); straight in since ticket 193, when it took one tap on the prefilled form.

- **What is kept**: the account's name in `User#last_player_name` (§4), under a Player's name rules (§4: present, at most 20 characters), and its **preferred colors** in `User#preferred_colors`: 0 to 3 of the 8 player colors, each at most once, in the player's order. The player colors are the same under both card colors settings (§10 Palette), so the page draws them as the join page does. A join still writes the name it used back to `last_player_name` (Claim profile above), so the name follows the latest one played under; a join never changes the preferred colors, which only this page sets.
- **When it is asked**: after a login whose User has no name yet, by code or by link, the page opens before the return address, carrying it, so Save goes on to where the login was going. A return address that is the page itself, as after a not-logged-in visit to it, reads as `/stats`, so Save never comes back to the page. A new User always gets it. An account from before ticket 145 that has joined a room already has its name from that join, so it is not asked; one with no name is asked at its next login. Nothing forces the page: leaving it by the wordmark leaves the User logged in with no name, the join page then works as for a User with none, and the next login asks again. There is no Skip link.
- **The page** (`/account/edit`): a form page (§8 Views & UX, Width) with the settings menu and the byline footer, its look from the design pass. "Your name and colors", then "With a name and a color, opening a room's link joins you straight in." A **Your name** field, max 20, prefilled from `last_player_name` (or the claimed Player's, Claim profile above). Then **Preferred colors**: the 8 swatches in the join page's 4×2 grid, with the hint "Tap up to 3, in order. In a room you get the first one still free." Tapping a swatch makes it the next preference and marks it with its number, 1, 2 or 3; tapping a marked swatch takes it out and the ones after it move up one. With 3 marked, tapping an unmarked swatch does nothing until one is taken out. For a screen reader each swatch is a checkbox named by its place in the preset order, "Color 1" to "Color 8", and while marked by its preference too, "Color 4, preference 1", the names following the numbers as they move up; with 3 marked the unmarked ones take `aria-disabled="true"`, so they are announced as unavailable, and look as at rest (Design proposes, ticket 145). A small Stimulus controller (`color-preferences`) keeps the numbers, the names and the hidden `preferred_colors[]` fields in tap order; the checkboxes send nothing themselves, so what is sent is the tap order, and the server keeps them in the order sent. **Save** (`PATCH /account`) stores both and goes to the return address. The name's errors go under the field, the same ones the join page's name field gives; a colors value that is not 0 to 3 different player colors, which only a script sends, brings the page back with "Pick up to 3 different colors." in the red base error box, saving nothing.
- **Changing them later**: the stats page's **Change name and colors** link (Stats below) opens the same page, which then goes back to `/stats` on Save, and so does the settings menu's **Name and colors** link (§8 Settings menu), which goes back to the page it was pressed on. A change applies from the next join: a Player already in a room keeps its name and color.
- **Who sees it**: only its User. A browser that is not logged in goes to `/login?return_to=/account/edit`, and a `PATCH /account` from one changes nothing and goes to `/login`. No rate limit of its own, as Delete account has none: only the logged-in browser can send it.

### Joining straight in

A logged-in player whose account has a name and colors skips the join form: opening a room's join page joins them and opens their player screen. Asked for by the owner, 2026-12-10 (ticket 193).

- **Who**: a logged-in User with `last_player_name` set and at least one preferred color (`preferred_colors` not empty), with no Player in the room. A User with a name alone, or colors alone, gets the prefilled form as before. A User who already has a Player in the room gets **Continue as NAME** as before (Claim profile above), one tap, never taken on opening
- **How**: the join page's GET (`/games/:code/players/join`, §5) makes the join `POST /games/:code/players` would make, with the account's name and the first of its preferred colors still free in the room, in the User's order: the same checks, under the same indexes (§4, The 8-player cap), the Player gets the User's `user_id`, the browser its `player_token` cookie, the host browser's player becomes `host_player_id`, and it counts toward the join rate limit (§5 Rate limits). Then it redirects to the player screen. It does so on every opening of the page: the QR scan, a shared link, a link from any website, the code field (`/join?code=`) and the creator's redirect after **Start a game**. Decided by the owner, 2026-12-10, over joining only when the page is opened directly or from Onset, which would have kept another site from sending a logged-in player into a room under their name. A browser loading the page ahead of time (a prefetch, sent with `Sec-Purpose: prefetch` or Turbo's `X-Sec-Purpose: prefetch`) gets the page and joins nothing, so a hover never joins
- **The creator**: the browser that created the room joins straight in too, so it never sees the join page's **Use this screen as the big screen instead** link (§8 Join page); the waiting screen's **Show on a big screen →** stays. Decided by the owner, 2026-12-10
- **When the join is refused**, the join page shows, prefilled as Where an account shows says, with the error a refused **Join** gives: the name error under **Your name** for a name already in the room, "This room is full" with Join disabled, "This game has already started." in the red base error box, and the rate limit's wait. With none of the preferred colors free in a room that has free colors, the page shows with no error and the first free color in preset order selected, so the player picks one: their preferred colors are the ones they asked for
- **A name or color for one room**: there is none any more for such a User. They change the account's name and colors first (Name and colors above, from the settings menu's **Name and colors** link, §8 Settings menu), which applies from the next join
- **Telemetry**: `player_joined` (§17) with `auto: true`; a join from the form sends `auto: false`

### Last game options

The landing remembers how a logged-in player last started a room, so starting the next one the same way takes one tap. Asked for by the owner, 2026-12-10 (ticket 195).

- **What is kept**: the game options of the last room the User started, its mode (Standard or First to 5), Win by 2 (as the room has it, so off after a Standard room), Hide scores and Deck levels, and its bot choice from the landing (AI opponent, Adding a bot from the landing), as `bot_level`: `easy`, `medium` or `hard` for the bot that room was started with, `none` when it was started with none (ticket 196), in `User#last_game_options` (§4). The bot choice is the landing's alone: bots the host adds, changes or removes on the waiting screen afterwards never change it. Kept on the account, not the browser, so they follow the User to any browser logged in to it, as the name and preferred colors do
- **When they are written**: by `POST /games` from a logged-in browser, in the request that creates the room, all four and the bot choice every time, so an option turned off, or No bot, is remembered too. Nothing else writes them: not a join, not Play again, not the name and colors page. A create refused by the rate limit (§5 Rate limits) creates no room and writes nothing
- **Where they show**: the landing's form (§8 Landing), its toggle, Win by 2, two checkboxes and bot choice set to them for that User. The player may change any of them before **Start a game**, and that room's options become the new last ones. The landing brought back by a refused create shows them too. Nothing says the choices were remembered, and no other page shows them: the stats page and the name and colors page do not
- **Read leniently**: a mode other than `quick` reads as Standard, anything but `true` reads as off and a `bot_level` other than `easy`, `medium` or `hard` reads as No bot, so an empty value, a User who has never started a room, reads as the defaults, and options saved before the bot choice was kept read as No bot
- **Logging out** puts the landing back to the defaults; the next login on any browser brings the options back. Deleting the account deletes them with the `users` row (Deleting an account below)
- **Telemetry**: no event of its own. `game_created` (§17) already carries the four options and `bot_level`

### Stats

- **What is kept**: when a room ends (status `playing` to `ended`, §2 Game end), the same update writes one `game_results` row (§4) for each of its Players with a `user_id` whose User still exists: a Player left holding a deleted account's id is skipped, so no room's end depends on an account outliving it (Deleting an account below). The row holds the room's mode and options, its player and bot counts, and the player's sets found, win or tie and fastest claim in that game, counted from the claims started since `Game#started_at`. Rooms are still deleted a day after their last action, and the rows stay with the User. They hold nothing about the other players. A room left before it ends writes nothing, and neither does a room with no `started_at`. Decided by the owner, 2026-12-08 (ticket 128), over keeping rooms with a logged-in player, which would have kept other players' names and claims indefinitely.
- **What the page shows**: "Your stats" and the User's email, then the User's name (or "No name yet") with the preferred colors as dots in their order, and a **Change name and colors** link to the name and colors page (Name and colors above), then four numbers over every finished game. **Games played** is the rows. **Sets found** is correct claims. **Win rate** is the games where the User was the sole winner (`Game#winner`) over games played, as a whole percent, so a tie for first is not a win. **Fastest claim** is the shortest time from SET! to a correct Set being judged (`Claim#started_at` to `resolved_at`), in seconds to one decimal, "2.4 s"; with finished games but no correct Set yet it reads "None yet", so it never reads as a time. Every finished room counts: with bots, Hide scores, First to 5, Win by 2 or Deck levels. The rows keep those as columns, so a later split by them loses nothing. With no finished game the numbers are replaced by "No finished games yet. Your stats start with your next game." There is no list of games. A quiet **Delete account** link sits at the foot (Deleting an account below); **Log out** is in the account links at the top (Where an account shows above).
- **The page**: a content page (§8 Views & UX, Width), in How to play's 944px box, with its nav row laid out as How to play's: a **← Back** link at the left, the "Onset" wordmark and the settings button at the right. Back always goes to `/`, though the account links' **Your stats** now opens the page from any page that carries them: the landing is the home every page returns to, and a plain link needs no history. Back is a plain link and sends no event, as How to play's does not. How the stats and Delete account sit in the wider box comes from the design pass. History: until ticket 144 the stats page was a 448px form page whose only way off was the wordmark.
- **Who sees it**: only its User, at `/stats`. There is no public profile. A browser that is not logged in goes to `/login?return_to=/stats`. It is noindex (§8 Search engines), as every page but the two public ones.

### Deleting an account

A User deletes their account, and their stats with it, from the stats page. It cannot be undone.

- **The way there**: the **Delete account** link at the foot of the stats page opens `/account/delete`, a form page. A browser that is not logged in goes to `/login?return_to=/account/delete`.
- **The confirm page**: "Delete your account?", then "This deletes the account for EMAIL and your stats for good. It can't be undone. Rooms you're playing in carry on, with you as a guest." A **Delete account** button, which sends `DELETE /account`, and a **Keep my account** link back to `/stats`. No code is asked: a browser logged in to the account is enough, as it is for every other account action, and all it can lose is a stats record. Decided by the owner, 2026-12-08 (ticket 129), over an emailed code to confirm.
- **What it deletes**, in one transaction: the `users` row, every one of its `sessions` (so every browser logged in to it is logged out), its `game_results` and the `login_codes` for its email. Its Players stay in their rooms with `user_id` set to nil: a Player in a live room plays on as a guest, and its room writes no result for it when it ends. A join or a login claim that read the account just before the deletion committed must not hand its Player the deleted id (`players.user_id` has no foreign key): each sets a Player's `user_id` only for a User that still exists, checked in the same write transaction as the write, and otherwise leaves the Player a guest (a join) or unclaimed (a login claim). Results are written the same way, only for a User that still exists, so a room always ends (ticket 148). The `login_failures` and `login_requests` rows are kept until the cleanup deletes them (§12): they hold digests, never the email, and deleting them would reset the login limits for that email.
- **This browser**: the session cookie and the known-browser cookie are deleted, since the known-browser cookie holds the email, and so is a login in progress in the Rails session (the email the code step holds), as logout clears it. Other browsers' known-browser cookies stay on those devices until they expire.
- **After**: the browser lands on `/` with "Your account and your stats are deleted." in a notice, news and not an error, so never red or green: `role="status"`, so a screen reader reads it on arrival, with no close button, shown on that one page load only, as the flash is. The account links at the top show **Log in**. A later login with the same email creates a new account, with no stats, except that a login on the same browser claims that browser's guest Player in any room that still exists, a live one included, as Claim profile says: when that room has ended, the new account starts with that one game, a game the person really played, and when it is still playing, the game counts once it ends.
- **Not logged in**: `DELETE /account` from a browser with no session changes nothing and goes to `/login`.

### Mail

Follows jt-playbook `MAIL.md`, New app: `MAIL_FROM` in `config/deploy.yml`, delivery by ActionMailer SMTP with no provider gem, and the four `MAILTRAP_SMTP_*` from the Keychain through `.kamal/secrets` (§13). Production fails at boot without `MAIL_FROM`. The owner creates the Keychain items by hand (the Mailtrap token admin on `mail.joaotorr.es` only), so the build says when they are needed and never prints their values. After the first deploy that sends mail, one email to Gmail is checked for spf, dkim and dmarc passing with `d=mail.joaotorr.es`.

### Telemetry

`login_code_requested`, `logged_in`, `logged_out`, `name_and_colors_saved` and `account_deleted` (§17, Custom events), each from a server action that redirects, so they ride the flash. No event names the account.

---

## 14. Future Work (post-v1)

### Accounts (v1.5)

Specified in Accounts above (ticket 128). History: this outline planned Rails' password scaffold with magic links through the `passwordless` gem and Resend, and stats aggregated straight from the `Claim` table. The login became the shared email code with a link beside it (jt-playbook `AUTH.md`). The stats became a result kept per game, since rooms and their claims are deleted a day after their last action.

### AI opponent (v2)

Specified in AI opponent above (ticket 47). History: this note planned a bot as a `Player` row with no `session_token`; it keeps a random one instead, because a nil token would match a request carrying no player cookie (§4).

### Claim fairness

Once enough games have been played, read the `near_tie` lines (§6 Lost races are logged; `bin/kamal logs`, `docs/deploy.md`) and decide from them whether the claim race needs changing. Today the rule is "first to reach the server", and a `late_ms` well above the spread of a phone's network path says the order could not have flipped. If the gaps are small and frequent, these are the options, with their trade-offs:

- **Claim on pointerdown**: removes the release delay that varies per player, but fires on a scroll start or a brush (stray claims cost −1), loses slide-off-to-cancel, risks a card being picked twice when the click lands on the redrawn screen (§8 "only the first tap counts"), and needs `click` kept for the keyboard. If done, SET! button only.
- **Claims over the WebSocket**: skips a possible handshake and HTTP overhead, but the gain is unmeasured, mobile browsers drop the socket on suspended tabs so HTTP stays as a fallback (two claim paths), and it needs the custom channel §9 says to avoid.
- **Lag compensation** (tap timestamps plus a short collection window): the only option that cancels network differences, but every claim starts about 150 ms later, it trusts device-reported tap times (needs clock sync for correctness and a clamp against faked early stamps), still misses device input speed and is harder to test.

Also worth weighing then: players see a new board at different moments, a head start none of these fix; and "first to reach the server" is a defensible rule for a casual party game.

### Other

- Solo/practice mode: same UI, no claim phase, infinite deck shuffle.
- Replays: `Claim` records already form the timeline; build a scrubber UI.
- Spectator mode: join URL with `?spectate=1` skips the name form.

---

## 15. Implementation plan (vertical slices)

Complete. Kept as history: new work runs as skills-loop tickets.

Each step delivers a **small but end-to-end-working** increment. The app should be deployable and demoable after every step. One commit per step, pushed to `main`, deployed with `bin/kamal deploy`. Sections referenced by number are normative; do not re-derive their content here.

> Step 0 has already been done manually outside Claude Code: `rails new . --database=sqlite3 --css=tailwind --javascript=importmap` produced the vanilla skeleton committed as the first commit on `main`. Steps below build on that.

### Step 1 — Walking skeleton in production
**Goal:** the app is publicly reachable at its production URL before any feature code is written.

- Add gems: `solid_cable`, `solid_queue`, `solid_cache`, `rqrcode`, `standard`. Run `bundle install`.
- Configure Action Cable to use the `solid_cable` adapter (`config/cable.yml`).
- Configure SQLite paths for primary, cable, queue, cache per §3 and §13.
- Set `SOLID_QUEUE_IN_PUMA=true` so we don't run a second worker service.
- Add `config/deploy.yml` and `.kamal/secrets` per §13.
- Replace the default root with a placeholder `LobbiesController#new` that renders a single page reading "Set" and the Rails version.
- **Acceptance:** `https://onset.joaotorr.es` loads in production.

### Step 2 — Card primitives (pure Ruby + tests)
**Goal:** the only algorithmically interesting part of the app is correct and exhaustively tested.

- Implement `app/models/card.rb` (PORO) per §4.
- Minitest coverage:
  - For every pair of distinct cards, exactly one third card completes a Set.
  - The canonical 20-card cap set (any documented one) contains no Set.
  - `valid_set?` smoke tests on hand-picked positive and negative trios.
- **Acceptance:** `bin/rails test` passes. No UI changes.

### Step 3 — Game and Player models
**Goal:** rooms exist as DB records, but no game logic yet.

- Migrations for `games` and `players` per §4. **Skip** claim/no-set columns for now — added in Step 7.
- Validations, the `code` generator (uppercase, 6 chars, excludes confusable glyphs).
- Model tests covering invariants only (uniqueness, format, name length, name-uniqueness-within-game).
- **Acceptance:** in `bin/rails console`, `Game.create!` returns a game with a 6-letter code; duplicate codes are impossible by construction.

### Step 4 — Create-and-show a game (no realtime)
**Goal:** a host can create a game and see a placeholder board at a public URL.

- Routes: `root`, `POST /games`, `GET /games/:code`.
- `LobbiesController#new`, `GamesController#create`, `GamesController#show`.
- Board view: room code in big type, placeholder card boxes (text labels like "1·blue·oval·solid"), no SVG yet.
- **Acceptance:** visit `/`, click "Start a game", land on `/games/ABC123` with a static placeholder board.

### Step 5 — Phone joins via QR
**Goal:** two devices can sit in the same room.

- Render QR on the board view via `rqrcode`, linking to `/games/:code/players/join`.
- Phone landing: name input + 8 color swatches.
- `PlayersController#new` and `#create`; cookie-based session token; redirect to `/games/:code/controller`.
- Phone controller view: shows player's name and a placeholder "SET!" button. No game state yet.
- **Acceptance:** scan QR, join with a name, see your controller view; refresh the board and your name appears in the (still-static) scoreboard.

### Step 6 — SVG card rendering
**Goal:** the board *looks* like Set.

- `app/views/cards/_card.html.erb` per §10. IBM colorblind-safe palette. Stripe pattern. Three shapes.
- Replace placeholder boxes with the real partial.
- **Acceptance:** a freshly created game shows 12 visually correct Set cards on the board.

### Step 7 — Game lifecycle: deal 12 cards
**Goal:** a host can start a game and the deck is dealt.

- Add `Game#status` enum (`waiting`, `playing`, `ended`) and `Game#deck`, `#board`, `#discard` JSON columns. Migration.
- `POST /games/:code/start` (host only): shuffle deck, deal 12 cards into `board`.
- "Start" button on the board view, host-only.
- **Acceptance:** create game, host clicks Start, board shows 12 real cards.

### Step 8 — Claim flow (single device, full-page reload)
**Goal:** one player can call SET, pick 3 cards, and score — even if other devices need to refresh to see updates.

- Migration: claim/no-set columns on `games`, `claims` table, `Player#locked_until`, `Player#score`.
- `Game#try_claim!(player)` (atomic, with `lock!`) per §6.
- `Claim#submit!(card_ids)` validates the Set, updates score, replaces cards.
- Phone controller states from §8: idle, claim-active-mine (12-card grid). Auto-submit on third tap (with the 250ms delay from §11).
- **Acceptance:** one phone calls SET, picks 3, sees score change after refresh. Wrong picks lower the score. The board reflects updates after refresh.

### Step 9 — Realtime sync via Turbo Streams
**Goal:** updates propagate instantly to every connected device. No more refreshes.

- `Game.broadcasts_to` and `Player.broadcasts_to` per §7.
- `turbo_stream_from "game:#{code}"` in board and controller views; `turbo_stream_from "player:#{id}"` in controller view.
- `bin/rails test:system` covering: claim on one phone updates the board on another within 1 second.
- **Acceptance:** with two phones and a board open, action on any device propagates live everywhere.

**Resolved issue:** `spec/system/realtime_sync_spec.rb` was skipped as flaky. Two causes, both fixed:
phone and board actions redirected, and the page reload dropped the stream subscription for about
500 ms, losing any broadcast in that window. Every request also touched `last_seen_at`, which
broadcast a stale controller state that the `async` adapter could deliver after the real one. Actions
now answer `204 No Content` and rely on the broadcast, and `Player#seen!` records `last_seen_at`
without callbacks.

### Step 10 — Claim timeout (15s)
**Goal:** a held claim that doesn't submit auto-expires server-side.

- `ExpireClaimJob` enqueued on claim creation (`set(wait: Game::CLAIM_TIMEOUT.seconds)`). Idempotent: re-checks state on run.
- Countdown ring on phone (CSS animation driven by `data-claim-started-at`).
- Phone state from §8: claim-active-others ("Alex is calling SET! 4… 3…").
- **Acceptance:** call SET, ignore the timer, watch it auto-expire and unfreeze the board within 1s of the deadline.

### Step 11 — Wrong-claim lockout
**Goal:** a wrong submission penalizes the player and bars them for 15s (since ticket 106, 3 s when the claim cost a point and 15 s otherwise, §2 Round flow).

- On wrong claim, set `Player#locked_until = Game::CLAIM_TIMEOUT.seconds.from_now` inside the same transaction (since ticket 106, the lockout's own length from now: `Game::SHORT_LOCKOUT` when the claim is `penalized`, `Game::CLAIM_TIMEOUT` otherwise, §2 Round flow).
- Server rejects further claims from a locked player.
- Phone state: locked-out (SET button greyed out with countdown ring).
- **Acceptance:** deliberately submit a wrong Set, see your SET button disabled for 15s while others remain free (since ticket 106, 3 s when the wrong Set cost a point).

### Step 12 — No-Set mechanic
**Goal:** the table can collectively decide there is no Set, draw 3 more cards.

- "No Set" button in the controller's idle state.
- `Game#call_no_set!`, `#join_no_set!`, `#cancel_no_set!`. New SET claim cancels an active No-Set.
- `ExpireNoSetJob` (`wait: 15.seconds`); resolves immediately if all currently active players have joined.
- On resolution: deal 3 more cards (cap at 18 per §2).
- **Acceptance:** with a contrived board having no Set, call No Set, watch 3 cards deal at expiry. With multiple players, joining the call all-around resolves immediately.

### Step 13 — Game end + Play again
**Goal:** the game has a clean stop and restart.

- `Game#ended?` per §6 (deck empty AND no Set on board; since ticket 108, deck empty alone, §2 Round flow). The code has no such check: `ended?` is only the `status` enum's predicate, and the deal that empties the deck sets `ended` itself, in a correct claim's update or `Game#resolve_no_set!` (§6 Key invariants).
- End screen on board (final scoreboard, top-3 podium); end screen on phone ("Game over — final score: X").
- `POST /games/:code/restart` resets deck/scores, status → `playing`.
- "Play again" button (host only).
- **Acceptance:** play to deck exhaustion, see end screen, click Play Again, new game starts in the same room with fresh state.

### Step 14 — Stimulus polish
**Goal:** phone interactions feel instant and forgiving.

- `card_selection_controller` — local highlight state, deselect on re-tap, auto-submit at 3 with 250ms grace window.
- `countdown_ring_controller` — smooth visual, decoupled from server tick rate.
- Button enable/disable transitions tied to data attributes the server already broadcasts.
- **Acceptance:** misclicks during selection are recoverable; countdown rings render smoothly across devices.

### Step 15 — Idle game cleanup
**Goal:** dead rooms don't accumulate forever.

- `CleanupIdleGamesJob` per §12, scheduled hourly via `config/recurring.yml`.
- Cascading destroy on Game removes Players and Claims.
- **Acceptance:** in console, `Game.first.update_column(:updated_at, 25.hours.ago)`, run the job, the game is gone.

### Step 16 — Visual + UX polish (real screens)
**Goal:** the game looks and feels correct on a TV across the room and on a phone in hand.

- Card deal/remove CSS transitions.
- Tune palette saturation, stripe density, type sizes for TV viewing distance.
- Mobile layout tuning with a real phone, not just devtools.
- Cold-start mitigation: optional "Wake server" splash on the landing page (§16-decisions).
- **Acceptance:** subjective — sit on a couch with the board on a TV and a phone in hand; if it feels right, ship.

### Step 17 — Real-game test with humans
**Goal:** find the bugs only real play surfaces.

- 3+ friends, real TV, real phones, real network.
- Document what breaks; open issues, fix, re-test.
- **Acceptance:** a full game finishes without intervention.

### Conventions for every step

- Commit message starts with `Step N:` and references the step's goal.
- Tests added or updated as part of the step (not deferred to a "tests later" pass).
- After every step, `bin/rails test` passes locally and `bin/kamal deploy` succeeds.

---

## 16. Open items to confirm during implementation

- **Color presets for player choice** (8 distinct hex values that don't collide with the card palettes; the Classic card shades are picked apart from them, §10 Palette).
- **Squiggle SVG path** — the canonical Set squiggle is a specific bezier; pick one and commit to it.
- **Striped pattern density** — visually tune in browser; aim for clearly distinguishable from solid at TV viewing distance.
- **Auto-submit timing** — resolved: no auto-submit. An explicit Submit at three picks judges the claim at once, and the picks are judged when the time runs out otherwise (§11).
- **Cold-start mitigation** — consider a "Wake the server" splash on the landing page that does a low-cost ping while the user reads instructions.

---

