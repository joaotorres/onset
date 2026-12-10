Design return for tickets 193, 194.

## New tokens

None. Every color is an existing token: the level control uses the strong border (dark `gray-700` #374151, light `gray-300` #D1D5DB), body text (dark `gray-300` #D1D5DB, light `gray-700` #374151), the raised borderless hover fill the remove control already uses (dark `gray-800` #1F2937 with `gray-50`/white text, light `gray-200` #E5E7EB with `gray-900` text) and the shared focus ring (2px `blue-500` #3B82F6, offset 2px). The A bot choice reuses the mode toggle's track and selected-segment tokens.

## New components

- **Level control** (194): one button holding the bot's current level as a word (Easy, Medium or Hard), placed after the ✓ and before the remove control on each bot's pill or roster row. 1px strong border, no fill, body-color text, weight 600, `white-space: nowrap`, `flex: none` so it never shrinks (only the name truncates). States: at rest; hover (hover devices only): the raised borderless fill and primary text, border unchanged; keyboard focus: the 2px `blue-500` ring at 2px offset. No pressed, pending, disabled or error look. Never red or green. Accessible name "Change Easy bot to Medium"; stable `id` from the bot's id (`bot-level-<id>`). Sizes:
  - Big screen, small pill (20px names): 28px tall, 16px text, 9px side padding, radius 8
  - Big screen at 1920×1080 (30px names): 44px tall, 22px text, 14px side padding, radius 10, beside the 44×44 remove control
  - Host's player screen, portrait (16px names): 24px tall, 12px text, 6px side padding, radius 6
  - Landscape (15px names): 22px tall, 12px text, 5px side padding, radius 6
  - Computer (18px names, 36px rows): 32px tall, 14px text, 8px side padding, radius 8
- **A bot choice** (194): a fieldset with a visible legend "A bot" (14px/600, body color, 18px line, 6px above the track), then a four-segment radio group, No bot, Easy, Medium, Hard, in the mode toggle's track exactly (4px padding, 4px gap, 1px strong border, radius 14, 44px segments, 16px/600 labels, selected: dark `gray-700` #374151, light `gray-800` #1F2937, white text; unselected secondary text). Keyboard focus: the shared ring on the selected segment. No bot selected by default; submits `bot_level`, empty for No bot.
- **Settings menu, Name and colors link** (193): under Card colors, the menu's 14px gap, then a 1px divider (dark `gray-800` #1F2937, light `gray-200` #E5E7EB), 6px, then a 44px link row: "Name and colors", 15px/600, the link color (dark `blue-300` #93C5FD, light `blue-700` #1D4ED8), underlined 1px at a 4px offset as the account links are, 4px side padding, radius 8 for the focus ring. Keyboard focus: the shared ring. It is a link, not an option: no segment, no selected look.

## New or changed rules

- **Settings menu height**: 355px with the Name and colors link (290px without it, for a guest and on pages that do not carry the account links). It opens 8px under its button: on the landing (button 20px from the top) from 72px to 427px, on the join page (button 16px from the top) from 68px to 423px, so it opens fully below its button at 375×667 with 240px to spare. It opens over the account links on a phone, as before.
- **Landing, A bot placement**: directly under the mode toggle and before the two checkboxes, on both layouts. Phone order: the join form, the divider, the toggle, A bot, both checkboxes, Start a game. Each layout gains the legend (18 + 6px) and the 54px track plus the form gap.
- **Landing phone fit**: the content grows by 88px (78px for A bot plus the 10px form gap), from 660px to 748px of 667px: the page becomes 815px tall with the footer (755px column + 60px footer) and scrolls. Start a game stays on the first screen (it ends at about 587px, its sub-line at about 613px); the fanned figure drops below the 667px fold, and the footer follows it. Same for a guest and logged in.
- **Landing desktop fit**: the card grows by 92px (78px plus the 14px form gap), to about 577px of the 800px column; no scroll at 1280×860.
- **Host roster rows, portrait and landscape**: the gap between a row's parts goes from 8px (portrait) and 7px (landscape) to 6px, for every row, to give the bot's name back what the level control takes.
- **Level word beside the bot's name**: the level appears twice on a bot ("Easy bot", then Easy). They read as a label and its setting: the name says which bot it is, the bordered button says what a tap changes, and the button changes along with the name. On the big screen at 1280×720 the whole name shows: a pill is capped at 369px and the controls take about 210px, so "Medium bot 2" (about 125px at 20px) fits. On the host's phone and computer rosters the columns are 164px (portrait), 157px (landscape) and 216px (computer), so a bot's name truncates hard: about 40px is left for "Easy bot" in portrait (about 2 letters and the ellipsis), about 28px beside a Medium control (1 letter), and about 40 to 55px on the computer. The level stays readable in the control, the bot mark says it is a bot, and its color tells two bots of the same level apart. Only the name truncates, as the fit rules require. See Open questions.
- **Name and colors sub-line** ("With a name and a color, opening a room's link joins you straight in."): about 70 characters against the old 60, at 335px it still takes two lines, so the page's 684px fit is unchanged. This is estimated from character widths, not measured on a board.

## Decisions the spec does not cover

- The A bot legend is shown, not visually hidden as the mode toggle's is, since "Easy", "Medium" and "Hard" on their own do not say what they choose. Its words are the spec's name for the choice, "A bot"; a copy pass may prefer another label.
- None of the 193 items without a board showed a problem. The straight-in join goes from the link to the player screen with nothing new drawn; the creator skips the join page in the same way; a refused straight-in join shows today's prefilled join form. These pages are all unchanged.

## Open questions

- **Bot names on the host's phone and computer rosters.** With the level control as a word after the ✓, a bot's name keeps 1 to 3 letters plus the ellipsis in portrait and landscape, and a few more on the computer (Fit above). It is drawn that way, as the brief's row order and its "only a name truncates" rule set. If that reads too cramped once built, there are two fixes. The bot mark could go inside the level control: about 20px back, the button then showing the mark and the level. Or the roster rows could drop the ✓ on bots, which are always ready: about 17px back. Each changes an existing rule, so neither is drawn.

## Artboards added or changed

- `project/auto-menu-p-dark.dc.html`: landing, phone, dark, logged in (Your stats and Log out), settings menu open with Name and colors under Theme and Card colors; in a callout, the link at rest and focused in both themes and the menu as it opens on the join page in light (button 16px from the top). 1158×727. Added
- `project/lvl-landing-d-light.dc.html`: landing, desktop 1280×860, light, guest (Log in), A bot at Easy under the mode toggle; in a callout, No bot, Medium, Hard and keyboard focus in both themes. 2128×860. Added
- `project/lvl-landing-p-dark.dc.html`: landing, phone, dark, logged in, A bot at No bot, both checkboxes unchecked, the full 815px page. 375×815. Added
- `project/lvl-big-720-dark.dc.html`: big screen 1280×720, dark, Waiting, host, 8 long names with 3 bots (Easy bot, Medium bot 2, Hard bot), each bot pill with its level control and remove control, Add a bot disabled with Room full; in a callout, the level control at rest, hovered and focused in both themes and a bot pill at 1920×1080. 2048×720. Added
- `project/lvl-wait-p8-dark.dc.html`: host's player screen, Waiting, portrait 375×667, dark, 8 players with 3 bots, Medium bot 2's level control focused, Add a bot disabled with Room full, no scroll. Added
- `project/lvl-wait-l7-light.dc.html`: host's player screen, Waiting, landscape 667×375, light, 7 players with 2 bots, Add a bot enabled, no scroll; in a callout, the computer roster row (216px column, 36px rows) with the level control at rest, hovered and focused in both themes. 1367×375. Added
- `project/canvas.json`: title note `t193-194-lvl` ("21 · ...") at y 65470 and the six boards in one row at y 65750, appended to the order. Changed
