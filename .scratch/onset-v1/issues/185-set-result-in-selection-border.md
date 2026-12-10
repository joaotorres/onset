# 185: Show a claim's picks and its result as the selection's border, not an overlay

Status: needs-triage
Kind: visual
Design gap: yes
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

When a player is selecting cards, show the selection on the screen as it happens.

When the player "confirms" the set, the confirmation of whether it's right or wrong should happen by changing the border of the selection: while it's being selected, use a yellow border. When the set is correct, use green border. When the selection is wrong, use a red border. That should happen instead of the "overlay" set that is shown currently, so that showing the right set doesn't prevent the users from seeing the board. Also show it for a couple of seconds longer so it gives other players more time to see the set that was picked.

## Comments

Design gap: showing the picks live is already decided (SPEC §11, Everyone else sees the picks, live), but SPEC decides the selecting color against the request and decides nothing about a result shown on the board, so the screens cannot be drawn until triage settles these in SPEC (§2 Round flow, §4 `flash_claim_id`, §6 Server-side timers, §8 Big screen Announcement band, §8 Player screen states 3, 4, 6 and 7, §10 Palette and meaning table, §11, §12). (1) Selecting color: SPEC §10 Palette and §11 What it looks like ring the claimer's picks in the claimer's player color on every other screen and keep the blue selected ring on the claimer's own screen, and §10's meaning table gives yellow only to the claiming scoreboard entry and the claimer's own claim bar. Which takes yellow: the pick ring on the other screens (replacing the caller's color), the claimer's own selected ring (replacing blue), or both? Do the band, the status panel and the SET! ring keep the caller's color? (2) Where the result border shows: the big screen board, every other player screen, the claimer's own screen, or a subset? §8 Player screen says other players' wrong claims show only on the scoreboard, with no banner: does a wrong claim's red border now show on every screen? (3) Correct Set and the deal: §2 Round flow removes the three cards and deals three new ones in the same update, so the found cards leave the board at once. Does the deal now wait until the green border's time ends, the board holding the found cards meanwhile? If so, what can players do during it: is SET!, a card tap or No Set open, can a found card be picked, does a bot's timer run, and what does the claimer's screen show? On a 15 or 18-card board, where no replacements come, do the found cards stay in place for the time and then go? For the Set that empties the deck or reaches 5 in First to 5, does Game over wait for the border? (4) Wrong and Time's up: the cards stay on the board, so the red border sits on them for its time. On Time's up with 0, 1 or 2 picks, does the red border go on those picks (nothing with none)? If another player calls SET! while the red border shows, does it clear at once? (5) How long: the announcement runs 3s today (`flash_claim_id` and `ClearClaimFlashJob`, `.found-set-flash`; the arrival outline `last_dealt`/`animate-arrive` for 3s too). The request asks for "a couple of seconds longer": how many seconds, and does the arrival outline lengthen with it? (6) What replaces the overlay: the player screen's found-set banner (state 7, over the board's top and the scoreboard in portrait) goes, in every layout? Where then does the player screen say who found the Set and the "+1" (the status slot, the scoreboard only)? Does the big screen's Correct band panel (the three cards, "Alex found a Set", "+1") and its Wrong panel (the cards, the reason, "−1") stay as they are, lose their cards, or go? Does the claimer's own locked-out panel ("Wrong! −1", the shake) stay?
