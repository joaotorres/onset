import { Controller } from "@hotwired/stimulus"

// The remove control (SPEC, AI opponent > Removing a bot). The button's own
// form sends the DELETE; this sends bot_removed with the level on the tap and,
// when a keyboard user pressed it, remembers where the focus goes once the
// broadcast has taken the bot away: the control now in its place, else the
// previous bot's, else the Easy button. The redraw replaces this controller's
// element, so what it remembers lives in the module.
const PENDING_MS = 3000
let pending = null

export default class extends Controller {
  track({ params, currentTarget }) {
    window.jtTrack?.("bot_removed", { level: params.level })
    pending = null
    // A tap with no keyboard focus (a phone, a mouse) moves none.
    if (!currentTarget.matches(":focus-visible")) return

    const controls = [...currentTarget.closest("ul").querySelectorAll("[data-remove-bot-button]")]
    const at = controls.indexOf(currentTarget)
    const next = controls[at + 1] || controls[at - 1]
    pending = { removedId: currentTarget.id, targetId: next ? next.id : "add_bot_easy", until: Date.now() + PENDING_MS }
  }
}

// After each stream render: once the pressed control is gone and the focus fell
// to the page, move it. A removal the server ignored redraws nothing, so
// nothing is gone and the pending move lapses. A focus the user moved is theirs.
function moveFocus() {
  if (!pending) return
  if (Date.now() > pending.until) return (pending = null)
  if (document.getElementById(pending.removedId)) return
  if (document.activeElement && document.activeElement !== document.body) return (pending = null)

  const target = document.getElementById(pending.targetId)
  if (!target || target.disabled) return
  target.focus()
  pending = null
}

document.addEventListener("turbo:before-stream-render", (event) => {
  const render = event.detail.render
  event.detail.render = (stream) => {
    render(stream)
    moveFocus()
  }
})
