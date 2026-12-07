# SD-KranesSkipIntro

![SurrounDead main menu reached without the Press any key screen](showcase.jpg)

UE4SS Lua mod for SurrounDead that skips the "Press any key" screen. Source in `mods/SD-KranesSkipIntro`.

## Requirements

SurrounDead 0.8.0b and UE4SS 4.0.0. Stable UE4SS v3.0.1 crashes on 0.8, and mods built for 0.7.1g crash too.
## What it does

- Skip: once the "Press any key" widget (`PressAnyKeyWidget_C`) appears, the mod waits `delayMs`, then sends the key event and removes the widget, so the game moves on to the main menu (worked in one in-game run).

## Install

1. Unzip the release archive into `SurrounDead/Binaries/Win64/ue4ss/Mods/`. It contains the `SD-KranesSkipIntro` folder.
2. Optional, to skip the Unreal Engine intro video too: delete `SurrounDead/Content/Movies/UE5 Intro.mp4`.

Deleting `enabled.txt` turns the mod off. To restore the video, use Steam, right-click the game, Properties, Installed Files, Verify integrity of game files. A game update may also restore it.

## Settings

`Scripts/config.lua`. Restart the game after a change.

| Setting | Default | Meaning |
|---|---|---|
| `skipPressAnyKey` | `true` | Skip the "Press any key" screen |
| `delayMs` | `0` | Wait in milliseconds after the screen appears before skipping. Worked in one in-game run; raise it if the skip ever fails |
| `debug` | `false` | Log every step to `UE4SS.log` with the prefix `[SD-KranesSkipIntro] debug:`. Turn on only when reporting a problem. |

## Status

The skip logic is checked by `selftest.lua`. The mod worked in game in one run. Tested on Linux Proton only. Not tested on Windows. See `TESTING.md` for what is and is not tested.

## Tests

Run `lua selftest.lua` inside `mods/SD-KranesSkipIntro/Scripts`.

## License

MIT, see `LICENSE`.
