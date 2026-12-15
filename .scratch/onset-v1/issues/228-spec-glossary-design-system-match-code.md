# 228: Spec and docs sync: SPEC, GLOSSARY and design-system.md match the code

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Docs sync
Model:
Effort:
Changelog: Behind the scenes: the spec, the glossary and the design system say what the app does again, nothing changes for players.

## Request

One docs-only pass making SPEC.md, GLOSSARY.md and docs/design-system.md match the code as built, combining seven held follow-ups from the owner's backlog triage on 2026-12-14. No code changes. Each original ticket's `## Request` has the detail.

- 170: SPEC §4 `host_player_id` and the Join page name the remove controls beside the add-bot control; Delete account, After matches Claim profile (any room that still exists). See 170-spec-host-controls-and-claim-lines.md
- 173: SPEC §4 Data model names `Player.claim_for(user, session_token)` and `GameResult.write_for`. See 173-spec-claim-for-write-for.md
- 184: design-system.md's phone landing height (703px, not 660px), the desktop notice placement and the answered Open question; GLOSSARY's Account links entry names the six pages SPEC lists. See 184-docs-match-account-links-build.md
- 202: SPEC §8 Landing says No bot submits an empty `bot_level`. See 202-spec-no-bot-empty-bot-level.md
- 210: SPEC AI opponent and GLOSSARY's Level control say the big screen's pill shows the level meter on the small windows' P1 and L1 steps. See 210-spec-level-control-meter-on-small-windows.md
- 211: SPEC §8 Big screen, Fit scopes the uncut winner's name to windows from 1280×720 up. See 211-spec-fit-winner-name-wide-windows.md
- 225: tap feedback records agree: the settings button's pressed fill in design-system.md, SPEC Tap feedback's "Not pending" list, GLOSSARY's Pending look and Pressed look. See 225-tap-feedback-records.md

## Spec references

No spec change in behaviour: each heading below already covers what the code does, and this triage edited its wording to match the code.

- SPEC `## Shared: 4. Data Model` > `Game`: the `host_player_id` row (170)
- SPEC `## Shared: 4. Data Model` > `Player`: Methods, `Player.claim_for` (173)
- SPEC `## Shared: 4. Data Model` > `### Account tables`: the `game_results` row, `GameResult.write_for` and `GameResult.summary` (173)
- SPEC `## 8. Join page`: the `host_player_id` sentence (170)
- SPEC `## Accounts` > `### Deleting an account`: After (170)
- SPEC `## 8. Landing`: A bot (202)
- SPEC `## AI opponent` > `### Changing a bot's level`: The control (210)
- SPEC `## 8. Big screen`: Fit (211)
- SPEC `## Shared: 8. Views & UX`: Tap feedback, Not pending (225)
- GLOSSARY: Account links (184), Level control (210), Pressed look and Pending look (225)
- design-system.md: `## Shared: Rules added in v18` and `## Shared: Rules added in v20` (the phone landing height), `## Shared: Rules added in v25` (the settings button's pressed fill), `## Components` > `### Settings button`, `## Screens` > Landing (Account links, Notice after deleting), `## Open questions` (the landing notice on desktop), `## Changelog` (a v25 entry for ticket 228) (184, 225)

## Scope

Records only, edited in this triage: SPEC.md, GLOSSARY.md, docs/design-system.md. No code, no tests. Must not touch any file under `app/` or `spec/`, the design system's version number, or the closed tickets 165, 170, 173, 184, 202, 210, 211 and 225.

## Acceptance criteria

- SPEC's `host_player_id` row and the Join page say the host's player screen shows the add-bot control and each bot's level and remove controls
- SPEC Deleting an account, After says the login claims the browser's guest Player in any room that still exists, a live one included
- SPEC `Player` Methods names `Player.claim_for(user, session_token)`; the `game_results` row names `GameResult.write_for` and `GameResult.summary`
- SPEC Landing says No bot submits an empty `bot_level`
- SPEC AI opponent, The control, and GLOSSARY Level control say the big screen's pill shows the level meter on the P1 and L1 windows and the word elsewhere
- SPEC Big screen, Fit scopes the uncut winner's name to windows from 1280×720 up
- SPEC Tap feedback, Not pending lists Show QR, the QR sheet's Done, the settings button and the menu's close button, and a form's choices
- GLOSSARY Account links names the six pages; Pressed look excludes a disabled control; Pending look ends as SPEC Tap feedback ends it
- design-system.md gives the phone landing's built 703px, the desktop notice under the actions card, the notice's Open question answered, and the bordered settings button's pressed fill as light `gray-100`

## Verification

`grep -c "each bot's level and remove controls (AI opponent)" SPEC.md && grep -c 'Player.claim_for(user, session_token)' SPEC.md && grep -c 'GameResult.write_for(game, players)' SPEC.md && grep -c 'empty for No bot' SPEC.md && grep -c 'On these windows, from 1280×720 up, the winner' SPEC.md && grep -c 'the QR sheet.s Done, the settings button and the menu.s close button' SPEC.md && grep -c 'On six pages' GLOSSARY.md && grep -c 'and on the big screen.s smallest windows' GLOSSARY.md && grep -c 'ticket 228, the records corrected' docs/design-system.md && ! grep -n 'ended within the last day\|light .gray-200., one past the .gray-100. open fill' SPEC.md docs/design-system.md`

Tests to write first: none, records only. Passed in this triage.

## Out of scope

- Any code or test change: the code is what the records now say
- Rewriting ticket 165's acceptance criterion (660px): its own Decided line already records the 703px measure and what was tested instead
- The design system's v18 and v20 changelog entries, which keep the drawn 660px as history

## Comments

Decided: the ticket closes in triage as `done`, as 122, 155, 160 and 164 did for records fixes, because every change it asks for is a sentence in SPEC, GLOSSARY or the design system and a build session would spend itself on prose. Instead of: a ready-for-agent brief.

Decided: Delete account, After now says a claimed live room's game counts once it ends, because `Player.claim_for` claims the guest Player in any room that still exists and `GameResult.write_for` writes only for an ended room, which Claim profile already says. Instead of: dropping the "starts with that one game" clause.

Decided: the `game_results` row also names `GameResult.summary(rows)`, because it is the model's one other public method and the same flaw as the missing `write_for` (loop-rules 11, a fix covers the whole flaw). Instead of: `write_for` alone.

Decided: Not pending also names the menu's close button and a form's choices (mode toggle, checkboxes, A bot, swatches), because DESIGN v25's "Pressed only" list holds them too and they send nothing themselves. Instead of: only the three controls 225 named.

Decided: the settings button's pressed fill follows the code: the bordered button (pages, big screen) light `gray-100`, the player screen's borderless one light `gray-200`, each its own open fill, as `layouts/_settings` builds them. Instead of: one light `gray-200` for both, as DESIGN v25's rule line said.

Decided: the drawn 660px stays in the design system beside the built 703px, marked as drawn, because the boards still draw 660px and the v20 line already adds 703px for its own figures. Instead of: rewriting every 660px figure as 703px.

Decided: ticket 165 is not edited, because it is deployed history and its Decided line already says the 660px was tested as equal heights, the build measuring 703px. Instead of: rewriting its acceptance criterion.

Decided: the design-system changelog entry stays under v25 with no version bump, as records corrections 125, 126 and 164 did. Instead of: v26.

Decided: no conflict with open tickets or spec changes since deploy-20261214-0046, because triages 226 and 227 edited the login renewal, the log filter and the found-set deal, and no open ticket's request touches these sentences. Instead of: a blocker.

Decided: Priority low, Feature Docs sync (a new name, as the seven follow-ups span five features), Model and Security empty, because no player notices a records fix and nothing changes who can do or see what. Instead of: normal, or one of the five features' names.
