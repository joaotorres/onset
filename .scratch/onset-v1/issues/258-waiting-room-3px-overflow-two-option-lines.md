# 258: Waiting room overflows by 3px with two option lines

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Waiting room
Model:
Effort:
Changelog: With any game options on, the big screen's waiting room now fits laptop windows and phones held sideways.

## Request

Deferred from 256. On the big screen's waiting room at about 1280×820, with Deck levels and Hide scores on, 8 long names and 3 bots, the content runs 3px past the play area at the top and bottom, because the scan line wraps with the real address onset.joaotorr.es

## Spec references

- 8. Big screen > Waiting (the hero's text lines step down in a room with an option line, on every window where they would not fit)
- 8. Big screen > Fit (holds with up to three option lines and with the real address)
- 8. Big screen > Small windows (the same, under 1280×720)

## Scope

The waiting hero of a room with one, two or three option lines, on every window where it pushes the play area past its box. Measured at triage with 8 names of 20 characters, 3 bots and the real address, how far the hero runs past `#board`'s top (Start game runs past the bottom by the same):

| Window | One line | Two lines | Three lines |
|---|---|---|---|
| 1280×820 | fits | 3px | fits since 256 |
| 1280×900 | 3px | 39px | 75px |
| 1366×900 | fits | 14px | 34px |
| 1440×900 | fits | 18px | 38px |
| 1536×900 | fits | fits | 4px |
| 1280×1010 (1280×1024) | fits | 19px (12px) | 55px (48px) |
| 1440×1010 | fits | 1px | 21px |
| 1280×1080 | fits | fits | 28px |
| 1366×1080 | fits | fits | 17px |
| 640×360 and 667×375 | fits | fits | 6px |

- `app/assets/tailwind/application.css`, the "Big screen waiting hero with three option lines" block, and `app/views/games/_board.html.erb` where a class is the simpler place. This CSS fitted every window from 1280×720 up in the table at triage, with the real address and with text about 7% wider (Linux's sans); the build may move its limits:
  - 720px to 899px tall, two option lines: the scan line at 20px on 24px, as three lines have since 256
  - 900px to 1079px tall and under 1680px wide, and 1080px tall or more and under 1440px wide, any option line: the scan line at 24px on 32px, the rules line and the option lines at 16px on 22px, the sizes 1280×800 has. At 1440×1080 with three lines and the 7% wider text it still ran 3.5px over, so the second width limit may need to be higher for three lines
- The option lines' marks take the 18px they have at 1280×800 wherever the lines take 16px
- Landscape phones (under 420px tall) with three option lines: 6.4px over at each end, about 13px to save. A smaller scan line does not help: at 14px and at 16px it still overflows. Take it from the hero text's margins and line heights, no text under 12px
- `docs/design-system.md`: correct the figures the build changes (the hero lines in Shared: Rules added in v13 and in v28, and Screens > Big screen's Fit lines for one, two and three option lines), as build 256 did
- Must not touch: a room with no option line at any size, any size on 1920×1080, the QR, the room code outside the small windows, the pills, Start game, the rail, the playing and ended states, the player screen, the TV pages of ticket 257

## Acceptance criteria

1. With 8 players of 20-character names, 3 of them bots, and the address `onset.joaotorr.es`, everything the waiting play area holds is inside `#board`, with one option line, two (any pair) and all three, at 1280, 1366, 1440 and 1536px wide, at every height of `SWEEP_HEIGHTS` and at 1100px
2. The same holds with the test server's own address, and on CI's Linux, whose sans is wider
3. With three option lines and the real address, the hero, the pills and the start row are inside the board at every size of `SMALL_PORTRAIT` and `SMALL_LANDSCAPE`, with no page scroll
4. At 1920×1080 every hero line keeps its size with any number of option lines, and a room with no option line keeps every size it has today at every window
5. No hero text is under 12px, and from 1280×720 up the option lines and the rules line are never under 16px
6. The specs of 256 (`waiting_win_by_two_spec.rb`) and the other `big_screen_fit` and `big_screen_small` specs still pass, none loosened

## Verification

`bin/test-all && bundle exec standardrb`

Write first, red on today's code:

- In `spec/support/system/play_area_fit.rb`, a helper in the "waiting fit" context that puts the real address in the hero's scan and rules lines, used by the new specs and by `waiting_win_by_two_spec.rb` in place of its own script
- A sweep with option lines under `spec/system/big_screen_fit/`, one file for each number of lines so each stays under 8 s, asserting `waiting_misfits` is empty (red at 1280×820 with two lines, at 1280×900 with one)
- The small windows with three option lines, under `spec/system/big_screen_small/` (red at 640×360 and 667×375)

Rebuild the CSS before measuring (`bin/rails tailwindcss:build`): a stale build shows 256's fix as missing.

## Out of scope

- The scoreboard running off a landscape window 420px to about 495px tall (Deferred, below)
- The address breaking across lines at its slash or hyphens on narrow phones
- Moving or rewording any hero line, or hiding one
- New sizes for the QR, the pills or Start game

## Comments

Decided: behavioural, because SPEC §8 Big screen, Fit already asks for everything to stay inside the play area at every height from 1280×720 up, and 256 settled the same wrap with three option lines by an existing size. Instead of: a design pass.

> *This was generated by AI during triage.*

Reproduced on macOS headless Chrome: 3px over at 1280×820 with any two option lines and the real address.

Decided for you: the fix covers every window and every number of option lines where the waiting room overflows, not only 1280×820 with two, because measuring found the same flaw far larger on windows 900px to 1100px tall (up to 75px with all three options, 18px with two at 1440×900) and 6px on landscape phones with three. Instead of: the 3px case alone.

Decided for you: on those taller windows under about 1680px wide, a room with an option line shows its rules and option lines at 16px, the size 1280×800 already has, down from 24px, and 1920×1080 stays as it is. Instead of: shrinking the QR code, the names or Start game, or a new in-between size.

Decided: SPEC §8 Big screen, Waiting and Fit now say so, because Waiting limited the smaller text to 1280×800 and shorter windows, which the fix has to pass. Instead of: no spec change.

Decided: Priority normal and Feature Waiting room, because it fixes broken behaviour in built work, but only in rooms close to full of long names. Instead of: low, as a follow-up.

Decided: the scoreboard running off a landscape window 420px to about 495px tall is left for a request of its own, because it happens with no option on and its cause is the right column, not the hero. Instead of: fixing it here.

Deferred: On the big screen in a landscape window 420px to about 495px tall, such as a large phone at 932×430, a waiting room with 8 long names and 3 bots runs the Players scoreboard off the bottom of the screen, by 66px at 430px tall and 16px at 480px, with no option on; while playing it is 2px at 932×430
Filed as 259.

Decided: with three option lines the smaller hero text runs up to 1680px wide on windows 1080px tall or more, because at 1440×1080 a wider font such as Linux's still ran past. Instead of: 1440px, the limit for one and two lines.

Decided: on phones held sideways, three option lines save their room in the margins above the code, the rules and the option lines and in 1px off the rules and option lines' heights, because a shorter scan line put its text outside the hero. Instead of: tightening the scan line too.

Decided: the small-window spec with three lines does not check for words broken across lines, because the address breaks at its slash, which is out of scope, and "2-point" at its hyphen at 640×360. Instead of: failing on them.

Decided: two option lines are swept at all four widths for the widest pair and at 1280px for the other two pairs, because lines wrap soonest there. Instead of: every pair at every width.

Decided: the security check's advisories in dependencies (rubyzip and rdoc among them) are left, because this ticket touches no dependency. Instead of: updating them here.

Deferred (park): Gather the big screen's waiting hero text sizes from 1280x720 up into one place: move the block "Big screen waiting hero with option lines" from the end of `app/assets/tailwind/application.css` up beside "Big screen, small windows, waiting", fold into it the option-line sizes `app/views/games/_board.html.erb` now sets by utilities and by its `option_lines > 0 ?` class switch (the rules line and the three `data-hero-option` lines keeping only their base classes), write the trio that `(1280px <= width < 1440px) and (height >= 900px), ...` and `(1440px <= width < 1680px) and (height >= 1080px)` both hold once, and correct the view's comment that points at "application.css, Win by 2 hero". Every size at every window stays as `spec/system/big_screen_fit/waiting_option_lines_*_spec.rb` measure it today. Parked in docs/tidy-backlog.md.
