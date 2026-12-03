import { Controller } from "@hotwired/stimulus"

// The Back to the main screen link on the two game over screens (SPEC, Leaving
// after the game). A plain link to the landing; this only sends
// main_screen_opened with the screen on the tap, as a beacon since the page
// navigates away.
export default class extends Controller {
  track({ params }) {
    window.jtTrack?.("main_screen_opened", { screen: params.screen }, { beacon: true })
  }
}
