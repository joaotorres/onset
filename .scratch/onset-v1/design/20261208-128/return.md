Design return for tickets 128.

## New tokens

None. Every color is an existing role of Shared: Themes (v6) and v7: page, panel, text ladder, field border at rest and with an error, input fill, link role, primary `blue-600`, base error box, focus outline.

## New components

- **Form page shell** (`/login`, `/login/code`, `/login/link/:token`, `/stats`): the gutter wrapper (`px-5 sm:px-8 lg:px-10`) around a centred 448px box (`mx-auto max-w-md`; 335px at 375 wide). `main` is the viewport-tall column, the byline footer after it.
  - Nav row, the first thing in the box: 44px tall. The "Onset" wordmark is on the left as a link to `/` (display face, 28px, weight 800, -0.04em, primary text, no underline, 44px tall target). The settings button is on the right (44×44, radius 12, 1px subtle border, 20px gear in secondary text), so it sits at the box's top-right corner: 16px from the top and 20px from the right edge on the phone, 28px from the top from 1024px.
  - Content is top-aligned: 40px under the nav row on phones, 96px under it from 1024px. It is top-aligned rather than centred so an error line appearing never moves the heading. All four pages fit the first screen at 375×667 and 1280×800, so the footer sits at the bottom edge and nothing scrolls.
  - Page heading: display face, 36px, weight 800, -0.02em, line-height 1.1, primary text, the same at every width.
  - Sub-line: 16px, line-height 1.5, body text (`gray-300` 13.66:1 dark, `gray-700` 9.86:1 light), 12px under the heading. An email inside it is weight 600 in primary text and wraps anywhere (`overflow-wrap: anywhere`).
  - Form: 32px under the sub-line. The field group (label, 8px, field, then the error line when there is one) has 24px to the button.
- **Email field**: label "Email" (14px, weight 600, body text: 13.66:1 dark, 9.86:1 light). The input is `type="email"`, `autocomplete="email"`, 56px tall, radius 12, 16px padding, 18px sans text.
  - Fill and text: `gray-900` on the phone and `gray-950` from 1024px in dark, white in light. Text is primary: 16.98:1 on `gray-900`, 19.27:1 on `gray-950`, 17.74:1 on white.
  - Border at rest: 2px `gray-500` in both themes. Dark: 3.67:1 against the `gray-900` fill and 4.16:1 against the `gray-950` page and desktop fill. Light: 4.84:1 on the white fill, 4.63:1 on the `gray-50` page.
  - Focused: the border stays, and the focus outline is added (2px `blue-500` at 2px offset): 5.48:1 on `gray-950`, 3.52:1 on `gray-50`.
  - Error: the border turns `red-500` dark (5.35:1 on `gray-950`, 4.71:1 on `gray-900`) or `red-600` light (4.62:1). The message sits 8px under the field, 14px, weight 500, line-height 20px, `red-400` dark (7.28:1 on `gray-950`) or `red-700` light (about 6.2:1 on `gray-50`). The field takes `aria-invalid` and `aria-describedby` to the message.
  - There is one error at a time. No placeholder.
- **Code field**: label "Login code". One input, not six boxes, because one field pastes, autofills from `autocomplete="one-time-code"` and clears like any other.
  - Attributes: `inputmode="numeric"`, `autocomplete="one-time-code"`, `maxlength="6"`.
  - Same box, fill, border, focus and error as the email field. The text uses the room code field's treatment: display face, 24px, weight 700, letter-spacing 0.24em, tabular figures.
  - No placeholder.
- **Form page primary button** (Send code, Log in, Continue as NAME): the join page's Join, full width of the box. 56px, radius 16, `blue-600`, white display text 22px weight 700 (5.17:1). Keyboard focus shows the focus outline.
- **Text link block under a button** ("Use a different email"): the Back to the main screen pattern (v15). Full width, 44px tall, text centred, no gap above, 16px weight 600, link role (`blue-300` 11.17:1 on `gray-950`, `blue-700` 6.41:1 on `gray-50`), 1px underline at 4px offset. Focus outline radius 8.
- **Inline text link** ("Get a new code"): same type, color and focus as the link block, but left-aligned and as wide as its text. It is 44px tall, 8px under the base error box.
- **Log out**: a `<button>` in a form posting to `/logout`, drawn exactly as a link in the link role: weight 600, 1px underline at 4px offset, no fill, no border, focus outline radius 8.
  - In the landing's account line: 15px, inline, 44px tall.
  - At the foot of stats: 16px, a full-width 44px block, 32px under the stats.
- **Account line** (landing and join page):
  - Guest: one link in the link role, 15px, weight 600, 1px underline at 4px offset, 44px tall, centred.
  - Logged in, on the landing: two rows. Row 1 is "Logged in as EMAIL" in 14px secondary text (7.93:1 dark, 7.23:1 light, line-height 20px), with the email in body text at weight 500. Row 2 is Your stats (link) and Log out (button styled as a link), 15px weight 600, 44px tall, 24px apart, centred. That is 64px in all.
  - Logged in, on the join page: two 14px secondary lines, "Playing as EMAIL." (email in body text, weight 500) and "This game counts in your stats.", centred. That is 40px.
  - A long email (up to 254 characters) stays on one line and is cut with an ellipsis at the line's width (`white-space: nowrap; overflow: hidden; text-overflow: ellipsis`). The full email goes in the element's `title`. The line never wraps or grows.
- **Stats block**: a `<dl>`, a 2×2 grid at every width with 12px gaps. Tiles are 161px at 335 and 218px at 448.
  - Each tile uses the panel role (`gray-900` with a `gray-800` border dark, white with a `gray-200` border light), radius 16, padding 16 18 18.
  - Label (`<dt>`): 14px, weight 500, secondary text (6.99:1 on `gray-900`, 7.56:1 on white), on top.
  - Number (`<dd>`): 8px under the label, display face, 40px, weight 700, primary text (16.98:1 dark, 17.74:1 light), tabular figures. In "2.4 s" the "s" is 22px, the same weight, 4px after the number.
  - Order: Games played, Sets found, Win rate, Fastest claim.
  - Empty state: one panel of the same role in place of the grid, radius 16, padding 24, 16px body text, line-height 1.5.

## New or changed rules

- Form pages: the shell above, the same on all four. The settings button lives in the box's nav row, not at the window corner as on the landing and the join page. The phone has no separate place for it.
- The heading and sub-line keep their place when an error appears. Errors push only what is under the field.
- The expired login link uses the base error box, 24px under the heading: `red-950` with a `red-700` border and `red-200` text dark, `red-50` with a `red-600` border and `red-800` text light, 15px weight 500. Get a new code follows 8px under it. The page then has no email and no Log in button.
- The stats email: 16px, weight 500, body text, 8px under "Your stats". It wraps anywhere and is never truncated, because this is the page where the user reads it in full. The grid is 32px under it, and Log out 32px under the grid.
- Landing, desktop: the account line hangs 16px under the actions card, 448px wide and centred. It sits outside the grid's centring (absolutely positioned under the card), so the card and the brand column do not move. Logged in, it ends about 724px down the 800px `main`.
- Landing, phone: the account line is its own row in the column, right after Start a game's sub-line and before the fanned cards and caption, with the column's 20px gap. Guest: +64px, so the content is 724px of the 667px window, 57px over. The page is 784px tall and the footer follows the content. The fanned cards cross the first screen's edge and the byline is below it. Logged in: +84px, 744px, 77px over, a page of 804px.
- Join page: the account line is the last thing in the column's foot stack, 8px under the control above it. Join stays at the foot; the stack grows upward into the gap above the colors, which stays at least 32px at 667 with colors taken and the hint showing.
- Join page, creating browser: Join, then "Use this screen as the big screen instead" 14px under it as built, then the account line 8px under the link. The room action stays next to Join, and the quietest line sits lowest.
- Join page, Continue: "You're in this room as NAME" (17px, weight 500, body text, NAME in weight 600 primary, centred) and **Continue as NAME** replace the whole form. Both sit at the foot of the column, under the thumb where Join was, with the sentence 16px above the button and the account line 8px under it. Between them and the code is empty page.
- The account line stays quieter than every action above it: 14-15px text against 52-60px buttons. It never uses a fill or a border.
- v15 link rule extended: text actions that are buttons (Log out) take the link role's look rather than a gray, so no text control reads as a label.

## Decisions the spec does not cover

- **Way back from a form page**: the "Onset" wordmark in a nav row at the top of the box, linking to `/`, as How to play's nav row has the wordmark. There is no "← Back" link, because the page that sent the user here varies (landing, join page, the stats redirect) and the return address already covers finishing the task. A user notices a way home on every login step and on stats.
- **Field labels**: "Email" and "Login code" ("Login code" being the glossary term).
- **Fastest claim with finished games but no correct Set**: the tile reads "None yet" in body type (20px, weight 600, body text: about 12:1 on `gray-900`, 10.31:1 on white) in place of the number, so it never reads as a time. Drawn in the callout of `acct-stats-empty-d-light`.
- **A wait on the code step keeps the typed code**, as a failed code does (SPEC says only that the failed code keeps it), so the user can resend once the wait ends.
- **The email form takes `novalidate`**: without it the browser's own bubble for a malformed `type="email"` would show instead of "That doesn't look like an email.".
- **The code field does not submit on the sixth digit**: Log in is pressed, so a mistyped code can be fixed first.
- **No submitting look on the buttons**: each form is a plain page submit, as the brief says.

## Open questions

None. The login link page needs no wait state, as the brief reads SPEC.

## Artboards added or changed

All new, in a new row under the title note "17 · Accounts (ticket 128)" (x 0, y 59058, `title1`, maxW 12922). The boards are at y 59338, 80px apart. No existing board changed.

- `acct-login-email-p-dark.dc.html` (x 0, 1727×727): email step, `/login`, 375×727, dark, default. The callout shows the email field focused, blank ("Enter your email."), malformed ("That doesn't look like an email.") and over the limit ("Try again in 8 minutes", the email kept), in dark and light
- `acct-login-code-d-light.dc.html` (x 1807, 2316×860): code step, `/login/code`, 1280×860, light, default, with Use a different email. The callout shows the code field focused, failed ("That code didn't work. Check it, or get a new one.", 482913 kept) and waiting ("Try again in 5 minutes"), in light and dark
- `acct-login-link-p-light.dc.html` (x 4203, 1213×727): login link page, 375×727, light, default. The callout shows the expired state in light and dark
- `acct-stats-p-dark.dc.html` (x 5496, 375×727): stats, 375×727, dark, 23 games, 87 sets, 35%, 2.4 s, Log out at the foot
- `acct-stats-empty-d-light.dc.html` (x 5951, 2344×860): stats, 1280×860, light, no finished game. The callout shows the four tiles at 448px with Fastest claim "None yet", in light and dark
- `acct-landing-d-dark.dc.html` (x 8375, 2344×860): landing, desktop, 1280×860, dark, logged in, both checkboxes unchecked. The callout shows the guest line at rest and with keyboard focus, and the logged-in line with a long email, in dark and light
- `acct-landing-p-light.dc.html` (x 10799, 375×784): landing, phone, light, guest, both checkboxes unchecked. Drawn as the whole page (784px: 724 of content plus the 60px footer) rather than 727, so the 57px overflow and the footer following the content show instead of being clipped
- `acct-join-p-dark.dc.html` (x 11254, 1213×727): join page, 375×727, dark, logged in, not the creator, "Ada" prefilled, Alex and Sam taken, the muted hint, Join, then the logged-in account line. The callout shows the guest line under Join, and the creating browser's foot (Join, big screen link, account line), in dark and light
- `acct-join-continue-p-light.dc.html` (x 12547, 375×727): join page, 375×727, light, logged in, already in the room: "You're in this room as Ada", Continue as Ada, then the account line

Not drawn, derived:

- Every state in the other theme: colors swap per Shared: Themes (v6) as the callouts show. Dark fields use the `gray-900` fill on phones and `gray-950` from 1024px; sizes and places are unchanged.
- Email step at 1280×860: the code step board's shell (448px box, nav row 28px down, content 96px under it) with the email step's content.
- Code step at 375×727: the email step board's shell. The email sentence wraps to about four lines at 335px, and the step still fits the first screen.
- Landing phone, logged in: the two-row account line (64px) in place of the guest link. Content is 744px, 77px over 667, and the page is 804px.
- Join page with the base error box and the account line: the column runs about 40px past 667, so the page grows and the footer follows. Join stays last in the column with the account line under it.
- Stats with a long email: the email wraps anywhere under "Your stats" and pushes the grid and Log out down by its extra lines. Nothing truncates.
