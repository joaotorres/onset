# 186: The claim border: yellow picks on every screen, red on a wrong claim or a time's up

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Claiming a SET
Model:
Effort:
Changelog: A claim's picks now wear a yellow border on every screen, and turn red for 5 seconds after a wrong claim or a time's up; the Wrong and Time's up panels no longer show cards, and Time's up says how many cards were picked.

## Request

Split from 185. A claim's picks wear one yellow border on the big screen and every player screen, the claimer's own included, in place of the pick ring in the claimer's color and the blue selected ring; once a claim resolves wrong or with time's up, the same border turns red on the same cards for 5 seconds, or until the next claim starts. The big screen's Wrong and Time's up panels lose their cards.

## Spec references

- SPEC Shared: 2. Game Rules > Round flow (Wrong Set, Time's up)
- SPEC Shared: 4. Data Model > `Game` (`flash_claim_id`)
- SPEC Shared: 6. Round State Machine > Server-side timers; Shared: 12. Background Jobs (`ClearClaimFlashJob`)
- SPEC Shared: 10. Cards and visual system > Palette
- SPEC 8. Big screen > Playing; Announcement band (Wrong / Time's up)
- SPEC 8. Player screen > Board, the line on other players' wrong claims, states 3, 4 and 6
- SPEC 11. Selection submission UX > Everyone else sees the picks, live; The result on the board (Wrong or time's up, Nothing covers the board, What broadcasts, Arrival outline)
- SPEC Hide scores > What hides
- Design system v19: Shared: Tokens (Claim border colors, Claim border gap, `.found-set-flash`), Shared: Themes (v6), Shared: Rules added in v19, Components > Claim border, games/_announcement, players/controller/_status_panel; Screens > Big screen, Player screen, during play; Open questions (the arrival outline and the claim border; two adjacent bordered cards on a phone)
- Boards: `result-big-correct-light` (the claim border's reference sheet in its callout), `result-big-timeup-dark`, `result-p-mine-light`, `result-l-other-light`, `result-c-wrong-dark`

## Scope

- `Game::RESULT_TIME` (5 seconds): both `ClearClaimFlashJob` enqueues (the correct claim's and `lock_out!`'s) wait it, in place of the literal 3 seconds. `.found-set-flash` runs 5 s, opaque until 80% then fading (design system, Shared: Tokens). The correct claim otherwise stays as built here (deal at resolution, the found-set banner): 187 and 188 change it
- The claim border in CSS, replacing the v12 pick ring (`[data-pick-ring]`, `--caller-ring`): the same two box-shadow spreads and the same `k`/`w` per screen (big screen 3 and 6, computer 2 and 3, phones 1 and 2), its color by state, pick (yellow), found (green) or miss (red), each with the dark and light shades the design system's Shared: Tokens give. Green is wired now and used by 187. A bordered card drops the light theme's 1px edge and soft shadow; its focus outline sits at `outline-offset: k + w + 1`; the arrival outline keeps stacking inside it as the pick ring's did. `PickRingHelper` and its hook may be renamed to the claim border's
- Yellow: the big screen's `#board` and every other player's board strip border the current claim's picks yellow, not in the claimer's color. The claimer's own board (state 3) borders its picks yellow too, with no scale, in place of `ring-4 ring-blue-400 light:ring-blue-500 scale-95` (`card_selection_controller.js` `SELECTED`, and the server-rendered picked cards of a redraw). The band, the status panel and the SET! ring keep the caller's color
- Red: while `flash_claim` is a wrong or expired claim, its picks still on the board wear the miss border on the big screen and every player screen, the claimer's own included: a wrong claim's three, a time's up's one or two, nothing with none. A red-bordered card stays tappable and claimable. `try_claim!` clears `flash_claim_id` when it names a wrong or expired claim, in the update that opens the claim, so the red border and the Wrong panel go as the yellow border and the Claiming panel come
- Big screen band: the Wrong and Time's up panels carry no cards. Time's up's sub line names the picks held, "2 cards picked, not 3", "1 card picked, not 3" or "No cards picked", then " · locked out for N seconds"; Wrong keeps "Not a Set · locked out for N seconds". "−1" as built (penalized, Hide scores)
- Another player's wrong claim on a viewer's screen: the status slot stays empty, SET! and No Set live, the claimer's row Locked, as built; the claimer's own locked-out panel ("Wrong! −1", the shake) stays as built
- Must not touch: the correct claim's flow, the found-set banner and the Correct panel's cards (187, 188), the caller shades, the lockout lengths

## Acceptance criteria

- On the big screen, another player's screen and the claimer's own, each picked card wears the yellow claim border at the board's `k`/`w`, in both themes and both card palettes; no picked card scales or moves the board
- The claimer's own picked card has no blue ring and no `scale-95`, before and after a redraw mid-claim
- A wrong claim leaves its three cards bordered red on every screen, the claimer's included, for 5 seconds; a time's up with 2 picks borders those 2, with none borders nothing
- A SET! during the red border clears it on every screen in the same broadcast that shows the new claim's Claiming panel on the big screen
- `ClearClaimFlashJob` is enqueued with `Game::RESULT_TIME` (5 s) for a correct, a wrong and an expired claim
- The big screen's Wrong and Time's up panels show no card; a time's up with 2, 1 and 0 picks reads "2 cards picked, not 3", "1 card picked, not 3" and "No cards picked" before " · locked out for N seconds"
- A bordered card in the light theme has no gray edge or soft shadow; keyboard focus on it draws outside the border
- A card both just dealt and picked shows the arrival outline inside the yellow border, and the border's offset returns to `k` when the outline ends

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: rewrite `spec/system/pick_ring/` (and `spec/support/system/pick_ring.rb`) to assert the yellow border on the big screen, another player's screen and the claimer's own, dark and light; a system spec for the red border after a wrong claim and a time's up with 2 picks, on two screens, and its clearing on a new SET!; a model spec that `try_claim!` clears a wrong or expired `flash_claim_id`; request specs for the band's Wrong and Time's up panels without cards and the three Time's up sub lines.

## Out of scope

- Holding a found Set on the board, the green border on it, freezing play, moving the deal (187)
- The Set found panel, removing the found-set banner, the Correct panel's cards (188)
- Redrawing or retiring canvas boards

## Comments
