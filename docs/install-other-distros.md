# Installing on other distributions

[Türkçe](install-other-distros.tr.md)

The main [README](../README.md) is written for Arch-based systems (tested on CachyOS). This page lists what to install on other distributions. **Fedora and Ubuntu have their own pages
([Fedora](install-fedora.md), [Ubuntu](install-ubuntu.md)) and have been tested; the others have not.** Package and repository names change often, so check each one with your package manager
(`dnf search`, `apt search`, `zypper search`) before relying on it.

## What you need, whatever the distribution

| Part | Needed for | Minimum |
|------|------------|---------|
| Hyprland | the compositor | **0.55 or newer** (Lua config); the setup is tested on 0.57.2 |
| Quickshell | the whole interface | recent release |
| hyprlock, hypridle | lock screen, idle | match your Hyprland |
| matugen | colours from the wallpaper | any recent release |
| awww | wallpaper (formerly `swww`) | |
| rsync, jq, git | installer and scripts | |
| Fonts | icons and text | Material Symbols (variable, Rounded), Rubik |
| Qt image formats | animated mascot/wallpapers | `qt6-imageformats` (webp, gif) |
| grim, slurp, wl-clipboard, cliphist, wf-recorder | screenshots, clipboard, recording | |
| brightnessctl, playerctl, wireplumber, libnotify | brightness, media, sound, `notify-send` | |
| hyprsunset | night light | |
| NetworkManager, bluez, upower, power-profiles-daemon | Wi-Fi, Bluetooth, battery, power | |
| polkit agent, gnome-keyring, sddm | auth prompts, secrets, login screen | |
| starship | kabuk prompt'u (**zorunlu**) | yeni bir sürüm |

The hard part is the first four rows: Hyprland 0.55+ and Quickshell are new, and many distributions
ship older versions or none. If your distribution's Hyprland is older than 0.55, the Lua config will not load.

On Arch, Fedora and Ubuntu/Debian, `scripts/install.sh` installs the missing programs itself (and the required
starship prompt). On other distributions it only checks and tells you what is missing: install it with your
package manager and start the installer with `--no-deps`. starship is required everywhere:
https://starship.rs/guide/#%F0%9F%9A%80-installation

## Fedora

Has its own page, with an installer that sets everything up: [install-fedora.md](install-fedora.md).

## Ubuntu and Debian

Has its own page, with an installer that sets everything up (Hyprland 0.55+ must be available):
[install-ubuntu.md](install-ubuntu.md).

## openSUSE Tumbleweed

Tumbleweed tracks recent versions. Look for `hyprland`, `hyprlock`, `hypridle` and `quickshell` with
`zypper search`; if one is missing, build it from source. The other tools have the same names as on Fedora,
except `libnotify-tools`.

## NixOS

Enable `programs.hyprland.enable = true;` and add `quickshell`, `hyprlock`, `hypridle`, `hyprsunset`,
`matugen`, `awww`, `grim`, `slurp`, `wl-clipboard`, `cliphist`, `wf-recorder`, `brightnessctl`,
`playerctl`, `libnotify`, `rsync` and `jq` to `environment.systemPackages`. Check that your channel has
Hyprland 0.55 or newer; `scripts/install.sh` copies files into `~/.config`, which Home Manager may
overwrite, so manage the config in one place only.

## After installing

Run `scripts/install.sh` as in the README. If something does not work on your distribution, please
open an issue with the distribution, the Hyprland version (`hyprctl version`) and the exact error.
