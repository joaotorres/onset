# 145: Account name and preferred colors

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Logging in for the first time asks for a name (or alias) to play under and up to 3 preferred colors in order, and joining a room while logged in fills in that name and the first of those colors still free in the room.

Seen on the join page while logged in (screenshot `/Users/joaotorres/Screenshots/Screenshot 2026-12-09 at 18.23.45.png`): "Your name" is empty and the first free color is picked, though the page says "Playing as EMAIL". The owner wants registering to ask for the name and the colors once, so joining needs no typing.

The colors are an order of preference: when another player in the room already has the first, the second is picked, then the third, then the first free color as today.

This reverses ticket 128's decision that a first login creates the account silently with no sign-up step (SPEC Accounts). Accounts made before this ship have no name or colors yet; how they get them is for triage. The name and colors are presumably changeable later, from the stats page or elsewhere; also for triage.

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
