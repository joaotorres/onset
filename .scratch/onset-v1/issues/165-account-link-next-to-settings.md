# 165: Log in / Log out at the top, next to the settings button

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Accounts
Model:
Effort:
Changelog: Log in, or Your stats and Log out once you are logged in, now sit at the top of the landing, join, How to play, stats, name and colors and delete account pages, beside the settings button.

## Request

Move the log in / log out link to the top of the page, next to the settings button, as most websites do.

Today the landing shows it in the account line under the actions card ("Log in to keep your stats" for a guest; "Logged in as EMAIL", Your stats and Log out when logged in), and the stats page has Log out at its foot.

## Spec references

- SPEC, Accounts, Where an account shows (the account links, the join page's line, the game screens, Log out)
- SPEC, §8 Landing (`/`) (the account links bullet), §8 Settings menu (Opening it), §8 Join page (the closing paragraph)
- SPEC, Accounts, Stats (the page, Back, Log out at the top, Delete account at the foot), Accounts, Deleting an account (After), Accounts, Screens (the return address)
- GLOSSARY, Account links
- DESIGN v18 (the design pass for this ticket): Components > Account links, Content page nav row, Form page shell, Log out button, Account line, Delete account link, Settings button, Landing notice; Shared: Rules added in v18; Screens > Settings button placement, Landing, Join page, Name and colors, Delete account, Stats, How to play; Open questions. Boards `top-landing-p-light`, `top-landing-d-dark`, `top-join-p-dark`, `top-htp-p-light`, `top-stats-p-dark`, `top-name-p-light` win over the older boards for the top rows

## Scope

Touches the views and partials of the landing, the join page, How to play, stats, the name and colors page and the delete account page, a new account links partial rendered by each, the landing's and the stats page's old controls, and the specs that name them. Must not touch the game screens, the login steps, the login link page, the login, logout and return address logic (`ReturnAddress`, `logins#destroy`), the settings menu's partial or behaviour, or the join page's account line under Join.

- One account links partial, rendered by the six pages and nowhere else. Guest: **Log in**, a link to `/login` whose `return_to` is the page's own GET address: `/` on the landing, the join page's address `/games/:code/players/join` (also when the join page is drawn by a refused join, a POST, so never the request path), and on How to play `/how-to-play` with `?game=CODE` when the visit has a valid room code, otherwise no query. Logged in: **Your stats** (a link to `/stats`) then **Log out** (a button posting to `/logout`), no email. On stats, **Log out** alone
- Placement as DESIGN gives it: on the landing and the join page absolutely placed in the settings button's row (landing phone `top: 20px; right: 72px`, desktop `top: 28px; right: 88px`; join page `top: 16px; right: 72px`), on How to play, stats, the name and colors page and the delete account page inside the nav row's right cluster before the settings button, 12px between every item. 14px, weight 600, link role, 44px tall, focus outline radius 8. The settings button keeps its size, look and place on every page; its menu opens over the links
- Retire the landing's account line (`#account_line`, both rows), its partial and the Log out at the foot of stats. The join page's account line (`#join_account_line`) stays as it is. Delete account stays the stats foot's one control, 32px under the stats block or the empty panel, left-aligned
- The join page's top padding goes from 40px to 68px so "Joining room" and the code clear the 44px row (DESIGN, Screens > Join page)
- The form pages' wordmark steps from 28px to 24px below 360px wide. How to play's wordmark is left out below 360px wide, with a room or without, the links staying beside the settings button; from 360px the row holds ← Back, the wordmark, the links and the button. The landing phone logged in below 375px wide moves the wordmark column down 44px and the links take their own row there (DESIGN, Screens > Landing). Nothing else shrinks, wraps or hides
- The widths in DESIGN's fit arithmetic are estimates: measure them in the build and check the 12px clear on the landing at 375, the 15px free on How to play at 360 and the free space on the form pages at 320, as DESIGN's Open questions asks. The How to play wordmark's tracking (spec -0.04em, built -0.025em) is settled in the build: keep the built one, since the 0.3px a letter does not change the fit
- The Delete account notice and the landing notice stay where DESIGN puts them; the notice on desktop must clear the 72px top row (the build checks the card's top, DESIGN's Open questions)
- Update the specs that name the old places: the request specs that read `#account_line` or "Logged in as" on the landing (`sessions_spec`, `stats_spec`, `login_codes_spec`, `name_and_colors_spec`, `account_deletion_spec`), the system specs that click "Log in to keep your stats", `Log out` or read "Logged in as" (`login_spec`, `login_layout_spec`, `account_deletion_spec`, `name_and_colors/leaving_spec`), and the `log_in_as` helper in `spec/support/login_steps.rb`, which waits for "Logged in as" and must wait for the account links instead
- Telemetry: no new event. `logged_out` and the login events fire as before from their server actions; the links are plain navigation, as the account line's were. §17 stays as it is

## Acceptance criteria

- A guest sees **Log in** at the top, beside the settings button, on the landing, the join page and How to play, and no "Log in to keep your stats" anywhere
- Its `href` is `/login?return_to=` the page's own GET address: `/` on the landing; `/games/CODE/players/join` on the join page, including after a refused join; `/how-to-play` on How to play without a room and `/how-to-play?game=CODE` with a valid room code
- A logged-in browser sees **Your stats** and **Log out** at the top, beside the settings button, on the landing, the join page, How to play, the name and colors page and the delete account page, and **Log out** alone on stats; the email shows on none of them but stats' own page body and the join page's line under Join
- **Log out** is a form posting to `/logout` with one place per page. The landing has no `#account_line` and the stats page has no Log out at its foot; its foot holds **Delete account** alone
- The join page keeps `#join_account_line` unchanged beside the top links
- The login steps, the login link page, the big screen and the player screen render no account links
- The links, the settings button and the wordmark do not overlap, in a test at 375 wide (landing logged in and guest, join page, How to play, stats, name and colors, delete account), at 360 and 320 wide (How to play, stats, the form pages, the landing), and at 1280
- At 359px wide or less How to play's wordmark is not shown and the links and the settings button are; at 360px and wider it is shown. The form pages' wordmark is 24px below 360px and 28px from it
- The phone landing is 660px of 667px, guest and logged in alike, at 375×667 (below 375px wide, logged in, the wordmark column starts 44px lower)
- Each link and the settings button has a 44px tall target, 12px apart; keyboard focus shows the focus outline on every link; Tab order runs links before the settings button where they share a row
- Logging in through the top **Log in** brings the browser back to the page it was pressed on (a request spec per page; one system spec through How to play with a room)
- Logging out from any page lands on `/` as before, with the `logged_out` event
- `bin/test-all && bundle exec standardrb` passes

## Verification

`bin/test-all && bundle exec standardrb`

Tests to write first: request specs for the six pages (the links, their hrefs, the guest and logged-in forms, none on the login steps, the login link page, the big screen, the player screen, no `#account_line`, no Log out at the foot of stats); a request spec that a refused join (POST) still carries the join address; system specs for the fit at 320, 360, 375 and 1280 (no overlap, 44px targets, 12px gaps, the landing's 660px, How to play's wordmark hidden below 360px); the existing specs updated as Scope lists.

## Out of scope

- Showing the email at the top, or any menu or avatar
- Putting the account links on the login steps, the login link page or the game screens
- Dropping the join page's account line, or changing its words
- Changing the stats page's Back, which goes to `/`
- Redrawing the older boards, or any design token
- A new telemetry event for the links
- Changing the return address check, login, logout, session or cookie behaviour
- The landing notice's phone gap (ticket 149)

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

Decided: How to play's wordmark is left out below 360px wide, with a room or without, and the account links stay beside the settings button, because only phones narrower than 360px lose it, the browser's Back and the game screen's own way out remain, and the request asked for the links beside the settings button; SPEC, Accounts, Where an account shows says so. Instead of: wrapping the links to a second 44px row below 360px, or dropping the wordmark only in a room.

Decided: the top Log in's return address is the page's own GET address, so a join page redrawn by a refused join (a POST) returns to the join page and not to the POST's path, and How to play carries `?game=CODE` only with a valid room code, because the POST's path has no page to return to. Instead of: the request path as it stands.

Decided: no new `jtTrack` event for the links, because Log in and Log out already send `login_code_requested`, `logged_in` and `logged_out` from their server actions, and the account line's links sent none for the plain navigation. Instead of: an event per link tap.

Decided: priority normal and `Security:` empty, because the ticket moves existing controls and builds the return address through the existing check, with no change to who can log in or see what. Instead of: `Security: yes`.

Decided: the open question on How to play's narrow row is marked answered in DESIGN's Open questions in this commit, as earlier triages did, because the answer lives in SPEC. Instead of: leaving it open for the build.

Triage 165: ready. Gate 2 holds: DESIGN v18 (design-entry 165, commit after the ticket was filed) covers the request, and its one Design question is settled above. Gate 5: no open ticket's request conflicts; ticket 149 (held) may still change the landing notice's phone gap, which this ticket leaves as DESIGN draws it.

Decided: the desktop landing notice hangs 16px under the actions card, not above it, because built at 1280x800 its top was 64.5px, over the 72px top row of the account links, and DESIGN's Open questions names the move under the card as the fallback. Instead of: leaving it above the card under the links.

Decided: the phone landing's 660px of 667px is tested as the content being the same height for a guest and a logged-in browser, with no account line, not as 660px, because at a true 375px wide window the built content is 703px (663px at the 500px window older specs used), the account line's removal being what the figure counted; DESIGN's Open questions records the measure. Instead of: asserting 660px, which the unchanged landing content does not meet.

Deferred (minor): Bring the docs in line with what 165 built. docs/design-system.md still says the phone landing is 660px of 667px (line 290), where the build measured 703px at a true 375px window, with the landing equal in height for a guest and a logged-in browser; line 718 still says the desktop notice hangs 16px above the actions card where v18 puts it under, and the Open question on the landing notice on desktop (line 882) reads as unanswered beside its answer (line 881); and ticket 165's own acceptance criterion and test list say 660px. GLOSSARY.md's Account links entry says "On every page but the game screens and the login pages": name the six pages SPEC (Accounts, Where an account shows) lists instead. Filed as 184.
