# Fanusshell

**English** · [Türkçe](README.tr.md)

A Material You Hyprland setup for Arch-based distributions, written in Lua, with no top bar. The whole
interface is Quickshell with frosted glass; no wofi or rofi. The UI comes in English and Turkish.

## Requirements

- Arch Linux or a distribution based on it. Tested on CachyOS. Fedora and Ubuntu have their own pages with an installer that sets everything up: [Fedora](docs/install-fedora.md), [Ubuntu](docs/install-ubuntu.md). For other distributions see [docs/install-other-distros.md](docs/install-other-distros.md) (untested).
- Hyprland >= 0.55 (Lua config). Tested with 0.57.2.

## Install

### 1. AUR helper

Skip this if you already have `yay` or `paru`.

```bash
sudo pacman -S --needed base-devel git
```

```bash
git clone https://aur.archlinux.org/yay-bin.git
```

```bash
makepkg -si -D yay-bin
```

### 2. Interface

```bash
yay -S --needed hyprland quickshell hyprlock hypridle matugen awww rsync jq ttf-material-symbols-variable ttf-rubik-vf qt6-imageformats
```

### 3. Apps

```bash
yay -S --needed kitty firefox nautilus code
```

### 4. Tools

```bash
yay -S --needed grim slurp wl-clipboard cliphist brightnessctl playerctl wireplumber libnotify hyprsunset wf-recorder starship
```

[starship](https://starship.rs) is required: the installer hooks its prompt into your shell (see below).

### 5. System

Leave out `power-profiles-daemon` if you use `tlp`, and `NetworkManager` if something else manages your network.

```bash
yay -S --needed networkmanager bluez upower power-profiles-daemon polkit-gnome gnome-keyring sddm
```

```bash
sudo systemctl enable --now NetworkManager bluetooth
```

### 6. Wallpaper Engine

Only for Wallpaper Engine scenes; builds from source and takes a while.

```bash
yay -S --needed linux-wallpaperengine-git
```

### 7. Fanusshell

```bash
git clone https://github.com/YagizEfeYavuz/Fanusshell.git ~/Fanusshell
```

```bash
~/Fanusshell/scripts/install.sh
```

The installer first installs whatever is missing for your distribution (Arch with `yay`/`paru`, Fedora with
`dnf`, Ubuntu with `apt`; it lists the packages and asks once; `--yes` skips the question, `--no-deps` only checks).
It then checks the config and backs up your current one before copying anything.

**starship is required and set up automatically:** the installer adds a small marked block to `~/.bashrc`
(and `~/.zshrc` or fish's `config.fish` if you use them) and writes `~/.config/starship.toml` if you have none.
An existing config is never changed. `fanusshell starship unwire` removes the block, `fanusshell starship status`
shows where it is hooked in; `fanusshell restore original` removes it too.
It also copies a ready-made wallpaper (`wallpapers/default.jpg`, drawn by `wallpapers/make_default.py`)
to `~/.local/share/fanusshell/wallpapers/`. It is used, and the colours are made from it, only until you
pick your own in Settings > Appearance; your own choice or `~/.config/background.png` always wins.

Then:

1. **Log out and log back into Hyprland** once, so the background programs (idle lock,
   clipboard history, night light) start.
2. A ready-made wallpaper (`wallpapers/default.jpg`, drawn by `wallpapers/make_default.py`) is
   set on the first login and the colours come from it. To use your own, pick one in Settings >
   Appearance or run `~/.local/bin/fanusshell wallpaper <picture>`; your choice (or
   `~/.config/background.png`) always wins over the ready-made one.
3. To type just `fanusshell`, `~/.local/bin` must be in your `PATH`.
4. Apps with a tray icon (Discord, Steam and the like) are listed in quick settings
   (`Super+A`) under **Running in background**. No extra package is needed. Do not run
   another tray or bar that would take the icons.

**Keyboard layout:** the first install keeps the layout already in your `input.lua`, or takes
the system's (`localectl`), and asks you to confirm when run in a terminal. It is stored in
`~/.config/hypr/keyboard.lua`; later installs leave that file alone.

**Update:**

```bash
git -C ~/Fanusshell pull
```

```bash
~/Fanusshell/scripts/install.sh
```

The running shell reloads by itself. If a background app is missing from quick settings
afterwards, quit it and start it again.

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
| `fanusshell update [check]` | update to the latest GitHub release (or just check for one) |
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
| `fanusshell starship [wire\|unwire\|status]` | hook the starship prompt into your shell / remove it |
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
  Swipe a notification to remove it. The battery level is shown next to the date,
  and the button beside the volume slider picks the sound output (speaker, headphones).
  **Running in background** lists the apps that have a tray icon: left click opens one,
  right click shows its menu (quit and so on). An app that was already running when the
  shell started may need a restart to appear.
- **Dock:** move the pointer to the middle of the bottom edge; always visible on an empty
  workspace. Pin apps in `Super+I` → **Dock** (up to 14, stored in `~/.config/fanusshell/dock.json`).
- **Launcher:** `Super+Space` or the first dock button. Type, then `Enter`.
- **Task view:** `Super+Tab` shows 10 workspaces with window previews. Click to go there,
  drag a window to another workspace, middle click to close it. Some windows cannot be
  previewed and show their icon.
- **Clipboard:** `Super+V`. Needs `cliphist` and `wl-clipboard`.
- **Indicator:** appears on the right edge when volume or brightness changes.

The shell shows notifications itself; do not run `mako` or `dunst` next to it.

A notification card shows the app icon (or its first letter), how long ago it arrived and a bar
with the time left, which stops while the pointer is over the card. Clicking the card runs the
app's default action (for example opening a download) and closes it; the ✕ closes it without
doing anything. Critical notifications are red and stay until you close them. Scripts of your own
can use a Material Symbols icon with `notify-send -i glyph:battery_alert`.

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
GitHub runs them, plus shellcheck, on every push and pull request. The background apps
test also needs `dbus` and `python-gobject`, and is skipped without them.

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
(Wallpaper Engine scenes, colour and window style), Widgets, Dock, Power and display, About.
Window style choices are written to `~/.config/hypr/look.lua`; delete it to get the
defaults back.

**About:** Settings > About lists this computer's model, name, processor, memory, graphics card and system
(`fanusshell sysinfo` prints the same as JSON; rows the machine does not report are hidden).

**Updating:** Settings > About shows the version (the `VERSION` file) and checks GitHub for the latest
published release. The Update button (or `fanusshell update`) fast-forwards your clone to that release and
runs the installer, which checks the config and backs up first; `fanusshell restore` goes back. It stops
without changing anything if the clone has uncommitted changes or commits of its own. Only releases are
installed, never unreleased commits on `main`.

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
