import { Controller } from "@hotwired/stimulus"

// The host's Game options sheet (SPEC, Options while waiting). The button sits in #controller_status and every room
// update brings a new one, with the options the room has; the sheet sits outside it and is never replaced, so an
// update only changes what its choices say. The button gone for good means play started, and the sheet goes too.
export default class extends Controller {
  static targets = ["button", "sheet", "mode", "switch", "winByTwo"]

  buttonTargetConnected(button) {
    if (!this.hasSheetTarget) return

    button.setAttribute("aria-expanded", String(this.sheetTarget.open))
    this.show(JSON.parse(button.dataset.options))
  }

  buttonTargetDisconnected() {
    if (this.hasButtonTarget || !this.hasSheetTarget) return

    this.sheetTarget.close()
    this.sheetTarget.remove()
  }

  open() {
    this.sheetTarget.showModal()
    this.buttonTarget.setAttribute("aria-expanded", "true")
    this.modeTargets.find((mode) => mode.ariaPressed === "true").focus()
  }

  close() {
    if (this.hasSheetTarget) this.sheetTarget.close()
  }

  // The sheet's close event, from Escape too. The browser gives the focus back to the element that had it when the
  // sheet opened, which a room update may have replaced since.
  closed() {
    if (!this.hasButtonTarget) return

    this.buttonTarget.setAttribute("aria-expanded", "false")
    this.buttonTarget.focus()
  }

  picked({ submitter }) {
    const to = submitter.name === "mode" ? submitter.value : { 1: "on", 0: "off" }[submitter.value]
    window.jtTrack?.("game_option_changed", { option: submitter.name, to })
  }

  // The answer comes before the room update, or the other way round: the pick shows from the first of the two. One
  // refused or failed changes nothing here, so the option is back as the room has it. The value is the one sent: by
  // now a room update may have given the button its next one.
  answered({ detail: { success, formSubmission } }) {
    if (!success) return

    const { name } = formSubmission.submitter
    const value = formSubmission.formData.get(name)
    this.show({ [name]: name === "mode" ? value : value === "1" })
  }

  // An answer never holds a page for the pick's turbo-frame: an error page must not replace the option.
  keepFrame(event) {
    event.preventDefault()
  }

  show(options) {
    if (options.mode) {
      this.modeTargets.forEach((mode) => mode.setAttribute("aria-pressed", String(mode.value === options.mode)))
      this.winByTwoTarget.hidden = options.mode !== "quick"
      if (options.mode !== "quick") options = { ...options, win_by_two: false }
    }
    this.switchTargets.filter((box) => box.name in options).forEach((box) => {
      box.setAttribute("aria-checked", String(options[box.name]))
      box.value = options[box.name] ? "0" : "1"
    })
  }
}
