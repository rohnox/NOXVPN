# Brand inventory (Step B0, written before the changes)

Search: `vpn client`, `VPN Client`, `vpn_client`, `vpnclient`, `vpn-client`, `NEXUS`, `nexus`, `dev.placeholder` (case-insensitive), run with `git grep` on the commit before the brand work (`da6ceac`). The right-hand column says what B3 did with each.

## What a user can see (all of it came from `brand/brand.yaml`, nothing was typed in code)

| Surface | Where it came from | Old value | Result |
|---|---|---|---|
| Launcher label, Quick Settings tile label, widget label, notification title | `res/values/brand.xml` `app_name` (generated) | `NEXUS VPN` | `app_name` (title) and the new `app_short_name` (tile and widget label) |
| Top bar, splash, welcome | `BrandConfig.shortName` | `NEXUS` | placeholder `YourBrand` |
| About, app title, license page | `BrandConfig.appName`, `copyright` | `NEXUS VPN`, `© 2026 NEXUS` | placeholder |
| Log / diagnostics header | `logs_screen.dart`, `about_screen.dart` | `BrandConfig` | unchanged (already brand) |
| Share texts, translations (8 `.arb` files) | n/a | **no occurrence** | a test keeps it that way (a name typed into a translation fails) |

## What the network and the files carried (typed in code)

| Item | File | Old | New |
|---|---|---|---|
| Subscription User-Agent | `core/servers/subscription.dart:200` | `vpn-client/0.3 (sing-box 1.14.4)` | `<BrandConfig.userAgentToken>/0.3 (sing-box 1.14.4)` (same structure: the `sing-box` token stays, so panels answer as before) |
| Shop API User-Agent | `core/store/store_api.dart:44` | `vpn-client-store` | `<token>-store` |
| Backup file name | `features/settings/backup_screen.dart:74` | `vpn-backup-YYYYMMDD.nxb` | `<filePrefix>-backup-YYYYMMDD.vpnbak` |
| Backup file first line | `core/backup/backup.dart:16` | `NEXUS-BACKUP 1` | `VPN-BACKUP 1`; the old line is still accepted when restoring (the only allowed old name, in the test's allow-list) |
| OpenVPN "gui" client string sent to OpenVPN servers | `OpenVpnEngine.kt`, `ovpn_engine.cpp` | `nexus-android 1` | `<short name token> 1` |
| Keystore alias of the saved last connection | `SavedProfile.kt` | `vpnclient.saved-profile` | `saved-profile` (the saved profile is written again on the next connect) |

## Android identity

| Item | Where | Old | Result |
|---|---|---|---|
| Application id | `brand.yaml` -> `android/brand.properties` -> Gradle `applicationId` | `dev.placeholder.vpnclient` | **still the placeholder** (not invented); warning in every check, error in release mode |
| Kotlin namespace and package | `build.gradle.kts`, `app/vpnclient/**` | `app.vpnclient` | **kept as the task says**; the test allows exactly this string |
| Intent actions | `TunnelService`, `TunnelWidget`, `MainActivity`, `OpenWifi` | `app.vpnclient.START` etc. | built at run time from the package name (`Actions.of(context, "START")`), so the id from `brand.yaml` is the only place |
| Method/event channel names (Dart and Kotlin) | `app.vpnclient/tunnel`, `/events`, `/intent` | internal, never leave the app | kept (they carry the namespace; renaming them is churn with no effect) |
| Provider authorities, permission names | manifest | **none exist** | nothing to do |
| Manifest label, tile label, widget label | `AndroidManifest.xml` | `@string/app_name` | label of tile and widget now `@string/app_short_name`; round icon added |
| `strings.xml`, notification channel name | `res/values*/strings.xml` | `VPN status` / `وضعیت VPN` | generic, no brand (kept) |
| Notification title | `TunnelService.showNotification` | `app_name` | unchanged (brand) |

## Build and internal names

| Item | Old | Result |
|---|---|---|
| Dart package name | `vpn_client` (pubspec, 72 files import it) | `vpn_app` |
| Environment variables | `NEXUS_OPENVPN`, `NEXUS_OVPN_ABIS`, `NEXUS_NATIVE_DEPS`, `NEXUS_SIGNING_PROPS` | `OPENVPN_ENGINE`, `OVPN_ABIS`, `NATIVE_DEPS`, `ANDROID_SIGNING_PROPS` (scripts, Gradle, CMake, tests, docs) |
| Native OpenVPN engine | `libnexusovpn.so`, `nexus_ovpn.cpp`, `NexusClient` | `libovpnengine.so`, `ovpn_engine.cpp`, `EngineClient` |
| Local default paths inside `build.gradle.kts` | `<your-signing-folder>\...`, `D:/nexusvpn-toolchain/native` | removed; `tools/build-apk.ps1` passes them |
| Scripts, docs, CHANGELOG, README | the words NEXUS, `D:\nexusvpn...` | **left**: they name this developer machine's folders (`D:\nexusvpn`, `D:\nexusvpn-toolchain`), not the product; not shipped in the APK. Only `README.md` and `docs/branding.md` were rewritten |
| Test data | server titles such as `NEXUS Gold` in test fixtures | left (fixtures, not brand) |

## Not found anywhere

Splash text, widget text, shortcut label text and the share texts contain no product name. The notification, tile and shortcut icons are the generated brand icons (`ic_stat_brand`, `ic_tile_brand`, `ic_shortcut_*`) since 0.17.0+34; the old ring vector (`ic_stat_tunnel.xml`) is gone. See `docs/surfaces.md`.
