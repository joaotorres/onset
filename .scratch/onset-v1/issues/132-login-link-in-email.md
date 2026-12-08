# 132: Log in by the link in the login email

Status: ready-for-agent
Kind: visual
Blocked by: 131
Priority: normal
Feature: Accounts
Model: fable
Security: yes
Effort:
Changelog:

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
