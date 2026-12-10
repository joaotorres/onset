Design return for tickets 199.

## New tokens

None. The level meter uses existing grays: dark filled bars gray-300 #D1D5DB and empty bars gray-600 #4B5563 (about 5.1:1 between them); light filled gray-700 #374151 and empty gray-400 #9CA3AF (about 4.0:1). On hover the filled bars take primary text (#F9FAFB dark, #111827 light).

## New components

- **Level control, roster variant (level meter).** On the host's player-screen roster the level control is a square button holding a three-bar rising meter instead of the word. Filled bars give the level: Easy 1, Medium 2, Hard 3. Its accessible name is unchanged ("Change Medium bot 2 to Hard"), as is its stable id `bot-level-<id>`, and clicking still cycles the level as before.
  - Portrait and landscape: 24×24 box, radius 6, 16px meter.
  - Computer: 32×32 box, radius 8, 20px meter.
  - Border and rest fill as the word control had them.
  - Hover (hover devices only): the box fills with raised borderless (dark #1F2937, light #E5E7EB) and the filled bars go to primary text. Border unchanged.
  - Focus: the 2px #3B82F6 outline at 2px offset.
  - Meter drawing: a 24-unit viewBox with three rounded bars, each 4.5 wide with rx 1, bottoms aligned at 21. Their x and height are 3/7, 9.75/12 and 16.5/17.

## New or changed rules

- On the host's player-screen roster the level control shows the level as the meter, not the word. The big screen keeps the word label as it is (out of scope for 199). The level still shows twice on a bot row: in the bot's name ("Medium bot 2") and in the meter.
- Gap between a row's parts on the host's roster:
  - portrait and landscape: 6px becomes 4px
  - computer: 10px becomes 8px, on every row, a person's included
- Remove control margins on the host's roster:
  - portrait: `0 -7px 0 -4px`
  - landscape: `0 -6px 0 -4px`
  - computer: unchanged at `0 -8px 0 -4px`
- Row heights are unchanged in every layout, so the no-scroll budgets hold: portrait with Deck levels 4px spare, landscape 5px, computer 2px. The landscape control grows from 22 to 24 tall inside the existing row, to meet the 24px target size.
- Name room this gives, estimated:
  - portrait: about 65px, was about 40 (28 beside Medium)
  - landscape: about 63px
  - computer: about 80px, was 40 to 55
  - "Easy bot" and "Hard bot" show whole. "Medium bot 2" still truncates but keeps its level word ("Medium…").

## Decisions the spec does not cover

- The spec's "one button showing the bot's level, Easy, Medium or Hard" is read as met by the meter: the button shows the level visually, and its accessible name gives the word. If triage reads the spec as requiring the visible word, the alternative within the spec is a shorter word label, which frees far less room. Proposed spec wording if needed: "one button showing the bot's level as a three-bar meter (Easy 1, Medium 2, Hard 3), named by the level for assistive tech".
- Options passed over, so the spec's sentences hold unchanged:
  - Dropping the ✓ on bot rows: about 17px more, but it changes "Bots sit in the roster with their bot mark and ✓". See Open questions.
  - The bot mark inside the level control: about 20px more, but it changes the "beside the name" sentences.
  - Controls on a line of their own: breaks the height budgets.
  - A shorter word label: little room gained.

## Open questions

- Should bot rows drop the ✓ (a bot is always ready) for about 17px more name room? That needs a spec change to "Bots sit in the roster with their bot mark and ✓". The drawing keeps the ✓.

## Artboards added or changed

- `name-wait-p8-dark.dc.html` (added): waiting, portrait 375×667, dark, host. 8 players with 3 bots, Room full, I'm ready, the meter level control on each bot, Medium bot 2's focused. Beside it, a callout with Dark and Light rows for Easy, Medium bot 2 and Hard, each at rest and focused.
- `name-wait-l7-light.dc.html` (added): waiting, landscape 667×375, light, host. 7 players with 2 bots (Easy bot, Medium bot), Add a bot enabled, meter controls at rest.
- `name-wait-c7-dark.dc.html` (added): waiting, computer 1024×640, dark, host. 7 players with 2 bots, gap 8, the 32×32 meter control, Easy bot's hovered, Hard bot's focused. Beside it, a light callout with Easy at rest, Medium bot 2 at rest, hovered and focused, and Hard at rest.
- `project/canvas.json`: title note `t199-name` ("22 · More room for a bot's name on the host's roster (ticket 199)") at y 66730, with the three boards at y 67010.
