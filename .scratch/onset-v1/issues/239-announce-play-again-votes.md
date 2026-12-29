# 239: Announce the Play again vote count to screen readers

Status: deployed
Kind: behavioural
Blocked by: 238
Priority: low
Feature: Accessibility
Model:
Effort:
Changelog: Screen readers hear "Ready, waiting for n more" on game over once you tap Play again, and each further vote.

## Request

Deferred from 238. Read the Play again vote count to screen readers on the player screen's game over through the live region of ticket 232: once the player has voted, "Ready, waiting for n more" as the voted line reads, so each further vote is read, as ticket 238 does for the waiting room

## Spec references

- Shared: 8. Views & UX, "Announcements" (the **Play again** sentences, this ticket)
- 8. Player screen, 8. Game over (the voted line's pointer to Announcements, this ticket)

## Scope

Builds on ticket 238's game-over sentence on the player screen and 232's region and controller; the controller needs no change, since its rule (write only when the sentence differs from the last one taken) already reads each new count.

- Player screen `#controller_status`, ended: once the player's own Play again vote is in (`game.start_voters.include?(player.id)`, the branch that shows the voted line), `data-announce` is "Ready, waiting for n more", n being `Game#play_again_waiting_count`, the number the visible "Ready ✓ · waiting for n more" line shows. Before the player's own vote it stays 238's "Game over. ..." sentence, whatever other players have voted
- 238's specs that assert the game-over sentence "unchanged after that player's Play again vote" change to expect the voted sentence
- Must not touch: the big screen (its Ended state shows no votes), the visible voted line and Play again button, the waiting room sentences, the region's controller, the hook roots' ids, `data-version` and `data-announce-status`

## Acceptance criteria

- On game over, before the player votes, `#controller_status` carries 238's "Game over. ..." sentence, unchanged after another player's Play again vote
- After the player's own vote, with two active players yet to vote, `#controller_status` carries `data-announce` "Ready, waiting for 2 more", the same n as the visible voted line; "Ready, waiting for 1 more" after a further vote
- The sentence carries no ✓ and no score, Hide scores room included
- The big screen's ended `#announcement` keeps "Game over. Alex wins" or "Game over. It's a tie" after any Play again vote
- In a browser: the player's own Play again vote writes "Ready, waiting for n more" in the player screen's region; a further vote by another player writes the new count; another player's vote before the player's own leaves the region as it was; the last vote's restart writes "The game has started"; a page opened on game over after voting has its region empty
- 232's and 238's specs stay green, 238's post-vote case updated as Scope says

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- Request spec cases, in 238's announcements request spec or a sibling file if that one passes 8s: the game-over sentence before the player's vote with another player voted, the voted sentence after the player's vote with two and then one active player to go (mark the others active with `last_seen_at`), a Hide scores room, and the big screen unchanged after a vote
- A system spec case, beside 238's `spec/system/announcements_start_end_spec.rb` (or a sibling if it passes 8s): the own vote written, a further vote written, a pre-vote vote not written, the restart written

## Out of scope

- Any Play again announcement on the big screen
- Reading which player voted, or other players' votes before the player's own
- Any new visible text, or a change to the voted line's words
- `aria-live="assertive"`

## Comments

Decided: SPEC Shared: 8. Views & UX, Announcements replaces "A Play again vote redraws game over with the same sentence, so it reads nothing" with a **Play again** sentence, and Player screen 8. Game over points to it, because a screen reader user notices it. Instead of: "No spec change" under 238's game-over rule.

Decided: after the player's own vote the game-over sentence is replaced by "Ready, waiting for n more", n being `Game#play_again_waiting_count` as the visible line shows it, and other players' votes before one's own are not read, as 238 decided for the waiting room, because game over shows no one else's vote until the player has voted. Instead of: reading every vote, or keeping "Game over." in front of the count.

Decided: the big screen reads no Play again votes, because its Ended screen shows none and its Play again restarts the room at once. Instead of: a vote count sentence on the big screen.

Decided: Priority low, as a follow-up from 238 that fixes no broken behaviour; Blocked by 238, whose game-over sentence it changes. Feature "Accessibility", as 232 and 238. Model left empty: one markup branch and spec cases. Instead of: normal.

Deferred (park): In `spec/system/announcements_start_end_spec.rb`, after the player's own Play again vote reload the player screen and expect the live region empty (the last clause of 239's browser criterion, which no spec checks), and drop the stale line 96 comment "Play again votes leave the sentence; the restart reads the start again". Parked in docs/tidy-backlog.md.
