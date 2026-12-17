# starship.sh: kabuk dosyalarına işaretli blok ekler/çıkarır; kullanıcının dosyalarını bozmaz.
. "$(dirname -- "$0")/lib.sh"
SS="$REPO/scripts/starship.sh"
export SHELL=/bin/bash
BEGIN="# >>> fanusshell starship >>>"

# 1. Boş sistemde: .bashrc yaratılır, blok bir kez, ayar dosyası kopyalanır.
"$SS" wire >/dev/null
[[ $(grep -cxF "$BEGIN" "$HOME/.bashrc") == 1 ]] || fail ".bashrc'de blok yok"
grep -q 'starship init bash' "$HOME/.bashrc" || fail "bash init yok"
[[ -f $XDG_CONFIG_HOME/starship.toml ]] || fail "starship.toml yazılmadı"
[[ ! -e $HOME/.zshrc && ! -e $XDG_CONFIG_HOME/fish ]] || fail "kullanılmayan kabuğa dosya yaratıldı"
bash -n "$HOME/.bashrc" || fail ".bashrc geçersiz"

# 2. İkinci çalıştırma bloğu çoğaltmaz.
"$SS" wire >/dev/null
[[ $(grep -cxF "$BEGIN" "$HOME/.bashrc") == 1 ]] || fail "blok çoğaldı"

# 3. Var olan içerik ve ayar korunur; son satırı \n'siz biten dosya bozulmaz; ilk hali saklanır.
rm -f "$HOME/.bashrc"
printf 'alias ll="ls -l"\nexport A=1' >"$HOME/.bashrc"
chmod 640 "$HOME/.bashrc"
echo 'add_newline = false' >"$XDG_CONFIG_HOME/starship.toml"
"$SS" wire >/dev/null
head -n2 "$HOME/.bashrc" | grep -q '^export A=1$' || fail "var olan satırlar bozuldu: $(cat "$HOME/.bashrc")"
grep -qxF "$BEGIN" "$HOME/.bashrc" || fail "blok satır başında değil"
[[ $(stat -c %a "$HOME/.bashrc") == 640 ]] || fail "izinler değişti"
[[ $(cat "$XDG_CONFIG_HOME/starship.toml") == 'add_newline = false' ]] || fail "kullanıcının starship.toml'u ezildi"
[[ $(cat "$XDG_DATA_HOME/fanusshell/rc-original/.bashrc") == $'alias ll="ls -l"\nexport A=1' ]] || fail "ilk hali saklanmadı"

# 4. zsh ve fish yalnızca kullanılıyorsa (dosyaları varsa) bağlanır.
touch "$HOME/.zshrc"
mkdir -p "$XDG_CONFIG_HOME/fish" && touch "$XDG_CONFIG_HOME/fish/config.fish"
"$SS" wire >/dev/null
grep -q 'starship init zsh' "$HOME/.zshrc" || fail "zsh bağlanmadı"
grep -q 'starship init fish | source' "$XDG_CONFIG_HOME/fish/config.fish" || fail "fish bağlanmadı"
"$SS" status | grep -c 'wired\|bağlı' | grep -q 3 || fail "status 3 kabuk göstermedi: $("$SS" status)"

# 5. Bağlı bir bashrc'yi gerçekten çalıştırınca starship yoksa sessiz, varsa init çağrılır.
out="$(env -i PATH=/usr/bin:/bin bash --noprofile --rcfile "$HOME/.bashrc" -ic 'echo ok' 2>&1)"
[[ $out == *ok* ]] || fail "starship'siz kabuk hata verdi: $out"
fake starship 'if [[ $1 == init ]]; then echo "echo STARSHIP-INIT-$2"; fi'
out="$(PATH="$T/bin:/usr/bin:/bin" bash --noprofile --rcfile "$HOME/.bashrc" -ic 'true' 2>&1)"
grep -q 'STARSHIP-INIT-bash' <<<"$out" || fail "starship init çalışmadı: $out"

# 6. unwire yalnızca bloğu çıkarır; sembolik bağlı dosyada bağı korur.
"$SS" unwire >/dev/null
for f in "$HOME/.bashrc" "$HOME/.zshrc" "$XDG_CONFIG_HOME/fish/config.fish"; do
    grep -q fanusshell "$f" && fail "blok kalmış: $f"
done
head -n2 "$HOME/.bashrc" | grep -q '^export A=1$' || fail "unwire kullanıcı satırlarını bozdu"
mkdir -p "$T/dots" && mv "$HOME/.zshrc" "$T/dots/zshrc" && ln -s "$T/dots/zshrc" "$HOME/.zshrc"
"$SS" wire >/dev/null
[[ -L $HOME/.zshrc ]] || fail "sembolik bağ bozuldu"
grep -q 'starship init zsh' "$T/dots/zshrc" || fail "bağın hedefine yazılmadı"

finish
