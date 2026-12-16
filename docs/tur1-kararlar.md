# DailyFocus: Tur 1 karar dokümanı

Tarih: 2026-12-15 · Proje Yöneticisi. Girdi: `docs/tur1-ekler/ajan2…5` ve dört rolün taslağa itirazları (§5).
**Durum:** Ekip kararları ve ürün sahibinin yanıtları (§6) işlendi. Uygulama kodu henüz değişmedi.
**İlke (ürün sahibi, 2026-12-15):** SRS ve mevcut kod değiştirilemez değildir; ikisi de girdidir. Ölçü, uygulamanın hem görsel hem işlevsel olarak iyi olmasıdır. Buradaki kurallar da daha iyisi gösterilirse değişir.
Raporlarla bu belge çelişirse bu belge geçerlidir.

## 1. Temel kararlar
- K1. Flutter 3.41.7 ve aynı repo. `lib/` yeni yapıyla yazılır; iskelet korunur. Yalnız Android desteklenir, diğer platform klasörlerine dokunulmaz.
- K2. Tamamlama gün bazında kaydedilir. Durum, haftalık sayı ve seri saklanmaz, kayıttan hesaplanır. (SRS §7.1'den sapma)
- K3. Veritabanı drift, durum yönetimi provider. Her şema değişikliği migration ve testiyle gelir; kodda veritabanı silen satır bulunmaz.
- K4. Üç sekme (Bugün, Hafta, Notlar), tek `+`, `⋮` menüsü (Gün özeti, Ayarlar). Yeni özellik yeni düğme getirmez.
- K5. Renkler yalnız temadan, arayüz Türkçe, erişilebilirlik testleri sürüm engeli.
- K6. "Şimdi" tek saat kaynağından gelir. Gün 00:00'da biter, hafta pazartesi başlar.

## 2. Davranış kuralları
**Görev ve taşıma**
- D1. Geçmişte kalan görev otomatik taşınmaz, kaybolmaz; Bugün'ün üstünde bekler (en çok 2 satır, sonra "N tane daha").
- D2. Geçmiş günden taşınan görev o günün oranında "yapılmadı" olarak kalır.
- D3. Bugünden ileri taşıma kaçırma sayılmaz ve orandan çıkar, ama kaydedilir ve özette ayrıca yazar: "3/3 bitti · 4 iş yarına taşındı". Böylece %100 yanıltmaz, sabah yapılan planlama da cezalandırılmaz.
- D4. Taşıma kaydı tabloda kaynak günle tutulur. İş asıl gününe dönerse kayıt silinir. "Yarın" her zaman bugünün ertesidir.
- D5. Eklemede ve taşımada geçmiş tarih seçilemez. Tamamlanmış kaydın tarihi kilitlidir.

**Tamamlama**
- D6. Gecikenler'deki kutu bugüne, geçmiş gün görünümündeki kutu o güne yazar. Geçmiş oran yalnız böyle açık bir düzeltmeyle değişir.
- D7. Gelecek güne tamamlama yazılmaz; alışkanlık başladığı günden öncesine işaretlenemez.
- D8. İşlem, ekranda gösterilen güne yazılır (gece yarısı yarışı).

**Silme ve tür değişimi**
- D9. "Tamamlananları temizle" kalkar; her silmede "Geri al" olur.
- D10. Silme `deleted_day` yazar: kayıt listelerden çıkar, silindiği günden önceki oranlarda kalır. "Geri al" süresi geçince başlık ve açıklama metni boşaltılır; yalnız sayım için gereken satır kalır.
- D11. Görev↔hedef değişimi serbest. Alışkanlığa ya da alışkanlıktan geçiş yalnız geçmişi olmayan kayıtta; yoksa yeni kayıt açılır.

**Oran ve özet**
- D12. Günlük orana görev ve hedef girer, alışkanlık girmez. Hedef yalnız bitiş gününde ya da tamamlandığı gün sayılır.
- D13. Plan yoksa yüzde yazılmaz; kaydı olmayan öncelik satırı gösterilmez. Yüzde aşağı yuvarlanır.
- D14. Tek ekran "Gün özeti": sonuç; kalanlar ("Hepsini yarına al" ve tek tek); işaretlenmemiş alışkanlıklar; gün notu (Faz 4'te). Hafta özeti Hafta sekmesindedir.

**Alışkanlık ve seri**
- D15. Seri = haftalık hedefin tuttuğu ardışık hafta. Süren hafta seriyi bozmaz. (§1.3'ten sapma)
- D16. "Her gün" 7/7'dir, gizli tolerans yok. Yeni alışkanlıkta varsayılan haftada 5; "Her gün" seçilince "Haftada 6, bir gün pay bırakır" notu çıkar.
- D17. Seri bitince "0" değil "Son 8 haftanın 7'si · en uzun 9 hafta" yazar.
- D18. Haftalık sayı değişikliği gelecek pazartesi geçerlidir; ilk haftada hemen uygulanır.
- D19. Hedefi tutmayan oluşturma ve arşivleme haftası değerlendirilmez.

**Hedef, öncelik, zorunlu**
- D20. Açık hedefler Bugün'de her gün tek satırda özetlenir ("2 hedef · en yakını 12 gün"); son 7 günde veya süresi geçince açılır. Kutusu vardır, "Geri al" ile döner. Süresi geçince: uzat, bitir, sil.
- D21. Öncelik 3 kademe, varsayılan orta; sıralama sabit, yüksek üstte.
- D22. Zorunlu ayrı işarettir, yalnız görev/hedefte. Gündüz nötr `!`; 20:00'den sonra yalnız günü bugün olan açık kayıt vurgulanır. Yalnız uygulama içinde görünür.
- D23. Tür adı bölüm başlığında, karışık listelerde satırda, ekran okuyucuda her zaman. (§9.3'ten sapma)

**Diğer**
- D24. Günde tek not; gelecek güne not yok.
- D25. Elle yedek ve geri yükleme V1'de. Yedek dosyası şifresizdir, ekranda yazılır.
- D26. FR-15 "yazma hariç en çok 2 dokunuş" diye okunur.
- D27. Bildirim V1'de yok (ürün sahibi). Bildirim paketi, izin ve alarm kodu eklenmez. Akşam kapanışı uygulama içinden, Gün özeti ile yapılır. İleride istenirse teknik yol hazır: B12.

**V1 dışı:** bildirimler, saat aralığı, hedefe adım bağlama, aylık görünüm, özelleştirilebilir liste yapısı, widget, duraklatma, sürükle-bırak, hesap/bulut, yapay zekâ, rozet/puan.

## 3. Şemada B raporuna göre değişenler
`items.deleted_day` eklenir; silinenin metni boşaltılabildiği için başlık kısıtı buna göre gevşer · `missed_plans` yerine kaynak günü ve türü (kaçırıldı / ertelendi) tutan taşıma tablosu · tek tamamlama ve tür kuralları `UPDATE` için de denetlenir · Bugün sorgusu bütün açık hedefleri getirir · saat sütunları açılmaz.
Nihai SQL, Faz 1 başında Denetçi'nin yanlış sonuç örnekleri teste çevrilerek sabitlenir.

## 4. Fazlar
Her faz telefonda denenen, imzalı bir sürümle biter (Faz 1 hariç: arayüzü yok).

| Faz | İçerik | Beklediği |
|---|---|---|
| 0 Zemin | Derlemeyi düzelt, veri silme düzeltmesini kalıcılaştır, derleme ağı (B19), kimlik, imza, CI, paketler, CLAUDE.md | Yok |
| 1 Çekirdek | Şema, iş kuralları, testler | Yok |
| 2 Günlük kullanım | Tema, Bugün, hızlı ekleme, düzenleme, Hafta şeridi ve geçmiş gün, sade Gün özeti, zorunlu vurgusu, küçük Ayarlar, yedekle/geri yükle. Ardından 14 günlük kullanım denemesi başlar | Görsel taslak onayı |
| 3 Süreklilik | Hafta özeti, seri | |
| 4 Notlar | Günün notu, not defteri | |
| 5 Sürüm | Son erişilebilirlik ve kabul denetimi, ikon | |

## 5. Tartışmada değişenler
| Konu | Taslak | Sonuç | Kim ikna etti |
|---|---|---|---|
| Hafta şeridi | Faz 3 | Faz 2 | Kullanışlılık: yarına eklenen görev kaybolmuş görünüyordu |
| Bildirim | Seriden sonra | V1 dışı | Ürün sahibi |
| Geri yükleme | Sonraki faz | Faz 2 | Backend, Denetçi |
| Aynı gün erteleme | Tanımsız | D3 | Backend "sayılsın", Denetçi "sayılmasın" dedi; PM ara çözümü seçti |
| Silme | Kalıcı | D10 | Denetçi: yapılmayan işi silmek geçmişi %100 yapıyordu |
| Haftalık sayı değişimi | Bu haftadan | Gelecek pazartesi | Denetçi |

## 6. Ürün sahibinin yanıtları (2026-12-15)
- S1. Akşam bildirimi: şimdilik gerek yok.
- S2. Dağıtım: kişisel kullanım için geliştiriliyor, ileride Play Store olabilir, belirsiz. PM kararı: kapı açık kalsın diye kalıcı kimlik (`com.mmc.dailyfocus`) ve kalıcı imza baştan kurulur; Play hesabı ve mağaza işi yapılmaz.
- S3. Saat aralığı: şimdilik çıkar.
- S4. Telefondaki eski kayıtlar silinebilir. Eski veri için geçiş yazılmaz.
- Arayüz için birden fazla ajan çalıştırılabilir.
- S5. Görsel yön (kullanıcı, 2026-12-15): üç taslak, Ayarlar'dan seçilen üç tema olur. Varsayılan Ajanda; kullanıcı değiştirene kadar hep aynı kalır, kendiliğinden değişmez.
- S6. Üç temalı taslak onaylandı (kullanıcı, 2026-12-16): düğme ve sekme yerleri üç temada aynıdır; renk, yazı tipi ve Bugün'ün üst kısmı değişir. Açık/koyu ayrı ayardır. Hafta'da Ritim'in gün sütunları kullanılır. Önce Ajanda bitirilir, altyapı baştan üç temaya göre kurulur. Taslak: `tur1-ekler/taslak/uc-tema.html`.
