# 236: Turn off the Wrong/Time's up shake under prefers-reduced-motion

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Accessibility
Model:
Effort:
Changelog: The locked-out Wrong! and Time's up! panel no longer shakes when your device asks for reduced motion.

## Request

Turn off the Wrong/Time's up shake under prefers-reduced-motion (.scratch/onset-v1/reviews/a11y-20261214.md §8)

From the accessibility audit a11y-20261214 (WCAG 2.3.3, AAA, advisory). The app already guards its spinner, card ring pulse and wordmark hop; the shake is the one movement left. The found-set opacity fade and the arrive outline fade are not motion and stay; 191 already touches the found panel fade.

## Spec references

- Shared: 8. Views & UX, "Reduced motion" (new, this ticket)
- Shared: 10. Cards and visual system > Visual system, the `animate-shake` bullet
- 8. Player screen (`/games/:code/controller`), state 6, Locked out
- 8. Byline footer, Hover or keyboard focus ("Reduced motion: no hop": already built, unchanged)

## Scope

- The stylesheet (`app/assets/tailwind/application.css`): one `prefers-reduced-motion: reduce` rule that sets `animation: none` on the shake token's utility (`.animate-shake`), beside the existing guards for the pending spinner, the card ring pulse and the wordmark hop. The `--animate-shake` token, its keyframes and the status panel's markup (`animate-shake` stays on the locked-out panel) are unchanged, so the panel keeps its red fill, border and text under reduced motion
- `docs/design-system.md`: the reduced-motion line under "Shared: Rules added in v25" ("Reduced motion (`prefers-reduced-motion: reduce`)") and the `--animate-shake` token row name the shake as not playing under reduced motion, so the record matches the build. No other DESIGN change
- Specs: `reduce_motion!` and `allow_motion!` move out of the "pending look" shared context into a small module of their own under `spec/support/system/`, which "pending look" includes and the new spec includes, so the two callers share one copy (CLAUDE.md, Testing)
- Must not touch: `animate-arrive`, `.found-set-flash` (191 owns the found panel fade), the spinner, card ring and wordmark guards, the panel's colours and text, the lockout countdown

## Acceptance criteria

- On the player screen of a player locked out after a wrong claim, with `prefers-reduced-motion: reduce` emulated, the status panel's computed `animation-name` is `none`, and it still shows "Wrong!" (or "Wrong! −1" when the claim cost a point) in its red panel
- The same panel with no reduced-motion preference has computed `animation-name` `shake`
- The Time's up panel (an expired claim) behaves the same way under reduced motion: no animation, its text shown
- The existing request spec in `spec/requests/games/playing_spec.rb` that expects `bg-red-950`, `border-red-600` and `animate-shake` on the locked-out panel stays green unchanged
- `spec/system/tap_feedback/pending_reduced_motion_spec.rb` and `card_pending_spec.rb` stay green after the helper move

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- A system spec, `spec/system/shake_reduced_motion_spec.rb` (under 8 s): a game in play with a player whose last claim was wrong and `locked_until` in the future; visit the player screen, read `getComputedStyle(panel).animationName` of the status slot's panel (`[data-status-slot] > *`) with motion allowed (`shake`), then after `reduce_motion!` (`none`), and assert the panel's text; one example for an expired claim ("Time's up!"). `after { allow_motion! }`

## Out of scope

- Fades of colour or opacity (`animate-arrive`, `.found-set-flash`): they move nothing (SPEC Views & UX, Reduced motion)
- A setting in the app's own settings menu to reduce motion: the device's preference is the one switch
- Replacing the shake with another cue under reduced motion: the red panel and its text already say it

## Comments

Decided: SPEC Shared: 8. Views & UX gains a "Reduced motion" paragraph naming every movement the app guards (the shake, the spinner, the card ring, the byline hop) and the fades that stay, and the `animate-shake` bullet and Player screen state 6 point to it, because a reduced-motion user notices the change, so gate 1 wants it in the spec, and until now the spinner and ring guards lived only in DESIGN. Instead of: "No spec change" under the design system's reduced-motion line.

Decided: the guard is a `prefers-reduced-motion: reduce` rule on `.animate-shake` in the stylesheet, because it sits with the other three guards, covers any later use of the token and leaves the view and its request spec unchanged. Instead of: `motion-safe:animate-shake` in the status panel view.

Decided: the scope covers the shake alone, because a search of the views, Stimulus controllers and stylesheet finds no other movement left unguarded: the spinner, card ring pulse and wordmark hop already have guards, `animate-arrive` is an outline colour fade, `.found-set-flash` an opacity fade, and the countdown's `requestAnimationFrame` only drains a ring. Instead of: guarding the fades too.

Decided: under reduced motion the panel holds still with nothing in place of the shake, because its red fill, border and "Wrong!"/"Time's up!" text already carry the meaning. Instead of: a substitute cue such as a colour flash.

Decided: `reduce_motion!` and `allow_motion!` move into their own support module shared by "pending look" and the new spec, because CLAUDE.md wants one copy of a helper two spec files use, and including the whole "pending look" context for a shake spec drags in its fetch probe. Instead of: including "pending look" in the new spec.

Decided: Priority normal, because the owner filed the audit's findings, and a ticket the owner asked for is never low, though the criterion is AAA advisory. Instead of: low.

Decided: Feature "Accessibility", shared with 229 to 232 from the same audit. Instead of: "Claiming a SET".
