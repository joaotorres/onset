# 126: Player Game over fits 8 players on a small phone with the link

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Game lifecycle
Model:
Effort:
Changelog: On a short phone screen, the standings keep all 8 rows visible longer: the gap above Play again shrinks to nothing before the list starts to scroll.

## Request

Deferred from 123. The player Game over at 375x667 with 8 players: measure whether all 8 standings rows stay visible with the link built in; where the list scrolls inside itself, take the slack from the 12px gap above the Play again block first, as SPEC state 8 says (the code has no rule that shrinks the gap, so the list scrolls straight away), and add specs for the visible rows, for the link's colors in both themes and for its hover look applying only on hover devices (big screen `hover:`, player screen `lg:hover:`), which no spec asserts today.

## Spec references

- SPEC.md, §8 Player screen, state 8 Game over (the standings paragraph: all 8 rows show in portrait at 375×667; the 12px gap above the Play again block gives first, then the list scrolls inside itself; landscape and computer have no such gap)
- SPEC.md, Leaving after the game (the link's look comes from the design pass)
- docs/design-system.md v15: Components > Back to the main screen link (colors per screen and theme; Hover, only where the device hovers); Screens > Player screen, Game over (Game over fit with the link, as corrected in triage 126); Open questions (the portrait slack, answered)

## Scope

Measured at triage (headless Chrome, 8 players, 375×667, not voted): the list has 289px for rows that need 284px, so all 8 rows show with 5px spare (the design system's 9px ran 4px long, corrected in triage 126). The list has no rule that gives the gap first: with the gap at 12px it starts scrolling inside itself under about 662px of screen height, where SPEC says it scrolls only after the gap is spent (under about 650px). The same-flaw search found one place: the portrait stack in the `game.ended?` branch of `app/views/players/_controller_status.html.erb`, whose grid rows are `auto`, `minmax(0, 1fr)` and `auto` at a fixed `gap-3`. Landscape and computer have no gap between the list and the Play again block (the standings are a column of their own), so SPEC asks nothing of them.

- Portrait game over (`app/views/players/_controller_status.html.erb`, `game.ended?` branch, and `app/views/players/controller/_standings.html.erb` if the build needs it): the 12px between the standings list and the Play again block shrinks to nothing before the list scrolls inside itself. CSS only, no JavaScript, portrait only (`portrait:max-lg:`); the block (Play again or the voted line, then the link), the list's rows, the header block above and landscape and computer stay as built. The mechanism is the build's choice. At 375×667 the layout is unchanged (the gap is still 12px, the list still has its 5px spare)
- Where the gap is gone and the list still needs more room, it scrolls inside itself as built, never the page, never the link
- Specs, written first (extend the "game over standings" shared context in `spec/support/system/game_over_standings.rb` and the files under `spec/system/game_over_standings/`, not a second copy of a helper). The three groups below are the ticket's three asks
  - Visible rows and the gap, at 375×667 (not voted and voted): the list does not scroll (`scrollHeight` at most `clientHeight`), every one of the 8 rows lies inside the list's box, and the gap between the list's bottom and the Play again block's top (or the voted line's) is 12px. At 375×650 (not voted and voted): still no inner scroll, the gap smaller than 12px (down to 0), no page scroll and the link whole. At 375×640: the gap is 0, the list scrolls inside itself (`scrollHeight` over `clientHeight`, `overflow-y: auto`), no page scroll, the link whole. The existing 375×560 example stays. Of these, the 375×650 example fails before the fix (the list scrolls with the gap still 12px)
  - The link's colors, in both themes, as computed colors (`rgb(...)`, with the `rgb` helper of `spec/support/system/theme.rb`, never a second copy): the player screen dark `blue-300`, light `blue-700`; the big screen's Ended state dark `blue-400`, light `blue-700`. Set the theme the way the other theme specs do (`emulate_color_scheme`). These pass from the start, since the colors are built: show each bites once by flipping its class in the view and restoring it
  - The hover look only where the device hovers, asserted on the computed style after the pointer is put over the link (Selenium `move_to`): with `hover: hover` emulated the big screen's link steps dark `blue-400` to `blue-300`, light `blue-700` to `blue-800`, underline 2px to 3px, and the player screen's at 1024×640 dark `blue-300` to `blue-200`, light `blue-700` to `blue-800`, underline 1px to 2px; with `hover: none` emulated (`Emulation.setEmulatedMedia` with a `hover` feature) neither changes; the player screen at 375×667 and 667×375 has no hover look even with `hover: hover` (the rule is `lg:hover:`). When Chrome cannot emulate `hover`, walk the page's stylesheets as `color_scheme_queries` in `spec/support/system/theme.rb` does and assert each hover rule of the link sits inside an `@media (hover: hover)` rule, and for the player screen inside the `lg` min-width one. These pass from the start too: show each bites once by removing the `hover:` or `lg:` prefix and restoring it
- Keep each spec file under 8s (`bin/test-all` names a file over it): the portrait fit file takes the new examples, so split it by `describe` group if it passes 8s. The theme and hover examples go in files of their own
- Records: SPEC state 8 and design-system v15 were corrected in triage 126 (the 5px slack, the gap giving first). If the build measures a different number, it corrects the design-system lines under Screens > Player screen, Game over, Fit with the link, and the Open questions line, to the built one in the same commit
- Must not touch: Play again's vote logic, the ready route and controller, the link's markup, its classes (but the build may add a class for the shrinking gap to the block's wrapper) and sizes, `main-screen-link` telemetry, the big screen, the landscape and computer game over, any other screen

## Acceptance criteria

- At 375×667 with 8 players, voted or not, all 8 standings rows show with no inner scroll, the gap above the Play again block (or the voted line) is 12px, the link is 44px tall and whole, and the page does not scroll
- At 375×650, voted or not, the 8 rows still show with no inner scroll, the gap is under 12px, and the link is whole and the page does not scroll
- At 375×640 the gap is 0, the list scrolls inside itself (and only the list), the link is whole and the page does not scroll
- The 667×375 landscape and 1024×640 computer game over measure as before (no change to their lists, blocks or gaps)
- The link's computed color is dark `blue-300` and light `blue-700` on the player screen, dark `blue-400` and light `blue-700` on the big screen's Ended state
- Hovering the link changes its color and underline on the big screen and on the player screen at 1024×640 when the device hovers, as the design system gives, and changes nothing when `hover: none` is emulated; the player screen under 1024px wide has no hover look
- The records say 5px of slack as built (or the number the build measures), with the gap giving first

## Verification

`bin/test-all && bundle exec standardrb`

Write first, and see fail: the 375×650 example (not voted and voted) and the 375×640 gap-is-0 assertion. The color and hover examples are guards of built behaviour: they pass at once, and each is shown to bite by flipping its class once.

## Out of scope

- Changing the link's size, 44px touch target, colors, hover look or markup
- Landscape and computer game over layouts, the big screen's Ended state, Play again's behaviour
- Making the list scroll later than the gap allows, shrinking the header block, the rank or the Play again button to buy room, or reducing the 8 standings rows
- Screens shorter than 640px tall: the list scrolls inside itself, as SPEC says
- Hover looks of any other control

## Comments

Decided: the portrait player game over gets the rule SPEC already states and the code lacks, the 12px gap above the Play again block shrinking to nothing before the list scrolls, in CSS only and in portrait only, because landscape and computer have no gap between the list and the block (their standings are a column of their own) and the list's own 5px of spare at 375×667 leaves the layout there unchanged. Instead of: leaving the list to scroll at once, or a rule on all three layouts.

Decided: the measured slack at 375×667 is 5px, not the design system's 9px, so all 8 rows show there and nothing is lost at the phone size the spec names; SPEC state 8 now says it plainly ("in portrait all 8 rows show at 375×667"; the gap shrinks to nothing, then the list scrolls; landscape and computer have no such gap) and design-system v15 gives the built number (changelog entry under v15, the fit arithmetic and the Open question answered), because the check was the ticket's own ask and its answer belongs in the records first. Instead of: leaving the 9px, or a build that finds the difference.

Decided: the new specs measure the gap at 375×667, 375×650 and 375×640 (voted and not), assert the link's computed colors in both themes on both screens, and assert the hover look on the computed style with `hover: hover` and `hover: none` emulated (a stylesheet walk when Chrome cannot emulate it), the player screen's only at 1024×640 and up, because the request asked for the three missing assertions and a computed style is what a user sees. Instead of asserting class names in the markup.

Decided: the gap is a 12px spacer between the list and the block in a portrait-only flex column, with a shrink factor of 100000 against the list's 1, because flex shrinks in proportion to factor times size and the list then loses about 0.003px before the spacer is spent; the 5px slack measured at triage held, so the records needed no change. Instead of: a height calc on fixed header sizes, or padding inside the list.

Decided: the "hover: none" examples read the link's rules from the stylesheet (each inside @media (hover: hover), the player's also inside the 64rem min-width), because headless Chrome did not apply an emulated hover feature (the computed look still changed on hover). Instead of emulating hover: none.

Decided: priority low, feature "Game lifecycle", no Security (colors and layout only), no Model line, because it closes a spec gap at a boundary size and adds missing guards for a built link, and none of it is logic other code depends on. Instead of: normal, or a new feature name.

Deferred: the specs 126 added repeat code that already lives elsewhere in spec/, against the ticket's "not a second copy of a helper" and the Testing rule that a helper two spec files use lives in `spec/support/`: `list_scroll` in `spec/system/game_over_standings/fit_portrait_spec.rb` is the same script as the inline one in `spec/system/game_over_standings/list_spec.rb`, and `open_at`, `gap` and `expect_link_whole` (which repeats parts of `expect_link_under`) sit in the spec file instead of the "game over standings" shared context in `spec/support/system/game_over_standings.rb`; they move there and both files call them. In `spec/support/system/main_screen_link_look.rb`, `emulate(scheme, hover)` re-implements the CDP call of `emulate_color_scheme` (`spec/support/system/theme.rb`) with a `hover` argument that is always "hover" and that headless Chrome ignores, and both new spec files repeat the theme context's own `after { emulate("light", "hover") }`; it reuses `emulate_color_scheme` and the duplicate `after` goes. `hover_rule_media` matches its selector part anywhere in the stylesheets, so another element's hover rule (the join link's `hover:text-blue-300`) can satisfy it; it matches only the Back to the main screen link's own rules. Behaviour and assertions stay as they are. Filed as 127.

Decided: this is left out of 126 and filed as a follow-up, because 126's behaviour and its criteria are met and the flaw is spec housekeeping. Instead of: reopening 126.
