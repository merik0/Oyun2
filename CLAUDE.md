# Gece Nöbeti (Oyun2)

Yatay ekranlı 3D hayatta kalma + roguelike. Godot 4.7, GDScript, Android'e APK olarak çıkar.

## Yapı
- `godot/`: oyun projesi. Kod `godot/scripts/` içinde (main, world, player, zombie, hud, props). Sahneler kodla kurulur, `main.tscn` sadece `main.gd`'yi çalıştırır.
- `.github/workflows/godot-android.yml`: main'e push edince APK üretir ve Releases'e koyar.
- Modeller (`godot/assets/models/*.glb`) depoda tutulmaz, İNDERİLMEZ. Derleme sırasında CC0 GitHub depolarından indirilir. Yeni model eklenecekse hem `godot-android.yml` indirme adımına hem `CREDITS.md`'ye ekle. Sadece CC0 veya serbest lisanslı model kullan.

## Kurallar
- GDScript girintisi 4 boşluk. Dosyada tab ile boşluk karıştırma.
- Tipli yaz (`var x: float = ...`). Variant'tan `:=` ile tip çıkarma, Godot bunu hata sayar.
- Oyun önce telefonda (Galaxy S9+, eski cihaz) akıcı olmalı. Ağır efekt eklersen `main.gd` içindeki otomatik kalite sistemine (`_set_q`) bağla.
- Arayüz yatay ve dokunmatik. Yeni düğmeler `hud.gd` içinde, küçük ekranda büyük ve sıkışmayan olsun.
- Oyun metinleri Türkçe.
- Kodu çalıştırıp test edemiyorsan bunu açıkça yaz. Test etmediğin şeyi çalışıyor diye söyleme.
- Akış dosyalarını (`.github/workflows/`) sadece isteğe göre değiştir.

## Oynanış özeti
- Günün ilk yarısı: ağaç ve taş toplamak, çalıdan can kazanmak, ateş kurmak (5 odun, 2 taş).
- Gece: zombi, koşucu, yarasa ve her 3. gece dev gelir. Her şafakta 3 güçten biri seçilir.
- Sırada: sınıf seçimi, yapım/bina, boss çeşitleri, kayıt sistemi, ses.
