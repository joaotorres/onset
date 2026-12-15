# 233: Podium rank text contrast on light player colours

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Accessibility
Model:
Effort:
Changelog: The rank on each podium bar sits on a dark chip, so it reads clearly on every player colour in both themes.

## Request

Podium rank text fails contrast: white on light player colours is under 3:1 for 3 presets in dark and 5 in light (.scratch/onset-v1/reviews/a11y-20261214.md §5)

From the accessibility audit a11y-20261214 (WCAG 1.4.3, Level AA). The audit's §5 has the ratio for every preset in both themes. DESIGN v6 chose white text on meaning fills deliberately, so this goes through the design pass.

## Spec references

No spec change. Covered by:

- Shared: 10. Cards and visual system > Visual system, "Text at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size", which the white rank on light presets breaks today
- 8. Big screen (`/games/:code`), Ended ("bars carry the real rank, so a tie reads #1 #1, and only a sole winner gets the ★") and Small windows
- DESIGN (`docs/design-system.md`, v26): Shared: Rules added in v26 (the podium rank chip); Shared: Themes (v6), the "Podium rank chip (v26)" row; Screens > Big screen (the light bullet and the small windows' Ended, portrait line); boards `rank-big-ended-light` and `rank-small-ended-p-dark`

## Scope

- `app/views/games/_board.html.erb`, the ended podium: the rank text moves from the bar itself into a chip inside it, a `<span data-podium-rank>` holding `#<rank>` as today. The chip: `gray-950` fill with white text in both themes (no `light:` variant, no per-preset or per-theme value in the markup), `display: inline-block`, line-height 1, padding `0.12em 0.32em`, radius `0.3em`, so it scales with the rank's font size. The bar keeps `background-color: <hex>D9`, its heights, radius, 2-1-3 slots, top padding (`pt-4`, `pt-2` under 900px tall) and centring; the rank's font size and weight (`font-display font-bold`, 48/36/36px, 30/24/24px under 900px tall) stay as built, on the bar or the chip, whichever the chip inherits them from. The bar's `text-white` goes to the chip
- The comment above the bar (`The rank stays white on the player's color in both themes, as meaning fills keep white text (DESIGN v6)`) is replaced by the v26 rule: the podium rank sits on a `gray-950` chip with white text, the same in both themes; the bar stays the player's color at 85% (DESIGN v26)
- `app/assets/tailwind/application.css`, Big screen small windows, ended: `[data-big-screen] [data-podium-bar]` keeps its 22px font size, line-height 1 and `--sw-end-bar-pad`; the chip takes the 22px from it. Add a rule only if the chip needs one there to keep its em padding and line-height
- Specs: the new examples below
- Must not touch: the ★, the names, the bot mark, the points lines, Play again, the Back to the main screen link, the bar heights and sizes by window, `Player::PRESET_COLORS`, the player screen's standings (dots only, no text on a player color), `Game#rank_of`

## Acceptance criteria

- On the big screen of an ended game, each podium bar holds one `[data-podium-rank]` chip whose text is the bar's real rank (`#1`, `#2`, `#3`; a tie for first reads `#1`, `#1`, `#3`, as `spec/system/big_screen_small/ended_spec.rb` already expects of the bars' text)
- The chip's computed `background-color` is `rgb(3, 7, 18)` (`gray-950`) and its `color` `rgb(255, 255, 255)`, under the dark theme and under the light theme alike, on a yellow `#F1C40F` bar (the audit's worst preset) as on any other
- The bar's computed `background-color` is still the player's color at 85% alpha (for `#F1C40F`, `rgba(241, 196, 15, 0.85)`)
- The chip's computed padding is 0.12em top and bottom and 0.32em left and right of its font size, its border radius 0.3em, line-height equal to its font size; its font size is the bar's as built: 48px for first and 36px for second and third at 1920×1080, 30px and 24px under 900px tall, 22px on a small window (375×667)
- The chip sits inside its bar: its bottom is above the bar's bottom for every bar at 1920×1080, 1280×720 and 375×667 with three players
- The existing fit and size specs (`spec/system/big_screen_fit/ended_*`, `spec/system/big_screen_small/ended_*`) stay green unchanged: bar heights, the podium's place and the play area's fit do not move

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- A system spec, `spec/system/podium_rank_chip_spec.rb` (under 8 s): an ended game with three players, the first on `#F1C40F`; on the big screen at 1920×1080 read `getComputedStyle` of the first bar's `[data-podium-rank]` (background, color, padding, border radius, line-height, font size) and of the bar (background), under the dark theme, then with the `theme` cookie set to `light` and the page reloaded, the same; at 1280×720 and 375×667 assert each chip's bounding box lies inside its bar's
- A request spec example in `spec/requests/games/ended_spec.rb`: the ended big screen renders a `[data-podium-rank]` inside each `[data-podium-bar]` with the `#N` text, and no `text-white` left on the bar element itself

## Out of scope

- Black or white rank text chosen per preset, or the rank drawn above the bar: the design pass chose the chip (DESIGN v26, Decisions)
- Redrawing the older ended boards (`back-big-ended-*`, `d-big-ended`, `bot-big-ended-dark`, `small-big-ended-p-light`): the v26 boards win for the rank
- Changing the player presets, the 85% alpha, the bar heights, or the ★, names and points
- Other contrast findings of the same audit: 234 (dark selected segment) and 235 (Color-blind palette) are their own tickets

## Comments

Decided: the design brief leaves the built ended boards (`back-big-ended-*`, `d-big-ended`, `bot-big-ended-dark`, `small-big-ended-p-light`) as they are and asks for new podium boards `rank-big-ended-light` and `rank-small-ended-p-dark`, which win for the rank. Ticket 215's top-right settings button sits outside the podium, so the code is the truth for that part. Instead of: redrawing the ended boards from the code first.

Decided: the design entry (DESIGN v26) retires the v6 rule "the rank stays white on the player's color in both themes, as meaning fills keep white text" and puts the podium rank on a `gray-950` chip with white text (20.13:1), the same in both themes, the bar staying the player's color at 85% (Shared: Rules added in v26; Shared: Themes (v6), Podium rank chip; Screens > Big screen), committed without asking, because this ticket's Request and the brief asked to change that rule and the design pass drew it so. Instead of: asking before changing the v6 rule.

Decided: no spec change, under Shared: 10. Cards and visual system > Visual system ("Text at least 4.5:1 on its ground ... whatever its size") and 8. Big screen, Ended, because SPEC already demands the contrast the build lacks and leaves the rank's look to the design system, which v26 settled. Instead of: a sentence on the rank chip in SPEC §8 Big screen.

Decided: the chip keeps the "#" before the rank ("#1", "#1", "#3" on a tie), because SPEC §8 Big screen, Ended says a tie reads "#1 #1" and `big_screen_small/ended_spec.rb` expects it; DESIGN v26's "both chips read 1" names the rank, not new text. Instead of: dropping the "#" inside the chip.

Decided: the scope is the podium bar alone, because a search of the views for text on a player color finds no other: player colors elsewhere are dots (scoreboards, standings, headers, pills), the player screen's top border strip, and the caller shades (claiming band and status panel), whose text the audit measured passing (4.59:1 and up), as are the join swatches' taken initials (6.19:1 and up). Instead of: rechecking every player-color surface in this ticket.

Decided: Priority normal, because the owner filed the audit's findings and the rank is also told by the 2-1-3 slot heights and the ★, so it is unreadable but not lost. Instead of: high.

Decided: Feature "Accessibility", shared with 229 to 232 and 236 to 238 from the same audit. Instead of: "Game lifecycle".

Decided: the bar stays a flex box (now `items-start`, so the chip is not stretched to the bar's height and its top sits at the built 16px/8px offset), and the chip carries `inline-block`, which a flex item computes as `block`; the system spec checks the chip's look and place, not its `display`. Instead of: turning the bar into a text-centred block so the chip computes `inline-block`, which drops the chip onto the bar's line box and moves it off the built top offset.

Decided: the system spec compares the chip's background with `gray-950` through the page's token probe (`color("gray-950")`), because Tailwind v4 computes it as `oklch(0.13 0.028 261.692)`, not the criterion's `rgb(3, 7, 18)`; it is the same colour, `#030712`. Instead of: a hex `bg-[#030712]` in the markup to make the computed string match.
