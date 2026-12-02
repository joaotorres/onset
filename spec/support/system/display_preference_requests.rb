# Shared by spec/system/settings_menu/display_preferences_*_spec.rb (SPEC §8
# Settings menu, "The year"): wraps window.fetch so each POST
# /display_preferences is recorded, and held or failed on demand.
RSpec.shared_context "display preference requests" do
  # mode: "pass" sends it through, "hold" waits for release_prefs!, "network"
  # rejects it, "422" and "429" answer that status without reaching the server.
  def watch_prefs!(mode = "pass")
    page.execute_script(<<~JS, mode)
      window.__prefs = {mode: arguments[0], bodies: [], inFlight: 0, maxInFlight: 0, done: 0, held: []}
      const original = window.fetch
      window.fetch = (url, options) => {
        if (!String(url).endsWith("/display_preferences")) return original(url, options)
        const p = window.__prefs
        p.bodies.push(JSON.parse(options.body))
        p.inFlight++
        p.maxInFlight = Math.max(p.maxInFlight, p.inFlight)
        const finish = (result) => { p.inFlight--; p.done++; return result }
        const run = () => {
          if (p.mode === "network") return Promise.reject(new TypeError("offline"))
          if (p.mode === "422" || p.mode === "429") return Promise.resolve(new Response(null, {status: Number(p.mode)}))
          return original(url, options)
        }
        const go = () => run().then((r) => finish(r), (e) => { finish(); throw e })
        if (p.mode !== "hold") return go()
        return new Promise((resolve) => p.held.push(resolve)).then(go)
      }
    JS
  end

  def release_prefs!
    page.execute_script("window.__prefs.mode = 'pass'; window.__prefs.held.splice(0).forEach(r => r())")
  end

  def pref_bodies = page.evaluate_script("window.__prefs.bodies")

  def prefs_in_flight_max = page.evaluate_script("window.__prefs.maxInFlight")

  def wait_for_prefs_done(count)
    deadline = Time.current + Capybara.default_max_wait_time
    sleep 0.05 until page.evaluate_script("window.__prefs.done") >= count || Time.current > deadline
    expect(page.evaluate_script("window.__prefs.done")).to eq(count)
  end
end
