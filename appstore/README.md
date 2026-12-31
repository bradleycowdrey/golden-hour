# Golden Hour on the App Store

`metadata.json` holds everything the **App Store listing** workflow (Actions) sends to App Store Connect. Leave
`submit` unticked to fill the page in and look at it first. **App Store status** reports where things stand.

The order for a release: merge (a change to `VERSION` or `ios/` uploads a build to TestFlight), wait for Apple to
process the build, run **App Store listing**, then run it again with `submit` ticked, or press Add for Review.

## App Privacy (by hand, once)

Apple has no API for this. In App Store Connect: Golden Hour, App Privacy. The answers match the privacy manifest in
the app (`ios/Resources/PrivacyInfo.xcprivacy`) and are the cautious reading: the developer receives nothing, but the
forecast, map and search services do receive what they need to answer.

1. **Do you or your third-party partners collect data from this app?** Yes.
2. Tick **Precise Location**, **Coarse Location** and **Search History**. Nothing else.
3. For each: used for **App Functionality** only; **not** linked to the person's identity; **not** used for tracking.
4. Press **Publish**.

- Coarse Location: the coordinates of your places, to about a kilometre, for forecasts and places nearby.
- Precise Location: a spot you pin yourself is sent exactly, to look for parking and toilets near it.
- Search History: what you type to find a town or a venue.

## Age rating

Every question is answered none or no. The places include bars and restaurants, listed as a map lists them, without
showing or encouraging drinking.
