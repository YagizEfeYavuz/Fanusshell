# Installing on Ubuntu (and Debian-based systems)

[Türkçe](install-ubuntu.tr.md) · [All other distributions](install-other-distros.md)

On Ubuntu the installer does the package work too, with one hard requirement: **Hyprland 0.55 or newer must
be available**. Ubuntu's own repositories only have it on recent releases (the Hyprland wiki lists Ubuntu 26.04
LTS, through the `universe` repository). On an older Ubuntu the installer stops before installing anything and
tells you which version it found.

```bash
sudo apt install git
```

```bash
git clone https://github.com/YagizEfeYavuz/Fanusshell.git ~/Fanusshell
```

```bash
~/Fanusshell/scripts/install.sh
```

The installer lists what is missing, asks once, then installs it (add `--yes` to skip the question).
It asks for your `sudo` password when it needs it.

## What it installs

| What | How |
|------|-----|
| `universe` repository | enabled with `add-apt-repository` |
| Hyprland, hyprlock, hypridle, hyprsunset | `apt`; stops if the offered Hyprland is older than 0.55 |
| Quickshell | `apt` if your release has it, otherwise built from source (git, cmake, ninja and the Qt 6 development packages are installed for that; it goes to `~/.local`) |
| rsync, jq, git, curl, kitty, firefox, nautilus, grim, slurp, wl-clipboard, cliphist, wf-recorder, brightnessctl, playerctl, wireplumber, libnotify-bin, network-manager, bluez, upower, power-profiles-daemon, policykit-1-gnome, gnome-keyring, sddm, Qt image formats and QML modules | `apt` (a package your release lacks is skipped with a warning) |
| matugen | `cargo install` (the installer first installs `cargo`) |
| awww (or its old name swww) | `apt` if packaged; otherwise built from source with `cargo` (awww from codeberg.org/LGFae/awww, swww from github.com/LGFae/swww if that fails). Either one works |
| Material Symbols Rounded, Rubik | downloaded to `~/.local/share/fonts/fanusshell/` |
| **starship** (required) | the official release, downloaded and checked against its SHA-256 sum, placed in `~/.local/bin` |

Run with `--no-deps` if you want the installer to only check and not install anything.

## If your Ubuntu is too old

Use a newer Ubuntu release, or add a PPA that carries a current Hyprland and tell the installer about it:

```bash
FANUSSHELL_UBUNTU_PPA=ppa:owner/name ~/Fanusshell/scripts/install.sh
```

A third-party PPA is not reviewed by Ubuntu; check what version it really offers (`apt policy hyprland`)
before relying on it. Building the whole Hyprland stack from source is possible too (see the Hyprland wiki),
but the installer does not do that for you.

## starship

starship is required. After installing, the installer adds a small marked block to `~/.bashrc` (and
`~/.zshrc` or fish's `config.fish` if you use them) that starts the prompt, and writes
`~/.config/starship.toml` if you do not have one yet (an existing one is never changed).
Open a new terminal to see it. To undo it: `fanusshell starship unwire`. To see where it is hooked in:
`fanusshell starship status`.

Then follow the rest of the [README](../README.md): log out and back into Hyprland, and enable the system
services with `sudo systemctl enable --now NetworkManager bluetooth`.
