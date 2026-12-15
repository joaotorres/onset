import { Controller } from "@hotwired/stimulus"

// The card tapped on the board, waiting for this player's claim view
// (card-selection) to select it. Lives in memory: Turbo Streams never reload.
let pendingCardId = null

export function takePendingCardTap() {
  const id = pendingCardId
  pendingCardId = null
  return id
}

// Idle and No Set countdown board: each card is a submit button of the SET! claim form (§8).
export default class extends Controller {
  connect() {
    // A tap that lost the race, or a stale one, must not reach a later claim.
    pendingCardId = null
    this.tapped = false
  }

  tap(event) {
    if (this.tapped) {
      event.preventDefault() // only the first tap counts until the screen changes
      return
    }
    this.tapped = true
    pendingCardId = parseInt(event.currentTarget.dataset.cardId)
  }

  // A failed claim request (no connection, 429) brings no redraw: give the board
  // back, as SET! is given back. A success keeps the latch until its broadcast redraws.
  ended(event) {
    if (event.detail.success) return
    this.tapped = false
    pendingCardId = null
  }
}
