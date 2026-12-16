# Görsel taslak brifingi (2026-12-15)

Amaç: ürün sahibinin **görerek ve dokunarak** karşılaştıracağı üç ayrı arayüz yönü. Sözü: uygulama "hem görsel açıdan hem de işlevsellik olarak iyi olmak zorunda"; SRS ve mevcut kod değiştirilemez değil.
Davranış kuralları: `docs/tur1-kararlar.md` §2. Bir kuralı bozmak daha iyi sonuç veriyorsa bozun ve teslim mesajında gerekçesiyle söyleyin.

## Teslim
Tek, kendi kendine yeten HTML dosyası: telefonda çalışan uygulama gibi davranan etkileşimli prototip. Dosya bir iframe içinde yaklaşık 390×800 gösterilecek; **telefon çerçevesi, açıklama metni veya tanıtım başlığı çizmeyin**, uygulama bütün alanı kaplasın. 360 genişlikte de taşmasın.
- Tema: kök öğede `data-theme="light|dark"`. `#light` / `#dark` adres parçasıyla ve `hashchange` ile değişsin; parça yoksa sistem teması. Uygulamanın içine karşılaştırma düğmesi koymayın.
- Dış kaynak yalnız Google Fonts (yedek yazı tipiyle). Kitaplık yok, görsel dosya yok; ikonlar satır içi SVG. `alert/confirm/prompt` yok, depolama yok.
- Metin en az 12px, dokunma alanı en az 44px, kontrast metinde 4,5:1. `prefers-reduced-motion` gözetilsin. Emoji yok.
- Flutter'da makul emekle yapılabilir olsun: bulanıklaştırma, 3B ve karmaşık maske kullanmayın.

## Ekranlar ve çalışması gereken etkileşimler
1. **Bugün** (açılış): ilerleme, geçmişten kalanlar, görevler, alışkanlıklar, hedefler, tamamlananlar. İşaretle / geri al, ilerleme canlı değişsin; sil + "Geri al"; yarına taşı.
2. **Hızlı ekleme:** `+` → yaz → Ekle (Enter da). Tür ve gün seçimi isteğe bağlı; art arda eklenebilsin.
3. **Kayıt ayrıntısı/düzenleme:** kayda dokununca; en az görev ve alışkanlık için.
4. **Hafta:** gün şeridi, seçili günün listesi, hafta özeti, alışkanlık sonuçları. Geçmiş gün işaretlenebilsin.
5. **Gün özeti:** sonuç, kalanlar, "Hepsini yarına al". Hepsi bitince kapanış anı.
6. **Notlar:** bugünün notu ve geçmiş günler.
7. Boş gün: Hafta'da boş bir güne dokununca görülebilsin.
Ayarlar yalnız menüde ad olarak dursun. Bildirim, saat aralığı, hesap ve rozet yok.

## Ortak örnek içerik (üç taslakta aynı)
Bugün: 15 Aralık 2026 Salı.
- Geçmişten kalan: "Elektrik faturasını öde" (Pazartesi, yüksek)
- Görevler: "Sunumun son hâlini gönder" (yüksek, zorunlu), "Dişçiden randevu al" (orta), "Kargoyu teslim et" (orta, bitti), "Masayı topla" (düşük, bitti)
- Alışkanlıklar: "Kitap oku" (haftada 5; Pzt yapıldı; 4 haftadır tutuyor), "Yürüyüş" (haftada 3; Pzt yapıldı, bugün yapıldı; son 8 haftanın 6'sı), "Su iç" (her gün; Pzt yapılmadı)
- Hedefler: "İngilizce B2 sınavını geç" (20 Ocak 2027, 36 gün), "Bitirme raporunu tamamla" (22 Aralık, 7 gün)
- Yarın: "Kütüphane kitaplarını iade et" (orta), "Haftalık alışveriş" (düşük). Perşembe: "Ekip toplantısına hazırlan" (yüksek). Cuma, Cumartesi boş. Pazar: "Haftayı planla" (orta).
- Pazartesi: 4 görevin 3'ü bitti (bitmeyen: elektrik faturası).
- Notlar: 14 Aralık "Sunum provası iyi geçti, sonuç slaytını kısalt." · 12 Aralık "Kitap bitti, sıradaki: Saatleri Ayarlama Enstitüsü." · 9 Aralık "Yürüyüş rotası: sahil, 40 dakika."

## Denetim
Yerel Chrome'u başsız çalıştırıp açık/koyu ve 360/390 genişlikte ekran görüntüsü alın, bakın, düzeltin. Görüntüler ve geçici dosyalar scratchpad'de kalsın. Etkileşimleri gerçekten deneyin. Yalnız kendi HTML dosyanızı yazın; uygulama koduna, git'e, cihaza dokunmayın, yayımlamayın.
