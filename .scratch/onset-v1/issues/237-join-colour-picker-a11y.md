# 237: Join page colour picker: focus indicator and error association

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Join page colour picker: add a visible focus indicator on the swatches and tie the colour error and the taken-colours hint to the fieldset with aria-describedby and aria-invalid, as accounts/edit does (.scratch/onset-v1/reviews/a11y-20261214.md §9)

From the accessibility audit a11y-20261214 (WCAG 2.4.7, 1.3.1, 3.3.1). The account page's colour picker (`app/views/accounts/edit.html.erb:17, :30`) already has both; the join page should match it.

## Comments
