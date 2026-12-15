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
    sysinfo) echo '{"host":"zephyrus","model":"ASUS ROG","cpu":"AMD Ryzen 9","cores":16,"memory":"15.6 GiB","gpu":"","os":"Arch Linux","kernel":"6.12"}' ;;
esac
SH
chmod +x "$HOME/.local/bin/fanusshell"
run_qml about_page
logged '^fanusshell sysinfo'
logged '^fanusshell update check'
logged '^fanusshell update$'
finish
