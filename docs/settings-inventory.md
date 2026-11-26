# Settings inventory and mapping (Step S0, no code changed)

Source: `app/lib` as of build 0.17.0+30. Everything below was checked by reading or grepping the code.
Storage is the `settings` key/value table (`SettingsRepository`); several keys hold one JSON blob (`net.v1`, `fab.v1`, `proto.v1`, `share.v1`, `probe.v1`). Two settings live in the database per subscription.

How the Settings tab works today: `settings_screen.dart` lists 21 screens in 3 sections (General / Network / Data), a search box that matches only screen titles, subtitles and section names (not individual settings), and a Simple/Full switch (`settings.mode`) that hides 9 of the screens. There is no per-setting search, no "Reset to default" per page (only Connection, Protocols and the floating-button position have one), and the "Reconnect to apply" banner exists only on Connection, DNS and Apps.

## 1. Every existing setting (E = stored value, A = action or tool, F = build flag)

| # | Key (storage) | Label (l10n) | Where shown now | Type | Default | What it does |
|---|---|---|---|---|---|---|
| E01 | `theme` | themeTitle | Settings > Theme | choice (7 in brand.yaml, incl. oled) | `softPurple` | Colour theme |
| E02 | `locale` | languageTitle | Settings > Language | choice (searchable) | system | App language |
| E03 | `digits` | appearanceDigits | Settings > Appearance | segmented local/latin | local | Digit style |
| E04 | `calendar` | appearanceCalendar | Settings > Appearance | segmented jalali/gregorian | jalali | Date calendar |
| E05 | `home.showIp` | settingsShowIp | Settings > Appearance (a Home option) | switch | on | Exit IP in Home config box |
| E06 | `home.globeStyle` | none | no UI | enum (only `dots`) | dots | Stored, no switch yet |
| E07 | `globe.origin` | settingsGlobeOrigin | Settings > Globe origin | country picker | Iran | Where globe arcs start |
| E08 | `adv.motion` | advMotion | Settings > Advanced (inside "battery") | segmented full/saver/off | full | Decorative animation level |
| E09 | `settings.mode` | settingsModeSimple/Full | Settings top | segmented | simple | Hides 9 screens |
| E10 | `fab.v1`.size | fabSize | Settings > Floating button | segmented 52/64/76 | 64 | Button size |
| E11 | `fab.v1`.fixed | fabFixed | same | switch | off | Disables dragging |
| E12 | `fab.v1`.snap | fabSnap | same | switch | on | Edge snapping |
| E13 | `fab.v1`.margin | fabSnapMargin | same | dropdown 8..24 | 14 | Snap margin dp |
| E14 | `fab.v1`.dim | fabAutoDim | same | segmented off/3/5 s | off | Auto-dim |
| E15 | `fab.v1`.ping | fabShowPing | same | switch | on | Ping pill |
| E16 | `fab.v1`.haptic | fabHaptic | same | switch | on | Vibration; used only by `floating_button.dart` |
| E17 | `fab.v1`.confirm | fabConfirmDisconnect | same | switch | off | Confirm before disconnect |
| E18 | `fab.v1`.all | fabShowEverywhere | same | switch | on | All tabs or Home only |
| E19 | `fab.v1`.fx/fy/placed | fabReset | same (button) | position | left edge | Button position; "Reset position" |
| E20 | `net.v1`.profile.mode | routingMode | Settings > Routing | choice global/smart/direct | global | Routing mode |
| E21 | `net.v1`.profiles / activeProfile | routingProfile, routingNewProfile, routingRename | Routing | profile chips, create/rename/delete | one "default" | Several named rule sets |
| E22 | `net.v1`.profile.rules | routingRules, ruleAdd | Routing + rule_editor | list of rules (domain/suffix/keyword/cidr/iran/ads, action, on/off) | empty | Custom routing rules; includes the built-in Iran and Ads lists |
| E23 | `net.v1`.profile.blockAds | routingBlockAds | Routing | switch | off | Block ads list |
| E24 | `net.v1`.appMode | appsOff/Include/Exclude | Settings > Apps (full only) | segmented | off | Per-app split tunnel mode |
| E25 | `net.v1`.apps | appsTitle | same | package list + search + system toggle (UI only) + Iran preset button | empty | Apps in the split list |
| E26 | `net.v1`.dns.remote (+customRemote) | dnsRemote, dnsCustom | Settings > DNS (full only) | radio, 7 presets (4 DoH, 3 DoT) + custom (DoH/DoT/UDP address) | cloudflare-doh | DNS through the VPN |
| E27 | `net.v1`.dns.customDirect | dnsDirect | DNS | text | empty (phone DNS) | DNS for direct sites |
| E28 | `net.v1`.dns.fakeIp | dnsFakeIp | DNS ("Advanced") | switch | off | FakeIP |
| E29 | `net.v1`.conn.ipv6 | connIpv6 | Settings > Connection | segmented allow/prefer/disable | allow | IPv6 handling |
| E30 | `net.v1`.conn.lanDirect | connLan | Connection | switch | on | LAN bypass |
| E31 | `net.v1`.conn.killSwitch | settingsKillSwitch | Connection (top) | switch | off | Kill Switch |
| E32 | `net.v1`.conn.stack | connStack | Connection ("Advanced") | segmented mixed/system/gvisor | mixed | sing-box TUN stack |
| E33 | `net.v1`.conn.mtu | connMtu | Connection | chips 1400/1500/9000 | 9000 | sing-box TUN MTU |
| E34 | `net.v1`.conn.sniff | connSniff | Connection | switch | on | Traffic sniffing |
| E35 | `net.v1`.anti.fragment | antiFragment | Connection > Anti-censorship | switch | off | TLS fragment |
| E36 | `net.v1`.anti.fingerprint | antiFingerprint | same | dropdown 9 values | link | uTLS fingerprint |
| E37 | `net.v1`.anti.mux | antiMux | same | switch | off | Multiplex (h2mux) |
| E38 | `net.v1`.anti.fallback | none (the "automatic" switch `antiAuto` is derived) | no UI | bool | on | Try next servers of the group after connect |
| E39 | `failover.attempts` | failoverAttempts | Connection | dropdown 2..10 | 5 | Servers tried in total |
| E40 | `failover.seconds` | failoverTimeout | Connection | dropdown 4..15 | 6 | Seconds per attempt |
| E41 | DB `subscriptions.failover` | failoverTitle | Servers screen (per subscription) | switch | on | Automatic connection per subscription |
| E42 | DB `subscriptions.auto_update` | subsAutoUpdate | Settings > Subscriptions (per subscription) | switch | on | Auto-update a subscription |
| E43 | DB `subscriptions.user_hours` | subsInterval | same | chips | panel value or 12 h | Update interval |
| E44 | `servers.showInfo` | settingsShowInfoEntries | Settings > Advanced ("Servers") | switch | off | Show panel info entries as rows |
| E45 | `adv.wifi` | advOpenWifi | Advanced ("Automatic") | switch | off | Connect on Wi-Fi without password (native watcher) |
| E46 | `adv.log` | advDetailedLog | Advanced (Diagnostics) | switch | off | Core log `debug` instead of `warn` |
| E47 | `sec.lock` | secLock | Settings > Security | switch | off | App lock |
| E48 | `sec.screen` | secScreen | Security | switch | off | Block screenshots (FLAG_SECURE) |
| E49 | `sec.boot` | secBoot | Security **and** Settings > Android | switch | off | Connect when phone starts |
| E50 | `share.v1`.enabled | shareOn | Settings > Share proxy (full only) | switch | off | SOCKS5+HTTP proxy for other devices |
| E51 | `share.v1`.port | sharePort | same | number 1024..65535 | 10808 | Proxy port |
| E52 | `share.v1`.auth (+user/pass, "new password" button) | sharePassword | same | switch | on | Proxy login |
| E53 | `probe.v1`.delay | testUrlsDelay | Settings > Test addresses (full only) | URL | `https://cp.cloudflare.com/generate_204` | Real-delay target |
| E54 | `probe.v1`.ip | testUrlsIp | same | URL | `https://api.ip.sb/geoip` | Exit-IP endpoint |
| E55 | `probe.v1`.ip2 | testUrlsIpFallback | same | URL, optional | `https://1.1.1.1/cdn-cgi/trace` | Exit-IP fallback |
| E56 | `proto.v1`.wgMtu | protoWgMtu | Settings > Protocols (full only) | chips | as file | WireGuard MTU |
| E57 | `proto.v1`.wgKeepalive | protoWgKeepalive | same | chips | as file | WireGuard keepalive |
| E58 | `proto.v1`.ovpnTlsMin | protoOvpnTls | same (OpenVPN section) | chips | as file | OpenVPN min TLS |
| E59 | `proto.v1`.ovpnLegacyCerts | protoOvpnLegacy | same | switch | off | Accept old certs |
| E60 | `proto.v1`.hy2Down | protoHy2Down | same (Hysteria2) | chips | auto | Hysteria2 down Mbit/s |
| E61 | `proto.v1`.hy2Up | protoHy2Up | same | chips | auto | Hysteria2 up Mbit/s |
| E62 | `proto.v1`.tuicCongestion | protoTuicCc | same (TUIC) | chips | as file | TUIC congestion |
| E63 | `proto.v1`.tuicUdpRelay | protoTuicUdp | same | chips | as file | TUIC UDP relay |

Total: **63 stored values** (61 with a visible control; E06 and E38 have none).

Actions and tools (not stored values): A01 add Quick Settings tile, A02 pin widget, A03 pin shortcut (Android screen); A04 "Always-on VPN" guide (Connection card **and** Android screen); A05 open system notification settings; A06 battery "run in background" request (Advanced); A07 encrypted backup create/restore (Backup); A08 log viewer with copy/save/clear (Advanced > Log); A09 leak test (Routing and Settings); A10 "Report a problem" (copies 5 redacted lines); A11 open-source licenses; A12 reset statistics (Stats screen); A13 sort servers by ping (Servers screen, not saved); A14 clean-IP scanner (Servers).
Build and internal values: F1 `shop_enabled` (brand.yaml, currently false), F2 `openvpn_enabled` (false) with `openvpn.verified` (internal), `onboarded`, `server.group`, `server.selected`, `health.v1`, `store.*`. None of these is a user setting.

## 2. Duplicates and overlaps found (9)

| # | Finding | Evidence | Resolution |
|---|---|---|---|
| D1 | Connect on boot (`sec.boot`) is rendered twice | `security_screen.dart` and `android_screen.dart` | One owner: Connection |
| D2 | Always-on VPN guide is rendered twice | `connection_screen.dart` card, `android_screen.dart` row | One owner: Connection (link row elsewhere) |
| D3 | Same screens reachable from several lists (entry points, not copies of the value) | Apps from Routing, Settings, Android; DNS and Connection from Routing "why" list and Settings; Leak test from Routing and Settings; Battery from Android > Advanced | Keep one owner page, others become link rows |
| D4 | Haptics exist only inside the floating-button blob (`fab.v1`.haptic) and are used only by `floating_button.dart` | `grep HapticFeedback` | Becomes the single global setting (new key) in Appearance; migrate the old value |
| D5 | Motion: `adv.motion` (full/saver/off) plus two implicit inputs (Android "remove animations", battery saver) and no "reduced motion" or "animation quality" setting | `advanced_settings.dart: decorativeMotionOn` | Split into Animation quality (Auto/High/Low) and one Reduced motion switch, migrate full->Auto, saver->Low, off->Reduced motion on |
| D6 | Core log level is a bool in Advanced (`adv.log`); log viewer sits in the same screen; there is no redaction or retention setting (redaction is always on) | `logs.dart`, `secret_store.dart: redact` | Log level -> Cores and protocols; redaction/retention -> Security and privacy (new); viewer -> Support |
| D7 | Anti-censorship (fragment, fingerprint, mux) lives in Connection, but `protocol_settings.dart` comments say "see Connection" and Protocols is a separate screen | both files | Both move to Cores and protocols |
| D8 | Appearance is spread over 5 screens: Theme, Appearance (digits, calendar, **Home IP switch**), Language, Globe origin, Advanced (motion) | `settings_screen.dart` | One group: Appearance and language |
| D9 | Two different "MTU" settings: `conn.mtu` (sing-box TUN, default 9000) and `proto.v1.wgMtu` | `net_settings.dart`, `protocol_settings.dart` | Keep both, label each with its core |

No duplicate: Kill Switch (only `conn.killSwitch`; Routing shows its state as a link row), Language (only Language screen).

## 3. Proposed mapping into the 10 groups

Status words: kept, moved, merged, hidden, removed, new. "Simple" marks the proposed Simple-mode rows.

### 1. Account and subscription
| Item | Status | Reason |
|---|---|---|
| Subscription list (add, edit, update, delete) (Subscriptions screen) | moved | It is a Settings entry today; becomes the page's first row (Simple) |
| E42/E43 auto-update per subscription | kept (shown inside each subscription) | Per-subscription by design |
| E44 `servers.showInfo` | moved (from Advanced) | Prompt S3.1 (Advanced) |
| E54/E55 exit-IP endpoints | moved (from Test addresses) | Prompt S3.1 (Advanced) |
| E07 `globe.origin` | moved (from Globe origin screen) | Prompt S3.1: origin location (Simple) |
| Update on app open (default on) | **new** | Does not exist; only per-subscription timers |

### 2. Connection
| Item | Status | Reason |
|---|---|---|
| E31 Kill Switch | kept (Simple) | Single owner |
| A04 Always-on guide | merged (D2) | One copy, link to system settings (Simple) |
| E49 connect on boot | moved (from Security, D1) | Prompt S3.2 (Simple) |
| E39 attempts, E40 seconds | kept (Advanced) | Failover defaults; per-subscription switch E41 stays in Servers |
| E45 open Wi-Fi auto-connect | moved, becomes part of "auto-connect rules" | Prompt S3.2 |
| E53 delay URL | moved (from Test addresses) as "health check target" (Advanced) | Prompt S3.2 |
| Auto reconnect on/off, retry count, connect timeout, health check interval, auto-connect on untrusted Wi-Fi, auto-connect on mobile data | **new** | No such setting; only `TunnelController.reconnect()` exists (grep). Retry count and connect timeout overlap E39/E40: see Question 3 |
| E50-E52 Share proxy | **kept, location undecided** | Not in prompt S3; Question 1 |

### 3. Routing and DNS
| Item | Status | Reason |
|---|---|---|
| E20 mode, E21 profiles, E22 rules, E23 block ads | kept (mode Simple; rules, profiles Advanced) | Core of routing |
| E24/E25 per-app split + Iran preset button | kept (Simple) | Exists and works; list has search and system toggle |
| E26 remote DNS (7 presets + custom), E27 direct DNS, E28 FakeIP | kept (remote DNS Simple; rest Advanced) | Matches S3.3 |
| E29 IPv6, E30 LAN bypass | moved (from Connection) | Prompt S3.3 |
| A09 leak test | kept as link row ("tool") | D3 |
| Editable domestic-bypass preset | **new** | Only built-in `iran`/`ads` list rule types exist |
| Geo data: manual import, update schedule, integrity check | **new** | Lists ship inside the app (`ruleListsVersion`), no import or update |
| Bootstrap DNS, DNS leak protection switch, clear DNS cache | **new** | None exists (only a `dnsCacheNote` text) |
| Plain UDP DNS preset | **new** (small) | UDP only via custom address today |

### 4. Cores and protocols
| Item | Status | Reason |
|---|---|---|
| Core list with versions and status | **new** | Only OpenVPN visibility logic exists (`openVpnCoreVisibleProvider`) |
| E46 detailed log -> "Core log level" | moved + changed (bool -> choice, default warn) | D6; migrate `adv.log`=1 to `debug` |
| E32 TUN stack, E34 sniffing, E33 MTU | moved (from Connection), labelled "sing-box" | D9 |
| E56/E57 WireGuard MTU, keepalive | kept (Advanced) | |
| E60-E63 Hysteria2, TUIC | kept (Advanced) | Not named in S3, but they are real options; see Question 5 |
| E58/E59 OpenVPN options | **hidden until OpenVPN core is visible** | Shown today although `openvpn_enabled` is false |
| E35 fragment, E36 uTLS, E37 mux | moved (from Connection, D7) | Prompt S3.4 |
| A14 clean-IP scanner | kept as link row (tool in Servers) | |
| ECH | **cannot honour, hidden** | No ECH code or config anywhere (grep) |
| E38 `anti.fallback` | hidden (no UI today) | Keep stored; surface only if wanted (Question 5) |

### 5. Floating button
| Item | Status | Reason |
|---|---|---|
| E10-E15, E17, E18, E19 | kept (size, show Ping, Reset position Simple; rest Advanced) | Exactly the S3.5 list |
| E16 haptics | moved to Appearance and language (D4) | One global setting |

### 6. Appearance and language
| Item | Status | Reason |
|---|---|---|
| E01 theme | kept (Simple) | brand.yaml has 7 themes, prompt says 5: Question 4 |
| E02 language | kept (Simple) | Already searchable with native names |
| E03 digits, E04 calendar | kept (Simple) | |
| E05 show exit IP on Home | kept here (Advanced) | A Home display choice; not named in S3, Question 5 |
| E08 motion | merged (D5) into Animation quality + Reduced motion | |
| E06 globe style | hidden | Only one value (`dots`), prompt says "dots now" |
| Dark/light/system, font scale, haptics (global) | **new** | No theme-mode setting (each theme is fixed dark/light) and no font scale setting exist |

### 7. Notifications
All **new** (none exists in-app): persistent notification content (server name, chronometer, optional speeds), connection events, low-traffic and expiry alerts with thresholds. A05 (open the system notification page) kept as a link row. The persistent notification itself is native Android code that I will have to inspect in S-step coding.

### 8. Security and privacy
| Item | Status | Reason |
|---|---|---|
| E47 app lock (Simple), E48 screenshot protection (Simple) | kept | |
| E49 connect on boot | moved to Connection (D1) | |
| Hide from recents | **merged into E48** | FLAG_SECURE already blanks the recents thumbnail; separate switch would be a duplicate (Question 5) |
| Clear clipboard after import, log redaction, log retention | **new** | None exists |
| Leak test link | kept as link row | |
| Plain "what the app stores and sends" statement | moved (from About) | `aboutPrivacyBody`, already switches on `shopEnabledProvider` |

### 9. Data and backup
| Item | Status | Reason |
|---|---|---|
| A07 encrypted backup and restore | kept (Simple) | |
| Export/import settings with versioned schema + migration | **new** | Backup envelope is versioned, but the settings list is incomplete: `backupSettingKeys` omits `fab.v1`, `adv.*`, `sec.*`, `failover.*`, `servers.showInfo`, `home.*`, `globe.origin` |
| A12 reset statistics | moved (from Stats screen) | |
| Clear cache, storage usage, reset all settings, reset app (red zone) | **new** | None exists |

### 10. Support and about
| Item | Status | Reason |
|---|---|---|
| Support link, website | kept (from brand.yaml) | |
| A10 report problem -> redacted diagnostics bundle | changed | Today copies 5 lines; logs can be saved from the log viewer. Bundle = both, redacted |
| A08 log viewer | moved (from Advanced) | |
| A11 licenses, privacy statement, version | kept | |
| Core versions, optional update check | **new** | |
| Developer options (7 taps on version) | **new** | |
| A01-A03 tile, widget, shortcut | moved here? | They are system integrations, not in S3. Question 5 |
| A05 notification system link, A06 battery unrestricted | A05 -> Notifications, A06 -> Connection (Advanced) | Battery matters for auto-connect |

Removed as a screen: Settings > Android features (empty after the moves), Advanced (dissolved), Globe origin, Theme, Appearance, Language (become pages inside group 6/1), Test addresses and Protocols (become sections). No setting is deleted. Hidden (not removed): E06, E38, E58/E59 (while OpenVPN is off), ECH.

## 4. Proposed Simple mode (25 rows)

1 Subscriptions list · 2 Update on app open · 3 Globe origin · 4 Kill Switch · 5 Always-on guide · 6 Connect on boot · 7 Auto reconnect · 8 Routing mode · 9 Per-app split tunnel · 10 Remote DNS · 11 Floating button size · 12 Show Ping pill · 13 Reset button position · 14 Theme · 15 Dark/light/system · 16 Language · 17 Digits · 18 Calendar · 19 Notification content · 20 Expiry/low-traffic alerts · 21 App lock · 22 Screenshot protection · 23 Backup and restore · 24 Reset statistics · 25 Support link + version (About)

Advanced mode adds everything else, each row with the "Advanced" badge.

## 5. New settings required (count: 38, including developer options)

Account 1 (update on app open) · Connection 6 (auto reconnect, retry count, connect timeout, health interval, auto-connect untrusted Wi-Fi, auto-connect mobile data) · Routing/DNS 5 (editable domestic preset, geo import, geo update schedule, geo integrity check, bootstrap DNS) + 2 (DNS leak protection, clear DNS cache) · Cores 2 (core list/status, log level as choice) · Appearance 4 (dark/light/system, font scale, animation quality, reduced motion) + 1 (global haptics, migrated) · Notifications 5 (persistent content, speeds in notification, connection events, low-traffic alert + threshold, expiry alert + threshold) · Security 3 (clear clipboard, log redaction, log retention) · Data 5 (export/import settings, clear cache, storage usage, reset all settings, reset app) · Support 3 (diagnostics bundle, core versions, update check) + developer options. Plus framework items: per-setting search index, Simple/Advanced badges, per-page "Reset to default", reconnect banner on every page that needs it, uniqueness test.

Cannot be honoured on this build, so hidden: ECH, OpenVPN options (until `openvpn_enabled` and verified), globe "night" style, auto-connect on mobile data/untrusted Wi-Fi only if the native side cannot detect it (needs a check in S-coding; the existing open-Wi-Fi watcher is native).

## Questions for owner

1. **Share proxy** (E50-E52, SOCKS5/HTTP for other devices) is not in your 10-group list. Keep it? If yes, in Connection (Advanced) or Routing and DNS?
2. **Simple/Advanced**: today's switch is stored as `settings.mode` simple/full and hides whole screens. OK to replace it with the new row-level Simple/Advanced, reusing the old stored value?
3. **Failover numbers vs. new Connection items**: "retry count" and "connect timeout" in S3.2 look like the existing "attempts" (5) and "seconds per attempt" (6). Treat them as the same two settings (rename), or add separate ones?
4. **Themes**: brand.yaml has 7 (softPurple, iceBlue, aurora, minimalBlue, minimalYellow, minimalPink, oled) but S3.6 says 5 themes with swatches. Which 5, or keep all 7? Also, each theme is fixed dark or light today: is "dark/light/system" meant to switch between theme variants (needs new light/dark palettes)?
5. **Items not in your list**: Hysteria2/TUIC options, "Show exit IP on Home", quick tile/widget/shortcut buttons, `anti.fallback`, merging "hide from recents" into the screenshot switch. Keep each where I proposed?

## Status after build 0.17.0+31 (what was implemented)

Owner decision (2026-11-24): nothing is deleted, the Settings page is only reorganised. So steps S1 and S2 are done; the 38 new settings of S3 (notifications content, Geo data, dark/light/system, font scale, reset-all, etc.) are NOT built yet.

Decisions taken for the open questions: Q1 Share proxy -> Connection (Advanced). Q2 the row-level Simple / Advanced switch replaces Simple / Full and reuses the key `settings.mode` (`full` is read as Advanced, new writes are `simple` / `advanced`). Q3 retry count and connect timeout are the existing failover attempts / seconds (same keys, no new settings). Q4 all 7 themes stay. Q5 Hysteria2 / TUIC under Cores and protocols (Advanced), Show exit IP under Appearance (Advanced), tile / widget / shortcut as a Quick access block in Connection (Advanced), `anti.fallback` stays unexposed, "hide from recents" does not exist so nothing was merged.

Where things ended up: see `app/lib/features/settings/settings_registry.dart` (rows per group, searchable entries with their stored keys). Not changed on purpose: haptics stay stored in `fab.v1` (shown under Appearance and language), motion stays `adv.motion` (shown there too); the Reset buttons exist where a reset existed (floating-button position, protocols, and the old connection reset split into Routing and DNS / Cores and protocols).
