# 218: Add-bot buttons sized to their function

Status: deployed
Kind: visual
Blocked by: 212
Priority: normal
Feature: Waiting room
Model:
Effort:
Changelog: The host's add-a-bot buttons on the waiting screen are smaller, each sized to its level's word instead of a third of the row.

## Request

On the player screen's waiting room, the "+ Easy", "+ Medium" and "+ Hard" add-bot buttons look big and out of proportion with what they do in the screen's overall design: in the user's wide-window screenshot each stretches to a third of the panel, as tall as a primary control. Make them smaller, sized to a secondary action.

Same screen as 212 to 214.

## Spec references

No spec change: what the control does, its three levels, its accessible names and its "Room full" reason are settled, and its sizes are the design pass's.

- `SPEC.md` "## AI opponent" > "### Adding a bot", the Levels and Accessible names bullets, unchanged
- `SPEC.md` "## 8. Player screen (`/games/:code/controller`)", state 1 Waiting, the host's add-bot control paragraph and the no-page-scroll paragraph ("The exact layout ... come from the design pass"), unchanged
- `docs/design-system.md` "## Shared: Rules added in v23", the add-bot buttons bullet (ticket 218); "## Components" > "### Add-bot control", the "Player screen sizes (v23, ticket 218)" sub-bullet; "## Screens", the "Waiting in one numbered column (v23 ...)" bullet
- The v23 changelog entry for ticket 218

## Scope

- `app/views/players/_add_bot_buttons.html.erb`: the `form_class` is hard-coded `min-w-0 flex-1`. Take it from the caller (a local, defaulting to today's `min-w-0 flex-1`), so the big screen keeps its three equal buttons and the player screen passes `flex-none`. Update the leading comment to name the new local
- `app/views/players/controller/_add_bot.html.erb`: the three buttons go in their own flex group after the label column, each `flex: none`, sized to its content (no `w-full`, no `flex-1`), never under 24×24. Portrait and landscape: 32px tall, padding 0 10px, radius 8px, 13px weight 600, a 12px "+", 4px between "+" and the level word, 6px between buttons. Computer (`lg`): 36px tall, padding 0 12px, radius 10px, 15px weight 600, a 14px "+", 5px inside, 8px between buttons. The row is as tall as the buttons (32px, 36px), the label column ("Add a bot", and "Room full" under it when full) unchanged in width, type and place, and its gap to the buttons as built (8px portrait, 6px landscape, 12px computer). Colors, the disabled look, the focus outline, the ids, the accessible names and the tracking unchanged. Update the leading comment (DESIGN v23)
- Must not touch: the big screen's add-bot tile and its small-window row (`app/views/games/_add_bot.html.erb` and its `data-add-bot*` CSS hooks), the roster (212, 217), the header (216), the QR (213), the top row (214), the pressed and pending looks (219)

## Acceptance criteria

- On the host's waiting player screen the three add-bot buttons are 32px tall at 375×667 and 667×375 and 36px tall at 1024×640, each as wide as its "+" and word plus its padding, not a third of the row: Easy narrower than Medium, and the three together narrower than the space right of the label column
- Gaps between the buttons are 6px at 375×667 and 667×375 and 8px at 1024×640; label sizes 13px (portrait, landscape) and 15px (computer), weight 600; radius 8px and 10px
- The "Add a bot" label column keeps its width and type; with every color taken, "Room full" still shows under it, all three buttons disabled in the disabled gray with `aria-describedby="add_bot_full"`
- The big screen's add-bot tile is unchanged: three equal 56px buttons filling the tile, the tile 136px tall
- With 8 players on the host's screen at 375×667, 667×375 and 1024×640, the add-bot row, the invite and I'm ready show and the page does not scroll
- A tap still adds one bot at that level; the focus outline is still the 2px `blue-500` at 2px offset

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- `spec/system/bots/host_player_screen_spec.rb`, "with the invite and no page scroll": the button heights become 32, 32 and 36 (were 44, 40, 48); add each button's width under a third of the space beside the label column, and the gap between Easy and Medium (6px, 6px, 8px). Split the file by its `describe` groups if it passes 8 s
- `spec/requests/add_bot_buttons_spec.rb`: `box_player` takes the new classes and `expected` takes the form class per screen, the player screen's `flex-none`; the big screen's `box_big` and `form_class: "min-w-0 flex-1"` stay as they are and must pass
- `spec/system/bots/add_bot_look_spec.rb` (the big screen tile's 136px and 56px) and `spec/system/big_screen_small/waiting_controls_spec.rb` stay as they are and must pass

## Out of scope

- The big screen's add-bot tile, on wide and small windows
- The label column's words, sizes and place, and "Room full"'s wording
- Pressed and pending looks on the add-bot buttons (ticket 219)
- Any change to what a tap does, the accessible names, the ids or the `bot_added` event

## Comments

Decided: design-entry v23 replaces the v8 add-bot control's player screen sizes (Components > Add-bot control: 44px, 40px and 48px rows of three equal buttons) with buttons sized to their content, `flex: none`, 32px tall in portrait and landscape and 36px on computer, as the request asked. Instead of: asking first, since the request asked for it.

Triage: design pass v23 (fed7881) covers this ticket, with no Design proposes, conflicts or questions left. No spec change. Checked against the spec changes since deploy-20261212-1515 (212's roster, 213's QR, 214's top row and menu, 215's big screen settings button, 216's header, 217's ready check, 219's tap feedback): only 219 touches the add-bot buttons, giving them pressed and pending looks, which this build leaves to it and does not contradict. The open tickets' requests (212 to 217, 219) do not touch the buttons' sizes. Ready.

Decided: the big screen's add-bot tile keeps its three equal 56px buttons, because the request names the player screen and v23 and v25 keep the tile full width (v25: the three 22px buttons need the full 416px). Instead of: sizing the big screen's buttons to content too.

Decided: the shared `players/_add_bot_buttons` partial takes its form class from the caller, defaulting to today's `min-w-0 flex-1`, because the big screen and the player screen share it and only the player screen changes. Instead of: a second copy of the buttons for the player screen.

Decided: the buttons sit in a group of their own with v23's 6px and 8px gaps, the label column keeping its built gap to them (8px, 6px, 12px), because v23 gives only the gap between buttons and says the label column is unchanged. Instead of: one row gap for both, which would move the label column's spacing.

Decided: blocked by 212, as 213, 216 and 217 are, because 212 rewrites the same Waiting screen's roster and its fit, and `spec/system/bots/host_player_screen_spec.rb`'s no-page-scroll examples measure both. Instead of: building beside 212 and merging the fit spec afterwards.

Decided: in landscape the add-bot buttons take 6px side padding, a 10px "+" and 4px between them (DESIGN's Add-bot control entry notes it), because v23's 10px padding and 6px gap need 283px beside the label column and the roster column is 293px at 667×375 and 279px at 640×360, so they overflowed the smallest landscape phone SPEC designs for; portrait and computer take v23 as drawn. Instead of: v23's landscape sizes, overflowing at 640×360.

Decided: the no-page-scroll and button-size examples moved to `spec/system/bots/host_player_screen_fit_spec.rb`, with a 640×360 case and 8 players at every size, because `host_player_screen_spec.rb` ran over 8 s. Instead of: one file over the limit.
