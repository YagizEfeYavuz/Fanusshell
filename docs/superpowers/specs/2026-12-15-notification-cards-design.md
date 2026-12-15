# Bildirim kartlarını güzelleştirme (kısa tasarım)

## Amaç
Bildirim kartı düz yazıdan ibaret; hangi uygulamadan geldiği, ne kadar kalacağı ve
ne kadar önemli olduğu bir bakışta anlaşılmıyor. Kart daha okunur ve daha az
dağınık olsun.

## Hedefler
- Solda yuvarlak uygulama simgesi (simge yoksa uygulamanın baş harfi).
- Başlık satırı: uygulama adı + zaman ("şimdi", "2 dk") + ✕ (her zaman silik, üstüne gelince belirgin).
- Altta ince kalan-süre çubuğu; fare kartın üstündeyken süre durur.
- Aciliyet: kritik kart `error_container` renginde, süre dolunca kapanmaz, süre çubuğu yok;
  düşük öncelikli kart daha sönük, başlığı hafif.
- Pil bildirimi için pil simgesi ("!" değil).
- Ayrı "Aç" düğmesi yok: karta tıklamak uygulamanın `default` eylemini çalıştırır;
  eylem yoksa kartı kapatır (şimdiki davranış). Diğer eylemler (ör. "Klasörde göster") chip olarak kalır.

## Hedef dışı
Kaydırarak kapatma, giriş/çıkış animasyonları, buzlu cam zemin, DND, en çok 4 balon
değişmez. Yeni bağımlılık yok.

## Kısıtlar
- Balon (`Popups.qml`) ve hızlı ayarlar listesi aynı `NotificationCard.qml`'i kullanır;
  listede süre çubuğu gizlenir.
- Renkler yalnızca `Theme` singleton'ından.

## Yaklaşımlar
1. Mevcut karta yerinde ekleme (seçildi): en az dokunuş, iki yüzeyde tutarlı.
2. Yeni bir kart bileşeni yazıp eskisini değiştirmek: gereksiz risk.
3. Balon ve listeyi ayrı iki kart yapmak: kod tekrarı.

## Onay
Kullanıcı önizlemeyi (artifact: Fanusshell bildirim önizlemesi) onayladı.

## Builder'a kalanlar
Simge çözümleme (`appIcon` → `Quickshell.iconPath`, yoksa baş harf), zaman biçimi,
"düşük öncelik" eşiği (`NotificationUrgency.Low`).
