import { Controller } from "@hotwired/stimulus"

// The Back to the main screen links: on the two game over screens (SPEC,
// Leaving after the game) and on the big screen while the room waits and plays
// (Leaving a shared screen). Plain links to the landing; this only sends
// main_screen_opened with the screen and the room's status on the tap, as a
// beacon since the page navigates away. The game over links name their status.
// The big screen's own link outlives the state it was drawn in, so its status
// is the one the band shows.
export default class extends Controller {
  track({ params }) {
    const status = params.status ?? document.getElementById("announcement").dataset.announceStatus
    window.jtTrack?.("main_screen_opened", { screen: params.screen, status }, { beacon: true })
  }
}
