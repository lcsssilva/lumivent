# Changelog

All notable changes to Lumivent are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and
the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.3.0] — 2026-12-22

### Added

- Dashboard page, opened first, with cards for CPU, GPU, memory, storage, cooling, lighting and alerts.
- Hardware page with every component, its sensors and device status, and a details page for each.
- History page with the minimum, average and maximum of each sensor over 5 min, 15 min or 1 h.
- Profiles page to save fan curves and lighting settings under a name and apply them in one step.
- Alerts page for temperatures, stopped fans, SSD health and lost devices, with desktop notifications.
- Diagnostics page, with a report that can be copied.
- Light, dark and system theme, chosen in Settings → Preferences → Theme.
- Keyboard shortcuts: Ctrl+1 to Ctrl+9 open the first nine pages, Ctrl+, opens Settings, and Alt+Left goes back from a detail page.
- Keyboard editing of the fan curve, the Fixed speed slider and the LED canvas.
- Simulated mode (`LUMIVENT_BACKEND=fake`) to try the interface on simulated data, with its own configuration folder.

### Changed

- The Monitoring page is now Hardware, and the Fans page is now Cooling, which also shows the hub state and the pump and GPU fan readings.
- Diagnostics has its own page instead of a section of Settings.
- Export and import of the configuration include profiles, and an import asks for confirmation before it replaces anything.
- Text and status colors have more contrast, and old readings are marked with an icon instead of being faded.
- The LED canvas on the Lighting page is much larger in small windows, where the page scrolls.

### Fixed

- A fan group whose temperature source stops answering for more than 5 seconds
  now runs at a safe speed (the Standard curve at 70 °C, never slower than it
  already turns) until the reading returns, instead of keeping its last speed
  indefinitely. The group header shows "No temperature · safe speed".
- Quitting Lumivent no longer stops a fan group: each group keeps the speed its curve gives at the last temperature, never below the Quiet curve, even with Start/Stop on.
- A fan group stopped on purpose (Start/Stop), or one that has not been sent a speed yet, no longer raises a "Fan group stopped" alert.
- SIGTERM and SIGINT quit Lumivent in the same ordered way as the Quit menu item.
- An unreadable `config.json` is kept as `config.json.bad`, and Lumivent starts with defaults and says where the file went, instead of failing or resetting silently.
- A profile whose effect was removed applies the default effect.
- A stopped hardware engine is reported in the interface.
- Diagnostics checks run off the interface frame, so the window stays responsive while they run.
- Keyboard focus is visible on buttons, chips, switches, cards, the fan curve and the LED canvas.
- Profiles written by a newer version of Lumivent are left untouched instead of being overwritten.
- A fan that stopped stays listed instead of disappearing after five minutes.
- In the smallest window every page stays in the sidebar; the device summary scrolls first.
- Explore shows the folder where effects are really kept, also when `XDG_DATA_HOME` is set, and its search hint is no longer cut.

## [1.2.1] — 2026-12-09

### Fixed

- Reopening the window from the tray renders the interface again instead of
  leaving a black window on Wayland: Flutter 3.50 keeps its subsurface on the
  surface GTK destroyed while the window was hidden, and the runner now asks
  the view to lay out again once the window is mapped.
- The tray window item follows the window state after it is presented by a
  second launch, and (on X11) after it is minimized.
- The tray menu now tells the panel when its labels and check state change, so
  Plasma shows "Show window" as soon as the window is hidden instead of keeping
  the label from when it first read the menu.

## [1.2.0] — 2026-12-09

### Added

- AL V2 hub port 0 can hold fans, and the hub ports with fans are found by
  their tachometers. When a fan chain is moved to another port, its lighting
  and speed settings (name, fan count, canvas position, mode, curve and place
  in the merge) move with it, and a notification tells which ports changed.
  Ports without fans stay dark, are hidden in Lighting and are skipped by the
  merge.

### Changed

- Building needs Flutter 3.50 and Dart 3.14. The interface uses the Material
  widgets from `material_ui` (the SDK's `package:flutter/material.dart` is
  deprecated), and the window and tray use `window_manager` 0.7 and
  `tray_manager` 0.9.

### Fixed

- Fans plugged into hub port 0 no longer stay dark (or show a rainbow for an
  instant) while the effect goes to an empty port.

## [1.1.0] — 2026-10-23

### Changed

- The interface is now bilingual: **English (default)** and **Portuguese**.
  Choose **Settings → Preferences → Language** (`English` / `Português`); the
  change applies immediately and is saved in `config.json`. Existing
  installations without a saved language open in English — switch back once in
  Preferences. Numbers follow the selected language (`1,234.5` × `1.234,5`).
- The backup taken before a configuration import is now
  `config.json.before-import` (was `config.json.antes-import`), and driver and
  effect-runtime error details are in English.
- Documentation is now in English. The README is a short overview that links
  to the guides under `guide/` (installation, user guide, configuration and
  troubleshooting), which the package installs in `/usr/share/doc/lumivent/`;
  the `docs/` folder is no longer published or installed by the package.

### Added

- All interface text now lives in typed English/Portuguese catalogs
  (`lib/core/i18n/catalogs/`); device statuses and errors cross the engine as
  typed issues and are translated in the presentation layer.
- Language is part of configuration export/import.
- User guide for every page of the app (`guide/user-guide.md`).
- `test/docs_test.dart`: relative links and anchors in the published Markdown
  files are checked by `flutter test`.

### Fixed

- README: the number of fans per group is set in Lighting, not in Fans.
- The GPU "blocked" hint no longer points to a file outside the repository.
- A configuration import whose write fails is no longer kept in memory, where
  the next saved setting would have written it to disk without notice.
- Turning ARGB off and on again no longer switches the fans to the hub merge
  when automatic hardware effects are on: the fans come back with the selected
  effect, and disabled fan groups stay off.

## [1.0.0] — 2026-10-21

First public release.

### Added

- Monitoring of CPU, GPU, memory, motherboard, AL V2 fans and NVMe SSDs, with a
  5-minute history.
- Fan curves per group of the Lian Li UNI FAN AL V2 hub, with presets, custom
  curves, start/stop, temperature source and configurable response.
- ARGB lighting through a 320×200 canvas, fixed color and hardware modes for
  the fans, motherboard, case, Kingston Fury memory and Gigabyte GPU.
- Built-in effects and import of HTML/Canvas effects (file, folder, ZIP and
  Windows cache), with a compatibility check. Paid effects (subscription or
  purchase) are not imported from the Windows cache.
- "Turn off all ARGB", lights off on suspend/shutdown and a system tray icon.
- Autostart through a `systemd --user` unit.
- Configuration export and import as JSON.
- Diagnostics for udev, drivers, SMBus, the NVMe helper and competing programs.
- Arch Linux package with udev rules, modules, desktop entry, icon, a helper
  with capabilities, documentation and third-party licenses (Inter and
  QuickJS).
- **Configurações → Sobre → Licenças** (Settings → About → Licenses) page with
  the licenses of everything shipped in the app.
- User and contributor documentation.
- CI and release automation producing a `.pkg.tar.zst` package for Arch Linux.
- 498 automated tests.

### Security

- Motherboard and GPU writes go through safety checks that block commands
  capable of leaving the controller in an unrecoverable state.
- The SMART helper is read-only and uses the minimum capabilities required.
- The udev rules use `uaccess` and do not expose the monitors' DDC buses.

[Unreleased]: https://github.com/lcsssilva/lumivent/compare/v1.3.0...HEAD
[1.3.0]: https://github.com/lcsssilva/lumivent/compare/v1.2.1...v1.3.0
[1.2.1]: https://github.com/lcsssilva/lumivent/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/lcsssilva/lumivent/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/lcsssilva/lumivent/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/lcsssilva/lumivent/releases/tag/v1.0.0
