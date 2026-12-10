import { Controller } from "@hotwired/stimulus"

// The name and colors page's swatches (SPEC, Accounts, Name and colors): a tap makes a swatch the next
// preference, marked 1 to 3; a tap on a marked one takes it out and the later ones move up; with 3 marked an
// unmarked tap does nothing. The checkboxes send nothing: the hidden preferred_colors[] fields, rebuilt here
// in tap order, are what is sent. The server renders them, the marks and the names for the stored order.
export default class extends Controller {
  static targets = ["swatch", "fields"]

  connect() {
    this.order = Array.from(this.fieldsTarget.querySelectorAll("input")).map((input) => input.value)
  }

  tap(event) {
    const box = event.target
    const hex = box.dataset.hex
    if (box.checked) {
      if (this.order.length >= 3) {
        event.preventDefault()
        return
      }
      this.order.push(hex)
    } else {
      this.order = this.order.filter((color) => color !== hex)
    }
    this.render()
  }

  render() {
    const full = this.order.length >= 3
    this.swatchTargets.forEach((box) => {
      const place = this.order.indexOf(box.dataset.hex)
      const marked = place >= 0
      box.checked = marked
      box.setAttribute("aria-label", marked ? `Color ${box.dataset.number}, preference ${place + 1}` : `Color ${box.dataset.number}`)
      if (full && !marked) box.setAttribute("aria-disabled", "true")
      else box.removeAttribute("aria-disabled")
      const badge = box.parentElement.querySelector("[data-badge]")
      if (badge) badge.textContent = marked ? String(place + 1) : ""
    })
    this.fieldsTarget.replaceChildren(
      ...this.order.map((hex) => {
        const input = document.createElement("input")
        input.type = "hidden"
        input.name = "preferred_colors[]"
        input.value = hex
        return input
      })
    )
  }
}
