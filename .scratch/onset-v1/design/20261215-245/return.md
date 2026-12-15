Design return for tickets 245.

## New tokens

None. The forfeit notice reuses the Notice (v17) tinted-panel pair and the existing grays: dark fill gray-900 #111827 with a 2px gray-800 #1F2937 edge, light fill white with a 2px gray-200 #E5E7EB edge. The name is gray-50 #F9FAFB (dark) or gray-900 #111827 (light). "forfeited" is gray-300 #D1D5DB (dark) or gray-700 #374151 (light). The flag circle is gray-800 with a gray-400 #9CA3AF flag (dark), or gray-200 with a gray-600 #4B5563 flag (light), the Forfeited state's circle colors.

## New components

- **Forfeit band panel** (big screen and compact bands, in place of the empty-band text). It has the band panel's shape with a gray flag circle in place of the countdown ring, and a one-part headline: the name, then " forfeited". There is no subline and no number. Every size uses Bricolage 700.

  | Band | Height | Padding | Radius | Circle | Flag | Gap | Headline |
  |---|---|---|---|---|---|---|---|
  | Big 1280 | 144px | 0 32 | 24 | 72px | 32px | 24 | 48px, line height 1.05, balanced, at most 2 lines; the name breaks at its space |
  | Big 1920 | 144px | 0 32 | 24 | 96px | 40px | 24 | 60px, at most 2 lines |
  | Compact P1 | 144px | 0 16 | 16 | 80px | 32px | 14 | 22px, line height 1.1 |
  | Compact L1 | 80px | 0 12 | 12 | 56px | 24px | 12 | 17px, at most 2 lines |

  On the compact bands the name is the compact band's name span: inline-block, max-width 100%, cut by an ellipsis.
- **Forfeit status panel** (the `_status_panel` notice variant, player screens). It takes the Set found panel's layout in each slot, with the Notice pair colors, a 2px edge and radius 14. It has no number.
  - **Portrait** (375×64 slot, padding 0 12 around the panel): one centred row with padding 0 16 and gap 10. It holds the forfeiter's 12px dot, the name 18px/700 cut by an ellipsis, and "forfeited" 16px.
  - **Landscape** (144×104): a centred column with padding 8 and gap 2. The first line is the 10px dot and the name 15px/700 with an ellipsis. Below it, "forfeited" is 13px/18px.
  - **Computer** (248×76): one centred row with padding 0 16 and gap 10. It holds the 12px dot, the name 18px/700 and "forfeited" 16px.

## New or changed rules

- The forfeit notice shows only where the band would show its empty text, or in an idle status slot. It never moves the board, SET!, No Set or the Forfeited state. It has no `role="status"`, no bot mark, and none of the game's state colors (red, green, purple, yellow, violet, blue, cyan). The only color in it is the forfeiter's player dot on player screens.
- Timing: it shows for 5 s (`Game::RESULT_TIME`) from `forfeited_at`. It holds for 4 s, then fades to the empty band or slot over the last 1 s. The fade is opacity only, so it is kept under reduced motion, like `.found-set-flash`. If another panel held the place, the notice takes only what is left of its 5 s.
- A forfeited viewer sees other players' notices in the slot above their Forfeited state, on portrait, landscape and computer alike. The forfeiter never sees their own notice.

## Decisions the spec does not cover

- **The last-second fade.** The SPEC leaves the fade optional. I chose a 4 s hold, then a 1 s opacity fade, both counted from `forfeited_at`. This matches the found-Set flash and ends the notice softly, with no jump to the empty band.
- **The flag circle on the band panels.** It takes the place of the countdown ring so that the band panels share one silhouette. It uses the Forfeited state's flag and grays, so the panel reads as an aside and not as a turn. The player-screen slots carry the dot instead, as Set found does.
- **The 1920 band keeps its 144px height.** It uses a 96px circle, as big as the other panels' 96px ring, and the 60px headline.
- **Kept out: no board or callout.** When a claim, No Set, Refused, Set found, Wrong, Time's up or the viewer's own lockout holds the place, those panels show exactly as built, and the notice appears afterwards only if part of its 5 s is left. Hide scores leaves it unchanged.
- **The 20-character name on L1 (callout on `notice-small-big-p-dark`).** At 667 wide, "MAXIMILIANO WOLFGANG" fits on the first line at 17px, so no ellipsis shows. The name span cuts only a name wider than the line, and "forfeited" wraps to line 2.
- **The Forfeit control on the computer board.** On `notice-c-dark` it is gone, because the viewer has forfeited, as forfeit-p8-dark's notes say.

## Open questions

None

## Artboards added or changed

All six boards were added on the canvas in row 30, "The forfeit notice (ticket 245)". No existing board was changed.

- `project/notice-big-light.dc.html`: big screen 1280×800, light, playing, idle. "Alex forfeited" is in the band, and Alex's rail row is greyed with the Forfeited pill. Callouts: the band in dark, and a 20-character name on two lines.
- `project/notice-big1080-dark.dc.html`: big screen 1920×1080, dark, idle, with the band panel. Callout: the light panel at 1920.
- `project/notice-small-big-p-dark.dc.html`: small big screen P1 375×667, dark, with the panel in the compact 144px band. Callout: L1 667×375, light, 80px band, with the 20-character name.
- `project/notice-p8-dark.dc.html`: portrait 375×667, dark, 8 players, idle. The notice is in the 64px status slot, SET! and No Set are unchanged, and Alex's chip is tagged Forfeited. Callouts: the light notice, a 20-character name, and a forfeited viewer's slot above the Forfeited state.
- `project/notice-l-light.dc.html`: landscape 667×375, light, idle, with the notice in the 144×104 slot. Callouts: dark, a 20-character name, and the forfeited viewer's notice above the Forfeited state.
- `project/notice-c-dark.dc.html`: computer 1024×640, dark. The viewer has forfeited, so the Forfeited state holds the place of SET! and No Set, and Alex's notice is in the 248×76 slot. Callout: the light notice on an idle computer screen during play.
