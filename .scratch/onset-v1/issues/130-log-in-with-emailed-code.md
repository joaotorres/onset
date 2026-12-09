# 130: Log in with an emailed code

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Accounts
Model: fable
Security: yes
Effort:
Changelog: You can log in to Onset with a code sent to your email, from the main screen, and log out again.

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

Before deploying this build: four Keychain items must exist on the deploying Mac, `onset-mailtrap-smtp-host`, `onset-mailtrap-smtp-port`, `onset-mailtrap-smtp-username` and `onset-mailtrap-smtp-password` (the password is Onset's own Mailtrap token, admin on `mail.joaotorr.es` only). Without them the deploy stops before it builds. After the deploy, one login email to Gmail is checked for spf, dkim and dmarc passing with `d=mail.joaotorr.es`. Both are in `docs/deploy.md`, Mail.

Decided: the code step's sub-line ends at "It works for 10 minutes." and leaves out "You can also tap the link in the email.", because this ticket's email carries no link yet and the sentence would send the player looking for one. Instead of: the whole SPEC sentence now.

Deferred: On the login code step, add "You can also tap the link in the email." after "It works for 10 minutes.", as SPEC Accounts, Screens, Code step has it, once the login email carries the login link (ticket 132). Filed as 135.

Decided: the first wait starts after the 10th failed code in a row (1 minute, then 5, 30 and 60 minutes after the 11th, 12th and 13th), the standard (AUTH.md, Guess limit across codes) and SPEC Accounts, Codes and limits. Instead of: the acceptance criterion's wording, which can be read as the wait starting one failure later.

Decided: logging in and logging out leave the Rails session in place and drop only the email in progress, as Rails' generator does, because the login lives in its own signed cookie and a reset would change the CSRF token under a player screen open in another tab, whose every tap would then be refused (422). Instead of: resetting the Rails session at login and logout, as dishapp does.

Decided: the session cookie and its `sessions` row are renewed on GET requests only, because SPEC says each page a logged-in browser loads, and a tap in play then writes no session row. Instead of: renewing on every request.

Decided: Use a different email links to `/login?back=1`, and the email step reads the email and its return address from the Rails session, because an email in a URL would reach the logs and telemetry's page views. Instead of: `/login?email=...`.

Decided: the code field posts as `login_code`, added to the filtered log parameters, because `code` is not filtered today and filtering it would hide every room code in the logs. Instead of: a field named `code`.

Decided: the migration adds, beyond the SPEC §4 columns, a plain index on `login_codes.email_address`, and gives `login_requests` a `created_at` with no `updated_at`, because every code try looks the code up by email and SPEC §4 lists `created_at` alone for the requests. Instead of: no index, and both timestamps.

Decided: the hourly cleanup also deletes a `login_failures` row that holds no failure once it is a day old, written into SPEC §12, because every email typed gets a row and a login leaves a cleared one, which nothing else would ever delete. Instead of: only rows 24 hours past a failure.

Decided: in development with no `MAILTRAP_SMTP_HOST` exported no mail is sent and the login email, code included, is read from the development log. Instead of: failing every local login without the Sandbox settings.

Note: headless Chrome on this Mac opens no window under 500px wide, so the system specs that resize to 375px, the existing ones included, measure a 500px window. The new login layout spec computes its phone box from the window it got.

Deferred (minor): a logged-in browser renews its session on every GET, not only on each page it loads as SPEC Accounts, Login says: `resume_session` in `app/controllers/concerns/authentication.rb` checks `request.get?`, so the `/clock` fetches each page makes (and any other GET a page fetches behind the scenes) each write the `sessions` row and both cookies again. Renewal runs on page loads only, and a spec shows a background GET writes nothing. Filed as 136.

Decided: left out of 130 and filed as a follow-up by quick review 20261208-221001, because the session lasts as SPEC says and only the extra writes are wrong. Instead of: reopening 130.

Deferred (minor): spec the HEAD branch of session renewal. Commit a27a85d made `resume_session` in `app/controllers/concerns/authentication.rb` renew on `request.get? || request.head?` (for Brakeman's VerbConfusion check), but every renewal spec (`spec/requests/sessions_spec.rb` "a page a logged-in browser loads", `spec/requests/known_browsers_spec.rb` around line 55) sends `get` only, and none checks that a POST renews nothing. Add a HEAD example and a POST example there, and keep HEAD in the condition when 136 narrows renewal to page loads, so the Brakeman CHECK keeps passing. Filed as 146.
