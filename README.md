# Fanusshell

**English** · [Türkçe](README.tr.md)

A Material You Hyprland setup for Arch-based distributions, written in Lua, with no top bar. The whole
interface is Quickshell with frosted glass; no wofi or rofi. The UI comes in English and Turkish.

## Requirements

- Arch Linux or a distribution based on it. Tested on CachyOS.
- Hyprland >= 0.55 (Lua config). Tested with 0.57.2.
- Everything is in the official repositories, except the `ttf-rubik-vf` font and
  `linux-wallpaperengine` (optional), which are in the AUR.

**1. Required:**

```bash
sudo pacman -S --needed hyprland quickshell hyprlock hypridle matugen awww rsync git jq ttf-material-symbols-variable qt6-imageformats
```

The interface font is Rubik (AUR; use your AUR helper). Without it another font is used.

```bash
yay -S ttf-rubik-vf
```

**2. Used by the keybinds** (swap the apps in `hypr/keybinds.lua` if you use others):

```bash
sudo pacman -S --needed kitty firefox nautilus code grim slurp wl-clipboard cliphist brightnessctl playerctl wireplumber libnotify
```

**3. For the Wi-Fi, Bluetooth, battery and power profile controls:**

```bash
sudo pacman -S --needed networkmanager bluez upower power-profiles-daemon
```

If Wi-Fi and Bluetooth are not already running (skip NetworkManager if something else
manages your network):

```bash
sudo systemctl enable --now NetworkManager bluetooth
```

**4. Optional:**

| Package | For |
|---|---|
| `hyprsunset` | night light |
| `wf-recorder` | screen recording |
| `polkit-gnome` | password prompts from apps |
| `gnome-keyring` | saved passwords of apps |
| `sddm` | the login screen theme |
| `linux-wallpaperengine` (AUR) | Wallpaper Engine scenes |

## Install

```bash
git clone https://github.com/YagizEfeYavuz/Fanusshell.git ~/Fanusshell
```

```bash
~/Fanusshell/scripts/install.sh
```

The installer checks the config and backs up your current one before copying anything.

Then:

1. **Log out and log back into Hyprland** once, so the background programs (idle lock,
   clipboard history, night light) start.
2. Pick a wallpaper; the colours come from it: `~/.local/bin/fanusshell wallpaper <picture>`
3. To type just `fanusshell`, `~/.local/bin` must be in your `PATH`.

**Keyboard layout:** the first install keeps the layout already in your `input.lua`, or takes
the system's (`localectl`), and asks you to confirm when run in a terminal. It is stored in
`~/.config/hypr/keyboard.lua`; later installs leave that file alone.

**Update:**

```bash
cd ~/Fanusshell && git pull && scripts/install.sh
```

**Go back** to how it was before Fanusshell:

```bash
~/Fanusshell/scripts/restore.sh original
```

If you move the repo afterwards, run `install.sh` again from the new place
(`~/.local/bin/fanusshell` points into the repo).

## Language

The interface follows the system language: Turkish for `tr_*`, English otherwise. To choose:

```bash
fanusshell lang en     # tr | en | auto
```

The shell switches at once. For the login screen, run `fanusshell sddm install` again.
Code comments are in Turkish.

## Layout

```
hypr/hyprland.lua ─ require ─> env, monitors, input, keybinds,
                               appearance (─> colors.lua), animations,
                               rules, autostart, user (if present)
autostart.lua ─> qs -c fanusshell ─> quickshell/fanusshell/shell.qml ─> modules/*
keybinds.lua  ─> qs ipc -c fanusshell call <launcher|corner|powermenu|settings> toggle ─> IpcHandler
wallpaper.sh  ─> awww (image) + matugen (colours) ─┬─> colors.lua           (Hyprland)
                                                   ├─> colors.json          (Theme.qml)
                                                   └─> hyprlock-colors.conf (hyprlock)
```

| File | Purpose |
|---|---|
| `hypr/env.lua` | Environment variables |
| `hypr/monitors.lua` | Monitor rules |
| `hypr/input.lua` | Keyboard, touchpad, gestures |
| `hypr/keybinds.lua` | Keybinds and app names |
| `hypr/appearance.lua` | Gaps, corners, shadow, blur, colour |
| `hypr/animations.lua` | Spring and bezier curves |
| `hypr/rules.lua` | Window and layer rules |
| `hypr/autostart.lua` | Programs started with the session |
| `hypr/hyprlock.conf`, `hypridle.conf` | Fallback lock and idle handling |
| `hypr/matugen/` | Colour templates |
| `sddm/fanusshell/` | Login screen theme (installed by `scripts/sddm.sh`) |
| `quickshell/fanusshell/theme/Theme.qml` | Colour palette (updates live) |
| `quickshell/fanusshell/services/I18n.qml` | Interface language |
| `quickshell/fanusshell/modules/launcher/` | App launcher, task view, shortcut guide |
| `quickshell/fanusshell/modules/quick/` | Quick settings, media, notification list |
| `quickshell/fanusshell/modules/notifications/` | Notification popups (server in `services/Notifs.qml`) |
| `quickshell/fanusshell/lock.qml`, `modules/lock/` | Animated lock screen (`scripts/lock.sh`) |
| `quickshell/fanusshell/modules/clipboard/` | Clipboard history |
| `quickshell/fanusshell/modules/osd/` | Volume / brightness indicator |
| `quickshell/fanusshell/modules/dock/` | Bottom dock |
| `quickshell/fanusshell/modules/desktop/` | Desktop widgets |
| `quickshell/fanusshell/modules/settings/` | Settings window |
| `quickshell/fanusshell/modules/powermenu/` | Power menu |

Do not create `~/.config/quickshell/shell.qml`: Quickshell would then ignore the
subfolders, `fanusshell` included.

## Notes on the Lua config

- Hyprland runs `hyprland.lua` directly; there is no generator or bridge.
- `exec-once` is replaced by `hl.on("hyprland.start", ...)`.
- `hyprctl dispatch` also takes a Lua expression: `hyprctl dispatch 'hl.dsp.exit()'`.
- API list: `/usr/share/hypr/stubs/hl.meta.lua`
- Check a config: `Hyprland --verify-config -c hypr/hyprland.lua`

## Commands

| Command | What it does |
|---|---|
| `fanusshell install` | repo → `~/.config` (checks and backs up first) |
| `fanusshell sync` | `~/.config` → repo |
| `fanusshell backup --list` | list backups |
| `fanusshell restore` | go back to the latest backup |
| `fanusshell restore 2026-12-13_18-30-00` | go back to a given backup |
| `fanusshell restore original` | go back to how it was before Fanusshell |
| `fanusshell wallpaper <file\|random>` | wallpaper and theme |
| `fanusshell menu` | power menu |
| `fanusshell lock [test\|preview]` | animated lock screen |
| `fanusshell sddm <preview\|install\|remove>` | login screen theme |
| `fanusshell lang [tr\|en\|auto]` | interface language |
| `fanusshell night [on\|off\|toggle\|temp K]` | night light (1000–6500 K) |
| `fanusshell shot <region\|screen>` | screenshot |
| `fanusshell record [region\|screen\|stop]` | start or stop screen recording |
| `fanusshell suspend` | lock and sleep |

### Wallpaper Engine

If you use `linux-wallpaperengine`, pick a scene instead of an image:

```bash
fanusshell wallpaper wpe <workshop-id>
```

The choice is remembered and comes back at every login. Colours are taken from the
scene's preview image. Picking a plain image closes Wallpaper Engine.

`fanusshell wallpaper random` picks from `~/Pictures/Wallpapers`; put a few images there
for `Super+Shift+W`.

Backups live in `~/.local/share/fanusshell-backups/YYYY-MM-DD_HH-MM-SS/`; the newest 5
are kept. `~/.local/share/fanusshell-original/` is never rotated away.

If Hyprland will not start, from a TTY (Ctrl+Alt+F3): `~/Fanusshell/scripts/restore.sh original`

## Keybinds

| Key | Action |
|---|---|
| `Ctrl+Alt+Del`, `Super+Esc` | Power menu |
| `Super+L` / `Super+Shift+L` | Lock / sleep |
| `Super` (alone) | Terminal |
| `Super+Space` | App launcher |
| `Super+A` | Quick settings |
| `Super+Tab` | Task view |
| `Super+F1` | Shortcut guide |
| `Super+V` | Clipboard history (`Shift+Delete` removes the selection) |
| `Super+I` | Settings |
| `Super+T` `W` `E` `C` | Terminal (kitty), browser, files, editor |
| `Super+M` / `Super+D` | Toggle the Spotify / Discord scratch space (starts the app if closed) |
| `Super+Q` `Super+F` `Super+Alt+Space` | Close, fullscreen, float |
| `Super+1..0` | Workspace; `+Alt` move window, `+Shift` move silently |
| `Super+Shift+W` | Random wallpaper |
| `Super+Shift+S` / `Print` | Region / full screenshot |
| `Super+Shift+R` / `Super+Alt+R` | Record a region / the screen; press again to stop |

In the power menu: `← →` select, `Enter` apply, `Esc` close, or the letters `K Y U O L`.
Shut down, restart and log out ask for a second press.

## The shell

- **Quick settings:** push the pointer into the bottom right corner or press `Super+A`.
  Wi-Fi, Bluetooth, keep awake, do not disturb, volume, brightness, media and notifications.
  Click or swipe a notification to remove it.
- **Dock:** move the pointer to the middle of the bottom edge; always visible on an empty
  workspace. Pin apps in `Super+I` → **Dock** (up to 14, stored in `~/.config/fanusshell/dock.json`).
- **Launcher:** `Super+Space` or the first dock button. Type, then `Enter`.
- **Task view:** `Super+Tab` shows 10 workspaces with window previews. Click to go there,
  drag a window to another workspace, middle click to close it. Some windows cannot be
  previewed and show their icon.
- **Clipboard:** `Super+V`. Needs `cliphist` and `wl-clipboard`.
- **Indicator:** appears on the right edge when volume or brightness changes.

The shell shows notifications itself; do not run `mako` or `dunst` next to it.

## Night light, screenshots and recording

- **Night light:** quick settings, or `Super+I` → **Power and display** (mild, medium, strong).
  It is restored at the next login if you leave it on. Needs `hyprsunset`.
- **Screenshots:** a region goes to the clipboard, the full screen to `~/Pictures/Screenshots`;
  a notification shows the picture.
- **Recording:** `~/Videos/Recordings`, without sound. Also a tile in quick settings.
  Needs `wf-recorder`.
- **Low battery:** a warning at 20% and an urgent one at 10%, while on battery.

## Tests

```bash
tests/run.sh
```

They run in a temporary home folder with fake system commands and open nothing on screen.
GitHub runs them, plus shellcheck, on every push and pull request.

## Desktop widgets

`Super+I` → **Widgets**: tap to add or remove. Drag them on the desktop; the cross that
appears on hover removes them.

Big clock, cookie clock, date, calendar, weather, music player, battery, system, time
progress, timer, note, sound and light, quick toggles, apps, Fanusshell mascot.

- State is stored in `~/.config/fanusshell/widgets.json`.
- Weather is requested from `wttr.in` only while the widget is on and a city is set.
- Also: `qs ipc -c fanusshell call widgets toggle <id>`, `... widgets reset`, `... widgets timer <minutes>`.

## Colour mode and style

`Super+I` → **Appearance** → **Colour style**: dark or light, and nine matugen styles
(`fanusshell wallpaper theme light scheme-expressive`). Only Fanusshell's and Hyprland's
colours change.

## Smoothness

- The frosted glass behind menus is sampled from the wallpaper, not from the windows
  underneath (`xray` in `hypr/rules.lua`). Without it, menu animations drop to 30 fps on
  weak GPUs.
- Wallpaper Engine scenes run at 30 fps. If menus stutter, lower it and pick the wallpaper
  again: `echo 15 > ~/.local/state/fanusshell/wpe-fps`
- Opening the settings window still runs at 30 fps on weak hardware.

## Settings window

`Super+I` or the quick settings panel. Pages: Network, Bluetooth, Sound, Appearance
(Wallpaper Engine scenes, colour and window style), Widgets, Dock, Power and display.
Window style choices are written to `~/.config/hypr/look.lua`; delete it to get the
defaults back.

## Login screen (SDDM)

```bash
fanusshell sddm preview   # try it in a window
fanusshell sddm install   # install and enable (sudo)
fanusshell sddm remove    # remove, your previous theme comes back (sudo)
```

Installing bakes the current colours, language and wallpaper (one frame of a Wallpaper
Engine scene) into the theme; run `install` again after changing them. Your SDDM config
files are left alone; only `/etc/sddm.conf.d/zz-fanusshell.conf` is added. Needs `sddm`
and `ttf-rubik-vf`.

## Animated lock screen

```bash
fanusshell lock test      # locks; unlocks by itself after 30 s
fanusshell lock preview   # shows it in a window without locking
fanusshell lock           # real lock
```

`Super+L`, **Lock** in the power menu, idling and sleep all use this lock. It runs as its
own Quickshell process. hyprlock takes over if the process crashes or PAM fails, after two
wrong passwords, or when you click "Classic lock".

`hypridle` reads its config at startup, so log out and back in once after installing.

## The mascot

The mascot with the fish hood is an original character drawn for this repo (generated by
`quickshell/fanusshell/assets/mascot.py`). To use your own picture in the power menu, add
`~/.config/fanusshell/power.webp` or `power.gif`.

## Out of scope

There is no top bar.

## License

[MIT](LICENSE)
