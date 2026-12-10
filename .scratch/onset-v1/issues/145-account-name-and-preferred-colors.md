# 145: Account name and preferred colors

Status: deployed
Kind: visual
Blocked by: 144
Priority: normal
Feature: Accounts
Model: fable
Security: yes
Effort:
Changelog: Logging in without a name now asks for one and up to 3 preferred colors, and joining a room then fills in your name and the first of your colors still free; change them from your stats page.

## Request

Logging in for the first time asks for a name (or alias) to play under and up to 3 preferred colors in order, and joining a room while logged in fills in that name and the first of those colors still free in the room.

Seen on the join page while logged in (screenshot `/Users/joaotorres/Screenshots/Screenshot 2026-12-09 at 18.23.45.png`): "Your name" is empty and the first free color is picked, though the page says "Playing as EMAIL". The owner wants registering to ask for the name and the colors once, so joining needs no typing.

The colors are an order of preference: when another player in the room already has the first, the second is picked, then the third, then the first free color as today.

This reverses ticket 128's decision that a first login creates the account silently with no sign-up step (SPEC Accounts). Accounts made before this ship have no name or colors yet; how they get them is for triage. The name and colors are presumably changeable later, from the stats page or elsewhere; also for triage.

## Spec references

- SPEC Accounts, Name and colors (all of it: what is kept, when it is asked, the page, changing them later, who sees it)
- SPEC Accounts, Login (first bullet: a login whose User has no name goes to the page first)
- SPEC Accounts, Where an account shows (Join page); Claim profile (Joining logged in, At login); Stats (What the page shows); Telemetry
- SPEC §4 Account tables (`users.preferred_colors`, `last_player_name` as the account's name); §5 Routes (`GET /account/edit`, `PATCH /account`, the login POSTs)
- SPEC §8 Join page (the second paragraph: the selected color from the preferred colors, the race re-render); §8 Views & UX, Width (a form page); §8 Byline footer, Where
- SPEC §17 Custom events (`name_and_colors_saved`)
- DESIGN v17: Screens > Name and colors, Stats; Components > Form page shell (Save, the base error box above a form, the inline text link), Your name field, Preference swatch grid, Name line, Stimulus controllers; Shared: Themes (v6), Preference swatch, marked; Shared: Rules added in v17. Boards `me-name-p-dark`, `me-stats-d-dark`, `me-stats-p-light`

## Scope

- **Migration**: one additive migration, `users.preferred_colors` (json, not null, default `[]`). `User` validates it: an array of 0 to 3 distinct members of `Player::PRESET_COLORS`; the account's name (`last_player_name`) under a Player's name rules (present, at most 20) when saved from the page
- **Login**: the shared log-in step of the login flow (code and link alike) sends a User whose `last_player_name` is blank to `/account/edit?return_to=<the login's return address>` instead of the return address; a User with a name goes straight on as today. The `logged_in` event still rides the flash to whichever page comes next
- **The page**: a new accounts controller (ticket 129 adds `GET /account/delete` and `DELETE /account` to the same one; whichever builds first creates it), `edit` and `update`, a form page in the form page shell. Not logged in: `GET` goes to `/login?return_to=/account/edit`, `PATCH` changes nothing and goes to `/login`. The return address goes through `ReturnAddress.safe`; none given, or one on `/account/edit` itself, reads as `/stats`
- **Prefill**: the name from `last_player_name` and the marks from `preferred_colors`. While the User has no name, the Player the browser's `player_token` cookie names, when it is this User's, fills the name and its color comes marked 1 (the guest claimed at this login)
- **The swatches**: a `color-preferences` Stimulus controller over the 8 swatches as SPEC and DESIGN draw them: tap order, numbers 1 to 3, take out and move up, nothing with 3 marked, the accessible names and `aria-disabled` as SPEC Accounts, Name and colors says, and the hidden `preferred_colors[]` fields in tap order. The checkboxes carry no form name. The server renders the hidden fields for the stored order, so a Save with no change keeps it; a Save with none marked stores `[]`
- **Save**: stores the name and the colors, tracks `name_and_colors_saved` (`first_time`: the User had no name before this save; `color_count`), and redirects to the return address. A name error re-renders with the join page's name messages under the field; colors that are not 0 to 3 different player colors re-render with "Pick up to 3 different colors." in the base error box and save nothing, the name included
- **Join page**: the color a logged-in User's fresh join form selects is the first of their preferred colors still free in the room, else the first free in preset order. The race re-render (the posted color taken) selects the first preferred color still free, else today's next free after the posted one. A posted color still free is kept, as today. A join still writes the name to `last_player_name` and never touches `preferred_colors`
- **Stats page**: under the email, the name line (the name or "No name yet", then the preferred colors as dots in order, `<ol aria-label="Preferred colors">`, each dot `role="img"` named "Color N"), and **Change name and colors** right under it, linking to `/account/edit`, as DESIGN v17 Screens > Stats places them in ticket 144's content page
- **Must not touch**: the login limits, codes, the known-browser cookie or the session lifetime; the join page's look (no join page board was drawn: the prefilled name and the selected swatch look as today); the game screens

## Acceptance criteria

1. A first login by code, and one by link, for a new email lands on `/account/edit` carrying the return address; Save with a name goes on to that return address
2. A login for a User who already has a `last_player_name` goes straight to the return address, as today
3. A User with no name who leaves the page by the wordmark stays logged in, the join page works with an empty name and the first free color, and the next login opens the page again
4. `GET /account/edit` and the stats page's **Change name and colors** open the page prefilled with the stored name and marks; Save then goes to `/stats`
5. A login that claims a guest Player opens the page with that Player's name filled and its color marked 1
6. Tapping swatches marks them 1, 2, 3 in tap order; tapping a marked one takes it out and the later ones move up; with 3 marked an unmarked tap does nothing and the unmarked swatches carry `aria-disabled="true"`; each swatch's accessible name is "Color N", and "Color N, preference P" while marked (system spec)
7. Save stores `preferred_colors` in the tap order sent, and `[]` when none are marked
8. A blank name comes back with the join page's blank-name message under the field, nothing saved; a `PATCH` with 4 colors, a repeat or a non-preset hex comes back with "Pick up to 3 different colors." in the base error box, nothing saved
9. Not logged in: `GET /account/edit` goes to `/login?return_to=/account/edit`; `PATCH /account` changes nothing and goes to `/login`. A `return_to` off the site, or on `/account/edit`, sends Save to `/` or `/stats` respectively, never off the site
10. A logged-in User with preferred colors `[c3, c1]` gets `c3` selected on the join page when it is free, `c1` when only `c3` is taken, and the first free preset when both are taken; a join whose posted color was taken meanwhile comes back with the first preferred color still free selected
11. A join from a logged-in browser leaves `preferred_colors` unchanged and still writes `last_player_name`
12. The stats page shows the name (or "No name yet"), the preferred colors as named dots in order, and the Change name and colors link
13. `name_and_colors_saved` fires once per successful Save with `first_time` and `color_count`, and never carries the name or the colors
14. The page matches DESIGN v17 Screens > Name and colors in both themes at 375 and 1280 wide; at 375×667 Save is on the first screen

## Verification

`bin/test-all && bundle exec standardrb`

Write first: a model spec for `User#preferred_colors` validation; request specs for the login redirect (code and link, with and without a name), `GET`/`PATCH` on the page (logged in, logged out, bad colors, return addresses) and the join page's selected color and race re-render; a system spec for the `color-preferences` controller's taps, numbers, names and `aria-disabled`, and the first login flow end to end.

## Out of scope

- The delete account page and `DELETE /account` (ticket 129)
- The stats page's content page layout, Back link and width (ticket 144, built first)
- Naming the join page's own swatches for screen readers (Deferred below)
- A Skip link, an email change, or any other account setting on the page
- Changing a name or colors from anywhere but this page; a join never sets preferred colors

## Comments

Design gap: SPEC says the opposite of this request today (Accounts, Login: "No passwords and no sign-up step ... a User is an email and nothing more"), and no sentence decides the new screens, so the design pass cannot draw them until triage writes them. (1) The step: after a first right code or login link, is there a new form page (its route, its title and lines) before the return address, and can the player skip it? Does a login link land there too? (2) The name: the same rules as a Player's name (§4: required, max 20) or optional? Is it a new `users` column or `last_player_name` (§4 Account tables), and does a join with a changed name still write it back (Accounts, Claim profile)? (3) The colors: 0 to 3 or exactly 3 of the 8 preset colors (§10 Palette), no repeats? How is the order picked on the page (tap order with a 1, 2, 3 mark on each swatch, or three separate pickers), and how is a pick undone? Shown in the player's card colors setting (Classic or Color-blind)? (4) The join page: the name prefilled from it, and the color selected is the first preferred one free in the room, then the next, then the first free in preset order (§8 Join page). Does the preference also apply when the chosen color was taken between render and submit, which today selects the next free color after it? (5) Accounts made before this ship, with no name or colors: asked at their next login, on their next visit to any page, or never, the join page keeping today's prefill until they set them somewhere? (6) Changing them later: where (the stats page, a new account page), with what route and what words? (7) A guest Player claimed at the first login (Accounts, Claim profile, At login): does its name and color prefill the step?

Spec written 2026-12-09: SPEC Accounts, Name and colors (new), with Accounts Login, Screens, Where an account shows, Claim profile, Stats and Telemetry, §4 Account tables, §5 routes, §8 Width, Join page and Byline footer, §17 Custom events, and GLOSSARY Form page, Account and Preferred colors to match.

Decided: a first login now asks for a name and colors, reversing ticket 128's "no sign-up step", because the request asks for exactly that reversal. Instead of: keeping the silent sign-up.

Decided: the step is the name and colors form page at `/account/edit`, opened after any login (code or link) whose User has no name yet and carrying the login's return address, so Save goes on to where the login was going; no Skip link, the wordmark leaves it as on every form page, and the next login asks again, because the request asks once without forcing it on someone who leaves. Instead of: a Skip link, or redirecting every page until it is filled.

Decided: the account's name is the existing `users.last_player_name`, under a Player's name rules (present, max 20), and a join still writes the name it used back to it, because the column already prefills the join page and already holds a name for every account that has joined. Instead of: a new `users.name` column beside it, which would leave two names to keep apart.

Decided: additive migration, one new column `users.preferred_colors` (json, default `[]`, not null), 0 to 3 of `Player::PRESET_COLORS`, each at most once, in order, because one ordered list is what the join page reads. Instead of: three nullable color columns.

Decided: the colors are 0 to 3 picked by tap order on the join page's 4×2 swatch grid, each marked 1, 2 or 3, a marked swatch tapped again taken out with the later ones moving up, unmarked swatches doing nothing with 3 marked, kept by a `color-preferences` Stimulus controller, the same swatches under both card colors settings, because the request says "up to 3 in order" and player colors never follow the card palette (§10). Instead of: exactly 3, or three separate pickers.

Decided: the join page selects the first preferred color still free in the room, then the first free in preset order; a color taken between render and submit comes back with the first preferred color still free, then today's next free after it, because the preference is the player's stated order wherever a color is chosen for them. Instead of: leaving the race re-render on today's rule.

Decided: accounts from before this ship are not asked if they have a name from a join; one with no name is asked at its next login; both set or change them from the stats page, because nobody is interrupted mid-session and the join's write-back names most accounts already. Instead of: asking on the next page any of them loads.

Decided: changing them later is the stats page's name, color dots and **Change name and colors** link (or "No name yet"), opening the same page, which then returns to `/stats`, because the stats page is the one account page there is. Instead of: a separate account page.

Decided: a guest Player claimed at this login fills the step's name and its color comes marked first, because that is the name and color the player just chose. Instead of: an empty form.

Decided: a `name_and_colors_saved` event (`first_time`, `color_count`, never the name or colors) riding the flash, no rate limit of its own, a not-logged-in GET to `/login?return_to=/account/edit` and PATCH to `/login` changing nothing, as Delete account does. Instead of: no event, or a limit of its own.

Decided: briefed in 20261209-129-143-144-145 with no join page board, because the prefilled name and the preferred color's selected swatch are drawn as the join page draws them today; the stats boards `acct-stats-p-dark` and `acct-stats-empty-d-light` are left as drawn (built by ticket 134 as drawn) and the new `me-stats-*` boards carry the name and color dots. Instead of: a join page board, or redrawing the stats boards first.

Design proposes: with three colors marked, the unmarked swatches take `aria-disabled="true"`, so a screen reader announces them as unavailable, and the hint already says why; they look the same as at rest and do nothing when tapped.

Design proposes: each swatch is a checkbox whose accessible name carries its preference while marked ("Color 4, preference 1"), the `color-preferences` controller updating the names as the numbers move up; unmarked it reads "Color 4", as the join page and the stats page's dots name the colors.

Decided: design entry v17 changes v16's "all four form pages fit the first screen" as the request asked: the name and colors page is the one form page that may pass 375×667 (684px, a 17px scroll, Save still on the first screen), because SPEC's heading, sub-line and hint wrap to two lines each at 335px. Instead of: shortening the hint or the heading, SPEC's words.

Decided: both design proposals taken into SPEC Accounts, Name and colors, The page: each swatch a checkbox named "Color 1" to "Color 8" by preset order, "Color 4, preference 1" while marked, and with 3 marked the unmarked ones `aria-disabled="true"`, because a screen reader user should hear the order and why a tap does nothing. Instead of: unnamed swatches, or disabling them outright, which would drop them from the tab order.

Decided: the checkboxes carry no form name and only the controller's hidden `preferred_colors[]` fields are sent, written into SPEC and DESIGN (Preference swatch grid said the checkbox was `preferred_colors[]`), because named checkboxes would post in grid order, not tap order. Instead of: naming the checkboxes and sorting on the server.

Decided: a return address that is `/account/edit` itself reads as `/stats`, written into SPEC Accounts, Name and colors, because a not-logged-in visit to the page logs in with that return address and Save would otherwise come back to the page. Instead of: following it back to the page.

Decided: the claimed guest prefill comes from the Player the browser's `player_token` cookie names when it is this User's, and only while the User has no name, because that is the Player the login just claimed and it survives a reload. Instead of: carrying it in the flash.

Decided: Blocked by 144, because the name line and the link sit in 144's content page stats layout; 129 shares the accounts controller in either order. Instead of: building on the 448px stats page.

Decided: Priority normal, Feature Accounts, Model fable and Security yes, because the build changes where every login goes next and adds a page and a PATCH only the logged-in User may use, with a return address to keep on the site. Instead of: no model or security flag.

Decided: the join page's own swatches, which have no accessible name today, are left for a request of their own, because this ticket draws no join page board and names only the new swatches and dots. Instead of: renaming them here.

Deferred: name the join page's color swatches for screen readers, "Color 1" to "Color 8" by preset order as the name and colors page names them, and a taken one "Color N, taken by NAME". Filed as 147.

Decided: the additive migration `20261210090000_add_preferred_colors_to_users` adds `users.preferred_colors` (json, not null, default `[]`), because the ticket's Scope names it. Instead of: three nullable color columns.

Decided: the User's name rules apply only in a `:name_and_colors` validation context, never on a join's write-back, because a join's name has already passed a Player's own rules and the account keeps no name until set. Instead of: validating `last_player_name` on every save.

Decided: the stats layout spec no longer expects the 375x667 page to fit without scrolling, only its content down to Delete account, because the name line and the link add 96px and DESIGN v17 Screens > Stats, Fit, says the content (660px) fits with the footer following below. Instead of: shrinking the name line.

Decided: `log_in_as` in the shared system login steps fills a name and presses Save when a new account lands on the name page, and the duplicate in claim_profile_spec is dropped, because every system spec that logs in as a new email now meets that page. Instead of: a copy in each spec.

Deferred (minor): The name and colors page's check that Save never returns to the page compares the return address with "/account/edit" exactly, so a crafted return_to such as "/account/edit/" (which Rails routes to the same page) sends Save back to the page. Compare the routed path instead, ignoring a trailing slash and the query, so every address that opens the page reads as /stats. Filed as 151.
