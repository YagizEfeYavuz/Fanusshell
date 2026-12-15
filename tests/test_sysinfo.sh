# fanusshell sysinfo: sahte /sys, /proc ve /etc ile.
. "$(dirname -- "$0")/lib.sh"
root="$T/root"
mkdir -p "$root/sys/class/dmi/id" "$root/proc/sys/kernel" "$root/etc"
export FANUSSHELL_ROOT="$root"
run() { "$REPO/scripts/sysinfo.sh"; }
val() { jq -r ".$1" <<<"$OUT"; }
expect() { [[ $(val "$1") == "$2" ]] || fail "$1: '$(val "$1")' beklenen '$2'"; }

printf 'ASUSTeK COMPUTER INC.\n' >"$root/sys/class/dmi/id/sys_vendor"
printf 'ROG Zephyrus G14 GA402\n' >"$root/sys/class/dmi/id/product_name"
printf 'ZEPHYRUS\n' >"$root/proc/sys/kernel/hostname"
printf '6.12.1-arch1\n' >"$root/proc/sys/kernel/osrelease"
printf 'processor : 0\nmodel name\t: AMD Ryzen(TM) 9  6900HS with Radeon Graphics\nprocessor : 1\nmodel name : x\n' >"$root/proc/cpuinfo"
printf 'MemTotal:       16384000 kB\n' >"$root/proc/meminfo"
printf 'NAME="Arch Linux"\nPRETTY_NAME="Arch Linux"\n' >"$root/etc/os-release"
OUT="$(run)"
expect model "ASUSTeK ROG Zephyrus G14 GA402"
expect host ZEPHYRUS
expect cpu "AMD Ryzen 9 6900HS with Radeon Graphics"
expect cores 2
expect memory "15.6 GiB"
expect os "Arch Linux"
expect kernel 6.12.1-arch1

# Lenovo: gerçek ad product_version'da, product_name kod.
printf 'LENOVO\n' >"$root/sys/class/dmi/id/sys_vendor"
printf '21HM\n' >"$root/sys/class/dmi/id/product_name"
printf 'ThinkPad X1 Carbon Gen 11\n' >"$root/sys/class/dmi/id/product_version"
OUT="$(run)"; expect model "LENOVO ThinkPad X1 Carbon Gen 11"

# Yer tutucu değerler boş sayılır; dosyalar hiç yoksa da çökmez.
printf 'To Be Filled By O.E.M.\n' >"$root/sys/class/dmi/id/sys_vendor"
printf 'System Product Name\n' >"$root/sys/class/dmi/id/product_name"
rm -f "$root/sys/class/dmi/id/product_version"
OUT="$(run)"; expect model ""
rm -rf "$root/sys" "$root/proc/cpuinfo" "$root/proc/meminfo" "$root/etc"
OUT="$(run)" || fail "dosyalar yokken çıkış hatası"
expect cpu ""; expect cores 0; expect memory ""
jq -e . <<<"$OUT" >/dev/null || fail "JSON değil"
finish
