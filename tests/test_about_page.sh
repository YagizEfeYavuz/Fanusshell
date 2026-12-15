# Ayarlar > Hakkında: sürüm, denetim ve güncelle düğmesinin akışı (sahte fanusshell ile).
. "$(dirname -- "$0")/lib.sh"
mkdir -p "$HOME/.local/bin"
cat >"$HOME/.local/bin/fanusshell" <<SH
#!/usr/bin/env bash
echo "fanusshell \$*" >>"$LOG"
case "\$*" in
    "update version") echo 1.5 ;;
    "update check") echo '{"state":"available","current":"1.5","latest":"1.6"}' ;;
    "update") ;;
esac
SH
chmod +x "$HOME/.local/bin/fanusshell"
run_qml about_page
logged '^fanusshell update check'
logged '^fanusshell update$'
finish
