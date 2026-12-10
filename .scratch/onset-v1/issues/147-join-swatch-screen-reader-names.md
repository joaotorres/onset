# 147: Name the join page's color swatches for screen readers

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Waiting room
Model:
Effort:
Changelog: Screen readers now announce the join page's colors as "Color 1" to "Color 8", and a taken one as "Color 3, taken by Alex".

## Request

Deferred from 145. Name the join page's color swatches for screen readers, "Color 1" to "Color 8" by preset order as the name and colors page names them, and a taken one "Color N, taken by NAME".

## Spec references

- SPEC §8 Join page (`/games/:code/players/join`), first paragraph: the swatches' screen reader names (new, ticket 147)
- SPEC Accounts, Name and colors, The page: the "Color 1" to "Color 8" naming this matches

## Scope

- The join page's color fieldset ("Pick a color"): each swatch's visually hidden radio gets an accessible name. A free swatch is "Color N", N its 1-based place in `Player::PRESET_COLORS`; a taken one is "Color N, taken by NAME", NAME the taking Player's whole name, a bot's included ("Color 3, taken by Easy bot")
- The name is the same whether the swatch is selected or not: the radio's checked state carries that. The visible ✓ and the taker's initial add nothing to the name
- Taken radios stay `disabled` as today, and free ones keep their `id`s, `name` and values, so the form posts and re-renders exactly as now, the race re-render and a full room included
- Must not touch: how the page looks (no visible text, class or layout change; the `title` tooltip on a taken swatch may stay), the selected-color rules (§8 Join page, second paragraph; ticket 145), the Continue as NAME view, any other page's color dots

## Acceptance criteria

1. On a fresh join page each of the 8 color radios has the accessible name "Color 1" to "Color 8" in preset order, and the selected one keeps its name
2. In a room where a player named "Alex" holds the third preset color, that radio's accessible name is "Color 3, taken by Alex" and it is still disabled; a bot's taken color names the bot ("taken by Easy bot")
3. A re-render after a lost color race, and a full room, give the same names (taken ones with their taker)
4. The page's markup otherwise renders as before: no visible text added, same classes, the join still posts `player[color]`
5. A name with HTML characters in it is escaped in the accessible name

## Verification

`bin/test-all && bundle exec standardrb`

Write first: a request or system spec on the join page that finds each color radio by its accessible name (Capybara `find_field("Color 1")` or `have_field("Color 3, taken by Alex", disabled: true)`), for a fresh room, a room with a taken color and a bot, and a full room.

## Out of scope

- The name and colors page's swatches and the stats page's dots (ticket 145 names those)
- The color dots beside player names on the game screens: decorative, the name beside each says who it is
- Any change to the swatches' look, the "Faded colors are taken" hint or the color error wording

## Comments

Decided: the join page's swatches are named in SPEC §8 Join page, a free one "Color N" by preset order and a taken one "Color N, taken by NAME" with the whole name, the name not changing with selection, because the request asks for exactly those words and a radio already announces its checked state. Instead of: "Color N, selected" names, or only the initial for a taken one.

Decided: the fix covers the join page's swatches only, after searching every view that draws a player color: the other uses are dots beside a player's name on the big screen, player screen and announcements, which read by the name next to them, and the name and colors page and stats dots are named by ticket 145. Instead of: labelling every color dot in the app.

Decided: Kind stays behavioural, no design pass, because accessible names change nothing a sighted player sees and DESIGN leaves accessible names' words to SPEC. Instead of: a visual ticket waiting on a board.

Decided: not Blocked by 145, though both touch the join page, because this only names the radios and 145 changes which one comes selected; 145 builds first anyway at normal priority. Instead of: waiting on 145, which as a security ticket may wait for the owner's review.

Decided: Priority normal, Feature Waiting room (the join page's color tickets 74 and 118), no Model or Security flag, because unnamed radios leave a screen reader user unable to tell the colors apart on the one page every player uses, yet the fix is plain markup with no logic or account data. Instead of: low as polish, or Feature Accounts, the ticket it was deferred from.
