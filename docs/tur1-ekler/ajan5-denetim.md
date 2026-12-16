# Ajan 5 (Denetçi): Mevcut kodun gerçek durumu

Tarih: 2026-12-15. Kapsam: `lib/` (13 dosya), `test/`, `android/`, `pubspec.yaml`, commit'lenmemiş diff, HEAD (`ee27a9a`), SRS.

**Yöntem ve sınırı.** Kod okundu, `flutter analyze` çalıştırıldı, bazı davranışlar kurulu Flutter ve sqflite kaynağından teyit edildi. HEAD ve "yapıştırması temizlenmiş" sürüm, proje dışındaki geçici bir kopyada analiz edildi. Uygulama **çalıştırılmadı**. Etiketler:
- **[D]** Doğrulandı: koddan veya analyze çıktısından kesin.
- **[T]** Tahmin: koddan çıkarıldı, cihazda görülmeli.

## 1. Sonuç

- Uygulama bugün SRS'in vaat ettiği ürün değil. Çalışan çekirdek: bugüne görev ekle, işaretle, sil; serbest not yaz. Alışkanlık, streak, özet, bildirim, düzenleme ve taşıma yok ya da işlemiyor.
- En ağır sorun veri modeli: tek `deadline` alanı hem "hangi gün" hem "son tarih", tek `isCompleted` bayrağı da tüm geçmiş. Eksik özelliklerin çoğu bu modelin üstüne eklenemez.
- Derleme hatası küçük: `notes_screen.dart` satır 141–203 ve 372 silinince `lib/` **0 hata** veriyor (geçici kopyada denendi).
- Kanaat: veri katmanı, model ve ekranlar yeniden yazılmalı. Proje iskeleti, tema ve metin yardımcıları korunabilir (bölüm 7).

## 2. Brifingdeki 8 bulgunun denetimi

| # | Sonuç | Not |
|---|---|---|
| 1 Alışkanlık görünmüyor | **Doğru** [D] | `detail_add_screen.dart:132-143` `deadline` vermiyor; iki ekran da `deadline = ?` sorguluyor (`database_helper.dart:86, 99`). Tümünü getiren `getTasks()` hiçbir yerden çağrılmıyor. Görünmeyen kayıt silinemez de. |
| 2 Tek bayrak, geçmiş yok | **Doğru** [D] | `weeklyProgress` geçmiş sayılmaz: hafta bilgisi yok, sıfırlanmıyor, checkbox onu güncellemiyor (H6). |
| 3 `onUpgrade` yok | **Doğru, ama bugün zarar vermiyor** [D] | HEAD ile çalışma kopyasının şeması aynı (sürüm 4). Risk ilk şema değişikliğinde doğar: sqflite `onUpgrade` yoksa hata vermeden sürüm numarasını yükseltir, sonra "no such column" gelir (`sqflite_common` `database_mixin.dart:1144-1162`). |
| 4 Düzenleme, taşıma, bildirim yok | **Doğru, eksik** [D] | Not içeriği düzenlenebiliyor. Daha ağırı: bugün dışındaki görev **silinemiyor** da (H5). |
| 5 Öncelik 1–5 | **Doğru** [D] | Varsayılan 3 = Orta (`task_model.dart:22`). SRS ölçeğinde 3 = yüksek; göçte 1-2→1, 3→2, 4-5→3 eşlemesi gerekir. |
| 6 Karanlık mod | **Doğru, hafif kalmış** [D] | Sorun yalnız estetik değil: ekleme formunda yazılan metin okunmuyor (H8). |
| 7 Geçmiş görevler kayboluyor | **Doğru, kısmen** [D] | Haftalık ekranda geriye gidince görünüyor, ama kilitli: işaretlenemez, taşınamaz, silinemez (H5). |
| 8 Yayın kimliği | **Doğru** [D] | `build.gradle.kts:24, 37`. iOS da `com.example` (`project.pbxproj:375`). İkon PNG'leri 442–1443 bayt, şablon ikonu. |

Brifingdeki iki durum notu da doğru: derlenmeme ve HEAD'in veritabanını silmesi. HEAD'in uygulama kodu derleniyor; oradaki tek analyze hatası `test/widget_test.dart:16`.

## 3. Bulgular

### Kritik

**H1. GitHub'daki sürüm her soğuk açılışta tüm veriyi siliyor.** Efor S. [D]
HEAD `database_helper.dart`, `_initDatabase` içindeki `File(path).delete()`. Commit mesajı ise "SQLite ile kalıcı veri saklama" diyor. Düzeltme yalnız commit'lenmemiş diff'te. Diff'in veritabanı kısmı doğru ve korunmalı.

**H2. Çalışma kopyası derlenmiyor.** Efor S. [D]
`notes_screen.dart:141-203` üç kez yapıştırılmış örnek kod, `:372` dosya sonunda anlamsız bir değişken. Bu satırlar çıkınca 60 bulgu 39'a iner, `lib/` hatasız kalır. Dosya toptan geri alınmamalı: yeni `insertNote`/`updateNote` imzalarına uyan satırlar da (96-99, 136-140) bu diff'te.

**H3. Alışkanlık kaydı kayboluyor.** Efor L (model gerektirir). [D]
Kullanıcı kaydeder, form kapanır, kayıt hiçbir ekranda çıkmaz, hata da gösterilmez. Yalnız `deadline` vermek çözüm değil: alışkanlık tek bir günde görünür, bir kez işaretlenince sonsuza dek "tamamlandı" kalır.

### Yüksek

**H4. Gün değişince "Bugün" dünü gösteriyor.** Efor S. [D]
Liste yalnız `initState` ve işlem sonrasında yükleniyor (`home_screen.dart:23-34`); yaşam döngüsü dinleyicisi yok. Uygulama arka planda kalıp sabah açılırsa dünkü liste "Bugün" başlığı altında durur.

**H5. Bugün dışındaki görevler yönetilemiyor.** Efor M. [D]
Haftalık ekranda silme, düzenleme, taşıma yok. Geçmiş günün kutucuğu kilitli (`weekly_screen.dart:295`). Yanlış tarihe girilen görev günü gelene dek silinemez; dünden kalan görev hiçbir yolla kapatılamaz.

**H6. Alışkanlık formu yanlış soruyu soruyor.** Efor M. [D]
Oluştururken "Hangi Günler Yapıldı?" deniyor (`detail_add_screen.dart:616`). Yanıt `{1:true}` gibi haftasız saklanıyor; plan günü mü, yapılan gün mü belli değil. Haftalık hedef boş bırakılabiliyor.

**H7. İlerideki tarihli hedef, son gününe kadar görünmüyor.** Efor M. [D]
Ana ekran `deadline = bugün` istiyor. 30 gün sonrası için girilen hedef 29 gün boyunca ana ekranda yok; hedef kavramını işlevsiz kılar.

**H8. Karanlık modda ekleme formu okunmuyor.** Efor S. [D renkler, T görünüm]
Form zemini sabit beyaz (`detail_add_screen.dart:542`), alan dolgusu `grey[50]` (`:179`). Başlık, etiketler ve yazılan metin temadan açık renk alıyor: açık üstüne açık. Haftalık kartlardaki açıklama (`weekly_screen.dart:312`) aynı durumda.

**H9. "Tamamlananları temizle" onaysız ve kalıcı siliyor.** Efor S. [D]
`home_screen.dart:77-83`: tek dokunuş, onay ve geri al yok. İlerlemeyi de bozar: 10 görevden 5'i tamamken basılınca 0/5 kalır, SRS'in %50 testi geçmez. Kaydırarak silmede de geri al yok (`:156`).

**H10. Yarın sabaha saat verilemiyor.** Efor S. [D]
Başlangıç saati, tarih ne olursa olsun şu anki saatle karşılaştırılıyor (`detail_add_screen.dart:395-411`). Akşam 20:00'de yarın 09:00 reddedilir; "Düzelt" düğmesi 20:00 yazar.

**H11. Yazılan metin sessizce kayboluyor.** Efor S. [D]
- Hızlı eklemede başlık yazıp "Detaylandır"a basınca başlık forma taşınmıyor (`quick_add_dialog.dart:38-52`). FR-15.1 bunun tersini istiyor.
- Not penceresi ve ekleme formu dışına dokununca taslak uyarısız siliniyor (`notes_screen.dart:42, 117`).

**H12. Hatalar yutuluyor ya da yanlış gösteriliyor.** Efor M. [D]
- Not okuma hatası `print` edilip "Henüz not yok" gösteriliyor (`notes_screen.dart:27-30`): kullanıcı verisinin silindiğini sanır.
- Görev yazma, silme ve güncellemede hiç hata yakalama yok (`home_screen.dart:37-83`); pencere yazma bitmeden kapandığı için başarısız kayıt başarılı görünür.

**H13. Test güvencesi yok.** Efor M. [D]
Tek test Flutter'ın sayaç şablonu ve derlenmiyor. `DatabaseHelper` ve `DateTime.now()` koda gömülü olduğundan gün değişimi, hafta sonu ve streak bugünkü yapıda test edilemez. CI de yok.

### Orta

**H14. Ekran kapandıktan sonra `setState`.** Efor S. [D kod, T sıklık] Sekme değişimi ekranı yok ediyor (`main.dart:50`), yüklemeler `mounted` kontrolü yapmıyor (`home:31`, `weekly:59, 65`, `notes:32`). Hızlı sekme geçişinde yakalanmamış istisna doğar.

**H15. Not kaydında çift dokunuş.** Efor S. [T] Düğme, yazma sürerken açık kalıyor (`notes_screen.dart:93-101`). Sonuç iki not olabilir; ikinci `Navigator.pop` ana ekranı kapatıp boş ekran bırakabilir. Cihazda denenmeli.

**H16. Saat aralığı tutarsız kaydediliyor.** Efor S. [D] Yalnız başlangıç seçilince "14:00-" saklanıyor (`detail_add:418`). Bitişten sonra başlangıç değişirse sıra denetlenmiyor (`:415`), "18:00-10:00" mümkün. Türü Alışkanlık yapıp geri dönünce ekranda saat görünür ama kaydedilmez (`:197-200`). Seçilen saat temizlenemez.

**H17. Haftalık ekranda seçim haftayla birlikte kaymıyor.** Efor S. [D] Hafta değişince alttaki liste eski haftanın gününü göstermeye devam eder (`weekly:69-84`). "Bugüne dön" yok.

**H18. Haftalık renk anlamı ters.** Efor S. [D] Gelecekteki her yapılmamış görev canlı kırmızı, gerçekten kaçırılmış geçmiş görev beyaz (`weekly:284-291`).

**H19. Boşluktan oluşan başlık kabul ediliyor.** Efor S. [D] `trim()` yok (`quick_add:31`, `detail_add:128`). Formda boş başlıkla Kaydet'e basınca açıklama da çıkmıyor. Not düzenlemede boş içerik kaydedilebiliyor.

**H20. Zorunlu görev yalnız etiket.** Efor M. [D] Commit "uyarı sistemi" diyor; kodda sadece turuncu "Zorunlu" yazısı var (`home:301`). Gün sonu denetimi yok. Alışkanlık da zorunlu yapılabiliyor; SRS 7.1 yalnız görev ve hedefe izin veriyor.

**H21. Tarih ve saat seçiciler İngilizce.** Efor S. [D ayar yok, T görünüm] `MaterialApp`'te yerelleştirme tanımlı değil (`main.dart:20`), `flutter_localizations` bağımlılığı yok. Takvimin Pazar'dan başlaması da beklenir.

**H22. Klavye formun altını örtebilir.** Efor S. [T] Alt sayfa `viewInsets` hesaba katmıyor (`detail_add:540-545`); Açıklama ve Kaydet klavyenin altında kalabilir.

**H23. Yayın hazırlığı eksik.** Efor M. [D] Brifing 8'e ek: uygulama adı küçük harf "dailyfocus" (`AndroidManifest.xml:3`), açıklama ve README şablon, sürüm ayarlar ekranında elle yazılı (`settings:61, 141`), gizlilik politikası yok. `android/build/reports/problems/problems-report.html` repoya girmiş. **Kimlik ilk gerçek kullanımdan önce değişmeli:** sonradan değişirse Android ayrı uygulama sayar, eski veriler taşınmaz.

**H24. Yedekleme davranışı kararsız.** Efor S. [D ayar yok, T sonuç] Manifestte `allowBackup` belirtilmemiş; Android varsayılanı açık olduğundan notlar kullanıcının Google yedeğine gidebilir. NFR-7 açısından bilinçli karar gerekir. Uygulama içi dışa aktarma da yok.

### Düşük

**H25.** Metin denetleyicilerinin hiçbiri `dispose` edilmiyor (`detail_add:15-16`, `quick_add:10`, `notes:38, 115`). S [D]
**H26.** Karttaki tür şeridi büyük olasılıkla görünmüyor: çocuğu ve yüksekliği olmayan `Container`, sınırsız yükseklikte 0'a iner (`home:170`). S [T]
**H27.** Kaydırılan satır listeden veritabanı yanıtına kadar çıkmıyor (`home:70-74, 156`); arada yeniden çizim olursa debug'da "dismissed Dismissible" hatası. S [T]
**H28.** Tema açılışta önce açık yükleniyor, karanlık kullanan beyaz parlama görür; "sistem teması" seçeneği yok (`theme_provider.dart:5-17`). S [D]
**H29.** Kimlikler milisaniye damgası ve `replace` ile yazılıyor (`database_helper.dart:108, 134`); çakışma eskiyi sessizce ezer. Elle kullanımda olasılık çok düşük, içe aktarmada gerçek risk. S [D]
**H30.** Hafta hesabı `Duration(days:)` ile yapılıyor (`weekly:35, 42`). Türkiye'de sorun yok; yaz saati uygulayan ülkede gece yarısına yakın gün kayabilir. S [D]
**H31.** `path` paketi bildirilmeden kullanılıyor; ay adları 7 ayrı listede tekrarlanıyor; ölü kod var (`_updateTimeRange`, `getPriorityText`, `getNotesByDate`, `shortDate`). `notes.title` hiçbir ekrandan doldurulmuyor. S [D]

**Bakılıp sorun bulunmayanlar:** SQL parametreli, enjeksiyon yok. Haftalık ekranda art arda dokunuş kalıcı yanlış veri üretmiyor (liste sonunda yeniden doluyor). Release manifestinde internet izni yok, çevrimdışı ilkesine uygun.

## 4. SRS izlenebilirliği (çalışma kopyası, H2 temizlenmiş varsayılarak)

### Fonksiyonel

| Madde | Durum | Kanıt |
|---|---|---|
| FR-1 üç tür | Hatalı | Üçü seçiliyor, alışkanlık kayboluyor (H3) |
| FR-2 alanlar | Kısmi | Hedef tarihi sessizce "bugün" varsayılıyor; haftalık hedef boş geçilebiliyor; haftaya bağlama yok |
| FR-3 tekrar sıklığı | Kısmi | Yalnız 1–7 sayısı; günlük seçeneği ve tekrar davranışı yok |
| FR-4 düzenle ve sil | Kısmi | Düzenleme yok; silme yalnız bugünde (H5) |
| FR-4.1.1 hedef sayısını değiştir | Yok | Düzenleme ekranı yok |
| FR-4.1.2 streak | Yok | Alan ve hesap yok |
| FR-5 günlük görünüm | Hatalı | Alışkanlık yok (H3), gün değişimi (H4), hedef (H7) |
| FR-6 haftalık görünüm | Kısmi | 7 gün var; alışkanlık yok, seçim hatası (H17) |
| FR-7 taşıma | Yok | |
| FR-8 checkbox | Kısmi | Alışkanlıkta erişilemiyor; geçmişte kilitli |
| FR-8.1 zorunlu uyarısı | Kısmi | İşaretleme var, uyarı yok (H20) |
| FR-9 tamamlandı | Kısmi | Görevde çalışıyor; gün bazlı kayıt yok |
| FR-10 görsel ayrım | Var | `home:187-189`, `weekly:305` |
| FR-11 öncelik atama | Var | `detail_add:226` |
| FR-12 ölçek 1–3 | Hatalı | 1–5 |
| FR-13 varsayılan orta | Var | 5'li ölçekte 3 = orta |
| FR-14 sıralama | Kısmi | Sabit `priority DESC`; seçenek yok |
| FR-15 en çok 2 etkileşim | Var | +, yaz, Hızlı Kaydet (yazma sayılmazsa 2 dokunuş) |
| FR-15.1 detaylandır | Hatalı | Başlık kayboluyor (H11); kayıttan sonra açılamıyor |
| FR-16 hızlı ekleme görünür | Var | `home:368` |
| FR-17 gün sonu özeti | Kısmi | Toplam ve tamamlanan var; oran (%) yok |
| FR-17.1 23:00 bildirimi | Yok | Bağımlılık ve izin de yok |
| FR-18 haftalık özet | Kısmi | Gün rozetleri x/y; toplam oran ve alışkanlık sonucu yok |
| FR-19 anlık ilerleme | Kısmi | Ana ekranda sayılar; oran yok |
| FR-20.1 güne özel not | Kısmi | Tarihli not var; günlük görünümle bağı yok |
| FR-20.2 not defteri | Var | `database_helper.dart:166`; HEAD'de veri kalıcı değil (H1) |

### Fonksiyonel olmayan

| Madde | Durum | Kanıt |
|---|---|---|
| NFR-1 açılış ≤2 sn | Ölçülmedi | Koşulları SRS'te tanımsız |
| NFR-2 ekleme <1 sn | Ölçülmedi | Tek yerel yazma; risk düşük [T] |
| NFR-3 yükleme <1 sn | Ölçülmedi | Haftalık ekran 8 ardışık sorgu; az veride sorun beklenmez [T] |
| NFR-4 2 etkileşim | Var | FR-15 ile aynı |
| NFR-5 açılışta bugün | Kısmi | Soğuk açılışta doğru; arka plandan dönüşte yanlış (H4) |
| NFR-6 sade arayüz | Test edilemez | Ölçüt yok |
| NFR-7 güvenli saklama | Kısmi | Uygulama alanında, şifresiz; yedek kararı yok (H24) |
| NFR-8 izolasyon | Var | Tek kullanıcı, işletim sistemi sanal alanı |
| NFR-9 kalıcılık | Hatalı (HEAD) / Kısmi (kopya) | H1; göç yolu yok |
| NFR-10 çevrimdışı | Var | Ağ kullanımı yok |
| NFR-11 kullanıcı artışı | Uygulanamaz | Yerel uygulamada karşılığı yok |

### §10 Kabul kriterleri

| Kriter | Durum | Kanıt |
|---|---|---|
| 10.1 En çok 2 etkileşimle ekleme | Var | FR-15 |
| 10.1 Anında listede | Kısmi | Bugünün görevi evet; alışkanlık ve ileri tarih hayır |
| 10.1 Boş başlık reddi | Kısmi | Boş reddediliyor, yalnız boşluk kabul (H19) |
| 10.2 Tür seçimi | Var | |
| 10.2 Tür etiketi listede | Hatalı | Alışkanlık listede yok; haftalık ekranda hiç etiket yok |
| 10.3 Checkbox tamamlar | Var | Görev ve bugünkü hedefte |
| 10.3 Görsel değişim | Var | |
| 10.4 Öncelik atanır | Var | Ölçek farklı |
| 10.4 Varsayılan atanır | Var | |
| 10.4 Sıralama değişebilir | Kısmi | Yüksek üstte; değiştirilemez |
| 10.5 Günlük görünüm doğru | Hatalı | H3, H4, H7 |
| 10.5 Haftalık tüm günler | Var | |
| 10.6 Tamamlanma oranı, 5/10 = %50 | Yok | Yüzde hesabı yok; H9 sayıyı da bozar |
| 10.6 Haftalık özet doğru | Yok | Özet yok, yalnız rozet |
| 10.6 Zorunlu görev uyarısı | Yok | H20 |
| 10.6 Streak sıfırlanması | Yok | |
| 10.6 23:00 bildirimi | Yok | |
| 10.6 Not defterinde tüm notlar | Var | Okuma hatasında yanlış "yok" mesajı (H12) |
| 10.7 Not yazılır | Var | |
| 10.7 Notlar kaybolmaz | Hatalı (HEAD) / Kısmi (kopya) | H1; taslak kaybı (H11) |

§9'dan da eksik olanlar: kalan görevde uyarı simgesi (9.8), dokununca detay (9.8), ilerleme çubuğu (9.7), bildirim izni ve kapatma düğmesi (9.9). Kaydırarak silme var.

## 5. SRS'te karara bağlanması gerekenler

**Kodlamayı durduranlar**

1. **Streak günlük mü haftalık mı?** §1.3 "kesintisiz gün sayısı", FR-4.1.2 ise hafta sonunda sayı tutmazsa sıfırla diyor. Haftada 3 gün yapılan alışkanlıkta gün serisi tanımsız. Öneri: X/hafta için birim **hafta**, her gün olan için **gün**.
2. **"Günlük" alışkanlık test edilemiyor.** FR-3 "Günlük" diyor; FR-4.1.2 ve §10.6 yalnız haftalık sayıyı ölçüyor. Bir gün kaçarsa seri hemen mi, hafta sonunda mı (6/7) biter? İki yorum farklı sonuç verir, kabul testi yazılamaz.
3. **Bildirim V1'de mi?** FR-17.1 ve §9.9 zorunlu kılıyor, §8.4 "bildirim sistemleri"ni V1 dışına koyuyor.
4. **Tamamlamanın tek kaynağı hangisi?** §7.1 hem `Item.status` hem Completion Log tutuyor. Tekrarlayan kayıtta tek `status` yanlış olur. Öneri: kaynak log; durum, `current_week_count` ve streak ondan hesaplansın.
5. **Geciken görev ne olur?** SRS hiç söz etmiyor. Otomatik devir, "Gecikenler" bölümü ya da yerinde kalma, yüzdeyi doğrudan değiştirir. Geçmişe dönük işaretleme izni de yazılmamış.
6. **Hedef hangi gün görünür ve nasıl ilerler?** §1.3 "ölçülebilir veya süreç içeren" diyor, model yalnız checkbox ve son tarih veriyor. FR-5'in "o güne ait" ifadesi hedef için tanımsız.

**Hesabı etkileyenler**

7. **Yüzdeye ne girer?** FR-17 "görev sayısı", FR-17.1 "görevler ve hedefler" diyor; alışkanlık dışarıda kalırsa uygulama ve bildirim farklı yüzde gösterir. Bir öncelikte hiç kayıt yoksa (0/0) ne yazılacağı da belirsiz.
8. **Gün ne zaman biter?** Bildirim 23:00, gün 24:00. 23:30'da tamamlanan iş bildirimle çelişir. Android tam 23:00'ü garanti etmez; kriter tolerans içermeli.
9. **Haftanın ilk günü** ve hafta ortasında hedef değişirse (FR-4.1.1) hangi hedefin geçerli olduğu yazılmamış.
10. **Tekrar alanları çift:** `repeat_value` ile `weekly_target` aynı bilgi; FR-3'ün "günlük"ü ile 7/hafta ayrımı yok.

**Kapsam ve ifade**

11. "En çok 2 etkileşim" (FR-15) ile UC-1'in 5 adımı ve §9.4'ün 4 adımı çelişiyor. Öneri: "yazma hariç en çok 2 dokunuş".
12. Güne tek not mu, çok not mu? FR-20.1 "bir not"; kod sınırsız. Gelecek tarihli not da açık.
13. `is_mandatory` ve `deadline` hangi türlere ait? §7.1 tarihi yalnız hedefe verirken kod göreve de veriyor.
14. Karşılıksız vaatler: "aylık hedefler" (§1.1) ve "özelleştirilebilir liste yapısı" (§1.2) için FR yok.
15. FR-14 sıralaması sabit mi, kullanıcı seçimi mi? FR-7'de sürükle-bırak örnek, §9.8'de isteğe bağlı; tarih değiştirme yeterli sayılmalı.
16. NFR-1/2/3 cihaz ve veri miktarı belirtmiyor; NFR-6, 7 ve 11 ölçülemez. `User` tablosu girişsiz V1'de gereksiz.
17. §11.4 "backup yoksa veri kaybı" riskini yazıyor, ancak karşılayan gereksinim yok.

## 6. Önerilen sıra

1. Veri güvenliği: H1 düzeltmesini ve H2 temizliğini birlikte commit'le (S).
2. Bölüm 5'in ilk 6 maddesini karara bağla; kodlama ondan önce başlamasın.
3. Uygulama kimliğini belirle (H23).
4. Yeni veri modeli, göç ve saat soyutlaması; testleriyle (L).
5. Ekranlar, sonra özet, en son bildirim.

## 7. Dosya dosya kanaat

| Dosya | Karar | Neden |
|---|---|---|
| `database/database_helper.dart` | Yeniden yaz | Şema geçmiş, tekrar ve gün ayrımı taşımıyor. Tarihi `yyyy-MM-dd` metni olarak saklama fikri doğru, kalsın. Eski tablolar için göç okuyucusu yazılmalı. |
| `models/task_model.dart` | Yeniden yaz | Türkçe metin tür anahtarı olarak kullanılıyor, alanlar değiştirilebilir, `weeklyProgress` metne gömülü. |
| `screens/detail_add_screen.dart` | Yeniden yaz | 685 satırda iş kuralı ve arayüz iç içe; H6, H8, H10, H16 burada. Tür seçici ve alan sırası taslağa girdi olur. |
| `screens/home_screen.dart` | Yeniden yaz | Veri erişimi ekranda, kart 200 satır iç içe. Kart bilgi düzeni ve kaydırarak silme fikri korunur. |
| `screens/weekly_screen.dart` | Yeniden yaz | Salt okunur kalmış, renk anlamı ters. 7 günlük şerit düzeni korunur. |
| `screens/notes_screen.dart` | Önce temizle, sonra uyarla | Temizlenince en çok işe yarayan ekran. Taslak koruma, hata durumu, çift dokunuş eklenmeli. |
| `widgets/quick_add_dialog.dart` | Küçük yeniden yazım | 2 dokunuş akışı doğru; başlık taşınmalı, klavyeden kaydetme eklenmeli. |
| `providers/theme_provider.dart` | Koru, uyarla | Yapı sağlam; sistem teması ve ortak renk tanımları eklenmeli. |
| `screens/settings_screen.dart` | Koru, uyarla | Düzgün çalışıyor; sürüm otomatik okunmalı, bildirim ayarı eklenmeli. |
| `utils/color_helper.dart` | Uyarla | Tür ikon ve renkleri kalsın; sabit beyaz/siyah temaya taşınsın. |
| `utils/date_helper.dart` | Uyarla | Metinler doğru; tek yerde toplanmalı, "şimdi" dışarıdan verilmeli. |
| `widgets/stat_card.dart` | Koru | Küçük ve bağımsız. |
| `main.dart` | Uyarla | Gezinme iskeleti yeterli; yerelleştirme, yaşam döngüsü, durum yönetimi eklenmeli. |
| `test/widget_test.dart` | Sil, yenisini yaz | Şablon. |
| `android/`, `pubspec.yaml` | Koru, düzenle | Güncel şablon; kimlik, imza, ikon, ad ve `path` bağımlılığı. |

Yeni proje açmak gerekmez; git geçmişi ve yapılandırma kullanılabilir.

## Diğer rollerle tartışmak istediğim noktalar

1. **Mimari:** Streak ve haftalık sayı saklanmalı mı, log'dan mı hesaplanmalı? Ben hesaplamayı savunuyorum; SRS 7.1'den bilinçli sapmadır.
2. **Mimari ve test:** "Şimdi" tek bir saat nesnesinden gelmeli. H4, H13 ve 23:00 mantığı buna bağlı.
3. **Bildirim:** Önceden zamanlanan bildirimin metni sabittir. Doğru yüzde için her işaretlemede yeniden zamanlama ya da arka plan işi gerekir; maliyet V1 kararından önce konuşulmalı.
4. **Tasarım:** "Tamamlananları temizle" silme yerine gizleme olmalı mı? Silme kalırsa özet güvenilmez olur.
5. **Tasarım:** Haftalık ekranda kırmızı yalnız geciken veya zorunlu kayda ayrılmalı.

## Ürün sahibine sorulması gerekenler

1. Dünden kalan bitmemiş görev ne olsun: kendiliğinden bugüne mi geçsin, ana ekranda ayrı bir "Gecikenler" bölümünde mi dursun? (Önerim: Gecikenler bölümü.)
2. "Haftada 3 gün spor" alışkanlığında seri neyi saysın: hedefin tuttuğu haftaları mı, yapılan günleri mi? (Önerim: haftaları.)
3. Uygulamayı telefonda kullanıp korunmasını istediğin kayıtlar var mı? Yanıt, eski veriler için göç yazılıp yazılmayacağını ve uygulama kimliğinin ne zaman değişeceğini belirler.
