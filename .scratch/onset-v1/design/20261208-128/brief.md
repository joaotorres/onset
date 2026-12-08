Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v15, 2026-12-08.

# Design brief: ticket 128

## Context

Onset is a real-time multiplayer web version of the card game Set. Each player plays on their own player screen, a phone or a computer, and an optional big screen (a TV or laptop) shows the room to the whole table. Every page comes in two themes, Dark and Light, picked per browser in the settings menu. A light screen changes colors only: every element, size and position is the dark screen's (Shared: Rules added in v6).

Ticket 128 adds optional **accounts**. Playing never needs one. A player may log in with a 6-digit code emailed to them (the same email carries a login link), so that their finished games count toward their **stats**. Nothing in a room changes for a logged-in player: the big screen, the player screen and How to play show nothing of accounts. What this brief designs: three login pages, a stats page (all four are **form pages**, a new page class for Onset), and two small additions to built pages, the landing and the join page. The people who see these screens are players on a phone or at a computer, before or between games.

Glossary terms these screens show:

- **Account**: "A player's optional persistent identity: an email that logs in with a login code, so their finished games count toward their stats. Code name `User`. Playing never needs one; in a room the player is still a `Player`." Avoid in copy: profile, member, user
- **Login code**: "The 6-digit code Onset emails to log in, good for 10 minutes and 5 tries. The same email carries a login link, which logs in the browser that presses its Log in button." Avoid: magic link, password, OTP
- **Stats**: "A logged-in player's games played, sets found, win rate and fastest claim over every finished game, kept as one result per game so they outlive the room." Avoid: profile, history, leaderboard
- **Form page**: "A page for one short task with a form, held in a 448px box: the login steps, the login link page and stats."
- **Room**: "One game, identified by its six-character room code, from waiting through play to the end."
- **Settings menu**: "The menu on every page Onset renders, all but the static error pages, where a player chooses how Onset looks on their browser, such as the theme or the card colors."

## What to design

New parts, each drawn once and reused:

- **The form page shell**: the 448px box inside the gutter wrapper, the settings button, the byline footer, the vertical placement of the content in a viewport-tall page, and a page heading style. SPEC gives no nav row, wordmark or back link on these pages; How to play has a nav row ("← Back", the "Onset" wordmark, the settings button). Decide whether a form page carries a way back to the landing (and what), and list it under Decisions the spec does not cover: it is something a user would notice, so triage confirms it
- **The email field and the code field**, with their labels (SPEC gives no label words: choose them, and list them), at rest, focused and with an error; the code field numeric, one field of 6 digits (not six boxes, unless you give a reason)
- **A full-width primary button** on a form page (Send code, Log in, Continue as NAME), from the existing `blue-600` primary role
- **The account line**: one quiet line under the landing's actions card and under Join on the join page, for a guest (a text link) and for a logged-in browser (the email, Your stats, Log out; Log out is a button posting a form, drawn as a quiet text-style control). "Quieter than every action above it". A long email (up to 254 characters) must not break it: say how it truncates or wraps
- **The stats block**: four numbers with their labels, and the empty state

The boards, themes alternating so both show every new part. A board's state is given: draw exactly it. Each is self-contained (imports no themed component, as the "11 · Bots" to "16 · Leaving after the game" boards are), so no existing board changes. They go in a new row under a new title note, "17 · Accounts (ticket 128)", below the "16 · Leaving after the game" row. That row's tallest board is 1080px tall at y 57498 and ends at y 58578, so put the title note at x 0, y 59058, in the same `title1` kind, and the boards at y 59338, 80px apart left to right starting at x 0, a board with a callout as wide as the callout makes it. Add the note and the boards to `project/canvas.json` (`notes`, `boards` and `order`).

Page boards with the byline footer are 375×727 (phone) and 1280×860 (desktop), as Shared: Rules added in v6 says. A form page's box is 448px, so at 375px wide it is the window less the 20px gutters (335px).

1. `acct-login-email-p-dark`: Email step, `/login`, 375×727, dark. Default: "Log in to Onset", the sub-line, the empty email field, **Send code**. A callout beside the frame (outside it, as `hide-big-correct-dark` does) shows the field with each of its three errors in both themes: "Enter your email.", "That doesn't look like an email." and "Try again in 8 minutes" (the email kept in the field for the wait)
2. `acct-login-code-d-light`: Code step, `/login/code`, 1280×860, light. Default: "Check your email", the sentence with the email ("We sent a code to ada.lovelace@example.com. ..."), the empty code field, **Log in**, then the **Use a different email** link. A callout shows the field with the failed-code message ("That code didn't work. Check it, or get a new one.", the typed code kept) and with a wait ("Try again in 5 minutes"), both themes
3. `acct-login-link-p-light`: Login link page, `/login/link/:token`, 375×727, light. Default: "Log in to Onset", "as ada.lovelace@example.com", **Log in**. A callout shows the page's content in its expired state ("This login link has expired or was already used." and a **Get a new code** link, no email, no Log in button), both themes
4. `acct-stats-p-dark`: Stats, `/stats`, 375×727, dark. "Your stats", the email, the four numbers (Games played 23, Sets found 87, Win rate 35%, Fastest claim 2.4 s), **Log out** at the foot
5. `acct-stats-empty-d-light`: Stats, 1280×860, light, no finished game: "Your stats", the email, "No finished games yet. Your stats start with your next game." in place of the numbers, Log out at the foot
6. `acct-landing-d-dark`: Landing, desktop, 1280×860, dark, logged in: the account line under the actions card reads "Logged in as ada.lovelace@example.com", **Your stats**, **Log out**. Start from `deck-landing-d-light` (the actions card as built, with both checkboxes; draw them unchecked). A callout shows the guest line ("Log in to keep your stats") in both themes, and the logged-in line with a long email
7. `acct-landing-p-light`: Landing, phone, 375×727, light, guest: "Log in to keep your stats". Start from `deck-landing-p-dark` (both checkboxes unchecked). Place the line "under the actions card": on the phone the card's parts stack (the join form, the divider, the toggle, both checkboxes, Start a game and its sub-line) and the fanned cards and caption follow; say where the line goes. Fit: the phone landing's content is 660px of 667px with both checkboxes, so the line will make the page taller than the window; that is allowed (the footer follows the content, SPEC §8 Byline footer), say by how much
8. `acct-join-p-dark`: Join page, 375×727, dark, logged in, not the creator: "Joining room", the code, **Your name** prefilled ("Ada", from the last name the account played as), the colors with two taken, **Join**, then the account line "Playing as ada.lovelace@example.com. This game counts in your stats." under Join. Start from `Join` (dark) with the v7 values (the `muted` hint, the `gray-500` field border). A callout shows the guest line ("Log in to count this game in your stats") in both themes, and, for the creating browser, how the line sits with **Use this screen as the big screen instead** (both under Join; choose the order and say it)
9. `acct-join-continue-p-light`: Join page, 375×727, light, logged in, the account already has a player in this room (the room is playing): "Joining room", the code, "You're in this room as Ada" and **Continue as Ada** in place of the whole form (no name field, no colors, no Join), then the account line. No "game already started" box: Continue works in any status

Nine boards, more than a round usually takes: the ticket is one flow and is not split across rounds.

Not drawn, derived from these, a line each in the return: every state above in the other theme; the email step and code step at the other width; the landing phone logged in; the join page with a base error and the account line; the stats page with a long email.

Not designed here: the email (plain text, no design pass, SPEC Accounts, The email), loading states (each form is a plain page submit; if you want a submitting look on the buttons, propose it under Decisions), and any page this brief does not name. No Favicon board: the app already has a favicon.

## Built screens

The landing and the join page are built and deployed; the code is the truth for every part this brief does not touch.

**Landing (code).** Desktop (from 1024px, `lg:`): a two-column grid, the brand column on the left (wordmark, tagline, the fanned cards with "That's a Set: ..." and the "New to Set? How to play →" link in the link role, `blue-400` dark, `blue-700` light, semibold, 44px tall), and on the right the 448px actions card (`gray-900` with a `gray-800` border, radius 24, padding 36px, 28px gaps) holding the mode toggle, the two checkboxes, **Start a game** with its sub-line, a divider, then "Have a room code?", the code field and Join. The card is vertically centred in the grid, spanning both rows. Phone: one column, max 384px, 24px gaps: wordmark and tagline, the join form, the divider, the toggle, both checkboxes, Start a game and its sub-line, then the fanned cards and caption. The settings button is top-right (phone 20px from the top, 16px from the right; desktop 28px and 32px).

**Join page (code).** A column, max 384px, centred, 40px from the top: "Joining room" (15px secondary), the code (60px display extra bold), the base error box when there is one, then the form 40px under it with 32px gaps: **Your name** (14px label in body text, the 56px field, radius 12, `gray-900` fill dark, white light, `gray-500` border at rest), **Pick a color** (the 4×2 grid of 56px swatches, 12px gaps, the hint "Faded colors are taken. The letter shows by whom." in muted text when one is taken), then at the foot of the column **Join** (56px, radius 16, `blue-600`, 22px display bold) and, for the creating browser, "Use this screen as the big screen instead" (15px `blue-300` dark, `blue-700` light, underlined, 14px under Join). The settings button is top-right, 16px and 16px. The byline footer follows `main`.

Changes since the join boards (tickets 46, 54, 90) are the v7 colors, which the design system already gives, and server logic: the boards `Join` and `JoinTh` are not redrawn. The landing's newest boards, `deck-landing-d-light` and `deck-landing-p-dark`, match the code as built since ticket 110.

## Spec facts, per screen

Quoted from SPEC.md, each with its heading.

### All four form pages (`## Shared: 8. Views & UX`, Width; `## Accounts`, Screens)

> A **form page**, one short task with a form (the login steps, the login link page and the stats page, Accounts), holds its content in a centred 448px box (`mx-auto max-w-md`), the form class of jt-playbook `LAYOUT.md`, inside the same gutter wrapper.

> [the gutter wrapper] (`px-5 sm:px-8 lg:px-10`: 20px, 32px from 640px, 40px from 1024px), so the gutter never narrows the box

> Each is a form page (§8 Views & UX, Width), with the settings menu and the byline footer. Words are as below. Look and layout come from the design pass.

`## 8. Byline footer`, Where:

> after `main` on the landing, How to play, the join page and the form pages (the login steps, the login link page and stats, Accounts), centred in the content-page box (Views & UX, Width: the gutter wrapper and the 944px box) on all of them [...] It fits inside the first screen: the page is a viewport-tall column in which `main` grows and the footer comes last, so when the content fits the screen the footer sits at the bottom edge and the page does not scroll, and when the content is taller the footer follows it. The footer never overlaps content.

`## 8. Settings menu`:

> One menu for the choices a player makes about how Onset looks on their browser, on every page the app renders: the landing, How to play, the join page, the form pages (Accounts), the big screen and the player screen. [...] a settings button with the accessible name "Settings", always in the same place on a screen. Where it sits on each screen and how the menu opens (a sheet, a popover) comes from the design pass.

### Login, the rules behind the screens (`## Accounts`, Login; Codes and limits)

> - **No passwords and no sign-up step.** One flow does both: an email, then a code. A right code, or a login link, for an email with no User creates the User silently, with nothing else asked: a User is an email and nothing more. The player's name stays on each `Player`. The screens never say whether an email has an account. Emails are compared trimmed and ignoring case.

> - **A code** is 6 digits. Only its digest is stored. It lasts 10 minutes and takes 5 tries. A new code for an email replaces the one before, and that one's link with it
> - **Per email**: 3 codes sent in 10 minutes, and the guess limit across codes (`login_failures`, §4): no wait for the first 10 failures in a row, then 1, 5 and 30 minutes after the 10th, 11th and 12th, and 1 hour after the 13th and each one after. [...]
> - **Per IP address**: 10 codes sent and 30 code tries in 10 minutes, for every browser
> - **Over a limit**, the screen says how long to wait, with the minutes left rounded up: "Try again in 8 minutes". It says so on the email step for codes sent, with the email kept, and on the code step for the waits after wrong codes and the per-IP try limit. It reads the same for any email. A try made during a wait is not checked and not counted: the code keeps its tries and the wait does not grow
> - **Every failed code gets one message**, "That code didn't work. Check it, or get a new one.", whether the code was wrong, replaced, expired or out of tries. The typed code is kept, so the code step reveals no more than the email step
> - **The login link** is exempt from the wrong-code waits, since it cannot be guessed. It is single-use, expires with its code, and a login by it clears the failure count as a code does

So the login link page has no wait state: SPEC names a wait only on the email step and the code step. If you think it needs one, say so under Open questions.

### Email step (`## Accounts`, Screens; `## Shared: 5. Routes`)

> - **Email step** (`/login`): "Log in to Onset", then "Keep your stats across games. Playing never needs an account." An email field and **Send code**. Errors go under the field: "Enter your email." when it is blank, "That doesn't look like an email." when it is malformed, and the wait when it is over a limit. A code sent opens the code step.
> - **The return address**: a path on Onset handed to `/login` as `?return_to=` by the link that opened it, stored with the code. Anything else (another host, `//`, a full URL) is ignored, and the return address is then `/`. A logged-in browser opening `/login` goes straight to it.

> | POST | `/login` | Send a login code and link to the email, then the code step; the email step back with its error or wait |

### Code step (`## Accounts`, Screens; Routes)

> - **Code step** (`/login/code`): "Check your email", then "We sent a code to EMAIL. It works for 10 minutes. You can also tap the link in the email." A code field (numeric, `autocomplete="one-time-code"`) and **Log in**, then a **Use a different email** link back to the email step with the email filled in. That is also how to get a new code, under the same limits, so there is no resend button and no cooldown to show. The email in progress is kept in the Rails session for 10 minutes. With none, the code step sends the visitor to the email step. A right code logs in and goes to the return address.

> | POST | `/login/code` | Check the code: log in and go to the return address, or the code step back with its message |

### Login link page (`## Accounts`, Screens; Routes)

> - **Login link page** (`/login/link/:token`): "Log in to Onset", "as EMAIL", and a **Log in** button that posts to the same path. Opening the page signs nobody in, so a mail scanner that opens the link cannot use it up. The button signs in this browser and goes to the return address stored with the code. A link that has expired, been used, been replaced or never existed shows "This login link has expired or was already used." and a **Get a new code** link to `/login`, with no email, the same for every case.

### Stats (`## Accounts`, Stats)

> - **What the page shows**: "Your stats" and the User's email, then four numbers over every finished game. **Games played** is the rows. **Sets found** is correct claims. **Win rate** is the games where the User was the sole winner (`Game#winner`) over games played, as a whole percent, so a tie for first is not a win. **Fastest claim** is the shortest time from SET! to a correct Set being judged (`Claim#started_at` to `resolved_at`), in seconds to one decimal, "2.4 s". Every finished room counts: with bots, Hide scores, First to 5 or Deck levels. The rows keep those as columns, so a later split by them loses nothing. With no finished game the numbers are replaced by "No finished games yet. Your stats start with your next game." There is no list of games. **Log out** sits at the foot.
> - **Who sees it**: only its User, at `/stats`. There is no public profile. A browser that is not logged in goes to `/login?return_to=/stats`.

SPEC does not say what **Fastest claim** shows for an account with finished games but no correct Set yet (there is no time to show). Choose how that number reads and list it under Decisions the spec does not cover; draw it in the callout of board 5 or as a line in the return.

### Where an account shows (`## Accounts`, Where an account shows)

> - **Landing**: the account line under the actions card (§8 Landing). For a guest, "Log in to keep your stats", which goes to `/login` and returns to `/`. Logged in, "Logged in as EMAIL", **Your stats** and **Log out**.
> - **Join page**: under Join, for a guest, "Log in to count this game in your stats", which goes to `/login` and returns to the join page. Logged in, "Playing as EMAIL. This game counts in your stats." The name field comes prefilled from `User#last_player_name` (§4) when the User has one, and the player may change it.
> - **Game screens** (the big screen, the player screen) and How to play show nothing of accounts. The email never shows to anyone but its User (§17 Privacy).
> - **Log out**: a button posting to `/logout`, in the landing's account line and on the stats page. It ends this browser's session, keeps the known-browser cookie and lands on `/`. A Player stays its User's after logout.

`## 8. Landing (`/`)`:

> - **The account line** (Accounts, Where an account shows), under the actions card: "Log in to keep your stats", a link to `/login`, for a guest; "Logged in as EMAIL", **Your stats** and **Log out** for a logged-in browser. Quieter than every action above it; its look and place come from the design pass.

> On phones the join form comes first, since joining is what phones come here for.

### Join page (`## 8. Join page`; `## Accounts`, Claim profile)

> Accounts change the page for a logged-in browser only as Accounts, Where an account shows and Claim profile, say: the account line under Join, the name prefilled from `User#last_player_name`, and, when the User already has a player in the room, **Continue as NAME** in place of the form.

> - **Joining again from another browser**: when the User already has a Player in the room, the join page shows "You're in this room as NAME" and **Continue as NAME** in place of the form. It posts to `/games/:code/players/continue`, which gives this browser that Player's `player_token` and opens its player screen, in any status: it adds no player, so the 8-player cap and the block on late joining do not apply. The first browser keeps playing as that Player too.

> Portrait. "Joining room" with the code in large type, since the code is what people check. [...] **Your name** (max 20). [...] **Join** sits at the bottom, under the thumb. In the browser that created the room (its `host_game` cookie matches), a **Use this screen as the big screen instead** text link sits under Join and opens the room's big screen `/games/:code` in the same tab; other browsers do not show it. [...] Field errors show under their field; base errors (game already started) in a red box.

Claim profile is otherwise silent: logging in claims this browser's guest player with no message (`## Accounts`, Claim profile, At login), so there is nothing to draw for it.

### Privacy (`## Shared: 17. Telemetry`, Privacy)

> A User's email is shown only to that User, on the login steps, the landing, the join page and their stats: never on a game screen, in a broadcast or in telemetry.

### Colors and contrast (`## Shared: 10. Cards and visual system`, Visual system)

> - **Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size: body, secondary and muted text alike [...], and the placeholders in form fields, as the white-on-color rules in the meaning table below are. The labels of disabled controls are exempt, as WCAG makes them, and keep the disabled looks `docs/design-system.md` gives
> - **A form field's border at rest** at least 3:1 against the field's fill and against the surface around it, because a field sits on a surface close to its fill and its border is all that shows it. Today the room code field on the landing and the name field on the join page

> | blue-600 | SET! and primary actions |
> | red | wrong claim, timeout, lockout |

The two new fields (email, code) join the room code and name fields under the field-border rule.

## Design rules, quoted verbatim from docs/design-system.md v15

### Shared: Themes (v6), the roles these screens use

> | Role | Dark | Light | Light ratio |
> |---|---|---|---|
> | Page | `gray-950` | `gray-50` `#F9FAFB` | ground |
> | Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
> | Raised, bordered (Join, Copy link, Show QR) | `gray-800`, border `gray-700` | `gray-100`, border `gray-300` | `gray-900` text 16.12:1 |
> | Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` | `gray-200` | decorative |
> | Field border at rest (the landing's room code field, the join page's name field) | `gray-500` (v7, was `gray-700`): 3.67:1 against `gray-900`, 4.16:1 against `gray-950`, so 3:1 against fill and surround on the landing phone, the landing desktop actions card and the join page; `gray-600` is 2.34:1 on `gray-900` | `gray-500` | 4.84:1 on white, 4.63:1 on `gray-50` |
> | Field border with an error | `red-500` | `red-600` | 4.62:1 |
> | Input fill | `gray-950` (desktop), `gray-900` (phone) | white | ground |

> | Role | Dark | Light | Light ratio |
> |---|---|---|---|
> | Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
> | Values (`gray-200`: host name, How to play values, tip text) | `gray-200` | `gray-800` | 14.05:1 |
> | Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
> | Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |
> | Muted (Room CODE footer, tray slot numbers, player screen settings icon, big screen empty band, "No one yet" and a locked player's row, the "/N" of the No Set count, join page hint) | `muted` `#7C8390` (v7, was `gray-500`): 5.28:1 on `gray-950`, 4.88:1 on the No Set band (`#130F29`), 4.65:1 on `gray-900`; never on `gray-800` (3.85:1) | `gray-500` | 4.63:1, 4.84:1 on white, 4.51:1 on the No Set band (`purple-50`); never on `gray-100` (4.40:1) |
> | Placeholder (v7: room code and name fields) | `muted` `#7C8390`: 4.65:1 on the `gray-900` fill, 5.28:1 on the `gray-950` desktop fill | `gray-500` | 4.84:1 on white |

> Dark text ladder on `gray-950` (v7): primary 19.27:1, values 16.25:1, body 13.66:1, secondary 7.93:1 (6.99:1 on `gray-900`), muted 5.28:1. Muted stays a step apart from secondary rather than merging into `gray-400`, so the footer, the empty band, "No one yet" and a locked player's row stay quieter than labels and the deck line, and dark keeps the five steps light has.

> Meaning colors as fills with white text are the same in both themes: `blue-600`, `violet-600`, `purple-700`, `red-600`, `green-700`. So is the claim fill, `yellow-400` with `gray-950` text.

> | Base error box | `red-950`, `red-700` border, `red-200` | `red-50`, `red-600` border, `red-800` |

> | Red (field errors, ✗, Wrong) | `red-400` (`red-300` label, `red-200` value in the Not a Set row) | `red-700` (label), `red-800` (value) | 6.19:1, 7.60:1 on `red-50` |
> | Links and step numbers | `blue-300`, `blue-400` | `blue-700` | 6.41:1 |

> | Disabled gray button (Start game with 1 player, Join when full) | `gray-800` + `gray-500` (not `muted`: disabled labels are exempt, v7) | `gray-200` + `gray-600` (6.10:1) |
> | Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
> | Segmented track | `gray-950` on a panel, `gray-900` on the page | `gray-100` on a panel, white on the page |
> | Byline at rest | `gray-400`, 1px underline `#FF4F5E` | `gray-600`, underline `#C60B1E` (5.79:1) |
> | `theme-color` | `#030712` | `#F9FAFB` |

### Shared rules

> - Two themes, Dark and Light. A light screen changes colors only, plus the card wrapper's edge: every element, size and position is the dark screen's. Values in Shared: Themes (v6) (rule added in v6)
> - A panel with no border (big screen room tile and player pills, How to play panels, the QR tile) gets a 1px `gray-200` inset edge in light, as a `box-shadow`, so nothing resizes. Panels that already have a border keep it, recoloured (v6)
> - Light muted text (`gray-500`) sits only on the page or on white in light, never on `gray-100`. Dark muted: Shared: Rules added in v7 (v6)
> - Page boards carry the byline footer under a viewport-tall `main`: landing and join page at 375×727 (667 + 60) and 1280×860 (800 + 60) (v6)
> - Dark muted text and dark placeholders are `muted` `#7C8390`, never `gray-500`. Dark muted sits only on `gray-950`, `gray-900` (the placeholders in their fields) or the No Set band, never on `gray-800` (3.85:1) (v7)
> - The two form fields' border at rest is `gray-500` in both themes. Their error border is unchanged (`red-500` dark, `red-600` light) (v7)
> - Built dark boards still draw muted `gray-500` and the `gray-700` field border; this file and `DarkSheet` win. The code is the truth for each built screen's layout (v7)
> - The link's hover look applies only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen), the rule of v10 extended to it; its keyboard focus look is on every screen (v15)
> - The link is a plain text link in the existing link role, never a quieter gray (a gray link under a filled button reads as a label) and never filled or bordered, so Play again stays the one primary action (v15, said of Back to the main screen; the nearest precedent for a text link under a primary button)

> `font-display`: Bricolage Grotesque (Google Fonts link in the layout). Only for display text: wordmark, room code, scores, SET!, headlines, countdown digits. Body copy stays on the default sans.

> | Color | Meaning |
> |---|---|
> | blue-600 | SET! and primary actions |
> | violet-600 | quick game |
> | purple | No Set. It used to be red; red now only means wrong or locked |
> | red | wrong claim, timeout, lockout |
> | green | ready, correct, start, play again (`green-700` for white text; `green-600` is only about 3.3:1) |

(Red for a field error is the established use: Screens > Landing, Room not found; Join page, field errors.)

### Components

> - `layouts/_byline_footer` (v3): "by joaotorr.es" after `main` on the landing, How to play and the join page, never on the big screen or player screen. `gray-400` 14px weight 500 with a 1px red underline; on hover or keyboard focus the dot hops and the domain fades into the logo colours (`--wm-*`), held until the next page load. Styles in `app/assets/tailwind/application.css` (`.byline`, `.wm-*`), fixed across joaotorr.es apps

> - Settings button (v6): an icon button, `aria-label="Settings"`, `aria-expanded` true while the menu is open, the Lucide gear icon (stroke 2). Closed: transparent, icon in secondary text. Open: the raised fill, icon in primary text. In the `layouts/_settings` partial, which each page's own view renders, outside every broadcast target. Two sizes:
>   - Pages (landing, join page, How to play) and the big screen: 44×44, radius 12, 1px subtle border, 20px icon. Big screen: 56×56, radius 16, 26px icon

> - Hide scores checkbox (v13, ticket 109): "Hide scores until the end", a native checkbox in the Start a game form between the mode toggle and Start a game, unchecked by default, submitting `hide_scores` (SPEC §8 Landing). A 44px row, the whole row the target; 24px box, radius 6, 2px edge; 12px from the box to the 16px label (weight 500, primary text: 16.98:1 dark, 17.74:1 light); 4px inset on both sides, so the box lines up under the toggle's rounded edge. 14px gaps around it on desktop, 10px on the phone, as the form's. [...]
>   - Keyboard focus: the focus outline, 2px `blue-500` at 2px offset, around the box (4.83:1 on `gray-900`, 5.48:1 on `gray-950`, 3.68:1 on white, 3.52:1 on `gray-50`); checked takes the same ring

> - Back to the main screen link (v15, ticket 123): [...] A plain `<a>` to the landing, same tab, no confirmation, sans (not the display face), weight 600, underlined, no fill, no border, no icon or arrow. The color is the link role of Shared: Themes (v6), the one the join page's "Use this screen as the big screen instead" and the big screen's "Join from this computer →" use. [...]
>   - Player screen, all three layouts: a block the full width of its column, 44px tall (the touch target for links), text centred, underline 1px with a 4px offset, no gap above it [...] Dark `blue-300` on `gray-950` 11.17:1, light `blue-700` on `gray-50` 6.41:1 (6.70:1 on white). [...]
>   - Keyboard focus, everywhere: the focus outline, 2px `blue-500`, offset 2px, radius 8 (6 on the 24px big screen box): 5.48:1 on `gray-950`, 3.52:1 on `gray-50`

### Screens

> Settings button placement (tickets 40, 41)
>
> - Landing: top-right, phone 20px from the top and 16px from the right, desktop 28px and 32px
> - Join page: top-right, 16px and 16px
> - How to play: in the nav row, after the "Onset" wordmark, 12px gap

> ### Landing (ticket 08)
>
> - Desktop: brand on the left (wordmark 136px, tagline 24px `gray-300`, three fanned cards with the caption in `gray-400`), actions on the right in a 448px `gray-900` card with a `gray-800` border: the mode toggle, Start a game (`blue-600`, 60px, display type), its sub-line in `gray-400`, a divider, then "Have a room code?", the code field and a `gray-800` Join button
> - Phone, top to bottom: wordmark and tagline, the join form, a divider, the mode toggle and Start a game, then the fanned cards and caption at the bottom
> - Room not found: "Room not found" in `red-400` under the code field, the field empty with a `red-500` border
> - [...] Landing, Deck levels checkbox (v14, ticket 110): [...] Boards `deck-landing-d-light` (1280×860, light, Hide scores unchecked, Deck levels checked) and `deck-landing-p-dark` (375×727, dark, both checked, default state), both with the byline footer and no scroll. Each row costs 44px plus the 14px form gap on desktop (58px, 116px for both; the figure of 102px v13 gave was a miscount): the card is about 485px tall in 800px of main, so no desktop part moves. On the phone the second row costs 44px plus a 10px gap (54px): the content is 660px of 667px, 7px to spare. With "Room not found" showing it is 686px, 19px over: the page grows to 746px and the footer follows the content (SPEC §8 Byline footer, Where), which is the rule as written; only the fanned cards and the byline sit 19px lower (Open questions)

> ### Join page (ticket 08)
>
> - "Joining room" in `gray-400`, the code at 60px in display type
> - Base error (game already started): a `red-950` box with a `red-700` border and `red-200` text, under the code
> - Field errors in `red-400` under their field, the field with a `red-500` border
> - Color grid 4×2, 56px swatches. Selected: a white ring offset by `gray-950`, with a white ✓. Taken: the preset blended 30% over `gray-950`, the taker's initial in `gray-300` in display type
> - Join at the bottom (`blue-600`, 56px). For the creating browser, "Use this screen as the big screen instead" under it as a `blue-300` text link
> - Full room (every color taken, triage 08): "This room is full" in the base error box, no swatch selected, Join disabled as `gray-800` with `gray-500` text, as the big screen's disabled Start game. Wins over the join-full board, which shows no message
> - Light (v6): selected swatch a `gray-900` ring offset by `gray-50`; taken swatches blended over `gray-50` with the initial in `gray-700` (Shared: Themes (v6))

### Changed since the boards

The design system and the handed-off version are both v15: no newer version follows the handoff. The two v15 entries dated after it (tickets 125 and 126) correct the big screen's Ended state and the portrait game over, which this brief does not touch. The older join boards (`Join`, `JoinTh`) predate v7; apply it to boards 8 and 9:

> - v7, 2026-11-19: ticket 46, dark contrast: the new `muted` token `#7C8390` for dark muted text and placeholders (5.28:1 on `gray-950`, 4.65:1 on `gray-900`), kept a step below secondary; the dark field border at rest `gray-500`; the player screen settings icon following muted; disabled labels and non-field borders as built (Shared: Themes (v6), Shared: Rules added in v7), on the `DarkSheet` board.

## Boundaries

- Change no existing board. The nine boards are new, in a new row under a new title note, "17 · Accounts (ticket 128)". Add them and the note to `project/canvas.json`; read the file again right before publishing it, and publish it only because boards and a note are added.
- The landing and the join page are built: the code (Built screens above) is the truth for every part this brief does not touch. Their boards are not redrawn; boards 6 to 9 are new states beside them. The handoff doc marks `deck-landing-d-light` and `deck-landing-p-dark` `exploring`: they stay as they are.
- The words are SPEC's, quoted above. Do not reword them. Where SPEC gives no words (field labels, the Fastest claim with no correct Set, a way back from a form page), choose and list each under Decisions the spec does not cover.
- Draw no behaviour the spec does not state: no sign-up step, no display name, no resend button or countdown, no password, no Google sign-in, no game history list, no public profile, no account control on the big screen, the player screen or How to play, no message at login about a claimed player, no delete-account control (ticket 129, a later round). A decision a user would notice working differently goes under Decisions the spec does not cover and Open questions, never into a board silently.
- The account line stays quieter than every action above it: Start a game, Join and the other controls keep their size, look and place. On the landing desktop no part of the brand column or the actions card moves; on the join page Join stays at the foot of the column, under the thumb.
- No new meaning color and no new palette value if the existing roles will do (text roles, the link role, the primary `blue-600` fill, the field border and error roles, the base error box). If something needs a new token, say so under New tokens.

## The return

When the boards are drawn, finish with the return, in this exact format. Write `None` under a heading with nothing in it. Begin it with the `Design return` line: no command such as `/request` or `/design-entry`, since a pasted command does not run.

```
Design return for tickets 128.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

Say, in the return: the form page shell (box, gutters, top and bottom spacing, where the content sits in the viewport-tall page, the heading and sub-line styles, the settings button's place, any way back and why); each field (label, size, fill, border at rest, focus and error, placeholder if any, the error line's place and style) with the contrast ratios in both themes; the primary button and the text links (Use a different email, Get a new code, Log in to keep your stats, Your stats) with their sizes, colors, tap targets and focus looks; Log out's look as a quiet button in the account line and at the foot of stats; the account line's text roles, sizes, place and gap on the landing (desktop and phone) and on the join page, how it lays out the logged-in parts, and how a long email truncates or wraps; the stats block (numbers in display type or not, labels, layout at 335px and 448px, the empty state) and what Fastest claim reads with no correct Set; the phone landing's added height; and the derived states listed under Not drawn, a line each.

## How every reply ends

End every reply with:

1. **Pending decisions:** what you need from me before going on, each
   a bold title on a line of its own, not a bullet, explained so I can
   decide without opening anything else, then each option a line of its
   own starting with its bold number, `**1.**`, never a list item, your
   recommendation first.
   The numbers run on through all the decisions, never restarting, so I
   can answer with numbers alone ("1, 4"). `None` when there are none.
2. Only once the design is done: the line `Paste this into Claude
   Code:`, then the return alone, in the format above, in a fenced
   block of its own. Nothing after that block.
