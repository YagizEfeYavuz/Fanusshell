#!/usr/bin/env bash
# Bu bilgisayarın adı, modeli, işlemcisi vb. (JSON). Ayarlar > Hakkında bunu gösterir.
#   fanusshell sysinfo
# Sistem dosyaları FANUSSHELL_ROOT önekiyle okunur (testler sahte bir kök verir).
set -uo pipefail

ROOT="${FANUSSHELL_ROOT:-}"

first_line() { head -n1 -- "$ROOT$1" 2>/dev/null | tr -d '\r' || true; }

trim() { sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//; s/[[:space:]]+/ /g' <<<"$1"; }

# Üreticilerin doldurmadığı yer tutucu değerler boş sayılır.
clean() {
    local v
    v="$(trim "$1")"
    case "${v,,}" in
        "" | "to be filled by o.e.m." | "default string" | "system product name" | "system version" | \
            "system manufacturer" | "not applicable" | "not specified" | "none" | "unknown" | "o.e.m.") v="" ;;
    esac
    printf '%s' "$v"
}

dmi() { clean "$(first_line "/sys/class/dmi/id/$1")"; }

vendor="$(dmi sys_vendor)"
vendor="$(sed -E 's/,? *(Inc\.?|Corporation|Corp\.?|Co\.?,? *Ltd\.?|COMPUTER INC\.?|Computer)$//I' <<<"$vendor")"
product="$(dmi product_name)"
version="$(dmi product_version)"
# Lenovo'da product_name "20XW" gibi bir koddur; gerçek ad product_version'dadır.
[[ ${vendor,,} == lenovo* && -n $version ]] && product="$version"
model="$product"
if [[ -n $vendor && -n $product && ${product,,} != "${vendor,,}"* ]]; then
    model="$vendor $product"
elif [[ -z $product ]]; then
    model="$vendor"
fi

host="$(trim "$(first_line /proc/sys/kernel/hostname)")"

cpu="$(grep -m1 -E '^model name' "$ROOT/proc/cpuinfo" 2>/dev/null | sed -E 's/^[^:]*:[[:space:]]*//; s/\((R|TM)\)//g')"
cpu="$(trim "$cpu")"
cores="$(grep -c -E '^processor' "$ROOT/proc/cpuinfo" 2>/dev/null || true)"

mem=""
kb="$(awk '/^MemTotal:/ {print $2}' "$ROOT/proc/meminfo" 2>/dev/null)"
[[ $kb =~ ^[0-9]+$ ]] && mem="$(awk -v kb="$kb" 'BEGIN { printf "%.1f GiB", kb / 1048576 }')"

gpu=""
if command -v lspci >/dev/null && [[ -z $ROOT ]]; then
    gpu="$(lspci -mm 2>/dev/null | awk -F'"' '$2 ~ /VGA|3D|Display/ {print $4 " " $6}' | paste -sd'+' | sed 's/+/ + /g')"
    gpu="$(trim "$gpu")"
fi

os="$(sed -nE 's/^PRETTY_NAME="?([^"]*)"?$/\1/p' "$ROOT/etc/os-release" 2>/dev/null | head -n1)"
kernel="$(trim "$(first_line /proc/sys/kernel/osrelease)")"

jq -cn --arg host "$host" --arg model "$model" --arg cpu "$cpu" --arg cores "${cores:-0}" \
    --arg memory "$mem" --arg gpu "$gpu" --arg os "$os" --arg kernel "$kernel" \
    '{host: $host, model: $model, cpu: $cpu, cores: ($cores | tonumber? // 0), memory: $memory, gpu: $gpu, os: $os, kernel: $kernel}'
