# 168: Remove-bot specs that can fail

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: Behind the scenes: the remove-bot specs now fail when the remove control or the disabled-button focus guard is broken.

## Request

Deferred from 153. Make the remove-bot specs from ticket 153 able to fail. In `spec/system/big_screen_fit/waiting_remove_controls_spec.rb` (truncated bot name), the check takes the pill's last part as the remove control without checking it is one, so a missing control passes as long as the check mark sits inside the pill: find the control by its own selector and assert it exists. In `spec/system/bots/remove_bot_focus_spec.rb`, the "target disabled" example passes with or without the guard in `remove_bot_controller.js`, since a browser ignores `focus()` on a disabled button: drive the branch so the example fails when the guard is removed (for example by spying on the target's `focus` call). Check the other examples in both files for the same kind of assertion that holds whatever the code does.

## Spec references

No spec change. Specs only, for behaviour the spec already decides:

- `SPEC.md`, AI opponent > Removing a bot (Keyboard focus: with Easy disabled by a concurrent add, the focus falls to the page)
- `SPEC.md`, 8. Big screen (`/games/:code`), Fit: the remove control always shows in full on a pill

## Scope

Test code only, in two files:

- `spec/system/big_screen_fit/waiting_remove_controls_spec.rb`, the example "ends the name in an ellipsis and shows the remove control whole within the pill": take the bot's remove control by its own selector (`[data-remove-bot-button]` or `#remove_bot_<id>` inside that bot's pill), assert exactly one exists, then check its box against the pill's box as now. No longer read it as `bot["parts"].last`
- `spec/system/bots/remove_bot_focus_spec.rb`, the example "leaves the focus on the page when a concurrent join takes the color, Easy staying disabled, with no console error": before the removal, wrap `HTMLElement.prototype.focus` in the page so each call records the element's `id` (then calls the original), and assert after the redraw that no `focus()` call reached `add_bot_easy` (or any element), alongside the assertions it has

Must not touch `app/`, the `pills` helper or its parts selector list in `spec/support/system/play_area_fit.rb` (ticket 169's ground), or the other examples, which were checked and can fail (Comments).

## Acceptance criteria

- With the remove control's markup removed from a bot's pill (or its `data-remove-bot-button` attribute dropped), the truncated-name example fails; as the code stands it passes
- With `|| target.disabled` removed from `moveFocus` in `remove_bot_controller.js`, the concurrent-join example fails; as the code stands it passes
- Both red checks are done by hand during the build and the code restored; nothing in `app/` changes in the commit
- Every other example in both files passes unchanged; each file stays under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: change the two examples, run `bundle exec rspec spec/system/big_screen_fit/waiting_remove_controls_spec.rb spec/system/bots/remove_bot_focus_spec.rb`, then break each guarded thing in turn (drop the remove control's selector from the pill, drop the `target.disabled` guard), see the matching example fail, and restore.

## Out of scope

- Changing what `remove_bot_controller.js` does when Easy is disabled (whether the pending move should clear or wait out its 3 s)
- Reworking the `pills` helper or the pill-parts check (ticket 169)
- The look spec's red-or-green hue check and the host player screen's add-bot focus spec, checked here and left as they are

## Comments

Decided: no spec change, test code only, because the spec already decides both behaviours (AI opponent > Removing a bot; 8. Big screen, Fit) and the request is about the specs proving them. Instead of: a spec line on the guard's pending-move lapse.

Decided: the disabled-target example spies on `HTMLElement.prototype.focus` in the page, because Turbo's redraw replaces the Easy button, so a spy on the element itself would be lost, and the prototype catches the controller's call on whichever button it finds. Instead of: asserting the pending move survives by re-enabling Easy within 3 s, which tests a lapse the spec does not describe.

Decided: the truncated-name example finds the control inside the bot's pill by its own selector and asserts its count is 1, leaving the `pills` helper as it is, because ticket 169 reworks that helper's parts list. Instead of: tagging each part by kind in the helper.

Decided: the whole flaw is these two examples. The other examples in both files were checked against the code: the lapse, user-moved-focus and within-3-seconds examples each fail when their guard in `moveFocus` is removed, and the fit examples assert the controls' count first. The two other spec files ticket 153 added (`remove_bot_look_spec.rb`, `host_player_screen_focus_spec.rb`) assert exact values that fail when the look or the focus is wrong, and no other spec reads a pill part by position. Instead of: widening the ticket to them.

Deferred (minor): `bin/test-all` stops with the build's error when `bin/rails tailwindcss:build` fails, instead of discarding its output and exit status (so a fresh worktree build runs the suite on a missing `tailwind.css` and its layout specs fail far from the cause); the parallel test database step beside it likewise stops on failure. Found in the review after this ticket; it comes from commit c505350 (worktree builds), which has no ticket of its own. Filed as 183.
