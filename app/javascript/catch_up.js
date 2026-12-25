import { Turbo } from "@hotwired/turbo-rails"

// SPEC.md §7, A screen that missed a broadcast catches up.
// Each time every stream on the page is confirmed, the page asks its own address for the room's state once. The
// server subscribed before it confirmed, so between that answer and the broadcasts nothing is missed.
const STREAMS = "turbo-cable-stream-source"
const GIVE_UP_AFTER = 5000
const ASK_AGAIN_AFTER = 1000

// Turbo sets the `connected` attribute at each confirmation and takes it away when the connection drops. Only the
// change counts: a page restored from Turbo's cache carries the attribute before its streams are up.
const confirmed = new WeakSet()
let run = null

new MutationObserver((changes) => {
  let news = false
  for (const { target } of changes) {
    if (!target.matches(STREAMS)) continue

    if (!target.hasAttribute("connected")) {
      confirmed.delete(target)
      stop()
    } else if (!confirmed.has(target)) {
      confirmed.add(target)
      news = true
    }
  }
  if (news && [...document.querySelectorAll(STREAMS)].every((stream) => confirmed.has(stream))) start()
}).observe(document, { subtree: true, attributeFilter: ["connected"] })

function start() {
  stop()
  run = {}
  ask(run)
}

function stop() {
  clearTimeout(run?.again)
  run?.request.abort()
  run = null
}

async function ask(asking) {
  const request = asking.request = new AbortController()
  const late = setTimeout(() => request.abort(), GIVE_UP_AFTER)
  const regions = new Set(document.querySelectorAll("[data-version]"))
  const answer = await fetchState(request.signal).catch(() => null)
  clearTimeout(late)
  if (run !== asking) return

  if (answer === null) {
    asking.again = setTimeout(() => ask(asking), ASK_AGAIN_AFTER)
  } else {
    show(answer, regions)
  }
}

// The streams, none when the room or the player is gone; throws for an answer to ask again.
async function fetchState(signal) {
  const response = await fetch(location.href, { cache: "no-store", headers: { Accept: "text/vnd.turbo-stream.html" }, signal })
  if (response.status === 404) return ""
  if (!response.ok || !response.headers.get("Content-Type")?.startsWith("text/vnd.turbo-stream.html")) throw new Error("no state")

  return response.text()
}

// Rendered by Turbo as a broadcast is, each stream marked so that the check below knows it.
let shownWhenAsked = new Set()

function show(answer, regions) {
  shownWhenAsked = regions
  const template = document.createElement("template")
  template.innerHTML = answer
  template.content.querySelectorAll("turbo-stream").forEach((stream) => stream.toggleAttribute("data-catch-up", true))
  Turbo.renderStreamMessage(template.innerHTML)
}

// Compared at render time, as stream_versions.js does.
document.addEventListener("turbo:before-stream-render", (event) => {
  const stream = event.target
  if (!stream.hasAttribute("data-catch-up")) return

  const render = event.detail.render
  event.detail.render = (element) => {
    const region = document.getElementById(stream.target)
    const incoming = stream.templateContent.firstElementChild
    if (region && changed(region, incoming)) return render(element)
  }
})

// Another player's answer (the browser joined the room again in another tab) changes nothing: the page's streams are
// still the first player's. Versions equal, only a timed part that ended counts, and only on the region the request
// left on the page: one that a broadcast has drawn since is the newer.
function changed(region, incoming) {
  if (incoming.dataset.player !== region.dataset.player) return false

  const newer = Number(incoming.dataset.version) - Number(region.dataset.version)
  return newer > 0 || (newer === 0 && incoming.dataset.timed !== region.dataset.timed && shownWhenAsked.has(region))
}
