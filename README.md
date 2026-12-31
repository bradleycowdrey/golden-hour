<p align="center"><img src="web/icon.png" width="128" alt="Golden Hour icon"></p>

<h1 align="center">Golden Hour</h1>
<p align="center"><b>Which evenings are worth it, and a plan for the ones that are.</b><br>
A free, open-source sunset forecast and evening planner for the web. No ads, no account, no tracking.<br>
Made by <a href="https://bradcowdrey.com">Bradley Cowdrey · bradcowdrey.com</a></p>

---

Golden Hour rates every coming sunset from 0.0 to 5.0 stars for the places you care about, says which
evenings to go and which to skip, and on the good ones plans the outing: where you'll watch from, when to
leave, what to bring, and when to head home. It is in the same family as
[Two Degrees](https://github.com/bradleycowdrey/two-degrees) and
[Bearings](https://github.com/bradleycowdrey/bearings), and shows imperial and metric side by side.

This is **Release 1** of the plan in [docs/SPEC.md](docs/SPEC.md). Version 0.14.1.

New in 0.14.1: while a city's forecast loads, slowly breathing ghosts of the page stand in its place, and nothing jumps when it arrives; the cities either side load as you swipe; sunset times are whole when a forecast can't be fetched.

New in 0.14.0: Remind me, on a plan in the iPhone app: a notification half an hour before you leave, and another when it's time to head back.

New in 0.13.3: the ™ beside the Golden Hour name wherever the app shows it (the header, the welcome, a shared plan, the share picture and Settings).

New in 0.13.2: the family header (the Golden Hour icon and name) and footer; "Tonight's sunset" above the score so a first look makes sense; the evening step by step under the week (leave, be there, sunset, afterglow, head back); a plan screen that opens with "My sunset plan", the leave time large, three action tiles and a timeline of icons, with the date marked Edit and the time to get there editable on the Leave step; and How was it? with five short, kind words and no Not now.

New in 0.13.1: a cleaner Places list (each place on two lines: its name, then when to go and the sunset) and kinder words on every place.

New in 0.13.0: Today always says when to go. When tonight is a washout the top names the next good evening ("Go Tuesday", "Wednesday looks promising"), the words are positive throughout, and every screen is simpler: no section labels, the week as pictures, one timeline on a plan, and one card style everywhere.

New in 0.12.0: a new top for Today. The score is the sun's path from one horizon to the other, with the sun where
the evening scores, and on opening the sky unfolds from the top, the sun climbs its arc as the score counts up,
and the week slides in from the side (not when motion is reduced). The week sits right under the answer, laid
across the screen as one column per evening, each a pillar of that evening's sky as tall as its score; tap one for
its sheet, and the sheet steps sideways from evening to evening. In the last three hours before a Go or Maybe
sunset, a countdown sits under the times. On the iPhone the app opens upright, then turns with the phone: on its
side, the answer stays on the left and the rest scrolls beside it. Fewer words everywhere: places say how hard
they are to reach only when it isn't easy, the sample forecast is one line, and a day's sheet carries its place
under the date.

## What it does

- **One answer, always when to go.** The top of the page says "Go tonight" or "Tonight looks promising",
  why, and one time: sunset, and when to be there. When tonight is a washout it names the next good evening
  instead ("Go Tuesday", "Wednesday looks promising"); quiet evenings are said kindly, never "Not tonight".
  The score and every input are one tap down, under Why.
- **One place, one tap.** Under the answer is the place to watch from (your own nearest spot, or the top
  easy-to-reach one) and "Plan this evening". The plan is kept from the first tap and shared in one more.
- **Getting home.** Every plan's timeline ends with when to head back so the walk is done before dark,
  with "Text a friend" and "I'm home" beside it.
- **Three places to be**: Today (a page for each location, swiped between), Plans and Places. A day, a
  place and Settings open as sheets over the page, and Back always goes one step back.
- **Places you can check**: landmarks, adventurous places, dining with a view and your own spots, from
  OpenStreetMap. Each says whether the map lists parking within a short walk, links to Google
  Maps for photos, and can be filtered by Parking and Short walk.
- **A chosen date and venue**: any date up to a year ahead has exact times (colour is forecast five days
  out); find a venue by name or address; golden hour and blue hour; an arrive-by, travel time and home-by
  you can set; a note; and "has it changed?" on every saved plan.
- **Sharing**: a picture card for tonight, for the week and for a plan, with a link; "Send update" says
  what changed. Add to calendar carries a reminder 30 minutes before you leave.
- **When something fails it says so**: the last forecast stays, marked with how old it is; places say
  "Looking for places…", then either arrive or offer Try again. Settings, Status lists what the app last
  asked for and what came back.
- **The sky behind each place is its sunset**, imperial and metric side by side, works offline once opened.

The fix plan this build follows, with a "done when" test for each change, is [docs/FIX-PLAN.md](docs/FIX-PLAN.md).
Before a release, walk [docs/PHONE-CHECKLIST.md](docs/PHONE-CHECKLIST.md) on a real phone.

## Privacy

Golden Hour has no accounts and collects nothing. To get forecasts and places, your device sends
coordinates to Open-Meteo and the map tile host. Fonts and the map library are served from this site.
A venue search sends what you type to Photon (photon.komoot.io). Places, plans and your sunset log stay in your browser.
"Photos and reviews on Google Maps" opens Google with the place's name, only when you tap it. "Send it to
GitHub", after you rate an evening, opens a pre-filled public report for you to review before posting.

**What a shared link says about where.** Sharing tonight or the week sends a link to that place: its name,
its time zone, and its position to two decimals of a degree, about a kilometre, even when the place was added
with "Use my location" and the app itself knows it to the metre. Two decimals is also what the forecast and
the places are asked for, so whoever opens the link asks for the same forecast and the same places; their
distances are measured from the rounded point. A plan's link, its calendar entry and "Text a friend where
I'll be" carry the venue exactly, because people have to find it, and never where you set out from, when you
leave or how long the trip takes. A place to watch from that you share is sent exactly, for the same reason.
Opening a link to a place you already have opens yours, unchanged: it is never added twice or renamed.

## Run it

```sh
git clone https://github.com/bradleycowdrey/golden-hour.git
cd golden-hour
scripts/build-web.sh                 # web/ → docs/, with the version stamped in
npx serve docs                       # then open the address it prints
```

`web/` holds the source: `index.html`, `app.css`, `core.js` (the rules: pure functions, no network or
page) and `app.js` (fetching, storage and the interface). `docs/` is what GitHub Pages serves; never edit
it by hand. Bump `VERSION` and rebuild to release.

## iPhone (TestFlight)

`ios/` holds a first iPhone app: the web app in a full-screen web view, loading the published site, which
keeps it working offline once opened. It opens in portrait and, once the first page has loaded and its opening
has played, turns to landscape with the phone (never upside down). Links that leave the site open in their own apps. Remind me on a plan
schedules notifications on the phone. It has no widget or calendar feed yet; those need native code.

`.github/workflows/ios-testflight.yml` compiles it on every change and uploads it to TestFlight from `main`.
The upload needs three repository secrets (`ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`) and
an app in App Store Connect with the bundle ID `com.bradcowdrey.goldenhour`.

## Mac

`mac/` holds the Mac app, made the same way: the web app in a window of its own, loading the published site (macOS 14 or
later, Apple silicon and Intel). It adds what a Mac app should have: menus with shortcuts (Today ⌘1, Plans ⌘2, Places ⌘3,
Settings ⌘,), "Use my location" through the Mac's own Location Services, Add to calendar through the Calendar app, Remind me
on a plan as notifications the Mac keeps itself, and a title bar in the evening's colours. Links that leave the site open in their own apps. It runs in the App Store's
sandbox, with access to the network and, if you allow it, your location. It has no widget yet.

`.github/workflows/mac-appstore.yml` builds it, runs its unit tests and walks the real app on every change to `mac/`, and
on `main` uploads it to App Store Connect as the macOS version of the iPhone app's record (bundle ID
`com.bradcowdrey.goldenhour`), with the same three secrets. It never submits a version for review.
`node scripts/make-mac-icon.mjs` draws its icon from `web/icon.svg`.

## App Store

`appstore/metadata.json` is the App Store listing: text, keywords, review notes, category, age rating and which
screenshots to use. Actions, **App Store listing** fills in App Store Connect from it with the newest build, and
submits it for review only when `submit` is ticked. **App Store status** says where everything stands. The one part
Apple has no API for is App Privacy; its answers are in [appstore/README.md](appstore/README.md).

## App Store screenshots

`docs/app-store/iphone-1-tonight.png` to `iphone-6-tomorrow.png` are the iPhone 6.9" App Store screenshots (1320 × 2868),
on the Cowdrey family's standard ([cowdrey-one `design/app-store/README.md`](https://github.com/bradleycowdrey/cowdrey-one/blob/main/design/app-store/README.md)):
real captures of the app on the tests' stand-in Denver evening, framed by `design/app-store/store-frame.mjs`. Make them
again with `scripts/build-web.sh && node tests/app-store-screens.mjs`; the Tests workflow does the same on every run
and keeps them as its `app-store-screenshots` artifact. The App Store listing workflow uploads them. The app is for iPhone only, so there is no iPad set.

The Mac's are `mac-1-tonight.png` to `mac-4-tomorrow.png` (2880 × 1800), on the same template:
`scripts/build-web.sh && node tests/app-store-mac.mjs`.

## Android

**Download**: [GoldenHour.apk](https://github.com/bradleycowdrey/golden-hour/releases/latest/download/GoldenHour.apk)
(Android 8 or later). Open the file on your phone to install it, and allow your browser to install apps if asked.
A copy from Google Play is signed by Google with a different key, so to switch between the two, uninstall one first.

`android/` holds the Android app, made the same way: the web app in a full-screen web view, loading the
published site, between status and navigation bars that take the page's colours. Back goes back a step in the
page before leaving, links that leave the site open in their own apps, Share uses Android's share sheet, Add to
calendar opens the calendar app's new-event screen (with the calendar's own reminder), and "Use my location"
asks for approximate location only when tapped. It has no widget or notifications yet.

`.github/workflows/android.yml` builds and unit-tests it on every change. With the upload key in four
repository secrets (`ANDROID_KEYSTORE_B64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
`ANDROID_KEY_PASSWORD`) it also builds the signed release, and on `main` publishes it as `GoldenHour.apk` on
the GitHub release for `VERSION` (never replacing one already there). Runs on `main` started by hand or by a change
to `VERSION` send it to Google Play's closed test (package `com.bradcowdrey.goldenhour`, coming soon to
testers). The store listing and Play Console steps are in [docs/play/README.md](docs/play/README.md).

## Testing

- `node --test tests/core.test.js tests/moon.test.js tests/spots.test.js`: the rules (37 tests): the rating
  against golden vectors, evening and plan times, start-back time, light windows, the share link, the
  link to a place and its rounding, the Terms version, the calendar file, places ranking, and parking
  matching.
- `node tests/web.test.js [screenshots-dir]`: drives the built app in a browser (Playwright, 302 checks) with
  stand-in services. It walks the fix plan's "done when" lines and forces every failure: forecast down,
  a refresh that fails, the open map down, answering with an error note, with nothing, or after 20 seconds,
  parking lookup down, venue search down, map tiles down, location refused. Also Back from every screen,
  a touch swipe between locations, layout and tap targets at four widths, contrast, and doubled text size.
  It opens the app as someone who has agreed to the Terms (`gh.terms` is set before the page loads, as the
  App Store pictures do), and checks the welcome sheet on its own: first open, nothing usable or fetched
  behind it, the keyboard, small screens, Continue remembered, an older version asked again, and a shared
  place, plan and spot each opening after Continue. It also checks that nothing the app hands over to share
  holds a position finer than it should, and that a friend opening a shared place asks for the same forecast.

## Not yet verified on real services

The tests answer Open-Meteo and the map tiles themselves. Before relying on it, check on a real phone
and connection: live forecast, air-quality and archive requests; map tiles from OpenFreeMap; the share
sheet and calendar file on iOS Safari and Android Chrome. The rating's weights are starting values,
to be tuned from at least 20 logged evenings (docs/SPEC.md, section 12).

## Credits

Weather by [Open-Meteo](https://open-meteo.com) (CC BY 4.0); air quality from CAMS. Maps by
[OpenFreeMap](https://openfreemap.org), © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright),
drawn with [MapLibre](https://maplibre.org) (BSD-3-Clause). Places from [GeoNames](https://www.geonames.org)
(CC BY 4.0). Sun and moon after SunCalc by Vladimir Agafonkin (BSD-2-Clause). Inter is under the SIL
Open Font License.

## Terms and privacy

Using Golden Hour means agreeing to the [Terms of Use and Privacy](https://bradcowdrey.com/legal), which
cover every app Bradley Cowdrey publishes. In short: it's free and provided as is, a forecast is not a
promise, and you use it at your own risk.

**The app asks.** The first time it opens, a welcome sheet says that forecasts and ratings can be wrong, that
Golden Hour is not a safety tool, and that location is used only if you choose it, and asks you to agree to
the Terms with one button, Continue. Until then nothing else can be used and nothing is fetched from any other
service; a link someone sent you waits and opens afterwards. The Terms link stays in Settings.

**The Terms version.** The agreement is remembered on the device, in the browser's `localStorage` under
`gh.terms`, as `{ "v": "2026-12", "at": 1796126400000 }`: the Terms version agreed to, and when, in
milliseconds. `v` is the constant `TERMS_VERSION` in `web/core.js`.
Nothing is checked online: the app only compares what it remembered with the constant it was built with.
Change `TERMS_VERSION` (to the year and month of the new Terms, such as `'2027-03'`) when the Terms at
bradcowdrey.com/legal change in a way people should agree to again, then bump `VERSION` and rebuild. Everyone
is asked once more, the next time they open that version. Leave it alone for a change nobody needs to agree
to again, such as a corrected typo.

## License

MIT. See [LICENSE](LICENSE).
