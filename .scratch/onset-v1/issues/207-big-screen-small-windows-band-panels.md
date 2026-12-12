# 207: The big screen's announcement band panels on small windows

Status: deployed
Kind: visual
Blocked by: 206
Priority: high
Feature: Page layout
Model:
Effort:
Changelog: On phones and tablets the big screen's announcement band now fits every call and result inside it, a long name cut short with an ellipsis.

## Request

Split from 205. On a phone or a tablet the big screen's announcement band shows its panels in a compact form that fits the band's height on that window (144px, 112px or 80px), each headline within two lines with a long name cut by an ellipsis on its first line. The owner's sheet rows it fixes: "Big screen: claiming (1 card picked)" and "Big screen: No Set countdown".

## Spec references

- SPEC 8. Big screen: Announcement band (Claiming, No Set, Refused, Correct, Wrong / Time's up, Hide scores); Small windows (a name that does not fit truncates, the band's included, each headline within two lines; no line breaks inside a word)
- SPEC Hide scores (no "+1" or "−1" while the game runs)
- Design system v22: Shared: Rules added in v22 (the band's heights; the compact band on P1 and L1; band states not drawn; names on one line); Components > games/_announcement (v22); Shared: Themes (v6) and Shared: Tokens (the caller shades, the tinted panel rows, unchanged)
- Boards: `small-big-claiming-p-dark` (Claiming panel at 144px, a long caller name cut, countdown 11), `small-big-noset-l-light` (No Set panel at 80px, 3/8 agreed)

## Scope

- `app/views/games/_announcement.html.erb` and `games/_ring`: on small windows (206's variants), every panel at its compact size by band height: P1 144px (radius 16, padding 0 16, ring 80, seconds 28px, 14px gap, headline 22px display bold on 1.1, subline 13px); L1 80px (radius 12, padding 0 12, ring 56, seconds 20px, 12px gap, headline 17px on at most 2 lines, subline 12px on 16px); the 112px step sized between the two
- Every headline's name an inline-block with `max-width: 100%` and an ellipsis, so it takes at most the first line and the verb phrase the second: Claiming, No Set, Refused, Correct, Wrong / Time's up; the bot mark keeps showing
- No Set: the count at the right on L1 ("3" 22px display bold, "/8" muted, "agreed" 12px under it), and as a text line under the subline in portrait
- Refused: the No Set panel's tint and ring counting the block down, "No Set is back when the ring runs out" as the subline. Correct: "+1" in the No Set count's place, one line on P1, two on L1, the 4 s hold and 1 s fade as built. Wrong / Time's up: the reason as the subline on one line with an ellipsis on L1, "−1" at the right; none of the "+1" / "−1" in a Hide scores room while the game runs
- The same markup for every viewer (shared broadcast target): sizes by CSS only
- Must not touch: the panels from 1280×720 up, the band's height and collapse (206), the caller shades and the colors

## Acceptance criteria

- At 375×667, 390×844 and 768×1024 (144px band), a window 450px tall (112px band) and 667×375, 640×360, 844×390 (80px band), in dark and light, each panel (Claiming, No Set, Refused, Correct, Wrong, Time's up) fits inside the band: no part outside it, no page scroll
- With a 20-character caller name the Claiming, No Set, Refused, Correct, Wrong and Time's up headlines each take at most two lines, the name on the first line ending in an ellipsis and the verb phrase whole on the second
- The No Set count reads "n/m agreed" at the right on L1 and under the subline in portrait
- In a Hide scores room no panel shows "+1" or "−1" while the game runs, on small windows as from 1280×720 up
- No word breaks across lines in any panel
- From 1280×720 up every panel is as built (existing announcement specs green)

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: `spec/system/big_screen_small/band_panels_spec.rb` (split by `describe` group if over 8 s): each panel state at a 144px and an 80px band with a 20-character name, checking the panel's box inside `#announcement`, the headline's line count and the name's ellipsis; a Hide scores case. Then run `bin/screens` and look at the claiming and No Set big screen rows at the four phone viewports.

## Out of scope

- The band's heights and its collapse while waiting and ended (206)
- The waiting and ended views (208, 209)
- Any change to what the panels say or to their colors

## Comments

Built: `data-band-*` hooks in `games/_announcement` and `games/_ring`, sized by `--swb-*` numbers per band height in the small-window CSS of `application.css`. Specs in `spec/system/big_screen_small/band_panels_spec.rb` and `band_results_spec.rb`. `bin/screens` passes, 26 rows; the claiming and No Set shots at the phone sizes look as on the boards.

Decided: the 112px band takes radius 14, padding 0 14, ring 68, seconds 24px, 13px gap, headline 19px, subline 12px on 16px, between the 144px and 80px numbers DESIGN v22 gives. Instead of: the 80px sizes at 112px.
Decided: panel sizes go by the band's height, not the layout step, so a 144px band in landscape (1024×768, 1280×600) takes the P1 sizes with the No Set count at the right; only portrait moves the count under the subline. Instead of: P1 sizes in portrait only.
Decided: the No Set count, "+1" and "−1" are 28px at 144px, 24px at 112px and 22px at 80px (the "+1" and "−1" 32, 28, 24), as DESIGN names only the L1 count. Instead of: one size at every height.
Decided: sublines wrap at 144px and are one line with an ellipsis at 112px and 80px, as the L1 board draws them. Instead of: one line everywhere, which cut "2 cards picked, not 3 · locked out for 15 seconds" on P1.
Decided: on L1 the play column fits a 20-character name whole, so the ellipsis shows on P1 only for such names; the specs check the cut where it does not fit and the one-line rule everywhere. Instead of: forcing a cut on L1.
