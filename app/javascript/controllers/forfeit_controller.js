import { Controller } from "@hotwired/stimulus"

// Forfeit (SPEC, Forfeit): the control opens the confirm sheet with Keep playing focused, Escape and Keep playing
// close it and hand focus back to the control, and the Forfeit tap fires game_forfeited as the request goes out.
export default class extends Controller {
  static targets = ["sheet", "keep", "button"]
  static values = { props: Object }

  open() {
    this.sheetTarget.showModal()
    this.keepTarget.focus()
  }

  close() {
    this.sheetTarget.close()
  }

  // The sheet's close event, from Escape too.
  closed() {
    if (this.hasButtonTarget && this.buttonTarget.isConnected) this.buttonTarget.focus()
  }

  confirm() {
    window.jtTrack?.("game_forfeited", this.propsValue)
  }

  // A refused or failed request leaves the player in the game: the sheet closes. A good one is redrawn by the broadcast.
  submitted(event) {
    if (!event.detail.success) this.close()
  }
}
