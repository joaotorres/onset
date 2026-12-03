# 123: A way back to the main screen once the game ends

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Once the game ends, present an option to go to the main screen after the game, besides just "Play again".

## Comments

Design gap (settled): SPEC said nothing about leaving a room once the game has ended. Now settled in SPEC (Leaving after the game; §8 Big screen Ended; §8 Player screen state 8; §17 Custom events). No route change: it is a link.

Decided: the link shows on both the big screen's Ended state and every player screen's Game over, to anyone, because whoever finishes a game on a phone or at the TV has the same need and leaving needs no host check. Instead of: the player screen only, or the big screen only.

Decided: it is a link to the landing `/` with no request to the server and nothing changed in the room, so the player stays in the standings and the host keeps the `host_game` cookie, because it is the smallest change and the 30-second rule already lets the others restart without a player who has gone. Instead of: a "Leave room" action that removes the player, which needs a new route, rate limit and rules for the host leaving.

Decided: it opens in the same tab with no confirmation, because the game is over so nothing is lost and the host's "Use this screen as the big screen instead" link does the same. Instead of: a new tab, as "Join from this computer" does.

Decided: the label is "Back to the main screen", the request's own words, and the main screen is the landing; a text link quieter than Play again, its look and place left to the design pass. Instead of: "Leave room", which would suggest the player is removed.

Decided: the new action gets a `main_screen_opened` event with `screen` (`big_screen` or `player`), sent with `{ beacon: true }` since the page navigates away, because CLAUDE.md gives every new user-facing action a `jtTrack` event. Instead of: no event.

Decided: brief 20261203-123 draws five new boards (big screen Ended at 1920×1080 dark and at 1280×720 light with 8 players and a wrapped headline, and the player screen's Game over in portrait dark, landscape light and computer dark) and leaves the existing ended and game over boards (`d-big-ended`, `l-big-ended`, `bot-big-ended-dark`, `GameOver`, `s-gameover-p-dark`, `gameover-*`, `l-gameover-*`, `bot-gameover-p-light`) as they are, because the changes since they were drawn (tickets 72, 73 fit sizes, 108, 109, 110) sit in parts the link does not touch and the new boards are drawn from the code's sizes, which the brief states. Instead of: redrawing those boards, two of which are `exploring`.

Decided: one big screen Ended board stands for every big screen, host or not, because the built Ended state draws Play again on every big screen and the server refuses a non-host's press (SPEC §5, 403), so the link's place does not depend on the host. Instead of: a second board for a big screen without Play again.

Decided: Play again may rise as the link is added: it keeps its size, colors, place in the order and primacy, but not its pixel offset, because on the three player layouts it is the last thing above the footer, so a link under it lifts it by 44px, and on the big screen and the computer the centred column raises it by half of what the link adds. The owner chose this over holding Play again's position on the big screen and computer (the link hanging below the centred group), which fits portrait and landscape and the 1280×720 wrapped-headline case no better and needs another design round. Instead of: reading SPEC's "it never moves Play again" literally. The design entry v15 draws it so.

Design proposes: reword the SPEC line "it never moves Play again" (Leaving after the game, What it is) to "it never changes Play again's size, look or order, or makes it less prominent", because Play again must rise when the link is added (see the Decided line above). Instead of: leaving the literal wording, which no board can satisfy.

Design proposes: on the big screen's Ended podium a name wider than the 224px column (a 20-character winner at 30px bold) is shown on one line with an ellipsis, the headline above carrying the full name, because wrapping it would add 36px to the podium and take the 1280×720 wrapped case's fit with it. SPEC says only that the headline's name is never cut. Instead of: wrapping the podium name to two lines.

Design question: which 20-character names wrap the big screen headline at 1280px wide? The design tool could not measure it. By estimate a name of capitals such as "MAXIMILIANO WOLFGANG" wraps (about 660px plus " wins" about 110px against 744px), and a mixed-case name of the same length (about 490px) does not. The build should check this before the fit tests for the wrapped case are written (design-system Open questions).

Design question: if the build's lines run taller than the board's, the portrait game over screen at 375×667 with 8 players (9px of slack on the board) scrolls its standings list inside itself, which the spec allows (never the page) but loses the 8-rows-visible look. The design tool says the first thing to give up is the 12px gap above the Play again block, not the 44px link (design-system Open questions).

Design question: should SPEC say what a podium name wider than 224px does (cut with an ellipsis, as the board draws it, or wrapped)? If the build wraps it, the 1280×720 wrapped case no longer fits with the 20px link without a further step-down (design-system Open questions).
