# cableshot

Get screenshots and photos from a phone, emulator or simulator onto your Mac with one command.

```
cableshot android        # screenshot of the plugged-in Android phone → saved + copied to the clipboard
cableshot ios            # same, from a real iPhone
cableshot sim            # same, from a booted iOS simulator
cableshot emu            # same, from an Android emulator
cableshot android watch  # every screenshot/photo you take ON the phone lands on the Mac by itself
```

Every picture is saved to `~/Pictures/cableshot/` and copied to the clipboard, ready to paste into
Slack, a bug report or a PR.

## Install

```sh
git clone https://github.com/Fulki88/cableshot.git
cd cableshot
./install.sh            # links bin/cableshot into ~/bin (or the folder you pass: ./install.sh ~/.local/bin)
```

Make sure that folder is on your `PATH`. Requirements, per device type:

| Device | Needs |
|---|---|
| Android phone / emulator | `adb` (`brew install android-platform-tools`), USB debugging on |
| iOS simulator | Xcode command line tools (`xcrun simctl`) |
| Real iPhone / iPad | [`pymobiledevice3`](https://github.com/doronz88/pymobiledevice3) (`pipx install pymobiledevice3`), the device unlocked, trusted, and Developer Mode on. On some iOS versions you also need `sudo pymobiledevice3 remote tunneld` running in another terminal |

macOS only (it uses `osascript` for the clipboard and notifications, and `stat -f`).

## Usage

```
cableshot                     show the help (it never takes a picture by accident)
cableshot <target>            screenshot now
cableshot now                 screenshot of the default device
cableshot [target] watch      Android: pull every new screenshot/photo taken on the phone (Ctrl-C to stop)
cableshot [target] last [n]   Android: pull the last n screenshots/photos from the phone
cableshot list                show every device cableshot can see
cableshot open                open the pictures folder
```

**Targets:** `android` / `a`, `emu` / `e`, `sim` / `s`, `ios` / `i`, `ipad`, or any serial, UDID or part
of a device name from `cableshot list` (for example `cableshot fold`).

Without a target, `now`, `watch` and `last` use `CABLESHOT_TARGET` if set, else the real Android phone,
else the only device connected. If several devices match, cableshot lists them and asks you to be more
specific instead of guessing.

**Options and environment:**

| | |
|---|---|
| `-d <dir>` / `CABLESHOT_DIR` | where pictures are saved (default `~/Pictures/cableshot`) |
| `-p` | print only the saved file path(s) on stdout; no clipboard, no notification (for scripts and AI agents) |
| `CABLESHOT_TARGET` | default target, e.g. `export CABLESHOT_TARGET=sim` |
| `CABLESHOT_INTERVAL` | how often `watch` checks the phone, in seconds (default 2) |

`watch` and `last` read the phone's `DCIM/Screenshots`, `Pictures/Screenshots` and `DCIM/Camera`
folders. They are Android-only: iOS offers no way to read the camera roll over USB from a terminal.

## License

MIT
