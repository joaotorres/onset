# 263: TV screen: the announcement band

Status: deployed
Kind: visual
Blocked by: 262
Priority: high
Feature: TV screen
Model:
Effort:
Changelog: The TV screen announces each call, found Set, wrong claim, No Set and forfeit under the board, with the countdown running.

## Request

Split from 257, part 4 of 5. Under the board the TV screen shows the announcement band with every panel the big screen has, its countdown rings running in the browser on the server's clock.

## Spec references

- SPEC.md, TV screen (`/tv`) > What it shows (Playing); How it updates (Swapped only when changed; Countdowns and fades; No live region)
- SPEC.md, §8 Big screen (the announcement band and its panels); §11 (what each panel says and how long it shows); §6 Server-side timers
- DESIGN (`docs/design-system.md`, v30, ticket 257): Shared: Tokens (Caller shades); Shared: Rules added in v30 (fixed heights, caller shades, the headline's wrap); Screens > TV screen (The band; rows Playing). Boards `tv-band-sheet-dark`, `tv-play-720-dark`, `tv-play-1080-dark`

## Scope

**The band**, 16vh at the foot of the left column while playing, one fixed height whatever it holds. Every panel of `games/_announcement`, in the same words and picked by the same conditions: Claiming, Correct, Wrong, Time's up, No Set, Refused, Forfeited, and the empty band's text. Where a condition or a sentence lives in the big screen's partial, share it (a helper or a model method) rather than copy it. No live region and no `data-announce` text.

**Rings.** `r=45` with an 8 stroke, drained by the script from the moment the countdown started and its length, with ticket 261's clock offset, the digits as the big screen's `countdown_controller.js` rounds them. A swap in mid-countdown draws the ring where it already stood.

**Fades** by opacity only, from the stamped moment: the found Set's panel and the forfeit notice, with the big screen's lengths and holds (`Game::FOUND_SET_TIME`, `.found-set-flash`, `.forfeit-notice-fade`).

**Caller shades** as fixed hex and `rgba()` in the fragment: the tint 10% of the player's color, the ring the color itself, the strong shade the design system's dark hex for the 8 presets, mixed on the server at 70% with white for any other color. `spec/support/caller_shade_tables.rb` holds the presets' table for the big screen's specs.

**Headlines** wrap as Shared: Rules added in v30 says: the words after the name are one group that may drop to a second line, never a third; Wrong and Time's up stay on one line; a name wider than its line ends in an ellipsis.

Must not touch: the big screen's band, its words, its announcements or its CSS.

## Acceptance criteria

- For each panel, the TV band and the big screen's say the same words for the same game, and the empty text shows when no panel does
- Two state requests return identical bodies during a claim, a No Set countdown and a found Set's panel, some seconds apart (time travelled) with nothing else changed
- In a real page the ring and digits count down with no state change; a pick in mid-claim (a swap) does not restart them; a TV whose clock is minutes off shows the same seconds as the big screen, within 1 s
- The found Set's panel and the forfeit notice fade over the big screen's times, do not start again on a swap, and a page opened after they ended does not show them
- For each preset and for a color outside them, the panel's shades are the design system's dark ones, with no `color-mix()` in the fragment or the CSS
- At 1920×1080, 1920×980, 1536×780 and 1280×720, measured in a real page with 18 cards, 8 players and a 20-character name in the headline: every panel fits its 16vh with a headline of two lines at most, no word broken, the ring and the "+1", "−1" and "n/m" whole; the playing column totals 90vh with no page scroll; the board does not move by a pixel between panels
- The banned-features spec passes

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: request or view specs for each panel's words against the big screen's, the shades and the identical body; system specs for the countdown, the fades on the server's clock and the fit of every panel at the four sizes (the design's fit is worked out, not measured, and leaves the playing column 0 spare). Split the fit by panel if a file passes 8 s.

## Out of scope

- The ended state, the redirects and the 406 message (264)
- A live region for the TV screen (SPEC: the announcements stay with the other screens)

## Comments

Decided: which panel shows, its player and its words now live in `BandHelper`, which the big screen's partial reads too; its markup came out identical in all 32 states compared before and after. Instead of: copying the conditions and sentences into the TV's partial.

Decided: the found Set's panel and the forfeit notice stay out of sight until the server's clock is read, a moment after the page opens, so one already over never flashes. Instead of: showing them by the TV's own clock until then.

Decided: `bin/next-ticket --check` flags gem advisories only, so they are left to fix-check; Brakeman and the importmap audit, run on their own, found nothing. Instead of: updating gems here.

Deferred (batch tv-specs): split `spec/system/tv_screen/band_fit/results_spec.rb`, which takes 8.4 to 8.8 s on its own, so each file stays under CLAUDE.md's 8 s. Filed as 265.

Deferred (batch tv-specs): Keep one `flash!(result, player:, **attrs)`, the spec helper that creates a resolved claim and sets it as the room's `flash_claim_id`, in a module under `spec/support/` that request and system specs include, and call it from `spec/requests/tv_band_spec.rb`, `spec/requests/forfeit_notice_spec.rb`, `spec/support/system/tv_band_fit.rb` and `spec/system/tv_screen/band_clock_spec.rb`, which each define their own today (CLAUDE.md, Testing: never a second copy); each caller passes what it varies (`card_ids:`, `penalized:`, `resolved_at:`). Also in: `spec/requests/games/big_screen_theme_spec.rb:24` and `spec/support/system/big_screen_small.rb:298`.

Deferred (batch tv-specs): Move the TV fade probes into the "tv polls" context (`spec/support/system/tv_polls.rb`), each taking a selector: one "the fade has started" expectation, one `began` and one "opacity with the fade stopped at these seconds", in place of `expect_fades_running`, `began` and `opacity_at` in `spec/system/tv_screen/arrival_spec.rb` and `expect_fade_running`, `began` and `opacities` in `spec/system/tv_screen/band_clock_spec.rb`; and move `mark_room` / `room_kept?` there from `band_clock_spec.rb`, used also by `arrival_spec.rb` and `spec/system/tv_screen/unchanged_or_gone_spec.rb`, which write the same `.tv-room` marker inline. Specs only.

Deferred (park): Build the big screen's result sentence from what its band shows: in `app/helpers/announcements_helper.rb`, have `result_announcement` take the headline's words from `BandHelper::BAND_WORDS`, the point from `band_points` and the reason and lockout from the parts `band_subline` joins (`app/helpers/band_helper.rb`), as the four other panels of `app/views/games/_announcement.html.erb` already do, and give the player screen's locked panel one helper for its "Time's up!" or "Wrong!" with the " −1" that both `status_announcement` and `app/views/players/controller/_status_panel.html.erb` call, so the rule that hides a point in a Hide scores room is written once per screen. The sentences read out stay word for word as now. Parked in docs/tidy-backlog.md.
