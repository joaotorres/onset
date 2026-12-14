# 217: Player waiting roster: drop the pointless green check, make the bot level control distinct and clickable

Status: deployed
Kind: visual
Blocked by: 212
Priority: normal
Feature: Waiting room
Model:
Effort:
Changelog: In the waiting list on your player screen, bots no longer show a pointless ready check, and the host's bot level control now looks like a button with a cycle arrow.

## Request

In the player screen's waiting roster, the green check beside a player looks pointless. The bot level control (bars) looks very much like the deck-progress icon in "The deck shows as beginning, middle or end", so make the two clearly different, and the bot level control does not look clickable, so make it read as a control.

From the user's screenshot of player-waiting on a wide window, same screen as 212 (roster one player per row, numbered).

## Spec references

- `SPEC.md` "## 8. Player screen (`/games/:code/controller`)", state 1 Waiting: the Bots sentence ("Bots sit in the roster with their bot mark and no ✓...") and the roster paragraph ("...on a person's row, the ✓ once ready... A bot's row has no ✓")
- `SPEC.md` "## AI opponent" > "### Adding a bot", the Ready at once bullet (a bot's ✓ on the big screen's pills, none on the player screen's roster); "### Changing a bot's level", The control bullet (the level meter, same width at every level, hidden from assistive tech; its look the design pass's), unchanged
- `docs/design-system.md` "## Shared: Rules added in v23", the bot row bullet and the level control bullet; "## Components" > "### players/controller/_roster" (its v23 sentence), "### Remove control" (Place, v23), "### Level control" (Roster variant, the v23 sub-bullets: look at rest, hover, focus, sizes); "## Screens" > "### Player screen, Waiting (tickets 10, 47, 48)", the "Waiting in one numbered column (v23...)" bullet
- The v23 changelog entry for ticket 217

## Scope

- `app/views/players/controller/_roster.html.erb`: a bot's row draws no ✓, on every player's screen; a person's row keeps its ✓ once they vote, as built. A bot's row reads number, dot, name, bot mark, then on the host's own screen the level control and the remove control; on other screens it ends at the bot mark. With the ✓ gone, the level control takes the row's `margin-left: auto` and the remove control follows it with its v21 margins, unchanged
- `app/views/players/_level_control.html.erb`, the `meter: true` variant only (the host's player screen roster): the v21 square box becomes the v23 button. At rest the raised bordered fill of Copy link and Show QR (dark `gray-800` fill, `gray-700` border; light `gray-100` fill, `gray-300` border), holding the v21 meter then a cycle arrow, centred, 2px apart. The arrow: a Lucide-style `refresh-cw` (two arcs of a circular arrow with their heads), inline stroke SVG, 24 viewBox, stroke 2.5, round caps and joins, `stroke="currentColor"`, in secondary text (dark `gray-400`, light `gray-600`), `aria-hidden="true"` as the meter is. Sizes: portrait and landscape 40×24, radius 6, a 16px meter, a 12px arrow, 4px side padding; computer 52×32, radius 8, a 20px meter, a 14px arrow, 6px side padding. The same width at every level, `flex: none`. Hover (hover devices): dark `gray-700` fill and `gray-600` border, light `gray-200` fill with the `gray-300` border kept; the filled bars and the arrow go to primary text (dark `gray-50`, light `gray-900`), the empty bars unchanged. Focus: the 2px `blue-500` outline at 2px offset, as built. The meter's bars, their colors at rest, the `id`, the accessible name, the PATCH and the tracking are unchanged
- The caller passes the sizes as today (the `box`, `glyph` and `margin` locals, adding one for the arrow if needed); the big screen's `meter: :small` pill variant and the word control keep their v21 and v20 looks untouched
- Update the partials' leading comments to say what they draw now (the roster's still says "two columns" and "a bot's ✓ from the start" where 212 has not already changed it)
- Must not touch: the big screen's pills (their ✓ and their level control), the add-bot buttons (218), the header (216), the QR (213), the top row (214), other players' part gap (203), the pressed and pending looks (219)

## Acceptance criteria

- On every player's waiting screen, a bot's roster row has no ✓ and no `[aria-label=ready]`, from the moment it joins; a person's row shows the ✓ once that person has voted I'm ready, and none before
- On the host's own screen a bot's row ends with the level control then the remove control, the level control at the row's right end; on another player's screen a bot's row ends at the bot mark
- The big screen's waiting pills still show a bot's ✓, and their level control keeps its word or v21 meter box, unchanged
- The host's roster level control is 40×24 in portrait (375×667) and landscape (667×375) and 52×32 on computer (1024×640), at Easy, Medium and Hard alike, with the meter and the arrow both inside it
- At rest, in both themes, it has the raised bordered fill and border named above; on hover (computer) the hover fill and border, the filled bars and the arrow in primary text, the empty bars unchanged; keyboard focus draws the 2px `blue-500` outline at 2px offset
- The arrow and the meter are hidden from assistive tech; the button's accessible name is still "Change Easy bot to Medium" (and so on), and a tap still moves the bot to the next level with the focus kept on the control through the redraw
- With 8 players, 3 of them bots, on the host's screen at 375×667, 667×375 and 1024×640, every part of a bot's row (dot, bot mark, level control, remove control) shows whole inside the row, the name truncating if anything gives, and no page scroll

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- `spec/requests/bots_spec.rb`, "shows a bot in the roster with its mark and ✓": a bot's roster row has its mark and no `[aria-label=ready]`; a person's row gains it once they vote. The big screen pill examples there (the ✓ after the mark) and in `spec/requests/bot_level_spec.rb` stay as they are and must pass
- `spec/system/bots/add_bot_spec.rb` and `spec/system/bots/host_player_screen_spec.rb`: the roster row of an added bot carries no ✓; the pill still does
- `spec/system/bots/level_meter_look_spec.rb`: rewrite for the v23 look at rest and on hover in both themes (fill, border, filled bars, arrow color), focus unchanged
- `spec/system/bots/level_meter_spec.rb`: the controls are 40×24, 40×24 and 52×32 at the three windows at every level (was square)
- `spec/system/bots/remove_bot_fit_spec.rb`: drop the ✓ from a bot row's parts, check the level control sits after the bot mark at the row's end and every part shows whole
- Keep each spec file under 8 s: add a new file rather than growing one past it

## Out of scope

- The big screen's pills: their ✓, their level control and its small-window meter box
- The ✓'s look on a person's row, and the voted line "Ready ✓ · waiting for n more"
- The level control's pressed and pending looks (ticket 219), the add-bot buttons (218), the roster's one numbered column (212), the header (216), the QR (213), the top row (214), other players' part gap (203)
- Any change to how a tap changes the level, its accessible name, its `id` or its telemetry

## Comments

Design gap: SPEC requires the green check. §8 Player screen, state 1 Waiting, says "the roster with "you" and ✓ marks", "Bots sit in the roster with their bot mark and ✓" and, in the roster paragraph, each row ends with "the ✓ once ready"; AI opponent, Ready at once, says a bot's "✓ shows at once"; Hide scores, What stays, keeps "the ready marks". The ✓ is the one sign of which person has voted I'm ready, so the room sees who it waits for. The level control's look is the design pass's and needs no SPEC change: SPEC fixes the meter as "three rising bars with one, two or three filled" and leaves "Its look" to the design pass, and the deck marker's form is the design pass's too (Deck levels, What it says), so the design pass can tell them apart and make the meter read as a button.

**The ready check in the player roster.**

**1.** Gone on bots only: a bot is always ready, so its ✓ says nothing, while a person's ✓ still shows who has voted; SPEC's roster lines and AI opponent's Ready at once change to say bots carry no ✓ in the player roster (recommended: the check the user saw beside a bot is the one that never changes, and a person's check is what "waiting for n more" points to)

**2.** Gone on every row, the voted line "Ready ✓ · waiting for n more" alone telling how many are left, not who

**3.** Kept on every row, the design pass making it read as "ready" (the word beside it, or a quieter look) so its point shows

Answered by the owner: 1.

Gap settled in SPEC §8 Player screen, state 1 Waiting (the Bots sentence and the roster paragraph, with a history line) and AI opponent, Adding a bot, Ready at once; Hide scores, What stays ("the ready marks") still holds, people's ✓ staying. Checked against the spec changes since deploy-20261212-1515 (212's roster, 213's on-screen QR, 214's top row, 215's big screen settings button and 216's Waiting header: 212's roster paragraph is the one edited here, and its one player per row stands) and the open tickets' requests (212 to 216 and 218: none touches the ready mark). The player roster's ✓ lives in one partial, `app/views/players/controller/_roster.html.erb`; the big screen's pills draw theirs in `app/views/games/_board.html.erb`, out of this request. Next: the design pass drops the ✓ from bot rows on the player Waiting boards and tells the level meter apart from the deck-progress mark, making it read as a control.

Decided: on the player screen's waiting roster a bot's row has no ✓ while a person's row keeps it once they vote, because the owner chose option 1. Instead of: dropping the ✓ on every row, or keeping it on every row with a clearer look.

Decided: the big screen's waiting pills keep a bot's ✓, because the request and the answer name the player roster, and the big screen's pill fit rules (§8 Big screen, Fit and Small windows) are sized around the bot's ✓. Instead of: dropping it there too.

Decided: design-entry v23 changes the v8, v10 and v20 bot row order on the player roster (no ✓; the level control takes the row's `margin-left: auto`, Components > Remove control, players/controller/_roster) and replaces the v21 level meter box (square, strong border, no fill at rest, 24×24 and 32×32) with a button in the raised bordered style holding the meter and a cycle arrow, 40×24 and 52×32 (Components > Level control, Roster variant), as the request asked. Instead of: asking first, since the request and the owner's answer asked for it.

Decided: the big screen's small-window pills (v22, P1 and L1) keep the v21 meter box, unchanged, because the request names the player roster and the brief left the big screen out. Instead of: carrying the new button look to the big screen pills.

Triage: design pass v23 (fed7881) covers this ticket, with no Design proposes, conflicts or questions left; the spec change is 0e47b0d. Rechecked against the spec changes since deploy-20261212-1515 that came after it (219's tap feedback, 907dd98, and 214's menu lines, 9c63f4f): 219 gives every control, the level control included, pressed and pending looks, which this build leaves to 219 and does not contradict; nothing else touches the roster's ✓ or the level control. Ready.

Decided: blocked by 212, because both rewrite the same roster row and v23 places the level control at the row's right end of 212's one numbered column, where the bot's name has the room the 40px and 52px button takes. Instead of: building on the two-column roster and merging afterwards.

Decided: the cycle arrow is the Lucide-style `refresh-cw` glyph (two arcs with their arrowheads), 24 viewBox, stroke 2.5, round caps, from the same stroke set as the bot mark and the remove control's ×, because v23 draws "two strokes of a circular arrow" and that glyph is the set's one. Instead of: a single-arc `rotate-cw`, which reads as undo or reload.

Decided: this build gives the level control no pressed or pending look, ticket 219 adding them to every control after it, because each is its own request and one build per ticket keeps them reviewable. Instead of: folding 219's looks for this one control into this build.
