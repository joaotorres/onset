# 137: Login link token kept out of the logs

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 132. the login link's token reaches the production logs in clear, though SPEC Accounts and AUTH.md keep only its digest: Rails' request log line ("Started GET /login/link/TOKEN" and the same for the Log in POST) prints the path, and `filter_parameters` covers only params. Anyone who reads the logs within the link's 10 minutes can log in as that email. Redact the token from every log line that carries the request path, for GET and POST alike, the way telemetry's `redact_paths` already does, and check the other logs that record paths on the server (kamal-proxy's request log) and that nothing else logs the token (the mailer's delivery log, error reports). A request spec proves the log output holds no token. Since the build could not run the `security-review` skill (no `origin/HEAD`), this follow-up's build runs it, or reviews by hand and says so.

## Comments
