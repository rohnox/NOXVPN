# Device identity and the subscription device limit

Plain-language guide. Code: `app/lib/core/device/`. Settings: `brand/brand.yaml` (`device_id_salt`, `panel_profile`).

## What it is for

Your panel can limit how many devices use one subscription. It does that by remembering a device id the first time a
device downloads the subscription. For this to work the app must send a stable device id with every subscription
download. This is what the app now does.

## D0. Inventory: every place the app downloads a subscription (before this change)

Every download goes through ONE function, `HttpSubscriptionFetcher.fetch` (`core/servers/subscription.dart`). The paths
that reach it:

| # | Path | Entry point (code) |
|---|------|--------------------|
| 1 | First import (paste, QR, share link) | `ServerRepository.addSubscription` |
| 2 | Update on app open (cold start, or back after 5 minutes) | `ServersController.refreshOnOpen` -> `refreshGroup` -> `_refreshOne` -> `ServerRepository.refresh` |
| 3 | Manual refresh icon (Home, Servers tab) and "Update now" in the subscription details | `ServersController.refreshGroup` / `refresh` -> `ServerRepository.refresh` |
| 4 | Retry through the tunnel (direct download failed while the VPN is up and verified) | `_refreshOne`, second `ServerRepository.refresh` |
| 5 | Timed update (per-subscription interval) | `ServersController.refreshDue` -> `ServerRepository.refresh` |
| 6 | Changing a subscription link | `ServerRepository.changeSubscriptionUrl` |
| 7 | Refresh right after a shop purchase / renewal | `store_controller.dart` -> `ServersController.refresh` |
| 8 | Announcement refresh | There is no separate request: the announcement (`announce` header) arrives inside the same download as paths 1-7 |

What was sent before: the HTTP client's defaults only, with `User-Agent: <ShortName>/0.3 (sing-box 1.14.4)` (the brand token
plus a fixed version; NOT `curl/8`: `curl/8` is used only by the delay / exit-IP probes and the clean-IP scanner, which never
talk to the subscription panel). No device header of any kind. The request goes direct (`findProxy = DIRECT`); when the VPN
is up the system routes it through the tunnel.

The old shop-only random id: `StoreApi.deviceToken()` made 32 random bytes (base64url, 43 characters) once and kept them in
the Android Keystore-backed secure storage under `store.device`. It is the shop's session (Bearer token; the server keeps only its
hash). It is now the install id (see below) and the old key is migrated, so existing shop sessions survive.

## D1. The two ids

| | `hwid` | `installId` |
|---|---|---|
| What | Hardware-bound device id | Random id of this installation |
| Made from | SHA-256 of `ANDROID_ID` + `device_id_salt` (hex, 64 characters) | Random UUIDv4 (the shop's old id is adopted once) |
| Sent to | Your subscription links (the hash only) | The shop / account API |
| Survives | App restart; reinstall with the same signing key; app-data clearing | App restart (a fresh install makes a new one) |

Rules: the raw `ANDROID_ID` is never stored, logged or sent, only its hash. If `ANDROID_ID` is missing, empty or a known bad
value (for example `9774d56d682e549c`, which many broken phones share), the app makes a random UUID ONCE and keeps it in secure storage;
this fallback id does not survive a reinstall. Never used: IMEI, MAC address, serial number, advertising id. No extra permission.

Other platforms can follow later: implement `DevicePlatform` (iOS vendor id, Windows MachineGuid, Linux machine-id, macOS platform
UUID) and return the raw id; hashing, fallback and the install id are shared.

## D2. What is sent, to whom

On every subscription download (paths 1-7 above), if the setting **Send device info to the subscription provider** is on (default on):

- `x-hwid`: the hash.
- `x-device-os`: `Android`.
- `x-ver-os`: the Android version (for example `14`).
- `x-device-model`: the phone model (for example `Pixel 7`).

Only to the address of the subscription link itself. If the link redirects to another host the redirect is followed WITHOUT these
headers. They are never sent to third parties, never written to the log, and the app's privacy page says exactly this.
If the user turns the setting off, a warning explains that device-limited subscriptions may stop working; nothing extra is sent.

### Changing the header names (the panel profile)

Header names are configuration, not code. Open `brand/brand.yaml` on GitHub and edit the `panel_profile` section:

```yaml
panel_profile:
  hwid_header: x-hwid
  os_header: x-device-os
  os_version_header: x-ver-os
  model_header: x-device-model
```

Use the exact names your panel documents (letters, digits and dashes only), commit, and let the build run. The defaults are the common
convention of panels and clients with a device (HWID) limit; they are an assumption until your panel's documentation confirms them.

### User-Agent (NOT changed yet)

`brand_user_agent: false` (default) keeps today's User-Agent exactly. Setting it to `true` sends
`<ShortName>/<appVersion> (Android <osVersion>; <model>)`. Some panels change the answer format by User-Agent (plain link list, sing-box JSON,
Clash JSON). It must be tested with a REAL subscription link of your panel before switching, and the result recorded here:

- Panel and version: _not tested yet_
- Format returned with the current User-Agent: _not tested yet_
- Format returned with the brand User-Agent: _not tested yet_

## D3. When the limit is reached

The panel's "device limit reached" answer is configuration too (`panel_profile`, all empty until known):

```yaml
  limit_status: 0            # HTTP status, for example 403
  limit_header: ""           # a response header that signals the limit
  limit_header_value: ""     # text that header must contain
  limit_body_contains: ""    # text in the answer body
```

Every part that is filled in must match; with all parts empty nothing is ever treated as a device limit (a 403 is then an ordinary
error). When it matches:

- The old servers are NOT deleted (the last good configuration is kept).
- The subscription gets its own state **Device limit reached**: a box with the localized message ("Device limit reached for this
  subscription. Remove an old device in your account or contact support.") and a support button (`support_url` of the brand, else the
  panel's own support link), on the Servers screen and in the subscription card / details.
- No hammering: a refused subscription is not asked again by the timed update, nor through the tunnel; the update on app open waits 30
  minutes after a refusal; the manual refresh icon always asks.

## D4. "This device"

Settings > Account and subscription > **This device**: model, Android version and the first 8 characters of the hwid, with a copy button.
Support can ask for those 8 characters to free a slot.

## D5. Shop and account API

The shop uses `DeviceIdentity.installId()` as its only device/installation id. The first time it runs after the update it adopts the old
`store.device` value, so nothing the shop remembers is lost. `hwid` is available to the account API if it needs a hardware-bound id; it is not
sent to the shop today.

## D6. Things to know

- **ANDROID_ID depends on the app's signing key.** Android computes it per app signing key and user. Always sign release builds with the SAME
  release key. A debug build (different key) is a different device for the panel.
- **Uninstall and reinstall, same key:** same `hwid` (no slot is used up). The `installId` is new.
- **Factory reset:** Android generates a new `ANDROID_ID`, so it counts as a new device. The old one must be removed in the panel.
- **New phone:** a new device. Remove the old phone in the panel (support can find it by the 8-character id).
- **Changing `device_id_salt` makes EVERY device look new.** Choose it once and never change it.
- **Phones without a usable Android ID** use the random fallback, which is lost if the app data is cleared or the app is reinstalled.
