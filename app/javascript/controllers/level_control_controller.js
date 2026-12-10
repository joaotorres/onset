import { Controller } from "@hotwired/stimulus"

// The level control (SPEC, AI opponent > Changing a bot's level). The button's
// own form sends the PATCH with the level the tap moves to; this only sends
// bot_level_changed with the levels before and after. The control never
// changes while the request is on its way: the broadcast shows the new level,
// and the control's stable id keeps the keyboard focus through the redraw.
export default class extends Controller {
  track({ params }) {
    window.jtTrack?.("bot_level_changed", { from: params.from, to: params.to })
  }
}
