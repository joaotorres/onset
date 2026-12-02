# 93: Rate-limited landing and join pages renew the display cookies

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Themes
Model:
Effort:
Changelog: Behind the scenes: the "Too many new games" and "Too many join attempts" pages now renew your theme and Color-blind picks for another year, as every other page does.

## Request

Deferred from 78. Behind the scenes: the landing and the join page shown back over their rate limit (`429`) renew the `theme` and `card_colors` cookies like every other page the layout renders. Ticket 78's Scope names them ("the landing's and join page's 429") and SPEC §10 says "every page the layout renders", but both pages are rendered from a `rate_limit` callback (`app/controllers/games_controller.rb`, `app/controllers/players_controller.rb`), a before_action that halts, and Rails skips after_actions then, so `RenewsDisplayCookies#renew_display_cookies` never runs for them. Renew there too, in a way that still leaves the `204`, JSON, redirect and `head` answers alone, and add the two examples `spec/requests/display_cookie_renewal_spec.rb` lacks. Check every other page a before_action can render the same way.

## Spec references

No spec change. Already covered by:

- Shared: 10. Cards and visual system > Themes, "Stored per browser": every page the layout renders sends the `theme` cookie back with a fresh year while it holds `light` or `dark`
- Shared: 10. Cards and visual system > Palette, "Stored per browser": the same for `card_colors` while it holds `colorblind`
- Shared: 10. Cards and visual system > Themes, "The static error pages": plain HTML files the layout never renders, which only read the cookie
- Shared: 5. Routes > Rate limits: room creation answers 429 with the landing back, joining with the join page back

## Scope

- The display cookie renewal (`RenewsDisplayCookies`, the one place every page controller passes through) runs for a page whichever callback rendered it, an action or a callback that halts the chain (the two `rate_limit` `with:` callbacks today, and any later one), with no renewal call written into each callback
- The rule for which responses renew is unchanged: a page the application layout renders, renewing each cookie whose value `ThemesHelper#chosen_theme` and `#chosen_card_colors` accept, with the attributes ticket 78 gave it (path `/`, a year, SameSite Lax, not HttpOnly)
- The search the request asks for, done in triage: the only callbacks that render a page are the room-creation and joining rate limits. Every other halting callback answers with no layout page: the in-game, host and ready limits `head :too_many_requests`, `allow_browser` renders the static `public/406-unsupported-browser.html` without the layout, and a missing room or player raises to the static 404. None of those may renew
- Must not touch: the rate limits themselves (counts, keys, messages, status), `settings_controller.js`, the static error pages, `ThemesHelper`'s reading rule, the encrypted `player_token` and `host_game` cookies

## Acceptance criteria

- `POST /games` over its limit (429, the landing back with "Too many new games. Try again in a minute.") with `theme=light` and `card_colors=colorblind` answers with a `Set-Cookie` for each, path `/`, expiring a year from now (within a minute), SameSite Lax, without HttpOnly
- `POST /games/:code/players` over its limit (429, the join page back with "Too many join attempts. Try again in a minute.") does the same
- An in-game request over its limit (such as `POST /games/:code/ready`, a bodiless 429) sends no `theme` or `card_colors` `Set-Cookie`
- A page load from a browser `allow_browser versions: :modern` refuses (406, the static unsupported-browser page) sends no `theme` or `card_colors` `Set-Cookie`
- Every existing example in `spec/requests/display_cookie_renewal_spec.rb` stays green: each page still renews, the 422 join page still renews, and the `204`, `/clock` and redirect answers still send neither cookie
- The existing rate limit specs (`spec/requests/games/create_spec.rb`, `spec/requests/players/create_spec.rb`, `spec/requests/in_game_rate_limits_spec.rb`) stay green

## Verification

`bin/test-all && bundle exec standardrb`

Write first, and show they fail before the change: in `spec/requests/display_cookie_renewal_spec.rb`, under the `"rate limits"` shared context (`spec/support/requests/rate_limits.rb`) for the limited ones, one example each for the two 429 pages, one for a bodiless in-game 429 and one for the 406 (an old browser's `User-Agent`). The two 429 page examples fail today; the other two pass before and after and guard the change. The file stays under 8 s.

## Out of scope

- Renewing on responses that render no page (`204` actions, JSON, redirects, `head` answers, the static error pages)
- Changing which values are accepted, or deleting a value the server does not accept
- Moving or deduplicating the spec helpers in `spec/requests/display_cookie_renewal_spec.rb` (ticket 94 covers spec helpers elsewhere)
- Ticket 90's changes to `PlayersController` and `GamesController` (the free colors and `host?`): whichever builds second keeps the other's edit

## Comments

Decided: no spec change, because SPEC §10 Themes and Palette already say every page the layout renders renews, and the two 429 pages are such pages; the code missed them, the spec did not. Instead of: naming the 429 pages in §10.

Decided: the renewal moves into the concern so it runs after any callback that renders a page, not a call added to each `rate_limit` lambda, because a page rendered from a later callback would miss it again, the same flaw. Instead of: calling `renew_display_cookies` in the two lambdas.

Decided: the search for other pages a before_action renders finds only the two rate limits: the in-game and host limits answer `head`, `allow_browser` sends the static 406 file without the layout, and missing rooms or players raise to the static 404; the 406 and an in-game 429 get guard examples because a renewal that runs past a halt would otherwise reach them. Instead of: no guard examples.

Decided: no blocker on 90 or 94, because 90 edits the host check and free colors in the same controllers but not their rate limits, and 94 edits spec helpers in other files; whichever builds second keeps the other's edit. Instead of: blocking on 90.

Decided: Priority low, Feature Themes (ticket 78's), Model and Security left empty, because only a burst over the room-creation or join limit meets these pages and the next page load renews anyway, the fix is one concern with request specs, and the cookies are display preferences with no identity (§17 Privacy). Instead of: normal, Model: fable or Security: yes.

Decided: the application layout calls `RenewsDisplayCookies#renew_display_cookies` (a helper_method the concern still owns) instead of an after_action, because "a page the layout renders" is then the trigger itself: it runs whichever callback rendered the page, and never for a 204, redirect, head answer or the static 406 (rendered `layout: false`, which an around_action with a text/html check would have renewed). Instead of: a prepended around_action that would need a separate test for the layout.
