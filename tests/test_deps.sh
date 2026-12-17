# deps.sh: dağıtım tanıma, Fedora/Ubuntu/Arch kurulum komutları, onay ve "zaten kurulu" durumu.
# Hiçbir şey kurulmaz: FANUSSHELL_DRY_RUN=1 komutları yalnızca yazar, paket sorguları sahtedir.
. "$(dirname -- "$0")/lib.sh"
DEPS="$REPO/scripts/deps.sh"
export FANUSSHELL_DRY_RUN=1
# Makinede kurulu programlar (qs, starship, yay, Hyprland…) sızmasın: yalnızca sahteler ve temel araçlar.
only="$T/only"
mkdir -p "$only"
for c in bash env cat dirname readlink sed head tr grep mkdir mktemp rm uname chmod; do
    ln -s -- "$(command -v "$c")" "$only/$c"
done
export PATH="$T/bin:$only"

osrel() { # osrel <ad> <satırlar…>
    local f="$T/os-$1"
    shift
    printf '%s\n' "$@" >"$f"
    echo "$f"
}
fedora="$(osrel fedora ID=fedora VERSION_ID=43)"
ubuntu="$(osrel ubuntu ID=ubuntu 'ID_LIKE=debian' VERSION_ID='"26.04"')"
mint="$(osrel mint ID=linuxmint 'ID_LIKE="ubuntu debian"')"
cachy="$(osrel cachy ID=cachyos 'ID_LIKE=arch')"
nixos="$(osrel nixos ID=nixos)"

# Paket sorguları: hiçbir şey kurulu değil.
fake rpm 'exit 1'
fake dpkg-query 'exit 1'
fake pacman 'exit 1'

# 1. Aile tanıma.
[[ $(FANUSSHELL_OS_RELEASE=$fedora "$DEPS" family) == fedora ]] || fail "fedora tanınmadı"
[[ $(FANUSSHELL_OS_RELEASE=$ubuntu "$DEPS" family) == ubuntu ]] || fail "ubuntu tanınmadı"
[[ $(FANUSSHELL_OS_RELEASE=$mint "$DEPS" family) == ubuntu ]] || fail "ubuntu türevi tanınmadı"
[[ $(FANUSSHELL_OS_RELEASE=$cachy "$DEPS" family) == arch ]] || fail "arch türevi tanınmadı"
[[ $(FANUSSHELL_OS_RELEASE=$nixos "$DEPS" family) == unknown ]] || fail "bilinmeyen dağıtım"

# 2. Fedora: COPR'lar eklenir, çekirdek paketler tek komutla, starship indirilir.
out="$(FANUSSHELL_OS_RELEASE=$fedora "$DEPS" --yes </dev/null 2>&1)" || fail "fedora kurulumu çıktı koduyla bitti: $out"
grep -q 'dnf copr enable -y solopasha/hyprland' <<<"$out" || fail "hyprland COPR eklenmedi: $out"
grep -q 'dnf copr enable -y errornointernet/quickshell' <<<"$out" || fail "quickshell COPR eklenmedi: $out"
grep -q 'dnf install -y hyprland hyprlock hypridle hyprsunset quickshell rsync jq git' <<<"$out" || fail "çekirdek paketler yok: $out"
grep -q 'starship-.*-unknown-linux-musl.tar.gz' <<<"$out" || fail "starship indirilmedi: $out"
grep -qE 'apt-get|pacman -S' <<<"$out" && fail "fedora'da başka paket yöneticisi: $out"

# COPR adları ortamdan değiştirilebilir (depo bakımsız kalırsa).
out="$(FANUSSHELL_OS_RELEASE=$fedora FANUSSHELL_COPR_HYPRLAND=x/y "$DEPS" --yes </dev/null 2>&1)"
grep -q 'copr enable -y x/y' <<<"$out" || fail "COPR adı değişmedi: $out"

# 3. Ubuntu: Hyprland 0.55'ten eskiyse hiçbir şey kurmadan durur.
fake apt-cache 'echo "hyprland:"; echo "  Installed: (none)"; echo "  Candidate: 0.40.0-1"'
if out="$(FANUSSHELL_OS_RELEASE=$ubuntu "$DEPS" --yes </dev/null 2>&1)"; then
    fail "eski Hyprland'e rağmen devam etti: $out"
fi
grep -q '0.40.0' <<<"$out" || fail "bulunan sürüm söylenmedi: $out"
grep -q 'install-ubuntu.md' <<<"$out" || fail "Ubuntu yönergesi anılmadı: $out"
grep -q 'apt-get install -y hyprland' <<<"$out" && fail "eski Hyprland kuruldu: $out"

# 4. Ubuntu: yeni Hyprland varsa kurulur; evrensel depo açılır; çekirdek paketler gelir.
fake apt-cache 'echo "x:"; echo "  Candidate: 0.57.2-1"'
out="$(FANUSSHELL_OS_RELEASE=$ubuntu "$DEPS" --yes </dev/null 2>&1)" || fail "ubuntu kurulumu başarısız: $out"
grep -q 'add-apt-repository -y universe' <<<"$out" || fail "universe açılmadı: $out"
grep -q 'apt-get install -y hyprland' <<<"$out" || fail "hyprland kurulmadı: $out"
grep -q 'apt-get install -y rsync jq git curl' <<<"$out" || fail "çekirdek paketler yok: $out"
grep -q 'starship-.*-unknown-linux-musl.tar.gz' <<<"$out" || fail "starship indirilmedi: $out"

# 5. Ubuntu: Quickshell depoda yoksa kaynaktan derlenir.
fake apt-cache 'if [[ $2 == quickshell ]]; then echo "  Candidate: (none)"; else echo "  Candidate: 0.57.2-1"; fi'
out="$(FANUSSHELL_OS_RELEASE=$ubuntu "$DEPS" --yes </dev/null 2>&1)" || fail "quickshell derleme yolu başarısız: $out"
grep -q 'git clone .*quickshell' <<<"$out" || fail "quickshell kaynağı alınmadı: $out"
grep -q 'cmake --install' <<<"$out" || fail "quickshell kurulmadı: $out"

# 6. Terminal yok ve --yes yok: hiçbir şey çalıştırılmaz.
if out="$(FANUSSHELL_OS_RELEASE=$fedora "$DEPS" </dev/null 2>&1)"; then fail "onaysız kurulum başladı: $out"; fi
grep -q -- '--yes' <<<"$out" || fail "--yes anılmadı: $out"
grep -q '^+ ' <<<"$out" && fail "onaysız komut çalıştı: $out"

# 7. Bilinmeyen dağıtım: uyarır, hiçbir şey yapmaz, başarıyla döner.
out="$(FANUSSHELL_OS_RELEASE=$nixos "$DEPS" --yes </dev/null 2>&1)" || fail "bilinmeyen dağıtımda hata: $out"
grep -q '^+ ' <<<"$out" && fail "bilinmeyen dağıtımda komut çalıştı: $out"

# 8. Arch: AUR yardımcısı yoksa durur, varsa onunla kurar.
if out="$(FANUSSHELL_OS_RELEASE=$cachy "$DEPS" --yes </dev/null 2>&1)"; then fail "yay'sız arch devam etti: $out"; fi
grep -q 'yay' <<<"$out" || fail "AUR yardımcısı anılmadı: $out"
fake yay 'exit 0'
out="$(FANUSSHELL_OS_RELEASE=$cachy "$DEPS" --yes </dev/null 2>&1)" || fail "arch kurulumu: $out"
grep -q 'yay -S --needed --noconfirm .*hyprland.*starship' <<<"$out" || fail "arch paketleri yok: $out"
rm -f "$T/bin/yay"

# 8b. --user-only: yalnızca starship, sudo'lu hiçbir şey yok.
rm -f "$T/bin/starship"
out="$(FANUSSHELL_OS_RELEASE=$fedora "$DEPS" --user-only </dev/null 2>&1)" || fail "--user-only başarısız: $out"
grep -q 'starship-.*-unknown-linux-musl.tar.gz' <<<"$out" || fail "--user-only starship indirmedi: $out"
grep -qE 'dnf|apt-get|pacman|sudo' <<<"$out" && fail "--user-only paket yöneticisini çağırdı: $out"

# 8c. awww paketi yoksa swww denenir; sonra kaynaktan derlenir (awww, o da olmazsa swww).
rm -f "$T/bin/awww"
out="$(FANUSSHELL_OS_RELEASE=$fedora FANUSSHELL_DRY_FAIL='install -y (awww|swww)$' "$DEPS" --yes </dev/null 2>&1)"
grep -q 'dnf install -y awww' <<<"$out" || fail "awww paketi denenmedi: $out"
grep -q 'dnf install -y swww' <<<"$out" || fail "awww yokken swww paketi denenmedi: $out"
grep -q 'git clone .*awww.git' <<<"$out" || fail "awww kaynağı alınmadı: $out"
grep -q 'git clone .*swww.git' <<<"$out" && fail "awww derlenebiliyorken swww'ye düşüldü: $out"
out="$(FANUSSHELL_OS_RELEASE=$fedora FANUSSHELL_DRY_FAIL='install -y (awww|swww)$|clone .*awww.git' "$DEPS" --yes </dev/null 2>&1)"
grep -q 'git clone .*github.com/LGFae/swww.git' <<<"$out" || fail "awww derlenemeyince swww kaynağına düşülmedi: $out"
grep -q 'target/release/swww-daemon' <<<"$out" || fail "swww kurulmadı: $out"
fake apt-cache 'echo "  Candidate: 0.57.2-1"'
out="$(FANUSSHELL_OS_RELEASE=$ubuntu "$DEPS" --yes </dev/null 2>&1)"
grep -q 'apt-get install -y awww' <<<"$out" || fail "ubuntu'da awww paketi denenmedi: $out"

# swww kuruluysa awww aranmaz.
fake swww 'exit 0'
out="$(FANUSSHELL_OS_RELEASE=$fedora "$DEPS" --yes </dev/null 2>&1)"
grep -qE 'awww|swww' <<<"$out" && fail "swww varken duvar kağıdı programı kurulmaya çalışıldı: $out"
fake awww 'exit 0'
rm -f "$T/bin/swww"

# 9. Her şey kuruluysa hiçbir şey yapılmaz (sudo parolası da istenmez).
fake rpm 'exit 0'
for c in qs matugen awww starship; do fake "$c" 'exit 0'; done
fake fc-list 'echo "Material Symbols Rounded"; echo "Rubik"'
out="$(FANUSSHELL_OS_RELEASE=$fedora "$DEPS" </dev/null 2>&1)" || fail "kurulu sistemde hata: $out"
grep -q '^+ ' <<<"$out" && fail "kurulu sistemde komut çalıştı: $out"

finish
