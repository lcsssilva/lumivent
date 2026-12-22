# User guide

A tour of every page of Lumivent. The interface is available in English (the
default) and Portuguese; choose **Settings → Preferences → Language**
(**Configurações → Preferências → Idioma**) to switch. The change applies at
once and is saved in `config.json`. This guide shows the English and
Portuguese labels where they differ.

- [Features](#features)
- [The window](#the-window)
- [Dashboard](#dashboard)
- [First run](#first-run)
- [Hardware](#hardware)
- [History](#history-histórico)
- [Cooling](#cooling-refrigeração)
- [Lighting](#lighting-iluminação)
- [Profiles](#profiles-perfis)
- [Alerts](#alerts-alertas)
- [Explore](#explore)
- [Diagnostics](#diagnostics-diagnóstico)
- [Settings](#settings-configurações)
- [Accessibility](#accessibility)

## Features

**Hardware**

- CPU: temperature (`k10temp`), clock and load.
- GPU: edge/junction/memory temperatures, load, clock, power, VRAM and fan RPM.
- Memory: usage, total and per-module temperature (`spd5118`).
- Motherboard: temperatures and header RPM via `it87` (read-only).
- AL V2 fans: RPM per group.
- NVMe SSDs: identification from sysfs and the SMART/Health log through the
  read-only `lumivent-nvme-smart` helper.
- 5-minute history (300 samples, one per second) for the charts.

**Cooling (Refrigeração)**

- Four groups (ports) on the AL V2 hub, up to 6 fans per group.
- Quiet, Standard, High and Full presets, custom curves and four user curves.
- Fixed percentage mode, start/stop and fan size (120/140 mm).
- Temperature source: CPU, GPU (edge/junction) or motherboard sensors.
- Normal, Fast or Smooth response (moving average plus asymmetric ramp).
- On exit, each group gets the duty from its own curve at the last
  temperature — the hub cannot run curves by itself.

**Lighting**

- A 320×200 canvas with draggable, resizable device placement.
- Built-in effects (solid color, color cycle, rainbow wave, breathing, scanner
  and more).
- Firmware modes for the fans, motherboard zones, case strip and GPU.
- HTML/Canvas effects imported from `.html` files, folders, `.zip` archives or
  the effect cache of an existing Windows installation. Paid effects
  (subscription or purchase) are never imported.
- Global brightness, per-device fixed color and "turn off all ARGB".
- Lights off on suspend/shutdown through logind (`delay` inhibitor).

**Profiles (Perfis)**

- Saves the current fan curves and lighting settings together under a name
  (up to 20 profiles) and applies them later in one step.
- Applying a profile never changes the physical setup: fans per port, hub
  wiring, group names and sizes, and device positions stay as they are.
- Marks the profiles that match the current settings.

**Alerts (Alertas)**

- Monitors CPU, GPU and SSD temperatures, the AIO pump, hub fan groups, the
  GPU fan, SSD health, devices and telemetry, with per-kind switches.
- Shows active alerts, the session history and the settings on the Alerts
  page; the sidebar shows the active count and the Dashboard has an alerts
  card.
- Sends one desktop notification when an alert fires (marked as simulated with
  the simulated backend).

**System**

- Closing the window hides it to the tray (configurable).
- Autostart through a `systemd --user` unit bound to `graphical-session.target`.
- Export/import of preferences, lighting, fans, alerts and profiles as JSON.
- Simulated mode (`LUMIVENT_BACKEND=fake`) runs the interface on simulated data,
  without touching the hardware or your configuration; see
  [Simulated mode](configuration.md#simulated-mode).
- Diagnostics page (with a copyable report) for udev, `it87`, PIIX4, `spd5118`, the NVMe helper and conflicts
  with OpenRGB, liquidctl, CoolerControl and ckb-next.

## The window

- **Sidebar**: the pages and, at the bottom, a summary of the detected
  devices (AL V2 hub, ITE 5702, memory, GPU). The Alerts entry shows the
  number of active alerts; the dot color shows the device state, and hovering
  it shows the reason.
- **Top bar**: CPU (`Tctl`) and GPU (edge) temperatures, the **ARGB** button
  (turns every LED on or off at once) and a shortcut to **Configurações**
  (Settings).
- **Tray**: with **Manter na bandeja ao fechar** (Keep in the system tray when
  closing) enabled, closing the window only hides it. The tray menu has
  show/hide window, **Desligar todos os ARGB** (Turn off all ARGB) and **Sair**
  (Quit). Fan curves and effects keep running while the window is hidden.
- **Theme**: **Configurações → Preferências → Tema** (Settings → Preferences →
  Theme) chooses **System** (default; follows the desktop), **Light** or
  **Dark**. The change applies at once to every page.

**Keyboard shortcuts**

- **Ctrl+1** to **Ctrl+9** open the first nine pages in sidebar order:
  Dashboard, Hardware, History, Lighting, Cooling, Profiles, Alerts,
  Diagnostics and Explore.
- **Ctrl+,** opens Settings.
- **Alt+Left** goes from a detail page back to its list.
- The sidebar tooltips show the shortcut of each page.

Device states shown throughout the app:

| Label | Meaning |
|---|---|
| Conectado (connected) | open and responding |
| Não encontrado (not found) | not present (unplugged or a different model) |
| Sem permissão (no permission) | present, but the udev rule has not granted access to the session yet |
| Indisponível (unavailable) | stopped responding; the app retries every 5 s |
| Bloqueado (blocked) | refused by a safety check (e.g. a different GPU subsystem ID) |
| Sem suporte (unsupported) | model or firmware not supported |
| Erro (error) | unexpected failure; the device card shows the details |

## Dashboard

The Dashboard is the page the app opens on. It has a status strip with
**Sensors** and **Devices**, then one card per part of the machine: **CPU**,
**GPU**, **Memory**, **Storage**, **Cooling**, **Lighting** and **Alerts**.
Clicking a card opens its page: the first four open that component on the
Hardware page, the others open Cooling, Lighting and Alerts.

## First run

1. Open **Diagnóstico → Permissões e drivers** (Diagnostics → Permissions and
   drivers) and check that every item is green. If a device shows "Sem
   permissão", log out and back in (or replug the device).
2. In **Diagnóstico → Dispositivos** (Diagnostics → Devices), check whether a competing
   program (OpenRGB, liquidctl, CoolerControl, ckb-next) was detected. Close it
   before using lighting and fans: two programs on the same device fight over
   it. Lumivent only warns; it never kills processes.
3. In **Iluminação** (Lighting), set how many fans each group has — see
   [Fans per group](#fans-per-group).
4. In **Refrigeração** (Cooling), pick a curve for each group. Lighting lists only the hub
   ports where fans spin — see [Hub ports](#hub-ports).
5. In **Configurações → Inicialização** (Settings → Startup), enable **Iniciar
   com o sistema** (Start at login) if you want the app always running.

## Hardware

The Hardware page lists every component the app knows: CPU, GPU,
motherboard, memory, storage and the fan hub. Each row shows the component,
its model when the app can read one, two separate statuses and a short list of
what it can do. Click a row to open the component.

- **Sensors** says whether the component is being read: *Ao vivo* (live),
  *Sem leitura* (no reading), *Desatualizado* (stale) or *Aguardando*
  (waiting for the first reading).
- **Dispositivo** (device) is the state of the RGB or fan device that belongs to
  the component: connected, not found, no permission, and so on, with what to
  do about it. A failed RGB device never hides the sensors of the same
  component, and the other way around.
- Programs that compete for the devices (OpenRGB, for example) are listed at
  the top of the page.

Sensors are read every second; charts cover the last 5 minutes, with the
minimum and maximum of the period. Each component page shows its status and
capabilities, then its sensors, then the lighting output of its devices
(available, unavailable, or unsupported; whether the current colors were
written is shown in Lighting):

| Component | Shows |
|---|---|
| CPU | `Tctl`, `CCD 1`, average clock and load |
| GPU | junction, edge and memory temperatures, clock, power, VRAM and fan RPM |
| Memória (memory) | total usage and the temperature of each module |
| Placa-mãe (motherboard) | motherboard temperatures and header RPM (read-only) |
| Hub de fans (fan hub) | RPM of each AL V2 hub group |
| Armazenamento (storage) | NVMe SSDs: model, firmware, life remaining, temperature, data written and power-on hours |

- "parado (zero-fan)" means the GPU stopped its fan at low temperature, which is
  normal. "parado (GPU quente!)" means the fan is stopped while the GPU is hot.
- SSD SMART data refreshes every minute. **Detalhes** (details) opens the full
  SMART/Health log.
- "Sem sensores da placa-mãe" (no motherboard sensors) means `it87` is not
  loaded. "SMART indisponível" (SMART unavailable) means the helper is missing
  or lacks its capabilities.


## History (Histórico)

The History page shows how each sensor behaved over the last 5 min, 15 min or
1 h (choose the **Period**, at the top). Sensors are
grouped by component like in Hardware. For each one it shows the current
value and the minimum, average, and maximum of the period, with a chart: the
shaded band goes from the minimum to the maximum of each 10 seconds, and the
line is the average. Time with no reading (for example while the app could not
read the sensors) stays blank instead of being joined.

The history is kept only in memory: it covers up to the last hour since the
app started, starts again empty each time, and nothing is saved to disk.
Sensors that have no reading in the chosen period are not listed. Temperatures
follow the unit chosen in Settings.

## Cooling (Refrigeração)

The app runs the curve every second; the hub cannot run curves by itself.

**Hub state.** When the AL V2 hub is known to be unusable (not found, no
permission, blocked, or it stopped answering), a banner at the top names its
status and what to do about it, and the curve, presets, group options and fan
size are turned off: they only matter while the hub can receive speeds. They
stay on while the app has not yet checked the hub, and whenever the hub answers
or the last scan says it can set the speed, so an outdated scan never locks a
working hub. The group name is a plain setting and stays editable.

**Old readings.** When the sensors stop updating, a note says so and the last
temperatures and RPM stay readable, marked with a clock icon.

**Pick a group.** Each tile at the top shows the group name, fan size and
current RPM ("sem fan" when the group has never spun). Click a tile to edit it.
The hub groups are numbered 0 to 3; a group without a name is called
`Group 0` to `Group 3`. The group header has:

- **Nome do grupo** (group name), up to 24 characters; it is also used in
  Lighting;
- **120 mm / 140 mm**, which sets the maximum RPM used to convert percent to RPM;
- **RPM atual** (current RPM), **Duty** and **Alvo** (target);
- warnings "Sem temperatura" (the chosen source has no reading; the group keeps
  its speed for 5 seconds), "Sem temperatura · velocidade segura" (still no
  reading after that, so the group runs at the safe speed, the Standard curve
  at 70 °C, or faster if it already was) and "Hub indisponível" (hub
  unavailable);
- a notice, plus a warning icon on the group tile, when the group runs at the
  safe speed because its temperature source stopped reporting.

An RPM that the sensor reported with an implausible value is shown as
"inválido" (invalid), never as a number.

**Speed curve (Curva de velocidade).**

| Preset | Behavior |
|---|---|
| Quiet, Standard, High, Full | factory curves; editing a point turns the curve into **Personalizado** (custom) |
| Fixo (fixed) | a single speed; drag the point up or down, or use the **Fixed speed** slider below the chart (the arrow keys change it by 1 %) |
| Usuário 1–4 (user 1–4) | four curves of your own, saved per group; edits stay in that slot |
| Personalizado (custom) | a curve edited from a factory preset |

In the editor: drag a point to change temperature and speed, **double-click**
to add a point (up to 8) and **right-click** to remove one. The thin line shows
the last minute (temperature × RPM) and the marker shows the current
temperature and duty.

**Keyboard.** Tab moves focus into the chart and selects its first point. Tab
and Shift+Tab select the next and previous point, and the arrow keys move the
selected point by 1 (Shift: 5). Insert or + adds a point and Delete or
Backspace removes it. In Fixed mode, the arrow keys up and down move the speed
(Shift: 5). Combinations with Ctrl, Alt or Meta are left to the app shortcuts.

**Group options (Opções do grupo).**

- **Start/Stop**: stops the fans below the temperature of the first point.
- **Fonte de temperatura** (temperature source): CPU (`Tctl`), GPU (junction or
  edge) or a motherboard sensor (System 1/2, PCH, CPU socket, VRM, PCIEX16,
  PCIEX4). Use CPU/GPU for radiators and motherboard temperatures for case fans.
  Motherboard sensors are offered only while they report a value (on a board
  whose sensor names were not verified, they never do). A source that is
  selected but has no reading is marked "sem leitura" (no reading).
- **Resposta à temperatura** (temperature response):

  | Response | Average | Ramp up | Ramp down |
  |---|---|---|---|
  | Rápida (fast) | none | immediate | immediate |
  | Normal | 4 s | up to 15 %/s | up to 3 %/s |
  | Suave (smooth) | 10 s | up to 5 %/s | up to 1 %/s |

  When the average differs from the instant reading, the header shows both
  ("CPU Tctl 61 °C (agora 68 °C)").

**Aplicar curva "…" a todos** (Apply curve "…" to all) copies preset, points,
start/stop, source and response from the current group to the others.

When the app exits, each group receives the duty from its own curve at the last
temperature, never below the Quiet curve, and stays there until the app runs
again.

**Outras fans e bomba (somente leitura)** (other fans and pump, read-only).
Lists what Lumivent only reads: the AIO pump on `CPU_FAN` (only on the
motherboard whose sensor names were verified), the other motherboard fan
headers that have turned, and the GPU fan. There is no control here and no
radiator or liquid temperature, because there is no source for them. "parada"
(stopped) is 0 RPM, "sem leitura" (no reading) means the sensor stopped
answering, and "inválido" (invalid) means the value was implausible. A GPU fan
at 0 RPM with a cool GPU is "parado (zero-fan)", which is normal.

## Lighting (Iluminação)

**Global controls.**

- **Brilho** (brightness) scales every device.
- **Apagar ao suspender ou desligar** (Turn off when suspending or shutting
  down) turns
  the LEDs off before the system sleeps or powers off, and back on at resume.
- **Usar os efeitos do próprio hardware quando possível** (Use the hardware
  effects when possible): when the canvas effect has a firmware equivalent
  (fans and motherboard), the device animates it by itself, with smoother
  motion, and is tagged "Hardware (auto)". The phase between devices may not
  match exactly. Without it, fans receive about 2 frames per second so their RPM
  does not fluctuate.
- **ARGB** in the top bar turns every LED off; a yellow banner stays visible
  until you press **Ligar** (turn on).

**Devices and modes.** The **Dispositivos** strip lists the fan groups 0–3
(shown as `Fans · Group 0` to `Fans · Group 3` until you name them in Cooling),
**Gabinete** (case), **Placa-mãe** (motherboard), **Memória 1/2** (memory) and
**Placa de vídeo** (GPU). Each entry has an on/off switch and a mode:

| Mode | Who decides the color | Available on |
|---|---|---|
| Canvas | the global effect, sampled at each LED position | all devices |
| Hardware | the device's firmware modes | fans, motherboard, GPU |
| Cor fixa (Solid color) | one color from the picker | all devices |

The right-hand panel changes with the selected device's mode.

**Preview, settings and what the devices got.** The screen keeps four things
apart:

- **Prévia** (preview) is the 320×200 canvas. It only draws what the effect and
  your settings describe; it works with no device connected and says nothing
  about the hardware.
- The panels edit the saved **settings**. A device turned off by its switch or
  by the ARGB button shows **Desligado nas configurações** (off in the
  settings): that is on purpose, not a failure.
- Each device in the strip shows what the app did with the current settings:
  **Aplicando…** (applying) until the system accepts a write of them,
  **Enviado** (sent) afterwards, or **Indisponível** (unavailable) with the
  reason (hover the dot or select the device to read it). Changing a setting
  puts the affected devices back to applying until they are written again.
- **Enviado does not mean confirmed.** It means the operating system accepted
  the write (or the device already showed that color). None of the devices
  (fans hub, motherboard, memory, GPU) reports back what its LEDs show, so the
  app cannot confirm it; if a device looks wrong while it says sent, the
  device ignored the command.

**Canvas.** The preview shows the effect behind the devices in Canvas or
fixed-color mode. Drag a device to move it and drag its corner to resize it.
The GPU has no addressable LEDs: its rectangle is the area whose average color
it shows. Devices in Hardware mode or turned off are not drawn.

**Keyboard.** Select a device in the strip or on the canvas, then move focus to
the preview (click it or press Tab). The arrow keys move the selected device by
one canvas pixel (Shift: 10), and Ctrl with an arrow key resizes it from its
bottom-right corner. Alt and Meta combinations are left to the app shortcuts.

Below the canvas, **Biblioteca de efeitos** (effect library) lists the built-in
effects and the HTML effects imported in [Explore](#explore). The **Efeito**
(effect) panel shows the controls of the selected effect; for HTML effects it
also shows the real frame rate and frame time.

**Hardware mode on fans.** Choose **Fan inteira** (Whole fan) or
**Interno + externo** (Inner + outer), then mode, speed, brightness,
direction and colors. **Identificar** (Identify) blinks the group so you can
tell which port is which. **Merge entre grupos** (Merge between groups) runs one
effect across all groups in sequence; use **Ordem do merge** (merge order) to
follow the physical path of your fans.

### Hub ports

The AL V2 hub reports one RPM per port and nothing else, so Lumivent finds the
fans by their tachometers. Lighting lists only the hub groups (ports) with
fans; an empty port stays dark and the merge skips it.

When fans start spinning on a port that had none, Lumivent shows a
notification. If at the same time another port went silent while it was being
driven, the chain was moved: its name, fan count, canvas position, lighting
mode and speed curve move to the new port. If more than one port went silent,
the new port starts with its own settings and the notification asks you to
check them. A fan stopped on purpose by its curve (start/stop) is never taken
for a moved chain.

### Fans per group

The **Fans in the group** (0–6) control lives in the Hardware panel of each
fan group in Lighting. The count applies to every mode: it defines how many
LEDs the group has on the canvas. To change it for a group in Canvas mode,
switch the group to Hardware, adjust the count and switch back.

### Motherboard and GPU

**Hardware mode on the motherboard and GPU.** The motherboard has mode, color,
speed and brightness per zone (IO Shield 1 and 2, CPU LED). The GPU has mode,
speed and brightness (1–10) and up to 8 colors; the app only sends colors after
confirming the board's subsystem ID, and the GPU is marked unavailable if that
read fails.

When the app exits, the LEDs stay as they were.

## Profiles (Perfis)

A profile is a named snapshot of the fan curves and the lighting settings. The
**Perfis** page lists them with the date each was saved and marks the ones that
match the current settings (**Igual às configurações atuais**, Matches current
settings). Nothing is
stored as "the active profile": change a fan curve or a color afterwards and no
profile matches any more.

With no profile saved, the page explains how to start: set the fans and the
lighting the way you like, then choose **Salvar configurações atuais…**
(**Save current settings…** in English) and type a name. A name has 1 to 40
characters and cannot repeat another profile's name, ignoring case; the dialog
shows the problem under the field and keeps **Salvar** disabled until the name
is valid. At 20 profiles the button is disabled until you delete one.

Each profile has these actions, each with a tooltip:

| Action | What it does |
|---|---|
| **Aplicar** (Apply) | Asks for confirmation, then replaces the fan curves and the lighting settings with the profile's. |
| Update with current settings | Asks for confirmation, then makes the profile hold what the fans and lighting are set to now. |
| Rename | Changes the name, with the same checks as saving. |
| Delete | Asks for confirmation, then removes the profile. The current settings do not change. |

**What a profile changes and what it keeps.** A profile holds the fan curves
(preset, points, start/stop, temperature source and response of every group)
and the lighting behavior (effect and its values, brightness, hardware modes,
per-device mode, color and on/off, and the ARGB and sleep switches). It does
not hold alerts, language, theme or other preferences. Applying a profile
keeps what describes your machine: group names and sizes, fans per hub port,
which ports have fans, the merge order and the position of each device on the
canvas. If the app moves your fan settings to another hub port (see
[Cooling](#cooling-refrigeração)), the saved profiles move with them, so an
older profile does not put a curve on the wrong fans. If saving the applied
settings fails, the usual "could not save" notification appears.

Profiles are part of the configuration file: **Configurações → Configuração →
Exportar…** (Settings → Configuration → Export…) writes them to the JSON file,
and **Importar…** (Import…) restores them with the rest of the configuration.

## Alerts (Alertas)

The Alerts page shows **Alertas ativos** (active alerts), **Esta sessão**
(this session) and **Configurações de alertas** (alert settings). The sidebar
entry shows how many alerts are active, and the Dashboard alerts card lists up
to three kinds with a count of the rest.

**What is watched**

| Alert | Severity | Fires after | Notes |
|---|---|---|---|
| CPU temperature high | critical | 30 s | CPU `Tctl` at or above the CPU limit |
| GPU hotspot temperature high | critical | 30 s | GPU junction at or above the GPU limit |
| SSD temperature high | warning | 30 s | NVMe temperature at or above the SSD limit |
| Pump stopped | critical | 10 s | AIO pump reads 0 rpm after it was turning |
| Fan group stopped | warning | 10 s | hub group reads 0 rpm while the fan loop drives it |
| GPU fan stopped while hot | critical | 10 s | GPU fan reads 0 rpm with a hot junction |
| Fan group on safe speed | warning | 5 s | the fan loop is on its safe speed because its temperature source was lost |
| SSD health: caution / poor | warning / critical | immediate | SMART remaining life 10 % or less / none |
| SSD critical warning | critical | immediate | NVMe SMART critical-warning bits |
| Device lost | warning | 5 s | a device connected in this session stops responding |
| Sensor readings stalled | warning | immediate | telemetry stops updating; other alerts pause until it resumes |

A temperature alert clears only after the reading stays 3 °C below its limit
for 5 seconds, so a value hovering around the limit does not flap. A cleared
alert moves to **Esta sessão** with when it started and cleared; that history
keeps the last 100 alerts for the current run and is not saved.

Each active alert shows its severity, detail, start time and **Abrir** (Open)
to go to the component or the cooling/hardware page that explains it. When a
new alert starts, the app shows one desktop notification (through the
freedesktop notification service) even while the window is hidden; a missing
notification service is ignored after one log line.

**Alert settings**

- **Alertas** (master switch): off stops watching, clears active alerts to the
  session history and sends nothing.
- **Notificações da área de trabalho** (desktop notifications): sends one
  notification when an alert starts; alerts still appear on the page if this
  is off.
- **Limite de temperatura da CPU**, **Limite do hotspot da GPU** and
  **Limite de temperatura do SSD**: each limit steps in whole degrees of your
  temperature unit. Defaults: 95 °C CPU (60–110 °C), 105 °C GPU (70–125 °C),
  75 °C SSD (50–90 °C). Each limit has its own on/off switch.
- **Alertas de fans e bomba** (Fan and pump alerts), **Alertas de
  dispositivos** (device alerts) and **Alertas de saúde do SSD** (SSD health
  alerts): group switches matching the table above.

With `LUMIVENT_BACKEND=fake`, notifications are prefixed with "Simulated
data"/"Dados simulados". The `alertsFiring` scenario makes the temperature
and GPU fan alerts fire; `pumpStopped` (pump), `hubFanStopped` (hub fan),
`fanFailsafe` (fan failsafe), `ssdWearing` (SSD health caution), `ssdFailing`
(SSD health bad and critical warning), and `deviceLost` (GPU lost after 5
seconds) make the others fire.

## Explore

The local library of imported HTML/Canvas effects.

| Button | Accepts |
|---|---|
| **Importar efeito…** (import effect) | one or more `.html`/`.htm` or `.zip` files |
| **Pasta…** (folder) | a folder with one or more effects (`effect.html`) |
| **Importar do Windows…** (import from Windows) | the effects folder (or its `cache` folder) of a Windows installation already on this machine |

A message summarizes what was imported. Paid effects are never imported. Files
go to `~/.local/share/lumivent/effects/` (in simulated mode,
`~/.config/lumivent-simulated/effects/`).

Search by name, author or tag, and filter by compatibility (**Compatíveis**,
**Parciais**, **Não suportados** — compatible, partial, unsupported), category
and author. "Partial" means the effect uses browser features Lumivent does not
implement: it runs but may look different. Unsupported effects cannot be
applied. **Aplicar** (apply) puts the effect on the canvas; tune it in Lighting.
**Remover da biblioteca** (remove from library) deletes the files; if the effect
was in use, it is replaced by the default effect.

Only import effects from sources you trust: an effect runs JavaScript inside the
app's QuickJS runtime.

## Diagnostics (Diagnóstico)

| Card | Contents |
|---|---|
| Backend | whether the data comes from the real hardware or is simulated, and whether the telemetry is live or stale. **Copiar relatório** (copy report) puts everything on this page in the clipboard as plain text, ready for a bug report |
| Dispositivos (devices) | state of each device, **Detectar novamente** (detect again) and competing-program warnings |
| Permissões e drivers (permissions and drivers) | checks for udev rules, `it87`, SMBus/PIIX4, `spd5118` and the NVMe helper |
| Verificações do motor (engine checks) | hub RPM and ARGB synchronization and the frame rate of the lighting loops |

## Settings (Configurações)

| Card | Contents |
|---|---|
| Inicialização (Startup) | **Iniciar com o sistema** (Start at login): a `systemd --user` unit that starts minimized in the tray. If the unit points to another executable, turn it off and on again |
| Preferências (Preferences) | language (**English** / **Português**, applies immediately), **Theme** (**System**, the default, follows the desktop; **Light**; **Dark**), **Keep in the system tray when closing**, temperature unit (°C/°F) and effect frames per second (15, 30 or 60) |
| Configuração (Configuration) | **Exportar…** / **Importar…** (Export… / Import…) preferences, lighting, fans, alerts and profiles as JSON — see [Configuration and data](configuration.md) |
| Sobre (about) | version, license and **Licenças…** (licenses of every bundled dependency) |

## Accessibility

- Controls are standard widgets: **Tab** to move, **Space/Enter** to
  activate, tooltips on hover. The [keyboard shortcuts](#the-window) open
  every page.
- Device state never relies on color alone: cards and tooltips also show the
  state as text.
- The fan curve, the Fixed speed slider and the LED canvas can be edited from
  the keyboard (see [Cooling](#cooling-refrigeração) and
  [Lighting](#lighting-iluminação)). Dragging, double-click and right-click do
  the same with a mouse. Factory presets and saved user curves can be selected
  without dragging points.
