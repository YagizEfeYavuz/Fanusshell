# Installing on other distributions

[Türkçe](install-other-distros.tr.md)

The main [README](../README.md) is written for Arch-based systems and is the only path that has been
tested (CachyOS). This page lists what to install on other distributions. **None of it has been
tested.** Package and repository names change often, so check each one with your package manager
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

The hard part is the first four rows: Hyprland 0.55+ and Quickshell are new, and many distributions
ship older versions or none. If your distribution's Hyprland is older than 0.55, the Lua config will not load.

The scripts and the installer do not depend on the distribution, but their "not installed" hints
print `sudo pacman -S ...`; read that as "install this package with your own package manager".

## Fedora

Hyprland and Quickshell come from COPR repositories maintained by volunteers.

```bash
sudo dnf install dnf-plugins-core
sudo dnf copr enable solopasha/hyprland
sudo dnf copr enable errornointernet/quickshell
sudo dnf install hyprland hyprlock hypridle hyprsunset quickshell
```

Then the tools that Fedora ships itself:

```bash
sudo dnf install rsync jq git kitty firefox nautilus grim slurp wl-clipboard brightnessctl playerctl wireplumber libnotify NetworkManager bluez upower power-profiles-daemon polkit gnome-keyring sddm qt6-qtimageformats
```

`cliphist`, `wf-recorder`, `matugen` and `awww` may not be packaged. Install them from their
upstream releases or with `cargo install` (`sudo dnf install cargo` first). The two fonts are
on Google Fonts: put the `.ttf` files in `~/.local/share/fonts/` and run `fc-cache -f`.

Finish with `sudo systemctl enable --now NetworkManager bluetooth` and the Fanusshell steps from the
README (clone, then `scripts/install.sh`).

## Ubuntu and Debian

Not recommended for a first try. Ubuntu LTS and Debian stable do not ship Hyprland 0.55+ or
Quickshell, and building them needs newer compilers and Wayland libraries than those releases have.
Roughly:

1. Install the base packages: `sudo apt install git rsync jq grim slurp wl-clipboard brightnessctl playerctl wireplumber libnotify-bin network-manager bluez upower power-profiles-daemon policykit-1-gnome gnome-keyring sddm kitty firefox nautilus`.
2. Build Hyprland, hyprlock, hypridle and hyprsunset from their upstream repositories, following
   the build instructions on the Hyprland wiki. You need a recent release of Ubuntu (or Debian testing)
   to have the build dependencies.
3. Build Quickshell from source (needs Qt 6 development packages, `cmake`, `ninja-build`).
4. Install `matugen` and `awww` with `cargo install`, and `cliphist` and `wf-recorder` from source or releases.
5. Add the two fonts to `~/.local/share/fonts/`.

If this sounds like too much, an Arch-based distribution (or Fedora with the COPR repositories above)
is a better fit for this setup.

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
