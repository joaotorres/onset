Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v17, 2026-12-10.

# Design brief: the account links at the top (ticket 165)

## Context

Onset is real-time multiplayer Set: each player plays on their own player screen (a phone or a computer), a big screen is optional, and an optional account (an email that logs in with an emailed code) keeps a player's stats across games. These screens are the pages around the game: the landing, the join page, How to play, the stats page and the two account form pages. Anyone uses them, guests and logged-in players, on phones first and on desktops.

Glossary terms these screens show:

- **Account links**: the links at the top of a page, beside the settings button: Log in for a guest, Your stats and Log out for a logged-in browser. On every page but the game screens and the login pages. Avoid: "account line" (that is the join page's line under Join), "user menu"
- **Account line**: the join page's line under Join, kept by this ticket
- **Content page**: a page people read rather than play on, in the 944px content box. Today How to play and the stats page
- **Form page**: a page for one short task with a form, in a 448px box: the login steps, the login link page, the name and colors page and the delete account page
- **Settings menu**: the menu on every page Onset renders, where a player chooses the theme and the card colors
- **Stats**: a logged-in player's games played, sets found, win rate and fastest claim

The request: "Move the log in / log out link to the top of the page, next to the settings button, as most websites do." Today the landing shows the account controls in an account line under the actions card, and the stats page has Log out at its foot. Triage settled where they go (Spec facts below); this pass draws how they look and how they share the top row with the settings button and each page's nav row.

## What to design

Six boards, each one screen in one state at one width. Other states, the other theme, keyboard focus and the desktop width go in callouts beside a board, as the v16 and v17 boards do. Every screen here is built: draw each from the code as it renders today (the screen sections and component specs quoted below describe it), with this ticket's change. New boards, prefixed `top-`. No Favicon board: the design system has no `## Favicon` section, so the app has its own.

1. **`top-landing-p-light`**: Landing, phone, 375 wide, whole page with the byline footer, light, guest. **Log in** at the top beside the settings button. The account line under Start a game's sub-line is gone, so the phone landing is back to its pre-v16 height (content 660px of 667px with both checkboxes, so 375×727 with the footer). Callout: the logged-in top row (Your stats, Log out) in both themes, each control at rest and focused, and the guest Log in focused in both themes
2. **`top-landing-d-dark`**: Landing, desktop, 1280×860, dark, logged in. **Your stats** and **Log out** at the top beside the settings button. The account line that hung 16px under the actions card is gone; nothing else moves. Callout: the guest Log in at the desktop top, both themes; and where the landing notice after deleting an account sits now (Screens > Landing, Notice after deleting) with Log in at the top, on desktop and phone
3. **`top-join-p-dark`**: Join page, phone, 375×727, dark, logged in, not the creator, "Ada" prefilled, two colors taken. **Your stats** and **Log out** at the top beside the settings button; the account line under Join stays ("Playing as EMAIL. This game counts in your stats."). Check the top row against "Joining room" and the code under it. Callout: the guest top (Log in) with the guest account line under Join ("Log in to count this game in your stats"), both themes; and the top row on the Continue as NAME state
4. **`top-htp-p-light`**: How to play, phone, 375 wide, light, logged in, the top of the page down to the first section (not the whole page). The nav row holds ← Back, the "Onset" wordmark, **Your stats**, **Log out** and the settings button in a 335px box: the tightest row of this brief. Callout: the guest nav row (Log in) at 375, and the desktop nav row (944px box at 1280) logged in and guest, both themes
5. **`top-stats-p-dark`**: Stats, phone, 375 wide, dark, with numbers, a one-line email and the name line with three dots, whole page. The nav row holds ← Back, the wordmark, **Log out** (only Log out: Your stats is this page) and the settings button. At the foot, **Delete account** alone, since Log out left it: place it in the wider box as the design pass decides. Callout: the desktop nav row at 1280 and the foot at 1280, both themes, Log out and Delete account focused
6. **`top-name-p-light`**: Name and colors, phone, 375 wide, light, logged in, the form page shell's nav row with the wordmark at the left and **Your stats**, **Log out** and the settings button at the right, the page under it as built (Ada prefilled, her color marked 1). Callout: the delete account page's nav row (the same shell, same links), and the shell's nav row at 1280 (448px box), both themes

States every board must account for, drawn or in its callout: guest (Log in), logged in (Your stats and Log out; on stats only Log out), keyboard focus on each control, dark and light. There is no loading, empty or error state of the account links: Log in and Your stats are plain links and Log out a plain form submit with no submitting look (Shared: Rules added in v16, "The form page buttons have no submitting look").

Not on any board, and must not appear: the login email step, the code step and the login link page (no account links there), the big screen and the player screen (no accounts there).

## Spec facts, per screen

### Every screen of this brief

SPEC, Accounts, Where an account shows:

> - **The account links**, at the top of the page beside the settings button (§8 Settings menu), as most websites put them: on the landing, the join page, How to play, the stats page, the name and colors page and the delete account page. Not on the login steps or the login link page, which would only link to themselves, and not on the game screens (below). For a guest, one **Log in** link to `/login`, whose return address is the page it was pressed on, its path and query, so logging in from How to play or a join page brings the player back there. Logged in, **Your stats** (a link to `/stats`) and **Log out**, with no email: the two fit a 375px top row beside the settings button, and the email shows in full on the stats page. On the stats page itself only **Log out**, since Your stats is that page. Their look and how they share the row with the settings button and a page's nav row come from the design pass. History: until ticket 165 the landing had an account line under the actions card ("Log in to keep your stats"; "Logged in as EMAIL", Your stats and Log out), Log out sat at the foot of the stats page, and How to play showed nothing of accounts.
> - **Game screens** (the big screen, the player screen) show nothing of accounts. The email never shows to anyone but its User (§17 Privacy).
> - **Log out**: a button posting to `/logout`, in the account links at the top, its one place. It ends this browser's session, keeps the known-browser cookie and lands on `/`. A Player stays its User's after logout.

SPEC §8 Settings menu, Opening it:

> - **Opening it**: a settings button with the accessible name "Settings", always in the same place on a screen. On the pages that carry the account links (Accounts, Where an account shows), they sit beside it. Where it sits on each screen and how the menu opens (a sheet, a popover) comes from the design pass. It never moves SET!, the pill slot or the board, and it keeps the player screen's and the big screen's no-page-scroll rules (§8, Player screen; §10 Component)

SPEC §5 Routes:

> | GET | `/login` | The email step (Accounts, Screens). `?return_to=` a path on the app; a logged-in browser goes straight there |
> | POST | `/logout` | End this browser's session, then `/` |
> | GET | `/stats` | The logged-in User's stats; `/login?return_to=/stats` for anyone else |

SPEC, Accounts, Screens, The return address:

> - **The return address**: a path on Onset handed to `/login` as `?return_to=` by the link that opened it, stored with the code. Anything else (another host, `//`, a full URL) is ignored, and the return address is then `/`. A logged-in browser opening `/login` goes straight to it.

SPEC §17 Custom events (Log out's event is unchanged; Log in and Your stats send none):

> | `logged_out` | none | `POST /logout`, sent from the landing it lands on |

SPEC §8 Views & UX, Width:

> A content page, today How to play (`/how-to-play`, §5) and the stats page (`/stats`, Accounts, Stats), holds its content in a centred 944px box (`mx-auto max-w-[944px]`) with the side gutter on an outer wrapper (`px-5 sm:px-8 lg:px-10`: 20px, 32px from 640px, 40px from 1024px), so the gutter never narrows the box; below 1024px wide the box is the window less the two gutters. [...] A **form page**, one short task with a form (the login steps, the login link page, the name and colors page and the delete account page, Accounts), holds its content in a centred 448px box (`mx-auto max-w-md`), the form class of jt-playbook `LAYOUT.md`, inside the same gutter wrapper.

### 1, 2. Landing

SPEC §8 Landing:

> - **The account links** (Accounts, Where an account shows) sit at the top of the page beside the settings button: **Log in** for a guest, **Your stats** and **Log out** for a logged-in browser. History: until ticket 165 an account line under the actions card held them.
>
> On phones the join form comes first, since joining is what phones come here for.

The landing's Log in returns to `/` (the page it was pressed on).

SPEC, Accounts, Deleting an account, After:

> - **After**: the browser lands on `/` with "Your account and your stats are deleted." in a notice, news and not an error, so never red or green: `role="status"`, so a screen reader reads it on arrival, with no close button, shown on that one page load only, as the flash is. The account links at the top show **Log in**. [...]

SPEC §8 Byline footer, Where (the fit):

> It fits inside the first screen: the page is a viewport-tall column in which `main` grows and the footer comes last, so when the content fits the screen the footer sits at the bottom edge and the page does not scroll, and when the content is taller the footer follows it. The footer never overlaps content.

### 3. Join page

SPEC, Accounts, Where an account shows:

> - **Join page**: the account links at the top, and, under Join, for a guest, "Log in to count this game in your stats", which goes to `/login` and returns to the join page. Logged in, "Playing as EMAIL. This game counts in your stats." This line stays beside the account links, since it says whether this game counts. The name field comes prefilled from `User#last_player_name` (§4) when the User has one, and the color selected follows the User's preferred colors (§8 Join page, Name and colors below); the player may change either.

SPEC §8 Join page:

> Accounts change the page for a logged-in browser only as Accounts, Where an account shows, Name and colors and Claim profile, say: the account links at the top, the account line under Join, the name prefilled from `User#last_player_name`, the color selected from the User's preferred colors, and, when the User already has a player in the room, **Continue as NAME** in place of the form.

The join page's top Log in returns to the join page, path and query, as its account line's does.

### 4. How to play

SPEC §5 Routes:

> | GET | `/how-to-play?game=` | The rules page, linked from the landing and the player screen. With `?game=` holding a room code (`Game::CODE_FORMAT`), **← Back** and the closing **Back to the game** go to that room's player screen `/games/:code/controller`; with anything else, or no code, Back goes to `/` and the closing section offers **Start a game** and **Join with a room code** instead. Only a code is ever accepted, never a path or URL, so Back cannot leave the site |

Its Log in returns to `/how-to-play?game=CODE` when opened from a room, so the player comes back to the rules with their way back to the game.

### 5. Stats

SPEC, Accounts, Stats:

> - **What the page shows**: "Your stats" and the User's email, then the User's name (or "No name yet") with the preferred colors as dots in their order, and a **Change name and colors** link to the name and colors page (Name and colors above), then four numbers over every finished game. [...] A quiet **Delete account** link sits at the foot (Deleting an account below); **Log out** is in the account links at the top (Where an account shows above).
> - **The page**: a content page (§8 Views & UX, Width), in How to play's 944px box, with its nav row laid out as How to play's: a **← Back** link at the left, the "Onset" wordmark and the settings button at the right. Back always goes to `/`, though the account links' **Your stats** now opens the page from any page that carries them: the landing is the home every page returns to, and a plain link needs no history. Back is a plain link and sends no event, as How to play's does not. How the stats and Delete account sit in the wider box comes from the design pass. History: until ticket 144 the stats page was a 448px form page whose only way off was the wordmark.

SPEC, Accounts, Deleting an account, The way there:

> - **The way there**: the **Delete account** link at the foot of the stats page opens `/account/delete`, a form page. A browser that is not logged in goes to `/login?return_to=/account/delete`.

### 6. Name and colors, and delete account

SPEC, Accounts, Screens, The way back:

> - **The way back**: the "Onset" wordmark at the left of each form page's nav row is a link to `/`, as How to play's wordmark is. The form pages have no **← Back** link: the page that sent the player varies (the landing, the join page, the stats redirect), and the return address already brings them back once the task is done. The stats page has one (Stats below).

SPEC, Accounts, Name and colors, When it is asked (the page a new User lands on after their first login, so its top row already shows Your stats and Log out):

> - **When it is asked**: after a login whose User has no name yet, by code or by link, the page opens before the return address, carrying it, so Save goes on to where the login was going. [...] Nothing forces the page: leaving it by the wordmark leaves the User logged in with no name, the join page then works as for a User with none, and the next login asks again. There is no Skip link.

SPEC, Accounts, Deleting an account, The confirm page:

> - **The confirm page**: "Delete your account?", then "This deletes the account for EMAIL and your stats for good. It can't be undone. Rooms you're playing in carry on, with you as a guest." A **Delete account** button, which sends `DELETE /account`, and a **Keep my account** link back to `/stats`.

## Design rules, quoted verbatim from docs/design-system.md v17

### Shared: Themes (v6), the rows these screens use

> | Page | `gray-950` | `gray-50` `#F9FAFB` | ground |
> | Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
> | Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` | `gray-200` | decorative |

> | Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
> | Values (`gray-200`: host name, How to play values, tip text) | `gray-200` | `gray-800` | 14.05:1 |
> | Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
> | Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |

> | Links and step numbers | `blue-300`, `blue-400` | `blue-700` | 6.41:1 |

> | Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |

> | Notice (v17: news after a redirect, not a meaning color) | `gray-900`, `gray-800` border, `gray-200` text (14.3:1) | white, `gray-200` border, `gray-800` text (14.68:1) |

### Shared: Rules added in v6

> - Two themes, Dark and Light. A light screen changes colors only, plus the card wrapper's edge: every element, size and position is the dark screen's. Values in Shared: Themes (v6)
> - Page boards carry the byline footer under a viewport-tall `main`: landing and join page at 375×727 (667 + 60) and 1280×860 (800 + 60)

### Shared: Rules added in v15

> - The link is a plain text link in the existing link role, never a quieter gray (a gray link under a filled button reads as a label) and never filled or bordered, so Play again stays the one primary action
> - The link's hover look applies only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen), the rule of v10 extended to it; its keyboard focus look is on every screen

### Shared: Rules added in v16

> Accounts (ticket 128; SPEC, Accounts). Applies to the four form pages (the login email step, the code step, the login link page and stats) and to the account line on the landing and the join page. The game screens and How to play show nothing of accounts.
>
> - Every form page takes the one shell (Components > Form page shell): the same nav row, box, heading, sub-line and spacing on all four. Its settings button lives in the box's nav row, not at the window's corner as on the landing and the join page. Since v17 stats is a content page and the name and colors and delete account pages are form pages (Shared: Rules added in v17)
> - The form page buttons have no submitting look: each form is a plain page submit
> - The account line stays quieter than every action above it: 14 to 15px text against the 52 to 60px buttons, never a fill or a border. On the landing and the join page a long email (up to 254 characters) stays on one line and ends in an ellipsis, the full email in the element's `title`; on the login steps, the login link page and stats it wraps anywhere (`overflow-wrap: anywhere`) and is never cut
> - The v15 link rule extended: a text action that is a button (Log out) takes the link role's look, never a gray, so no text control reads as a label (Components > Log out button)
> - Landing desktop: the account line hangs under the actions card outside the grid's centring, so the card and the brand column do not move. Landing phone and join page: the line adds height, and where the content then passes the window the page grows and the footer follows (Screens > Landing, Join page)

This ticket ends the v16 line "How to play show[s] nothing of accounts" and the landing's account line; the rest of v16 holds.

### Shared: Rules added in v17

> - Stats is a content page (ticket 144): How to play's 944px box and gutters (SPEC §8 Views & UX, Width), How to play's nav row (Components > Content page nav row), the heading 64px under the nav row from 1024px and 40px on phones. A content page is read from the top, not centred on a task, so it takes no 96px drop. The form pages are now the login email step, the code step, the login link page, the name and colors page and the delete account page. Boards `acct-stats-p-dark` and `acct-stats-empty-d-light` stay on the canvas as the 448px page ticket 134 built; `me-stats-d-dark` and `me-stats-p-light` win
> - The content page is left-aligned throughout: on stats the name line, Change name and colors, Log out and Delete account start at the box's left edge, each as wide as its text, never a full-width centred block
> - Delete account on stats is quieter than Log out by size (14px against 16px) and by coming last, never by a gray: the v15 and v16 link rule holds (Shared: Rules added in v15, v16)
> - A notice is not an error: news after a redirect (today only "Your account and your stats are deleted." on the landing) takes the panel role with the values text color (Shared: Themes (v6), Notice), never red (something went wrong) and never green (ready, correct, start)

With Log out gone from the foot of stats, Delete account is the foot's one control: it keeps its 14px link look (never a gray), and its place in the wider box is this pass's.

### Components > Settings button

> - Settings button (v6): an icon button, `aria-label="Settings"`, `aria-expanded` true while the menu is open, the Lucide gear icon (stroke 2). Closed: transparent, icon in secondary text. Open: the raised fill, icon in primary text. In the `layouts/_settings` partial, which each page's own view renders, outside every broadcast target. Two sizes:
>   - Pages (landing, join page, How to play, the form pages since v16, stats) and the big screen: 44×44, radius 12, 1px subtle border, 20px icon. Big screen: 56×56, radius 16, 26px icon
>   - Where it sits on each screen: Screens below

### Components > Settings menu, Placement

> - Placement: it opens away from its button, right-aligned to it, 8px from it, 12px on the big screen (`mb-3`, 108px from the bottom over the 96px-high corner button, as Screens > Settings button placement gives): below a top-right button (landing, join page, How to play), above a footer or corner button (Screens below). It covers SET! and part of the board while open on the player screen

The menu is 304px wide, right-aligned to its button, so on a phone it opens over the account links beside the button; that is fine, it stays as built.

### Components > Log out button

> - Log out button (v16, ticket 128): a `<button>` in a form posting to `/logout`, drawn exactly as a link in the link role: weight 600, 1px underline at a 4px offset, no fill, no border, focus outline radius 8 (Shared: Rules added in v16)
>   - In the landing's account line: 15px, inline, 44px tall
>   - At the foot of stats (v17, ticket 144): 16px, line-height 20px, as wide as its text and left-aligned, 44px tall, 32px under the stats block or the empty panel, with Delete account right under it (Components > Delete account link). Was a full-width centred 44px block in the 448px box

Both placements end with this ticket: Log out has one place, the account links at the top. Draw its new size and look there.

### Components > Account line

> - Account line (v16, ticket 128): under the landing's actions card and under Join on the join page (SPEC, Accounts, Where an account shows). Never a fill or a border (Shared: Rules added in v16)
>   - Guest: one link in the link role, 15px, weight 600, 1px underline at a 4px offset, 44px tall, centred: "Log in to keep your stats" (landing), "Log in to count this game in your stats" (join page)
>   - Logged in, landing: two rows, 64px. Row 1 "Logged in as EMAIL", 14px secondary text (7.93:1 dark, 7.23:1 light, line-height 20px), the email in body text at weight 500. Row 2 Your stats (a link) and Log out (Components > Log out button), 15px weight 600, 44px tall, 24px apart, centred
>   - Logged in, join page: two 14px secondary lines, "Playing as EMAIL." (the email in body text, weight 500) and "This game counts in your stats.", centred, 40px
>   - A long email stays on one line, cut with an ellipsis at the line's width (`white-space: nowrap; overflow: hidden; text-overflow: ellipsis`), the full email in the element's `title`; the line never wraps or grows
>   - Keyboard focus: the focus outline, radius 8

After this ticket the account line is the join page's only; the landing's rows go.

### Components > Content page nav row

> - Content page nav row (v17, ticket 144): How to play's nav row as built, reused on stats. `flex justify-between`, 44px tall, the first thing in the 944px box; its top 16px from the page on phones and 28px from 1024px, as the form pages'
>   - "← Back" at the left: a link to `/`, 44px tall, 14px weight 600 in body text (`gray-300` dark, `gray-700` light), no underline; hover to primary text only where the device hovers; focus outline radius 8
>   - At the right: the "Onset" wordmark (display face, 20px, weight 800, -0.04em, primary text, a link to `/`), then the settings button (Components > Settings button, 44×44) 12px after it
>   - Boards `me-stats-d-dark` (Back at rest and focused, both themes, in a callout), `me-stats-p-light`

As built, How to play's own nav row sits 24px from the page top on phones (40px from 768px), stats' 16px and 28px from 1024px. Draw each as built.

### Components > Form page shell (the nav row)

> - Form page shell (v16, ticket 128): the page of `/login`, `/login/code`, `/login/link/:token`, and since v17 `/account/edit` and `/account/delete` (`/stats` left it for a content page in v17), the form class of SPEC §8 Views & UX, Width. The gutter wrapper (`px-5 sm:px-8 lg:px-10`) around a centred 448px box (`mx-auto max-w-md`; 335px at 375 wide). `main` is the viewport-tall column, the byline footer after it
>   - Nav row, the first thing in the box, 44px tall: the "Onset" wordmark on the left as a link (display face, 28px, weight 800, -0.04em, primary text, no underline, a 44px tall target; where it leads is ticket 128's Design proposes, as How to play's nav row has the wordmark) and the settings button on the right (Components > Settings button, the 44×44 page size), so it sits at the box's top-right corner (Screens > Settings button placement)
>   - Content top-aligned: 40px under the nav row on phones, 96px from 1024px (Shared: Rules added in v16)

The login steps and the login link page keep this nav row unchanged (no account links). Only the name and colors and delete account pages add the links.

### Components > Delete account link

> - Delete account link (v17, ticket 129, stats): a link to `/account/delete` right under Log out, no gap, in Log out's look at 14px: weight 600, the link role (`blue-300` dark, `blue-700` light), 1px underline at a 4px offset, 44px tall, as wide as its text, left-aligned, focus outline radius 8. Quieter than Log out by size and by coming last, never by a gray (Shared: Rules added in v17)

### Components > Landing notice

> - Landing notice (v17, ticket 129): one line of news after a redirect, today "Your account and your stats are deleted.". The Notice panel (Shared: Themes (v6)): panel fill with the subtle border, radius 12, padding 12px 16px, 15px weight 500, line-height 22px, values text, no close button. Not red and not green (Shared: Rules added in v17)

### Screens > Settings button placement

> - Landing: top-right, phone 20px from the top and 16px from the right, desktop 28px and 32px
> - Join page: top-right, 16px and 16px
> - How to play: in the nav row, after the "Onset" wordmark, 12px gap
> - Stats (v17): as How to play, in the content page nav row after the wordmark (Components > Content page nav row)
> - Form pages (v16): in the box's nav row, at its right end, so it sits at the box's top-right corner: 16px from the top and 20px from the right edge on the phone, 28px from the top from 1024px. The phone has no separate place for it

The settings button keeps its place on every screen: "always in the same place on a screen" (SPEC). The account links go beside it, never in its place.

### Screens > Landing

> - Desktop: brand on the left (wordmark 136px, tagline 24px `gray-300`, three fanned cards with the caption in `gray-400`), actions on the right in a 448px `gray-900` card with a `gray-800` border: the mode toggle, Start a game (`blue-600`, 60px, display type), its sub-line in `gray-400`, a divider, then "Have a room code?", the code field and a `gray-800` Join button
> - Phone, top to bottom: wordmark and tagline, the join form, a divider, the mode toggle and Start a game, then the fanned cards and caption at the bottom
> - Account line (v16, ticket 128; Components > Account line). Desktop: 448px wide and centred, hanging 16px under the actions card, absolutely positioned under it outside the grid's centring, so the card and the brand column do not move; logged in it ends about 724px down the 800px `main`. Phone: its own row in the column, right after Start a game's sub-line and before the fanned cards and caption, with the column's 20px gap. Guest: +64px, the content 724px of 667px, 57px over: the page is 784px tall and the footer follows the content, so the fanned cards cross the first screen's edge and the byline is below it. Logged in: +84px, 744px, 77px over, a page of 804px. With "Room not found" showing a further 26px (750px guest, 770px logged in, derived). Boards `acct-landing-d-dark` (1280×860, dark, logged in, both checkboxes unchecked) and `acct-landing-p-light` (375×784, light, guest, the whole page)
> - Notice after deleting (v17, ticket 129; Components > Landing notice). Phone: its own row right under the tagline, with the column's 20px gap, so it is read first and stays clear of the settings button; it adds 66px (46px plus the gap), so the guest landing goes from 784px to 850px and the footer follows. Desktop: 448px wide, hanging 16px above the actions card, absolutely positioned outside the grid's centring, as the account line hangs 16px under it, so the card and the brand column do not move; it needs 62px clear above the card (Open questions). Board `me-landing-deleted-p-dark` (375×850, dark, guest, the whole page)

As built, the phone landing's column is centred in `main` (`flex items-center justify-center`, padding 28px top and bottom) with the settings button absolutely positioned at its top-right; the wordmark is 52px. Without the account line, the phone's guest and logged-in landing are the same height.

### Screens > Join page

> - Account line (v16, ticket 128; Components > Account line): the last thing in the column's foot stack, 8px under the control above it. Join stays at the foot; the stack grows upward into the gap above the colors, which stays at least 32px at 667 with colors taken and the hint showing. Creating browser: Join, then "Use this screen as the big screen instead" 14px under it as built, then the account line 8px under the link, so the room action stays next to Join and the quietest line sits lowest. With the base error box and the account line the column runs about 40px past 667, so the page grows and the footer follows (derived). Board `acct-join-p-dark` (375×727, dark, logged in, not the creator, "Ada" prefilled, two colors taken, the muted hint)
> - Continue (v16, ticket 128): "You're in this room as NAME" (17px, weight 500, body text, NAME in weight 600 primary, centred) and **Continue as NAME** (the Join button's look) replace the whole form, at the foot of the column under the thumb where Join was, the sentence 16px above the button and the account line 8px under it; between them and the code the page is empty. Board `acct-join-continue-p-light` (375×727, light, logged in, already in the room)

As built, the join page's `main` has 40px top padding and "Joining room" (15px secondary) is centred at its top, under the settings button's row.

### Screens > Stats

> - `/stats`, a content page since v17 (Shared: Rules added in v17): the 944px box in the content page gutters, the content page nav row (Components > Content page nav row), then, all left-aligned:
>   - "Your stats" as the heading (display face, 36px, weight 800, -0.02em, line-height 1.1, primary text), 64px under the nav row from 1024px, 40px on phones
>   - The email 8px under it (16px, weight 500, body text, wrapping anywhere and never truncated: this is the page where the user reads it in full)
>   - The name line 24px under the email (Components > Name line), **Change name and colors** right under it as the inline text link (Components > Form page shell)
>   - The stats block 32px under the link (Components > Stats block), or the empty panel in its place with no finished game
>   - **Log out** 32px under the block or panel, **Delete account** right under it (Components > Log out button, Delete account link)
> - Fit: with numbers, a one-line email and the name line the phone page is 660px of 667, so it fits; a long email pushes everything below it down by its extra lines and the footer follows (v16 rule, unchanged)

### Screens > How to play

> - Top to bottom: the nav row ("← Back", the "Onset" wordmark, the settings button), the header, Every card has four features (four panels), What makes a Set (two green-ringed panels), Almost, but not a Set (a red-ringed panel, then Quick check and Tip on blue tints), Playing Onset (four numbered panels, then No Set on the table? and End of the game), Ready to play?, the byline footer

### Screens > Name and colors, Delete account

> - `/account/edit`, the form page shell: "Your name and colors" (two lines at 335px), the sub-line "They fill in the join page, so joining a room takes one tap.", then the form 32px under it: the Your name field group (Components > Your name field), 24px to the Preferred colors fieldset (Components > Preference swatch grid), 24px to **Save** (the shell's primary button)

> - `/account/delete`, the form page shell: "Delete your account?" (two lines at 335px), the sub-line with the email in weight 600 primary text wrapping anywhere, then 32px under it **Delete account** (Components > Form page shell, Destructive button) and right under it, no gap, **Keep my account** as the text link block, to `/stats`. No submitting look and no error state. Fits the first screen

### Changed since the boards

The boards were handed off at v17 on 2026-12-09. One changelog entry came after, and it changes nothing drawn, so no board needs it applied:

> - v17, 2026-12-10: ticket 164, the records corrected to SPEC, nothing new designed: the quoted SPEC §10 Palette's `card_colors` cookie gets its fresh year on every page load and the pick's background request (ticket 116), the Themes pointer names the `theme` cookie's renewal and that request, and the `settings` Stimulus controller line says a pick also sends `POST /display_preferences` and every page load takes the picks from the cookies; the rest of the quote matches SPEC again too: the selected card's sentence on the claimer's color, the big screen grid's ticket 107 size rule, and the form pages and stats in Themes' every page (Shared: Visual rules, SPEC §10 Palette, Component, Themes; Components > Stimulus controllers).

## What to decide

Decide these yourself, within the rules above, and list each under "Decisions the spec does not cover":

- The account links' look: size and weight, link role or another existing role, the gap between them and to the settings button, focus look. They are text actions, so the v15 and v16 rule holds: the link role, never a gray, never filled or bordered
- How the 375px rows fit, with arithmetic: the How to play and stats nav rows (← Back, wordmark, links, settings button in 335px) and the form page shell's (28px wordmark, links, settings button in 335px). If a row cannot hold everything at 320px wide, say what gives and why
- Where Delete account sits at the foot of stats now that it stands alone
- Whether the landing notice's phone and desktop places still hold with the top row

## Boundaries

- Change no existing board. Add the six `top-` boards; every existing board of these screens (`acct-landing-*`, `acct-join-*`, `me-stats-*`, `me-name-p-dark`, `me-delete-p-light`, `me-landing-deleted-p-dark`, `l-htp-p`, `s-htp-p-dark`, `HowToPlayTh`, `d-htp-d`, the landing and join boards) stays as drawn, as history. For these built screens the code, as the screen sections above describe it, is the truth for every part this brief does not touch, and the new `top-` boards are the truth for the top rows, the landing without its account line and the stats page's foot
- Add no token and no new color: every value here comes from Shared: Themes (v6)
- Nothing of accounts on the big screen or the player screen; no account links on the login email step, the code step or the login link page
- The settings button keeps its size, look and place on every screen
- Behaviour is SPEC's: where each link goes and what Log out does are settled above. A change to behaviour goes under "Open questions", never into a board

## The return

At the end of the work, return exactly this, writing `None` under a heading with nothing in it. Begin the return with the `Design return` line: no command such as `/request` or `/design-entry` before it, since a pasted command does not run.

```
Design return for tickets 165.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

## How every reply ends

```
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
```
