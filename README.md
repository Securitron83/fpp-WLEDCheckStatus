# WLED Check Status for FPP

Makes sure your WLED devices are actually on before the show starts. Put one command at the
top of your show playlist and FPP checks each WLED, turning it on (and fixing a stuck
"live" state) if needed.

## Commands

Available anywhere FPP takes a command (playlists, Command Presets, events, scripts):

| Command | Arguments | What it does |
| --- | --- | --- |
| **WLED - Ensure Power On** | IP Address, Brightness (-1 to leave as-is, or 0–255) | Checks the device and corrects it if needed (see below). |
| **WLED - Turn Off** | IP Address | Turns the device off. |

**Ensure Power On** handles three cases:

- **Off while receiving live data** (the "stuck" case): turns live mode off, turns the device
  on (with the brightness you gave), then turns live mode back on.
- **Off**: turns it on, with the brightness you gave.
- **On but brightness 0**: sets the brightness you gave, or 128 if you left it at -1.

Each request times out after 2 seconds, so an unreachable device never holds up the playlist
for long (about 7 seconds at most for the stuck case).

## Install

In FPP, go to **Content Setup → Plugin Manager**, paste this URL into the box at the bottom,
click **Retrieve Plugin Info**, then **Install**:

```
https://raw.githubusercontent.com/Securitron83/fpp-WLEDCheckStatus/master/pluginInfo.json
```

The plugin is built on the FPP device during install (it installs the compiler and libraries
it needs from apt). Restart fppd when FPP asks, so the commands load.

## Use

1. Add **WLED - Ensure Power On** as the first entry of your show playlist, once per WLED device.
2. Optionally add **WLED - Turn Off** at the end of the show.
3. **Content Setup → WLED Check Status** lets you try both commands on a device from the browser.

Give each WLED a fixed IP (a DHCP reservation on your router) so the commands keep working.

## Requirements

- FPP 9 or newer.
- WLED with its JSON API (any recent version).

## License

[GPL-3.0](LICENSE)
