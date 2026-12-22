# Configuration and data

Where Lumivent keeps its files, how it reads and writes them, and the keys you
can edit by hand.

## Files

| Path | Contents |
|---|---|
| `~/.config/lumivent/config.json` | preferences, lighting, fans, alerts and profiles |
| `~/.config/lumivent/config.json.before-import` | backup taken before an import |
| `~/.config/lumivent/config.json.bad`, `.bad.<n>` | unreadable files, preserved |
| `~/.local/share/lumivent/effects/<id>/` | imported effects |
| `~/.config/systemd/user/lumivent.service` | autostart unit, when enabled |
| `~/.config/lumivent-simulated/` | the same files for [simulated mode](#simulated-mode) |

Paths follow `XDG_CONFIG_HOME` and `XDG_DATA_HOME`. Uninstalling the package
does not delete them.

## Simulated mode

With `LUMIVENT_BACKEND=fake` (see [Environment variables](#environment-variables)),
Lumivent shows simulated data instead of reading the hardware, and nothing in it
touches the real setup:

- its configuration is `~/.config/lumivent-simulated/config.json` (the same
  layout and backups as the real one), so your own `config.json` is never read
  or written;
- imported effects go to `~/.config/lumivent-simulated/effects/`;
- the autostart switch only changes the state shown in the app; no systemd unit
  is created or changed.

## How the configuration file is handled

- **Atomic writes**: the app writes a temporary file and renames it.
- **Tolerant reads**: a missing key, a wrong type or an unknown value falls back
  to the default, so older or hand-edited files still open.
- **Corruption**: a file that is not UTF-8, not JSON, or not an object is renamed
  to `config.json.bad` (or `.bad.<n>`, so no backup is overwritten); the app
  starts with defaults and says where the backup is.
- **Import**: replaces the preferences, lighting, fans, alerts and profiles
  sections in a
  single write, after copying the current file to
  `config.json.before-import`. Files from a newer schema version are refused.
  The import applies immediately, with no restart.

Close the app before editing `config.json` by hand; otherwise the next save
overwrites your changes. For backups, prefer **Configurações → Configuração →
Exportar…** (Settings → Configuration → Export…).

## Preferences

The `preferences` section:

| Key | Type | Default | Description |
|---|---|---|---|
| `closeToTray` | bool | `true` | closing the window only hides it to the tray |
| `temperatureUnit` | `"celsius"` \| `"fahrenheit"` | `"celsius"` | unit shown in the interface |
| `effectsFps` | `15` \| `30` \| `60` | `30` | frame rate of the lighting loop |
| `language` | `"en"` \| `"pt"` | `"en"` | interface language; missing or invalid values fall back to English |
| `themeMode` | `"system"` \| `"light"` \| `"dark"` | `"system"` | interface theme; `system` follows the desktop. Missing or invalid values fall back to `system` |

## Alerts

The `alerts` section (missing or wrongly typed keys fall back to defaults;
limits outside their range are clamped):

| Key | Type | Default | Description |
|---|---|---|---|
| `enabled` | bool | `true` | master switch; off stops evaluation and clears active alerts |
| `notifications` | bool | `true` | desktop notification once when an alert fires |
| `cpu` | object | `{"enabled": true, "celsius": 95}` | CPU temperature limit, 60–110 °C |
| `gpu` | object | `{"enabled": true, "celsius": 105}` | GPU hotspot (junction) limit, 70–125 °C |
| `ssd` | object | `{"enabled": true, "celsius": 75}` | NVMe temperature limit, 50–90 °C |
| `fanAlerts` | bool | `true` | pump, hub fan, GPU fan and safe-speed alerts |
| `deviceAlerts` | bool | `true` | lost-device and stalled-telemetry alerts |
| `ssdHealthAlerts` | bool | `true` | SSD health and NVMe critical-warning alerts |

## Profiles

The `profiles` section holds up to 20 named snapshots. Each entry has an `id`,
a `name` (1–40 characters after trimming, unique ignoring case), a `savedAt`
ISO 8601 date, and the whole `fans` and `lighting` configuration, written in
the same shape as those sections. The section carries `"version": 1`.

Reading is tolerant by profile: one that is not an object, or lacks an `id`, a
valid `name`, a `savedAt` date, `fans` or `lighting`, is not loaded (and logged)
while the others load; repeated ids or names keep the first; profiles beyond
the 20th are not loaded; unknown keys are ignored. Entries that were not loaded
stay in the file. A section from a newer schema version is not read, and nothing
is saved over it. Which profile is "active" is never stored: the page marks
a profile as matching when its fan and lighting behavior equals the current
one.

A profile whose installed effect was removed is applied with the default effect.

Applying a profile changes the behavior only. These fields keep the values the
installation has now: group name and size of every fan group, fans per hub
port, the hub ports with fans, the merge order, and the position of every
device on the canvas. Everything else in the fans and lighting configuration
(curves, temperature source and response, effect and its values, brightness,
hardware modes, per-device mode, color and on/off, and the ARGB and sleep
switches) comes from the profile.

## Environment variables

| Variable | Effect |
|---|---|
| `XDG_CONFIG_HOME`, `XDG_DATA_HOME` | change the data directories |
| `LUMIVENT_FANS_TRACE=1` | prints one line per fan loop cycle to `stderr` |
| `LUMIVENT_LIGHTING_TRACE=1` | prints timings and latencies of the lighting loop |
| `LUMIVENT_NVME_SMART` | alternative path to the SMART helper |
| `LUMIVENT_HTML_EFFECT_WORKER=isolate` | runs HTML effects in an isolate instead of a separate worker process (debugging) |
| `LUMIVENT_BACKEND=fake` | replaces the hardware backend with deterministic simulated data; the top bar shows a "Simulated data" badge and no device is opened. Configuration and imported effects live in `~/.config/lumivent-simulated/`, and the autostart switch changes nothing |
| `LUMIVENT_SCENARIO` | with `LUMIVENT_BACKEND=fake`, selects the scenario: `allConnected`, `noDevices`, `gpuUnavailable`, `coolerDisconnected`, `fanStopped`, `sensorWithoutReading`, `invalidReading`, `telemetryStalled`, `alertsFiring`, `pumpStopped`, `hubFanStopped`, `fanFailsafe`, `ssdWearing`, `ssdFailing`, `deviceLost`, `backendUnavailable`, `rgbCommandFailure`, `fanCommandFailure`, `recoveryAfterReconnect` |
