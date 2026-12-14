Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. Written against docs/design-system.md v25, 2026-12-14.

# Design brief: tickets 233, 234, 235 (contrast fixes from the 2026-12-14 accessibility audit)

## Context

Onset is a multiplayer Set card game for a room of people. Each player plays on their own phone or computer (the **player screen**). A shared TV or laptop can be the **big screen**: it shows the **board** (the dealt cards), the scoreboard and, once the game ends, the **podium**. Anyone can open the **landing** (`/`) to start a room. Every page has a **settings menu** that picks the **Theme** (Match device, Light, Dark) and the **Card colors** (Classic, or Color-blind with the **color mark**). The app is built with Rails, Hotwire and Tailwind. Every themed color is one CSS value per theme, keyed on `<html>`. A broadcast never carries a theme or palette.

An accessibility audit found three contrast failures. Each ticket below fixes one of them. None changes a layout, a size or a word: only colors, and for 233 possibly where the rank sits.

Glossary terms these screens show: **player color** (one of 8 presets, a player's dot, bar and announcement), **rank** (competition ranking: tied players share it, so a tie reads #1 #1), **Standard** and **First to 5** (the two modes), **bot** (an AI opponent, with the bot mark), **card face** (`#FAFAFA` in both themes), **shading** (solid, striped, outline).

## What to design

Six boards, in this order. Sizes are the design system's: portrait 375×667, landing desktop 1280×800, big screen 1280×720. Every board is new and self-contained: import components as the existing boards do, and change no existing board.

### Ticket 233: podium rank contrast

**The problem (audit §5).** On the big screen's Ended podium, the rank ("#1") is white bold text, 24 to 48px, on the player's color at 85% alpha (`D9`) over the page. White's contrast per preset, dark/light:

| Preset | Dark | Light |
|---|---|---|
| `#E74C3C` | 5.01 | 3.21 |
| `#2ECC71` | 2.85 | 1.92 |
| `#F1C40F` | 2.29 | 1.56 |
| `#9B59B6` | 5.95 | 3.61 |
| `#1ABC9C` | 3.24 | 2.15 |
| `#E91E63` | 5.67 | 3.79 |
| `#00BCD4` | 3.10 | 2.08 |
| `#8BC34A` | 2.85 | 1.88 |

The spec requires text to be at least 4.5:1 on its ground whatever its size (Spec facts below), so the large-text 3:1 of WCAG is not enough here. In light, no preset clears 4.5:1 with white.

The audit suggests two fixes; pick one, or something better:

- a per-preset rank text color (for example `gray-950` on the light presets);
- the rank drawn on the page above or beside the bar, not on it.

Both themes and all 8 presets must pass. Constraints:

- The fix must keep the bar in the player's color (the spec names podium bars as a place player colors show).
- It must keep the podium's heights. No ended screen may grow, since the Fit rules hold today with a few px spare.
- Any per-preset value must come from CSS or from the player's hex, never from a theme in the markup or a broadcast. The podium is broadcast once and seen in both themes.
- If you change the 85% alpha, say so and give each preset's ratios.
- The ★, the name, the bot mark and "N pts" stay as built unless the fix needs them to move.

Boards:

1. `rank-big-ended-light`: big screen, 1280×720, light, Ended, a sole winner.
   - Podium: first `#F1C40F`, second `#2ECC71`, third `#00BCD4`, the three worst light presets.
   - A callout draws the rank on all 8 presets in both themes, at the largest size (48px, first place at 1920×1080) and the smallest (22px, small windows portrait), each with its measured ratio.
   - The callout also draws a tie (#1 #1).
2. `rank-small-ended-p-dark`: big screen small window, 375×667 (P1), dark, Ended, bars 96, 72 and 56px with the rank at 22px.
   - Podium: first `#F1C40F`, second `#8BC34A`, third `#2ECC71`, the worst dark presets.

States: the podium has one state, Ended. It renders once with the broadcast that ends the room, so it has no loading, empty or error state. The board draws a sole winner (★) and the callout draws a tie (no ★).

### Ticket 234: dark selected segment contrast

**The problem (audit §6).** The segmented controls are native radios, visually hidden, whose label is the segment. In dark, the selected segment's fill `gray-700` is 1.95:1 against a `gray-950` track and 1.72:1 against a `gray-900` track. Its text changes from `gray-400` to white, but a text color change is not a 3:1 indicator. Light passes (`gray-800` on `gray-100`, 13.35:1). First to 5 (`violet-600`) passes in both themes and stays.

The selected state needs an indicator at least 3:1 against its track in dark. The audit suggests:

- a `gray-500` fill (4.16:1 on `gray-950`, 3.67:1 on `gray-900`, with white text at 4.8:1);
- or a 3:1 border or check mark.

The fix covers every segmented control:

- the settings menu's Theme and Card colors (on every page, track `gray-950` on the panel);
- the landing's mode toggle (Standard selected);
- the landing's A bot choice (No bot, Easy, Medium, Hard).

Reconcile the fix with the Pressed look:

- An unselected segment's pressed fill (dark `gray-800`) must stay "short of the selected fill so a press never looks picked".
- The selected segment's pressed step (today dark `gray-700` to `gray-600`) needs a new value if the selected fill changes.
- The focus outline (2px `blue-500`, offset 2px) must still show against the new fill and track.

Light keeps its values unless you find a reason to change them; say why if you do.

Boards:

3. `seg-menu-p-dark`: player screen, 375×667, dark, idle during play, the settings menu open over the board. Theme: Dark selected. Card colors: Color-blind selected, its chip in the new shades from 235.
4. `seg-landing-d-dark`: landing, desktop 1280×800, dark, guest.
   - Mode toggle: Standard selected. A bot: Medium selected.
   - A callout draws one control in every state, in both themes, on each track (dark `gray-950` on a panel and `gray-900` on the page; light `gray-100` on a panel and white on the page): unselected at rest, unselected hovered, unselected pressed, selected, selected pressed, and keyboard focus on the selected segment. It also draws First to 5 selected (`violet-600`, unchanged).
   - Give each new value's ratio against each track.

States: the segments have no loading, pending, empty or error state. A pick applies at once (the settings menu) or is a form choice that the form's submit carries (the landing). The pending look belongs to Start a game, not to the segments.

### Ticket 235: Color-blind palette contrast

**The problem (audit §7).** The Color-blind palette's blue `#648FFF` and orange `#FE6100` are 2.91:1 on the card face `#FAFAFA`. Magenta `#DC267F` is 4.35:1, and Classic passes (red 5.96, green 4.28, purple 8.45). The user decided on 2026-12-14 to darken blue and orange to at least 3:1 on `#FAFAFA`, the outline and striped shadings included. They must stay apart from each other and from magenta under deuteranopia and protanopia. You pick the shades. Magenta keeps `#DC267F`. The words stay blue, orange and magenta.

Boards:

5. `cb-palette-sheet`: a reference sheet, no screen.
   - Old and new blue and orange side by side, each with its ratio on `#FAFAFA`.
   - Each new shade on all three shadings (solid, striped, outline) and all three shapes, at the smallest card size (51×72, big screen P1) and the big screen's 1920×1080 size.
   - The three colors under deuteranopia, protanopia and tritanopia simulations, to show they stay apart.
   - The three color marks in the new shades.
   - The settings menu's Color-blind chip (54×16 on `#FAFAFA`).
   - A check that the new blue and orange stay apart from the 8 player colors and the Classic shades. For example, does a darker orange now sit close to the red preset `#E74C3C`? Does a darker blue sit close to anything?
6. `cb-play-p8-light`: player screen, 375×667, light, during play, 8 players, 18 cards, Card colors Color-blind, in the new shades. Cards on the face are the same in both themes, so one theme is enough.

States: the palette has none. It applies everywhere a card renders.

## Spec facts, per screen

### Podium (233)

- SPEC "Shared: 10. Cards and visual system", Visual system: "**Text** at least 4.5:1 on its ground, the page or the panel it sits on, whatever its size: body, secondary and muted text alike (...), and the placeholders in form fields, as the white-on-color rules in the meaning table below are."
- Same section: "Player colors are the 8 presets in `Player::PRESET_COLORS`, deliberately apart from both card palettes (Palette above). They show as dots, the player screen's top border strip, podium bars and the call's announcement, the big screen's Claiming panel and the other players' status panel and SET! ring (§8)."
- Same section: "Marks: (...) The ★ on the podium and in the player screen's winner line is hidden from it, since the words beside it already say who won (ticket 229)."
- SPEC "8. Big screen", Ended: "Podium in 2-1-3 order; bars carry the real rank, so a tie reads #1 #1, and only a sole winner gets the ★."
- SPEC "8. Big screen", Fit: "On the ended podium each name takes one line and is cut with an ellipsis where it is wider than its column (14rem, 224px), the bot mark and the points always showing in full, so the podium never grows taller for a long name and the headline above is the one place the whole name shows."
- SPEC "8. Big screen", Small windows: "the 26rem rail, the 14rem podium columns, the 288px QR and the 10rem room code are the wide layout's numbers, not floors. What holds everywhere still holds here, with 8 players of 20-character names and 18 cards, waiting, playing and ended: no page scroll (...); nothing overlaps".
- SPEC "Shared: 4", standings: "`rank_of(player)` (competition ranking: tied players share a rank)."
- SPEC "Shared: 10", Themes: "The theme never reaches a broadcast (...) every themed color comes from CSS keyed on `<html>`".

### Segmented controls (234)

- SPEC "8. Settings menu": "It holds two options, each with the current choice marked: **Theme** (§10, Themes): **Match device**, **Light** and **Dark**, Match device until the player picks; **Card colors** (§10, Palette): **Classic** and **Color-blind**, Classic until the player picks".
- Same section, Picking: "applies the option at once (§10, Themes and Palette) and leaves the menu open, so the player sees the result. (...) Each option is a native radio group, so the arrow keys move and pick in one step, as radios do".
- Same section, The current choice: "with no `theme` cookie, Match device is the selected Theme option."
- Same section: "On the player screen it opens below its button at the top right and covers part of the board, or of the Waiting and game over body, until it is closed; in portrait during play it ends above SET!, so SET! stays in view".
- SPEC "8. Landing": "A two-option toggle, **Standard** (selected by default) and **First to 5**, above one **Start a game** button (...). Both sit in one form, with no JS".
- Same section: "**A bot**: a choice of **No bot** (selected by default), **Easy**, **Medium** or **Hard**, in the same form (no JS): it submits `bot_level`, empty for No bot".
- SPEC "Shared: 8. Views & UX", Tap feedback, Pressed: "Every control the app renders has it (...): (...) the settings menu's options and close button, the landing's mode toggle, checkboxes and bot choice".
- Same, Not pending: "the settings menu's picks (Settings menu) (...) show their result at once and send no form, so they have no pending look, the pressed look alone. Nor do a form's choices (the landing's mode toggle, checkboxes and bot choice (...)): the form's submit takes it".
- SPEC "Shared: 10", Visual system: "Surfaces, dark theme: page `gray-950`, panels `gray-900`, borders `gray-700`/`gray-800`. Secondary text `gray-400`. (...) Both themes hold the same contrast".

### Color-blind palette (235)

- SPEC "Shared: 10", Palette, Color-blind: "IBM's colorblind-safe palette, the one every card used before Classic, with its blue and orange darkened to reach 3:1: **Blue**, **Orange** and **Magenta** `#DC267F`. The blue and orange shades come from the design pass (`docs/design-system.md`). Each measures at least 3:1 on the card face, the thin outline and striped shadings included, and stays apart from the other two under deuteranopia and protanopia, the palette's reason for being. Magenta, at 4.3:1, keeps IBM's value. The color words stay blue, orange and magenta."
- Same section: palettes are independent of the theme and apply "Everywhere a card renders: the big screen board, the player screen board and tray, the landing's fanned cards and the How to play diagrams". They are "Never in a broadcast": the colors come from CSS keyed on `<html>`.
- SPEC "Shared: 10", Component: Outline is `stroke-width=5`; Striped is a 40° hatch of 3.5px lines on a 7px pitch.
- SPEC "Shared: 10", Visual system: "Player colors are the 8 presets in `Player::PRESET_COLORS`, deliberately apart from both card palettes (Palette above)."

## Design rules, quoted verbatim from docs/design-system.md v25

### Tokens

From "Shared: Tokens":

> | Classic (the default) | red `#C1121F`, 5.96:1 | green `#198A1E`, 4.28:1 | purple `#5E2CA5`, 8.45:1 |
> | Color-blind, with the color mark | blue `#648FFF`, 2.91:1 | orange `#FE6100`, 2.91:1 | magenta `#DC267F`, 4.35:1 |

> The Classic shades sit darker than the player presets and apart in hue: red `#C1121F` (hue 356°, 41% lightness) against `#E74C3C` (6°, 57%) and `#E91E63` (340°, 52%); green `#198A1E` (123°, 32%) against `#2ECC71` (145°, 49%) and `#8BC34A` (88°, 53%); purple `#5E2CA5` (265°, 41%) against `#9B59B6` (283°, 53%). Luminance ratio between each Classic shade and its nearest preset: 1.63, 2.13, 1.89. Before v6 every card used the Color-blind colors, without the mark.

> Player colors (`Player::PRESET_COLORS`): `#E74C3C #2ECC71 #F1C40F #9B59B6 #1ABC9C #E91E63 #00BCD4 #8BC34A`.

### Themes

From "Shared: Themes (v6)":

> Two themes, Dark and Light, each color one CSS value per theme keyed on `<html>`, on the same markup. (...) Ratios are WCAG contrast on the value's own ground: the light page (`gray-50` `#F9FAFB`) unless stated; dark ratios, where given, on `gray-950` `#030712` unless stated. Every value is from the Tailwind default palette but dark `muted` `#7C8390` (Shared: Tokens).

> | Page | `gray-950` | `gray-50` `#F9FAFB` | ground |
> | Panel | `gray-900` | white; a panel with no border gets an `inset 0 0 0 1px` `gray-200` edge | ground |

> | Field border at rest (...) | `gray-500` (v7, was `gray-700`): 3.67:1 against `gray-900`, 4.16:1 against `gray-950`, so 3:1 against fill and surround on the landing phone, the landing desktop actions card and the join page; `gray-600` is 2.34:1 on `gray-900` | `gray-500` | 4.84:1 on white, 4.63:1 on `gray-50` |

> Meaning colors as fills with white text are the same in both themes: `blue-600`, `violet-600`, `purple-700`, `red-600`, `green-700`. So is the claim fill, `yellow-400` with `gray-950` text.

> | Podium ★ | `yellow-400` | `yellow-700` | 4.70:1 |

> | Focus outline, 2px, offset 2px | `blue-500` | `blue-500` (3.52:1, 3.68:1 on white) |

> | Segmented control, selected (landing mode toggle Standard, settings menu) | `gray-700` + white | `gray-800` + white (14.68:1) |
> | Segmented control, unselected text | `gray-400` | `gray-600` |
> | Segmented track | `gray-950` on a panel, `gray-900` on the page | `gray-100` on a panel, white on the page |

From "Shared: Rules added in v6":

> - The segmented control's selected segment is `gray-800` in light, so it reads on both the white and the `gray-100` track
> - Card colors: Classic is the default; Color-blind is the IBM palette plus the color mark (`cards/_card`). Words that name a card color follow the setting: How to play's Color captions ("red, green, purple" or "blue, orange, magenta") and the Not a Set row ("two red, one green" or "two blue, one orange")

From "Shared: Rules added in v7":

> - Stays as built: disabled controls keep `gray-800` with `gray-500` text, and every `gray-700` border that is not a form field stays `gray-700` (the mode toggle's track, the Join, Copy link and Show QR buttons, the settings menu, the QR sheet, the empty tray slot's dashed border)

### Components

`cards/_card`:

> - Color mark (v6, Color-blind only): one solid mark per card color, filled in the card's own color, no stroke, never shaded. It sits in the top-left corner and again, turned 180°, in the bottom-right, like a playing card's index, so it reads as a corner label rather than a shape or a count. Each fits a 28-unit box, centred at (22, 20) and at (178, 260), in the free bands above y 40 and below y 240 and clear of the shape stack (x 45 to 155).

Landing mode toggle and A bot choice:

> - Landing mode toggle (v2): two radios styled as a segmented control inside the Start a game form, on a `gray-950` (desktop) or `gray-900` (phone) track with a `gray-700` border. Selected Standard `gray-700`, selected First to 5 `violet-600`, unselected `gray-400` text on transparent. Light (v6): the segmented control rows of Shared: Themes (v6); First to 5 stays `violet-600`
> - A bot choice (v20, ticket 194): a fieldset in the Start a game form, directly under the mode toggle (Shared: Rules added in v20), submitting `bot_level`, empty for No bot (SPEC §8 Landing). What it does and its words: SPEC, AI opponent, Adding a bot from the landing
>   - Legend "A bot", shown, not visually hidden as the mode toggle's is, since Easy, Medium and Hard alone do not say what they choose: 14px/600, body text, on an 18px line, 6px above the track
>   - Track: the mode toggle's exactly: 4px padding, 4px gap, 1px strong border, radius 14, four 44px segments, No bot, Easy, Medium, Hard, labels 16px/600. Each is a native radio. Selected: dark `gray-700`, light `gray-800`, white text; unselected: secondary text on transparent. No bot selected by default. No violet: that is First to 5's alone
>   - Keyboard focus: the 2px `blue-500` outline at 2px offset on the selected segment, as the radios move the selection
>   - Height: 78px (18 + 6 + 54), plus the form gap (14px desktop, 10px phone)

Settings menu:

> - Settings menu (v6): a popover, 304×278 (290px tall as `SettingsMenu` draws it since v17; 355px with the v20 Name and colors link), radius 16, panel fill, strong border, menu shadow, 16px padding, 14px gaps, `role="dialog"`, `aria-label="Settings"`. No overlay and no dimming. (...) Top to bottom:
>   - "Settings" (17px/700) with a close button on the right (36×36, × icon, `aria-label="Close settings"`)
>   - Fieldset "Theme": legend 12px/600 uppercase, 0.08em tracking, secondary text. A segmented control like the landing mode toggle (track, strong border, radius 14, 4px padding and gap) of three 56px-tall segments, each an 18px icon over a 12px/600 label: Match device (a half-filled circle), Light (a sun), Dark (a moon)
>   - Segment widths (v17, ticket 143): each control lays its segments out as `auto` grid columns (`grid-template-columns: repeat(N, auto)`), each segment with 12px side padding and its label on one line, so every segment is at least its label plus 12px a side and the rest of the track is shared equally. (...)
>   - Fieldset "Card colors": the same control with two segments, Classic and Color-blind, each a 54×16 chip on the card face (`#FAFAFA`) over a 13px/600 label. Classic shows three 9px dots in the Classic red, green and purple; Color-blind shows the three color marks in blue, orange and magenta
>   - Each option is a radio. The current choice is the selected segment (dark `gray-700`, light `gray-800`, white text), its radio checked. Keyboard focus: a 2px `blue-500` outline, offset 2px, on the focused segment (boards `s-play-p-picked-light`, `me-settings-theme`)
>   - Board `SettingsMenu`, the component every menu board imports (v17: its `focus` prop takes `device`, `light` or `dark`); `me-settings-theme` (each Theme option selected and Match device focused in both themes, and the menu at 375 and 320 wide)
>   - Placement: it opens below its button, right-aligned to it, 8px under it, 12px on the big screen's wide layout (...). On the player screen it covers part of the board, or of the Waiting and Game over body, while open; since v24 it no longer covers SET! in portrait (Open questions)

Pressed look:

> - No fill at rest, hover only changes the text (the settings button, the menu's close button, an unselected segment, an unchecked checkbox's box): the hover ladder's fill, dark `gray-800`, light `gray-200`, short of the selected or checked fill so a press never looks picked. (...)
> - Selected segment: dark `gray-700` to `gray-600`, light `gray-800` to `gray-700`

### Screens

Big screen:

> - The room tile, the player pills and the QR tile get the light inset edge; band panels follow the light tinted panel rows; the podium ★ is `yellow-700` in light

> - Ended, portrait: "GAME OVER" 12px on 16px at 0.3em, the headline at weight 800 on a 1.05 line, the name on its own line then "wins"; the podium 2-1-3 with 8px gaps, bars 96, 72 and 56px (radius 16 16 0 0, the player's color at 85%, rank 22px white), ★ 18px (`yellow-700` light, `yellow-400` dark), name 16px bold, "N pts" 13px; Play again 44px, full width; "Back to the main screen" 15px on a 24px box, 4px under. Landscape: the ended view in the play area, the room tile and the scoreboard in score order in the right column; L1 bars 64, 48 and 36px, ★ 16, name 14px on 18px, points 12px on 16px, Play again 40px, the link on 24px; L2 and L3 take the P2 sizes

> - Small windows, Fit, ended: portrait 321 of 433 at 375×667, 297 of 406 at 360×640; L1 272px (two-line headline 46px) of 351 at 667×375, of 336 at 640×360 and of 366 at 844×390; 1280×600 382 of 560, 1024×768 382 of 720

As built in the code, wide layout (1280×720 and up): the podium column is 224px wide (`w-56`), with a 24px gap (`gap-6`) between columns.

| Slot | Bar height by window height (from 1080 / under 1080 / under 1010 / under 900 / under 768) | Rank size (from 900px tall / under 900) |
|---|---|---|
| 1st | 224 / 176 / 144 / 112 / 96px | 48px / 30px |
| 2nd | 144 / 112 / 96 / 80 / 64px | 36px / 24px |
| 3rd | 96 / 80 / 64 / 56 / 48px | 36px / 24px |

Every bar has `rounded-t-2xl`, the rank in `font-display` bold, 16px from the bar's top (8px under 900px tall), and `background-color: <player.color>D9`. A code comment there says: "The rank stays white on the player's color in both themes, as meaning fills keep white text (DESIGN v6)". Ticket 233 overturns that rule; say what replaces it.

## Boundaries

- Change no existing board. Draw the six boards above as new, self-contained boards that no other board imports.
- These boards win over the existing boards for what they fix:
  - the podium's rank (over `back-big-ended-*`, `d-big-ended`, `bot-big-ended-dark` and `small-big-ended-p-light`);
  - the selected segment and its pressed step (over `SettingsMenu`, `me-settings-theme`, `lvl-landing-*`, the `s-*` menu boards and the `tap-sheet-*` sheets);
  - the Color-blind blue and orange (over `CardColorsSheet` and every `cb-*` board).
- For everything else on those screens, the built code is the truth. Ticket 215 moved the big screen's settings button to the top right after some ended boards were drawn; that change sits outside the podium.
- Keep every size, layout, word and fit as built. A fix that needs more room is an open question, not a change.
- Do not touch Classic, magenta, the player colors or the meaning colors, except as ticket 233's fix needs.

## The return

When the design is done, reply with the return below, filled in. Write `None` under a heading with nothing in it. Begin the return with the `Design return` line. Put no command such as `/request` or `/design-entry` before it: a pasted command does not run.

```
Design return for tickets 233, 234, 235.

## New tokens
## New components
## New or changed rules
## Decisions the spec does not cover
## Open questions
## Artboards added or changed
```

Under New tokens and New or changed rules, give every new value with its ratio against each ground it sits on, in both themes.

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
