# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`cableshot` is a single macOS command-line tool that takes screenshots from a plugged-in Android phone,
Android emulator, booted iOS simulator or real iPhone/iPad, saves them to `~/Pictures/cableshot/` and
copies them to the clipboard. For Android it can also pull (`last`) or continuously mirror (`watch`)
pictures taken on the phone itself. See `README.md` for the user-facing usage.

The whole tool is `bin/cableshot` (a zsh script). `install.sh` is a POSIX `sh` script that only
symlinks it into a folder on `PATH` (default `~/bin`).

## Commands

There is no build step, test suite or linter.

```sh
zsh -n bin/cableshot          # syntax check (shellcheck does not understand zsh)
sh -n install.sh
./bin/cableshot               # run from the checkout (no args = help)
./bin/cableshot list          # see which devices it detects
./install.sh [dir]          # symlink into ~/bin or [dir]
```

Verifying a real change needs the matching device/emulator/simulator connected; `cableshot list` is the
quickest way to exercise the discovery code without taking a picture.

## Architecture of `bin/cableshot`

- **Help text is the header comment.** `usage()` prints lines 2–21 of the script itself
  (`sed -n '2,21p' "$SELF"`). When editing the header comment, keep the help inside that line range
  (or update the range), and keep it in sync with `README.md`.
- **Discovery → rows.** `android_rows`, `sim_rows` and `ios_rows` each print one line per device as
  `kind<TAB>id<TAB>name`, with kind one of `android`, `emu`, `sim`, `ios`. Each source silently
  returns nothing if its tool (`adb`, `xcrun simctl`, `xcrun devicectl`) is missing, so cableshot works
  with only some toolchains installed. `ios_rows` parses `devicectl` JSON with the system
  `/usr/bin/python3`.
- **`pick` resolves the target** from those rows into the globals `KIND`, `ID`, `NAME`: an alias
  (`a`/`e`/`s`/`i`/`ipad`), else a case-insensitive substring of any row (serial, UDID, name). With no
  target it uses `CABLESHOT_TARGET`, else the real Android phone, else all devices. It never guesses:
  zero or multiple matches is an error listing the candidates.
- **Argument parsing:** `list`, `open`, `help` are handled before device selection; otherwise the
  first word is a target unless it is `now`/`watch`/`last`, and the command defaults to `now`.
- **Per-kind capture** lives in `screenshot()`: `adb exec-out screencap` for Android/emulator,
  `xcrun simctl io … screenshot` for simulators, `pymobiledevice3 developer dvt screenshot` (with a
  `--tunnel` fallback for newer iOS) for real iOS devices.
- **`last` / `watch` are Android-only** (`android_only` guard): they list `PHONE_DIRS` on the device
  with `adb shell ls -t`, and `pull_one` skips files already present locally (dedupe is by filename).
  `watch` snapshots the existing files first so only new ones are pulled, then polls every
  `CABLESHOT_INTERVAL` seconds and survives the phone being unplugged.
- **`-p` (path only) is the agent/script interface:** stdout carries only saved file paths, one per
  line, with no clipboard or notification side effects; status text goes to stderr. Keep it that way
  when adding commands: coding agents on this machine are told to take every device screenshot with
  `cableshot -p` and to extend this script when it lacks something.
- **macOS-specific pieces:** clipboard and notifications via `osascript`, file size via `stat -f %z`,
  `open` for the folder. Keep these in mind if portability ever comes up.

## Conventions

- zsh idioms are used throughout (`${(f)…}` line splitting, `${(M)rows:#pattern}` filtering,
  `${var:l}`, `${path:t}`); `set -u` is on, so guard optional variables with `${var:-}`.
- Errors go through `die` (stderr, exit 1) with a hint on how to fix the setup.
- `.gitignore` excludes `*.png` / `*.jpg` so test screenshots are never committed.
