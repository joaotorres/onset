# 144: Your stats page: a way back and the same width as the other screens

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Accounts
Model:
Effort:
Changelog: Your stats page has a Back link to the main screen and the same width as the other screens.

## Request

The "Your stats" page needs a link to go back to the main screen, or to wherever the player came from before opening it, and it should have the same width as the other screens.

Seen on desktop Firefox in dark theme (screenshot `/Users/joaotorres/Screenshots/Screenshot 2026-12-09 at 18.15.33.png`). Today the only way off the page is the "Onset" wordmark in the nav row, and SPEC Accounts says the form pages have no Back link. The page is a form page, the 448px box (SPEC §8 Views & UX, Width), while the landing and How to play are wider.

Ticket 129 (delete account) puts its Delete account link on this page too, under Log out, so the two can share a design round.

## Spec references

- SPEC Accounts, Stats (The page; What the page shows, for what sits on it) and Accounts, Screens (The way back: the form pages keep no Back link, the stats page has one)
- SPEC Shared: 8. Views & UX (Width: the stats page is a content page in the 944px box), 8. Byline footer (Where), 8. Settings menu
- GLOSSARY Content page, Form page
- DESIGN `docs/design-system.md` v17: Shared: Rules added in v17 (stats a content page, left-aligned throughout); Components > Content page nav row, Stats block, Log out button (at the foot of stats), Form page shell (no longer `/stats`); Screens > Stats, Settings button placement (Stats); boards `me-stats-d-dark`, `me-stats-p-light`

## Scope

- `app/views/stats/show.html.erb` leaves `layouts/_form_page` for the content page layout: the content page gutter wrapper (`px-5 sm:px-8 lg:px-10`) around the centred 944px box (`mx-auto max-w-[944px]`), the nav row first in it, 16px from the page's top on phones and 28px from 1024px
- The nav row as a partial, `layouts/_content_page_nav`, taking the Back path: "← Back" at the left, a link to `/`; the "Onset" wordmark (20px) and the settings button 12px after it at the right (DESIGN Components > Content page nav row)
- Below it, all left-aligned: "Your stats" 40px under the nav row below 1024px and 64px from 1024px, the email 8px under it as today, the stats block (or the empty panel) 32px under the email, Log out 32px under the block or panel
- The stats block: four across from 640px (`sm:`), 2×2 below; tiles otherwise as built
- Log out: as wide as its text, left-aligned, 16px with a 20px line height, 44px tall, in the link role as today
- Update the view's DESIGN comment to v17
- Must not touch: `layouts/_form_page` and the form pages (the login steps, the login link page), How to play's view and its nav row, the landing's Your stats link, `StatsController` beyond what the layout needs, the name line and Change name and colors (ticket 145), the Delete account link (ticket 129)

## Acceptance criteria

- At 1280×800 the stats page's nav row is 944px wide and centred, 44px tall, its top 28px from the page's top; at 375×667 it is the window less 40px wide and its top 16px from the top
- The nav row's first element is a "← Back" link to `/`: 44px tall, 14px weight 600, `gray-300` in the dark theme and `gray-700` in the light, no underline, primary text on hover, the focus outline at radius 8 on keyboard focus. Its left edge is the box's left edge
- At the nav row's right: an "Onset" link to `/` at 20px, weight 800, then the settings button (44×44) 12px after it, its right edge the box's right edge. The settings menu opens from it as on How to play
- Back carries no `jtTrack` action and sends no event; §17 is unchanged
- "Your stats" (36px) starts at the box's left edge, 64px under the nav row at 1280×800 and 40px at 375×667
- With finished games: at 1280×800 the four tiles sit on one row, equal widths, 12px apart, spanning the box (each about 227px); at 640px wide they still sit on one row; at 375×667 they are 2×2. The block's top is 32px under the email
- With no finished game: the empty panel spans the box, 32px under the email
- Log out is a button posting to `/logout`, left edge at the box's left, as wide as its text (narrower than the box), 44px tall, 16px text, 32px under the block or panel
- At 375×667 with numbers and a one-line email the page does not scroll and the byline footer's bottom is the window's bottom; at 1280×800 too. The byline footer is in the same 944px box as the content
- Both themes: the page ground, text and panels are as today (the page takes the theme; the settings menu works on it)
- The login steps and the login link page are unchanged: still the 448px box with the wordmark at the left of the nav row and no Back link (`spec/system/login_layout_spec.rb` still passes unchanged)
- A browser that is not logged in still goes to `/login?return_to=/stats`

## Verification

`bin/test-all && bundle exec standardrb`

Write first: a system spec, `spec/system/stats_layout_spec.rb`, that logs in (as `login_layout_spec.rb` does; move its `log_in_as` into `spec/support/` if both files need it) and measures, at 375×667 and 1280×800, the nav row (width, height, top), Back's and the settings button's edges, the 12px wordmark gap, the heading's gap and left edge, the tiles four across and 2×2 (and one row at 640px wide), Log out's width, height and gap, and the footer at the window's bottom with no scroll, in both themes; and a request spec case in `spec/requests/stats_spec.rb` that the page's first nav link is "← Back" to `/` with no `data-action`, and that the main content is in the `max-w-[944px]` box, not `max-w-md`.

## Out of scope

- A return address for Back (`?return_to=` or the referrer): it always goes to `/`
- A Back link on the form pages, or any change to them
- Moving How to play onto the new partial, or any change to How to play's nav row
- The name line and Change name and colors (ticket 145) and the Delete account link (ticket 129), which this layout leaves room for
- Any new event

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

Decided: ready, no further spec change: the gap triage's SPEC edit (Accounts, Stats, The page; Screens, The way back; §8 Width, Byline footer, Settings menu) and DESIGN v17 cover the request, and the ticket carries no Design proposes, conflicts or question lines. Instead of: another spec pass.

Decided: the nav row is a new partial, `layouts/_content_page_nav`, rendered by stats only; How to play keeps its own markup, because moving it would give its Back the focus outline and its row DESIGN's 16px/28px top (How to play's is 24px/40px), a change to a page the request does not name. Instead of: rendering How to play's nav row from the partial too.

Decided: the stats block sits 32px under the email until ticket 145 adds the name line between them, because DESIGN v17 draws the block 32px under Change name and colors, which 145 builds. Instead of: leaving room for a name line that does not exist yet.

Decided: no `Blocked by:`, because 129 is already blocked by 144 and 145 is not yet triaged; both add to the layout this ticket builds. Instead of: waiting on 145.

Decided: Priority normal, Feature Accounts, no Model or Security, because it is a visible change to a working page, on the stats page's feature as 128, 129 and 134, and a layout-only build with the login redirect unchanged. Instead of: Priority high, or a new Feature name.

Deferred (minor): Move the system specs' copied layout helpers into spec/support, as CLAUDE.md's Testing rule asks: `css(selector, property)` is defined identically in spec/system/stats_layout_spec.rb, account_deletion_spec.rb and login_layout_spec.rb, and `inner_height` in stats_layout_spec.rb, login_layout_spec.rb and byline_footer_fit_spec.rb. Check the other system specs for further copies of the same getComputedStyle and window measurement helpers (page_rect and the like) and move those too, into one module included for system specs. Filed as 150.
