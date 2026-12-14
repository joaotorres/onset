Design return for tickets 233, 234, 235.

## New tokens

- **Podium rank chip** (233): background gray-950 `#030712`, text white `#FFFFFF`, the same in both themes and on every preset. Text on chip 20.13:1 everywhere. Chip edge against the bar as composited (preset + `D9` over the page):
  - Dark page `#030712`: red `#E74C3C` 4.03, green `#2ECC71` 7.10, yellow `#F1C40F` 8.85, purple `#9B59B6` 3.39, teal `#1ABC9C` 6.22, pink `#E91E63` 3.57, cyan `#00BCD4` 6.50, light green `#8BC34A` 7.09 (minimum 3.39)
  - Light page `#F9FAFB`: red 6.27, green 10.52, yellow 12.90, purple 5.57, teal 9.35, pink 5.30, cyan 9.66, light green 10.66 (minimum 5.30)
  - Replaces white on the bar, which measured dark 4.99 / 2.84 / 2.27 / 5.94 / 3.24 / 5.64 / 3.10 / 2.84 and light 3.21 / 1.91 / 1.56 / 3.61 / 2.15 / 3.80 / 2.08 / 1.89 in the same preset order
- **Selected segment, dark** (234): gray-500 `#6B7280` (was gray-700 `#374151`: 1.95 on gray-950, 1.72 on gray-900). Against the track: 4.16 on the gray-950 track (panel), 3.67 on the gray-900 track (page). White label on it 4.83. Light unchanged: gray-800 `#1F2937`, 13.34 on the gray-100 track, 14.68 on the white track, white label 14.68
- **Selected segment pressed, dark** (234): gray-600 `#4B5563`, white label 7.56; 2.66 on the gray-950 track, 2.35 on the gray-900 track, shown only while held. Light unchanged: gray-700 `#374151`, 9.37 on gray-100, 10.31 on white
- **Unselected segment pressed, dark**: gray-800 `#1F2937`, as built; 3.04 against the gray-500 selected segment, so a press never reads as picked
- **Color-blind blue** (235): `#4F7BF7` (was `#648FFF`), 3.65:1 on the `#FAFAFA` card face (was 2.91), luminance 0.225. The face is the same in both themes, so the ratio holds in both
- **Color-blind orange** (235): `#D96800` (was `#FE6100`), 3.39:1 on the face (was 2.91), luminance 0.247
- Magenta `#DC267F` unchanged, 4.35 on the face, luminance 0.181
- Other values the boards confirm, unchanged: focus ring blue-500 `#3B82F6`, 2px at offset 2, 5.47 on the gray-950 track, 4.82 on gray-900, 3.34 on gray-100, 3.68 on white. First to 5 selected violet-600 `#7C3AED`: 3.53 on gray-950, 3.11 on gray-900, 5.18 on gray-100, 5.70 on white, white label 5.70. Unselected label gray-400 on gray-950 7.93, on gray-900 6.99; gray-600 on gray-100 6.87, on white 7.56

## New components

- **Podium rank chip.** The rank number inside the top of the podium bar, on a gray-950 rounded chip with white text: font size = the rank size as built (48/36/36 from 900px tall, 30/24/24 under 900, 22 on the phone podium), line-height 1, padding 0.12em 0.32em, radius 0.3em, centred, at the bar's built top offset (16px, 8px under 900px tall). The font weight stays as built. It fits every built bar without growing it: 64px bar with a 36px rank (16 + 44.6), 48px bar with a 24px rank (8 + 29.8), phone 56px bar with a 22px rank (8 + 27.3), landscape 36px bar with a 22px rank (8 + 27.3). The chip reads the same in both themes and on every preset, so markup carries no theme or per-preset value: the bar keeps `background-color: <hex>D9` and the chip is fixed colors

## New or changed rules

- Replaces the code comment and rule "The rank stays white on the player's color in both themes, as meaning fills keep white text (DESIGN v6)" with: "The podium rank sits on a gray-950 chip with white text, the same in both themes; the bar stays the player's color at 85%." Meaning fills (Play again, SET!, No Set) keep white text; the podium bar is not a meaning fill
- The 85% alpha, bar heights, podium slots, star, name, bot icon and pts lines are unchanged
- A tie for first: both chips read 1 and neither shows a star, slots and heights as built
- Segmented control, dark: selected gray-500 with white label; pressed while selected gray-600. The Pressed look line becomes "Selected segment: dark gray-500 to gray-600, light gray-800 to gray-700". Hover and unselected states unchanged
- Tokens, Color-blind row: blue `#4F7BF7`, orange `#D96800`, magenta `#DC267F`. The color marks (blue triangle, orange plus, magenta star) and the settings Card colors chip (54×16) use the same values
- Unchanged: Classic, magenta, the player presets and the meaning colors

## Decisions the spec does not cover

- **Chip over per-preset ink for 233.** Black or white rank text per preset would need theme and hex logic in markup and still mixes inks between columns; putting the rank above the bar would grow the screen. One gray-950 chip works on all 8 presets in both themes (chip edge at least 3.39, text 20.13)
- **Pressed selected segment darkens in dark (gray-500 to gray-600)**, as light already does (gray-800 to gray-700). Its ratio against the track drops to 2.66 / 2.35 only while the finger is down; gray-400 was rejected because white on it is 2.54
- **Blue and orange spread apart in lightness.** The old pair had equal luminance (0.296); now orange is the lightest (0.247), blue in between (0.225), magenta the darkest (0.181). Under simulation (Machado 2009, full severity, CIE76): deuteranopia blue to magenta 68.3 to 74.6, protanopia 43.1 to 47.4, tritanopia orange to magenta 9.4 to 17.0; blue to orange stays above 100 in all three. `#D96800` was preferred over `#E35D00` (3.45) for the tritanopia gain
- **Nearness**: the closest pairs are the same as before: blue to the purple preset `#9B59B6` dE 34.0 (was 34.8), orange to the red preset `#E74C3C` 29.5 (was 28.9). Orange and Classic green collapse under protanopia (1.6), accepted because the two palettes never show together. Player colors are never a card face
- The player screen boards show the top-row room code and settings button (ticket 214) and "15 cards left in the deck"; the dark landing board's elements other than the segments follow the dark tokens, not a new design

## Open questions

None

## Artboards added or changed

Added, canvas section "27 · Contrast fixes" (https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM):

- `project/rank-big-ended-light.dc.html`: big screen 1280×720, light, Game over, sole winner (yellow first, green second, cyan third) with the rank chip; callout with the chip on all 8 presets in both themes at 48px and 22px with edge ratios and the old white ratios, and a tie for first
- `project/rank-small-ended-p-dark.dc.html`: big screen as a phone, portrait 375×667, dark, Game over, bars 96/72/56 with the 22px rank chip (yellow, light green, green)
- `project/seg-menu-p-dark.dc.html`: player screen, portrait 375×667, dark, playing idle, settings menu open over the board, Theme Dark and Card colors Color-blind selected on gray-500, the chip and the cards in the new shades
- `project/seg-landing-d-dark.dc.html`: landing, desktop 1280×800, dark, guest, Standard and Medium selected on gray-500; callout with one control in every state (unselected rest, hover, pressed; selected; selected pressed; keyboard focus on selected; First to 5 on violet-600) on the four tracks of both themes, each with its ratio
- `project/cb-palette-sheet.dc.html`: Color-blind palette sheet: old and new blue and orange with face ratios; every shape and shading at 51×72 and at the 1920×1080 size 171×240; deuteranopia, protanopia and tritanopia simulations old and new; the three color marks; the settings chip at 1x and 4x, new and old; nearness to the 8 presets and Classic
- `project/cb-play-p8-light.dc.html`: player screen, portrait 375×667, light, playing, 8 players, 18 cards in the new Color-blind shades

Changed: `project/canvas.json`, the section title and the six boards added. No existing board changed.
