# fanusshell update: sahte uzak depo ve sahte release yanıtıyla.
. "$(dirname -- "$0")/lib.sh"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
g() { git -c init.defaultBranch=main "$@"; }

remote="$T/remote.git" seed="$T/seed" work="$T/work"
g init -q --bare "$remote"
g init -q "$seed"
mkdir -p "$seed/scripts"
cp -- "$REPO/scripts/update.sh" "$REPO/scripts/i18n.sh" "$seed/scripts/"
printf '#!/usr/bin/env bash\necho "install-ran" >>"$LOG"\n' >"$seed/scripts/install.sh"
chmod +x "$seed/scripts/"*.sh
echo 1.5 >"$seed/VERSION"
g -C "$seed" add -A && g -C "$seed" commit -q -m v1.5 && g -C "$seed" tag v1.5
g -C "$seed" remote add origin "$remote"
g -C "$seed" push -q origin main --tags
g clone -q "$remote" "$work"
echo 1.6 >"$seed/VERSION"
g -C "$seed" commit -q -am v1.6 && g -C "$seed" tag v1.6
g -C "$seed" push -q origin main --tags

upd() { "$work/scripts/update.sh" "$@"; }
release() { printf '{"tag_name":"%s"}' "$1" >"$T/latest.json"; export FANUSSHELL_RELEASE_URL="file://$T/latest.json"; }
field() { jq -r ".$1" <<<"$2"; }

# Yeni release var.
release v1.6
out="$(upd check)"
[[ $(field state "$out") == available && $(field latest "$out") == 1.6 && $(field current "$out") == 1.5 ]] ||
    fail "yeni release görünmedi: $out"

# Yerel değişiklik varken güncelleme durur.
echo x >>"$work/VERSION"
if upd apply >/dev/null 2>&1; then fail "kirli çalışma alanında güncelledi"; fi
not_logged install-ran
g -C "$work" checkout -q -- VERSION

# Yerel commit varken güncelleme durur (ileri sarma mümkün değil).
echo local >"$work/local.txt"
g -C "$work" add -A && g -C "$work" commit -q -m local
if upd apply >/dev/null 2>&1; then fail "yerel commit varken güncelledi"; fi
not_logged install-ran
g -C "$work" reset -q --hard HEAD~1

# Güncelle.
upd apply >/dev/null 2>&1 || fail "güncelleme başarısız"
logged install-ran
[[ $(tr -d '[:space:]' <"$work/VERSION") == 1.6 ]] || fail "VERSION 1.6 olmadı"
out="$(upd check)"
[[ $(field state "$out") == current ]] || fail "güncelleme sonrası 'current' beklenirdi: $out"

# Daha eski release yayımlanmışsa düşürme yok.
release v1.4
[[ $(field state "$(upd check)") == current ]] || fail "eski release 'current' olmalı"

# origin release'i taşımıyorsa (ör. bir fork'tan klonlanmış) etiket asıl depodan alınır.
fork="$T/fork.git" work2="$T/work2"
g clone -q --bare "$remote" "$fork"
g -C "$fork" tag -d v1.6 >/dev/null
g clone -q "$fork" "$work2"
g -C "$work2" reset -q --hard v1.5
: >"$LOG"
release v1.6
FANUSSHELL_GIT_URL="$remote" "$work2/scripts/update.sh" apply >/dev/null 2>&1 || fail "fork'tan klonlanmış repo güncellenemedi"
logged install-ran
[[ $(tr -d '[:space:]' <"$work2/VERSION") == 1.6 ]] || fail "fork kurulumunda VERSION 1.6 olmadı"

# Ağ yok / bozuk yanıt / zararlı etiket.
export FANUSSHELL_RELEASE_URL="file://$T/yok.json"
[[ $(field state "$(upd check)") == offline ]] || fail "ağ yokken 'offline' beklenirdi"
release 'v1.7; touch pwned'
[[ $(field state "$(upd check)") == offline ]] || fail "geçersiz etiket reddedilmeli"
[[ ! -e $work/pwned && ! -e $T/pwned ]] || fail "etiket komut olarak çalıştı"
printf 'not json' >"$T/latest.json"
export FANUSSHELL_RELEASE_URL="file://$T/latest.json"
[[ $(field state "$(upd check)") == offline ]] || fail "bozuk yanıt 'offline' olmalı"
finish
