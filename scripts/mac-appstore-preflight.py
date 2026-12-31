"""Gets App Store Connect ready for a Mac build, before anything is compiled for upload.

Says whether this Mac build number is already uploaded (then there's nothing to do), and makes sure the app's record
has the macOS platform: uploads for a platform the record lacks are refused, so the first run adds a macOS version
waiting to be filled in ("Prepare for Submission"). It never submits anything or changes the iPhone's version. Only
counts are printed about the account's Macs, never names, because the logs are public.
Env: ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_P8, VERSION, BUILD. Writes skip=true|false to GITHUB_OUTPUT.
Run by .github/workflows/mac-appstore.yml. Needs PyJWT and cryptography. After the one in Two Degrees.
"""
import os

from appstore_certs import call

BUNDLE_ID = "com.bradcowdrey.goldenhour"


def output(key, value):
    path = os.environ.get("GITHUB_OUTPUT")
    if path:
        with open(path, "a") as f:
            f.write(f"{key}={value}\n")


def main():
    version, build = os.environ["VERSION"], os.environ["BUILD"]
    # The filter also matches longer bundle IDs that begin the same way.
    apps = [a for a in call("GET", f"/apps?filter[bundleId]={BUNDLE_ID}&limit=50")["data"] if a["attributes"]["bundleId"] == BUNDLE_ID]
    if not apps:
        raise SystemExit(f"::error::No app in App Store Connect has the bundle ID {BUNDLE_ID}.")
    app = apps[0]["id"]

    if call("GET", f"/builds?filter[app]={app}&filter[preReleaseVersion.platform]=MAC_OS&filter[version]={build}&limit=1")["data"]:
        print(f"::notice::Mac build {build} is already in App Store Connect, so there's nothing to upload. A new commit gives a new build number.")
        output("skip", "true")
        return
    output("skip", "false")

    if call("GET", f"/apps/{app}/appStoreVersions?filter[platform]=MAC_OS&limit=1")["data"]:
        print("the app's record has the macOS platform")
    else:
        made = call("POST", "/appStoreVersions", {"data": {
            "type": "appStoreVersions", "attributes": {"platform": "MAC_OS", "versionString": version},
            "relationships": {"app": {"data": {"type": "apps", "id": app}}}}}, soft=True)
        if made:
            print(f"::notice::Added the macOS platform to Golden Hour in App Store Connect, with version {version} waiting to be filled in.")
        else:
            print("::warning::The app's record has no macOS platform and it couldn't be added here. In App Store Connect, open Golden Hour, choose Add Platform, macOS, then run this again.")

    macs = call("GET", "/devices?filter[platform]=MAC_OS&filter[status]=ENABLED&limit=200&fields[devices]=status")["data"]
    print(f"{len(macs)} Mac(s) registered in the account")
    if not macs:
        print("::warning::No Mac is registered in the account, and an archive signed for development needs one. Run this workflow with archive signing set to local.")


if __name__ == "__main__":
    main()
