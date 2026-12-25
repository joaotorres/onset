Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v30, 2026-12-25.

# Create a room from the TV screen, and the host's options control (ticket 266)

## Context

Onset is a real-time multiplayer version of the card game Set, played in the browser. People join a room with its code or QR on their phones or computers; a big screen or a TV can show the same room. Guests only, 8 players at most, bots allowed.

Two things are new:

1. **The TV start page creates a room.** Today `/tv` only opens a room by its code, typed with a remote. It gains a **Create a room** button, focused as the page opens, so one press of OK shows a room's QR and code. The TV is not the room's host: the first person to join is, on their own phone.
2. **The host can change the room's options while it waits.** Until now the options were fixed when the room was created on the landing. A room created on a TV starts as Standard with everything off, so its host needs a control on their own player screen. It is for the host of every waiting room, the landing's included.

Who uses them: someone on a sofa with a TV remote (the start page), a room full of people looking at a TV (the waiting room), and one person, the host, holding a phone or sitting at a computer (the options control).

Glossary terms these screens show or rest on:

- **TV screen**: `/tv` and `/tv/:code`, the big screen's twin for smart TV browsers. "Its start page creates a room with one press, or opens one by its code, and holds the card colors choice; the room it then shows has no controls. The TV is never the host: the first person to join is."
- **Host**: the browser that created the room on the landing or, for a room created on a TV, the one its first person joined from. It has the bot controls, and now the options control
- **Options control**: "The host's control on their own player screen that changes a waiting room's game options: Standard or First to 5, Win by 2, Hide scores and Deck levels. Each pick applies at once, and it is gone once play starts. Never on the big screen or the TV screen." Never call it "settings": the settings menu is another thing (Theme and Card colors), opened by the gear icon on the same screen
- **Player screen**: each person's own screen, in three layouts by window size: portrait, landscape (landscape and under 1024px wide), computer (1024px wide and up)
- **Ready vote**: every person taps **I'm ready**; when all have, play starts. Bots are always ready

## What to design

Six boards, no more. Each is one screen in one state at one width; everything else is a callout beside the frame, on the same board. Sample data on every board: room code `K7M2QX`, host name `onset.joaotorr.es`. Suggested names are in code type.

### 1. TV start page, 1920×1080, dark: `opt-tv-start-1080-dark`

`/tv` as it opens: the h1 "TV screen", the line under it with its new words, **Create a room** with the focus on it, the code form (Room code, its error line, **Show the room**) and one Card colors choice with Classic marked. It replaces `tv-code-1080-dark` as the truth for this page.

Settle these, and say in the return what you chose:

- **Where Create a room, its message line, the code form and the one Card colors choice sit.** The spec puts Create a room first and the code form below it, and the Card colors choice serves both buttons, so it must not read as part of the code form alone. A remote moves in straight lines: from Create a room, a few presses of the arrows reach every other control, in an order a person expects
- **The on-screen keyboard.** v30 keeps the field and its error in the top 38vh, clear of the keyboard a TV slides over the lower part of the screen. Create a room above the form pushes the field down. Keep the field and its error as high as the spec's order allows, and give the new number for the rule; the spec's order wins over 38vh
- **Which button leads.** Both were or are `blue-600`. Create a room is the page's main action now, so Show the room may step down to a gray bordered button, or not: your choice, with ratios
- **The refused create's message**, "Too many new games. Try again in a minute.", by Create a room. Keep its line's height always, as the field's error line does, so nothing moves when it shows

Callouts:

- Create a room at rest and focused
- After a refused create: the message, Create a room focused, Color-blind marked (the choice is kept)
- After "Room not found": the field empty with a red border and focused, the message under it, Create a room at rest
- Show the room at rest and focused; a Card colors option marked, unmarked and focused, where they differ from v30
- The whole page at 1280×720, with its measured sizes: no page scroll, nothing overlapping. Say the margin left at 1920×980 and 1536×780

### 2. TV waiting room nobody has joined, 1280×720, dark: `opt-tv-empty-720-dark`

`/tv/:code` right after Create a room: the QR, the scan line, the code, the rules line, no option line, no player pills, the rail's "Players" with nobody in it, and "The first to join picks the game options" where the vote line stands. As built apart from that line: the point of this board is that its words fit the vote line's place and read from a sofa.

Callouts: the same spot after the first person joins ("Need at least 2 players"), and the hero once the host has picked First to 5 with Win by 2 (its option line, as built).

### 3. The host's waiting screen at rest, portrait 375×667, dark: `opt-wait-p8-dark`

The tightest portrait case: the host, 8 players with 3 bots, not voted (**I'm ready**), "Room full" under "Add a bot", and all three option lines on. The options control as it stands at rest: in the page, or behind one button that opens it (spec facts below). At this size the control's own rows (a 54px toggle and up to three 44px checkboxes) cannot sit in the page, so a button is expected here; find it a place that takes as little as possible from the roster, such as the "You're in" line's free right end.

Settle: the button's place, its words or icon, and its size (24×24 at least as a target). The words follow the group's name, "Game options". It must not be mistaken for the settings button, the gear at the top right.

Callouts:

- The button at rest, pressed, focused by the keyboard and with the control open, in both themes
- The host alone in a room created on a TV: Standard, no option line, "Waiting for more players to join…" in I'm ready's place, the add-bot control enabled
- The height the roster keeps, in px and rows, with this change

### 4. The options control open, portrait 375×667, light: `opt-open-p8-light`

The same room with the control open over the screen: Standard and First to 5, First to 5 selected; **Win by 2 points** checked; **Hide scores until the end** checked; **Show the deck as levels** unchecked. A title, the choices, and a way to close it. The option lines behind it already match: each pick applies at once, so there is no Save and no Cancel.

This board also carries the control's states, as a sheet of callouts in both themes:

- Standard selected: no Win by 2 row, and what happens to the open control's height when the row comes and goes (the control the finger is on must not jump away)
- A toggle segment, selected and unselected: at rest, pressed, pending, focused
- A checkbox row, unchecked and checked: at rest, pressed, pending, focused
- The pending look under reduced motion, for a segment and for a checkbox
- The close button at rest, pressed and focused

**The pending look of a segment and of a checkbox is new.** Until now a choice sat in a form or changed at once on the device, so v25 gives choices a pressed look only. Here a tap sends a request, and until the answer comes the tapped option must show that it is working without showing the result: a pending checkbox must read neither as just checked nor as just unchecked, and the segment that was selected stays selected until the server says otherwise.

### 5. The options control open, landscape 667×375, light: `opt-open-l7-light`

The host's phone on its side, 7 players with 2 bots, Hide scores and Deck levels on, voted, First to 5 selected with Win by 2 off: the tallest form of the control in the shortest window. Everything in it, its close button included, fits in 375px with no page scroll; it may lay the choices out side by side.

Callouts: the waiting screen's left column at rest with the button in place, the roster's rows counted; the control at 640×360, the smallest landscape phone.

### 6. The host's waiting screen, computer 1024×640, dark: `opt-wait-c8-dark`

The host, 8 players with 3 bots, Hide scores on, Standard, not voted, "Room full", Show QR in the invite. The options control as it stands on a computer window this short.

Settle: whether the computer layout keeps the control behind the button at every height, or shows it in the page from some window height up. A height rule is by the window's size alone, never by measuring the page. One form on every window is the simpler answer, if it reads well.

Callouts: the control open at this size; the waiting screen at 1280×800, where the QR is on screen in the invite, with the control in its place there; hover on the button and on a row, if they differ from the existing looks.

### Not drawn, and unchanged

- The waiting screens of players who are not the host: they show the option lines and no control
- The big screen: the option lines come and go there as built; no control is added
- The first joiner's join page: the ordinary one
- Every playing and game over screen: the control is gone once play starts

There is no loading state on any of these screens: the pages come whole from the server, and a tap's wait is the pending look.

## Spec facts

Quoted from SPEC.md; the heading each sits under is in bold.

### TV start page (board 1)

**TV screen > Getting there**

- "**The start page.** The h1 "TV screen", the line "Create a room, or enter the code of one made on another device.", the **Create a room** button, and below it the code form: a **Room code** field and a **Show the room** button. One **Card colors** choice (**Classic**, **Color-blind**), the current one marked, serves both buttons. It works with a TV remote: a large field, large controls and a visible focus on each, and it needs no script. Where the focus starts:"
  - "**Create a room** as the page opens, so one press of the remote's OK creates a room, and after a refused create"
  - "**Room code** after "Room not found", so the code can be typed again at once"
- "The room is Standard with every option off and no bot; its host picks the options once they join (Options while waiting). The TV goes to `/tv/:code`, which shows the QR and the code. Opening `/tv` alone creates nothing. Over room creation's limit (§5, Rate limits), `/tv` comes back with "Too many new games. Try again in a minute." by the Create a room button, the card colors choice kept."
- "Enter in the Room code field does what Show the room does, never Create a room. The code is stripped and upcased, as `/join` does it. A code that finds a room redirects to `/tv/:code`; a blank or unknown one brings the form back with "Room not found" under the field, the field empty with a red border, as on the landing (§8 Landing), and the card colors choice kept"
- "**A room that is not there.** `/tv/:code` with an unknown code redirects to `/tv` with "Room not found". When the idle cleanup deletes the room while its screen is open (§12), the state answers `404` and the screen goes to `/tv` with the same message"
- A room code is 6 characters from A to Z and 2 to 9, without O and I (§4). The field takes 6 at most

**§5, Rate limits**

- "**Room creation** (`POST /games` and `POST /tv`, one count): 10 a minute per IP, the landing or `/tv` back with "Too many new games. Try again in a minute.""

**TV screen > How it is built** (both TV boards)

- "**Not used in its CSS or script**, since Chromium 69 lacks them: flex `gap`, `aspect-ratio`, `min()`, `max()`, `clamp()`, `inset`, `:is()`, `:where()`, `:has()`, `:focus-visible`, `@layer`, container queries, `oklch()`, `color-mix()`, CSS nesting, `dvh`, optional chaining, `??`, private fields and ES modules."
- "**Dark theme only**, whatever the `theme` cookie says, in the dark theme's colors (§10, Themes)"
- "**Size.** Landscape only, one layout sized in `vw` and `vh`, inside a margin of 5% of the screen on every side, since a TV may crop its edges. It fits 1920×1080, 1920×980, 1536×780 and 1280×720 with 18 cards and 8 players with 20-character names, in every state, with all three option lines: no page scroll, nothing overlapping, a name that does not fit cut with an ellipsis. The QR is never under 160px. The look comes from the design pass"

### TV waiting room (board 2)

**TV screen > What it shows**

- "There is no control and no link on the room's screen: no Start game, Play again, add-bot, level, remove or options control"
- "**Waiting**: the QR, "Scan to join, or open HOST and enter" with the room code, the room's option lines and the player pills with their ✓ and bot mark. Where Start game stands, one line: "n of m ready" and "Tap I'm ready on your screen to start", or, while the room cannot start, "Need at least 2 players" or "Need a person to play" alone. In a room created on the TV screen that nobody has joined yet, that line is "The first to join picks the game options" in place of "Need at least 2 players"; the first join brings the usual lines back. An empty room created on the landing keeps "Need at least 2 players", since its creator hosts it. The option lines come and go as the host changes the options (Options while waiting)"

**TV screen > Getting there**

- "The TV that creates a room is not its host, whatever its browser [...] The first person to join is the host, on their own device [...] The first joiner's join page is the ordinary one [...] and says nothing about hosting"

### The options control (boards 3 to 6)

**Options while waiting**

- "**Who and where**: the host, on their own player screen while the room is waiting (§8 Player screen, state 1), in the **options control**. [...] The big screen and the TV screen have no such control, and once play starts it goes for good, Play again keeping the options"
- "**What it holds**: the choices of the landing's form, named as there (§8 Landing): **Standard** and **First to 5**, **Win by 2 points** only while First to 5 is on, **Hide scores until the end** and **Show the deck as levels**. It opens on the options the room has. The bot choice is not in it: the add-bot control does that"
- "**Each pick applies at once**, with no Save: the tap sends the one option it changes with the value it moves to, the tapped option takes the pending look (§8 Views & UX, Tap feedback) and the broadcast shows the change on every screen (§7). A second tap from a stale page, sending the value the room already has, changes nothing. Picking Standard turns Win by 2 off, and picking First to 5 again leaves it off"
- "**Ready votes stay** when an option changes, as they do when a bot is added."
- "**What the others see**: the three option lines of the waiting screens (Hide scores, Deck levels and Win by 2, Telling the players) and the "Scores hidden" note come and go with the options, on the player screens, the big screen and the TV screen. A First to 5 room without Win by 2 says nothing, as before. Nothing else tells of a change"
- "**For the keyboard and a screen reader**: a group named "Game options"; each option says whether it is on, and keeps the focus through the redraw (§7, Hooks: Keyboard focus survives a redraw)"
- "**Its look and place** come from the design pass, within the waiting screen's no-page-scroll rule (§8 Player screen). On a window with no room for it, it may sit behind one button that opens it over the screen, as Show QR does; open, it then stays open through room updates, its own picks included, until the host closes it or play starts"

**§5, Rate limits**

- "**The host's options control** (ticket 266): changing the room's options in the waiting room (`PATCH /games/:code/options`), 30 a minute, keyed as the bot controls are, but a count of its own. A refused change leaves the options as they were (Options while waiting)." A refused change shows no message: the tapped option comes back at rest (Tap feedback, next)

**§8 Views & UX, Tap feedback**

- "**Pressed**: while a finger or the mouse is down on a control, on touch screens as with a mouse. [...] A disabled control has none."
- "**Pending**: while the request a tap sent is out. [...] It shows on the tapped control once its request has been out 100 ms, so an answer within 100 ms shows nothing, and it ends when the request answers [...] A redraw that replaces the control ends it too, the new control at rest. A request that fails (no connection, `403`, `404`, `422`, `429`) gives the control back at rest, the screen otherwise as it was"
- "**Nothing shows its result early.** What a tap changes (a ready ✓ and "Ready ✓ · waiting for n more", a bot's level, a new bot, a room's option, a claim, a vote count) still waits for the server [...] a refused or ignored tap never shows a state that then jumps back."

**§8 Player screen**

- "In a Hide scores room the header on Waiting has no score slot, dot and name alone, in every layout"
- State 1: "Alone in the room, a player cannot vote: "Waiting for more players to join…" takes the place of I'm ready"
- State 1: "Where the window has no room for every row beside the rest of the waiting screen, the roster scrolls inside itself, never the page [...] the rows scroll, while "You're in", the add-bot control, the invite and I'm ready stay on screen."
- State 1: "On the host's own player screen [...] the waiting screen also carries the **add-bot control** [...] and each bot in the roster a **level control** [...] and a **remove control** [...] and the **options control**, which changes the room's game options (Options while waiting). Other player screens show the bots and the option lines, not the controls."
- State 1: "With 8 players and the invite, and on the host's screen the add-bot control, the level controls, the remove controls and the options control, there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640, the roster scrolling inside itself where its 8 rows do not fit (the roster, above). The on-screen QR (above) never adds a page scroll or makes the roster scroll where it would not without it: a window with no room for it keeps Show QR."
- The three option lines, in this order: "Scores are hidden until the game ends", "The deck shows as beginning, middle or end", "First to 5, and a win needs a 2-point lead"
- Names are 20 characters at most (§4)

**§8 Views & UX, Reduced motion:** when the device asks for reduced motion, nothing the app renders moves, and nothing it says is lost.

### Contrast, every board

**§10 Visual system**

- "**Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size"
- "**A form field's border at rest** at least 3:1 against the field's fill and against the surface around it"
- "**A selected segment's fill** at least 3:1 against its track, because the segment's radio is hidden and the fill is all that marks the choice; its label stays at least 4.5:1 on the fill, as text."

## Design rules

Quoted from docs/design-system.md v30. The boards are up to date with it: no change is waiting to be applied to them.

### Surfaces and text (Shared: Themes)

| Role | Dark | Light |
|---|---|---|
| Page | `gray-950` | `gray-50` `#F9FAFB` |
| Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge |
| Raised, bordered (Join, Copy link, Show QR) | `gray-800`, border `gray-700` | `gray-100`, border `gray-300` |
| Border, strong (toggle tracks, settings menu, QR sheet) | `gray-700` | `gray-300` |
| Border, subtle (panel borders, header rule, dividers, settings button) | `gray-800` | `gray-200` |
| Input fill | `gray-950` (desktop), `gray-900` (phone) | white |
| Text, primary | `gray-50` (white on the big screen) | `gray-900` |
| Text, body | `gray-300` | `gray-700` |
| Text, secondary | `gray-400` | `gray-600` |
| Text, muted; never on `gray-800` | `muted` `#7C8390` | `gray-500` |
| Field border with an error | `red-500` | `red-600` |
| Overlay behind the QR sheet | `gray-950` at 85% | `gray-950` at 45%; the sheet white with a `gray-300` top border |
| Segmented control, selected (landing mode toggle Standard, A bot choice, settings menu) | `gray-500` + white | `gray-800` + white |
| Segmented control, unselected text | `gray-400` | `gray-600` |
| Segmented track | `gray-950` on a panel, `gray-900` on the page | `gray-100` on a panel, white on the page |
| Focus outline, 2px, offset 2px | `blue-500` | `blue-500` |
| Ready ✓ waiting | `green-700` at 12%, `green-700` border, `green-300` text | `green-50`, `green-700` border, `green-800` text |
| Disabled gray button | `gray-800` + `gray-500` | `gray-200` + `gray-600` |

Meaning of the colors: `blue-600` the primary action and the checked box, `violet-600` First to 5 alone, `green-700` ready, red wrong or refused, purple No Set. Fonts: Bricolage Grotesque for display, the system sans for the rest.

### The choices the control reuses

- "Landing mode toggle (v2): two radios styled as a segmented control inside the Start a game form, on a `gray-950` (desktop) or `gray-900` (phone) track with a `gray-700` border. Selected Standard `gray-500` (v26, was `gray-700`), selected First to 5 `violet-600`, unselected `gray-400` text on transparent. Light (v6): the segmented control rows of Shared: Themes (v6); First to 5 stays `violet-600`. With First to 5 the Win by 2 row sits directly under it with no gap (v28, Components > Win by 2 checkbox)"
- The mode toggle's track: "4px padding, 4px gap, 1px strong border, radius 14, four 44px segments [...] labels 16px/600" (the mode toggle has two)
- Hide scores checkbox: "A 44px row, the whole row the target; 24px box, radius 6, 2px edge; 12px from the box to the 16px label (weight 500, primary text: 16.98:1 dark, 17.74:1 light); 4px inset on both sides, so the box lines up under the toggle's rounded edge. 14px gaps around it on desktop, 10px on the phone, as the form's."
  - "Unchecked: edge `gray-500` on the input fill (dark `gray-950`, light white)."
  - "Checked: `blue-600` fill and edge with a white check (16px, 3.5px stroke)"
  - "Keyboard focus: the focus outline, 2px `blue-500` at 2px offset, around the box"
- Deck levels checkbox: "The v13 checkbox in every respect (Components > Hide scores checkbox)", directly under Hide scores
- Win by 2 checkbox: "directly under the mode toggle with no gap between them, so the toggle and the row read as one group"; "Shown only while First to 5 is selected"; "No violet and no indent: `violet-600` stays the mode's."

### Pressed and pending (v25, v26)

- "Nothing moves or changes size"
- "Meaning fills, both themes: `blue-600` to `blue-700` (SET!, Submit, Join, Start a game, the form pages' primary button, the checked checkbox) [...] `violet-600` to `violet-700` (First to 5)"
- "Gray buttons (Copy link, Show QR, the add-bot buttons, the level control's roster variant, Join with a room code, the Forfeit confirm's Forfeit button, v27): dark `gray-800` rest, `gray-700` hover, `gray-600` pressed, the border `gray-700` to `gray-500`; light `gray-100` rest, `gray-200` hover, `gray-300` pressed, the border `gray-300` to `gray-400`"
- "No fill at rest, hover only changes the text ([...] an unselected segment, an unchecked checkbox's box): the hover ladder's fill, dark `gray-800`, light `gray-200`, short of the selected or checked fill so a press never looks picked."
- "Selected segment: dark `gray-500` to `gray-600` (v26; white text 7.56:1 while held [...]), light `gray-800` to `gray-700`."
- Pending: "The pressed fill holds; the label and icon go `color: transparent`, so the box keeps its size and the control its accessible name; the spinner shows centred in the box. The focus outline (`blue-500`, 2px, offset 2) stays drawn"
- "Spinner: a three-quarter arc, its diameter the label's font size (the icon's size on an icon-only control), its stroke 1/8 of the diameter with a 2px minimum, round cap, one turn in 0.8 s linear, in the label's color"
- "Reduced motion: a still three-dot glyph of the same size and color in the spinner's place."
- "Not pending: [...] every choice and swatch (Shared: Rules added in v25)". The options control's choices are the exception this brief adds

### Forms that open over the player screen

- QR sheet: "overlay `gray-950` at 85%. Portrait: a bottom sheet. Landscape: a centered card, QR on the left, code and Done on the right. Computer: a centered 352px modal. [...] Done in `blue-600`"
- Forfeit confirm: "in the `_qr_sheet`'s form. Portrait: a bottom sheet, radius 16 16 0 0, padding 20px 16px 24px, 48px buttons. Landscape: a centred 320px card, 44px buttons. Computer: a centred 352px modal, padding 24px, 44px buttons. Overlay `gray-950` at 45% in light, 85% in dark. Title "Forfeit this game?" in Bricolage 700"
- Settings menu, for comparison, a popover: "304×278 [...] radius 16, panel fill, strong border, menu shadow, 16px padding, 14px gaps"; "No overlay and no dimming"; it opens 8px under its button, right-aligned to it
- Settings button on the player screen, beside "Room CODE": "40×28 in portrait and landscape, 40×32 on computer in every state [...] radius 8, no border, 16px icon (18px on computer), icon in muted text"

### The waiting screen's room to spare

- "Waiting in one numbered column (v23 [...]): the roster is one numbered row per player in every layout, scrolling inside itself where the rows do not fit, so no Waiting screen scrolls and no part leaves the screen; a bot's row has no ✓ and, on the host's screen, ends with the level control as a button and the remove control; the add-bot row is 32px (portrait, landscape) or 36px (computer) with buttons sized to their content; in a Hide scores room the header is the dot and the name; on a computer window 720px tall and up the QR is on screen above the room code and Show QR is gone. The fit budgets above (v13, v14, v21) no longer bind the roster: the list takes what the fixed parts leave, about 5 rows in portrait 375×667 with one option line, 4.5 in landscape 667×375, 5 at 1024×640, 7 at 1024×720 and all 8 at 1280×800."
- "Portrait with three lines: the title block 92px (was 72px), the body gap 10px (was 12px), the roster's scroll box about 139px, four rows and part of a fifth at 375×667. Landscape 667×375: the third line costs 18px, the roster about two rows and a part. Computer 1024×640: about 24px. No Waiting screen scrolls."
- "in landscape a 32px row at the top of the invite column, 32 + 10 + 303 = 345 of 345px": the landscape right column has nothing to spare
- Option lines: portrait "13px on an 18px line, weight 500, body text", "4px under "You're in" as a subtitle of the title", 2px between lines; "Landscape 12px on 16px and computer 16px on 22px"
- As built, "You're in" is 30px in portrait, 24px in landscape and 36px on computer, on a line of its own with its right end free; roster rows are 28px, 26px and 36px tall with 6px, 4px and 8px between them; the landscape roster column is 293px wide at 667×375 and 279px at 640×360

Every pixel the control takes comes out of the roster's scroll box. Keep at least two whole rows visible in landscape and four in portrait, with three option lines on.

### The TV screen (v30)

- "Units: heights, text, paddings and radii in `vh`, column widths in `vw`, inside a margin of 5vw at the sides and 5vh at the top and bottom. One layout, no steps by window size, and no size is "the smaller of two", since `min()` is missing there."
- "Focus, on the code form only: a 0.6vh ring in `tv-focus` past 0.5vh of the ground the control sits on, a `box-shadow` of two spreads with `outline: none`, on `:focus`, since `:focus-visible` is missing there. It replaces the 2px `blue-500` outline on this page only. The control's own border does not change". `tv-focus` is `#93C5FD`: "9.8:1 on the `gray-900` card, 11.2:1 on the `gray-950` track"
- "The marked Card colors option carries a tick before its name, on top of the selected segment's `gray-500` fill with white text, so marked and focused never read as one: the ring alone is focus, the fill with the tick is marked."
- "Motion is a change of opacity or nothing"

**TV code form**, as it is today:

- "Left: the h1 "TV screen" (display, weight 800, -0.03em, white) and "Enter the code of a room. Create one on a phone or computer first." under it in body text" (those words go; the new line is in the spec facts)
- "Right: a `gray-900` card with a 0.2vh `gray-800` edge, radius 2.4vh, holding Room code, a line for its error, Card colors and Show the room, top to bottom. The field and its error end 38vh down, clear of a TV's on-screen keyboard"
- "Room code: `gray-950` fill, 0.4vh `gray-500` border, radius 1.8vh, the code in display text at 0.24em tracking. After a wrong or blank code: empty, the border `red-500`, "Room not found" under it in `red-400` semibold. That line's height is always kept, so nothing moves when it shows"
- "Card colors: a `gray-950` track with a 0.2vh `gray-700` inset edge, 1.3vh padding and 1.3vh between the options, radius 1.8vh; two options of equal width, radius 1.1vh. Marked: `gray-500` fill, white text, a tick before the name. Unmarked: no fill, `gray-400` text, no tick"
- "Show the room: the card's width, `blue-600`, white bold display text, radius 1.8vh"

| Part | Unit | 1920×1080 | 1280×720 |
|---|---|---|---|
| Margin, sides / top and bottom | 5vw / 5vh | 96 / 54px | 64 / 36px |
| Left column / card width | 41vw / 44vw | 787 / 845px | 525 / 563px |
| Card, from the top / padding / radius | 14 / 3.6 / 2.4vh | 151 / 39 / 26px | 101 / 26 / 17px |
| h1, from the top / text | 17 / 12vh | 184 / 130px | 122 / 86px |
| Line under it, text / line | 3.6 / 5vh | 39 / 54px | 26 / 36px |
| Labels and options, text | 3vh | 32px | 22px |
| Field, height / code text / border | 11 / 6.4 / 0.4vh | 119 / 69 / 4.3px | 79 / 46 / 2.9px |
| "Room not found", line kept / text | 4.6 / 2.8vh | 50 / 30px | 33 / 20px |
| Card colors, track / option height | 9.4 / 6.8vh | 102 / 73px | 68 / 49px |
| Show the room, height / text | 10 / 4vh | 108 / 43px | 72 / 29px |
| Focus ring, width / gap | 0.6 / 0.5vh | 6.5 / 5.4px | 4.3 / 3.6px |

These sizes may change to make room for Create a room; give the new table in the return.

**TV waiting room**, unchanged but for the one line:

- "Left, waiting and ended: status row 4.5vh, gap 2, then the content centred in 83.5vh"; "a left column of 61.5vw and a rail of 26vw, 2.5vw between them"; "Waiting has no tile, so "Players" is at the top" of the rail
- TV vote line: "One 5vh line where the big screen has Start game or Play again. Text, never a button look: no fill, no border."
- "A room that cannot start: "Need at least 2 players" or "Need a person to play" alone, 3.4vh semibold white, with no count beside it"

| Part | Unit | 1920×1080 | 1280×720 |
|---|---|---|---|
| Left column / rail | 61.5vw / 26vw | 1181 / 499px | 787 / 333px |
| "Players", height / text | 4 / 2.4vh | 43 / 26px | 29 / 17px |
| QR / tile padding / tile radius | 30 / 2.6 / 2.4vh | 324 / 28 / 26px | 216 / 19 / 17px |
| QR tile to the words | 2.5vw | 48px | 32px |
| "Scan to join, or open" / address line | 3 / 3.4vh | 32 / 37px | 22 / 24px |
| Room code | 10vh | 108px | 72px |
| Rules line, on two lines | 2.4vh | 26px | 17px |
| Option lines, text / mark | 2.7 / 3vh | 29 / 32px | 19 / 22px |

## Boards to start from

On this canvas; copy from them, do not change them:

- `tv-code-1080-dark` (board 1) and `tv-wait-720-dark` (board 2; its callout of a room with no players is the state to start from)
- `top-wait-p8-dark` for the portrait screen and its top row, with `win-wait-p8-light` for the three option lines (boards 3 and 4)
- `top-wait-l7-light` (board 5)
- `top-wait-c8-dark` (board 6, without its open menu), and `roster-wait-c8-tall-light` for 1280×800
- `win-landing-d-light`, `win-landing-p-dark` and `seg-landing-d-dark` for the toggle and the checkboxes in both themes
- `tap-sheet-dark` and `tap-sheet-light` for the pressed and pending looks, and `forfeit-p8-confirm-light` for the bottom sheet

## Boundaries

- Change no existing board: this brief names none to redraw. The six boards are new, self-contained and placed in a row of their own under the canvas's last row, with a title for ticket 266
- For a built screen, the redrawn board is the truth: the new boards win over the older ones for the TV start page, the empty TV waiting room's line and the host's waiting screen with the options control
- For every other part of those screens the code is the truth. All of them are built, and this brief's sizes come from the design system and the code. Where an older board differs from this brief, follow the brief
- The words quoted from the spec are fixed. Words you add (the options button's, the sheet's title, the close button's) go under Decisions the spec does not cover. No em dash and no Oxford comma in them
- Tokens only: no new color unless no existing one meets the ratio, and then named under New tokens with its ratios
- Nothing new in what the screens do: no Save, no message to the other players, no note that says "you are the host", no control on the TV's room screen or the big screen

## The return format

At the end of the work, give the return in exactly this form:

```
Design return for tickets 266.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

Write `None` under a heading with nothing in it. Begin the return with the `Design return` line: no command such as `/request` or `/design-entry`, since a pasted command does not run.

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
