# 238: Announce the game's start and end to screen readers

Status: deployed
Kind: behavioural
Blocked by: 232
Priority: low
Feature: Accessibility
Model:
Effort:
Changelog: Screen readers now hear when the game starts and ends, who won, and how many players are in the waiting room.

## Request

Deferred from 232. Announce the game's start and end to screen readers on the player screen and the big screen through the live region of ticket 232: a sentence when the waiting screen gives way to play and the winner line ("Alex wins", "It's a tie") when the game ends, and decide whether joins and ready votes in the waiting room are read too

## Spec references

- Shared: 8. Views & UX, "Announcements" (the game's start and end and the waiting room, new, this ticket)
- Shared: 7. Realtime: Action Cable + Turbo Streams > Hooks that must survive any markup change (the Announcements bullet: `data-announce-status`, new, this ticket)
- 8. Player screen, 1. Waiting and 8. Game over (pointers to Announcements, this ticket)
- 8. Big screen, Ended (pointer to Announcements, this ticket)

## Scope

Builds on ticket 232's live region, its Stimulus controller and the `data-announce` sentences; it changes none of 232's play sentences.

- Player screen `#controller_status` and big screen `#announcement`: each root carries the room's status in `data-announce-status` (`waiting`, `playing`, `ended`) in every state
- Player screen `data-announce`, inside `#controller_status`:
  - Waiting, before the player's own ready vote: "N players in the room", N counting every player the roster lists, bots included ("1 player" never shows: alone it is "Waiting for more players to join", without the ellipsis)
  - Waiting, once voted: "Ready, waiting for n more", n as the voted line counts it (`Game#ready_waiting_count`)
  - Game over: "Game over. " then the winner line as it reads, without the ★ and the bot mark: "Game over. Alex wins with 9", "Game over. You win with 9" for the player who is the sole winner, "Game over. Tied for first at 9". The same whether or not the player has voted Play again
- Big screen `data-announce`, inside `#announcement`, while ended: "Game over. Alex wins" or "Game over. It's a tie", the headline's words. None while waiting
- The region's controller: when a redraw's `data-announce-status` is `playing` and the last status it took was `waiting` or `ended`, it writes "The game has started", followed by that redraw's own sentence after a space when it has one. Otherwise it keeps 232's rule (write only when the sentence differs from the last one taken). On connect it records the status and the sentence without writing
- Must not touch: how any panel or screen looks, the sentences 232 defines for play, the countdown controller, the hook roots' ids and `data-version`, the h1 and titles of 231

## Acceptance criteria

- `#controller_status` and `#announcement` carry `data-announce-status` equal to the game's status, waiting, playing and ended
- The player screen's waiting `#controller_status` carries `data-announce` "Waiting for more players to join" alone in the room, "3 players in the room" with two others (one of them a bot) before voting, and "Ready, waiting for 2 more" after voting with two people yet to vote
- The player screen's ended `#controller_status` carries "Game over. Alex wins with 9", "Game over. You win with 9" on the sole winner's own screen and "Game over. Tied for first at 9" on a tie, unchanged after that player's Play again vote; a bot winner's name as it is
- The big screen's ended `#announcement` carries "Game over. Alex wins" or "Game over. It's a tie"; the waiting `#announcement` carries none
- No waiting or start sentence carries a score; in a Hide scores room the game-over sentence carries the winner's score, as the revealed screen does
- In a browser: the last ready vote puts "The game has started" in the player screen's region and the big screen's; a join on the player screen's waiting room writes "3 players in the room"; another player's vote before the player's own leaves the region as it was; after the player's own vote, a further vote writes "Ready, waiting for n more"; the game's end writes the game-over sentence on both screens and a Play again vote leaves it; Play again's restart writes "The game has started" again; a page opened on the waiting room, mid-play or on game over has its region empty
- 232's specs stay green

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- Request spec cases, in 232's `spec/requests/announcements_spec.rb` or a sibling file if that one passes 8s: `data-announce-status` per state on both screens, the waiting sentences (alone, before and after the vote, a bot counted) and the game-over sentences (a winner, the winner's own screen, a tie, after a Play again vote, a Hide scores room) on both screens
- A system spec, `spec/system/announcements_start_end_spec.rb`, for the region: the start written on both screens on the last vote, a join and a post-vote vote written, a pre-vote vote not written, the end written and a Play again vote not, the restart written again, the page opening with it empty

## Out of scope

- Reading the Play again vote count on the game over screen (Deferred below)
- Reading the waiting room's joins and votes on the big screen
- Any new visible text, a change to a panel's or a line's words, `aria-live="assertive"`
- A live region on any page other than the two game screens

## Comments

Decided: SPEC Shared: 8. Views & UX, Announcements gains the start, the end and the waiting room sentences, §7 Hooks gains `data-announce-status`, and Player screen Waiting and Game over and Big screen Ended point to it, because a screen reader user notices each. Instead of: "No spec change" under 232's paragraph, which said the waiting screen and game over have no sentence.

Decided: the start is read as "The game has started" on a redraw that moves the room's status into playing, which the region tells from a `data-announce-status` on the hook root, because the idle state that follows the start has no sentence of its own and must stay silent after every claim. Instead of: a sentence on the first idle render, which the server cannot tell from later idle ones without new state.

Decided: game over reads "Game over." and the screen's own winner line without the ★ (the player screen's with its score and "You win", the big screen's headline), because that is what each screen shows and the ★ would be read as "star". Instead of: one shared sentence for both screens.

Decided: the waiting room is read on the player screen as its words change: the room's size until the player votes, then the voted line "Ready, waiting for n more", because a sighted player sees each join and, once voted, the count down to the start, and the waiting room is quiet otherwise. Another player's vote before one's own is not read, since the screen shows it only as a ✓. Instead of: reading nothing in the waiting room, or a sentence per vote naming the voter, which the room's state does not record.

Decided: the big screen reads the start and the end but no waiting changes, because its waiting room sits in `#board` and `#start_button`, which joins redraw without the band, and the big screen is rarely read by a screen reader. Instead of: watching `#board` on the big screen too.

Decided: Priority low, as a follow-up from 232 that fixes no broken behaviour; Blocked by 232, whose region and controller it extends. Feature "Accessibility", as 229 to 237. Model left empty: markup sentences and a small change to 232's controller, nothing others depend on. Instead of: normal, as 232.

Decided: the Play again vote count on the game over screen is left for a request of its own, because the request names the waiting room's votes only. Instead of: reading it here.

Deferred: Read the Play again vote count to screen readers on the player screen's game over through the live region of ticket 232: once the player has voted, "Ready, waiting for n more" as the voted line reads, so each further vote is read, as ticket 238 does for the waiting room. Filed as 239.

Deferred (batch spec-helpers): Move the live-region spec helpers into one shared context in spec/support that their callers include: `region`, `region_text`, `expect_region`, `connected`, `watch_region` and `writes`, now copied in spec/system/announcements_spec.rb, spec/system/announcements_start_end_spec.rb and spec/system/forfeit/forfeit_notice_spec.rb, and `sentences` and `player_sentence`, copied word for word in spec/requests/announcements_spec.rb and spec/requests/announcements_start_end_spec.rb (CLAUDE.md, Testing: a helper two spec files use lives in spec/support, never as a second copy). Filed as 251.
