# 144: Your stats page: a way back and the same width as the other screens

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

The "Your stats" page needs a link to go back to the main screen, or to wherever the player came from before opening it, and it should have the same width as the other screens.

Seen on desktop Firefox in dark theme (screenshot `/Users/joaotorres/Screenshots/Screenshot 2026-12-09 at 18.15.33.png`). Today the only way off the page is the "Onset" wordmark in the nav row, and SPEC Accounts says the form pages have no Back link. The page is a form page, the 448px box (SPEC §8 Views & UX, Width), while the landing and How to play are wider.

Ticket 129 (delete account) puts its Delete account link on this page too, under Log out, so the two can share a design round.

## Comments

Decided: one ticket for the back link and the width, since both change the stats page's layout and SPEC's form page rules together. Instead of: two tickets.

Design gap: SPEC decides both parts against the request, so the design pass cannot draw them until triage rewrites it. (1) SPEC Accounts, Screens, The way back says the form pages, stats among them, have no **← Back** link and the "Onset" wordmark is the way back. Does the stats page get a back link, and does it go always to `/` or to the page that opened it (a return address such as `/login`'s `?return_to=`, which the landing's **Your stats** link would then pass)? What does it say ("← Back" as on How to play, or "Back to the main screen" as after a game), and where does it sit (the nav row, as How to play's, or at the foot)? Do the other form pages (the login steps, the login link page, the delete account page of 129) get one too, or stats alone? (2) SPEC §8 Views & UX, Width puts the stats page in the 448px form page box. Which width does it take instead: the 672px content page reading width of jt-playbook `LAYOUT.md`, or How to play's 944px box? Does the delete account page (129) stay a 448px form page, and does stats then move from SPEC's form page list to the content page one (which also moves its byline footer rule, §8 Byline footer)?
