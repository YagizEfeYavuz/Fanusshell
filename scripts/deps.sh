#!/usr/bin/env bash
# Gerekli programları dağıtıma göre kurar (Arch, Fedora, Ubuntu/Debian).
# install.sh en başta çağırır; tek başına da çalışır.
#
#   deps.sh [--yes]        eksikleri listele, onay iste, kur
#   deps.sh --user-only    yalnızca starship (sudo gerekmez; terminal yokken, örn. Güncelle düğmesi)
#   deps.sh family         dağıtım ailesi: arch | fedora | ubuntu | unknown
#   deps.sh hint <paket>…  "şunu kur" komutunu yaz (hata mesajları için)
#
# Ortam: FANUSSHELL_OS_RELEASE (os-release yolu), FANUSSHELL_DRY_RUN=1 (komutları çalıştırmadan yaz),
#        FANUSSHELL_DRY_FAIL (deneme kipinde, eşleşen komut başarısız olur),
#        FANUSSHELL_COPR_HYPRLAND / FANUSSHELL_COPR_QUICKSHELL (Fedora COPR depoları),
#        FANUSSHELL_UBUNTU_PPA (Ubuntu'da eklenecek isteğe bağlı PPA, örn. ppa:kullanici/depo).
set -euo pipefail
HERE="$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")"
. "$HERE/i18n.sh"

OS_RELEASE="${FANUSSHELL_OS_RELEASE:-/etc/os-release}"
DRY="${FANUSSHELL_DRY_RUN:-}"
COPR_HYPRLAND="${FANUSSHELL_COPR_HYPRLAND:-solopasha/hyprland}"
COPR_QUICKSHELL="${FANUSSHELL_COPR_QUICKSHELL:-errornointernet/quickshell}"
COPR_CLIPHIST="${FANUSSHELL_COPR_CLIPHIST:-alternateved/cliphist}"
MIN_MINOR=55 # Hyprland 0.55: Lua config
BIN="$HOME/.local/bin"
export PATH="$BIN:$PATH"

die() {
    echo "$*" >&2
    exit 1
}
warn() { echo "$(t "Uyarı:" "Warning:") $*" >&2; }
# Deneme kipinde FANUSSHELL_DRY_FAIL (regex) ile eşleşen komut başarısız sayılır: yedek yolları test edilir.
run() {
    if [[ -n $DRY ]]; then
        echo "+ $*"
        [[ -z ${FANUSSHELL_DRY_FAIL:-} || ! "$*" =~ $FANUSSHELL_DRY_FAIL ]]
    else
        "$@"
    fi
}
priv() {
    if ((EUID == 0)); then run "$@"; else run sudo "$@"; fi
}
have() { command -v "$1" >/dev/null 2>&1; }
# fc-list | grep -q, pipefail'de SIGPIPE yüzünden yanlış "yok" der; çıktıyı önce al.
font_present() { local list; list="$(fc-list 2>/dev/null || true)"; grep -qi -- "$1" <<<"$list"; }

family() { # yalnızca bash: install.sh'ın kısıtlı PATH'inde de çalışır
    local id="" like="" k v
    [[ -r $OS_RELEASE ]] || { echo unknown; return 0; }
    while IFS='=' read -r k v; do
        v="${v//\"/}"
        case $k in ID) id="$v" ;; ID_LIKE) like="$v" ;; esac
    done <"$OS_RELEASE"
    case " $id $like " in
        *" arch "*) echo arch ;;
        *" fedora "*) echo fedora ;;
        *" ubuntu "* | *" debian "*) echo ubuntu ;;
        *) echo unknown ;;
    esac
}

# "0.57.2-1ubuntu1" / "1:0.55.0" -> 0 (yeterli) ya da 1 (0.55'ten eski ya da okunamadı)
version_ok() {
    local v="${1#*:}" major minor
    [[ $v =~ ^([0-9]+)\.([0-9]+) ]] || return 1
    major="${BASH_REMATCH[1]}" minor="${BASH_REMATCH[2]}"
    ((major > 0 || minor >= MIN_MINOR))
}

# ---------------------------------------------------------------- paket listeleri
# core: kurulamazsa durulur. extra: kurulamazsa uyarılır, kurucu devam eder.
set_packages() { # $1 = aile
    case $1 in
        arch)
            CORE=(hyprland hyprlock hypridle hyprsunset quickshell matugen awww rsync jq git starship
                ttf-material-symbols-variable ttf-rubik-vf qt6-imageformats)
            EXTRA=(kitty firefox nautilus grim slurp wl-clipboard cliphist wf-recorder brightnessctl playerctl
                wireplumber libnotify networkmanager bluez upower power-profiles-daemon polkit-gnome gnome-keyring sddm)
            ;;
        fedora)
            CORE=(hyprland hyprlock hypridle hyprsunset quickshell rsync jq git)
            EXTRA=(kitty firefox nautilus grim slurp wl-clipboard cliphist wf-recorder brightnessctl playerctl
                wireplumber libnotify NetworkManager bluez upower power-profiles-daemon polkit polkit-gnome
                gnome-keyring sddm qt6-qtimageformats fontconfig curl)
            ;;
        ubuntu)
            CORE=(rsync jq git curl)
            EXTRA=(kitty firefox nautilus grim slurp wl-clipboard cliphist wf-recorder brightnessctl playerctl
                wireplumber libnotify-bin network-manager bluez upower power-profiles-daemon policykit-1-gnome
                polkitd gnome-keyring sddm fontconfig qt6-image-formats-plugins qml6-module-qtquick qml6-module-qtquick-controls
                qml6-module-qtquick-layouts qml6-module-qtquick-effects qml6-module-qtquick-window qml6-module-qtquick-templates
                qml6-module-qtqml-workerscript)
            ;;
    esac
}

pkg_installed() { # $1 aile, $2 paket
    case $1 in
        arch) pacman -Qq -- "$2" >/dev/null 2>&1 ;;
        fedora) rpm -q --quiet -- "$2" 2>/dev/null ;;
        ubuntu)
            local status
            status="$(dpkg-query -W -f='${Status}' -- "$2" 2>/dev/null || true)"
            [[ $status == *"install ok installed"* ]]
            ;;
    esac
}

# ---------------------------------------------------------------- yardımcılar
hint() { # kullanım: deps.sh hint rsync hyprland …
    case "$(family)" in
        arch) echo "sudo pacman -S --needed $*" ;;
        fedora) echo "sudo dnf install $*" ;;
        ubuntu) echo "sudo apt install $*" ;;
        *) echo "$(t "paket yöneticinle kur:" "install with your package manager:") $*" ;;
    esac
}

confirm() { # $1 = soru
    local answer
    [[ ${YES:-0} == 1 ]] && return 0
    if [[ ! -t 0 ]]; then
        die "$(t "Onay gerekiyor ama terminal yok. Onaylamak için --yes ekle; hiçbir şey kurulmadı." \
            "Confirmation needed but there is no terminal. Add --yes to confirm; nothing was installed.")"
    fi
    read -r -p "$1 $(t "[E/h]" "[Y/n]") " answer || return 1
    [[ -z $answer || $answer =~ ^[EeYy] ]]
}

fetch() { # $1 = adres, $2 = hedef dosya
    run curl -fsSL --retry 3 -o "$2" -- "$1"
}

# ---------------------------------------------------------------- paket yöneticisiyle kurulum
arch_install() {
    local helper="" missing=("$@")
    for h in yay paru; do have "$h" && { helper="$h"; break; }; done
    [[ -n $helper ]] || die "$(t "Arch'ta AUR için yay ya da paru gerekli (README, 1. adım). Hiçbir şey kurulmadı." \
        "On Arch an AUR helper (yay or paru) is needed (README, step 1). Nothing was installed.")"
    run "$helper" -S --needed --noconfirm "${missing[@]}"
}

fedora_install() { # $1.. = eksik core, EXTRA_MISSING = eksik extra
    local pkg need_copr=0
    for pkg in "$@"; do
        case $pkg in hypr* | quickshell) need_copr=1 ;; esac
    done
    if ((need_copr)); then
        priv dnf install -y dnf-plugins-core
        priv dnf copr enable -y "$COPR_HYPRLAND"
        priv dnf copr enable -y "$COPR_QUICKSHELL"
    fi
    [[ " ${EXTRA_MISSING[*]} " == *" cliphist "* ]] &&
        { priv dnf copr enable -y "$COPR_CLIPHIST" || warn "COPR $COPR_CLIPHIST"; }
    ((${#@})) && priv dnf install -y "$@"
    # Önce hepsi birden (hızlı); biri bulunamazsa tek tek, olmayanı uyarıyla geç.
    ((${#EXTRA_MISSING[@]})) || return 0
    priv dnf install -y "${EXTRA_MISSING[@]}" && return 0
    for pkg in "${EXTRA_MISSING[@]}"; do
        priv dnf install -y "$pkg" || warn "$(t "kurulamadı: $pkg" "could not install: $pkg")"
    done
}

apt_candidate() { apt-cache policy "$1" 2>/dev/null | sed -nE 's/^[[:space:]]*Candidate:[[:space:]]*//p' | head -n1; }
apt_has() { local c; c="$(apt_candidate "$1")"; [[ -n $c && $c != "(none)" ]]; }

ubuntu_install() { # $1.. = eksik core, EXTRA_MISSING = eksik extra
    local pkg c
    priv apt-get update
    priv apt-get install -y software-properties-common
    priv add-apt-repository -y universe
    [[ -n ${FANUSSHELL_UBUNTU_PPA:-} ]] && priv add-apt-repository -y "$FANUSSHELL_UBUNTU_PPA"
    priv apt-get update

    # Hyprland 0.55+ şart: eski sürümle Lua config yüklenmez, o yüzden kurmadan dur.
    if ! have Hyprland || ! hyprland_ok; then
        c="$(apt_candidate hyprland)"
        if [[ -z $DRY || -n $c ]] && ! version_ok "$c"; then
            die "$(t "Bu Ubuntu'nun depoları Hyprland ${c:-yok} sunuyor; 0.55 ya da yenisi gerekli. Hiçbir şey kurulmadı. docs/install-ubuntu.md'ye bak (daha yeni Ubuntu ya da PPA)." \
                "This Ubuntu's repositories offer Hyprland ${c:-none}; 0.55 or newer is required. Nothing was installed. See docs/install-ubuntu.md (a newer Ubuntu or a PPA).")"
        fi
        priv apt-get install -y hyprland
        for pkg in hyprlock hypridle hyprsunset; do
            have "$pkg" || priv apt-get install -y "$pkg" || warn "$(t "kurulamadı: $pkg" "could not install: $pkg")"
        done
    fi
    ((${#@})) && priv apt-get install -y "$@"
    # Depoda olmayanları ayıkla (uyarıyla), kalanları tek komutla kur; olmazsa tek tek.
    local available=()
    for pkg in "${EXTRA_MISSING[@]}"; do
        if apt_has "$pkg" || [[ -n $DRY ]]; then available+=("$pkg"); else warn "$(t "depoda yok: $pkg" "not in the repositories: $pkg")"; fi
    done
    ((${#available[@]})) || return 0
    priv apt-get install -y "${available[@]}" && return 0
    for pkg in "${available[@]}"; do
        priv apt-get install -y "$pkg" || warn "$(t "kurulamadı: $pkg" "could not install: $pkg")"
    done
}

hyprland_ok() { local v; v="$(Hyprland --version 2>/dev/null | sed -nE 's/^Hyprland[[:space:]]+v?//p;q' | head -n1)"; version_ok "$v"; }

# ---------------------------------------------------------------- paketi olmayanlar
cargo_ready() {
    have cargo && return 0
    case "$(family)" in
        fedora) priv dnf install -y cargo gcc pkgconf-pkg-config lz4-devel wayland-devel wayland-protocols-devel ;;
        ubuntu) priv apt-get install -y cargo build-essential pkg-config liblz4-dev libwayland-dev wayland-protocols ;;
    esac
}

build_dir() { # geçici derleme klasörü; çıkışta silinir
    BUILD="$(mktemp -d)"
    trap 'rm -rf -- "$BUILD"' EXIT
}

ensure_matugen() {
    have matugen && return 0
    cargo_ready || return 1
    run cargo install --locked --root "$HOME/.local" matugen
}

have_wallpaper() { have awww || have swww; } # awww = swww'nin yeni adı; wallpaper.sh ikisini de kullanır

build_wallpaper() { # $1 = ad (awww|swww), $2 = git adresi
    local src="$BUILD/$1"
    run git clone --depth 1 "$2" "$src" &&
        run cargo build --release --locked --manifest-path "$src/Cargo.toml" &&
        mkdir -p "$BIN" &&
        run install -m755 "$src/target/release/$1" "$src/target/release/$1-daemon" "$BIN/"
}

# Sıra: paket (awww, yoksa swww) -> awww'yu kaynaktan derle -> swww'yu kaynaktan derle.
ensure_awww() {
    have_wallpaper && return 0
    local p
    case "$(family)" in
        fedora)
            priv dnf install -y awww || priv dnf install -y swww || true
            ;;
        ubuntu)
            for p in awww swww; do
                if apt_has "$p" && priv apt-get install -y "$p"; then break; fi
            done
            ;;
    esac
    [[ -n $DRY ]] || ! have_wallpaper || return 0
    cargo_ready || return 1
    build_wallpaper awww https://codeberg.org/LGFae/awww.git ||
        build_wallpaper swww https://github.com/LGFae/swww.git
}

ensure_quickshell() {
    have qs && return 0
    [[ $(family) == ubuntu ]] || return 0
    local src="$BUILD/quickshell"
    if apt_has quickshell; then
        priv apt-get install -y quickshell
        return 0
    fi
    priv apt-get install -y git cmake ninja-build pkg-config g++ spirv-tools qt6-base-dev qt6-base-private-dev \
        qt6-declarative-dev qt6-declarative-private-dev qt6-shadertools-dev qt6-wayland-dev qt6-svg-dev \
        libwayland-dev wayland-protocols libdrm-dev libgbm-dev libxcb1-dev libpipewire-0.3-dev libpam0g-dev \
        libjemalloc-dev libcli11-dev
    run git clone --depth 1 https://github.com/quickshell-mirror/quickshell.git "$src"
    run cmake -GNinja -S "$src" -B "$src/build" -DCMAKE_BUILD_TYPE=Release -DCRASH_REPORTER=OFF \
        -DCMAKE_INSTALL_PREFIX="$HOME/.local"
    run cmake --build "$src/build"
    run cmake --install "$src/build"
}

ensure_fonts() { # Arch'ta paketle gelir
    [[ $(family) == arch ]] && return 0
    local dir="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/fanusshell" changed=0
    have fc-list || return 0
    mkdir -p "$dir"
    if ! font_present 'Material Symbols Rounded'; then
        fetch 'https://raw.githubusercontent.com/google/material-design-icons/master/variablefont/MaterialSymbolsRounded%5BFILL,GRAD,opsz,wght%5D.ttf' \
            "$dir/MaterialSymbolsRounded.ttf" && changed=1
    fi
    if ! font_present 'Rubik'; then
        fetch 'https://raw.githubusercontent.com/google/fonts/main/ofl/rubik/Rubik%5Bwght%5D.ttf' "$dir/Rubik.ttf" && changed=1
    fi
    ((changed)) && run fc-cache -f
    return 0
}

# Paketi olmayan sistemlerde starship'in resmi sürümü; sha256'sı doğrulanır.
ensure_starship() {
    have starship && return 0
    local arch url sum
    case "$(uname -m)" in
        x86_64) arch=x86_64 ;;
        aarch64 | arm64) arch=aarch64 ;;
        *) die "$(t "starship bu işlemci için indirilemiyor; elle kur." "starship cannot be downloaded for this CPU; install it by hand.")" ;;
    esac
    url="https://github.com/starship/starship/releases/latest/download/starship-$arch-unknown-linux-musl.tar.gz"
    mkdir -p "$BIN"
    fetch "$url" "$BUILD/starship.tar.gz"
    fetch "$url.sha256" "$BUILD/starship.sha256"
    if [[ -z $DRY ]]; then
        sum="$(tr -d '[:space:]' <"$BUILD/starship.sha256")"
        echo "$sum  $BUILD/starship.tar.gz" | sha256sum -c --status 2>/dev/null ||
            die "$(t "starship sağlama toplamı tutmadı; kurulmadı." "starship checksum mismatch; not installed.")"
    fi
    run tar -xzf "$BUILD/starship.tar.gz" -C "$BIN" starship
}

# ---------------------------------------------------------------- ana akış
main() {
    local fam missing=() extra_missing=() pkg special=() core_missing=()
    YES=0
    case "${1:-}" in
        family) family; return 0 ;;
        hint) shift; hint "$@"; return 0 ;;
        --yes | -y) YES=1 ;;
        --user-only)
            have starship && return 0
            build_dir
            ensure_starship
            return 0
            ;;
        "") ;;
        *) die "usage: deps.sh [--yes|--user-only] | family | hint <pkg>…" ;;
    esac

    fam="$(family)"
    if [[ $fam == unknown ]]; then
        echo "$(t "Dağıtım tanınmadı (Arch, Fedora, Ubuntu/Debian desteklenir); paketler kurulmayacak, eksikleri kendin kur." \
            "Distribution not recognised (Arch, Fedora and Ubuntu/Debian are supported); no packages will be installed, install missing ones yourself.")" >&2
        return 0
    fi
    set_packages "$fam"
    for pkg in "${CORE[@]}"; do pkg_installed "$fam" "$pkg" || core_missing+=("$pkg"); done
    for pkg in "${EXTRA[@]}"; do pkg_installed "$fam" "$pkg" || extra_missing+=("$pkg"); done
    EXTRA_MISSING=("${extra_missing[@]}")
    missing=("${core_missing[@]}" "${extra_missing[@]}")

    # Paket yöneticisinin vermediği, ayrıca kurulacaklar.
    if [[ $fam != arch ]]; then
        have qs || special+=(quickshell)
        have matugen || special+=(matugen)
        have_wallpaper || special+=(awww)
        have starship || special+=(starship)
        if have fc-list; then
            font_present 'Material Symbols Rounded' || special+=(font:Material-Symbols)
            font_present 'Rubik' || special+=(font:Rubik)
        fi
    fi

    if ((${#missing[@]} == 0 && ${#special[@]} == 0)); then
        echo "$(t "Gerekli her şey kurulu." "Everything needed is installed.")"
        return 0
    fi

    echo "$(t "==> Eksikler ($fam)" "==> Missing ($fam)")"
    ((${#missing[@]})) && echo "  $(t "Paketler:" "Packages:") ${missing[*]}"
    ((${#special[@]})) && echo "  $(t "Resmi kaynaktan / derlenerek kurulabilecekler:" "May be downloaded or built from source:") ${special[*]}"
    confirm "$(t "Kurulsun mu? (sudo parolası istenebilir)" "Install them? (you may be asked for your sudo password)")" ||
        die "$(t "İptal edildi; hiçbir şey kurulmadı." "Cancelled; nothing was installed.")"

    build_dir
    case $fam in
        arch) ((${#missing[@]})) && arch_install "${missing[@]}" ;;
        fedora) fedora_install "${core_missing[@]}" ;;
        ubuntu) ubuntu_install "${core_missing[@]}" ;;
    esac
    if [[ $fam != arch ]]; then
        ensure_quickshell || warn quickshell
        ensure_matugen || warn matugen
        ensure_awww || warn awww
        ensure_fonts
        ensure_starship
    fi
    echo "$(t "==> Bağımlılıklar tamam" "==> Dependencies done")"
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then main "$@"; fi
