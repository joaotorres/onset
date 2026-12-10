Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v19, 2026-12-10.

# Design brief: tickets 193 and 194

## Context

Onset is a real-time multiplayer game of Set. Each player plays on their own phone or computer (the **player screen**), and a TV or laptop can optionally show the room (the **big screen**). A room starts from the landing's **Start a game**, then players join from the room's **join page** (name and color), wait on the **Waiting** screen and start by a ready vote. Players can be guests or logged in to an optional account, which keeps a name, up to 3 preferred colors and stats.

Two tickets in this round:

- **193**: a logged-in player whose account has a name and at least one preferred color no longer sees the join form: opening a room's join page joins them straight in and opens their player screen. To change that name and those colors, the settings menu gains a **Name and colors** link for a logged-in browser.
- **194**: the landing's Start a game form can start the room with one bot already in it (No bot, Easy, Medium or Hard), and every bot in a waiting room gains a **level control** for the host, beside its remove control, to change its level in place.

Who uses these screens: anyone on the landing (phone or desktop); a logged-in player on any page with the settings menu; the **host** (the browser that created the room) on the big screen's Waiting state and on their own player screen's Waiting state.

Glossary terms these screens show:

- **Host**: the browser that created the room (it holds the room's `host_game` cookie). Only the host's big screen actions and the host's own player screen carry the bot controls.
- **Bot**: a player Onset plays itself. User-facing text says "bot". One can also come with the room, chosen on the landing.
- **Bot mark**: the small bot glyph after a bot's name everywhere a player's name shows.
- **Add-bot control**: the host's three buttons, Easy, Medium and Hard, that each add one bot while the room is waiting.
- **Remove control**: the host's icon button on each bot that removes it while the room is waiting.
- **Level control** (new): "The host's button on each bot showing its level, each tap moving it to the next (Easy, Medium, Hard, then Easy again) in a waiting room, the bot keeping its color and taking a name of its new level, on its pill on the big screen and on its row in the host's own player screen's roster. Never on a person, and gone once play starts."
- **Preferred colors**: up to 3 of the 8 player colors an account keeps, in order; "with a name and at least one of them saved, opening a join page joins with that color straight away".
- **Settings menu**: the menu behind the gear button on every page, holding Theme and Card colors. "For a logged-in browser it also links to the account's name and colors page, on the pages that carry the account links; that link stores nothing itself."
- **Account links**: the text links at the top of a page beside the settings button: **Log in** for a guest, **Your stats** and **Log out** logged in.

## What to design

Six boards in all. Each board is one screen in one state at one width. Callouts beside a frame (control states, the other theme, a row at another width) are welcome and do not count as boards. Name new boards with the prefixes below.

### Ticket 193

1. **`auto-menu-p-dark`: the settings menu, logged in, with the Name and colors link.** 375×727, dark, on the landing (phone), logged in (Your stats and Log out at the top), the menu open under the settings button. In a callout: the link at rest and with keyboard focus in both themes, and the menu as it opens on the join page (16px from the top) in light. The menu holds Theme, Card colors, then **Name and colors** under the two options. It is a link, not an option: it navigates to the name and colors page. Say in the return how tall the menu becomes and whether it still opens fully below its button at 375×667.

No board for these 193 changes. They reuse looks that already exist, and the code is the truth for them. Describe each in the return only if you see a problem:

- **The refused straight-in join.** The join page shows prefilled (`top-join-p-dark`, `acct-join-p-dark`) with an existing error: the name error under Your name, "This room is full", the base error box, or the rate limit's wait. With none of the preferred colors free, it shows no error and selects the first free color.
- **The creator after Start a game.** A creator who joins straight in never sees the join page, so never its "Use this screen as the big screen instead" link. Their Waiting screen's existing "Show on a big screen →" stays as drawn.
- **The name and colors page's sub-line.** The text changes from "They fill in the join page, so joining a room takes one tap." to "With a name and a color, opening a room's link joins you straight in." (`me-name-p-dark`, `top-name-p-light`). Say under "New or changed rules" whether it still takes two lines at 335px. If it takes three, say what the page's 684px fit becomes.
- **The straight-in join itself.** It goes from the link straight to the existing player screen Waiting state. There is no interstitial.

### Ticket 194

2. **`lvl-landing-d-light`: the landing, desktop.** 1280×860, light, guest, with the **A bot** choice set to Easy, the other options at their defaults. Draw it from `top-landing-d-dark` and `deck-landing-d-light`. In a callout: the bot choice at No bot, Medium and Hard, and its keyboard focus, in both themes.
3. **`lvl-landing-p-dark`: the landing, phone.** 375×727, dark, logged in, at the default (No bot), both checkboxes unchecked. Draw it from `top-landing-p-light` and `deck-landing-p-dark`. The phone content is 660px of 667px today with both checkboxes, so the new row passes the first screen. Decide where the choice sits, and say what the phone page's height and fit become. SPEC lets the page grow, with the footer following, when the content is taller than the window.
4. **`lvl-big-720-dark`: the big screen, Waiting, host.** 1280×720, dark: the tightest window. 8 players with long names, 3 of them bots ("Easy bot", "Medium bot 2", "Hard bot"), add-bot control disabled ("Room full"). Each bot pill reads dot, name, bot mark, ✓, then the level control and the remove control. Draw it from `bot-big-long720-dark`. In a callout: the level control at rest, hovered and focused in both themes, and a bot pill at 1920×1080 (30px names, the 44×44 remove control size).
5. **`lvl-wait-p8-dark`: the host's player screen, Waiting, portrait.** 375×667, dark, 8 players with 3 bots, add-bot control disabled with "Room full", one level control focused. No page scroll. Draw it from `bot-remove-p8-dark`. The roster column is 164px, and a bot's row already ends name, bot mark, ✓ and remove control.
6. **`lvl-wait-l7-light`: the host's player screen, Waiting, landscape.** 667×375, light, 7 players with 2 bots, add-bot control enabled. No page scroll. Draw it from `bot-remove-l7-light`. In a callout: the computer roster row (1024×640, 36px rows, from `bot-remove-c7-dark`) with the level control at rest, hovered and focused.

Every state of the level control is to be shown in the callouts:

- **Rest**: showing Easy, Medium or Hard.
- **Hover**: only on hover devices.
- **Keyboard focus.**

It has no pending, pressed, disabled or error look: see the spec facts. A bot's name already carries its level ("Easy bot"). Say in the return how the control's level word and the name read side by side.

No Favicon board: the design system has no `## Favicon` section marked not designed.

## Spec facts, per screen

### Settings menu (193)

From **8. Settings menu**:

> One menu for the choices a player makes about how Onset looks on their browser, and, logged in, the way to the account's name and colors, on every page the app renders: the landing, How to play, the join page, the form pages and the stats page (Accounts), the big screen and the player screen. It holds two options, each with the current choice marked:
>
> - **Theme** (§10, Themes): **Match device**, **Light** and **Dark**, Match device until the player picks
> - **Card colors** (§10, Palette): **Classic** and **Color-blind**, Classic until the player picks

> - **Name and colors**: for a logged-in browser, under the two options, a **Name and colors** link to the name and colors page (`/account/edit?return_to=`, Accounts, Name and colors), whose return address is the page it was pressed on, its own GET address as the **Log in** link takes it (Accounts, Where an account shows). It is a link, not an option: nothing about it is stored per browser, and it sends no event. On the landing, How to play, the join page, the stats page and the delete account page; not on the big screen or the player screen, which show nothing of accounts, nor on the name and colors page itself, nor for a guest. A change applies from the next join: a Player already in a room keeps its name and color. Asked for by the owner, 2026-12-10 (ticket 193)

> - **Closing it**: Escape, a tap outside it or its close button. A tap outside only closes the menu and never reaches what it lands on, so it cannot press SET!, pick a card or follow a link: a stray SET! costs a point. Escape and the close button return focus to the settings button; a tap outside leaves focus where it was. Leaving the page closes it too, so Back or Forward to that page shows it closed

From **Accounts, Where an account shows**:

> - **Settings menu**: logged in, a **Name and colors** link (§8 Settings menu), on the pages that carry the account links, the name and colors page excepted.

### Joining straight in (193; no board)

From **Accounts, Joining straight in**:

> - **Who**: a logged-in User with `last_player_name` set and at least one preferred color (`preferred_colors` not empty), with no Player in the room. A User with a name alone, or colors alone, gets the prefilled form as before. A User who already has a Player in the room gets **Continue as NAME** as before (Claim profile above), one tap, never taken on opening
> - **The creator**: the browser that created the room joins straight in too, so it never sees the join page's **Use this screen as the big screen instead** link (§8 Join page); the waiting screen's **Show on a big screen →** stays. Decided by the owner, 2026-12-10
> - **When the join is refused**, the join page shows, prefilled as Where an account shows says, with the error a refused **Join** gives: the name error under **Your name** for a name already in the room, "This room is full" with Join disabled, "This game has already started." in the red base error box, and the rate limit's wait. With none of the preferred colors free in a room that has free colors, the page shows with no error and the first free color in preset order selected, so the player picks one: their preferred colors are the ones they asked for
> - **A name or color for one room**: there is none any more for such a User. They change the account's name and colors first (Name and colors above, from the settings menu's **Name and colors** link, §8 Settings menu), which applies from the next join

From **Accounts, Name and colors**, The page:

> "Your name and colors", then "With a name and a color, opening a room's link joins you straight in."

From **Shared: 5. Routes**, Rate limits: joining is 20 a minute and includes the straight-in GET ("Too many join attempts. Try again in a minute.").

### Landing (194)

From **8. Landing (`/`)**:

> - **A bot**: a choice of **No bot** (selected by default), **Easy**, **Medium** or **Hard**, in the same form (no JS): it submits `bot_level`, nothing for No bot. Start a game then creates the room with one bot at that level already in it (AI opponent, Adding a bot from the landing), so a player alone starts a game against it with one tap on Start a game and one on I'm ready. One bot at most here; more are added on the waiting screen as before. Its look, and where it sits among the toggle and the two checkboxes on phones and desktops, come from the design pass.
> - **A logged-in player's last choices**: for a logged-in browser whose User has started a room before, the toggle, the two checkboxes and the bot choice come set as that User last started one, in place of the defaults above (Accounts, Last game options). A guest, and a User who has never started a room, get the defaults.

> On phones the join form comes first, since joining is what phones come here for.

The form's other rows, from the same section: a two-option toggle, **Standard** (default) and **First to 5**, above **Start a game** with the sub-line "Play from this screen, then invite the others". **Hide scores until the end** and **Show the deck as levels** are two checkboxes in the same form. Everything is no JS.

From **8. Byline footer**, Where:

> It fits inside the first screen: the page is a viewport-tall column in which `main` grows and the footer comes last, so when the content fits the screen the footer sits at the bottom edge and the page does not scroll, and when the content is taller the footer follows it. The footer never overlaps content.

From **AI opponent, Adding a bot from the landing**:

> - **How**: `POST /games` with `bot_level` `easy`, `medium` or `hard` (§5) adds one bot at that level in the request that creates the room, after the room and before the creator joins, as an add-bot tap would add it: the same name ("Easy bot"), ready at once, shown on every screen with its bot mark. The browser is the host from that same request, so the bot is the host's like any other: its level control and remove control show on the big screen and the host's player screen (Changing a bot's level, Removing a bot below). Any other `bot_level`, or none, adds no bot, as an unknown `mode` is Standard. A room has 8 free colors when it is created, so the add is never refused for a full room
> - **Its color**: the first free color in preset order that is not one of the creating User's preferred colors (Accounts, Name and colors), so a logged-in creator who joins straight in (Accounts, Joining straight in) still gets their first preferred color; for a guest, or a User with none, the first preset color. The creator's join page then shows the bot's color taken, as any taken color, and selects the first free one

Room creation's rate limit is 10 a minute: "Too many new games. Try again in a minute." It already exists on the landing and is unchanged.

### Level control, big screen and host's player screen (194)

From **AI opponent, Changing a bot's level**:

> - **Who and where**: the host, as for adding one (`host_game` cookie), with the level control on each bot beside its remove control: its pill on the big screen's waiting state and its row in the waiting roster of the host's own player screen (§8). On every bot, whether it was added from the landing or by the add-bot control. `PATCH /games/:code/bots/:id` (§5) checks the cookie, as Start game does
> - **The control**: one button showing the bot's level, Easy, Medium or Hard; one tap moves it to the next, Easy to Medium to Hard and back to Easy, so there is no level picker to open or close, as the add-bot control has none. The tap sends the level it moves to, never "the next one", so a second tap from a page the broadcast has not yet redrawn sends the same level and changes nothing. The control does not change while the request is on its way: the broadcast shows the new level (§7). Its look comes from the design pass
> - **Accessible name**: "Change Easy bot to Medium", the bot's name and the level a tap gives, so it follows the bot's name and level as they change
> - **When**: only while the room is waiting, as adding and removing; once play starts the control goes. [...] A person never has the control and the server ignores any other id
> - **What changes**: the bot's level (`bot_level`, §4) and its name, which takes the lowest free name of the new level (Adding a bot above), so "Easy bot" becomes "Hard bot", or "Hard bot 2" when a "Hard bot" is in the room. Its color stays, it stays ready, and its place in the join order stays, so it keeps its place in every list. Every screen shows it by broadcast (§7), as a join shows [...]. A change the server ignores redraws nothing
> - **Keyboard focus**: each level control carries a stable `id` named for its bot's id, never its name or level (§7, Hooks), and stays on screen after the redraw, so a keyboard user's focus stays on it and repeated presses of Enter step through the levels

From **Shared: 5. Routes**, Rate limits:

> - **The host's bot controls** (ticket 62): adding, changing the level of and removing a bot in the waiting room (`POST /bots`, `PATCH /bots/:id`, `DELETE /bots/:id`), one count across the three, 30 a minute [...]. A refused add adds no bot, a refused level change leaves the bot's level and a refused removal leaves the bot in the room.

From **Shared: 7**, Actions answer 204: every such action answers `204 No Content`, and the broadcast updates every screen. "While its request is on its way a submitting button is marked `aria-disabled`, its clicks cancelled, not `disabled` (Turbo's `config.forms.submitter`), since a disabled button loses the focus before its own redraw arrives."

From **8. Big screen (`/games/:code`)**, Waiting:

> Player pills with a ✓ once ready, bots included with their bot mark (AI opponent). [...] The **add-bot control** (AI opponent) sits in the waiting state, and each bot's pill carries a **level control** (AI opponent, Changing a bot's level) and a **remove control** (AI opponent, Removing a bot), all shown on every big screen and accepted from the host only, as Start game is.

From **8. Big screen**, Fit (the parts these pills meet):

> **Fit**: with up to 8 players, their names up to the 20 characters a name may have (§4), the play area keeps everything inside its own box, under the top padding and above the announcement band, waiting and ended alike, on every window from 1280×720 up [...]. Each pill's width is capped, at half the row under 1080px tall and a third of it from 1080px, so 8 pills take at most four rows, three from 1080px. With 7 or 8 players the pills step down by the window's height whatever the names' length: under 820px tall every pill takes the small size (20px text, 14px dots), and from 820px to 1009px the 44px pill with 24px text. [...] Each pill shows its whole name where that layout fits it; a name that still does not fit truncates with an ellipsis, as the rail's rows do, while the dot, the ✓, the bot mark, the level control and the remove control always show in full. The fit comes first: on a window 1080px tall or more but narrower than about 1770px, a third of the row truncates a bot's name too.

From **8. Player screen**, 1. Waiting:

> On the host's own player screen (the player who joined from the host browser, §4 `host_player_id`) the waiting screen also carries the **add-bot control** (AI opponent), and each bot in the roster a **level control** (AI opponent, Changing a bot's level) and a **remove control** (AI opponent, Removing a bot). Other player screens show the bots, not the controls.

> With 8 players and the invite, and on the host's screen the add-bot control, the level controls and the remove controls, there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640. The exact layout comes from the design pass.

## Design rules, quoted verbatim from docs/design-system.md v19

### Tokens these screens use (Shared: Themes (v6))

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Page | `gray-950` | `gray-50` `#F9FAFB` | ground |
| Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |
| Raised, bordered (Join, Copy link, Show QR) | `gray-800`, border `gray-700` | `gray-100`, border `gray-300` | `gray-900` text 16.12:1 |
| Raised, borderless (SET! while unavailable, Join with a room code) | `gray-800` | `gray-200` | `gray-800` text 11.85:1 |
| Border, strong (toggle tracks, settings menu, QR sheet) | `gray-700` | `gray-300` | decorative |
| Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` | `gray-200` | decorative |

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Primary | `gray-50` (white on the big screen) | `gray-900` | 16.98:1, 17.74:1 on white |
| Body (`gray-300`: tagline, sub-lines, captions, "is calling SET!") | `gray-300` | `gray-700` | 9.86:1, 10.31:1 on white |
| Secondary (`gray-400`: labels, deck line, "you", byline) | `gray-400` | `gray-600` | 7.23:1, 7.56:1 on white |

| Role | Dark | Light | Light ratio |
|---|---|---|---|
| Links and step numbers | `blue-300`, `blue-400` | `blue-700` | 6.41:1 |

| Role | Dark | Light |
|---|---|---|
| Disabled gray button (Start game with 1 player, Join when full) | `gray-800` + `gray-500` (not `muted`: disabled labels are exempt, v7) | `gray-200` + `gray-600` (6.10:1) |
| Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
| Segmented control, selected (landing mode toggle Standard, settings menu) | `gray-700` + white | `gray-800` + white (14.68:1) |
| Segmented control, unselected text | `gray-400` | `gray-600` |
| Segmented track | `gray-950` on a panel, `gray-900` on the page | `gray-100` on a panel, white on the page |
| Shadows | cards `rgba(0, 0, 0, 0.55)`; menu `rgba(0, 0, 0, 0.6)` (the banner's went with it in v19) | cards `rgba(3, 7, 18, 0.16)`, none on a card wearing a claim border (v19); menu 0.18 |

### Usage rules

Shared: Rules added in v8:

- A bot shows the bot mark (Components > Bot mark) right after its name everywhere a player's name shows: big screen pills, rail scoreboard rows, the announcement band, the ended headline and the podium; player screen roster, play scoreboard chips and rows, the status panel (the Set found panel since v19, which replaces the found-set banner), the winner line and the standings. It comes after "you" where both show, and before the ✓, the Locked tag and the score, so it never moves those
- The add-bot control (Components > Add-bot control) sits on the big screen's waiting rail and under the host's own waiting roster, nowhere else. It exists only while waiting, so it never moves SET!, the pill slot or the board
- Room for ticket 48's remove control: on a bot's big screen pill, after the ✓ (pills are content-sized and wrap); on a roster row, after the ✓ at the row's right end, where it truncates the name further rather than moving anything. Drawn in v10 (Components > Remove control)

Shared: Rules added in v10:

- The remove control (Components > Remove control) sits on a bot's big screen pill and on a bot's row in the host's own waiting roster, last after the ✓, nowhere else, never on a person. It exists only while waiting, so it never moves SET!, the pill slot or the board. It is never red or green, in any state: red means wrong or locked, green means ready
- On a pill or a roster row the name is the only part that gives: it truncates with an ellipsis (`min-width: 0`, one line) while the dot, the bot mark, the ✓ and the remove control are `flex: none` and always show in full
- The remove control's hover look applies only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen), so a tap on a phone leaves no stuck hover look

Shared: Rules added in v14:

- The landing's checkbox pair: Hide scores first, Deck levels directly under it, both between the mode toggle and Start a game on both layouts; phone order: the join form, the divider, the toggle, both checkboxes, Start a game

Shared: Rules added in v15:

- The link is a plain text link in the existing link role, never a quieter gray (a gray link under a filled button reads as a label) and never filled or bordered, so Play again stays the one primary action

Shared: Rules added in v17:

- The settings menu's segmented controls size their segments to their labels: each segment is its label plus 12px a side, and the rest of the track is shared equally (Components > Settings menu). The menu stays 304px and narrows below its `max-w-[calc(100vw-2rem)]` cap on viewports under 336px

Shared: Rules added in v18:

- They sit beside the settings button, never in its place: the button keeps its size, look and place on every screen, and the links come 12px before it, 12px apart
- Text actions in the link role: 14px, weight 600, never a gray, never filled or bordered (the v15 and v16 link rule holds). 14px, not the 15px and 16px Log out had, because the rows are tight and ← Back is 14px too
- The settings menu's 304px popover opens over the links on a phone, as it opens over any content, and is unchanged

### Components

Landing mode toggle:

- Landing mode toggle (v2): two radios styled as a segmented control inside the Start a game form, on a `gray-950` (desktop) or `gray-900` (phone) track with a `gray-700` border. Selected Standard `gray-700`, selected First to 5 `violet-600`, unselected `gray-400` text on transparent. Light (v6): the segmented control rows of Shared: Themes (v6); First to 5 stays `violet-600`

Hide scores checkbox:

- Hide scores checkbox (v13, ticket 109): "Hide scores until the end", a native checkbox in the Start a game form between the mode toggle and Start a game, unchecked by default, submitting `hide_scores` (SPEC §8 Landing). A 44px row, the whole row the target; 24px box, radius 6, 2px edge; 12px from the box to the 16px label (weight 500, primary text: 16.98:1 dark, 17.74:1 light); 4px inset on both sides, so the box lines up under the toggle's rounded edge. 14px gaps around it on desktop, 10px on the phone, as the form's. Looks, in both themes:
  - Unchecked: edge `gray-500` on the input fill (dark `gray-950`, light white). Dark 3.67:1 on the `gray-900` card and 4.16:1 on its own fill (on the phone page: 4.16:1 on `gray-950`, 3.67:1 on its `gray-900` fill); light 4.84:1 on white and on the card (4.63:1 on the `gray-50` phone page). The field border at rest of Shared: Rules added in v7
  - Checked: `blue-600` fill and edge with a white check (16px, 3.5px stroke): the edge 3.43:1 on the dark card (3.90:1 on the dark phone page), 5.17:1 on white (4.95:1 on the light phone page); the white check on the fill 5.17:1. `blue-600`, the one accent of the form; First to 5 keeps `violet-600` for the mode only
  - Keyboard focus: the focus outline, 2px `blue-500` at 2px offset, around the box (4.83:1 on `gray-900`, 5.48:1 on `gray-950`, 3.68:1 on white, 3.52:1 on `gray-50`); checked takes the same ring
  - The second row of the same kind under it is the Deck levels checkbox (v14, below). Boards `hide-landing-d-dark` (the three looks in both themes in a callout beside the frame) and `hide-landing-p-light`

Deck levels checkbox:

- Deck levels checkbox (v14, ticket 110): "Show the deck as levels", the second row of the Start a game form, directly under the Hide scores checkbox and before Start a game, unchecked by default, submitting `deck_levels=1` (SPEC §8 Landing). The label is SPEC's own phrase: a verb phrase like "Hide scores until the end", so the pair reads as two options of one kind, and it says what the room does, not what the game is. The v13 checkbox in every respect (Components > Hide scores checkbox): 44px row, 24px box, radius 6, 2px edge, 12px to the 16px label (weight 500, primary text), unchecked `gray-500` edge, checked `blue-600` with a white check, the focus outline, the same ratios in both themes. 14px gap above it on desktop, 10px on the phone. Boards `deck-landing-d-light` (Hide scores unchecked, Deck levels checked) and `deck-landing-p-dark` (both checked)

Settings button:

- Settings button (v6): an icon button, `aria-label="Settings"`, `aria-expanded` true while the menu is open, the Lucide gear icon (stroke 2). Closed: transparent, icon in secondary text. Open: the raised fill, icon in primary text. In the `layouts/_settings` partial, which each page's own view renders, outside every broadcast target. Two sizes:
  - Pages (landing, join page, How to play, the form pages since v16, stats) and the big screen: 44×44, radius 12, 1px subtle border, 20px icon. Big screen: 56×56, radius 16, 26px icon
  - Player screen: 40×28 (40×32 in the computer Waiting and Game over footers), radius 8, no border, 16px icon (18px on computer), icon in muted text. It sits in the "Room CODE" footer row, outside `#controller_status`, at the row's right end, and adds no height
  - Where it sits on each screen: Screens below. Since v18 the account links sit beside it on every page that carries them (Components > Account links); it never moves for them

Settings menu:

- Settings menu (v6): a popover, 304×278, radius 16, panel fill, strong border, menu shadow, 16px padding, 14px gaps, `role="dialog"`, `aria-label="Settings"`. No overlay and no dimming. With its button in the `layouts/_settings` partial, which each page's own view renders, outside every broadcast target. Top to bottom:
  - "Settings" (17px/700) with a close button on the right (36×36, × icon, `aria-label="Close settings"`)
  - Fieldset "Theme": legend 12px/600 uppercase, 0.08em tracking, secondary text. A segmented control like the landing mode toggle (track, strong border, radius 14, 4px padding and gap) of three 56px-tall segments, each an 18px icon over a 12px/600 label: Match device (a half-filled circle), Light (a sun), Dark (a moon)
  - Segment widths (v17, ticket 143): each control lays its segments out as `auto` grid columns (`grid-template-columns: repeat(N, auto)`), each segment with 12px side padding and its label on one line, so every segment is at least its label plus 12px a side and the rest of the track is shared equally. At 304px: Match device about 117px (its 78px label about 19px a side), Light about 70px, Dark about 67px; Classic about 120px, Color-blind about 138px. Was three and two equal columns, which left "Match device" almost edge to edge in its 85px segment
  - Width (v17): `width: 304px; max-width: 100%`, so under the button's `max-w-[calc(100vw-2rem)]` cap it narrows on viewports under 336px (288px at 320px); the free space shrinks and is still shared, and no label is squeezed until the menu is under about 259px (a 291px viewport). At 375px the cap is 343px and the menu stays 304px. Height, icons, type, colors, radii and the track's padding and gap are unchanged
  - Fieldset "Card colors": the same control with two segments, Classic and Color-blind, each a 54×16 chip on the card face (`#FAFAFA`) over a 13px/600 label. Classic shows three 9px dots in the Classic red, green and purple; Color-blind shows the three color marks in blue, orange and magenta
  - Each option is a radio. The current choice is the selected segment (dark `gray-700`, light `gray-800`, white text), its radio checked. Keyboard focus: a 2px `blue-500` outline, offset 2px, on the focused segment (boards `s-play-p-picked-light`, `me-settings-theme`)
  - Board `SettingsMenu`, the component every menu board imports (v17: its `focus` prop takes `device`, `light` or `dark`); `me-settings-theme` (each Theme option selected and Match device focused in both themes, and the menu at 375 and 320 wide)
  - Placement: it opens away from its button, right-aligned to it, 8px from it, 12px on the big screen (`mb-3`, 108px from the bottom over the 96px-high corner button, as Screens > Settings button placement gives): below a top-right button (landing, join page, How to play), above a footer or corner button (Screens below). It covers SET! and part of the board while open on the player screen

Account links:

- Account links (v18, ticket 165; SPEC, Accounts, Where an account shows): the text actions at the top of a page, beside the settings button. Guest: **Log in**. Logged in: **Your stats** (a link) then **Log out** (Components > Log out button). On stats only **Log out**. Never on the login steps, the login link page or the game screens (Shared: Rules added in v18)
  - Look: the link role (Shared: Themes (v6), Links and step numbers: `blue-300` dark, `blue-700` light), weight 600, 14px, 1px underline at a 4px offset, no fill and no border, each 44px tall and as wide as its text. Widths are estimates from the system font at 14px, which the build measures: Log in about 46px, Your stats about 71px, Log out about 52px
  - Spacing: 12px between the links and 12px between the last link and the settings button
  - Keyboard focus: the focus outline, 2px `blue-500`, offset 2px, radius 8
  - Landing: absolutely placed in the settings button's row, `right` = the button's right + 44 + 12: phone `right: 72px`, `top: 20px`; desktop `right: 88px`, `top: 28px`
  - Join page: the same, `top: 16px`, `right: 72px`

Bot mark (sizes):

- Sizes, per place; the gap to the name is the row's own (4 to 12px):
  - Big screen waiting pills: 26px at 1920 (30px names), 22px at 1280 (24px names), 18px on the small pill (20px names, v10: Screens > Big screen, Waiting pills)
  - Player screen waiting roster: 14px portrait, 13px landscape, 16px computer

Add-bot control:

- Add-bot control (v8): a group of three equal buttons, one per level, Easy, Medium and Hard, each a 2.5-stroke "+" glyph then the level, in the Raised, bordered style of Copy link and Show QR (dark `gray-800`, `gray-700` border, `gray-50` text; light `gray-100`, `gray-300` border, `gray-900` text, 16.12:1). No picker and no open state. What a tap does, its accessible names and its disabled reason's words: SPEC, AI opponent
  - Big screen: a panel tile at the top of the rail while waiting, in the room tile's place (the room tile is hidden while waiting); gone once play starts. Panel, radius 24, padding 20, the light inset edge. "ADD A BOT" label 18px uppercase, 0.1em tracking, secondary text, as "ROOM" and "PLAYERS". Then the three buttons, 56px tall, radius 14, gap 10, 22px semibold, 18px "+". Tile 136px tall, 16px shorter than the room tile, so the rail is no taller while waiting than in play
  - Player screen, host only, while waiting: one row right under the roster, before the invite. The label "Add a bot" in a fixed column on the left, then the three buttons. Portrait: 44px tall, label column 72px, 14px semibold label, 15px buttons, 14px "+", radius 12, gap 8. Landscape: 40px tall, label column 64px, 13px label, 14px buttons, 13px "+", in the roster column. Computer: 48px tall, label column 88px, 16px label and buttons, 16px "+", inside the roster panel
  - Focus: the 2px `blue-500` outline at 2px offset on the focused button (boards `bot-big-botsonly-dark`, `bot-waiting-p-alone-light`)
  - Pressed or pending: none. The action answers 204 and the broadcast adds the bot; the control does not change
  - Disabled, every color taken: all three take the disabled gray button (`gray-800` + `gray-500` dark, `gray-200` + `gray-600` light, 6.10:1; labels exempt), the border set to the fill so nothing resizes, `disabled` and `aria-describedby` on the reason. The reason sits at the right of the big screen tile's label row (18px, secondary) and under "Add a bot" in the player screen's label column (12px, secondary) (boards `bot-big-waiting8-light`, `bot-waiting-p8-dark`)
  - No size moves between states

Remove control:

- Remove control (v10, ticket 48): an icon-only `<button>` on a bot's big screen pill and on a bot's row in the host's own waiting roster; nowhere else, never on a person. Rules: Shared: Rules added in v10. What a tap does, its rate limit and its accessible name's words: SPEC, AI opponent, Removing a bot
  - Glyph: the Lucide-style "x" (`M18 6 6 18M6 6l12 12`), inline stroke SVG, 24 viewBox, stroke 2.5, round caps, `stroke="currentColor"`, `aria-hidden="true"`: the same weight as the add-bot control's "+", so add and remove read as a pair
  - Accessible name: `aria-label="Remove Easy bot"`, the bot's name after "Remove"
  - Place: last in the pill or row, after the ✓. A bot's pill reads dot, name, bot mark, ✓, remove control. On a roster row the ✓ keeps its `margin-left: auto` and the control follows it
  - Box and hit area: a square, transparent at rest, that is both the hit area and what hover and focus draw on, `flex: none`, every size at least 24×24 CSS px (WCAG 2.2 AA, 2.5.8). The negative vertical margins keep a pill at its height; the negative right margin lets the box overhang the pill's padding or the row's right end by its own inner padding, so the glyph sits where the text edge would (on a roster row it ends where a person's ✓ ends):

  | Place | Box and hit area | Glyph | Radius | Margin |
  |---|---|---|---|---|
  | Big screen pill, 30px names (1080px tall and up, as at 1920×1080) | 44×44 | 24px | 12 | `-4px -10px -4px -4px` |
  | Big screen pill, 24px names (under 1080px tall, the built pill sizes) | 36×36 | 20px | 10 | `-2px -8px -2px -4px` |
  | Big screen pill, small size (20px names, Screens > Big screen, Waiting pills) | 28×28 | 16px | 8 | `0 -6px 0 -4px` |
  | Host's player screen, portrait (28px rows) | 28×28 | 14px | 8 | `0 -7px 0 -6px` |
  | Host's player screen, landscape (26px rows) | 26×26 | 13px | 8 | `0 -6px 0 -5px` |
  | Host's player screen, computer (36px rows) | 32×32 | 16px | 8 | `0 -8px 0 -4px` |

  - The phone rows have no room for a 44px target: the roster rows are 28px and 26px tall, 6px and 4px apart, and the control takes the row's full height. The 36×36 control on a 24px pill is derived from the table, not drawn: boards draw the 28×28 and the 44×44
  - Resting: no fill, the glyph in secondary text. Dark `gray-400` `#9CA3AF`: 6.99:1 on `gray-900` (big screen pill, computer roster panel), 7.93:1 on `gray-950` (portrait and landscape roster). Light `gray-600` `#4B5563`: 7.56:1 on white (big screen pill, computer roster panel), 7.23:1 on `gray-50` (portrait and landscape roster)
  - Hover (the big screen and the computer player screen only, none on phones): the box fills with Raised, borderless and the glyph goes to primary text. Dark `gray-800` `#1F2937` fill, glyph white on the big screen (14.68:1), `gray-50` on the player screen (14.05:1). Light `gray-200` `#E5E7EB` fill, glyph `gray-900` `#111827` (14.33:1)
  - Keyboard focus: the 2px `blue-500` outline at 2px offset on the box, glyph as resting. The ring is 3.68:1 on white, 3.52:1 on `gray-50`, 4.83:1 on `gray-900`, 5.48:1 on `gray-950`. On the small pill (34px tall) and on the roster rows the ring passes the pill's or row's edge by 1 to 4px into the gap between rows; nothing moves
  - Pressed, pending, disabled: none. The action answers 204 and the broadcast removes the bot, as the add-bot control. No error state: a refused or stale removal shows nothing
  - No size moves between states. Boards `bot-big-long800-light`, `bot-big-long720-dark`, `bot-big-one-light` (the 1920 callout), `bot-remove-p8-dark`, `bot-remove-l7-light`, `bot-remove-c7-dark`

players/controller/_roster:

- `players/controller/_roster` (v2): the Waiting roster, two columns, each a dot, the name, "you" for the player and a `green-400` ✓ once ready. v8: a bot's row carries the bot mark after the name, and its ✓ from the start. v10: on the host's own screen a bot's row ends with the remove control after the ✓ (Components > Remove control); the name truncates further, no row height changes

### Screens

Settings button placement:

- Landing: top-right, phone 20px from the top and 16px from the right, desktop 28px and 32px
- Join page: top-right, 16px and 16px
- Account links (v18, ticket 165): on the landing, join page, How to play, stats, name and colors and delete account, 12px before the button, in its row, so the button keeps every place above; the menu opens over them on a phone. Landing and join page: absolutely placed at `right` = the button's right + 56px (Components > Account links). Nav rows: in the right cluster before the button. The player screen and the big screen have none

Landing:

- Desktop: brand on the left (wordmark 136px, tagline 24px `gray-300`, three fanned cards with the caption in `gray-400`), actions on the right in a 448px `gray-900` card with a `gray-800` border: the mode toggle, Start a game (`blue-600`, 60px, display type), its sub-line in `gray-400`, a divider, then "Have a room code?", the code field and a `gray-800` Join button
- Phone, top to bottom: wordmark and tagline, the join form, a divider, the mode toggle and Start a game, then the fanned cards and caption at the bottom
- Landing, Deck levels checkbox (v14, ticket 110): the second row, a 44px row directly under Hide scores (Components > Deck levels checkbox); phone order: the join form, the divider, the toggle, both checkboxes, Start a game. Boards `deck-landing-d-light` (1280×860, light, Hide scores unchecked, Deck levels checked) and `deck-landing-p-dark` (375×727, dark, both checked, default state), both with the byline footer and no scroll. Each row costs 44px plus the 14px form gap on desktop (58px, 116px for both; the figure of 102px v13 gave was a miscount): the card is about 485px tall in 800px of main, so no desktop part moves. On the phone the second row costs 44px plus a 10px gap (54px): the content is 660px of 667px, 7px to spare. With "Room not found" showing it is 686px, 19px over: the page grows to 746px and the footer follows the content (SPEC §8 Byline footer, Where), which is the rule as written; only the fanned cards and the byline sit 19px lower (Open questions). From v16 to v17 the account line made the phone landing taller than the window in every state; v18 ends it (next bullet)
- Account links (v18, ticket 165; Components > Account links): at the top beside the settings button, in its row: **Log in** for a guest, **Your stats** and **Log out** logged in. The account line (v16, ticket 128) that hung 16px under the desktop actions card and sat in the phone column after Start a game's sub-line is gone, both rows of it. Desktop: the card and the brand column do not move; the links sit 28px from the top, `right: 88px`, beside the settings button (28px, 32px). Phone: the content is back to 660px of 667px, the page 727px with the footer, guest and logged in alike; the links sit 20px from the top, `right: 72px`, 12px before the settings button. Fit at 375, logged in: the wordmark (52px, about 136px wide) ends about 156px from the left, Your stats starts about 168px (375 - 16 - 44 - 12 - 135, the two links and their 12px gap), so about 12px stay clear. Below 375px wide, logged in, the links take their own 44px row beside the settings button and the wordmark column starts 44px lower (top padding 28px to 72px), so nothing overlaps; the page grows 44px and the footer follows, as it already scrolls on those phones. Guest Log in (about 46px wide, from about 257px) is clear at every width. Boards `top-landing-p-light` (375×727, light, guest, the whole page) and `top-landing-d-dark` (1280×860, dark, logged in). `acct-landing-d-dark` and `acct-landing-p-light` draw the account line that ended, and stay as history

Name and colors:

- `/account/edit`, the form page shell: "Your name and colors" (two lines at 335px), the sub-line "They fill in the join page, so joining a room takes one tap.", then the form 32px under it: the Your name field group (Components > Your name field), 24px to the Preferred colors fieldset (Components > Preference swatch grid), 24px to **Save** (the shell's primary button)
- Fit: 684px at 375 wide with the shell's 24px bottom padding, 17px over 667, so the page scrolls and the footer follows; Save stays on the first screen (Shared: Rules added in v17). An error adds its own height

Big screen:

- Waiting pills, the long-name layout (v10, ticket 73): pills stay content-sized and wrap, as built. Two things are added, both keyed on what CSS knows (the window's height and the number of pills), never on measuring names
  - A cap on every pill's width, at every height, so 8 pills never take more rows than the window has room for. Under 1080px tall, half the row: `max-width: calc((100% - <the list's gap>) / 2)`; at 1280px wide the row is 744px, so 369px with the 6px gap, 366px with the built 12px gap; 8 pills take at most 4 rows, 6 pills at most 3. At 1080px tall and up, a third of the row: `calc((100% - 2 × 16px) / 3)`, 450px at 1920×1080 (8 pills at most 3 rows; not drawn, a proposal on ticket 73). Only the name gives (Shared: Rules added in v10)
  - The small pill: 34px tall, 20px semibold text on a 28px line, padding 3px 16px, radius 12, 10px between its parts, dot 14px, bot mark 18px, ✓ 18px, remove control 28×28, 6px between pills across and down (4 rows are 154px). Not-ready pills keep secondary text, the light pill its inset edge. Pills of rooms of up to 6 players keep the built pill (24px text, 16px dot; 48px tall with 12px gaps under 900px, 44px under 768px, rows 6px apart under 800px) with the cap, at most 3 rows. Where it applies, and the 1440×900 step below, SPEC §8 Big screen, Fit decides: the board draws 7 or 8 players on windows under 820px tall (`bot-big-long800-light`, `bot-big-long720-dark`)
  - Where a name truncates: small pill at 1280px wide (cap 369px), a person's name has about 290px once ready and about 313px before, so every 20-character name in ordinary mixed case shows whole at 20px semibold ("Bartholomew Nakamura", the widest drawn, is about 226px) and only a name of wide capitals is cut (twenty W's, about 380px, end in an ellipsis after about 15). A bot's pill has about 234px for its name: "Medium bot 2" (about 129px) shows whole. Built 24px pill, cap half, at 1280px wide (up to 6 players at 1280×800 and 1280×720, 8 at 1280×1024): about 270px for a person's name, so a name wider than about 11em loses its last character or two. 1920×1080, cap a third (450px): about 334px for a person's name at 30px, the same threshold; names of up to 10 characters are untouched and a bot's pill with its remove control (about 400px for "Medium bot 2") fits whole
  - Boards 1 and 2 draw the hero as built (ticket 72): at 1280×800 a 176px QR on a 16px-padded tile, 16px link, 80px code, 80px Start game (36px text) and "6 of 8 ready" at 30px; at 1280×720 a 160px QR, 14px link, 64px code, 64px Start game and 8px gaps. The QR floor of 160px, the one-line link under its tile and the 9rem band stay. The 1280×720 board draws the rail with ticket 71's orientation sizes (12px under the add-bot tile, 6px under the label, 44px rows with 24px names and 30px scores, 4px apart): the code is the truth there

Player screen, Waiting:

- Host's screen (v8): the add-bot control's row right under the roster, before the invite in portrait, in the roster column in landscape and inside the roster panel on computer; no page scroll with 8 players in portrait and 7 in landscape and computer (the two-column roster is 4 rows at 7 as at 8). Boards `bot-waiting-p-alone-light`, `bot-waiting-p8-dark`, `bot-waiting-l7-dark`, `bot-waiting-c7-light`. Other players' screens: the roster as those boards draw it, bots with their mark and ✓, and no add-bot row (the roster runs straight into the invite)
- Remove control on the host's roster (v10, ticket 48): a bot's row ends dot, name, bot mark, ✓, remove control (Components > Remove control); the name truncates further, nothing else moves and no row height changes. In portrait (a 164px column) "Easy bot" and "Easy bot 2" still show whole and "Medium bot 2" is cut ("Medium bo…"). No page scroll with the controls: boards `bot-remove-p8-dark` (375×667, 8 players with 3 bots, I'm ready, add-bot control disabled with "Room full", one remove control focused), `bot-remove-l7-light` (667×375, 7 players with 2 bots, add-bot control enabled) and `bot-remove-c7-dark` (1024×640, 7 players with 2 bots, one remove control hovered and one focused). Other players' screens: no remove control and no add-bot row, bots with their mark and ✓ as the v8 boards draw them (no board)

### Changed since the boards

None: the canvas was handed off at v19, the design system's current version.

## Boundaries

- Change no existing board unless this brief names it. Every board this brief asks for is new; draw each from the boards it names, copied, never by editing them.
- The landing, the join page, the big screen's waiting state, the host's Waiting screens and the settings menu are built. Their boards are left as drawn: the code is the truth for every part of them this brief does not touch (tickets 186 to 189 changed only the playing state since).
- Keep every fit rule quoted above. The big screen's play area fits at 1280×720 with 8 long names. The host's Waiting screens do not scroll at 375×667, 667×375 and 1024×640. Only a name truncates on a pill or a roster row.
- Never red or green for the level control, as for the remove control.

## Return format

At the end of the work, return exactly this, with `None` under any heading with nothing in it. Begin the return with the `Design return` line: no command such as `/request` or `/design-entry`, since a pasted command does not run.

```
Design return for tickets 193, 194.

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
