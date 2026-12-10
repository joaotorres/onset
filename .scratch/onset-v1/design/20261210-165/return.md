Design return for tickets 165.

## New tokens

None. Every value is from Shared: Themes (v6): link role `blue-300` dark and `blue-700` light, focus outline `blue-500`, subtle border for the settings button.

## New components

- **Account links** (v18, ticket 165). The text actions at the top of a page, beside the settings button, in the link role: weight 600, 14px, 1px underline at a 4px offset, `blue-300` dark and `blue-700` light, no fill and no border, each 44px tall and as wide as its text, with the focus outline (2px `blue-500`, offset 2px, radius 8). 12px between the links and 12px between the last link and the settings button. Guest: **Log in** (46px wide, about). Logged in: **Your stats** (about 71px, a link) then **Log out** (about 52px, a `<button>` in a form posting to `/logout`, drawn as the same link). On stats only **Log out**. Widths are estimates from the system font at 14px; the build measures them.
  - Landing: absolutely placed in the settings button's row, `right` = the button's right + 44 + 12 (phone `right: 72px`, `top: 20px`; desktop `right: 88px`, `top: 28px`)
  - Join page: the same, `top: 16px`, `right: 72px`
  - Nav rows (How to play, stats, name and colors, delete account): in the right cluster of the nav row, before the settings button, in the order wordmark (where the row has it at the right), Your stats, Log out, settings button, 12px between every item
  - Boards `top-landing-p-light`, `top-landing-d-dark`, `top-join-p-dark`, `top-htp-p-light`, `top-stats-p-dark`, `top-name-p-light`

This replaces **Components > Account line** on the landing (both rows go) and the **Log out button** placements (the landing's account line and the stats foot). The join page's account line stays as built.

## New or changed rules

- **Account links look (Components > Account links, new).** As above: 14px, not the 15px and 16px Log out had, because the rows are tight and Back is 14px too. The v15 and v16 link rule holds: the link role, never a gray, never filled or bordered.
- **Log out button (Components > Log out button).** One place, in the account links at the top, 14px. Both older placements (the landing's account line, 15px; the stats foot, 16px) end.
- **Account line (Components > Account line).** The landing's two rows end. The join page's two lines ("Playing as EMAIL. This game counts in your stats." and "Log in to count this game in your stats") stay as built, 8px under Join.
- **Landing, phone (Screens > Landing).** The account line is gone: content back to 660px of 667px, the page 727px with the footer, guest and logged in alike. Links 12px before the settings button. Fit at 375: the wordmark (52px, about 136px wide) ends about 156px from the left, Your stats starts about 168px (375 - 16 - 44 - 12 - 135, the two links and their 12px gap), so about 12px stay clear. Below 375 wide, logged in, the links take their own 44px row beside the settings button and the wordmark column starts 44px lower (top padding 28px to 72px), so nothing overlaps; the page grows 44px and the footer follows, as it already scrolls on those phones. Guest Log in (about 46px wide, from about 257px) is clear at every width.
- **Landing, desktop (Screens > Landing).** The account line that hung 16px under the card is gone; the card and the brand column do not move. Links beside the settings button (28px, 32px).
- **Notice after deleting (Screens > Landing).** Both places hold. Phone: its row under the tagline, clear of the top row. Desktop: it hangs 16px above the card, about 91px to 139px down the 800px main (48px tall) with the card's top at about 155px; the top row ends at 72px, so 19px stay clear, which is the 62px the card needs above it (155 - 62 = 93, over 72).
- **Join page (Screens > Join page).** The top row is 44px, 16px from the top, so it reaches 60px, over where "Joining room" sat (text from 40px) and where the links at about 168px to 303px cross it: they collided. The page's top padding goes from 40px to 68px (8px under the row), so "Joining room" and the code start 28px lower. The gap above the colors with colors taken and the hint showing goes from 72px to 44px at 667, over the 32px minimum. Creating browser: the foot is taller, so that page already grows past 667 by the 40px the v16 rule derives, now 28px more (derived, footer follows). "Joining room" and the code are centred (see Decisions).
- **Content page nav row (Components > Content page nav row).** Right cluster: wordmark, Your stats, Log out, settings button, 12px between each. How to play arithmetic at 375 (335px box), estimates: Back 50 + wordmark 52 + Your stats 71 + Log out 52 + button 44 + 3 gaps of 12 = 305px, leaving about 30px between Back and the wordmark. At 360 (320px box): about 15px. Below 360 the wordmark drops from How to play's row (see Open questions). Guest: Log in is 46px, so the row has about 55px free at 375. Stats: only Log out: 50 + 52 + 12 + 52 + 12 + 44 = 222px of 335 (113px free), 58px free at 320, so the wordmark stays at every width on stats.
- **Form page shell nav row (Components > Form page shell).** Right cluster: Your stats, Log out, settings button, 12px apart, after the 28px wordmark at the left. At 375: wordmark about 73 + links and button 191 (71 + 12 + 52 + 12 + 44) = 264 of 335, 71px free. At 320 (280px box) with the 12px minimum gap that is 276, 4px free, too tight, so below 360 the wordmark takes 24px (about 63px, 14px free). The 44px row height is unchanged, so the name and colors and delete account pages are no taller. The login steps and the login link page keep the row as built, with no account links.
- **Stats foot (Screens > Stats; Components > Delete account link).** With Log out gone, **Delete account** is the foot's one control, still 14px, link role, 44px tall, as wide as its text, left-aligned (v17), 32px under the stats block (or the empty panel), where Log out sat. It is not pinned to the window's bottom: on desktop the page is about 480px of 800 and a pinned link would float far from the block. Phone page: about 616px of 667 (was 660), so it still fits. "Right under Log out, no gap" no longer applies.
- **Settings button.** Its size, look and place are unchanged on every screen; the links sit beside it, never in its place. Settings menu: the 304px menu opens over the links on a phone, as the brief says, unchanged.
- **Shared rules, v16.** "Landing desktop: the account line hangs under the actions card ..." and "Landing phone and join page: the line adds height ..." end for the landing; for the join page the line still adds its height. "The game screens and How to play show nothing of accounts" ends for How to play.
- **Wordmark tracking.** The Content page nav row spec says -0.04em; `HowToPlayTh` draws -0.025em. The boards here use -0.04em, as the spec has it. Not changed on any existing board.

## Decisions the spec does not cover

- Account links are 14px, weight 600, the link role, 12px apart and 12px before the settings button, 44px tall each. Instead of: 15px or 16px as Log out had, which does not fit the tightest rows.
- On the landing the links go in the settings button's row and the wordmark column does not move at 375 and wider. Instead of: a row of their own above the wordmark (+44px, ending the pre-v16 height the brief asks for).
- Landing phone, logged in, below 375 wide: the links take their own 44px row and the wordmark column starts 44px lower. Instead of: shrinking the wordmark (no width below 375 clears it) or dropping a link.
- Join page: top padding 40px to 68px, so "Joining room" and the code clear the 44px top row. Instead of: leaving the line under the links, which collides at about 168px to 303px, or moving the row.
- Join page: "Joining room" and the code are drawn centred, as Screens > Join page says ("centred at its top"). `acct-join-p-dark` draws them left-aligned; that board stays as history.
- How to play and the form pages: below 360px wide the wordmark drops (How to play) or takes 24px (form pages), arithmetic above. Instead of: wrapping the links to a second row, or smaller links.
- Stats: Delete account stays left-aligned at 14px, 32px under the block, not pinned to the bottom and not moved up to the nav row. Instead of: right-aligned or pinned to the foot of the window.
- Stats keeps the wordmark at every width: its row has only Log out, so it needs no drop. Instead of: one rule for both content pages.
- The wordmark sits 12px before Your stats, the same gap as between the links. Instead of: 16px, which costs 4px on How to play's row.
- The name and colors board reads Ada's color as the 4th preset (`#9B59B6`) marked 1, as `me-name-p-dark` has it.

## Open questions

- **How to play from a room, below 360px wide.** Its nav row cannot hold Back, the wordmark, Your stats, Log out and the settings button at 320 or 340 wide, so the wordmark drops there. From a room, Back goes to the game and the wordmark was the only link to `/`; below 360 that route is gone from the page (the closing "Start a game" only shows without a room). Not drawn on any board. Options: (1) drop the wordmark on How to play below 360px and accept it (recommended: only phones narrower than 360px, and the browser's Back and the game screen's own way out remain). (2) Keep the wordmark and wrap the account links to a second 44px row below 360px: nothing is lost, the page grows 44px there, and the links are no longer beside the settings button. Behaviour: SPEC, Accounts, Where an account shows (the links "beside" the settings button) and Routes (`/how-to-play?game=`).

## Artboards added or changed

All added, none changed. Canvas notes: one new title, "19 · Account links at the top (ticket 165)".

- `top-landing-p-light` (375 + callout, 1213×727): Landing, phone, light, guest, whole page with the footer, Log in at the top. Callout: the logged-in top row in both themes at rest, Your stats focused, Log out focused, and the guest Log in focused.
- `top-landing-d-dark` (1280×860 + callout, 2480×860): Landing, desktop, dark, logged in, Your stats and Log out at the top, no account line. Callout: the guest Log in at the desktop top and the notice after deleting 16px above the card, both themes; the phone top with Log in and the notice under the tagline, both themes.
- `top-join-p-dark` (375×727 + callout, 1213×727): Join page, phone, dark, logged in, Ada prefilled, two colors taken, links at the top, the account line under Join kept. Callout: the guest top (Log in) and the guest foot with "Log in to count this game in your stats", and the Continue as Ada top with the links, both themes.
- `top-htp-p-light` (375×660 + callout, 1445×900): How to play, phone, light, logged in, the top down to the first section's heading and lead. Callout: the guest row (Log in) and the logged-in row with Log out focused at 375, the desktop rows (944px box at 1280) logged in with Your stats focused and guest with Log in focused, both themes.
- `top-stats-p-dark` (375×727 + callout, 1445×940): Stats, phone, dark, numbers, a one-line email, Ada with three dots, whole page; Log out beside the settings button, Delete account alone at the foot. Callout: the desktop nav row at rest and Log out focused, the foot at rest and Delete account focused, both themes.
- `top-name-p-light` (375×744 + callout, 1335×800): Name and colors, phone, light, logged in, Ada prefilled, her color marked 1, Your stats and Log out in the shell's nav row. Callout: the delete account page's top at 375 and the shell's row in the 448px box at 1280 (at rest and Your stats focused), both themes.
