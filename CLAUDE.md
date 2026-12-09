# Gece Nöbeti (Oyun2)

Yatay ekranlı 3D hayatta kalma, 7 Days to Die esinli. Godot 4.7, GDScript, Android'e APK olarak çıkar. Geliştirici sadece Android telefon kullanıyor ve Türkçe konuşuyor, kısa cevap tercih ediyor.

## Yapı
- `godot/`: oyun projesi. Kod `godot/scripts/`: main (gün/gece, ışık, kamera, üretim, oyun akışı), world (arazi, kasaba, kamplar, loot, barikatlar), player (birinci şahıs, hayatta kalma değerleri, silahlar), zombie (4 tür, uyuyan zombiler), hud ve compass (7 Days to Die tarzı arayüz), minimap, sfx (ses), fx (parçacık), props (model yardımcıları). Sahneler kodla kurulur, `main.tscn` sadece `main.gd`'yi çalıştırır.
- `.github/workflows/godot-android.yml`: main'e push edince APK üretir ve Releases'e koyar. Bu dosyayı yazılan anahtar üzerinden değiştirmek çoğu zaman izin hatası verir, kullanıcı GitHub'dan elle düzenler.
- `tools/fetch_assets.sh`: tüm model, ses, simge, yazı tipi ve doku indirmeleri burada. Yeni varlık eklemek için akış dosyasını değil bu betiği düzenle. Dosya bulamazsa `exit 1` ile durur, bu bilerek.
- `godot/assets/` altındaki models, audio, icons, fonts, textures depoda tutulmaz, İNDERİLMEZ. Sadece CC0 veya serbest lisanslı kaynak kullan, `CREDITS.md`'ye ekle (atf gerektirenleri ayrı belirt).

## Kurallar
- GDScript girintisi 4 boşluk. Dosyada tab ile boşluk karıştırma.
- Tipli yaz (`var x: float = ...`). Variant'tan `:=` ile tip çıkarma, Godot bunu hata sayar.
- Oyun önce telefonda (Galaxy S9+, eski cihaz) akıcı olmalı. Ağır efekt eklersen `main.gd` içindeki otomatik kalite sistemine (`_set_q`) bağla.
- Arayüz yatay ve dokunmatik. Yeni düğmeler `hud.gd` içinde, küçük ekranda büyük ve sıkışmayan olsun.
- Oyun metinleri Türkçe.
- Kodu çalıştırıp test edemiyorsan bunu açıkça yaz. Test etmediğin şeyi çalışıyor diye söyleme.
- Test yöntemi: Godot 4.7.2'yi GitHub'dan indir (godotengine/godot releases), `tools/fetch_assets.sh` çalıştır, `godot --headless --import`, sonra `--fixed-fps 60 --quit-after N` ile çalıştır ve SCRIPT ERROR ara. `material_get_instance_shader_parameters` hatası boş (dummy) çizici gürültüsü, görmezden gel.

## Oynanış
- Gündüz: yıkık kasaba, kamplar ve açık arazide loot (odun, taş, hurda, konserve, su, bandaj, ok). Kasabada gündüz uyuyan zombiler var, 16 m yaklaşınca uyanırlar.
- Hayatta kalma: can, dayanıklılık (koşarken biter), açlık ve susuzluk (zamanla azalır, sıfırda can gider).
- Üretim (Çanta): balta seviyeleri, ok, bandaj, temiz su, zırh (3 seviye). Kısayol çubuğu: balta, yay, konserve, su, bandaj, barikat, ateş.
- Gece: zombi, koşucu, yarasa gelir. Her 3. gece dev. Zombiler barikatları kırar. Her 7. gece Kan Ayı: büyük sürü ve 3 dev.
- Her şafakta 3 becerinin biri seçilir.

## Durum ve sıradaki işler
- Godot ekransiz modda test edildi: 10 gün, loot, üretim, uyuyan zombiler, Kan Ayı, ses yükleme. Telefonda görüntü, ses ve FPS TEST EDİLMEDİ.
- Tahmin edilen, düzeltme isteyebilir: elde tutulan balta ve yayın duruşu (`player.gd` update_view), barikat modelinin yönü, kasaba binalarının çarpışma yarıçapı, Poly Haven zemin dokusunun görünümü, Android APK derlemesinin ilk adımları.
- Sırada: tabanca ve diğer silahlar, kayıt sistemi, müzik, beceri ağacı (XP), tuzak ve kule, kasaba içi mekanlar, harita büyütme, su kaynağı (göl).
