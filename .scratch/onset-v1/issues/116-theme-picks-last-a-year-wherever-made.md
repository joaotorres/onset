# 116: A theme or Color-blind pick lasts a year wherever it was made

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

A theme or Color-blind pick lasts a year wherever it was made: after a pick the settings menu sends one small background request and the server sends the cookie back with a fresh year; SPEC §8 Settings menu's "no request to the server" becomes "does not wait for the server" (pending decision from review 20261202-190208, option 4)

The owner picked option 4 of the review's pending decision. Safari keeps a cookie the page writes for 7 days only, and ticket 78's renewal happens only on a page load, so a pick made on an open player screen or big screen lapses unless some Onset page loads within a week. The pick must still show at once and still work with no connection; only the year waits on the request.

## Comments
