// Golden Hour for Mac: what the page needs from the Mac, run in the Golden Hour page before its own scripts.
//  - Location: a web view on the Mac has no location of its own, so getCurrentPosition asks the app (Core Location).
//  - The title bar takes the colour at the top of the page, darker while a sheet covers it.
//  - The menus: window.__goldenHourMac(action) does what the page's own button for that action does.
//  - Reminders: the page offers Remind me only to an app that says it can.
// "Add to calendar" needs nothing here: the page already sends window.webkit.messageHandlers.goldenHour the plan.
(function () {
  'use strict';
  if (location.host !== 'bradleycowdrey.github.io' || window.__goldenHourMac) return;
  var app = window.webkit.messageHandlers;

  window.goldenHourApp = { reminders: true };   // the page then offers Remind me on a plan (web/app.js)

  Object.defineProperty(navigator, 'geolocation', { configurable: true, value: {
    getCurrentPosition: function (found, failed, options) {
      var done = false, wait = options && options.timeout;
      var fail = function (code) { if (!done) { done = true; if (failed) failed({ code: code, message: '', PERMISSION_DENIED: 1, POSITION_UNAVAILABLE: 2, TIMEOUT: 3 }); } };
      app.goldenHourLocation.postMessage('find').then(function (r) {
        if (r.code) return fail(r.code);
        if (!done) { done = true; found({ coords: { latitude: r.latitude, longitude: r.longitude, accuracy: r.accuracy }, timestamp: Date.now() }); }
      }, function () { fail(2); });
      // The first time, macOS asks for permission, and answering can take longer than the page waits.
      if (wait) setTimeout(function () { fail(3); }, Math.max(wait, 60000));
    },
    watchPosition: function () { return 0; },
    clearWatch: function () {}
  } });

  var sheet = function () { var b = document.getElementById('sheetback'); return b && !b.hidden ? b : null; };
  window.__goldenHourMac = function (action) {
    var open = sheet();
    if (open && open.classList.contains('welcoming')) return false;   // nothing works until Continue
    if (action === 'back') { history.back(); return true; }
    var press = function () {
      var b = document.createElement('button');
      b.dataset.act = action; b.hidden = true;
      document.body.appendChild(b); b.click(); b.remove();
    };
    if (open) { window.addEventListener('popstate', function () { setTimeout(press, 0); }, { once: true }); history.back(); } else press();
    return true;
  };

  var last = '';
  var bar = function () {
    var hex = getComputedStyle(document.documentElement).getPropertyValue('--sky-top').trim();
    if (!/^#[0-9a-f]{6}$/i.test(hex)) hex = '#1a1816';
    if (sheet()) hex = '#' + [1, 3, 5].map(function (i) { return ('0' + Math.round(parseInt(hex.substr(i, 2), 16) * 0.45).toString(16)).slice(-2); }).join('');
    if (hex !== last) { last = hex; app.goldenHour.postMessage({ type: 'bar', top: hex }); }
  };
  document.addEventListener('DOMContentLoaded', function () {
    bar();
    var seen = new MutationObserver(bar), back = document.getElementById('sheetback');
    seen.observe(document.documentElement, { attributes: true, attributeFilter: ['style'] });
    if (back) seen.observe(back, { attributes: true, attributeFilter: ['hidden'] });
  });
})();
