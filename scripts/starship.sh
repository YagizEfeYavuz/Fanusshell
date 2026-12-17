#!/usr/bin/env bash
# starship istemini kabuk başlangıç dosyalarına bağlar (bash, varsa zsh ve fish).
# Dosyalara yalnızca işaretli bir blok eklenir; blok dışına dokunulmaz.
#
#   starship.sh wire     bloğu ekle (tekrar çalıştırmak bloğu çoğaltmaz) + ayar dosyası yoksa yarat
#   starship.sh unwire   bloğu kaldır
#   starship.sh status   hangi dosyalarda bağlı
set -euo pipefail
HERE="$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")"
REPO="$(dirname -- "$HERE")"
. "$HERE/i18n.sh"

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
ORIG="$DATA_HOME/fanusshell/rc-original" # her dosyanın ilk hali, bir kez saklanır
BEGIN="# >>> fanusshell starship >>>"
END="# <<< fanusshell starship <<<"

# Kabuk türü -> dosya. bash her zaman; zsh ve fish yalnızca kullanılıyorsa (dosya var ya da giriş kabuğu).
targets() {
    echo "bash $HOME/.bashrc"
    if [[ -e $HOME/.zshrc || ${SHELL:-} == */zsh ]]; then echo "zsh ${ZDOTDIR:-$HOME}/.zshrc"; fi
    if [[ -e $CONFIG_HOME/fish/config.fish || ${SHELL:-} == */fish ]]; then echo "fish $CONFIG_HOME/fish/config.fish"; fi
}

block() { # $1 = kabuk
    echo "$BEGIN"
    echo "$(t "# Fanusshell ekledi. Kaldırmak için: fanusshell starship unwire" "# Added by Fanusshell. To remove: fanusshell starship unwire")"
    case $1 in
        fish) echo "if command -v starship >/dev/null 2>&1; starship init fish | source; end" ;;
        *) echo "if command -v starship >/dev/null 2>&1; then eval \"\$(starship init $1)\"; fi" ;;
    esac
    echo "$END"
}

has_block() { [[ -f $1 ]] && grep -qxF -- "$BEGIN" "$1"; }

strip_block() { # $1 = dosya; bloğu çıkarılmış hali stdout'a
    awk -v b="$BEGIN" -v e="$END" '$0 == b { skip = 1; next } $0 == e { skip = 0; next } !skip' "$1"
}

wire() {
    local shell file tmp
    while read -r shell file; do
        [[ -e $file ]] && file="$(readlink -f -- "$file")" # dotfile yöneticisinin bağını bozma
        has_block "$file" && continue
        mkdir -p -- "$(dirname -- "$file")"
        if [[ -e $file && ! -e $ORIG/$(basename -- "$file") ]]; then
            mkdir -p -- "$ORIG"
            cp -a -- "$file" "$ORIG/$(basename -- "$file")"
        fi
        tmp="$(mktemp "$file.XXXXXX")"
        if [[ -f $file ]]; then
            cat -- "$file" >"$tmp"
            # Son satır \n ile bitmiyorsa blok yapışmasın ($(...) sondaki \n'i atar).
            [[ -s $file && -n $(tail -c1 -- "$file") ]] && echo >>"$tmp"
            chmod --reference="$file" -- "$tmp"
        else
            chmod 644 -- "$tmp"
        fi
        block "$shell" >>"$tmp"
        mv -- "$tmp" "$file"
        echo "$(t "starship bağlandı: $file" "starship wired: $file")"
    done < <(targets)
    # Ayar dosyası: kullanıcınınkine dokunma.
    if [[ ! -e ${STARSHIP_CONFIG:-$CONFIG_HOME/starship.toml} ]]; then
        mkdir -p -- "$(dirname -- "${STARSHIP_CONFIG:-$CONFIG_HOME/starship.toml}")"
        cp -- "$REPO/starship/starship.toml" "${STARSHIP_CONFIG:-$CONFIG_HOME/starship.toml}"
        echo "$(t "starship ayarı yazıldı: ${STARSHIP_CONFIG:-$CONFIG_HOME/starship.toml}" "starship config written: ${STARSHIP_CONFIG:-$CONFIG_HOME/starship.toml}")"
    fi
}

unwire() {
    local shell file tmp
    while read -r shell file; do
        [[ -e $file ]] && file="$(readlink -f -- "$file")"
        has_block "$file" || continue
        tmp="$(mktemp "$file.XXXXXX")"
        strip_block "$file" >"$tmp"
        chmod --reference="$file" -- "$tmp"
        mv -- "$tmp" "$file"
        echo "$(t "starship kaldırıldı: $file" "starship removed: $file")"
    done < <(targets)
}

status() {
    local shell file
    while read -r shell file; do
        if has_block "$file"; then echo "$shell: $(t "bağlı" "wired") ($file)"; else echo "$shell: $(t "bağlı değil" "not wired") ($file)"; fi
    done < <(targets)
}

case "${1:-status}" in
    wire) wire ;;
    unwire) unwire ;;
    status) status ;;
    *) echo "usage: starship.sh wire|unwire|status" >&2; exit 2 ;;
esac
