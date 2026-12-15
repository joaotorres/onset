# 232: Announce game status changes to screen readers

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Accessibility
Model:
Effort:
Changelog: Screen readers now read out who is calling SET!, No Set calls, found Sets and wrong claims as they happen, and confirm when the invite link is copied.

## Request

Announce game status changes to screen readers: the role=status panels are swapped in by Turbo replace so they are not announced; use one persistent live region per screen outside broadcast targets, keep countdown digits out of it, and route the Copy link feedback there (.scratch/onset-v1/reviews/a11y-20261214.md §4)

From the accessibility audit a11y-20261214 (WCAG 4.1.3, Level AA). A live region inserted already holding its text is not announced, so the player screen's claim, found, wrong and No Set panels are silent. The big screen band has no live region (lower priority). The countdown rewrites its digits every animation frame, which must stay out of the announced text.

## Spec references

- Shared: 8. Views & UX, "Announcements" (new, this ticket)
- Shared: 7. Realtime: Action Cable + Turbo Streams > Hooks that must survive any markup change (the Announcements bullet, new, this ticket)
- 8. Player screen, 1. Waiting (Copy link: the live region line, this ticket) and 7. Set found (now points to Announcements)
- 8. Big screen, Announcement band (the panels whose words are read: unchanged)
- Hide scores (no "+1" or "−1" anywhere in the page while hidden: unchanged)

## Scope

- Player screen view (`controllers/show`) and big screen view (`games/show`): each renders one live region, `role="status"`, `sr-only`, empty, inside `main` and outside every hook root (`#controller_status`; `#board`, `#scoreboard`, `#announcement`, `#start_button`, `#room_tile`), with a small Stimulus controller on it
- The state bodies that have a sentence carry it in `data-announce` on one element inside their hook root, rendered by the server: on the player screen the claim (mine), someone else claiming, No Set countdown, refused, Set found and locked out states (one sentence per render of `#controller_status`, though claim (mine) draws its panel twice, the portrait status slot and the landscape and computer claim block); on the big screen the band's claiming, No Set, refused, correct and wrong / time's up panels. Sentences exactly as SPEC Announcements words them, names and "You" as the panel shows them, a bot's name as it is
- The controller reads the sentence after each redraw of its screen's hook root (a stream render the version check lets through, §7) and writes it into the region only when it differs from the last one taken, the empty sentence of a state with none included, so a returning sentence is read again. On connect it records the page's current sentence without writing it
- Drop `role="status"` from every element inside a hook root: the six panels in the status panel partial and the claim block in the controller status partial. That is every live role in a replaced region: the search found the others (the landing's notice, the form pages' `role="alert"` error boxes, the delete account notice) on page loads, which are read as the page loads and are not this flaw
- `invite` controller: on a copy it also writes "Link copied" or "Couldn't copy the link" to the player screen's region; the button's visible label and its 2s reset stay as they are; a share sheet writes nothing
- Hide scores: the sentence follows `Game#scores_visible?` as the panels do, so no "+1" or "−1" in `data-announce` while scores are hidden
- Specs that find the panels by `role="status"` (among them `spec/requests/hide_scores_spec.rb`, `spec/requests/players/no_set_refusal_spec.rb`, `spec/requests/games/caller_shades_spec.rb`, `spec/requests/games/bot_mark_in_play_spec.rb` and the `player_screen_theme` and `caller_shades` system specs) move to another hook on the panel, such as `data-status-slot` or a new `data-panel` attribute; `account_deletion` specs keep theirs, that notice is unchanged
- Must not touch: how any panel looks, the countdown controller, the hook roots' ids and `data-version`, the settings menu, the h1 and title of 231, the card names of 229

## Acceptance criteria

- `GET /games/:code/controller` and `GET /games/:code` each have exactly one `[role=status]`, empty, with the `sr-only` class, not a descendant of any hook root; no element inside `#controller_status` or `#announcement` has `role="status"`, `role="alert"` or `aria-live`, in every state
- The player screen's `#controller_status` carries `data-announce` with: "Your SET! Tap 3 cards" for the claimer; "NAME is calling SET!" for everyone else; "No Set called by NAME" during the No Set countdown, whatever the vote count; "NAME says there's a Set" or, for the refuser, "You say there's a Set" during the block; "NAME found a Set, +1" or, for the finder, "You found a Set, +1" while the found Set shows; "Wrong! −1", "Wrong!", "Time's up! −1" or "Time's up!" on the locked-out player's own screen as the panel reads; and none (absent or empty) while idle, waiting and at game over
- The big screen's `#announcement` carries `data-announce` with "NAME is calling SET!", "NAME called No Set", "NAME says there's a Set", "NAME found a Set, +1", "NAME, Wrong! Not a Set, locked out for N seconds, −1" and "NAME, Time's up! 2 cards picked, not 3, locked out for N seconds, −1" (the reason as the band words it, "−1" only for a penalized claim), and none while idle, waiting or ended
- No sentence carries countdown seconds, "agreed", a pick count or the hint
- In a Hide scores room no `data-announce` contains "+1" or "−1" while the game runs
- In a browser, a broadcast that changes the state (another player calls SET!) puts that sentence in the player screen's region and the big screen's; a further redraw with the same sentence (a No Set vote) leaves the region's text as it was; after the claim resolves and play goes idle, the next SET! call by the same player writes the sentence again; the page loads with the region empty, mid-claim included
- In a browser, Copy link on the waiting screen puts "Link copied" in the region, and the button still reads "Copied ✓" for 2s
- The existing specs, with their selectors moved off `role="status"`, stay green; every panel looks as before

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- A request spec, `spec/requests/announcements_spec.rb`, for the markup criteria: the one region per screen and its place (Nokogiri, `ancestors` against the hook ids), no live role inside a hook root, and `data-announce` per state on both screens, a Hide scores room included
- A system spec, `spec/system/announcements_spec.rb`, for the region's behaviour: a state change writes the sentence, a same-sentence redraw leaves it, a returning sentence is written again, the page opens with it empty, and Copy link writes "Link copied" (stub the clipboard as `waiting_invite/copy_link_spec.rb` does)

## Out of scope

- Announcing the game's start, its end, the waiting room's joins and votes (Deferred below)
- `aria-live="assertive"` or `role="alert"` for any game state
- Changing a panel's look or words, or the button's visible "Copied ✓"
- A live region on any page other than the two game screens

## Comments

Decided: SPEC Shared: 8. Views & UX gains an "Announcements" paragraph naming the region, when it reads and every sentence, §7 Hooks gains the matching bullet, and the Player screen's Copy link and Set found lines point to it, because a screen reader user notices every one of these. Instead of: "No spec change" under the audit's note.

Decided: one polite `role="status"` region per screen, empty at load and outside every broadcast target, with the sentence carried in `data-announce` inside the replaced region, the audit's own fix. Instead of: keeping `role="status"` on each panel, which Turbo's replace leaves unread.

Decided: the sentence is the panel's words without the counters (no seconds, "n/m agreed", pick count or hint), and is read only when it differs from the last, because a vote or a pick redraws the panel and a ring rewrites its digits every frame, which would read out a stream of numbers. Instead of: reading the panel's whole text on every redraw.

Decided: polite, not assertive, because an interrupting voice on every claim would cut off whatever the player was having read, and the claim's 15 seconds leave time to wait. Instead of: `role="alert"` or `aria-live="assertive"`.

Decided: the state a page opens on is not read out, because the reader reads the page itself on load and the status slot is in it. Instead of: writing the current sentence on connect.

Decided: Copy link writes "Link copied" or "Couldn't copy the link" to the region, because the visible "Copied ✓" reads its check mark aloud and some readers ignore a focused button's name change; a completed share sheet writes nothing, the system sheet having answered. Instead of: relying on the button's label change.

Decided: the big screen's band is in scope, as the request says, though it is rarely read by a screen reader: one region and the same controller cost little more there. Instead of: leaving it for a follow-up.

Decided: the fix covers every live role inside a replaced region: the six status panels and the landscape and computer claim block, which the audit did not list; the landing's notice, the form pages' error boxes and the delete account notice render with their page and are not this flaw. Instead of: the six panels the audit names.

Decided: Priority normal, because play still works for a sighted player and the flaw is Level AA, but a screen reader user cannot follow a claim at all. Instead of: high, kept for 229. Feature "Accessibility", shared with 229 to 237. Model left empty: a small Stimulus controller and markup, nothing others depend on.

Decided: the game's start and end and the waiting room's changes are left for a request of its own, because the request names the status panels, the band and Copy link, and a sentence for each of those screens is a choice of its own. Instead of: adding them here.

Deferred: Announce the game's start and end to screen readers on the player screen and the big screen through the live region of ticket 232: a sentence when the waiting screen gives way to play and the winner line ("Alex wins", "It's a tie") when the game ends, and decide whether joins and ready votes in the waiting room are read too. Filed as 238.

Decided: the sentence sits in `data-announce` on the panel element itself, which also gains a `data-panel` hook that the moved specs select by (the claimer's portrait bar carries it; the landscape and computer claim block, the panel's second drawing, carries none), because one attribute per state keeps "one sentence per render". Instead of: a separate hidden element per state.

Decided: when the region takes the empty sentence of a state with none (idle), it empties its text too, so a returning sentence is a real change the reader announces, not the same text written again. Instead of: leaving the last sentence in the region while idle.

Decided: the region listens for `turbo:before-stream-render` on its hook root and reads the sentence after the render, so a stream the version check drops leaves the sentence as it was; Copy link reaches it through an `announcer:say` event. Instead of: a MutationObserver on the page.
