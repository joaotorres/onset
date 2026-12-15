import { Controller } from "@hotwired/stimulus"

// The game screen's live region (SPEC Shared: 8. Views & UX, Announcements; §7 Hooks). It sits outside every
// broadcast target; after each redraw of its hook root it takes the state's sentence from [data-announce]
// and writes it only when it differs from the last one taken, the empty sentence of a state with none
// included. A redraw whose [data-announce-status] is "playing" after "waiting" or "ended" writes
// "The game has started" first, then its own sentence when it has one (ticket 238). The sentence and status
// the page opens on are recorded, not written: the reader reads the page itself.
// Other controllers write to it with an `announcer:say` event ({detail: {text}}).
export default class extends Controller {
  static values = { root: String }

  connect() {
    this.last = this.sentence()
    this.lastStatus = this.status()
    this.onStream = (event) => this.wrap(event)
    document.addEventListener("turbo:before-stream-render", this.onStream)
  }

  disconnect() {
    document.removeEventListener("turbo:before-stream-render", this.onStream)
  }

  say({ detail: { text } }) {
    this.element.textContent = text
  }

  wrap(event) {
    if (event.target.target !== this.rootValue) return

    const render = event.detail.render
    event.detail.render = async (element) => {
      await render(element)
      this.take()
    }
  }

  take() {
    const sentence = this.sentence()
    const status = this.status()
    const started = status === "playing" && (this.lastStatus === "waiting" || this.lastStatus === "ended")
    this.lastStatus = status

    if (started) {
      this.last = sentence
      this.element.textContent = sentence ? `The game has started ${sentence}` : "The game has started"
      return
    }

    if (sentence === this.last) return

    this.last = sentence
    this.element.textContent = sentence
  }

  sentence() {
    return this.root()?.querySelector("[data-announce]")?.dataset.announce ?? ""
  }

  status() {
    return this.root()?.dataset.announceStatus ?? ""
  }

  root() {
    return document.getElementById(this.rootValue)
  }
}
