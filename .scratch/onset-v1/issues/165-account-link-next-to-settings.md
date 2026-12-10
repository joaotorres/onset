# 165: Log in / Log out at the top, next to the settings button

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Move the log in / log out link to the top of the page, next to the settings button, as most websites do.

Today the landing shows it in the account line under the actions card ("Log in to keep your stats" for a guest; "Logged in as EMAIL", Your stats and Log out when logged in), and the stats page has Log out at its foot.

## Comments

Design gap: SPEC places the account controls where the request moves them from (§8 Landing, the account line under the actions card; Accounts, Where an account shows: the landing's line, the join page's line under Join, Log out on the stats page, and "Game screens (the big screen, the player screen) and How to play show nothing of accounts"; Accounts, Stats: "**Log out** sits at the foot"). No sentence says which pages carry a link at the top, what it shows when logged in, what happens to the old places, or where a top Log in returns to, so no screen can be briefed. Four questions for triage:

**Which pages.** Which pages get the account link at the top, beside the settings button?

**1.** Every page with the page-size settings button but the login steps and the login link page: the landing, the join page, How to play, stats, name and colors and delete account (recommended): one header on every page, as the request's "as most websites do" asks; the login pages would only link to themselves. SPEC's "How to play shows nothing of accounts" changes

**2.** Only the landing and stats, where the controls are today: smaller change, but a player on How to play or the join page sees no way to log in or out at the top

**What it shows logged in.** A guest sees a Log in link; what does a logged-in browser see at the top?

**3.** "Your stats" and "Log out", no email (recommended): the two actions the landing's line has today, short enough for a 375px top row beside the settings button; the email stays on stats, where it shows in full

**4.** "Log out" alone; Your stats and "Logged in as EMAIL" stay under the landing's actions card

**5.** The email as a link to stats, then Log out: says who is logged in, but a 254-character email has to be cut on a phone

**The old places.** What happens to the landing's account line, the join page's line and Log out at the foot of stats?

**6.** The landing's line and the stats foot's Log out go, the top being the one place; the join page keeps its line, since it says whether this game counts ("Log in to count this game in your stats", "Playing as EMAIL. This game counts in your stats."); Delete account stays at the foot of stats (recommended)

**7.** All three go, the join page's line too: the join page then no longer says the game will count

**8.** All three stay and the top is added: two Log in or Log out controls on one page

**Where Log in returns.** The top Log in link opens `/login` with which return address?

**9.** The page it was pressed on, as the join page's line returns to the join page today (recommended): logging in from How to play or a join page brings the player back there

**10.** Always `/`, as the landing's line does today

Gap settled in SPEC (Accounts, Where an account shows; §8 Landing; §8 Settings menu; Accounts, Stats; Deleting an account, After) and GLOSSARY (Account links). Next: the design pass.

Decided: the account links sit at the top beside the settings button on the landing, the join page, How to play, stats, name and colors and delete account, not on the login steps, the login link page or the game screens, because the request asks for the top "as most websites do" and the login pages would only link to themselves. Instead of: only the landing and stats.

Decided: logged in, the top shows Your stats and Log out with no email, and on the stats page Log out alone, because the two fit a 375px row beside the settings button and the email shows in full on stats. Instead of: Log out alone, or the email as a link to stats.

Decided: the landing's account line and the Log out at the foot of stats go, the join page keeps its line under Join, and Delete account stays at the foot of stats, because the request moves the link and the join page's line says whether this game counts. Instead of: dropping the join page's line too, or keeping all three beside the top links.

Decided: the top Log in's return address is the page it was pressed on, path and query, as the join page's line returns to the join page today, through the existing return address check. Instead of: always `/`.

Decided: the stats page's Back still always goes to `/`, though Your stats now opens it from any page, because the landing is the home every page returns to and a plain link needs no history. Instead of: Back to the page that opened stats.

Decided: the brief draws six new `top-` boards from the code as built (landing phone and desktop, join page, How to play, stats, name and colors with the delete account page's row in a callout), and leaves every existing board of those screens as drawn (`acct-landing-*`, `acct-join-*`, `me-stats-*`, `me-name-p-dark`, `me-delete-p-light`, `me-landing-deleted-p-dark`, the How to play and landing boards), because tickets 128, 129, 133, 144 and 145 changed these screens after their boards and new boards keep the older drawings as history, as v16 and v17 did. Instead of: redrawing those boards in place, which for the `me-*` boards the handoff doc still marks `exploring` would need asking first.

Decided: the brief holds to six boards with the other states, both themes, focus and the desktop width in callouts, and draws desktop as a board only for the landing, because the top rows are tightest at 375 and the round cap is 6 boards. Instead of: a phone and a desktop board per screen.
