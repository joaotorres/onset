# 107: Cards overlap the text when the window is resized

Status: deployed
Kind: behavioural
Blocked by:
Priority: high
Feature: Page layout
Model:
Effort:
Changelog: Cards on the big screen shrink to fit beside the scoreboard instead of covering it when the window is narrow.

## Request

Cards overlap the writing when you resize the window.

## Spec references

- SPEC.md, Shared: 10. Cards and visual system, Component: the Big screen grid bullet (a card takes the largest size at which `cards / 3` columns fit the play area's width and 3 rows its height, never over `15rem`; follows the window live; its History line on ticket 107)
- SPEC.md, 8. Big screen (`/games/:code`): the opening paragraph (fits a laptop down to 1280px wide, the 26rem rail) and the Playing bullet (the card grid, the deck line, the arrive outline)
- SPEC.md, Shared: 10. Cards and visual system, Component: the player screen bullets (the rule the big screen now shares; the player screen already follows it)

## Scope

- The playing state of the big screen board, `app/views/games/_board.html.erb` (the `else` branch: the deck line and the card grid). Today each card is `h-[min(15rem,calc((100dvh-22rem)/3))]`, sized by the window's height alone, and the grid (`grid-rows-3 grid-flow-col auto-cols-max justify-center`) is as wide as its columns make it. In the play area `minmax(0,1fr)` of `main`, that overflows on both sides when the window is narrow for its height. Worked from the code: the play area is the window's width less 536px (2 × 40px padding, the 416px rail, the 40px gap), 744px at 1280 wide; at 1280×1024 a 15-card grid is 896px wide, so its last column runs about 36px into the rail, over the room tile and the scoreboard names
- New sizing: the card's width is the smaller of the play area's width share (`(width − (cols − 1) × 24px) / cols`, `cols` = `board.size / 3`) and the height share (`(height − 2 × 24px) / 3 × 5/7`), and its height at most `15rem`. CSS only, as the player screen's `_board_strip.html.erb` does it: a size container around the grid that takes the height left under the deck line (`flex-1 min-h-0`, `[container-type:size]`), `--cols` set from the board's size, the card sized with `cqw` and `cqh`. The builder picks the exact markup. The 24px gap, the centring, the 5:7 ratio, the `card-edge` span and the arrive outline stay
- A new system spec file for the playing big screen's fit, `spec/system/big_screen_fit/playing_spec.rb`, using the `resizable window` context and, where it fits, a shared helper in `spec/support/system/play_area_fit.rb` that checks every card against `#board`'s box and the rail, so a sweep could reuse it
- Must not touch: the waiting and ended branches of `_board.html.erb`, the announcement band (its 9rem height and its 112px cards), the rail, the deck line's words and look, the `_card` partial, the player screen's board

## Acceptance criteria

- At 1280×720, 1366×768, 1280×800, 1440×900, 1280×1024, 1280×1080 and 1920×1080, with 12, 15 and 18 cards on the board, every card (its wrapper's rect) lies inside `#board`'s box: left edge at or right of the board's left, right edge at or left of the board's right, and left of the rail's (`aside`) left edge (all within 0.5px)
- At those sizes the last row's bottom is at or above the announcement band's top, and the first row's top at or below the deck line's bottom
- At those sizes the page and `main` do not overflow (the `overflow` helper reads 0, 0, 0)
- Every card keeps its 5:7 ratio (width / height within 0.01 of 5/7) and the cards are all the same size
- At 1920×1080 with 18 cards each card is 240px tall (15rem), as today
- A card is never taller than 240px at any size checked
- Live resize: the page loaded at 1920×1080 with 18 cards, the window resized to 1280×1024 without a reload, every card is inside `#board`'s box and left of the rail
- The grid stays centred in the play area: at 1920×1080 with 12 cards the space left of the first column and right of the last differ by at most 1px
- The arrive outline still shows on cards the last replace dealt (an existing check, untouched)

## Verification

`bin/test-all && bundle exec standardrb`

Write first: `spec/system/big_screen_fit/playing_spec.rb`, which starts a game, sets `board` to 12, 15 and 18 cards and `deck` to the rest (as `start_with_claim_and_lock` in `spec/support/system/rail_fit.rb` does), and checks the criteria above at each size. Run it with `bundle exec rspec spec/system/big_screen_fit/playing_spec.rb` and show it red at 1280×1024 with 15 cards (the grid about 896px wide in a 744px play area), then make it pass. Keep the file under 8 s; split it by size group if it is not.

## Out of scope

- The big screen's layout below 1280px wide (the rail, the padding): the cards shrink there too, by the same rule, and nothing else changes
- The player screen's board, which already sizes its cards by its container's width and height
- The announcement band's cards and the found-set panels
- Changing the 15rem cap, the 24px gap or the number of rows
- A script that measures the window or the grid: the fit goes by sizes CSS knows

## Comments

Decided: the bug is the big screen's card grid in play, sized by the window's height alone, so on a window narrow for its height (1280×1024 with 15 or 18 cards, 1280×800 with 18, 1280×1080 with 12) it runs into the rail and covers the room tile and scoreboard text; worked from the code, not reproduced in a browser. Instead of: parking the ticket to ask which screen was meant.

Decided: cards take the largest size at which `cards / 3` columns fit the play area's width and 3 rows its height, never over 15rem, written into SPEC §10 Component, Big screen grid, because that is the player screen's own rule and the spec already asked for no horizontal scroll at 18 cards down to 1280px wide. Instead of: shrinking only at the window sizes the spec names, or letting the grid scroll sideways.

Decided: the fix covers the big screen board only, because a search of every card render found the others sized by their own box (the player screen board by `cqw`/`cqh`, the landing's fanned cards by `cqw`) or at fixed sizes inside a box they fit (How to play, the announcement band, the found-set banner, the tray). Instead of: also reworking those.

Decided: a CSS size container, as the player screen's board uses, because the spec's fit rules go by sizes the page knows without measuring, and it follows a live resize with no script. Instead of: a Stimulus controller that measures the window.
