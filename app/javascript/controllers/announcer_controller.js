import { Controller } from "@hotwired/stimulus"

// The game screen's live region (SPEC Shared: 8. Views & UX, Announcements; §7 Hooks). It sits outside every
// broadcast target; after each redraw of its hook root it takes the state's sentence from [data-announce]
// and writes it only when it differs from the last one taken, the empty sentence of a state with none
// included. The sentence the page opens on is recorded, not written: the reader reads the page itself.
// Other controllers write to it with an `announcer:say` event ({detail: {text}}).
export default class extends Controller {
  static values = { root: String }

  connect() {
    this.last = this.sentence()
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
    if (sentence === this.last) return

    this.last = sentence
    this.element.textContent = sentence
  }

  sentence() {
    return document.getElementById(this.rootValue)?.querySelector("[data-announce]")?.dataset.announce ?? ""
  }
}
