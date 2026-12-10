# 90: One home for the room's free colors and for the host check

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: AI opponent
Model: fable
Security: yes
Effort:
Changelog: Behind the scenes: the room's free colors and the host check each have one home.

## Request

Deferred from 68. Behind the scenes: one home for the room's free colors and for the host check. The first free preset color and "every color taken" are worked out in `Game#add_bot!` and `Game#full?` (`app/models/game.rb`), again in `PlayersController` (`free?`, `first_free_color`, `color_for_rerender` and the room-full check) and a third time in `spec/support/create_player.rb`, which ticket 86 said would call a model method if the bot add brought one: one method on `Game` for the free preset colors, used by all of them, before removing a bot (ticket 48) adds another. `cookies.encrypted[:host_game] == game.code` is written five times (`BotsController#create`, `GamesController` three times, `PlayersController#creator?`): one `host?` beside `host_limit_key` in `ApplicationController`, used by all five, so the bots tickets still open (48, 62, 70) check the host one way. No behaviour change. The host check touches security.

## Spec references

No spec change: the behaviour stays as these headings already decide it.

- SPEC.md, Shared: 4. Data Model > `Player` (Validations, The 8-player cap: eight presets, each unique in a room)
- SPEC.md, 8. Join page (the first free color in preset order comes selected; after a clash, the next free color after it, wrapping; any other re-render keeps a free choice; every color taken is a full room)
- SPEC.md, AI opponent > Adding a bot (Who: the `host_game` cookie; Name and color: the first free color in preset order; Levels: "Room full" with every color taken)
- SPEC.md, Shared: 5. Routes (URL surface `403` for Start game, Play again and the bot controls without the cookie; the `POST /games/:code/bots`, `/start` and `/restart` rows; Rate limits, the host's room actions keyed by `host_limit_key`)
- SPEC.md, Shared: 17. Telemetry > Custom events (`player_joined`'s `is_creator`: this browser holds the room's `host_game` cookie)

## Scope

**The room's free colors, one method on `Game`.**

- `Game#free_colors`: the presets (`Player::PRESET_COLORS`) no player of the room holds, in preset order, read from the database on each call, never from the `players` association's cache, which holds the unsaved join `PlayersController#create` builds (so a failed join never counts its own posted color as taken)
- `Game#full?` becomes "no free color"; `Game#add_bot!` takes the first free color from it, still inside the lock, after the lock is taken
- `PlayersController`: the first free color, the free-choice check behind the re-render, the next free color after a clash (preset order, wrapping) and the room-full check all derive from `@game.free_colors`, read once per request and read again after a failed save, as the color owners are today. The owners (`@color_owners`, for the faded swatches' initials and titles) stay where they are
- `spec/support/create_player.rb` defaults its color to the room's first free color from the model method; with none free the model's validations still raise

**The host check, one method in `ApplicationController`.**

- `host?(game)`, private, beside `host_limit_key`: true only when this browser's encrypted `host_game` cookie equals the room's code, exactly as the comparison reads today, so a browser with no cookie is never the host. Exposed to views with `helper_method`
- Used by all five checks: `BotsController#create`, `GamesController#start` and `#restart`, the join page's "Use this screen as the big screen instead" link and `player_joined`'s `is_creator` (`PlayersController`, which loses `creator?`)
- `GamesController#show` drops `@is_host`: no view reads it

Must not touch: what any page, answer or event shows, the routes, the rate limits and their keys, the `host_game` cookie's writing in `GamesController#create`, `Player#host?` (the `host_player_id` column, ticket 70's), and the specs ticket 94 moves onto `create_player`.

## Acceptance criteria

- `Game#free_colors` returns all 8 presets in preset order for an empty room, and leaves out exactly the colors its players hold, bots included, keeping preset order
- `Game#free_colors` does not count a player built on the room's `players` association but not saved
- `Game#full?` is true exactly when `free_colors` is empty
- No code in `app/` or `spec/support/` outside `Game#free_colors` subtracts the room's colors from `Player::PRESET_COLORS` or searches the presets for a free one
- `cookies.encrypted[:host_game]` is compared with a room's code only inside `ApplicationController#host?`; `host_limit_key` and `GamesController#create` stay its only other readers and writer
- Every existing spec passes unchanged: the join page's preselected, kept and moved-on colors and its full room, the add-bot control's Room full, a bot's color, `create_player`'s color, the `403`s for Start game, Play again and adding a bot without the cookie, the big screen link on the creator's join page only, and `is_creator`

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- Model specs for `Game#free_colors` (empty room, taken colors with a bot among them, preset order kept, an unsaved built player not counted) and for `full?` against it
- A request spec, if none covers it yet, that a browser with no `host_game` cookie gets `403` from Start game, Play again and adding a bot, and one holding another room's cookie does too, so `host?` is pinned before it moves

## Out of scope

- Removing a bot (48), its rate limit (62), the host's player screen and `host_player_id` (70): they use these two methods when built
- Renaming `Player#host?` or the `is_creator` event property
- Moving the color owners or the swatch rendering out of the join page
- Any change to the spec helpers ticket 94 lists

## Comments

Decided: no spec change, because SPEC §4 The 8-player cap, §8 Join page, AI opponent > Adding a bot and §5 Routes already decide every behaviour these methods carry and the ticket changes none. Instead of: naming the two methods in the spec.

Decided: `Game#free_colors` reads the room's colors with a fresh query on each call, because `PlayersController#create` builds the join on `@game.players`, so the association's cache would count the posted color as taken and move a free choice on after a name error. Instead of: reading `players` as `full?` does today.

Decided: the host check is `host?(game)` in `ApplicationController`, taking the room, because `BotsController` holds the game in a local and `GamesController` and `PlayersController` in `@game`. Instead of: a no-argument `host?` reading `@game`.

Decided: `GamesController#show` drops `@is_host` instead of setting it through `host?`, because no view or spec reads it and the big screen shows the host controls to every browser (SPEC §8 Big screen). Instead of: keeping a dead assignment.

Decided: Security yes, because the build moves the check that decides who may start, restart and add bots, though who may do them does not change. Instead of: no flag on a refactor.

Decided: Model fable, because a slip in the one host check every host action and the open bots tickets go through would let a stranger act as the host, and reads like a rename in review. Instead of: empty.

Decided: Priority normal, because it is a behind-the-scenes change that the open bots tickets build on. Instead of: low.

Decided: Feature AI opponent, because the ticket is deferred from 68 and readies the bot controls. Instead of: Waiting room.

Decided: 70 and 48 are now blocked by 90 (62 waits on 48 already), because 70 adds the host browser's check to the join and 48 the bot removal's check and its free color, and each should use the one home rather than add a sixth copy. Instead of: building 90 after them and widening its scope to their copies.

Deferred: Behind the scenes: `PlayersController#color_for_rerender` still walks `Player::PRESET_COLORS` (`rotate(index + 1).find`) to find the next free color after a clash, which this ticket's criterion "No code in `app/` or `spec/support/` outside `Game#free_colors` subtracts the room's colors from `Player::PRESET_COLORS` or searches the presets for a free one" rules out. Find the next free color from `@game.free_colors` instead (the first free one after the posted color in preset order, wrapping to the first free one), so `Game#free_colors` is the only place that reads the presets for a free color, and check every other place that rotates or filters `Player::PRESET_COLORS` (`app/` and `spec/support/`). No behaviour change: the join page's re-render keeps its current rules. Filed as 118.

Decided: the leftover preset walk is a Deferred follow-up from the quick review 20261202-204819, because the criterion is plain and the fix changes nothing a user sees. Instead of: a pending decision.

Deferred: Behind the scenes: `spec/models/game_spec.rb:68` still defines `let(:presets)`, which shadows the shared `presets` helper in `spec/support/presets.rb` that ticket 102 and this ticket's one-home rule left for every spec to use, against CLAUDE.md Testing, "never as a second copy". Delete the `let`, use the support helper, and check no other spec under `spec/` defines `presets` or lists `Player::PRESET_COLORS` again. No behaviour change. Filed as 159.

Decided: the shadowing `presets` let is a Deferred follow-up from the deep review 20261202-205336, because it is a plain fix with no user-visible change. Instead of: a pending decision.
