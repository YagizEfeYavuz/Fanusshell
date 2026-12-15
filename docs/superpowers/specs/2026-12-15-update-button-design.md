# Ayarlarda güncelleme düğmesi (kısa tasarım)

## Amaç
Kullanıcı terminal açmadan Fanusshell'i GitHub'daki **en son yayımlanmış release**'e
güncelleyebilsin. Sürüm 1.5 bu özellikle çıkacak; yarım commit'ler kullanıcıya ulaşmasın.

## Hedefler
- `VERSION` dosyası (1.5) tek sürüm kaynağı; Ayarlar > Hakkında sayfasında görünür.
- `fanusshell update check`: GitHub `releases/latest` etiketine bakar, JSON basar
  (`state`: `available` | `current` | `offline`, `current`, `latest`).
- `fanusshell update` (apply): yeni release varsa repoyu o etikete ileri sarar
  (`git merge --ff-only`), sonra `install.sh` çalıştırır (yedek + doğrulama orada).
- Hakkında sayfası: sürüm, "Güncellemeleri denetle", yeni sürüm varsa "Güncelle".

## Hedef dışı
`main` dalını çekmek, otomatik/arka plan güncelleme, prerelease, sürüm düşürme.

## Kısıtlar / güvenlik
- Yerel değişiklik ya da repoda yerel commit varsa güncelleme durur, hiçbir şey ezilmez.
- Etiket yalnızca `^v?[0-9]+(\.[0-9]+)*$` ise kabul edilir (API yanıtı git komutuna gitmeden doğrulanır).
- Ağ yoksa hata verir, durum bozulmaz. Geri dönüş: `fanusshell restore`.
- Yeni bağımlılık yok (curl, jq, git zaten gerekli).

## Yaklaşımlar
1. `git` + `releases/latest` API (seçildi): mevcut kurulum modeline uyar, test edilebilir.
2. Release arşivini indirip repoya açmak: git geçmişini bozar.
3. Etiketleri `git ls-remote` ile okumak: "release" değil "etiket" olur; kullanıcı release istedi.

## Onay
Kullanıcı: "Düğme en son çıkan release'i çeksin."
