# Gece Nöbeti (Oyun2)

Yatay ekranlı 3D hayatta kalma, 7 Days to Die esinli. Godot 4.7, GDScript, Android'e APK olarak çıkar.

## Yapı
- `godot/`: oyun projesi. Kod `godot/scripts/` içinde: main (gün/gece, ışık, kamera, oyun akışı), world (arazi, loot kampları, barikatlar), player, zombie (4 tür), hud, minimap, sfx (ses), fx (parçacık), props (model yardımcıları). Sahneler kodla kurulur, `main.tscn` sadece `main.gd`'yi çalıştırır.
- `.github/workflows/godot-android.yml`: main'e push edince APK üretir ve Releases'e koyar.
- Modeller (`godot/assets/models/*.glb`) ve sesler (`godot/assets/audio/*.ogg`) depoda tutulmaz, İNDERİLMEZ. Derleme sırasında CC0 GitHub depolarından indirilir. Yeni model ya da ses eklenecekse hem `godot-android.yml` indirme adımına hem `CREDITS.md`'ye ekle. Sadece CC0 veya serbest lisanslı kaynak kullan. İndirme adımı dosya bulamazsa `exit 1` ile durur, bu bilerek.

## Kurallar
- GDScript girintisi 4 boşluk. Dosyada tab ile boşluk karıştırma.
- Tipli yaz (`var x: float = ...`). Variant'tan `:=` ile tip çıkarma, Godot bunu hata sayar.
- Oyun önce telefonda (Galaxy S9+, eski cihaz) akıcı olmalı. Ağır efekt eklersen `main.gd` içindeki otomatik kalite sistemine (`_set_q`) bağla.
- Arayüz yatay ve dokunmatik. Yeni düğmeler `hud.gd` içinde, küçük ekranda büyük ve sıkışmayan olsun.
- Oyun metinleri Türkçe.
- Kodu çalıştırıp test edemiyorsan bunu açıkça yaz. Test etmediğin şeyi çalışıyor diye söyleme.
- Akış dosyalarını (`.github/workflows/`) sadece isteğe göre değiştir.

## Oynanış
- Gündüz: loot kutularını (sandık, kasa, varil) aç, ağaç ve taş topla, çalıdan can kazan, ateş (5 odun + 2 taş) ve barikat (4 odun) kur.
- Gece: zombi, koşucu, yarasa gelir. Her 3. gece dev. Zombiler barikatları kırar. Her 7. gece Kan Ayı: büyük sürü ve 3 dev.
- Her şafakta 3 güçten biri seçilir.
- Sırada: sınıf seçimi, daha fazla yapı (kule, tuzak), silah çeşitleri, kayıt sistemi, müzik.
