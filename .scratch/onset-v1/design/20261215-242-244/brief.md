Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v27, 2026-12-15.

# Design brief: tickets 242 (Win by 2) and 244 (the arrival outline's own color)

## Context

Onset is real-time multiplayer Set, played devices-first: each player plays on their own **player screen** (a phone or a computer) and a shared **big screen** (a TV or laptop the table can see) is optional. A room is created on the **landing**, where the host picks the game's mode, **Standard** or **First to 5**, and its options; everyone then waits on the **Waiting** screens until the ready vote starts play.

Who uses these screens: the host on the landing (phone or desktop), everyone in the room on the big screen's waiting hero and on their player screen's Waiting, and everyone during play on the board, where new cards arrive after each deal.

Glossary terms these screens show (GLOSSARY.md, quoted):

- **Player screen**: "One player's own view of a game, on a phone or a computer, from which they call SET!, pick cards and vote." Avoid: Controller, phone, remote
- **Big screen**: "An optional shared display of a game, such as a TV or laptop the whole table can see. It is not a player." Avoid: Board, TV, host screen
- **Board**: "The face-up cards in play, 12 to 18 of them." Avoid: Table, grid
- **Win by 2**: "A game option for First to 5, chosen when a room is created, under which reaching 5 points wins only with a lead of at least 2 points over every other player, so a close game goes on past 5. It belongs to the First to 5 mode and is separate from Hide scores and Deck levels." Avoid: Deuce, tiebreak, overtime
- **Found Set**: "A correct claim's three cards, which stay on the board bordered green for 3 seconds, the board frozen, so the whole room sees the Set. Then they leave the board, and the deal puts a new card into each of their slots, where the deck and the 12-card refill allow (none on a 15 or 18-card board, where their slots close up)." Avoid: Found-set banner, flash
- Hide scores and Deck levels are the room's two other game options; the A bot choice adds a bot from the landing.

## What to design

Six boards, one screen in one state at one width each. Name them as below; each is self-contained and imported by none, as every board since v19.

Ticket 242, Win by 2 (four boards):

1. `win-landing-d-light`: the landing, desktop, 1280×860, light, guest. First to 5 selected and the **Win by 2 points** checkbox checked; A bot No bot; Hide scores and Deck levels unchecked. A callout beside the frame: the Win by 2 row unchecked, checked and with keyboard focus in both themes, and the actions card with Standard selected, where the row does not show.
2. `win-landing-p-dark`: the landing, phone, 375 wide, dark, logged in, the whole page as tall as it runs (the latest phone board is 375×815). First to 5 selected, Win by 2 checked, both other checkboxes checked: the tallest form. Show where Start a game and its sub-line end against the 667px first screen.
3. `win-big-wait720-dark`: the big screen, waiting, 1280×720, dark, 8 players with 20-character names, 3 of them bots, a First to 5 room with Hide scores, Deck levels and Win by 2 all on: three option lines in the hero. 1280×720 is the tightest named window (see the Fit arithmetic below). Give the arithmetic for 1280×800, 1366×768 and 1920×1080 and for the small windows in the return, derived, not drawn.
4. `win-wait-p8-light`: the player screen, Waiting, portrait 375×667, light, the host, 8 players with 3 bots, voted, add-bot control disabled with "Room full", all three options on: three lines under "You're in". Give landscape 667×375 and computer 1024×640 in the return, derived, not drawn.

States for 242: the checkbox unchecked (default), checked, focused, and absent with Standard (board 1's callout); the landing logged in with the last options restored looks the same as a guest who set them (board 2); the waiting hero and the player Waiting with three option lines (boards 3 and 4). With one or two option lines the screens are as built, plus the Win by 2 line where it is one of them: say in the return how one and two lines with Win by 2 among them sit, derived. The checkbox has no loading, empty or error state of its own: the form's Start a game keeps its pending look (Tap feedback below) and "Room not found" belongs to the join form.

Ticket 244, the arrival outline's own color (two boards):

5. `arrive-p8-dark`: the player screen, portrait 375×667, dark, 8 players, 12 cards, idle right after a found Set's deal: three new cards wearing the arrival outline in its new color, one of them also a pick of another player's claim started since (the outline and the yellow border stacked on one card, as `result-p-mine-light` draws for green). A callout, the reference sheet that replaces the one on `result-big-correct-light` for the outline: the new outline beside the yellow, green and red claim borders, the blue focus outline and the light card edge, at the four sizes of the Claim border table (big screen, computer, phone portrait, phone landscape), in both themes and both card palettes (Classic and Color-blind), with and without a claim border on the same card, with the measured ratios: the outline against the page in each theme (3:1 or more), against each claim border color and against `blue-500`.
6. `arrive-big-light`: the big screen, playing, 1280×800, light, 8 players, 12 cards, right after a No Set draw's deal on a 15-card board (three new cards at the end with the outline) or after a found Set's deal (three new cards in the found Set's slots): pick the one that shows the outline best, and say which. The empty band text in the band.

States for 244: the outline's 3 seconds hold 1.5s and fade by 3s as before, so the boards draw it at full color; say in the return how it looks at the fade's midpoint if that matters for telling it apart. Under reduced motion the fade stays (SPEC below). No loading, empty or error state.

No Favicon board: DESIGN has no `## Favicon` section saying "Not designed yet."

Start from the latest boards for each screen: `lvl-landing-d-light`, `lvl-landing-p-dark` and `deck-landing-d-light` for the landing; `cog-big-wait720-dark`, `lvl-big-720-dark` and `deck-big-waiting-light` for the big screen waiting; `top-wait-p8-dark`, `roster-wait-p8-dark` and `top-wait-l7-light` for the player Waiting; `top-play-p8-dark`, `result-p-mine-light`, `result-l-other-light` and `result-big-correct-light` for play and the outline. Where those boards and the built app differ outside what this brief touches (pressed and pending looks, measured heights, the settings button's place, the roster), the code is the truth for those parts.

## Spec facts, per screen

### Landing (boards 1 and 2)

From SPEC "8. Landing (`/`)":

> One page for phones and desktops, split at `lg:` (1024px and up): the actions card is 448px wide, and the brand column needs that much room for the wordmark and the fanned cards. Below `lg:` the phone layout stacks, tablets included.

> A two-option toggle, **Standard** (selected by default) and **First to 5**, above one **Start a game** button with the sub-line "Play from this screen, then invite the others". Both sit in one form, with no JS: the toggle submits `mode` (`quick` for First to 5).

> **Win by 2 points**: a checkbox that belongs to First to 5, unchecked by default, inside the same form: it submits `win_by_two` (`1` when checked), which the server takes only with First to 5 (§5). It shows only while First to 5 is selected, with no JS (a CSS `:has()` on the checked radio), since it means nothing in a Standard game. A room created with it needs a 2-point lead to win (Win by 2). Its look, and where it sits by the toggle on phones and desktops, come from the design pass.

> **Hide scores until the end**: one checkbox under the toggle, unchecked by default, inside the same form (no JS) [...] It works with both modes.

> **Show the deck as levels**: a second checkbox right under Hide scores, unchecked by default, in the same form (no JS) [...] It works with both modes and with Hide scores, each of the three options on its own.

> **A bot**: a choice of **No bot** (selected by default), **Easy**, **Medium** or **Hard**, in the same form (no JS) [...] Its look, and where it sits among the toggle and the two checkboxes on phones and desktops, come from the design pass.

> **A logged-in player's last choices**: for a logged-in browser whose User has started a room before, the toggle, Win by 2, the two checkboxes and the bot choice come set as that User last started one, in place of the defaults above (Accounts, Last game options). A guest, and a User who has never started a room, get the defaults.

> On phones the join form comes first, since joining is what phones come here for.

From SPEC "Win by 2", The choice:

> the landing's **Win by 2 points** checkbox, shown only while First to 5 is selected (§8, Landing). It is stored on the room as `Game#win_by_two` (§4), fixed for its life, and true only in a `quick` room: the server ignores it with Standard. Play again keeps it. It is independent of Hide scores, Deck levels and the bot choice, any mix allowed.

From SPEC "Accounts, Last game options", Where they show:

> the landing's form (§8 Landing), its toggle, Win by 2, two checkboxes and bot choice set to them for that User. The player may change any of them before **Start a game**, and that room's options become the new last ones. The landing brought back by a refused create shows them too. Nothing says the choices were remembered

From SPEC "Shared: 8. Views & UX", Tap feedback:

> **Pressed**: [...] the landing's mode toggle, checkboxes and bot choice [...]

> Nor do a form's choices (the landing's mode toggle, checkboxes and bot choice, the color swatches of the join page and the name and colors page): the form's submit takes it

So the checkbox takes the pressed look only, no pending look; Start a game takes the pending look.

### Big screen, waiting (board 3)

From SPEC "8. Big screen (`/games/:code`)", Waiting:

> In a Hide scores room the hero also says "Scores are hidden until the game ends" (Hide scores), where the design pass puts it within the Fit rules below. In a Deck levels room it also says "The deck shows as beginning, middle or end" (Deck levels), placed the same way. In a Win by 2 room it also says "First to 5, and a win needs a 2-point lead" (Win by 2), placed the same way; a room may carry all three option lines. The hero's text wraps or shrinks the same way: a room with no game option keeps the hero's text as it is, and only a room with an option line steps its text lines down to make room for it, on 1280×800 and shorter windows (the design system's Screens > Big screen).

From the same section, Fit:

> with up to 8 players, their names up to the 20 characters a name may have (§4), the play area keeps everything inside its own box, under the top padding and above the announcement band, waiting and ended alike, on every window from 1280×720 up (1280×720, 1366×768, 1280×800, 1440×900 and 1280×1024 among them, as at 1920×1080), at every height between those too. On a shorter window the join hero (the QR on its tile, the **Join from this computer →** link, the hero text and the room code), the player pills and `#start_button` [...] shrink with the window's height, the code choosing the sizes; at 1280×800 the hero takes the design system's 1280×800 board sizes where they fit (an 80px room code, 24px and 20px hero text, 24px pills with 16px dots for rooms of up to 6, an 80px Start game). The QR is never under 160px, so a phone still scans it [...]

> Where the hero's height steps would leave the pills too little room between the named windows, the code moves the hero's and the pills' steps, keeping the sizes this bullet and the design system name at the named windows.

From the same section, Small windows:

> Every part the bullets above name stays, in every state: [...] the waiting hero with its QR, the **Join from this computer →** link and the option lines [...] What holds everywhere still holds here, with 8 players of 20-character names and 18 cards, waiting, playing and ended: no page scroll [...] no line breaks inside a word [...]

From SPEC "Win by 2", Telling the players:

> the big screen's waiting hero and the player screen's Waiting screen say "First to 5, and a win needs a 2-point lead" (§8), after the Hide scores and Deck levels lines when those show. [...] Once play starts nothing extra is said: no band panel, no sentence, no mark on the scoreboard. In a Hide scores room the rule holds with the lead unseen (Hide scores). Where the line sits and how it fits comes from the design pass, within the screens' no-scroll and Fit rules (§8), and never moves SET!, the pill slot or the board.

The Fit arithmetic to solve (from DESIGN Screens > Big screen, Fit, two option lines, quoted under Design rules): each option line costs 30px of the text column at 16px on 22px with 8px between. A third line makes the text column 264px against the QR column's 224px at 1280×720, so the hero grows 40px where it had 4px spare: 36px over. At 1280×800 it makes 280px against 240px, 30px more than 250px, where it had 28px spare: 2px over. At 1920×1080 (24px lines, 40px each) it makes 384px against the QR column's 384px: no cost. Find the room within the rules above (the QR never under 160px, no part leaving the play area) and say what moved.

### Player screen, Waiting (board 4)

From SPEC "8. Player screen (`/games/:code/controller`)", state 1 Waiting:

> "You're in", the roster with "you" and ✓ marks, then **I'm ready** (the ready vote, §5 `POST /games/:code/ready`). Once voted: "Ready ✓ · waiting for n more", n counting people only, since a bot is always ready. In a Hide scores room the screen also says "Scores are hidden until the game ends" (Hide scores). In a Deck levels room it also says "The deck shows as beginning, middle or end" (Deck levels). In a Win by 2 room it also says "First to 5, and a win needs a 2-point lead" (Win by 2).

> Where the window has no room for every row beside the rest of the waiting screen, the roster scrolls inside itself, never the page, as the game over standings do; the rows scroll, while "You're in", the add-bot control, the invite and I'm ready stay on screen.

> With 8 players and the invite, and on the host's screen the add-bot control, the level controls and the remove controls, there is no page scroll at 375×667 portrait, 667×375 landscape and 1024×640, the roster scrolling inside itself where its 8 rows do not fit (the roster, above). [...] The exact layout, at which windows the roster scrolls and from which height the QR shows, come from the design pass.

From SPEC "Shared: 8. Views & UX", Announcements: the waiting room reads "3 players in the room" or, once voted, "Ready, waiting for 2 more"; the option lines are page text, not announced.

### Player screen and big screen, the arrival outline (boards 5 and 6)

From SPEC "§11. Selection submission UX (decision)", The result on the board, Arrival outline:

> **Arrival outline** (ticket 244). The cards a deal brings, after a found Set and after a No Set draw alike (`Game#last_dealt`), wear the arrival outline on the big screen and every player screen for 3 seconds from the deal (§10 `animate-arrive`), its form and timing as before. Its color is its own: a found Set's three cards wear the green border right before the new cards take their slots, so a green outline made the new cards read as one more found Set. It is none of the claim borders' yellow, green or red, nor any other color the meaning table gives a meaning (§10 Visual system), and it holds at least 3:1 against the page in both themes, as the green did. The shade, in each theme, comes from the design pass. History: until ticket 244 the outline was green (`green-400`, `green-600` in light), told apart from the green result border only by its form and its time

From the same section, Found Set (green):

> The three cards stay on the board with the green border for the 3 seconds, the board frozen, and then the deal replaces them in their own slots, no other card moving (§2 Round flow); the new cards get the arrival outline, for 3 seconds from the deal (Arrival outline, below). On a 15 or 18-card board the three cards go with no replacements, at the same moment.

From SPEC "Shared: 10. Cards and visual system", Palette:

> A claim's picks wear a **yellow border** on every screen while the claim runs, the claimer's own included, then the claim's result as a **green border** (a found Set) or a **red border** (a wrong claim, a time's up) on the same cards (§11, The result on the board). The borders' form, and how each reads apart from the others, the arrival outline (in a color of its own, §11, The result on the board, Arrival outline) and the card's edge, in both themes and both card palettes, come from the design pass.

From the same section, Visual system:

> `animate-arrive`: the arrival outline, in its own color (§11, The result on the board, Arrival outline; green until ticket 244), that holds 1.5s and fades by 3s. Cards dealt by the last replace (`Game#last_dealt`), on the big screen and the player screen board.

The meaning table, quoted whole, since the new color must be none of these:

> | Color | Meaning |
> |---|---|
> | blue-600 | SET! and primary actions |
> | violet-600 | quick game |
> | yellow-400 | a claim in progress (scoreboard entries, the claimer's own claim bar on their player screen, the border on a claim's picks on every screen). The call's announcement to everyone else, the big screen's Claiming panel and the other players' status panel and SET! ring, shows in the caller's player color instead (below) |
> | purple | No Set. It used to be red; red now only means wrong, locked or Delete account |
> | red | wrong claim (its picks' border too), timeout, lockout, and Delete account, the one destructive action [...] |
> | green | ready, correct (a found Set's border too), start, play again (`green-700` for white text; `green-600` is only about 3.3:1) |

> A card just dealt wears the arrival outline in a color of its own, none of those above, so new cards never read as a found Set (§11, The result on the board, Arrival outline; ticket 244).

> Player colors are the 8 presets in `Player::PRESET_COLORS`, deliberately apart from both card palettes (Palette above). They show as dots, the player screen's top border strip, podium bars and the call's announcement, the big screen's Claiming panel and the other players' status panel and SET! ring (§8).

From the same section, Themes, Same in both themes: "what each color means (the meaning table above; the light theme may use other shades of the same color for contrast)".

From SPEC "Shared: 8. Views & UX", Reduced motion:

> Fades that only change a colour or an opacity move nothing and stay: the arrival outline (`animate-arrive`) and the found-set panel's fade (`.found-set-flash`, §10 Visual system).

From SPEC "Shared: 10", Visual system, Animations keep their clock (ticket 191): the outline runs from the deal (`Game#last_dealt_at`), a redraw picking it up where it was. Nothing for the boards to draw.

Ticket 244's triage adds: the color must also read apart from the blue keyboard focus outline (`blue-500`), which sits on the claimer's own cards. Its Decided lines: only the color changes, the 3px form, the 1.5s hold, the 3s fade and the green found border stay; the color covers every arrival outline, big screen and every player layout, both themes and both palettes, after a No Set draw as after a found Set.

Note: SPEC "8. Big screen", Playing, still says "Cards dealt by the last replace get a green outline that fades over 3s." That line predates ticket 244; §10 and §11 above decide the color.

## Design rules, quoted verbatim from docs/design-system.md

### Shared: Tokens

> | `--animate-arrive` | `arrive 3s ease-out forwards`, green-400 outline to transparent from 50% | Cards dealt by the last replace |

### Shared: Themes (v6), rows

> | Claim border (v19, was the v12 pick ring) | two parts on the card's wrapper: the theme's page color, then `yellow-400` (picks), `green-500` (found) or `red-500` (miss); widths in Components > Claim border | the same, in `gray-50` and `yellow-700`, `green-700` or `red-600` |
> | Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |
> | Arrive outline, 3px | `green-400` | `green-600` (3.15:1) |
> | Card wrapper edge | none | `0 0 0 1px #D1D5DB, 0 1px 3px rgba(3, 7, 18, 0.12)`; v19: dropped on a card wearing a claim border, whose gap covers it |

### Shared: Rules added in v13

> - The big screen's waiting hero at 1280×800 and shorter windows, in a room with an option line (Hide scores, and Deck levels since v14): the hero's text lines after the code (the rules line and each option line) take 16px on a 22px line, in place of 20px on 28px for the rules line alone. The hero's height, the room code (80px), the QR (176px), the pills (24px text for rooms of up to 6, 20px for 7 or 8) and Start game (80px) do not change. At 1920×1080 the lines keep their 24px sizes (not drawn). A room without an option line keeps the built hero
> - The Landing's checkbox sits between the mode toggle and Start a game in the one form, in the same order on the phone (the join form, the divider, the toggle, the checkbox, Start a game); the Deck levels checkbox of v14 is the second row of the same kind directly under it (Screens > Landing)

### Shared: Rules added in v14

> - The landing's checkbox pair: Hide scores first, Deck levels directly under it, both between the mode toggle and Start a game on both layouts; phone order: the join form, the divider, the toggle, both checkboxes, Start a game. v20: the A bot choice comes between the toggle and the checkboxes (Shared: Rules added in v20)
> - Waiting lines: with both options on, "Scores are hidden until the game ends" comes first and "The deck shows as beginning, middle or end" under it, the order of the landing's checkboxes. With one option on, its line alone, as v13 draws Hide scores. Both lines share the size, weight and color of the screen's option lines (Shared: Rules added in v13)
> - Player screen Waiting, portrait, two lines: a two-line subtitle under "You're in", 4px under the title, 2px between the lines; the body gap steps from 14px to 12px, so the body is 549px of 553px (4px spare). With one line the gap stays 14px
> - Not drawn, derived (arithmetic in Screens): the Waiting screens in landscape and computer keep both lines inside their no-scroll rules; the big screen's 1280×720 hero takes two option lines with 4px spare; at 1920×1080 the hero keeps its height

### Shared: Rules added in v19

> - The words carry the call: the band, the status slot and the Locked tag say whether it is a call, a find or a miss, so color is never the only sign. Yellow, green and red also differ in lightness (dark 13.2, 8.8 and 5.4:1 on the page)
> - The green border and the green arrival outline (1.31:1 apart in dark, 1.52:1 in light) are told apart by form and by time: the border stands off the card past a page-colored gap, the outline touches the card; the border holds solid for the 5 seconds and leaves with its cards, the outline comes on the new cards at the deal and fades over 3 seconds
> - With the arrival outline on the same card, from the card out: 3px arrival, `k` px of page, `w` px of border (as the v12 pick ring stacked)
> - Light: a bordered card drops the 1px `gray-300` edge and the soft shadow; the gap covers them
> - Keyboard focus on a bordered card: the 2px `blue-500` outline at `outline-offset: k + w + 1` (4px on phones, 6px on computer), outside the border; cards with no border keep the 2px offset
> - Big screen at 1280×800 with 15 cards: 40px padding, the 416px rail, a 744px play area, 5 columns of 106×148 cards with a 24px gap, the 36px deck line, the 144px band; the borders keep the big screen's `k` 3 and `w` 6 (`result-big-timeup-dark`)

### Shared: Rules added in v20

> - The landing's A bot choice (Components > A bot choice) sits directly under the mode toggle and before the two checkboxes, on both layouts. Phone order: the join form, the divider, the toggle, A bot, both checkboxes, Start a game. It replaces the v14 phone order
> - The landing phone is taller than the window: the content goes from 660px to 748px of 667px as drawn (the choice's 78px and the 10px form gap; the build measured 703px before it, Open questions, Answered by build 165), the page 815px with the footer, guest and logged in alike, so it scrolls. Start a game and its sub-line stay on the first screen; the fanned cards, their caption and the footer fall below it. This ends v18's "back to 660px of 667px" for the phone. The desktop card grows 92px to about 577px of the 800px column, with no scroll

### Shared: Rules added in v23

> - The roster list is `flex: 0 1 auto; min-height: 0; overflow-y: auto`: it shrinks and scrolls inside itself where the rows do not fit, so "You're in", the option lines, the add-bot row, the invite and I'm ready stay on screen. [...]
> - What shows without scrolling, 8 players: portrait 375×667 about 5 rows with one option line, landscape 667×375 about 4.5, computer 1024×640 about 5, 1024×720 about 7, 1280×800 all 8

### Shared: Rules added in v25

> - Wide, Waiting: the add-bot tile's three 22px buttons need the full 416px, so the tile sits under the button at full width and the rail starts 72px lower (56 + 16). Fit (window height less 80): 626 of 640 at 1280×720 (14 spare), 626 of 688 at 1366×768, 710 of 720 at 1280×800 (10 spare), 710 of 820 at 1440×900, 912 of 944 at 1280×1024, 912 of 1000 at 1920×1080. Playing and ended keep 550, 654 and 856 as before. Not taken: the button above the rail in every state, which fails 1280×800 playing by 2px
> - Pressed only, no pending look: Submit (its own Submitted look and freeze stand), a card during your own claim, Copy link, Show QR, the QR sheet's Done (it closes the sheet with no request), and every choice: the landing's mode toggle and A bot choice, the settings menu's segments, the checkboxes, the settings button, the menu's close button, the join page's and the name and colors page's swatches. [...]

### Shared: Rules added in v26

> - The selected segment in dark is `gray-500` (`#6B7280`), was `gray-700` (1.95:1 and 1.72:1 on its tracks): 4.16:1 on the `gray-950` track, 3.67:1 on the `gray-900` track, white label 4.83:1. [...] It holds for every segmented control: the landing mode toggle's Standard, the A bot choice and the settings menu's Theme and Card colors. First to 5 stays `violet-600`

### Components > Landing mode toggle

> - Landing mode toggle (v2): two radios styled as a segmented control inside the Start a game form, on a `gray-950` (desktop) or `gray-900` (phone) track with a `gray-700` border. Selected Standard `gray-500` (v26, was `gray-700`), selected First to 5 `violet-600`, unselected `gray-400` text on transparent. Light (v6): the segmented control rows of Shared: Themes (v6); First to 5 stays `violet-600`

### Components > A bot choice

> - Height: 78px (18 + 6 + 54), plus the form gap (14px desktop, 10px phone)

### Components > Hide scores checkbox

> - Hide scores checkbox (v13, ticket 109): "Hide scores until the end", a native checkbox in the Start a game form between the mode toggle and Start a game, unchecked by default, submitting `hide_scores` (SPEC §8 Landing). A 44px row, the whole row the target; 24px box, radius 6, 2px edge; 12px from the box to the 16px label (weight 500, primary text: 16.98:1 dark, 17.74:1 light); 4px inset on both sides, so the box lines up under the toggle's rounded edge. 14px gaps around it on desktop, 10px on the phone, as the form's. Looks, in both themes:
>   - Unchecked: edge `gray-500` on the input fill (dark `gray-950`, light white). Dark 3.67:1 on the `gray-900` card and 4.16:1 on its own fill (on the phone page: 4.16:1 on `gray-950`, 3.67:1 on its `gray-900` fill); light 4.84:1 on white and on the card (4.63:1 on the `gray-50` phone page). The field border at rest of Shared: Rules added in v7
>   - Checked: `blue-600` fill and edge with a white check (16px, 3.5px stroke): the edge 3.43:1 on the dark card (3.90:1 on the dark phone page), 5.17:1 on white (4.95:1 on the light phone page); the white check on the fill 5.17:1. `blue-600`, the one accent of the form; First to 5 keeps `violet-600` for the mode only
>   - Keyboard focus: the focus outline, 2px `blue-500` at 2px offset, around the box (4.83:1 on `gray-900`, 5.48:1 on `gray-950`, 3.68:1 on white, 3.52:1 on `gray-50`); checked takes the same ring

### Components > Deck levels checkbox

> - Deck levels checkbox (v14, ticket 110): "Show the deck as levels", the second row of the Start a game form, directly under the Hide scores checkbox and before Start a game, unchecked by default, submitting `deck_levels=1` (SPEC §8 Landing). The label is SPEC's own phrase: a verb phrase like "Hide scores until the end", so the pair reads as two options of one kind, and it says what the room does, not what the game is. The v13 checkbox in every respect (Components > Hide scores checkbox): [...] 14px gap above it on desktop, 10px on the phone.

### Components > Hide scores line

> - Hide scores line (v13, ticket 109): "Scores are hidden until the game ends" with the same eye-off mark beside it (SPEC §8 Big screen, Waiting; Player screen, Waiting)
>   - Big screen waiting hero: 16px on a 22px line, semibold, primary text, an 18px mark, the last line of the text column beside the QR, under the rules line. At 1280×800 the text column is 220px against the QR column's 240px, so one line costs no height: the hero keeps its 514px of the 552px play area, 38px for the pills. The cost is the rules line stepping from 20px to 16px in a room with an option line (Shared: Rules added in v13). Room code and QR do not change
>   - Player screen Waiting, portrait: 13px on an 18px line, weight 500, body text (`gray-300` dark, `gray-700` light), a 14px mark, 4px under "You're in" as a subtitle of the title, not a flex child of its own, so the header, the invite and the "I'm ready" slot stay fixed. Landscape and computer: the same subtitle at 12px on 16px and 16px on 22px (derived; fit in Screens > Player screen, Waiting)

### Components > Deck waiting line

> - Deck waiting line (v14, ticket 110): "The deck shows as beginning, middle or end" with the marker in its scale form as its mark: three hollow steps, no lit one, edge and fill in the line's own text color, so it reads at the text's 4.5:1 and implies no level. The Hide scores line's counterpart (Components > Hide scores line): same size, weight and color, the mark where the eye-off mark is
>   - Big screen hero: 16px on a 22px line, semibold, primary text, an 18px mark (bars 4px wide, 2px apart, 8, 13 and 18px tall, 1.5px edge). Under the Hide scores line when both are on
>   - Player screen Waiting, portrait: 13px on an 18px line, weight 500, body text (dark `gray-300` 13.66:1, light `gray-700` 9.86:1), a 14px mark (bars 4px, 2px apart, 6, 10 and 14px tall). A subtitle under "You're in" like the Hide scores line, 2px under it when both are on. Landscape 12px on 16px and computer 16px on 22px, derived

### Components > Claim border (the parts on the arrival outline)

> - Claim border (v19, ticket 185; the v12 pick ring of tickets 104 and 105, recolored): [...] Two `box-shadow` spreads on the card's wrapper, so it follows the wrapper's corner radius (radius plus spread) and the card, its shapes, its colors and its size are never touched and the board never moves. Top first: `0 0 0 {k}px <page>, 0 0 0 {k+w}px <border>` [...] Reference sheet: the callout on `result-big-correct-light` (the three borders at four sizes, both themes and palettes, with and without the arrival outline, the light edge, focus and the ratios)

>   | Place | Card | Gap between cards | `k` (gap) | `w` (ring) | Reaches from the card | Half the gap |
>   |---|---|---|---|---|---|---|
>   | Big screen | 171×240 | 24px | 3px | 6px | 9px | 12px |
>   | Computer player screen | 106×148 | 12px | 2px | 3px | 5px | 6px |
>   | Phone portrait | 54×76 | 5px | 1px | 2px | 3px | 2.5px |
>   | Phone landscape | 55×77 | 5px | 1px | 2px | 3px | 2.5px |

>   - Green arrival outline (3px): stays against the card, as built, and the border goes outside it past the same gap, from the card out: 3px `green-400` (`green-600` light), `k` px of page, `w` px of border. The border is at `k` from the card with no outline and at `3 + k` while the outline shows (the 3-second window), and steps inward 3px when the outline ends, already invisible. On a phone that reaches 3.5px over the neighbor's edge, only while the outline shows. Drawn on `result-p-mine-light` and `result-l-other-light` (a pick dealt in the last replace) and on the reference sheet
>   - Green border against the green arrival outline: 1.31:1 apart in dark, 1.52:1 in light, so they are told apart by form and time, not color (Shared: Rules added in v19). After a found Set the green border leaves with its cards at the deal and the outline comes on the new ones, so on one slot they follow each other, never together

### Screens > Landing

> - A bot (v20, ticket 194; Components > A bot choice): directly under the mode toggle, before Hide scores, on both layouts; phone order: the join form, the divider, the toggle, A bot, both checkboxes, Start a game. Phone: the content goes from 660px to 748px of 667px (78px and the 10px gap), the page 815px with the footer (755px column, 60px footer), guest and logged in alike, so it scrolls: Start a game ends about 587px and its sub-line about 613px, both on the first screen, and the fanned cards, their caption and the footer fall below it. The build measured 703px before this (Open questions), so built it is about 791px and Start a game ends about 630px, still on the first screen. With "Room not found" or the deleting notice it grows by their height, as before. Desktop: the card grows 92px (78 + 14) to about 577px of the 800px column; the brand column, the account links and the settings button do not move; no scroll at 1280×860.

So a Win by 2 row costs 44px plus the form gap (58px desktop, 54px phone): built, Start a game would end about 684px on the phone, past the 667px first screen. Say where it lands and whether that holds v20's "Start a game and its sub-line stay on the first screen", or what gives instead.

### Screens > Big screen

> - Big screen, Fit, two option lines (v14; the first board is drawn, the rest derived). Rules line and both option lines at 16px on 22px with 8px between them. 1280×800 (drawn): the text column is 220 + 30 = 250px against the QR column's 240px, so the hero is 250px (240px with one line): 250 + 20 + 20 + 80 Start game = 370px plus the pills' 154px, 524px of the 552px play area, 28px spare. None of the three lines wraps (the option lines are about 333px and 375px, the rules line about 447px, of a 496px column); if the rules line wrapped, the column would be 272px and the spare 6px. 1280×720: the text column is 64 (scan line, two lines) + 76 (code 64px and its 12px margin) + 34 (rules line) + 30 + 30 = 234px against the QR column's 224px, so the hero grows 10px: 234 + 8 + 154 + 8 + 64 = 468px of 472px, 4px spare, with no room for the rules line to wrap (it measures about 447px of a 512px column, so it does not); with one option line the text column is 204px, no cost. 1920×1080 (24px lines): the text column is 36 + 172 + 56 + 2 × (8 + 32) = 344px, under the QR column's 384px, so the hero keeps its height and the pills their 236px block, 40px spare; the longer line is about 525px of a 992px column

### Screens > Player screen, Waiting

> - Player screen Waiting, Deck levels (v14, ticket 110): [...] Derived, not drawn: landscape (from `bot-waiting-l7-dark`) has 43px free in the 345px column, the first line costs 20px (4 + 16) and the second 18px (2 + 16), so 5px spare (3px with a 4px gap between the lines), each line one line of about 275px of 327px; computer (from `bot-waiting-c7-light`) has 54px free in the 416px panel, the first line costs 28px (6 + 22) and the second 24px (2 + 22), so 2px spare, one line each of about 358px of 454px, the thinnest margin of any screen: a build must add no pixel to that column. A third line on any Waiting screen would not fit
> - Waiting in one numbered column (v23, [...]): [...] The fit budgets above (v13, v14, v21) no longer bind the roster: the list takes what the fixed parts leave, about 5 rows in portrait 375×667 with one option line, 4.5 in landscape 667×375, 5 at 1024×640, 7 at 1024×720 and all 8 at 1280×800.

v14's "A third line on any Waiting screen would not fit" predates v23's scrolling roster: a third line now takes its height from the roster's visible rows. Say how many rows stay visible in each layout with three lines.

### Open questions (the arrival outline)

> - The arrival outline and the claim border (ticket 104, still so in v19): `animate-arrive` fades to transparent and holds (`forwards`), so its class may stay on a card after the 3 seconds. The border's extra 3px past the outline must end with the animation, not with the class's removal, or a card dealt earlier keeps a border 3px further out. A build detail (Components > Claim border)

No `Changed since the boards` part: the handoff doc's handed-off version is v27, the design system's version.

## Decisions for you

The spec leaves these to the design pass; settle each and record it in the return:

- Where the Win by 2 row sits by the First to 5 toggle (ticket 242 asks "by the First to 5 toggle"), and whether it is the checkbox of v13 in every respect or marks its tie to First to 5 (an indent, a violet touch, which must not take the meaning of `violet-600` beyond "quick game")
- The Win by 2 waiting line's mark, if any, beside "First to 5, and a win needs a 2-point lead", as the eye-off mark and the deck marker sit beside the other two lines
- How the big screen hero takes three option lines at 1280×720 and 1280×800 within Fit
- The arrival outline's shade in dark and in light, with its ratios against the page, the three claim border colors, `blue-500` and the card face

## Boundaries

Change no existing board unless this brief names it: this brief names none to change. Add the six boards above only; they win over the older boards for the Win by 2 row, the three-option waiting lines and the arrival outline's color, and for nothing else. Leave the `exploring` boards (`rank-*`, `seg-*`, `cb-palette-sheet`, `cb-play-p8-light`, `forfeit-*`) as they are. For a built screen, the code is the truth for every part this brief does not touch.

## The return

When the design is done, return exactly this, beginning with the `Design return` line (no command such as `/request` or `/design-entry` before it: a pasted command does not run), and write `None` under any heading with nothing in it:

```
Design return for tickets 242, 244.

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
