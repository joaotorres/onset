# 93: Rate-limited landing and join pages renew the display cookies

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 78. Behind the scenes: the landing and the join page shown back over their rate limit (`429`) renew the `theme` and `card_colors` cookies like every other page the layout renders. Ticket 78's Scope names them ("the landing's and join page's 429") and SPEC §10 says "every page the layout renders", but both pages are rendered from a `rate_limit` callback (`app/controllers/games_controller.rb`, `app/controllers/players_controller.rb`), a before_action that halts, and Rails skips after_actions then, so `RenewsDisplayCookies#renew_display_cookies` never runs for them. Renew there too, in a way that still leaves the `204`, JSON, redirect and `head` answers alone, and add the two examples `spec/requests/display_cookie_renewal_spec.rb` lacks. Check every other page a before_action can render the same way.

## Comments
