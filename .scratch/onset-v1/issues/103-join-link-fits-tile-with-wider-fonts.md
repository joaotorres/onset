# 103: Big screen join link fits its tile whatever the device's font

Status: deployed
Kind: behavioural
Blocked by:
Priority: high
Feature: Page layout
Model:
Effort:
Changelog: The big screen join link now fits under its QR code on devices whose font is up to 15% wider than a Mac's.

## Request

On the big screen's waiting room at 1280x1024, the join link under the QR is wider than its 288px tile when the system font is wider than macOS's (Linux CI measured 305px with its fallback sans; Windows and Linux big screens would overflow the same way): SPEC §8 Fit says the link stays on one line no wider than its tile, whatever the device's font. CI has failed spec/system/big_screen_fit/waiting_tall_spec.rb "fits at 1280x1024" on this since 2026-11-16.

The link (`#join_here_link`, `app/views/games/_board.html.erb`) is set in the default sans stack (ui-sans-serif, system-ui), text-2xl at that height. On this Mac it renders in SF and fits, so the spec passes locally; CI's Linux Chrome renders it in its fallback sans, 6% wider. Pinning Chrome would not fix it: the width comes from the OS's font, not the browser. The spec stays as it is: it measures the criterion.

## Spec references

- SPEC.md, 8. Big screen (`/games/:code`): the Fit bullet (the link on one line under its tile, no wider than it, whatever the device's sans font; its font size at most the tile's width divided by 13.8; its History line on ticket 103)
- SPEC.md, Shared: 10. Cards and visual system, Visual system (`font-display` only for display text: the link stays on the default sans)

## Scope

- The **Join from this computer →** link in the big screen's waiting hero, at every height step the hero has (1080px and up, and each step under it), and the fit spec helpers that check it
- The link's font size goes by its QR tile's width: at each step it is the smaller of the size it has today (24px, 20px, 16px, 14px) and the tile's width divided by 13.8. Today's tiles are 336px, 288px, 256px, 208px and 192px, so roughly 24px, 20.9px, 18.5px, 15px and 13.9px. The builder picks the mechanism (container units on the QR column held at the tile's width, `min()` with the tile's size, or new fixed steps that respect the cap), CSS only. The line height follows the size, so the link still sits on one line
- The cap check goes into the shared fit helpers in `spec/support/system/play_area_fit.rb`: `expect_join_link_under_qr` and `waiting_misfits`, so every waiting fit spec and sweep checks it at each size it visits
- Must not touch: the QR tile's and QR's sizes, the hero text, the room code, the pills, `#start_button`, the link's words, colors, target or `data-join-here` hook, and the existing width and one-line checks, which stay as they are

## Acceptance criteria

- At every waiting fit size (1280×720, 1366×768, 1280×800, 1440×900, 1280×1024) and at 1920×1080, and at each height the waiting sweeps visit, the link's computed font size is at most its QR tile's rendered width divided by 13.8 (within 0.5px)
- At those same sizes the link stays on one line, its top at or below the tile's bottom, its width no more than the tile's (the existing checks)
- At 1920×1080 and at heights from 1080px up the link keeps its 24px size
- The link's font family is still the default sans stack, not `font-display`
- `spec/system/big_screen_fit/waiting_tall_spec.rb` "fits at 1280x1024" passes, here and on CI's Linux Chrome

## Verification

`bin/test-all && bundle exec standardrb`

Write first: the font-size cap check in `expect_join_link_under_qr` and in `waiting_misfits` (`parseFloat(getComputedStyle(link).fontSize) <= tileWidth / 13.8 + 0.5`, with a message naming both). Run `bundle exec rspec spec/system/big_screen_fit/waiting_tall_spec.rb` and a waiting sweep and show them red at 1280×1024 (24px against a 288px tile's 20.87px cap), then make them pass.

## Out of scope

- Moving the link to `font-display`, or loading a web font for body text
- Shortening or rewording the link
- Wrapping the link onto two lines, or truncating it with an ellipsis
- The room code's fit: it is in the loaded display font, Bricolage Grotesque, its size a share of its column's width (`17cqi`)
- Pinning Chrome or the CI image's fonts

## Comments

Decided: the link's size follows its tile's width with a 13.8-em budget, room for a sans 15% wider than macOS's SF, written into SPEC §8 Big screen, Fit, because the spec's fit rules go by sizes the page knows without measuring text (the pills' rule) and 15% covers Linux's fallback (6% wider) with room to spare. Instead of: a Stimulus controller that measures the text and shrinks it only when it overflows, or truncating it.

Decided: on a Mac the link gets 1px to 3px smaller under 1080px tall (about 20.9px, 18.5px, 15px and 13.9px instead of 24px, 20px, 16px and 14px), because that is what the cap gives and the spec leaves the sizes to the code. Instead of: keeping the Mac sizes and fitting only wider fonts.

Decided: the fix covers only the join link, because a search of the views for single-line text held to a box found two, the link and the room code, and the room code is set in the display font the layout loads from Google Fonts, the same on every device, its size a share of its column's width, so its fit does not hang on the device's sans. Instead of: also capping the room code.

Decided: the test checks the font size against the tile's width, the same on every machine, besides the rendered width, because the Mac renders the link in SF and would never see the overflow CI sees. Instead of: a test that only measures the rendered width.

Deferred: Behind the scenes: the join link's fit spec only checks an upper bound, so two acceptance criteria of 103 have no assertion: the link keeps the default sans font family, and it stays 24px from 1080px tall up. Add both as computed-style assertions to the big screen fit spec, and check under 768px tall that `text-[13.8px]` with `leading-6` (24px, where `text-sm` gave 20px) does not grow the hero. Filed as 112.

Decided: the missing assertions are filed as a follow-up of their own, because they add tests and may show a 4px height change under 768px, not a rebuild of 103. Instead of: reopening 103.
