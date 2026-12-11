# 197: Start a game with a bot from the landing's A bot choice

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: AI opponent
Model:
Security:
Effort:
Changelog: You can start a game with a bot already in the room, at Easy, Medium or Hard, from the landing's new A bot choice.

## Request

Split from 194: the landing half. Let's allow adding a bot player from the initial "Start a game" screen.

## Spec references

- SPEC, AI opponent > Adding a bot from the landing (the whole section but Remembered, which is ticket 196)
- SPEC, AI opponent > Adding a bot (Who: a first bot can come with the room)
- SPEC, 8. Landing (A bot bullet)
- SPEC, §5 Routes (`POST /games` row, `bot_level`) and §5 Rate limits (the host's bot controls: a landing bot counts toward room creation's limit alone)
- SPEC, §17 Custom events (`game_created` `bot_level`)
- GLOSSARY: Bot, Host
- DESIGN v20: Shared: Rules added in v20 (the landing bullets); Components > A bot choice; Screens > Landing (ticket 08), the A bot bullet; boards `lvl-landing-d-light`, `lvl-landing-p-dark`

## Scope

- The landing form (`lobbies/new`): the **A bot** choice as DESIGN v20 Components > A bot choice draws it, a legend "A bot" over a four-segment track built as the mode toggle is (No bot, Easy, Medium, Hard, No bot checked by default), no JS, directly under the mode toggle and before Hide scores on phone and desktop. Easy, Medium and Hard submit `bot_level=easy|medium|hard`; No bot submits no `bot_level`
- `GamesController#create`: after `Game.create!`, with `bot_level` one of `easy`, `medium`, `hard`, add one bot at that level through the model's add-bot path (the same name, `Player.bot_name`, and readiness an add-bot tap gives), before the redirect to the creator's join page. Any other value or none adds no bot and is no error. The bot's color: the first free color in `Player::PRESET_COLORS` order not among the creating User's `preferred_colors`; for a guest, or a User with none, the first preset color. Give `Game#add_bot!` an optional list of colors to skip (default none) rather than a second add path; the add-bot control keeps calling it as now
- `game_created` gains `bot_level`: `none`, `easy`, `medium` or `hard`, the bot actually added. The landing's bot sends no `bot_added`
- The landing's layout specs (`spec/system/landing_layout_spec.rb`) updated to v20: phone 375×667 the page scrolls vertically (about 791px built), Start a game and its sub-line inside the first 667px, no horizontal scroll; desktop 1280×860 no scroll, the card about 92px taller
- Must not touch: the add-bot control, the remove control, the waiting screens, the join page's color logic (it already shows taken colors), `last_game_options` (tickets 195 and 196), the bot controls' rate limit

## Acceptance criteria

- The landing shows "A bot" with No bot, Easy, Medium and Hard, No bot checked, under the mode toggle and before Hide scores, on phone and desktop, with keyboard focus visible as the mode toggle's
- `POST /games` with `bot_level=medium` creates a room with exactly one Player, a bot named "Medium bot", `bot_level` `medium`, ready, colored the first preset color, and still redirects to the creator's join page, which shows that color taken
- `bot_level` missing, empty, `none`, `extreme` or an array adds no bot and the room is created as before
- Logged in with `preferred_colors` starting with the first preset color, the bot takes the first preset color not in the list; with all three preferred colors at the front of the preset order, the fourth
- A guest gets the first preset color for the bot
- The creator's join page (or player screen, once ticket 193 joins straight in) receives `game_created` with `bot_level: "medium"`; without a bot, `bot_level: "none"`; no `bot_added` is sent for the landing's bot
- The big screen and the host's player screen of such a room show the bot with its bot mark and its remove control, as any added bot
- Creating rooms with a bot does not count toward the host's bot controls limit: 30 add-bot taps still pass after one
- Phone 375×667: Start a game and its sub-line fully inside the first screen, no horizontal scroll; desktop 1280×860: no scroll
- Every spec file stays under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Write first: request specs in `spec/requests/lobbies_spec.rb` or a new `spec/requests/games/landing_bot_spec.rb` for `bot_level` (each level, each invalid value, the color for a guest and for a User with preferred colors, `game_created` `bot_level`, the bot controls limit untouched); a model spec for `Game#add_bot!` skipping the given colors; the landing layout spec's phone and desktop measurements; one system spec choosing Easy and pressing Start a game, then seeing "Easy bot" on the join page's taken color and the player screen roster.

## Out of scope

- Remembering the choice for a logged-in User (ticket 196)
- More than one bot from the landing, or a count per level
- The level control on a bot (ticket 198)
- Any change to how the add-bot control picks a bot's color

## Comments

Decided: `Game#add_bot!` takes an optional list of colors to skip, the landing's call passing the creating User's preferred colors, because one add path keeps the name, lock and race handling in one place. Instead of: a second add method for the landing.

Decided: No bot is a radio with an empty `bot_level` value, which the server reads as no bot, because DESIGN v20 (Components > A bot choice) says "empty for No bot" and the radio must stay in the group. Instead of: a No bot radio with no name, sending no `bot_level` at all.

Decided: the phone layout spec checks Start a game's sub-line ends inside 667px and the page scrolls down only, not the "about 791px" height, because the page built measures 909px (the figure with its How to play link is 148px, taller than the design's count) while the sub-line still ends at 649px. Instead of: asserting the 791px estimate.

Deferred (minor): Make SPEC §8 Landing say the A bot choice submits an empty `bot_level` for No bot, as built and as this ticket's Decided line and DESIGN v20 say, in place of "nothing for No bot". From quick review 20261210-183841. Filed as 202.
