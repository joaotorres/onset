// SPEC.md §8 Views & UX, Tap feedback (Pending); DESIGN v25, Components > Pending look.
// Every Turbo form submission marks its submitter (the form's submit button when
// there is none) data-pending once its request has been out 100 ms, and the
// stylesheet dresses that mark. The mark goes when the request answers, whatever
// the answer: a 204, a 403/404/422/429, a network failure. When the answer is a
// page Turbo is about to render (a redirect, or a GET form's page), the mark stays
// until that page replaces the control, so it never flashes back to rest. A redraw
// that replaces the control ends the look by itself, the new element unmarked.
const DELAY = 100
const timers = new Map()

document.addEventListener("turbo:submit-start", (event) => {
  const { formSubmission } = event.detail
  const control = formSubmission.submitter || event.target.querySelector("button[type=submit], button:not([type]), input[type=submit]")
  if (!control) return

  const timer = setTimeout(() => {
    if (control.isConnected) control.setAttribute("data-pending", "")
  }, DELAY)
  timers.set(formSubmission, { timer, control })
})

document.addEventListener("turbo:submit-end", (event) => {
  const { formSubmission, success, fetchResponse } = event.detail
  const entry = timers.get(formSubmission)
  if (!entry) return

  timers.delete(formSubmission)
  if (success && fetchResponse?.isHTML) return // a visit follows: the next page ends it

  clearTimeout(entry.timer)
  entry.control.removeAttribute("data-pending")
})

// A page restored from Turbo's cache was snapshotted with the mark on.
document.addEventListener("turbo:before-render", (event) => {
  event.detail.newBody.querySelectorAll("[data-pending]").forEach((element) => element.removeAttribute("data-pending"))
})
