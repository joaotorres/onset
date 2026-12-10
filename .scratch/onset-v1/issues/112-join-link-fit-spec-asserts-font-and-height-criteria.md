# 112: Join link fit spec asserts font and height criteria

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Page layout
Model:
Effort:
Changelog: The join link under the QR code keeps its 20px line on screens under 768px tall, so the QR column is no taller than before.

## Request

Deferred from 103. Behind the scenes: the join link's fit spec only checks an upper bound, so two acceptance criteria of 103 have no assertion: the link keeps the default sans font family, and it stays 24px from 1080px tall up. Add both as computed-style assertions to the big screen fit spec, and check under 768px tall that `text-[13.8px]` with `leading-6` (24px, where `text-sm` gave 20px) does not grow the hero.

## Spec references

No spec change: SPEC.md, 8. Big screen (`/games/:code`), the Fit bullet already covers it (the link on one line under its tile, no wider than it, in the default sans; "At 1920×1080 every size is as built"; its History line on ticket 103). SPEC.md, Shared: 10. Cards and visual system, Visual system (`font-display` only for display text: the link stays on the default sans).

## Scope

- The join link (`#join_here_link`, `[data-join-here]`) in the big screen's waiting hero, and the fit helpers that check it in `spec/support/system/play_area_fit.rb`: `expect_join_link_under_qr` and `waiting_misfits`, so every waiting fit spec and sweep checks the new criteria at each height it visits. The builder may put the family and size checks in `waiting_sizes_spec.rb` instead where a helper is the wrong place, but not a second copy of a helper
- Three assertions, all computed-style:
  1. The link's font family is the page's default sans, not `font-display`: equal to the computed font family of `body`, and different from `[data-room-code]`'s (Bricolage Grotesque first)
  2. From 1080px tall up the link's font size is 24px (the existing 1920×1080 check in `waiting_sizes_spec.rb` stays; add a window taller than 1080, such as 1920×1200, and let the helpers check it at 1080px and every height the sweeps visit from there)
  3. Under 768px tall the link's line height is 20px and the QR column (tile, gap, link) is no taller than the tile's height plus its gap plus 20px, so the hero is no taller than before ticket 103
- Code: the check under 768px tall finds, as read from the class list, that `text-[13.8px]` sets only the size, so the link inherits `h-under-900:leading-6` (24px) where `text-sm` set 20px, growing the QR column 4px. Restore the 20px line with `h-under-768:leading-5` on the link in `app/views/games/_board.html.erb`. No other height step changes a line height: at each of the other steps (1080 and up, 1080 to 1010, 1010 to 900, 900 to 768) the line height is what it was before 103
- Must not touch: the link's font sizes, words, colors, target or `data-join-here` hook, the QR tile's and QR's sizes, the hero text, the room code, the pills, `#start_button`, and the existing width, one-line, top and font-size-cap checks

## Acceptance criteria

- At every waiting fit size (1280×720, 1366×768, 1280×800, 1440×900, 1280×1024), at 1920×1080, at a window taller than 1080 and at each height the waiting sweeps visit, the link's computed font family equals `body`'s and differs from the room code's
- At 1920×1080, at a window taller than 1080 and at 1080px tall, the link's computed font size is 24px
- At every height under 768px (the sweeps' 720 to 767) the link's computed line height is 20px and the QR column's height is at most the tile's height plus the column's gap plus 20px
- At every other height the link's line height is unchanged: 32px from 1080px up and from 1010px to 1079px, 28px from 900px to 1009px, 24px from 768px to 899px
- The existing checks (width, one line, top below the tile, font size at most the tile's width divided by 13.8) still pass at every size

## Verification

`bin/test-all && bundle exec standardrb`

Write first: the three assertions above in the shared helpers. Run `bundle exec rspec spec/system/big_screen_fit/waiting_spec.rb` and a waiting sweep and show the line-height and column-height assertions red under 768px (24px against 20px). The family and 24px assertions pass at once, since the code already meets them: show each red by briefly putting `font-display` on the link and `text-2xl` out of the 1080 step, run one fit spec, and restore both before the Verification run.

## Out of scope

- Any change to the link's font sizes, or to any line height other than under 768px tall
- Moving the link to `font-display`, or loading a web font for body text
- Shortening, rewording or wrapping the link
- The room code's and the pills' fit
- Asserting the link's size on a device font: the font-size cap against the tile's width already does

## Comments

Decided: restore the 20px line height under 768px tall with `h-under-768:leading-5` and assert it, because ticket 103 dropped it by changing `text-sm` (14px on a 20px line) to `text-[13.8px]`, which sets no line height, so the link grew the QR column 4px at 1280×720 with no spec asking for it. Instead of: leaving 24px and only asserting the hero still fits.

Decided: the fix is limited to under 768px tall, because a search of the other four steps shows each kept its pre-103 line height (32, 32, 28, 24px); only that step lost its line height. Instead of: touching other steps.

Decided: no spec change, because the Fit bullet already states the default sans, the 1920×1080 sizes and the tile-width cap; the line height is a size the spec leaves to the code. Instead of: adding a line-height rule to SPEC §8.

Decided: Priority low and Feature Page layout (103's), because this adds test assertions and a 4px correction on short windows only. Instead of: normal.

Deferred: Behind the scenes: ticket 101's criterion is "No literal list of height steps under spec/", yet `spec/support/system/play_area_fit.rb:128` (`join_link_style_misfits`) hard-codes the 1010, 900 and 768 steps (`height >= 1010 ? 32 : ...`) that `HeightSteps` already reads from the stylesheet, and the 13.8px tile cap is asserted in two places in the same file (about lines 109 and 164). Read the steps from `HeightSteps`, assert the cap once, and check every other `spec/support/system/` file for a literal height-step list or a repeated cap. No behaviour change. Filed as 161.

Decided: the hard-coded height steps are a Deferred follow-up from the deep review 20261202-205336, because 101's criterion is plain and the fix changes nothing a user sees. Instead of: a pending decision.
