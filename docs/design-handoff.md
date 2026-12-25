# Design handoff

Where the design tool's work lives and what it was last given.

## Design links

- Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM (private, created 2026-10-12)
- Handed off: docs/design-system.md v32, 2026-12-25 (return in `.scratch/onset-v1/design/20261225-271/return.md`)
- Components (each also a board): Main (landing), Join, Waiting, PlayPortrait, PlayLandscape, PlayComputer, PlayPortraitRefusal, PlayLandscapeRefusal, PlayComputerRefusal, GameOver, BigScreen. Themed components (v6, props for theme, palette, state and menu; each a board at light and Classic): LandingTh, JoinTh, HowToPlayTh, WaitingTh, PlayPortraitTh, PlayLandscapeTh, PlayComputerTh, GameOverTh, BigScreenTh, and SettingsMenu. Every other board imports one of them with a state, but the `bot-*` boards (v8), the `claim-*` boards (v12), the `hide-*` boards (v13), the `deck-*` boards (v14), the `back-*` boards (v15), the `acct-*` boards (v16), the `me-*` boards (v17), the `top-*` boards (v18), the `result-*` boards (v19) and the `auto-*` and `lvl-*` boards (v20) and the `name-*` boards (v21) and the `small-big-*` boards (v22) and the `roster-*` boards (v23) and the `top-wait-*`, `top-play-*` and `top-over-*` boards (v24; the v18 `top-*` boards are the account-link pages) and the `cog-*` and `tap-sheet-*` boards (v25) and the `rank-*`, `seg-*`, `cb-palette-sheet` and `cb-play-p8-light` boards (v26) and the `forfeit-*` boards (v27) and the `win-*` and `arrive-*` boards (v28) and the `notice-*` boards (v29) and the `tv-*` boards (v30) and the `opt-*` boards (v31) and the `leave-*` boards (v32), which are self-contained, but `me-settings-theme`, which imports SettingsMenu. Board files are `project/<name>.dc.html`

| Screen | Tickets | Boards | State |
|---|---|---|---|
| Landing | 08 | landing-phone, landing-phone-quick, landing-phone-notfound, Main, landing-desktop-quick, landing-desktop-notfound | built |
| Join page | 08 | Join, join-creator, join-name-blank, join-taken, join-started, join-full | built |
| Player screen, Waiting, portrait | 10 | waiting-p-1, Waiting, waiting-p-voted, waiting-p-failed, waiting-p-share, waiting-p-qr | built |
| Player screen, Waiting, landscape and computer | 10 | waiting-l-1, waiting-l-8, waiting-l-voted, waiting-l-qr, waiting-c-1, waiting-c-8, waiting-c-voted, waiting-c-qr | built |
| Player screen, play, portrait 8/18 | 09 | PlayPortrait, play-p8-deck-empty, -claiming, -other, -noset, -agreed, -wrong, -timeup, -found, -arrive | built |
| Player screen, play, portrait 3/12 | 09 | play-p3-idle, play-p3-deck-empty, -claiming, -other, -noset, -agreed, -wrong, -timeup, -found, -arrive | built |
| Player screen, play, landscape | 09 | PlayLandscape, play-l-deck-empty, -claiming, -other, -noset, -agreed, -wrong, -timeup, -found, -arrive | built |
| Player screen, play, computer | 09 | PlayComputer, play-c-deck-empty, -claiming, -other, -noset, -agreed, -wrong, -timeup, -found, -arrive | built |
| Player screen, Game over, portrait | 07 | GameOver, gameover-p-voted, -tie, -win, -long | built |
| Player screen, Game over, landscape and computer | 07 | gameover-l-second, -voted, -tie, -win, -long; gameover-c-second, -voted, -tie, -win, -long | built |
| Player screen, play, No Set refusal, portrait 8/18 | 21 | PlayPortraitRefusal, play-p8-refuse-locked, play-p8-blocked, play-p8-blocked-self | built |
| Player screen, play, No Set refusal, landscape | 21 | PlayLandscapeRefusal, play-l-blocked | built |
| Player screen, play, No Set refusal, computer | 21 | PlayComputerRefusal, play-c-blocked | built |
| Big screen, during play | 21 | BigScreen | built |
| Player screen, play, claiming with Submit, every layout | 37 | play-p8-, play-p3-, play-l- and play-c- each with -claim0, -claiming, -claim2, -claim3, -submitted (PlayPortrait, PlayLandscape, PlayComputer states claiming0, claiming2, claiming3, submitted) | built |
| Foundations: light theme sheet, card colors sheet | 40, 41 | LightSheet, CardColorsSheet | built |
| Foundations: dark contrast sheet | 46 | DarkSheet | built |
| Settings menu, landing and join page | 40, 41 | SettingsMenu (changed for 143, below), s-landing-p-dark, -p-dark-open, -p-light-open, s-landing-d-dark, -d-dark-open, -d-light-open, s-join-dark-open, s-join-light-open | built |
| Settings menu, player screen | 40, 41 | s-waiting-p-dark-open, s-waiting-p-light-open, s-play-p-dark, -p-dark-open, -p-light-open, -p-picked-light, -p-picked-cb, s-gameover-p-dark, s-play-l-dark, s-play-c-dark, -c-dark-open, -c-light-open | built |
| Settings menu, big screen | 40, 41 | s-big-dark, s-big-dark-open, s-big-light-open | built |
| Landing and join page, light | 40, 41 | l-landing-p, l-landing-p-notfound, LandingTh, l-landing-d-quick, JoinTh, l-join-creator, -taken, -started, -full | built |
| How to play, light and dark | 39, 40, 41 | l-htp-p, s-htp-p-dark, HowToPlayTh, d-htp-d | built |
| Player screen, Waiting, light | 40, 41 | WaitingTh, l-waiting-p-voted, l-waiting-p-qr, l-waiting-l-8, l-waiting-c-8 | built |
| Player screen, play, portrait 8/18, light | 40, 41 | PlayPortraitTh, l-play-p-deck-empty, -claim3, -submitted, -other, -refusal, -agreed, -blocked, -wrong, -found, -arrive | built |
| Player screen, play, landscape and computer, light | 40, 41 | PlayLandscapeTh, l-play-l-claim3, -other, -refusal, -wrong, -found; PlayComputerTh, l-play-c-claim3, -other, -refusal, -wrong, -found | built |
| Player screen, Game over, light | 40, 41 | GameOverTh, l-gameover-p-voted, l-gameover-l, l-gameover-c | built |
| Big screen, light, and dark waiting and ended | 40, 41 | l-big-waiting4, l-big-waiting1, d-big-waiting4, d-big-waiting1, BigScreenTh, l-big-claiming, -noset, -refused, -correct, -wrong, -deck-empty, -ended, d-big-ended | built |
| Color-blind card colors, player screen and landing | 41 | cb-play-p-dark, -light, cb-play-p-claim2-dark, -light, cb-play-p-found-dark, -light, cb-play-c-dark, -light, cb-landing-p-dark, -light, cb-landing-d-dark, -light | built |
| Color-blind card colors, big screen and How to play | 41 | cb-big-correct-dark, -light, cb-htp-d-dark, -light | built |
| Static error pages, dark and light | 42 | err-404-p-dark, err-404-p-light, err-500-d-dark, err-500-d-light | built |
| Bots: big screen waiting, claiming and ended | 47 (68, 69, 70) | bot-big-waiting8-light, bot-big-botsonly-dark, bot-big-claiming-light, bot-big-ended-dark | built |
| Bots: player screen waiting (host), play and game over | 47 (68, 69, 70) | bot-waiting-p-alone-light, bot-waiting-p8-dark, bot-waiting-l7-dark, bot-waiting-c7-light, bot-play-p8-other-dark, bot-gameover-p-light | built |
| Bots: big screen waiting, remove control and long-name pills | 48, 73 | bot-big-long800-light, bot-big-long720-dark, bot-big-one-light (a callout of a bot pill at 1920 beside the screen) | built |
| Bots: player screen waiting (host), remove control | 48 | bot-remove-p8-dark, bot-remove-l7-light, bot-remove-c7-dark | built |
| Claiming, big screen, caller's color and pick rings | 104, 105 | claim-big-dark, claim-big-bot-light | built |
| Claiming, player screen, caller's color and pick rings | 104, 105 | claim-p8-dark, claim-l-light, claim-c-dark | built |
| Claiming, caller colors sheet (the shade rule and the pick ring on the 8 colors) | 104, 105 | claim-colors-sheet | built |
| Hide scores: landing, desktop and phone (the checkbox, its three looks in a callout) | 109 | hide-landing-d-dark, hide-landing-p-light | built |
| Hide scores: big screen, waiting and Correct (the placeholder at every size on every fill in a callout) | 109 | hide-big-waiting-light, hide-big-correct-dark | built |
| Hide scores: player screen, Waiting | 109 | hide-waiting-p8-dark | built |
| Hide scores: player screen, play, portrait, landscape (found-set banner) and computer | 109 | hide-play-p8-light, hide-play-l-dark-found, hide-play-c-light | built |
| Deck levels: landing, desktop and phone (the second checkbox) | 110 | deck-landing-d-light, deck-landing-p-dark | built |
| Deck levels: big screen, playing (the deck line at all three levels in a callout) and waiting (two option lines) | 110 | deck-big-play-dark, deck-big-waiting-light | built |
| Deck levels: player screen, Waiting (two lines) | 110 | deck-waiting-p8-light | built |
| Deck levels: player screen, play, portrait (the line at all three levels and layouts in a callout), landscape and computer | 110 | deck-play-p8-dark, deck-play-l-light, deck-play-c-dark | built |
| Leaving after the game: big screen, Ended at 1920 (the link at rest, hovered and focused in both themes in a callout) and at 1280×720 with a wrapped headline | 123 | back-big-ended-1920-dark, back-big-ended-720-light | built |
| Leaving after the game: player screen, Game over, portrait, landscape (voted) and computer | 123 | back-over-p-dark, back-over-l-light, back-over-c-dark | built |
| Accounts: login steps and the login link page (each field's states, the expired link, in both themes in callouts) | 128 (130, 132) | acct-login-email-p-dark, acct-login-code-d-light, acct-login-link-p-light | built |
| Accounts: stats as the 448px form page, with numbers and empty (the tiles at 448px with no correct Set yet in a callout); superseded by the me-stats boards | 128 (134) | acct-stats-p-dark, acct-stats-empty-d-light | built |
| Accounts: landing account line, desktop logged in and phone guest (the guest line and a long email in a callout); the line ended with 165, history | 128 (130) | acct-landing-d-dark, acct-landing-p-light | built |
| Accounts: join page account line and Continue as NAME (the guest line and the creating browser in a callout) | 128 (133) | acct-join-p-dark, acct-join-continue-p-light | built |
| Account pages: stats as a content page, desktop with numbers and three color dots, phone empty with no name (Back, the links and Log out focused, a long email and one dot in callouts) | 144, 145, 129 | me-stats-d-dark, me-stats-p-light | built |
| Account pages: name and colors, phone (three marked, empty, the name error, the base error box and swatch focus in both themes in a callout) | 145 | me-name-p-dark | built |
| Account pages: delete account confirm, phone (dark and both controls focused in a callout) | 129 | me-delete-p-light | built |
| Account pages: landing after deleting, phone, whole page (the light notice and its desktop place in a callout) | 129 | me-landing-deleted-p-dark | built |
| Settings menu: segments sized to their labels (the SettingsMenu component changed in place; each Theme option and focus in both themes, and the menu at 375 and 320 wide) | 143 | SettingsMenu, me-settings-theme | built |
| Account links at the top: landing, phone guest and desktop logged in (the logged-in row, focus, the guest Log in and the notice after deleting in callouts); the landing's account line ended | 165 | top-landing-p-light, top-landing-d-dark | built |
| Account links at the top: join page, phone, logged in (the guest top and foot and the Continue top in a callout; the account line under Join kept) | 165 | top-join-p-dark | built |
| Account links at the top: How to play, phone (the guest row, focus and the desktop rows in a callout) | 165 | top-htp-p-light | built |
| Account links at the top: stats, phone (Log out in the nav row, Delete account alone at the foot; the desktop row and foot in a callout) | 165 | top-stats-p-dark | built |
| Account links at the top: name and colors, phone (the delete account page's top and the 448px row in a callout) | 165 | top-name-p-light | built |
| A claim's result on the cards: big screen, found Set, light (the Correct band with no cards; the claim border's reference sheet in a callout: the three borders at four sizes, both themes and palettes, the arrival stack, the light edge, focus and the ratios) | 185 | result-big-correct-light | built |
| A claim's result on the cards: big screen 1280×800, time's up, dark, Color-blind, 15 cards | 185 | result-big-timeup-dark | built |
| A claim's result on the cards: player screen, portrait, found Set, dark (the Set found panel at three sizes, both themes, the finder's and Hide scores variants and a locked viewer's SET! in a callout) | 185 | result-p8-found-dark | built |
| A claim's picks on the cards: player screen, portrait, own claim, light (yellow border, no scale, the arrival stack) | 185 | result-p-mine-light | built |
| A claim's picks on the cards: player screen, landscape, someone else claiming, light, Color-blind | 185 | result-l-other-light | built |
| A claim's result on the cards: player screen, computer, own wrong claim, dark (another player's wrong claim and the dark Time's up in a callout) | 185 | result-c-wrong-dark | built |
| Settings menu: Name and colors link, landing phone, dark, logged in, menu open (the link at rest and focused in both themes and the join page's menu in light in a callout) | 193 | auto-menu-p-dark | built |
| A bot from the landing: desktop, light, guest, Easy (No bot, Medium, Hard and focus in both themes in a callout), and phone, dark, logged in, the whole 815px page | 197 (split from 194) | lvl-landing-d-light, lvl-landing-p-dark | built |
| Level control: big screen 1280×720, dark, waiting, 8 long names with 3 bots (the control's looks in both themes and a 1920 pill in a callout) | 198 (split from 194) | lvl-big-720-dark | built |
| Level control: host's player screen, Waiting, portrait dark and landscape light (the computer row's looks in a callout; the roster's word control and 6px gap superseded by the `name-*` boards, v21) | 198 (split from 194) | lvl-wait-p8-dark, lvl-wait-l7-light | built |
| Bot name room, the level meter: host's player screen, Waiting, portrait dark (the bot rows at rest and focused for each level in both themes in a callout), landscape light, computer dark (the light row at rest, hovered and focused in a callout) | 199 | name-wait-p8-dark, name-wait-l7-light, name-wait-c7-dark | built |
| Big screen on small windows: portrait and landscape phones, waiting (portrait dark, landscape light), claiming, No Set, ended and the settings menu open | 205 | small-big-waiting-p-dark, small-big-waiting-l-light, small-big-claiming-p-dark, small-big-noset-l-light, small-big-ended-p-light, small-big-menu-l-dark | built |
| Player screen, Waiting, one numbered row per player: host portrait dark, landscape light, computer 1024×640 dark (Show QR kept) and 1280×800 light (the QR on screen), a guest portrait light; no ✓ on bot rows, the level control as a button, smaller add-bot buttons, no header score in a Hide scores room | 212, 213, 216, 217, 218 | roster-wait-p8-dark, roster-wait-l7-light, roster-wait-c8-dark, roster-wait-c8-tall-light, roster-wait-p4-guest-light | built |
| Player screen, top row: "Room CODE" and the settings button at the top right, no footer; Waiting, play and game over in portrait, landscape and computer, the menu open on three | 214 | top-wait-p8-dark, top-wait-l7-light, top-wait-c8-dark, top-play-p8-dark, top-play-l-light, top-play-c-dark, top-over-p-dark, top-over-l-light, top-over-c-dark | built |
| Big screen, the settings button at the top right: 1280×720 waiting dark (above the add-bot tile) and playing light (beside the 344px room tile, the menu and the 1920 tile in callouts), P1 waiting dark (the top row above Players), L1 playing light (beside the 180px room tile, the menu open) | 215 | cog-big-wait720-dark, cog-big-play720-light, cog-small-wait-p-dark, cog-small-play-l-light | built |
| Tap feedback reference sheet: every control family at rest, pressed, pending and disabled at its built sizes, dark and light | 219 (220, 221, 222) | tap-sheet-dark, tap-sheet-light | built |
| Podium rank on a gray-950 chip: big screen 1280×720 Game over light (the chip on all 8 presets in both themes at 48 and 22px and a tie in a callout), and the small window portrait dark | 233 | rank-big-ended-light, rank-small-ended-p-dark | built |
| Dark selected segment on gray-500: player screen portrait, settings menu open, and the desktop guest landing (every segment state on the four tracks in a callout) | 234 | seg-menu-p-dark, seg-landing-d-dark | built |
| Color-blind blue and orange darkened to 3:1: the palette reference sheet (shapes, shadings, simulations, marks, settings chip, nearness) and the player screen portrait light, 8 players, 18 cards | 235 | cb-palette-sheet, cb-play-p8-light | built |
| Forfeit: the control in the top row, the confirm, the Forfeited state and the Forfeited tag on the player screen in portrait, landscape and computer, and the Forfeited pill on the big screen | 241 (246, 247) | forfeit-p8-dark, forfeit-p8-confirm-light, forfeit-p8-out-dark, forfeit-l-light, forfeit-c-dark, forfeit-big-light | built |
| Win by 2: the landing row under the First to 5 toggle on desktop and phone, and the third option line on the big screen's waiting hero at 1280×720 and the player Waiting portrait | 242 | win-landing-d-light, win-landing-p-dark, win-big-wait720-dark, win-wait-p8-light | built |
| The arrival outline in cyan: the player screen portrait dark with the outline reference sheet, and the big screen 1280×800 light | 244 | arrive-p8-dark, arrive-big-light | built |
| The forfeit notice: "Alex forfeited" in the big screen's band at 1280×800 light, 1920×1080 dark and the small windows' compact band (P1 dark, L1 light), and in the player screen's status slot in portrait dark, landscape light and computer dark, on an idle and a forfeited viewer's screen | 245 | notice-big-light, notice-big1080-dark, notice-small-big-p-dark, notice-p8-dark, notice-l-light, notice-c-dark | built |
| TV screen, dark: the code form at 1920×1080 (each control's states and 1280×720 in callouts), waiting and playing at 1280×720, playing at 1920×1080 in Color-blind, the band sheet (every panel at both sizes) and ended at 1920×1080 (a tie, nobody voted and 1280×720 with a long name in callouts) | 257 (260, 261, 262, 263, 264) | tv-code-1080-dark, tv-wait-720-dark, tv-play-720-dark, tv-play-1080-dark, tv-band-sheet-dark, tv-ended-1080-dark | built |
| TV screen, creating a room: the start page at 1920×1080 with Create a room (each control's states and 1280×720 in callouts), and a room nobody has joined at 1280×720 (the first join and the hero with option lines in callouts) | 266 | opt-tv-start-1080-dark, opt-tv-empty-720-dark | built |
| Game options on the host's Waiting: the button at rest in portrait dark and computer dark (its states, and a host alone in a TV room, in callouts), and the sheet open in portrait light and landscape light (every choice's states, Standard, 640×360, and computer in callouts) | 266 | opt-wait-p8-dark, opt-open-p8-light, opt-open-l7-light, opt-wait-c8-dark | built |
| The way out of a room on the big screen: Back to the main screen at 1280×720, waiting in dark and playing in light (1920×1080 in callouts), and on small windows, P1 waiting in dark and L1 playing in light (the other state, 360×640 and 640×360 in callouts; P2, L2 and L3 in words) | 271 | leave-big-wait720-dark, leave-big-play720-light, leave-small-p-dark, leave-small-l-light | exploring |
| The way out of a room on the TV screen: Back to the start page in the status row, playing at 1280×720 and waiting at 1920×1080 (its states and the row's messages in callouts) | 271 | leave-tv-play-720-dark, leave-tv-wait-1080-dark | exploring |
