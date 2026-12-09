# 144: Your stats page: a way back and the same width as the other screens

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

The "Your stats" page needs a link to go back to the main screen, or to wherever the player came from before opening it, and it should have the same width as the other screens.

Seen on desktop Firefox in dark theme (screenshot `/Users/joaotorres/Screenshots/Screenshot 2026-12-09 at 18.15.33.png`). Today the only way off the page is the "Onset" wordmark in the nav row, and SPEC Accounts says the form pages have no Back link. The page is a form page, the 448px box (SPEC §8 Views & UX, Width), while the landing and How to play are wider.

Ticket 129 (delete account) puts its Delete account link on this page too, under Log out, so the two can share a design round.

## Comments

Decided: one ticket for the back link and the width, since both change the stats page's layout and SPEC's form page rules together. Instead of: two tickets.

Design gap: SPEC decides both parts against the request, so the design pass cannot draw them until triage rewrites it. (1) SPEC Accounts, Screens, The way back says the form pages, stats among them, have no **← Back** link and the "Onset" wordmark is the way back. Does the stats page get a back link, and does it go always to `/` or to the page that opened it (a return address such as `/login`'s `?return_to=`, which the landing's **Your stats** link would then pass)? What does it say ("← Back" as on How to play, or "Back to the main screen" as after a game), and where does it sit (the nav row, as How to play's, or at the foot)? Do the other form pages (the login steps, the login link page, the delete account page of 129) get one too, or stats alone? (2) SPEC §8 Views & UX, Width puts the stats page in the 448px form page box. Which width does it take instead: the 672px content page reading width of jt-playbook `LAYOUT.md`, or How to play's 944px box? Does the delete account page (129) stay a 448px form page, and does stats then move from SPEC's form page list to the content page one (which also moves its byline footer rule, §8 Byline footer)?

Decided: SPEC follows the request over Accounts, Screens, The way back and §8 Views & UX, Width, which ruled both parts out, because the request names those rules and asks for the change. Instead of: keeping the stats page a form page with no back link.

Decided: the stats page's Back always goes to `/`, because the landing's Your stats is the one link into the page (the login redirect and Keep my account only return to it), so the landing is always where the player came from. Instead of: a return address passed by the opening link, as `/login`'s `?return_to=`.

Decided: the link reads "← Back" and sits at the left of the nav row, with the wordmark and settings button at the right, as How to play's, because that is the app's one Back link pattern on a content page. Instead of: "Back to the main screen" at the foot, the game over link's words.

Decided: the stats page alone gets a Back link; the login steps, the login link page and the delete account page stay form pages with the wordmark as the way back, because the request names the stats page and their return address already takes the player back. Instead of: a Back link on every form page.

Decided: the stats page becomes a content page in How to play's 944px box, because the request asks for the same width as the other screens and 944px is the one content width Onset has (jt-playbook LAYOUT.md, Decision 6). Instead of: the 672px reading width of LAYOUT.md, still narrower than How to play and the landing.

Decided: the delete account page (129) stays a 448px form page, because it is one short confirm task. Instead of: moving it with stats.

Decided: Back sends no event, because it is plain navigation and How to play's Back sends none. Instead of: a new `stats_back` event in §17.

Decided: briefed in 20261209-129-143-144-145; the stats boards `acct-stats-p-dark` and `acct-stats-empty-d-light` are left as drawn, not redrawn from the code, because ticket 134 built them as drawn (the view matches DESIGN v16, Screens > Stats) and the brief draws the page anew on new `me-stats-*` boards, the code being the truth for the built page. Instead of: redrawing them first, which would ask about their `exploring` mark.

Decided: design entry v17 changes existing rules in `docs/design-system.md` as the request asked: stats leaves Components > Form page shell for a content page with How to play's nav row (Components > Content page nav row, new), its heading 64px under the nav row from 1024px and 40px on phones (not the shell's 96px), the Stats block goes four across from 640px (was 2×2 at every width), and the page is left-aligned throughout, because the request asks for a way back and the other screens' width and SPEC leaves the layout in the wider box to the design pass. Instead of: keeping the 2×2 grid, which leaves 466px tiles mostly empty at 944px.

Decided: the canvas and the return agree (six boards added in section 18, SettingsMenu changed in place, no board moved); `acct-stats-p-dark` and `acct-stats-empty-d-light` stay as the built 448px page and `me-stats-d-dark` and `me-stats-p-light` win, recorded in DESIGN Screens > Stats. Instead of: removing the old boards.
