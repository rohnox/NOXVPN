# The brand outside the app window: notification, widgets, tile, shortcuts

Everything here is drawn by Android, not by Flutter. All names, colors and icons come from `brand/` (see `docs/branding.md`).

| Surface | Name shown | Icon | Colors |
|---|---|---|---|
| Status-bar notification | title = full app name (`app_name`) | `ic_stat_brand` (the white notification icon from `brand/`) | accent = `notification_color` |
| Medium widget | short name (`app_short_name`) | round connect button | surface = icon background color, outline = `primary_color`, button when connected = `accent_color`; text color is chosen automatically (dark or light) to be readable on the surface |
| Small widget | none (one round button) | same button | same |
| Quick Settings tile | short name | `ic_tile_brand` | system |
| Launcher shortcuts | "Connect" or "Disconnect" (follows the state), "Servers" | `ic_shortcut_toggle`, `ic_shortcut_servers` | brand colors |

The texts ("Connected", "Not connected", "No server selected", ...) are translated into the eight languages in `app/android/app/src/main/res/values*/strings.xml`. Android draws these surfaces, so they follow the **phone's** language, not the language chosen inside the app. The brand name inside the channel name and description is a placeholder (`%1$s`) filled from the brand.

## Notification

- Title: the brand name. Text: "Connected" and the server name. The server name goes through `NotificationText.safeServerName`: an IP address, a link or a key in a server name is removed before it is shown (a server is often named after its host). Nothing else (no IP, subscription link, key or config) is ever put in the notification.
- The connected time is the system chronometer: Android draws it, the app sends no updates.
- Ongoing, with a **Disconnect** action. Since Android 14 a user can swipe such a notification away; the app puts it back immediately (delete intent), while the tunnel is up.
- Live speeds (Settings > Notifications > "Show live speeds", **off by default**): adds "↑ … ↓ …" to the notification header. While it is on, the core reports traffic in the background every 3 seconds (not 1 second, and not at all when it is off) and the notification is redrawn at most once every 3 seconds, and only when the text changed.
- Channel name and description are localized and carry the brand name.

## Widgets

- **Small**: one round connect button, 1x1, resizable. Four looks: off (grey, power symbol), busy (amber, hourglass), connected (brand accent, shield with a check), failed (red, exclamation mark): colour **and** shape change.
- **Medium**: brand short name, state ("Connected · Server", "Not connected", "No server selected"), remaining days and data ("12 d · 8.5 GB", "∞ Unlimited", "Subscription ended") and the same round button. 4x1, resizable.
- A tap toggles the connection. The **app opens instead** when there is no saved server, the VPN permission is missing, or the subscription has ended (no days or no data left). Disconnecting always works.
- Usage numbers: the app pushes the remaining days and data of the subscription Home shows (`WidgetInfo`), only when they change, so the widget works while the app is closed. A figure the panel never sent is not shown; the widget never shows an invented number.
- Widget picker previews are generated from the brand by `tool/apply_brand.dart`.

## Quick Settings tile and shortcuts

- Tile: label = short name, active while connected. Tap connects / disconnects (with the last connection) or opens the app, as for the widgets. Long press opens the app.
- Shortcuts (long press on the app icon): Connect / Disconnect (label follows the state) and Servers (opens the app on the Servers tab).

## Battery: why nothing here wakes the phone

By design (checked by `test/unit/brand_surfaces_test.dart`):

- Both widgets have `updatePeriodMillis="0"`: Android never updates them on a timer.
- The tile, widgets and shortcuts are redrawn **only** when the tunnel state really changes (`Tunnel.update`), or when the app pushes new usage numbers. No `AlarmManager`, `WorkManager`, `JobScheduler`, wake lock, timer or delayed task is used by them.
- After a reboot or a launcher restart Android asks the widgets to draw once; they then show the real state (disconnected until a service runs again), never a remembered "connected".
- The chronometer is drawn by the system. The only periodic work is the optional speed line, and it is off by default.

What is **not** measured: battery use on a real phone. There is no way to measure it from this development machine; the statements above follow from the design, not from a measurement. Check it on the phone (Settings > Battery) after a day with the widget on the home screen.

## Tests

- `app/android/app/src/test/...` (JVM, `gradlew :app:testDebugUnitTest`): the notification text (no IP address in any shape, no link, cut at 40 characters, speed format) and the widget rules (four looks, when a tap connects or opens the app, days and data, "unlimited", "ended").
- `app/test/unit/brand_surfaces_test.dart`: how the notification, widgets, tile and shortcuts are built (brand title and icon, no inline colours, all eight languages, no timers).
- `app/test/unit/system_surfaces_test.dart`: the numbers pushed to the widgets and the speeds setting.
