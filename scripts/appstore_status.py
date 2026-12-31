"""Reports where Golden Hour stands in App Store Connect: each version's state and review submission (iPhone, and
Mac if there is one), the app-level details a first release needs, and the newest builds. Read-only.
Env: ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_P8. Run by .github/workflows/appstore-status.yml.
"""
from appstore_upload import BUNDLE_ID, call, has


def main():
    app = call("GET", f"/apps?filter[bundleId]={BUNDLE_ID}")["data"]
    if not app:
        raise SystemExit(f"::error::No app with bundle ID {BUNDLE_ID} in App Store Connect.")
    app = app[0]
    print(f"::notice::App Store page: https://apps.apple.com/app/id{app['id']}")
    for v in call("GET", f"/apps/{app['id']}/appStoreVersions?filter[platform]=IOS&limit=5")["data"]:
        a = v["attributes"]
        build = call("GET", f"/appStoreVersions/{v['id']}/build").get("data")
        number = build["attributes"]["version"] if build else "none"
        print(f"::notice::Version {a['versionString']} (build {number}): {a.get('appVersionState') or a['appStoreState']}")
    for s in call("GET", f"/reviewSubmissions?filter[app]={app['id']}&filter[platform]=IOS&limit=3")["data"]:
        a = s["attributes"]
        print(f"::notice::Review submission {a.get('submittedDate') or 'not submitted'}: {a['state']}")
    # The Mac shares the record (universal purchase); its versions only exist once the first one is started.
    for v in call("GET", f"/apps/{app['id']}/appStoreVersions?filter[platform]=MAC_OS&limit=3")["data"]:
        a = v["attributes"]
        build = call("GET", f"/appStoreVersions/{v['id']}/build").get("data")
        number = build["attributes"]["version"] if build else "none"
        print(f"::notice::Mac version {a['versionString']} (build {number}): {a.get('appVersionState') or a['appStoreState']}")
    for s in call("GET", f"/reviewSubmissions?filter[app]={app['id']}&filter[platform]=MAC_OS&limit=2")["data"]:
        a = s["attributes"]
        print(f"::notice::Mac review submission {a.get('submittedDate') or 'not submitted'}: {a['state']}")
    for i in call("GET", f"/apps/{app['id']}/appInfos")["data"]:
        a = i["attributes"]
        loc = (call("GET", f"/appInfos/{i['id']}/appInfoLocalizations")["data"] or [{"attributes": {}}])[0]["attributes"]
        print(f"::notice::App details ({a.get('state') or a.get('appStoreState')}): name “{loc.get('name')}”, subtitle “{loc.get('subtitle')}”, "
              f"privacy policy {loc.get('privacyPolicyUrl') or 'not set'}, age rating {a.get('appStoreAgeRating') or 'not set'}")
    print(f"::notice::Price {'set' if has(f'/apps/{app["id"]}/appPriceSchedule') else 'not set'}, "
          f"countries {'set' if has(f'/apps/{app["id"]}/appAvailabilityV2') else 'not set'}")
    builds = call("GET", f"/builds?filter[app]={app['id']}&sort=-uploadedDate&limit=3")["data"]
    for b in builds:
        print(f"::notice::Build {b['attributes']['version']}: {b['attributes']['processingState']}, expired {b['attributes']['expired']}")


if __name__ == "__main__":
    main()
