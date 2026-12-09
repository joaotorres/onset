# 137: Login link token kept out of the logs

Status: deployed
Kind: behavioural
Blocked by:
Priority: high
Feature: Accounts
Model: fable
Security: yes
Effort:
Changelog: Behind the scenes: your login link's secret no longer appears in the server's logs.

## Request

Deferred from 132. the login link's token reaches the production logs in clear, though SPEC Accounts and AUTH.md keep only its digest: Rails' request log line ("Started GET /login/link/TOKEN" and the same for the Log in POST) prints the path, and `filter_parameters` covers only params. Anyone who reads the logs within the link's 10 minutes can log in as that email. Redact the token from every log line that carries the request path, for GET and POST alike, the way telemetry's `redact_paths` already does, and check the other logs that record paths on the server (kamal-proxy's request log) and that nothing else logs the token (the mailer's delivery log, error reports). A request spec proves the log output holds no token. Since the build could not run the `security-review` skill (no `origin/HEAD`), this follow-up's build runs it, or reviews by hand and says so.

## Spec references

- SPEC Shared: 17. Telemetry, Privacy (the login link's token: `redact_paths`, the server's logs, the kamal-proxy known gap)
- SPEC Shared: 13. Deployment, `config/deploy.yml` (`LOG_REQUESTS: false`)
- SPEC Accounts, Login and Codes and limits (the token kept only as a digest)
- Precedent: linkpass ticket 11 (`config/initializers/phone_link_path_filter.rb`, `LOG_REQUESTS: false` in its `config/deploy.yml`)

## Scope

Every place that could log the token was checked at triage:

- **Rails' request log.** `Rails::Rack::Logger` prints `request.filtered_path` in its "Started GET/POST" line, and `filtered_path` filters only the query string. Prepend a small module to `ActionDispatch::Request` (an initializer, loaded with `ActiveSupport.on_load(:action_dispatch_request)`, as linkpass does) so that `filtered_path` replaces the segment after `/login/link/` with `[FILTERED]`, keeping the rest of the path. That one hook covers every Rails line that prints a request path. It is on in every environment
- **Thruster.** It writes a "Request" line per request with the raw path and has no filter. Set `LOG_REQUESTS: false` under `env.clear` in `config/deploy.yml`, with a comment naming the reason, so Rails' log is the one request log
- **Already clean, checked only:** the params line (`:token` is in `filter_parameters`), the mailer at the production `info` level (only "Delivered mail <id>": the body with the link is logged only at `debug`, as the comment beside `log_level` in `config/environments/production.rb` warns), Sentry (`redact_paths` covers the request URL, transaction, spans, breadcrumbs and messages), Puma (no request log). The mail is sent with `deliver_now`, so no job arguments are logged
- **kamal-proxy:** a known gap the owner accepted (SPEC §17 Privacy). Nothing to build
- **Security review:** run the `security-review` skill on the diff, or review it by hand when the skill cannot run, and say which in the build's report

Touches: one initializer under `config/initializers/`, `config/deploy.yml`, `spec/requests/login_links_spec.rb` (or a new request spec beside it) and a spec under `spec/config/`. Must not touch the login link controller, the routes, the token format, the `LoginCode` model, the mailer or any view.

## Acceptance criteria

- A GET and a POST to a live login link each write a Rails "Started" line whose path reads `/login/link/[FILTERED]`, and the plain token appears nowhere in the Rails log output for that request
- A dead or unknown token's GET and POST are redacted the same way
- Only the login link path is redacted: `/login`, `/login/code`, `/games/:code` and the rest log their paths unchanged
- A query string on a login link path is still filtered as before, after the redacted path
- `config/deploy.yml`, loaded through ERB as Kamal loads it, sets `env.clear.LOG_REQUESTS` to `false`
- The login link's pages behave exactly as before: the existing login link specs stay green
- The build's report says whether the `security-review` skill ran or the diff was reviewed by hand

## Verification

`bin/test-all && bundle exec standardrb`

Tests first, in this order:

1. Request specs: capture what the Rails logger writes during a request (broadcast `Rails.logger` to a `StringIO` for the example, or an equivalent seam), then assert the "Started" line and the absence of the token for a live link's GET and POST, for a dead token, and that `/login/code` logs its path unchanged
2. A spec under `spec/config/` that loads `config/deploy.yml` through ERB and asserts `env.clear.LOG_REQUESTS` is `false`
3. Run them and see them fail, then implement

## Out of scope

- Moving the token out of the path (a `#` fragment): the owner kept the `/login/link/:token` shape and accepted the kamal-proxy gap
- kamal-proxy's settings, which belong to the shared proxy on the VPS
- Changing the token's length, lifetime, digest or minting, or the login link pages
- Redacting `return_to` or any other path or parameter: no other route carries a secret
- Routing-error messages for methods the link route does not answer (a PUT to the link path), which print the raw path but never carry a real link's token

## Comments

Decided: Rails' request lines show `/login/link/[FILTERED]` through a `filtered_path` override on the request, because one hook covers every Rails line that prints a path and linkpass already does it this way (ticket 11). Instead of: replacing the logger middleware, or hiding the whole path.

Decided: Thruster's request log is turned off with `LOG_REQUESTS: false`, because it prints raw paths and has no filter, as linkpass decided. Instead of: redacting the Rails line only.

Decided: the mailer, Sentry, the params line and Puma need no change, because each was checked at triage and none logs the token at the production log level. Instead of: adding filters to each.

Decided: kamal-proxy's request log keeps the token, recorded as a known gap in SPEC §17 Privacy, on the owner's answer to the triage question, because reading it needs root or docker access to the VPS, which already controls the app, and the token works once and for 10 minutes. Instead of: moving the token into a `#` fragment, which would break links already in inboxes and leave the AUTH.md link shape.

Decided: SPEC §17 Privacy and §13 name the log redaction and `LOG_REQUESTS`, because the triage answer adds a known gap the spec should hold. Instead of: no spec change.

Decided: Priority high, Model fable, Security yes, because the build touches a login token's handling. Instead of: normal priority and the default model.

Security review: the `security-review` skill could not run (no `origin/HEAD`), so the diff was reviewed by hand. The filter prepends to `ActionDispatch::Request#filtered_path` only, anchored at the path start, touches no controller, route or token code; Rails' "Started" lines for GET and POST, live and dead tokens, now read `/login/link/[FILTERED]`, and `LOG_REQUESTS: false` turns off Thruster's raw-path log. The kamal-proxy gap stays as accepted.

Deferred (minor): tighten the login link log redaction and its specs. `LoginLinkPathFilter::TOKEN_PATH` (`config/initializers/login_link_path_filter.rb`) matches only `/login/link/TOKEN` with single slashes, while routing squeezes repeated slashes, so `//login/link/TOKEN` or `/login/link//TOKEN` still reach the link and print the token in the "Started" line: allow repeated slashes in each gap and add a spec. In `spec/requests/login_link_logging_spec.rb`, the "other paths unchanged" example checks `/games/:code` too, as criterion 3 names it, and the query string example asserts `other=1` is still there after the redacted path. The log capture (`Rails.logger.broadcast_to` a `StringIO` logger, then `stop_broadcasting_to`) is written in both `spec/requests/login_link_logging_spec.rb` (`capture`) and `spec/requests/login_codes_spec.rb` (inline, around line 186): one helper in `spec/support/` that both use. Filed as 141.
