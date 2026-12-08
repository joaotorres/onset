# 130: Log in with an emailed code

Status: ready-for-agent
Kind: visual
Blocked by:
Priority: normal
Feature: Accounts
Model: fable
Security: yes
Effort:
Changelog:

## Request

Split from 128. A player can log in to Onset with a 6-digit code sent to their email, and log out: the email step, the code step, the login email, a session that lasts a year from last use, the per-email limits, and the account line on the landing that leads there.

## Spec references

- SPEC Accounts (the intro), Login (all but the known-browser cookie), Codes and limits (A code, Per email, Over a limit, Every failed code), Screens (The way back, Email step, The return address, Code step), The email (without the link line), Where an account shows (Landing, Log out), Mail, Telemetry
- SPEC Shared: 4. Data Model, Account tables (`users`, `sessions`, `login_codes`, `login_failures`, `login_requests`)
- SPEC Shared: 5. Routes (`GET`/`POST /login`, `GET`/`POST /login/code`, `POST /logout`; Rate limits, Login)
- SPEC Shared: 8. Views & UX (Width, form page); 8. Landing (the account line); 8. Byline footer and 8. Settings menu (the form pages); Shared: 10, Themes (the form pages)
- SPEC Shared: 12. Background Jobs (`CleanupLoginRecordsJob`)
- SPEC Shared: 13. Deployment (`config/deploy.yml` env, `.kamal/secrets`)
- SPEC Shared: 17. Telemetry (Custom events `login_code_requested`, `logged_in`, `logged_out`; Privacy)
- `docs/design-system.md` v16: Shared: Rules added in v16; Components > Form page shell, Email field, Login code field, Log out button, Account line; Screens > Settings button placement (form pages), Landing (account line), Login, email step, Login, code step
- jt-playbook `AUTH.md` (Login code length, Guess limit across codes) and `MAIL.md` (New app); dishapp's `Login`, `LoginCode`, `LoginFailure` and `LoginRequest` models as a reference build

## Scope

- One migration: the tables `users`, `sessions`, `login_codes` (with `link_token_digest` nullable and unique, left empty until the login link ticket), `login_failures` and `login_requests`, exactly as SPEC §4 Account tables gives them
- Rails 8's authentication generator, with its password parts removed (no `password_digest`, no password reset mailer, no `bcrypt` need for passwords): `User`, `Session`, `Current`, the `Authentication` concern. Every existing page and action stays open to a browser with no session: nothing in the game requires login
- The session cookie: signed, httponly, SameSite Lax, renewed with its `sessions` row on each page a logged-in browser loads; a session unused for a year logs nobody in
- The email step and code step controllers and views on a form page shell partial (the nav row with the "Onset" wordmark linking to `/` and the settings button, the 448px box, the byline footer), per the design system's Form page shell; both noindex as every new page
- Codes: 6 digits, digest only, 10 minutes, 5 tries, a new code replacing the one before (`replaced_at`). The email in progress kept in the Rails session for 10 minutes. The return address validated as a path on Onset (`/` otherwise) and stored with the code
- Per-email limits: 3 codes sent in 10 minutes and the guess limit across codes (`login_failures` under a row lock: no wait for the first 10 failures in a row, then 1, 5, 30 and 60 minutes), counted for every email typed, known or not, in `login_requests` and `login_failures`. Over a limit the page comes back with "Try again in N minutes", minutes rounded up; a try during a wait is not checked and not counted
- The login mailer: plain text, from `MAIL_FROM`, the subject "123456 is your Onset login code", the body as SPEC The email gives it but for the "Or log in on this device: LINK" line, which the login link ticket adds
- Mail config per `MAIL.md` New app: ActionMailer SMTP from the four `MAILTRAP_SMTP_*`, `MAIL_FROM` and the four secrets in `config/deploy.yml`, the Keychain lines in `.kamal/secrets`, production failing at boot without `MAIL_FROM` (but not in `assets:precompile` under `SECRET_KEY_BASE_DUMMY`), mailer URLs on `onset.joaotorr.es`
- `docs/deploy.md`: the four Keychain items the owner creates by hand before the first deploy of this build, and the one-time check after it (one email to Gmail, spf, dkim and dmarc passing with `d=mail.joaotorr.es`)
- `POST /logout`: ends this browser's session and lands on `/`
- The landing's account line under the actions card: the guest link "Log in to keep your stats" to `/login?return_to=/`; logged in, "Logged in as EMAIL" and **Log out** (Your stats arrives with the stats ticket)
- `CleanupLoginRecordsJob` hourly in `recurring.yml`, as SPEC §12
- `login_code_requested`, `logged_in` (`method: "code"`, `new_account`) and `logged_out` through `track_event`, riding the flash, with nothing naming the account
- Must not touch: the game logic, broadcasts, the game screens, How to play, the join page

## Acceptance criteria

- `GET /login` shows "Log in to Onset", the sub-line, an "Email" field and **Send code**, in the form page shell with the settings menu and byline footer, the wordmark linking to `/`
- A blank email shows "Enter your email." and a malformed one "That doesn't look like an email." under the field, the form `novalidate`
- A valid email sends one plain-text email whose subject is the code followed by " is your Onset login code", stores only the code's digest, and opens `/login/code`, which shows "Check your email" and the email
- `GET /login/code` with no email in progress, or one older than 10 minutes, redirects to `/login`
- The right code logs in, creating the User silently for a new email (trimmed, lowercased), and goes to the stored return address; a `return_to` of another host, `//...` or a full URL goes to `/`; a logged-in browser opening `/login` goes straight to its return address
- A wrong, expired, replaced or used-up code (5 tries) shows "That code didn't work. Check it, or get a new one." with the typed code kept; the field never submits itself
- A fourth code for one email inside 10 minutes is refused on the email step with "Try again in N minutes" and the email kept, the same for an email with no User
- After 10 failed tries in a row across codes for one email, the next failure starts a 1-minute wait, then 5, 30 and 60; a try during a wait is not checked and not counted and shows the wait with the code kept; a login clears the count; a count whose last failure is 24 hours old reads as zero
- **Use a different email** returns to `/login` with the email filled in
- The session cookie is signed, httponly and SameSite Lax; a logged-in page load renews the cookie and touches the `sessions` row; a session unused for a year no longer logs in
- `POST /logout` ends the session and lands on `/`; the account line then shows the guest link
- The landing shows the guest link for a guest and "Logged in as EMAIL" with **Log out** when logged in, the email ellipsized on one line with the full email in `title`, per the design system
- Every existing page and action works for a browser with no session, as before
- `login_code_requested`, `logged_in` and `logged_out` fire once each from the page the action lands on; no event or log line carries the email or the user id
- `CleanupLoginRecordsJob` deletes expired codes, `login_requests` older than 10 minutes, `login_failures` 24 hours past their last failure and sessions unused for a year
- Production boot without `MAIL_FROM` fails; `assets:precompile` under `SECRET_KEY_BASE_DUMMY` does not
- The build's report names the four Keychain items needed before deploying it, by name only

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: a model spec for the code and its limits (expiry, 5 tries, replacement, the guess-limit waits and their clearing, the 24-hour reset, 3 codes per 10 minutes), a request spec for the email step, the code step, the return address and logout, a mailer spec for the subject and body, a system spec logging in from the landing's account line and logging out.

## Out of scope

- The login link and the email's link line (the login link ticket)
- The known-browser cookie and the per-IP limits (the known browsers ticket)
- The join page's account line, Claim profile and Continue as NAME (the claim profile ticket)
- `/stats`, the Your stats link and `game_results` (the stats ticket)
- Google sign-in, a sign-up step, a resend button, codes for signed-in actions, ending sessions from another device, account deletion (129)

## Comments

Design: v16 (design-entry 128, 435da1e) covers this ticket's screens.
