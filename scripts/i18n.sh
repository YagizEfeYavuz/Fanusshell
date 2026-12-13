# Betiklerin ortak dil yardımcıları; `source` edilir.
# Dil: ~/.config/fanusshell/lang (tr|en|auto). auto: tr_* sistem dili -> tr, gerisi en.
fanusshell_lang() {
    local choice system
    choice="$(cat "${XDG_CONFIG_HOME:-$HOME/.config}/fanusshell/lang" 2>/dev/null || true)"
    case "$choice" in
        tr | en) echo "$choice" ;;
        *)
            system="${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}"
            [[ $system == tr* ]] && echo tr || echo en
            ;;
    esac
}

t() { # t "Türkçe" "English"
    [[ $(fanusshell_lang) == tr ]] && printf '%s' "$1" || printf '%s' "$2"
}
