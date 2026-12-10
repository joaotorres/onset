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

Design question: How to play from a room, below 360px wide. Its nav row cannot hold ← Back, the wordmark, Your stats, Log out and the settings button at 320 or 340 wide, so the wordmark has to go or the links have to move. From a room, Back goes to the game and the wordmark is the only link to the landing; the page's closing "Start a game" only shows without a room. Not drawn on any board. Behaviour: SPEC, Accounts, Where an account shows (the links "beside" the settings button) and §5 Routes (`/how-to-play?game=`).

**How to play's top row below 360px.** Phones narrower than 360px are rare; at 360 and wider the row holds everything (about 15px free at 360, 30px at 375).

**1.** Drop the wordmark from How to play's row below 360px (recommended): only those phones lose the link to the landing, and the browser's Back and the game screen's own way out remain. The links stay beside the settings button. Changing it later costs a small ticket

**2.** Keep the wordmark and wrap the account links to a second 44px row below 360px: nothing is lost, but the page grows 44px there and the links are no longer beside the settings button, which SPEC says

Decided: the design system's draft takes no rule for the case and lists it in Open questions, because dropping a link is a behaviour a user would notice and triage settles it under gate 1, though the design tool recommends dropping the wordmark. Instead of: writing the drop into DESIGN as a visual rule.

Decided: design-entry 165 retires or changes these existing rules and lines, each one the request or the brief asked for: the landing's Account line component and its two rows (Components > Account line, Screens > Landing, v16 rule "Landing desktop: the account line hangs under the actions card"), the v16 rule that "The game screens and How to play show nothing of accounts" (How to play now carries the links), Log out's two placements (the landing's account line and the stats foot, Components > Log out button), "Delete account right under Log out, no gap" and "quieter than Log out by size" (Components > Delete account link, Shared: Rules added in v17), and the v17 "Log out and Delete account start at the box's left edge" line. Instead of: leaving them as history beside the new rules.

Decided: the guest How to play row is written as 216px of 335px, about 119px free at 375 (Back 50 + wordmark 52 + Log in 46 + button 44 + two gaps of 12), because the return's "about 55px free" does not add up from its own widths. Instead of: copying the return's figure.

Decided: the guest landing with the notice after deleting is written as a page of 786px on the phone (content 726px of 667px, 59px over), derived, because the notice adds 66px to the 660px content and the account line that made it 850px is gone; the return left the figure out. Ticket 149 (the notice's 20px or 24px phone gap) may still change it. Instead of: leaving v17's 850px.

Decided: the How to play wordmark's tracking (spec and boards -0.04em, the built page `tracking-tight`, -0.025em) is a build-checks line in Open questions, because the 0.3px a letter does not change the fit. Instead of: a ticket of its own or a rule.
