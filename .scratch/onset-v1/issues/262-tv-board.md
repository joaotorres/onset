# 262: TV screen: the board

Status: deployed
Kind: visual
Blocked by: 261
Priority: high
Feature: TV screen
Model:
Effort:
Changelog: The TV screen shows the cards while you play, marks the picked, found and wrong ones, outlines new ones and says how much of the deck is left.

## Request

Split from 257, part 3 of 5. While playing, the TV screen shows the cards as one `<svg>`, with the borders on picked, found and wrong cards, the outline on newly dealt ones, and the deck line.

## Spec references

- SPEC.md, TV screen (`/tv`) > What it shows (Playing); How it updates (Swapped only when changed; Countdowns and fades); How it is built and drawn (The board is one `<svg>`)
- SPEC.md, §10 Card Rendering: Component; Palette; Text alternative; Animations keep their clock
- SPEC.md, §11 (claim borders, arrival outline); §8 Big screen (the deck line, Deck levels)
- DESIGN (`docs/design-system.md`, v30, ticket 257): Shared: Tokens (Card palettes); Shared: Rules added in v30; Components > Claim border (the TV screen row and its v30 bullet), Deck level line, TV status row; Screens > TV screen (The board; rows Playing). Boards `tv-play-720-dark`, `tv-play-1080-dark`

## Scope

**One home for the shapes.** Extract what `cards/_card` draws inside its `<svg>` (oval, squiggle, diamond, the stripes pattern, the color mark) so the shared partial and the TV board both render it, never a second copy. The pattern id becomes an input: `cards/_card` keeps its random one, the TV board passes one made from the card, so it is the same on every request. No other page's card markup or look changes.

**The board**, in the left column under the status row, while playing: one `<svg>` with the design's `viewBox` for 12, 15 or 18 cards, each card in a `<g transform="translate(x y)">`, 3 rows flowing into columns in the big screen's order. Card colors follow the `card_colors` cookie, Classic without one, in the TV's own CSS file as fixed hex, with the color mark for Color-blind only.

**Card names.** Each card's `<g>` has its name for a screen reader (for example `role="img"` with `aria-label`), number, color, shading and shape in `CardsHelper`'s words, the color word of the card colors shown. Take the words from the helper, not a second table.

**Borders**, strokes inside the `<svg>` in card units: yellow for picks, green for a found Set, red for a wrong one, from `Game#claim_border`; the arrival outline on the cards last dealt, fading over its 3 s by opacity from the moment the server stamped, with ticket 261's clock offset, so a swap never starts it again and a screen opened late does not play it.

**The deck line** at the right end of the status row, as `games/_deck_line` words it: the count, or the level and its marker with Deck levels.

Must not touch: what `cards/_card` renders for its callers, the claim borders and outline on the other screens.

## Acceptance criteria

- `cards/_card` renders the same markup as before but for its random id, its existing spec passes unchanged, and the shape paths appear once under `app/`
- With 12, 15 and 18 cards the board is one `<svg>` with the cards in the big screen's order, each in a `<g transform="translate(...)">`
- Two state requests while playing return identical bodies with striped cards, a claim open, and just after a deal; no id is repeated in the page
- With the Color-blind cookie the shapes take that palette and show the color mark; without it, Classic and no mark
- Each card reads its name once to a screen reader, for example "two green striped squiggles" in Classic, with that palette's word in Color-blind
- A pick on a player's phone gives its card the yellow border on the TV; a valid claim the green one on its 3 cards, a wrong one the red
- Newly dealt cards have the outline, and it is gone 3 s after the deal; a swap in the middle of the fade does not restart it, and a page opened after 3 s shows none. A picked card that just arrived shows both, apart
- The deck line reads as the big screen's does in a plain room and at each level of a Deck levels room
- At 1920×1080, 1920×980, 1536×780 and 1280×720, measured in a real page with 18 cards, 8 players of 20-character names and a bordered card at each corner of the board: no page scroll, the board inside its 61.5vw by 65.5vh, no border cut or touching the next card's
- The banned-features spec passes

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: a view spec for the board (order, transforms, names, palettes, ids) beside `spec/views/cards/card_spec.rb`; request examples for the identical body with cards; system specs for the borders, the outline's clock and the fit. Run `bundle exec rspec spec/views/cards spec/system/card_colors spec/requests/card_colors_spec.rb` before and after moving the shapes.

## Out of scope

- The announcement band (263): its 16vh stays empty under the board
- The ended state, the redirects and the 406 message (264)

## Comments

Decided: the corners of the borders and the outline follow the built card's radius of 12 (19.5, 15 and 25.5 at the middle of the stroke), and DESIGN's v30 bullet now says so. Instead of: its 27, 23 and 33, drawn on a mock card with a radius of 18, which thin the outline and the gap at the corners.

Decided: when the server's clock cannot be read, the outline fades by the TV's own clock, so on a TV whose clock is off it can show late or not at all. Instead of: never showing it there.

Decided: the specs that keep one source for the palette and one deck level marker now allow the TV's own, and the palette one checks that `tv.css` has the same six colors. The ticket asks for fixed hex there, and the TV does not load Tailwind. Instead of: sharing the app's stylesheet or partial.

Decided: fixed a race in 261's lost connection spec, which let an answer go before reading the count it waits on and failed on a busy machine. Instead of: rerunning until it passed.

Decided: `bin/next-ticket --check` flags gem advisories only (bootsnap, kamal, rdoc, rubyzip), so they are left to fix-check; the importmap audit and Brakeman, run on their own, found nothing. Instead of: updating gems here.

Deferred (batch tv-specs): keep one copy of two TV spec helpers: `rgb_of` in `spec/system/tv_screen/board_look_spec.rb` does what `ThemeHelpers.rgb` does, and `css` in `spec/support/system/tv_screen.rb` (from 260) what `style` in `spec/support/system/theme.rb` does. Also check in `spec/requests/tv_playing_spec.rb` that `/tv/:code/state` draws the Color-blind board when its cookie is there, not the page alone. Filed as 265.

Deferred (park): Name the arrival look's length once: add a constant to `app/models/game.rb` beside `FOUND_SET_TIME` and `RESULT_TIME` (3 seconds), use it for the two `ClearLastDealtJob.set(wait: 3.seconds)` calls there and for `fade_for: 3000` in `app/views/tvs/_board.html.erb`, and have that partial and `app/views/tvs/_band.html.erb` turn a time into the ms `tv.js` reads through one helper instead of `(dealt_at.to_r * 1000).to_i` in one and an `ms` lambda in the other. Nothing a user sees changes. Parked in docs/tidy-backlog.md.
