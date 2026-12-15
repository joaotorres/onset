Design return for tickets 241.

## New tokens

- **Forfeited tag, player screen**: gray-600 #4B5563 with white text, 7.56:1, the same in both themes. It is the Locked tag's shape and size, in gray.
- **Forfeited pill, big screen**: light gray-200 #E5E7EB with gray-700 #374151 (8.32:1); dark gray-800 #1F2937 with gray-300 #D1D5DB (9.97:1). The small big screen's 10px/700 uppercase tag uses the same pair.
- **Locked pill, big screen**: follows the brief, light red-100 #FEE2E2 with red-700 #B91C1C, dark red-500 at 15% with red-400 #F87171. The older cog board (cog-big-play720-light) still shows the earlier gray light Locked pill, #E5E7EB with #374151. That board is unchanged. Bring it in line when DESIGN is next touched.
- **Muted control text**: #7C8390 on gray-950 (5.28:1) dark; gray-500 on gray-50 (4.63:1) light.
- **Greyed own entry**: gray-400 on gray-800 (5.78:1) dark; gray-600 on gray-100 (6.87:1) light. A plain greyed entry uses the muted text above. Both follow Locked v9.

## New components

- **Forfeit control**: a borderless muted button with a flag icon and the label "Forfeit". It has no fill at rest.
  - Sizes:
    - phone: 28 tall, padding 0 8, radius 8, 14px flag, 12px/600 label, gap 5
    - computer: 32 tall, 16px flag, 13px/600 label, gap 6
  - Pressed: gray-800 with gray-50 text (14.1:1) dark; gray-200 with gray-900 text (14.3:1) light.
  - Focused: blue-500 2px outline, offset 2.
  - It has no pending state, because it only opens the confirm.
- **Forfeit confirm**: built in the QR sheet's form.
  - Layouts:
    - portrait: bottom sheet, radius 16 16 0 0, padding 20 16 24, 48px buttons
    - landscape: centered card, 320 wide, 44px buttons
    - computer: centered 352px modal, padding 24, 44px buttons
  - Title: "Forfeit this game?" in Bricolage 700. Body: "You stop playing. Your score stays at P."
  - Buttons sit side by side:
    - Forfeit is a gray bordered button. Light: gray-100 with a gray-300 border (16.1:1), pressed gray-300 with a gray-400 border (12.0:1). Dark: gray-800 with a gray-700 border (14.1:1), pressed gray-600 with a gray-500 border (7.23:1).
    - Keep playing is blue-600 (5.17:1), pressed blue-700 (6.70:1), and takes focus when the confirm opens.
  - Forfeit shows the spinner while pending.
  - Overlay: gray-950 at 45% light, 85% dark.
- **Forfeited state**: a flag in a circle (56px; 48px in landscape), then "You forfeited" in Bricolage 700, then "Your score stays at P".
  - It fills the place of SET! and the No Set pill, centered.
  - The status slot above it keeps showing its panels, without actions.
- **Forfeited tag on rows and chips**:
  - Portrait chip: a badge like Locked, at top -8, right 4, 9px.
  - Rows: inline before the score.
    - landscape: 9px/700 uppercase, padding 1px 3px
    - computer: 10px, padding 1px 6px
    - game over standings at 34 and 44px rows: 10 and 12px
  - The entry is greyed as Locked is: muted text and the dot at 45%.

## New or changed rules

- In every playing state, the Forfeit control sits at the start of the top row: portrait and computer at the row's left end, landscape at the top-left of the board column, in the spare band above the cards, so nothing moves. That includes Claiming (mine), where it looks the same. It is gone once the player has forfeited. On the big screen there is none.
- Red is not used for Forfeit, so the v17 rule ("the one red button") is unchanged.
- A forfeited entry keeps its place in the live scoreboard and its rank by score in the standings, greyed, with the tag before the score. The podium carries no tag.
- In landscape rows the name gives way (ellipsis) first. The tag and the score never truncate.
- On the big screen the Forfeited pill takes the Locked pill's place, size and scale: 14px/600 at 1280, 20px/600 with padding 3 12 and radius 10 at 1920. On the small big screen it is the 10px/700 uppercase tag.

## Decisions the spec does not cover

- **Hide scores wording.** With Hide scores on, the confirm body and the Forfeited state read "Your score stays as it is." in place of the number.
- **Locked and forfeited at once.** A player who is locked and has forfeited shows Forfeited only, both on the big screen and on player screens.
- **No Set panels while forfeited.** The forfeiter's status slot keeps showing the No Set and Set found panels, without any action. During a No Set countdown, no pill is shown.

## Open questions

None

## Artboards added or changed

All six are added, in section 28 of the canvas, at y 77986.

- `forfeit-p8-dark.dc.html`: player screen, portrait, dark, playing, idle.
  - Shows the Forfeit control at the left of the top row, Sam Locked and Jonas Forfeited.
  - Callout: the control at rest, pressed and focused in both themes, where it sits in each playing state, and the chip tag spec.
- `forfeit-p8-confirm-light.dc.html`: player screen, portrait, light, while Alex calls SET!, with the Forfeit confirm open as a bottom sheet.
  - Callout: the Hide scores wording, the dark sheet, and every button state in both themes, pending included.
- `forfeit-p8-out-dark.dc.html`: player screen, portrait, dark, the forfeiter in the Forfeited state while Alex claims.
  - Callout: the state beside a No Set panel, a Set found panel and with Hide scores, plus game over standings at 32px rows in both themes, own and plain Forfeited rows.
- `forfeit-l-light.dc.html`: player screen, landscape, light, the forfeiter in the Forfeited state during a No Set countdown.
  - Callout: idle with the control, the confirm card, the same state in dark, and game over standings at 34px rows in both themes.
- `forfeit-c-dark.dc.html`: player screen, computer 1024 by 640, dark, idle, with the Forfeit confirm modal open.
  - Callout: the Forfeited state in the side column (dark), the confirm in light, the control's states, and game over standings at 44px rows in both themes.
- `forfeit-big-light.dc.html`: big screen 1280 by 720, light, playing, with a Locked row and a Forfeited row and their pills.
  - Callout:
    - the rail in dark
    - 1920 rows in both themes
    - the small big screen: portrait in dark, landscape in light with Hide scores on
    - the ended rail in both themes, with a Forfeited row
