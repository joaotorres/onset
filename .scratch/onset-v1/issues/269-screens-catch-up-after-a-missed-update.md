# 269: A game screen that missed a live update catches up by itself

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

A game screen that missed a live update catches up by itself, so the creator's computer never stays on the waiting room without SET! while the game plays.

Reported by the owner: "when starting a game on the computer the player that created the game couldn't control the game (no controls were appearing)".

Found by investigation, reproduced in a browser at 1440x900:

- The player screen changes only through live updates (every action answers 204), and nothing brings back an update sent while its connection was down or not yet up. The server has the game playing; the screen stays on "You're in" with no SET!, No Set or board, until a reload or the next update.
- Case 1: a room with a bot, I'm ready tapped before the page's stream subscriptions are confirmed. The game starts, I'm ready stays on the screen, and it stays so after the streams connect. A reload shows SET!.
- Case 2: the creator is ready, the connection drops, the other player taps I'm ready, the connection comes back. The creator's screen still reads "Ready, waiting for 1 more".
- The big screen (`/games/:code`) uses the same live updates, so the same flaw is expected there, not tried. The TV screen (`/tv/:code`) polls and is not affected.
- Not proven that this is the exact path the owner met: the ordinary flow with the streams connected (guest or logged-in creator, with a bot or a second person, started by the ready vote or by the big screen's Start game) shows the controls, the guest with a bot at five window sizes from 900x700 to 1440x900.

Wanted: whenever a game screen's stream connects or reconnects, it shows the room's current state with no tap and no reload, in every state of the room (waiting, playing, a claim, a found Set, game over).

## Comments
