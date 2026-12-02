# 103: Big screen join link fits its tile whatever the device's font

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

On the big screen's waiting room at 1280x1024, the join link under the QR is wider than its 288px tile when the system font is wider than macOS's (Linux CI measured 305px with its fallback sans; Windows and Linux big screens would overflow the same way): SPEC §8 Fit says the link stays on one line no wider than its tile, whatever the device's font. CI has failed spec/system/big_screen_fit/waiting_tall_spec.rb "fits at 1280x1024" on this since 2026-11-16.

The link (`#join_here_link`, `app/views/games/_board.html.erb`) is set in the default sans stack (ui-sans-serif, system-ui), text-2xl at that height. On this Mac it renders in SF and fits, so the spec passes locally; CI's Linux Chrome renders it in its fallback sans, 6% wider. Pinning Chrome would not fix it: the width comes from the OS's font, not the browser. The spec stays as it is: it measures the criterion.

## Comments
