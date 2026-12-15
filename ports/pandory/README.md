# OpenBOR 6297 for the Pandory DX

This branch (`pandorydx`) ports OpenBOR v6297 (`DCurrent/openbor` tag `v6297`) to the Pandory DX
(RK3128, Cortex-A7, Mali-400, 640x480 screen, SDL 2.0.7).

The first commit on the branch is the user's own port (their changes to the v6297 tree, applied with
`git apply --index`); every later commit is `pandorydx:` work on top of it.

## What changed

* **Build** (`engine/Makefile`, `BUILD_PANDORYDX=1`): the Linaro GCC 6.3.1 toolchain in
  `/opt/pandorydx` (no buildroot path), the SDL 2.0.7 headers from `ports/.cache/sdl207`, links the
  device's own `libSDL2` (no `-Wl,-rpath`, no `SDL2_gfx`). Warnings are printed; `-Werror` is off for
  this build only, because GCC 6.3 reports a few unused variables and labels in upstream code.
* **Audio**: the SDL2 open path is used on the device too (the user's `#if` exclusions left
  `SB_playstart` without a return on Pandory). Opening retries four times (with `AUDIODEV` unset on
  the third), logs an `audio:` line, and the mixer takes the SDL audio lock around its channel table
  (`SB_lock`/`SB_unlock`; the user's `soundmix.c` change called them but nothing defined them).
* **Video**: the user's GLES attributes (Mali speaks GLES2 over EGL). The window's null-pointer check
  before `SDL_GetWindowFlags` is restored (it asserted under SDL on the first mode change). The
  texture is not destroyed twice (the renderer frees it). The SDL2_gfx frame cap is replaced by a
  small Pandory-only pacer (`SDL_GetTicks`/`SDL_Delay`, 200 fps as upstream asks).
* **Fullscreen**: the cabinet has one screen, so fullscreen is the default on Pandory. The windowed
  path is unchanged on the PC.
* **Controls** (`engine/sdl/control.h`): the cabinet layout is a Pandory-only block. Player 1:
  arrows, A-F, Start `1`, Select `I` = Escape. Player 2: PageUp/PageDown/Home/End, K-P, Start `2`,
  Select `9` = Escape. The PC keys are upstream's.
* **Sound rate**: 48000 Hz on Pandory (the user's change), 44100 elsewhere.

## Build

```sh
sh ports/pandory/build.sh --sdk /opt/pandorydx --deps /opt/pandorydx/ports/.cache/openbor-deps
```

It builds in `build/pandory/engine` (the tree stays clean) and stages
`build/pandory/package/pandory/openbor/` and `roms_pandory/scripts/openbor.sh`.

The bundled libraries (libvorbis, libogg, libvpx, libpng16) are not in the Pandory toolchain. The
build uses the ARM builds in `ports/.cache/openbor-deps` (`--deps` to change it). Their provenance is
not recorded in this repository: rebuild them from pinned sources before a release.

## Status

| Check | Result |
|---|---|
| Builds with Linaro GCC 6.3.1 | yes (one warning: unused variable `fpu`, upstream) |
| ELF: Cortex-A7, VFPv4, NEON; no libstdc++; SDL imports all on the device | yes |
| Starts under qemu with SDL dummy video and disk audio, audio opens | yes (25 s, no crash; no game data here) |
| 640x480 picture | not checked on a screen |
| 1280x720 picture | not done (OpenBOR scales through SDL's renderer; no integer-scale setting yet) |
| Button test (every cabinet button through the game's input path) | **not done** |
| Sound on the device | not checked (needs the device log: `audio:` lines in `openbor.log`) |

The user's copy in the zip also tracked a built `engine/OpenBOR` binary. It is not changed here, and
no build output is committed.
