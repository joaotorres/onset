// The TV screen's room (SPEC, TV screen > How it updates), on /tv/:code only: ES5, for browsers as old as Chromium 69.
// Asks for the room every second and replaces it only when it changed.
(function () {
  "use strict";

  var POLL_EVERY = 1000;
  var GIVE_UP_AFTER = 5000;
  var LOST_AFTER = 3;
  var CLOCK_SAMPLES = 3;

  var room = document.getElementById("tv_room");
  var lost = document.getElementById("tv_lost");

  // Calls done(status, body) once, whatever happens: status 0 is no connection or no answer in time.
  function get(path, done) {
    var request = new XMLHttpRequest();
    request.open("GET", path);
    request.timeout = GIVE_UP_AFTER;
    request.onloadend = function () { done(request.status, request.responseText); };
    request.send();
  }

  // The room as the page loaded it, in the browser's own spelling, until a first answer comes.
  var loaded = room.innerHTML;
  var received = null;

  function changed(body) {
    if (received !== null) return body !== received;

    var parsed = document.createElement("div");
    parsed.innerHTML = body;
    return parsed.innerHTML !== loaded;
  }

  function show(body) {
    var swap = changed(body);
    received = body;
    if (!swap) return;

    room.innerHTML = body;
    startFades();
  }

  // Runs each [data-fade-from]'s fade from that server moment, so a swap never starts one again and a late screen
  // finds it over. Waits for the clock, as a TV's own can be hours off; a moment still to come counts as now.
  function startFades() {
    if (!clockReady) return;

    [].forEach.call(room.querySelectorAll("[data-fade-from]"), function (element) {
      var gone = Math.max(0, window.tvNow() - element.getAttribute("data-fade-from"));
      element.style.animation = "tv-fade " + element.getAttribute("data-fade-for") + "ms ease-out " + -gone + "ms both";
    });
  }

  var failures = 0;

  function poll() {
    get(room.getAttribute("data-state"), function (status, body) {
      // The room is gone: its page goes to /tv, which says so.
      if (status === 404) return window.location.reload();

      setTimeout(poll, POLL_EVERY);
      failures = status === 200 ? 0 : failures + 1;
      lost.hidden = failures < LOST_AFTER;
      if (status === 200) show(body);
    });
  }

  // The server's clock, as app/javascript/server_clock.js works it out: the offset of the sample with the shortest
  // round trip. 0 until every sample is in, and for good when one fails.
  var offset = 0;
  var clockReady = false;

  window.tvNow = function () { return Date.now() + offset; };

  function useClock(found) {
    offset = found;
    clockReady = true;
    startFades();
  }

  function syncClock(left, best) {
    if (left === 0) return useClock(best.offset);

    var sent = Date.now();
    get("/clock", function (status, body) {
      if (status !== 200) return useClock(0);

      var arrived = Date.now();
      var sample = { roundTrip: arrived - sent, offset: JSON.parse(body).now - (sent + arrived) / 2 };
      syncClock(left - 1, best && best.roundTrip <= sample.roundTrip ? best : sample);
    });
  }

  setTimeout(poll, POLL_EVERY);
  syncClock(CLOCK_SAMPLES, null);
})();
