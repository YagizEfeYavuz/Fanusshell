# Installing on Fedora

[Türkçe](install-fedora.tr.md) · [All other distributions](install-other-distros.md)

On Fedora the installer does the package work for you. You only clone the repository and run it.

```bash
sudo dnf install git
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
| Hyprland, hyprlock, hypridle, hyprsunset, Quickshell | `dnf`, from the COPR repositories `solopasha/hyprland` and `errornointernet/quickshell` |
| rsync, jq, git, kitty, firefox, nautilus, grim, slurp, wl-clipboard, wf-recorder, brightnessctl, playerctl, wireplumber, libnotify, NetworkManager, bluez, upower, power-profiles-daemon, polkit, gnome-keyring, sddm, Qt image formats | `dnf` |
| cliphist | `dnf`, from the COPR `alternateved/cliphist` |
| matugen | `cargo install` (the installer first installs `cargo`) |
| awww (or its old name swww) | `dnf` if packaged; otherwise built from source with `cargo` (awww from codeberg.org/LGFae/awww, swww from github.com/LGFae/swww if that fails). Either one works |
| Material Symbols Rounded, Rubik | downloaded to `~/.local/share/fonts/fanusshell/` |
| **starship** (required) | the official release, downloaded and checked against its SHA-256 sum, placed in `~/.local/bin` |

Nothing outside `~/.local` and `~/.config` is touched except the packages above. If you do not want the
installer to install anything, run it with `--no-deps`; it then only checks and tells you what is missing.

## starship

starship is required. After installing, the installer adds a small marked block to `~/.bashrc` (and
`~/.zshrc` or fish's `config.fish` if you use them) that starts the prompt, and writes
`~/.config/starship.toml` if you do not have one yet (an existing one is never changed).
Open a new terminal to see it. To undo it: `fanusshell starship unwire`. To see where it is hooked in:
`fanusshell starship status`.

## If a repository is out of date

COPR repositories are kept by volunteers and can lag behind a new Fedora release; for example, a Quickshell
build can need an older Qt than the one on your system. If the install stops with a package conflict or
Hyprland older than 0.55, point the installer at another COPR and run it again:

```bash
FANUSSHELL_COPR_HYPRLAND=owner/repo FANUSSHELL_COPR_QUICKSHELL=owner/repo ~/Fanusshell/scripts/install.sh
```

Then follow the rest of the [README](../README.md): log out and back into Hyprland, and enable the system
services with `sudo systemctl enable --now NetworkManager bluetooth`.
