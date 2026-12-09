# 132: Log in by the link in the login email

Status: deployed
Kind: visual
Blocked by: 131
Priority: normal
Feature: Accounts
Model: fable
Security: yes
Effort:
Changelog: The login email has a link too: open it and press Log in to log in on that browser.

## Request

Split from 128. The login email also carries a link that logs in the browser that presses its Log in button: single-use, its token stored only as a digest, expiring with its code, and exempt from the wrong-code waits.

## Spec references

- SPEC Accounts, Login (the login link beside the code), Codes and limits (A code, The login link), Screens (Login link page, The return address), The email (the link line), Telemetry
- SPEC Shared: 4. Data Model, Account tables (`login_codes.link_token_digest`)
- SPEC Shared: 5. Routes (`GET`/`POST /login/link/:token`; Rate limits, Login)
- SPEC Shared: 17. Telemetry (`logged_in` with `method: "link"`; Privacy, `redact_paths`)
- `docs/design-system.md` v16: Screens > Login link page; Components > Form page shell
- jt-playbook `AUTH.md`, Login link beside the code

## Scope

- Each code gets a long random link token, its digest in `login_codes.link_token_digest`; a new code for the email replaces both
- The email gains "Or log in on this device: LINK" with the full `https://onset.joaotorr.es/login/link/TOKEN` URL
- `GET /login/link/:token`: the form page shell, "Log in to Onset", "as EMAIL", and **Log in** posting to the same path. Signs nobody in and changes nothing
- `POST /login/link/:token`: logs this browser in (creating the User for a new email), marks the code used, clears the email's failure count, sets the known-browser cookie as a code login does, sends `logged_in` with `method: "link"` and goes to the return address stored with the code. Exempt from the wrong-code waits; counts toward the per-IP try limit
- A link expired, used, replaced or never existing: on GET and POST, "This login link has expired or was already used." in the base error box and **Get a new code** to `/login`, with no email and no Log in, the same for every case
- `/login/link/:token` declared in `redact_paths` (`config/application.rb`), so telemetry never sees the token
- A security review of the build's diff before it is marked done
- Must not touch: the code step's behaviour, the game

## Acceptance criteria

- The email's body carries the link line; the token appears nowhere in the database but as a digest
- Opening the link (GET), any number of times, signs nobody in and leaves the code usable
- Pressing Log in logs this browser in and lands on the return address; a second press, or the code typed afterwards, fails as used
- A newer code request for the email makes the older link show the expired message; so does a link past its code's 10 minutes
- During a wrong-code wait for the email, the link still logs in, and the login clears the wait
- An unknown token shows the same message, page and status as an expired one, with no email
- Over the per-IP try limit, the POST comes back with the wait and logs nobody in
- `redact_paths` covers `/login/link/:token`
- `logged_in` fires with `method: "link"` and `new_account`
- The `security-review` skill has been run on the build's diff, its findings fixed or filed as requests, and the outcome noted in this ticket's Comments

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: a request spec for GET signing nobody in, POST logging in once, the four dead-link cases reading alike and the wait exemption; a mailer spec for the link line.

## Out of scope

- Any change to the code step or its limits
- Remembering which device opened the email, or a link without a code

## Comments

Design: v16 (design-entry 128, 435da1e) covers the login link page and its expired state.

Decided: a dead link answers 410 on GET and POST alike, because the ticket asks for one status for every case and 410 says "gone" without separating the cases. Instead of: 404 or 422.

Decided: the per-IP try limit shows as the wait in the base error box above Log in, on the link page with status 422 and the link kept usable, because the ticket says the POST "comes back with the wait" and the design drew no wait state (SPEC Screens and design-system updated, derived). Instead of: the dead-link page, which would burn a valid link's meaning.

Decided: the link page sends `Referrer-Policy: no-referrer` and `Cache-Control: no-store`, because the token is in its address and the byline footer links off-site. Instead of: relying on the browser default.

Decided: the link is exempt from the code's 5 tries as well as the wrong-code waits, because a 256-bit token cannot be guessed; every press still counts toward the per-IP try limit, unknown tokens included. Instead of: counting it against the code's tries.

Security review (build diff): the `security-review` skill could not run, since its diff command needs `origin/HEAD` and this repo has no remote. I reviewed the diff by hand instead. Token is 256 random bits, kept only as an HMAC digest under a unique index. GET consumes nothing, so a mail scanner cannot use the link up. POST is CSRF-protected and its single use is one conditional UPDATE under the failure-row locks, so two presses cannot both win. Every dead case renders one page and one status with no email. The mailed URL comes from the configured host, never the request's Host header. The return address goes through `ReturnAddress.safe`. Telemetry gets `/login/link/:token` through `redact_paths`. Finding left, not fixed: Rails' request log line still prints the path with the token, which is a single-use link good for 10 minutes and stored nowhere but those logs; the param is filtered but the path is not. No change made, as it is not a user-noticeable request.

Deferred: the login link's token reaches the production logs in clear, though SPEC Accounts and AUTH.md keep only its digest: Rails' request log line ("Started GET /login/link/TOKEN" and the same for the Log in POST) prints the path, and `filter_parameters` covers only params. Anyone who reads the logs within the link's 10 minutes can log in as that email. Redact the token from every log line that carries the request path, for GET and POST alike, the way telemetry's `redact_paths` already does, and check the other logs that record paths on the server (kamal-proxy's request log) and that nothing else logs the token (the mailer's delivery log, error reports). A request spec proves the log output holds no token. Since the build could not run the `security-review` skill (no `origin/HEAD`), this follow-up's build runs it, or reviews by hand and says so. Filed as 137.

Decided: left out of 132 and filed as a follow-up by quick review 20261208-221001, because the link works as its criteria ask and the leak is in logging. Instead of: reopening 132.
