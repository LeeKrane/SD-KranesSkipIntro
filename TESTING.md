# SD-KranesSkipIntro tests

Game 0.8.0b, Linux Proton, UE4SS 4.0.0.

| Case | Result |
|---|---|
| `lua selftest.lua` (skip logic cases) | passed |
| `scripts/build.sh` zip holds the `SD-KranesSkipIntro` mod folder at top level, no `selftest.lua` | passed |
| Throwaway probe, not this mod: `widget.EventKeyDown:Broadcast()` then `widget:RemoveFromParent()` on `PressAnyKeyWidget_C` moved on to the main menu and removed the prompt text (the wait was visible because the probe waited 4 s) | verified with the probe only |
| The mod itself in game, one run | passed |
| `IsInViewport` returned true at the skip (debug log); pressing a key before the delay | not tested |
| `delayMs` 0, mod alone, one run: prompt skipped, no flash seen; other values and repeat runs | partly tested |
| Release zip extracted into `Mods/` and `UE5 Intro.mp4` deleted, one run: no intro, key screen skipped | passed |
| Steam verify restoring the movie | not tested |
| `debug = true` writes `debug:` lines to `UE4SS.log`; `false` writes none | not tested |
| GitHub release workflow | passed |
