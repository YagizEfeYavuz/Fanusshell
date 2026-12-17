#!/usr/bin/env bash
# Fanusshell'i GitHub'daki en son yayımlanmış release'e günceller.
#   fanusshell update check   -> JSON: {"state":"available|current|offline","current":"1.5","latest":"1.6"}
#   fanusshell update version -> kurulu sürüm
#   fanusshell update [apply] -> yeni release varsa repoyu o etikete ileri sarar ve install.sh çalıştırır
set -euo pipefail

. "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/i18n.sh"

REPO="$(dirname -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")")"
RELEASE_URL="${FANUSSHELL_RELEASE_URL:-https://api.github.com/repos/YagizEfeYavuz/Fanusshell/releases/latest}"
# Release'ler bu depoda yayımlanır; origin'de (ör. bir fork'ta) etiket yoksa buradan alınır.
GIT_URL="${FANUSSHELL_GIT_URL:-https://github.com/YagizEfeYavuz/Fanusshell.git}"

die() {
    echo "$*" >&2
    exit 1
}

current() {
    local v
    v="$(tr -d '[:space:]' <"$REPO/VERSION" 2>/dev/null || true)"
    v="${v#v}"
    echo "${v:-0}"
}

# En son release'in etiketi ("v1.6"); ağ yok, yanıt bozuk ya da etiket beklenmedikse boş.
latest_tag() {
    local tag
    tag="$(curl -fsS --max-time 10 -H 'Accept: application/vnd.github+json' "$RELEASE_URL" 2>/dev/null |
        jq -r '.tag_name // empty' 2>/dev/null)" || return 0
    [[ $tag =~ ^v?[0-9]+(\.[0-9]+)*$ ]] && echo "$tag"
    return 0
}

# $1 sürümü $2'den yeni mi?
newer() {
    [[ $1 != "$2" && $(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -n1) == "$1" ]]
}

check() { # JSON basar; $TAG ve $STATE'i de ayarlar
    local cur latest
    cur="$(current)"
    TAG="$(latest_tag)"
    latest="${TAG#v}"
    if [[ -z $TAG ]]; then
        STATE=offline
    elif newer "$latest" "$cur"; then
        STATE=available
    else
        STATE=current
    fi
    jq -cn --arg state "$STATE" --arg current "$cur" --arg latest "$latest" \
        '{state: $state, current: $current, latest: $latest}'
}

apply() {
    check >/dev/null
    case "$STATE" in
        offline) die "$(t "GitHub'a ulaşılamadı; güncelleme yapılmadı." "Could not reach GitHub; nothing was updated.")" ;;
        current)
            echo "$(t "Zaten güncel: $(current)" "Already up to date: $(current)")"
            return 0
            ;;
    esac
    git -C "$REPO" rev-parse --git-dir >/dev/null 2>&1 ||
        die "$(t "Bu kurulum bir git deposu değil; elle güncelle." "This install is not a git checkout; update it by hand.")"
    if [[ -n $(git -C "$REPO" status --porcelain --untracked-files=no) ]]; then
        die "$(t "Repoda kaydedilmemiş değişiklik var; güncelleme durduruldu. Önce commit'le ya da geri al." "The repository has uncommitted changes; update stopped. Commit or discard them first.")"
    fi
    echo "$(t "==> $TAG indiriliyor" "==> Fetching $TAG")"
    git -C "$REPO" fetch --quiet origin "refs/tags/$TAG:refs/tags/$TAG" 2>/dev/null ||
        git -C "$REPO" fetch --quiet "$GIT_URL" "refs/tags/$TAG:refs/tags/$TAG" ||
        die "$(t "Release indirilemedi." "Could not fetch the release.")"
    git -C "$REPO" merge --quiet --ff-only "refs/tags/$TAG" ||
        die "$(t "Repoda sana ait commit'ler var; ileri sarılamadı. Güncelleme durduruldu." "The repository has commits of your own, so it cannot fast-forward. Update stopped.")"
    "$REPO/scripts/install.sh" </dev/null
    notify-send -a Fanusshell "$(t "Fanusshell güncellendi" "Fanusshell updated")" "${TAG#v}" 2>/dev/null || true
    echo "$(t "Güncellendi: ${TAG#v}. Geri dönmek için: fanusshell restore" "Updated to ${TAG#v}. To go back: fanusshell restore")"
}

case "${1:-apply}" in
    check) check ;;
    version) current ;;
    apply) apply ;;
    *) die "usage: fanusshell update [check|version|apply]" ;;
esac
