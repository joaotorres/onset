Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md version 16, 2026-12-09.

# Design brief: tickets 129, 143, 144, 145

## Context

Onset is real-time multiplayer Set: each player plays on their own device (the **player screen**), a shared **big screen** is optional. Accounts are optional: a player logs in with an emailed **login code** so their finished games count toward their **stats**. This round is the account pages a logged-in player sees, plus one fix to the **settings menu**, which every page carries.

Glossary terms these screens show:

- **Content page**: a page people read rather than play on, held in the 944px content box with its prose capped at 65ch. Today How to play and the stats page.
- **Form page**: a page for one short task with a form, held in a 448px box: the login steps, the login link page, the name and colors page and the delete account page.
- **Account**: a player's optional persistent identity: an email that logs in with a login code, so their finished games count toward their stats, with a name and preferred colors that fill in the join page. Never "user", "profile" or "member" in copy.
- **Preferred colors**: up to three player colors an account holds, in order. On the join page the first one still free in the room comes selected, then the next. Set on the name and colors page, never by a join. Never "favourite colors" or "default color".
- **Stats**: a logged-in player's games played, sets found, win rate and fastest claim over every finished game. Never "profile", "history" or "leaderboard".
- **Settings menu**, **Theme** (Match device, Light, Dark), **Card colors** (Classic, Color-blind).

## What to design

Six boards, no more. A board is one screen in one state at one width; put further states in a callout beside the frame, as the v16 `acct-*` boards do. Widths and heights are the design system's page boards: phone 375×727 (667 + 60 for the byline footer), desktop 1280×860 (800 + 60); a page taller than the window grows and the board with it. Board names are suggestions; make each self-contained, as the `acct-*` boards are.

1. **Stats page, desktop** (tickets 144, 145, 129): `me-stats-d-dark`, 1280 wide, dark. Logged in with numbers (23 games, 87 sets, 35%, 2.4 s), name "Ada" and three preferred colors as dots. Now a content page in the 944px box with the **← Back** nav row. Shows **Change name and colors**, **Log out** and, under it, the quieter **Delete account** link. You decide how the stats, Log out and Delete account sit in the wider box. Callout: Back, Change name and colors, Log out and Delete account at rest and focused, in both themes.
2. **Stats page, phone** (tickets 144, 145, 129): `me-stats-p-light`, 375 wide, light. No finished game (the empty panel), "No name yet" and no color dots. Callout: a long email (it wraps and is never cut) and a name with one dot.
3. **Name and colors page, phone** (ticket 145): `me-name-p-dark`, 375×727, dark. A first login that claimed a guest Player: "Ada" prefilled and her color marked **1**. Callout, in both themes: three colors marked (1, 2, 3) with the unmarked swatches inert, the empty first-time state (no name, nothing marked), the name error, the base error box "Pick up to 3 different colors.", and a swatch with keyboard focus. Desktop at 1280×860 is the form page shell's 448px box with this content: derived, not drawn.
4. **Delete account confirm page, phone** (ticket 129): `me-delete-p-light`, 375×727, light, default. Callout: the dark theme, and the **Delete account** button and the **Keep my account** link focused. Desktop is derived.
5. **Landing after deleting, phone** (ticket 129): `me-landing-deleted-p-dark`, 375 wide, dark, guest, with "Your account and your stats are deleted." shown. The landing has no notice look yet: only "Room not found" in red under the code field. Design where the notice sits and its look (not red: nothing went wrong). In a callout, its place on the 1280 desktop landing.
6. **Settings menu, Theme control** (ticket 143): change the `SettingsMenu` component board, so every board that imports it follows. Today "Match device" fills its selected segment almost edge to edge: 304px menu, 16px padding, track 1px border and 4px padding, 4px gaps, so each of the three segments is about 85px against a 12px/600 "Match device" label about 78px wide. Give the labels side space: a wider menu, segments sized to their labels, or another layout. You choose. Keep the Card colors control and every other part of the menu consistent with it. Callout: the Theme control with each option selected and one focused, in both themes, and the menu at the narrowest viewport (`max-w-[calc(100vw-2rem)]`, 343px at 375).

The design system has no `## Favicon` section, so no Favicon board.

The join page changes no look: the name comes prefilled and the selected swatch is the first preferred color still free, both drawn as today. Draw no join page board.

## Spec facts, per screen

### Stats page

From SPEC, Accounts > Stats:

> **What the page shows**: "Your stats" and the User's email, then the User's name (or "No name yet") with the preferred colors as dots in their order, and a **Change name and colors** link to the name and colors page (Name and colors above), then four numbers over every finished game. **Games played** is the rows. **Sets found** is correct claims. **Win rate** is the games where the User was the sole winner (`Game#winner`) over games played, as a whole percent, so a tie for first is not a win. **Fastest claim** is the shortest time from SET! to a correct Set being judged (`Claim#started_at` to `resolved_at`), in seconds to one decimal, "2.4 s"; with finished games but no correct Set yet it reads "None yet", so it never reads as a time. [...] With no finished game the numbers are replaced by "No finished games yet. Your stats start with your next game." There is no list of games. **Log out** sits at the foot, and under it a quieter **Delete account** link (Deleting an account below).

> **The page**: a content page (§8 Views & UX, Width), in How to play's 944px box, with its nav row laid out as How to play's: a **← Back** link at the left, the "Onset" wordmark and the settings button at the right. Back always goes to `/`: the landing's **Your stats** is the one link into the page, and the login redirect and **Keep my account** only bring the player back to it, so the landing is where they came from. Back is a plain link and sends no event, as How to play's does not. How the stats, Log out and Delete account sit in the wider box comes from the design pass. History: until ticket 144 the stats page was a 448px form page whose only way off was the wordmark.

> **Who sees it**: only its User, at `/stats`. There is no public profile.

From SPEC, Accounts > Screens:

> **The way back**: the "Onset" wordmark at the left of each form page's nav row is a link to `/`, as How to play's wordmark is. The form pages have no **← Back** link [...] The stats page has one (Stats below).

From SPEC, Shared: 8. Views & UX, **Width**:

> A content page, today How to play (`/how-to-play`, §5) and the stats page (`/stats`, Accounts, Stats), holds its content in a centred 944px box (`mx-auto max-w-[944px]`) with the side gutter on an outer wrapper (`px-5 sm:px-8 lg:px-10`: 20px, 32px from 640px, 40px from 1024px), so the gutter never narrows the box; below 1024px wide the box is the window less the two gutters. [...] Running prose on a content page (the intro under the headline, a section's intro line, the statement under What makes a Set) is capped at `max-w-[65ch]`, so its lines stay readable at any width; headings, the card diagrams and the panels that hold them use the whole box, and text inside a panel, already narrower than 65ch, takes no cap of its own. The byline footer sits in the same box (Byline footer below).

From SPEC, 8. Byline footer, **Where**: after `main` on [...] the stats page [...] centred in the content-page box [...] when the content fits the screen the footer sits at the bottom edge and the page does not scroll, and when the content is taller the footer follows it.

From SPEC, Accounts > Where an account shows: "**Log out**: a button posting to `/logout`, in the landing's account line and on the stats page."

From SPEC, Shared: 17. Privacy: "A User's email is shown only to that User, on the login steps, the landing, the join page and their stats."

Today's build (the code is the truth for it): How to play's nav row is `flex justify-between`, "← Back" at the left as a 44px-tall text link, 14px weight 600 in body text (`gray-300` dark, `gray-700` light, hover to primary), and at the right the "Onset" wordmark (display face, 20px, weight 800) and the settings button 12px after it. The current stats page is the v16 form page shell drawn on `acct-stats-p-dark` and `acct-stats-empty-d-light`, built as drawn.

### Name and colors page

From SPEC, Accounts > Name and colors:

> **What is kept**: the account's name in `User#last_player_name` (§4), under a Player's name rules (§4: present, at most 20 characters), and its **preferred colors** in `User#preferred_colors`: 0 to 3 of the 8 player colors, each at most once, in the player's order. The player colors are the same under both card colors settings (§10 Palette), so the page draws them as the join page does. A join still writes the name it used back to `last_player_name` (Claim profile above), so the name follows the latest one played under; a join never changes the preferred colors, which only this page sets.

> **When it is asked**: after a login whose User has no name yet, by code or by link, the page opens before the return address, carrying it, so Save goes on to where the login was going. A new User always gets it. An account from before ticket 145 that has joined a room already has its name from that join, so it is not asked; one with no name is asked at its next login. Nothing forces the page: leaving it by the wordmark leaves the User logged in with no name, the join page then works as for a User with none, and the next login asks again. There is no Skip link.

> **The page** (`/account/edit`): a form page (§8 Views & UX, Width) with the settings menu and the byline footer, its look from the design pass. "Your name and colors", then "They fill in the join page, so joining a room takes one tap." A **Your name** field, max 20, prefilled from `last_player_name` (or the claimed Player's, Claim profile above). Then **Preferred colors**: the 8 swatches in the join page's 4×2 grid, with the hint "Tap up to 3, in order. In a room you get the first one still free." Tapping a swatch makes it the next preference and marks it with its number, 1, 2 or 3; tapping a marked swatch takes it out and the ones after it move up one. With 3 marked, tapping an unmarked swatch does nothing until one is taken out. A small Stimulus controller (`color-preferences`) keeps the numbers and the hidden `preferred_colors[]` fields in tap order; the server keeps them in the order sent. **Save** (`PATCH /account`) stores both and goes to the return address. The name's errors go under the field, the same ones the join page's name field gives; a colors value that is not 0 to 3 different player colors, which only a script sends, brings the page back with "Pick up to 3 different colors." in the red base error box, saving nothing.

> **Changing them later**: the stats page's **Change name and colors** link (Stats below) opens the same page, which then goes back to `/stats` on Save.

From SPEC, Accounts > Claim profile, **At login**: "When the login then opens the name and colors page (Name and colors below), the claimed Player's name fills its name field and its color comes marked as the first preference."

From SPEC, Shared: 4. Data Model, `Player`: `name` 1–20 chars; `color` one of the 8 presets, `Player::PRESET_COLORS`: `#E74C3C #2ECC71 #F1C40F #9B59B6 #1ABC9C #E91E63 #00BCD4 #8BC34A`.

The join page's name error, as built: "Name can't be blank" under the field (the field's `maxlength="20"` stops a longer name). The join page's field has the placeholder "Enter your name"; the v16 form page fields have none.

### Delete account confirm page

From SPEC, Accounts > Deleting an account:

> A User deletes their account, and their stats with it, from the stats page. It cannot be undone.
>
> - **The way there**: the **Delete account** link at the foot of the stats page opens `/account/delete`, a form page.
> - **The confirm page**: "Delete your account?", then "This deletes the account for EMAIL and your stats for good. It can't be undone. Rooms you're playing in carry on, with you as a guest." A **Delete account** button, which sends `DELETE /account`, and a **Keep my account** link back to `/stats`. No code is asked: a browser logged in to the account is enough, as it is for every other account action, and all it can lose is a stats record.
> - **After**: the browser lands on `/` with "Your account and your stats are deleted." The landing's account line shows the guest line. A later login with the same email creates a new account, with no stats.

The way back on it is the wordmark, as on every form page (Accounts > Screens, The way back above). The page has no error state of its own.

### Landing after deleting

From SPEC, Accounts > Deleting an account, **After**, quoted above. The message rides the flash: it shows on that one page load. From SPEC, Accounts > Where an account shows: "**Landing**: the account line under the actions card (§8 Landing). For a guest, "Log in to keep your stats", which goes to `/login` and returns to `/`."

From SPEC, 8. Landing: "On phones the join form comes first, since joining is what phones come here for."

### Settings menu

From SPEC, 8. Settings menu:

> - **Theme** (§10, Themes): **Match device**, **Light** and **Dark**, Match device until the player picks
> - **Card colors** (§10, Palette): **Classic** and **Color-blind**, Classic until the player picks
>
> Later options join it the same way.
>
> - **Opening it**: a settings button with the accessible name "Settings", always in the same place on a screen. Where it sits on each screen and how the menu opens (a sheet, a popover) comes from the design pass. It never moves SET!, the pill slot or the board, and it keeps the player screen's and the big screen's no-page-scroll rules

> Each option is a native radio group, so the arrow keys move and pick in one step, as radios do

> **The game carries on under it**: an open menu never pauses play. [...] on the portrait player screen it covers SET! until it is closed

## Design rules, quoted verbatim from docs/design-system.md v16

### Shared: Themes (v6), the rows these screens use

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Page | `gray-950` | `gray-50` `#F9FAFB` | ground |
| Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
| Border, strong (toggle tracks, settings menu, QR sheet) | `gray-700` | `gray-300` | decorative |
| Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` | `gray-200` | decorative |
| Field border at rest (the landing's room code field, the join page's name field, v16 the email and login code fields) | `gray-500` (v7, was `gray-700`): 3.67:1 against `gray-900`, 4.16:1 against `gray-950`, so 3:1 against fill and surround on the landing phone, the landing desktop actions card and the join page; `gray-600` is 2.34:1 on `gray-900` | `gray-500` | 4.84:1 on white, 4.63:1 on `gray-50` |
| Field border with an error | `red-500` | `red-600` | 4.62:1 |
| Input fill | `gray-950` (desktop), `gray-900` (phone) | white | ground |

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
| Values (`gray-200`: host name, How to play values, tip text) | `gray-200` | `gray-800` | 14.05:1 |
| Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
| Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |
| Muted (Room CODE footer, tray slot numbers, player screen settings icon, big screen empty band, "No one yet" and a locked player's row, the "/N" of the No Set count, join page hint) | `muted` `#7C8390` (v7, was `gray-500`): 5.28:1 on `gray-950`, 4.88:1 on the No Set band (`#130F29`), 4.65:1 on `gray-900`; never on `gray-800` (3.85:1) | `gray-500` | 4.63:1, 4.84:1 on white, 4.51:1 on the No Set band (`purple-50`); never on `gray-100` (4.40:1) |
| Placeholder (v7: room code and name fields) | `muted` `#7C8390`: 4.65:1 on the `gray-900` fill, 5.28:1 on the `gray-950` desktop fill | `gray-500` | 4.84:1 on white |

Meaning colors as fills with white text are the same in both themes: `blue-600`, `violet-600`, `purple-700`, `red-600`, `green-700`. So is the claim fill, `yellow-400` with `gray-950` text.

| Panel | Dark | Light |
|---|---|---|
| Base error box | `red-950`, `red-700` border, `red-200` | `red-50`, `red-600` border, `red-800` |
| Ready ✓ waiting | `green-700` at 12%, `green-700` border, `green-300` text | `green-50`, `green-700` border, `green-800` text |

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Red (field errors, ✗, Wrong) | `red-400` (`red-300` label, `red-200` value in the Not a Set row) | `red-700` (label), `red-800` (value) | 6.19:1, 7.60:1 on `red-50` |
| Links and step numbers | `blue-300`, `blue-400` | `blue-700` | 6.41:1 |

| Role | Dark | Light |
|---|---|---|
| Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
| Segmented control, selected (landing mode toggle Standard, settings menu) | `gray-700` + white | `gray-800` + white (14.68:1) |
| Segmented control, unselected text | `gray-400` | `gray-600` |
| Segmented track | `gray-950` on a panel, `gray-900` on the page | `gray-100` on a panel, white on the page |
| Join swatch, selected | 3px `gray-950` gap, 3px white ring | 3px `gray-50` gap, 3px `gray-900` ring |
| Join swatch, taken | preset 30% over `gray-950`, initial `gray-300` | preset 30% over `gray-50` (`#E74C3C` gives `#F4C6C2`), initial `gray-700`, 6.7:1 or more on every preset |
| Shadows | cards `rgba(0, 0, 0, 0.55)`; banner and menu `rgba(0, 0, 0, 0.6)` | cards `rgba(3, 7, 18, 0.16)`; banner 0.12; menu 0.18 |

### Shared rules

- A light screen changes colors only, plus the card wrapper's edge: every element, size and position is the dark screen's. Values in Shared: Themes (v6)
- Light muted text (`gray-500`) sits only on the page or on white in light, never on `gray-100`. Dark muted: Shared: Rules added in v7
- The segmented control's selected segment is `gray-800` in light, so it reads on both the white and the `gray-100` track
- Dark muted text and dark placeholders are `muted` `#7C8390`, never `gray-500`. Dark muted sits only on `gray-950`, `gray-900` (the placeholders in their fields) or the No Set band, never on `gray-800` (3.85:1)
- The two form fields' border at rest is `gray-500` in both themes. Their error border is unchanged (`red-500` dark, `red-600` light)
- Page boards carry the byline footer under a viewport-tall `main`: landing and join page at 375×727 (667 + 60) and 1280×860 (800 + 60)
- Taken color swatch: the preset blended 30% over the page (`gray-950`, light `gray-50`) with the initial in `gray-300` (light `gray-700`), not opacity, which would fade the initial too
- The link is a plain text link in the existing link role, never a quieter gray (a gray link under a filled button reads as a label) and never filled or bordered, so Play again stays the one primary action (v15)
- The link's hover look applies only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen), the rule of v10 extended to it; its keyboard focus look is on every screen (v15)

Shared: Rules added in v16:

- Every form page takes the one shell (Components > Form page shell): the same nav row, box, heading, sub-line and spacing on all four. Its settings button lives in the box's nav row, not at the window's corner as on the landing and the join page
- Content is top-aligned under the nav row, never centred in `main`, so the heading and sub-line keep their place when an error appears: an error pushes only what is under its field. One error shows at a time, under its field
- All four form pages fit the first screen at 375×667 and 1280×800, so the footer sits at the bottom edge with no scroll; the stats page with a long email may grow, and the footer follows (SPEC §8 Byline footer, Where)
- The form page buttons have no submitting look: each form is a plain page submit
- The account line stays quieter than every action above it: 14 to 15px text against the 52 to 60px buttons, never a fill or a border. On the landing and the join page a long email (up to 254 characters) stays on one line and ends in an ellipsis, the full email in the element's `title`; on the login steps, the login link page and stats it wraps anywhere (`overflow-wrap: anywhere`) and is never cut
- The v15 link rule extended: a text action that is a button (Log out) takes the link role's look, never a gray, so no text control reads as a label (Components > Log out button)
- Landing desktop: the account line hangs under the actions card outside the grid's centring, so the card and the brand column do not move. Landing phone and join page: the line adds height, and where the content then passes the window the page grows and the footer follows (Screens > Landing, Join page)

### SPEC §10 color meanings (quoted in the design system)

Each color means one thing everywhere:

| Color | Meaning |
|---|---|
| blue-600 | SET! and primary actions |
| violet-600 | quick game |
| yellow-400 | a claim in progress (scoreboard entries, the claimer's own claim bar on their player screen). The call's announcement to everyone else, the big screen's Claiming panel and the other players' status panel and SET! ring, shows in the caller's player color instead (below) |
| purple | No Set. It used to be red; red now only means wrong or locked |
| red | wrong claim, timeout, lockout |
| green | ready, correct, start, play again (`green-700` for white text; `green-600` is only about 3.3:1) |

Player colors are the 8 presets in `Player::PRESET_COLORS`, deliberately apart from both card palettes (Palette above). They show as dots, the player screen's top border strip, podium bars, [...]

**Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size [...] **A form field's border at rest** at least 3:1 against the field's fill and against the surface around it.

The **Delete account** button is the first destructive action in Onset. Red means wrong claim, timeout or lockout, and `blue-600` means primary actions. Whatever you choose for it (a red fill, an outlined button, the primary blue), say why under "New or changed rules", and if it adds a meaning to a color, put that under "Open questions" too. The "quieter **Delete account** link" on stats must still follow the v15/v16 link rule above (never a gray): make it quieter by size or place, not by a gray.

### Components

- Form page shell (v16, ticket 128): the page of `/login`, `/login/code`, `/login/link/:token` and `/stats`, the form class of SPEC §8 Views & UX, Width. The gutter wrapper (`px-5 sm:px-8 lg:px-10`) around a centred 448px box (`mx-auto max-w-md`; 335px at 375 wide). `main` is the viewport-tall column, the byline footer after it
  - Nav row, the first thing in the box, 44px tall: the "Onset" wordmark on the left as a link (display face, 28px, weight 800, -0.04em, primary text, no underline, a 44px tall target; where it leads is ticket 128's Design proposes, as How to play's nav row has the wordmark) and the settings button on the right (Components > Settings button, the 44×44 page size), so it sits at the box's top-right corner (Screens > Settings button placement)
  - Content top-aligned: 40px under the nav row on phones, 96px from 1024px (Shared: Rules added in v16)
  - Page heading: display face, 36px, weight 800, -0.02em, line-height 1.1, primary text, the same at every width
  - Sub-line: 16px, line-height 1.5, body text (`gray-300` 13.66:1 dark, `gray-700` 9.86:1 light), 12px under the heading. An email inside it is weight 600 in primary text and wraps anywhere (`overflow-wrap: anywhere`)
  - Form 32px under the sub-line. The field group (label, 8px, field, then the error line when there is one) has 24px to the button
  - Primary button (Send code, Log in, Continue as NAME on the join page): the join page's Join, the full width of its box or column. 56px, radius 16, `blue-600`, white display text 22px weight 700 (5.17:1); keyboard focus shows the focus outline. No submitting look
  - Text link block under a button (Use a different email): the player screen's Back to the main screen block (v15): the full width, 44px tall, text centred, no gap above, 16px weight 600 in the link role (`blue-300` 11.17:1 on `gray-950`, `blue-700` 6.41:1 on `gray-50`), 1px underline at a 4px offset, focus outline radius 8
  - Inline text link (Get a new code): the same type, color and focus, left-aligned and as wide as its text, 44px tall, 8px under the base error box
- Email field (v16, ticket 128): label "Email" (the words are ticket 128's Design proposes), 14px, weight 600, body text (13.66:1 dark, 9.86:1 light). One `type="email"` input, `autocomplete="email"`, 56px tall, radius 12, 16px side padding, 18px sans text, no placeholder
  - Fill and text: the input fill, `gray-900` on the phone and `gray-950` from 1024px in dark, white in light; text in primary (16.98:1 on `gray-900`, 19.27:1 on `gray-950`, 17.74:1 on white)
  - At rest: 2px `gray-500` in both themes, the field border at rest (dark 3.67:1 against the `gray-900` fill and 4.16:1 against the `gray-950` page and desktop fill; light 4.84:1 on the white fill, 4.63:1 on the `gray-50` page)
  - Focused: the border stays and the focus outline is added, 2px `blue-500` at a 2px offset (5.48:1 on `gray-950`, 3.52:1 on `gray-50`)
  - Error: the border turns `red-500` dark (5.35:1 on `gray-950`, 4.71:1 on `gray-900`) or `red-600` light (4.62:1). The message 8px under the field, 14px, weight 500, line-height 20px, `red-400` dark (7.28:1 on `gray-950`) or `red-700` light (about 6.2:1 on `gray-50`). The field takes `aria-invalid` and `aria-describedby` to the message. One error at a time: "Enter your email.", "That doesn't look like an email." or the wait ("Try again in 8 minutes", the email kept)
- Log out button (v16, ticket 128): a `<button>` in a form posting to `/logout`, drawn exactly as a link in the link role: weight 600, 1px underline at a 4px offset, no fill, no border, focus outline radius 8 (Shared: Rules added in v16)
  - In the landing's account line: 15px, inline, 44px tall
  - At the foot of stats: 16px, a full-width 44px block, 32px under the stats
- Account line (v16, ticket 128): under the landing's actions card and under Join on the join page (SPEC, Accounts, Where an account shows). Never a fill or a border (Shared: Rules added in v16)
  - Guest: one link in the link role, 15px, weight 600, 1px underline at a 4px offset, 44px tall, centred: "Log in to keep your stats" (landing), "Log in to count this game in your stats" (join page)
- Stats block (v16, ticket 128): a `<dl>`, a 2×2 grid at every width with 12px gaps; tiles 161px at 335 and 218px at 448. Order: Games played, Sets found, Win rate, Fastest claim
  - Each tile the panel role (`gray-900` with a `gray-800` border dark, white with a `gray-200` border light), radius 16, padding 16px 18px 18px
  - Label (`<dt>`) on top: 14px, weight 500, secondary text (6.99:1 on `gray-900`, 7.56:1 on white)
  - Number (`<dd>`) 8px under it: display face, 40px, weight 700, primary text (16.98:1 dark, 17.74:1 light), tabular figures. In "2.4 s" the "s" is 22px, the same weight, 4px after the number
  - Fastest claim with finished games but no correct Set: words in place of the number ("None yet" as drawn; the words are ticket 128's Design proposes), in body type (20px, weight 600, body text: about 12:1 on `gray-900`, 10.31:1 on white) in place of the number, so it never reads as a time
  - Empty state: one panel of the same role in place of the grid, radius 16, padding 24, 16px body text, line-height 1.5: "No finished games yet. Your stats start with your next game."
- `layouts/_byline_footer` (v3): "by joaotorr.es" after `main` on the landing, How to play, the join page and the form pages (v16), never on the big screen or player screen. `gray-400` 14px weight 500 with a 1px red underline; on hover or keyboard focus the dot hops and the domain fades into the logo colours (`--wm-*`), held until the next page load. Styles in `app/assets/tailwind/application.css` (`.byline`, `.wm-*`), fixed across joaotorr.es apps
- Settings button (v6): an icon button, `aria-label="Settings"`, `aria-expanded` true while the menu is open, the Lucide gear icon (stroke 2). Closed: transparent, icon in secondary text. Open: the raised fill, icon in primary text. [...] Pages (landing, join page, How to play, the form pages since v16) and the big screen: 44×44, radius 12, 1px subtle border, 20px icon. Big screen: 56×56, radius 16, 26px icon
- Settings menu (v6): a popover, 304×278, radius 16, panel fill, strong border, menu shadow, 16px padding, 14px gaps, `role="dialog"`, `aria-label="Settings"`. No overlay and no dimming. With its button in the `layouts/_settings` partial, which each page's own view renders, outside every broadcast target. Top to bottom:
  - "Settings" (17px/700) with a close button on the right (36×36, × icon, `aria-label="Close settings"`)
  - Fieldset "Theme": legend 12px/600 uppercase, 0.08em tracking, secondary text. A segmented control like the landing mode toggle (track, strong border, radius 14, 4px padding and gap) of three 56px segments, each an 18px icon over a 12px/600 label: Match device (a half-filled circle), Light (a sun), Dark (a moon)
  - Fieldset "Card colors": the same control with two segments, Classic and Color-blind, each a 54×16 chip on the card face (`#FAFAFA`) over a 13px/600 label. Classic shows three 9px dots in the Classic red, green and purple; Color-blind shows the three color marks in blue, orange and magenta
  - Each option is a radio. The current choice is the selected segment (dark `gray-700`, light `gray-800`, white text), its radio checked. Keyboard focus: a 2px `blue-500` outline, offset 2px, on the focused segment (board `s-play-p-picked-light`)
  - Placement: it opens away from its button, right-aligned to it, 8px from it, 12px on the big screen (`mb-3`, 108px from the bottom over the 96px-high corner button, as Screens > Settings button placement gives): below a top-right button (landing, join page, How to play), above a footer or corner button (Screens below). It covers SET! and part of the board while open on the player screen

### Screens

- Settings button placement, How to play: in the nav row, after the "Onset" wordmark, 12px gap
- Settings button placement, Form pages (v16): in the box's nav row, at its right end, so it sits at the box's top-right corner: 16px from the top and 20px from the right edge on the phone, 28px from the top from 1024px. The phone has no separate place for it
- Settings button placement, player screen portrait: the menu opens 8px from the right and 46px from the bottom; big screen: 56×56, bottom-right, 40px in from both edges, under the rail; the menu opens 40px from the right and 108px from the bottom
- Landing, Phone, top to bottom: wordmark and tagline, the join form, a divider, the mode toggle and Start a game, then the fanned cards and caption at the bottom
- Landing, Room not found: "Room not found" in `red-400` under the code field, the field empty with a `red-500` border
- Landing, Account line (v16, ticket 128; Components > Account line). Desktop: 448px wide and centred, hanging 16px under the actions card, absolutely positioned under it outside the grid's centring, so the card and the brand column do not move; logged in it ends about 724px down the 800px `main`. Phone: its own row in the column, right after Start a game's sub-line and before the fanned cards and caption, with the column's 20px gap. Guest: +64px, the content 724px of 667px, 57px over: the page is 784px tall and the footer follows the content, so the fanned cards cross the first screen's edge and the byline is below it. [...] Boards `acct-landing-d-dark` (1280×860, dark, logged in, both checkboxes unchecked) and `acct-landing-p-light` (375×784, light, guest, the whole page)
- Join page, Color grid 4×2, 56px swatches. Selected: a white ring offset by `gray-950`, with a white ✓. Taken: the preset blended 30% over `gray-950`, the taker's initial in `gray-300` in display type
- Join page, Light (v6): selected swatch a `gray-900` ring offset by `gray-50`; taken swatches blended over `gray-50` with the initial in `gray-700` (Shared: Themes (v6))
- Stats (ticket 128): `/stats`: "Your stats" as the heading, the email 8px under it (16px, weight 500, body text, wrapping anywhere and never truncated: this is the page where the user reads it in full), the stats block 32px under the email (Components > Stats block), **Log out** 32px under the block (Components > Log out button). No finished game: the empty panel in place of the grid. A long email pushes the grid and Log out down by its extra lines (derived). Boards `acct-stats-p-dark` (375×727, dark, 23 games, 87 sets, 35%, 2.4 s) and `acct-stats-empty-d-light` (1280×860, light, no finished game)
- How to play (tickets 39, 40, 41): First drawn in v6, as the code renders it, in the 944px content box with prose at 65ch that ticket 39 built (SPEC §8 Views & UX, Width): phone and desktop, light and dark (`l-htp-p`, `s-htp-p-dark`, `HowToPlayTh`, `d-htp-d`). Top to bottom: the nav row ("← Back", the "Onset" wordmark, the settings button), the header, [...] the byline footer

No changelog entries after v16, the version last handed off: the boards are current with this file.

## Boundaries

- Change no existing board but `SettingsMenu`, which this brief names. Add the five new `me-*` boards. Leave `acct-stats-p-dark` and `acct-stats-empty-d-light` as drawn: they show the 448px stats page as built, and the new stats boards replace them for this design. Where a board and docs/design-system.md differ, the file wins; for a built screen, the code is the truth (How to play's nav row as described above).
- Draw no join page board, no login step board and no player screen or big screen board but through the `SettingsMenu` component.
- Behaviour comes from the spec facts above. A choice that changes what a user would notice working differently (not only how it looks) goes under "Decisions the spec does not cover", never into a board as settled.
- Use only tokens the design system has. A new value goes under "New tokens" with its ratio on each ground it sits on.

## The return

At the end of the work, write the return in exactly this format:

```
Design return for tickets 129, 143, 144, 145.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

Write `None` under a heading with nothing in it. Begin the return with the `Design return` line: no command such as `/request` or `/design-entry` before it, since a pasted command does not run.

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
