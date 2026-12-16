# Ajan 2: Arayüz denetimi ve yön önerisi (Tur 1, 2026-12-15)

## 0. Kısa sonuç

1. **Mevcut ekranlar onarılmamalı, yeni tema ve bileşenlerle yeniden yazılmalı.** Ekranlar temayı neredeyse hiç kullanmıyor: 120 sabit renk kullanımına karşı ekranlarda tek bir `Theme.of` çağrısı var. Onarmak da her satıra dokunmak demek.
2. **Üç sekme, tek "+", bir menü:** Bugün, Hafta, Notlar. Ayarlar ve özet `⋮` menüsünde. Satır eylemleri kaydırma ve basılı tutma ile açılır. Yeni özellik yeni düğme getirmez.
3. **Görev, alışkanlık ve hedef renkle değil biçimle ayrılır:** kare kutu, halka ve hafta noktaları, bayrak ve kalan gün.
4. **Önerilen görsel yön: "Ajanda".** Soğuk kağıt zemin, mürekkep mavisi eylem rengi, yalnız "bugün" için fosforlu kalem sarısı. Kart yok, satır var.
5. Kodlamadan önce ürün sahibine Bugün, hızlı ekleme ve Hafta ekranlarının görsel taslağı (açık ve koyu) gösterilmeli.

### Nasıl doğrulandı?
- **[Ö] Ölçüldü:** Ekranlar proje dışındaki geçici bir kopyada Flutter widget testiyle çalıştırıldı: 360×800 dp, Roboto, açık/koyu, yazı ölçeği 1,0 / 1,3 / 2,0. Veritabanı sahte veriyle değiştirildi; `notes_screen.dart` 141–203 arasındaki hatalı yapıştırma yalnız kopyada çıkarıldı. Gerçek cihazda bakılmadı.
- **[H] Hesaplandı:** WCAG 2.x kontrast formülü. Sınırlar: metin 4,5:1; büyük metin, ikon ve denetim 3:1. Değerler aşağı yuvarlandı.
- **[K] Koddan okundu.** **[T] Tahmin** veya tasarım yargısı.

---

## 1. Mevcut arayüzün sorunları

| No | Bulgu | Önem | Efor | Kanıt |
|---|---|---|---|---|
| **A1** | **Koyu modda ekleme formu okunmuyor.** Zemin sabit beyaz, başlıklar temadan açık renk alıyor: kontrast **1,29:1**. Alanlara yazılan metin de aynı durumda. Koyu modda ayrıntılı kayıt fiilen yapılamıyor. | Kritik | S (yeniden yazımda çözülür) | [Ö] `detail_add_screen.dart:542`, `:179`, `:569-644` |
| **A2** | **Koyu modda kartlar ve hafta şeridi beyaz kalıyor.** PM bulgusu 6 doğrulandı. Boş onay kutusunun çerçevesi de beyaz kartta çok soluk. | Yüksek | M | [Ö] `home_screen.dart:166`, `weekly_screen.dart:152`, `:291` |
| **A3** | **"Detaylandır" yazılan başlığı kaybediyor.** `DetailAddScreen` başlık parametresi almıyor; kullanıcı yeniden yazıyor. FR-15.1'in amacı bozuluyor. | Yüksek | S | [K] `quick_add_dialog.dart:38-52`, `detail_add_screen.dart:7` |
| **A4** | **"Tamamlananları temizle" onaysız ve geri alınamaz siliyor.** Geçmişi de yok ettiği için özet ve seriyle (FR-17, FR-18) çelişir. Tamamen kaldırılmalı. | Yüksek | S | [K] `home_screen.dart:77-83`, `:101-105` |
| **A5** | **Haftada bugünün ve geleceğin yapılmamış her işi kırmızı kart.** Henüz vakti gelmemiş iş hata gibi görünüyor, gerçekten gecikmiş iş ise beyaz kalıyor; anlam ters. Kırmızıda saat metni **1,14:1**, yani görünmüyor. | Yüksek | S | [Ö][H] `weekly_screen.dart:283-291`, `:321` |
| **A6** | **Büyük yazıda taşma.** Ana ekran istatistik kartları 1,3 ölçekte 34 px, 2,0'da 148 px taşıyor. 2,0'da etiketler, hafta başlığı (46 px) ve form saat alanları (88 px) da taşıyor. | Yüksek | M | [Ö] `home_screen.dart:118-125`, `weekly_screen.dart:228` |
| **A7** | **Kartlar çok yoğun.** Yıldızlar ve etiketler yüzünden 328 dp'lik kartta başlığa **139 dp** kalıyor. Bir görev kartı **221 dp**; 800 dp ekranda yaklaşık 3 kayıt görünüyor. "Bugün" ekranında her kartta bugünün tarihi yazıyor. | Yüksek | M | [Ö] `home_screen.dart:209-355` |
| **A8** | **Tür ve "Zorunlu" etiketleri okunmuyor (11 sp):** Görev 2,74, Alışkanlık 2,48, Hedef 1,96, Zorunlu 1,99. Bitmiş metin 2,67; yıldız 1,63. Hepsi sınırın altında. | Yüksek | S | [H] `color_helper.dart:5-14`, `home_screen.dart:217-313` |
| **A9** | **Türü gösteren sol renk şeridi hiç görünmüyor:** ölçülen boyut 5×**0** dp. Listede yükseklik sınırı olmadığı için kap sıfıra iniyor. | Orta | S | [Ö] `home_screen.dart:170-179` |
| **A10** | **Ekran okuyucu etiketleri eksik:** "+" düğmesi, hafta okları, haftadaki onay kutuları, not silme, beş yıldızın tamamı, "Zorunlu" kutusu. Kaydırarak silmenin dokunmatik dışı karşılığı yok. | Yüksek | M | [Ö] `home_screen.dart:368`, `weekly_screen.dart:132-143`, `:293`, `notes_screen.dart:343`, `detail_add_screen.dart:231`, `:635` |
| **A11** | **Dokunma hedefleri 48 dp altında:** hafta günleri 36 dp geniş, yıldızlar 32 dp yüksek, tür seçici 44 dp yüksek. | Orta | S | [Ö] `weekly_screen.dart:166`, `detail_add_screen.dart:193`, `:231` |
| **A12** | **Durumlar eksik.** Ana ekran yüklenirken "Henüz görev yok" yazıyor. Not yükleme hatası "Henüz not yok" olarak gizleniyor. Görev tarafında hata yakalama, silmede geri alma yok. | Yüksek | M | [K] `home_screen.dart:29-34`, `:130`, `notes_screen.dart:27-30` |
| **A13** | **Boş başlık sessizce reddediliyor;** Kaydet hiçbir şey yapmıyor gibi görünüyor. Yalnız boşluktan oluşan başlık ise kabul ediliyor (§10.1'e aykırı). | Orta | S | [K] `detail_add_screen.dart:128`, `quick_add_dialog.dart:31` |
| **A14** | **Saat seçimi hatalı.** (a) Tarih yarın olsa bile şu andan önceki saat reddediliyor. (b) Bitiş seçilmezse "14:00-" gibi yarım değer kaydediliyor. (c) En az 1 saat şartı keyfi. (d) Tür Alışkanlık yapılıp geri alınınca saat ekranda görünüyor ama kaydedilmiyor. | Orta | M | [K] `detail_add_screen.dart:395-418`, `:68-72`, `:197-200` |
| **A15** | **Alışkanlık formu "Hangi günler yapıldı?" diye soruyor.** Tanımla geçmiş karışmış; yeni alışkanlığın geçmişi olmaz. Tamamlama Bugün satırından girilmeli. | Yüksek | S | [K] `detail_add_screen.dart:616-618` |
| **A16** | **Geçmiş gün işaretlenemiyor.** Dün yapılıp işaretlenmeyen iş sonsuza dek yapılmamış kalır; seri ve özet yanlış çıkar. | Yüksek | S | [K] `weekly_screen.dart:295` |
| **A17** | **Tarih ve saat seçiciler İngilizce.** Yerelleştirme kurulu değil. Ay adları 6 yerde (4 dosya) tekrar yazılmış; ayrıca bir kısa liste var. | Orta | S | [K] `main.dart:20-25`, `pubspec.yaml`, `date_helper.dart:5,24`, `notes_screen.dart:240,255`, `weekly_screen.dart:97`, `detail_add_screen.dart:94` |
| **A18** | **Koyu tema açılışta önce açık görünür.** Ayar, ilk çizimden sonra okunuyor. "Sistemi izle" seçeneği de yok. | Orta | S | [K] `theme_provider.dart:5-17` |
| **A19** | **Aynı satır iki ekranda ayrı yazılmış** ve bugünden farklı davranıyor (kart, yıldız, etiket). Üç boş durum ve üç seçici kutu da kopya. | Orta | M | [K] `home_screen.dart:159-360`, `weekly_screen.dart:289-336` |
| **A20** | Form klavye payı bırakmıyor; alttaki Açıklama ve Kaydet klavyenin altında kalabilir. Listenin altında "+" için boşluk yok, son satırın üstüne biniyor. | Orta | S | [K], form kısmı [T]: `detail_add_screen.dart:545-553`; liste kısmı [Ö]: `home_screen.dart:143` |

**Sabit renk sayımı [K]:** toplam 120 (`detail_add` 45, `home` 24, `weekly` 23, `color_helper` 10, `settings` 8, `notes` 6, diğer 4).

---

## 2. Prototip mi, Flutter mı haklı?

| Konu | Prototip | Flutter | Karar |
|---|---|---|---|
| Öncelik | 3 kademe, nokta | 5 yıldız | **Prototip** (FR-12). Ama renkli noktalar okunmuyor (sarı 1,91, yeşil 2,27); biçimle anlatılmalı. |
| Hızlı ekleme | Alttan panel; "Detaylandır" aynı panelde genişler, başlık korunur | Ortada pencere, sonra ayrı form | **Prototip** |
| Düzenleme | Satıra dokununca düzenle | Yok | **Prototipin fikri doğru, kodu bozuk.** Panel sürekli bağlı olduğu için `useState` ilk değeri boş alır; düzenleme boş başlıkla açılır (`QuickAdd.tsx:12-19`, `App.tsx:129`). Düzenleme tarihi de bugüne çeker (`App.tsx:59`). |
| Sıralama | Bitenler altta, sonra öncelik | Yalnız öncelik | **Prototip** |
| Zorunlu uyarısı | Üstte uyarı kutusu | Yalnız etiket | **Prototip**, ama sabah değil akşam vurgulanmalı; yoksa gün boyu alarm olur [T] |
| Hafta gezinme | Yalnız bu hafta | Önceki/sonraki | **Flutter** |
| Haftada ilk durum | "Gün seçin" boş ekranı | Bugün seçili | **Flutter** |
| Günün notu | Otomatik kayıt, günde tek not | Pencerede elle kayıt, günde çok not | **Prototip** (FR-20.1). Mevcut çoklu notlar birleştirilmeli, silinmemeli. |
| Özet | İkinci yüzen düğme; 22:00'den önce **hiçbir şey açmaz** (`DailySummary.tsx:15-17`) | Yok | **İkisi de değil.** FR-19 "istediği anda" diyor; ilerleme satırına dokununca açılmalı. |
| Silme | Yok | Kaydırma | **Flutter** + geri al (§9.8) |
| Koyu mod | `theme.css` içinde tanım var, ekranlar `bg-white` ve `blue-500` sabit | Yarım | **İkisi de yetersiz** |

Prototip davranış kaynağı olarak kullanılmalı, görsel kaynak olarak değil. `theme.css` değerleri (`--primary: #030213`) hazır şablonun; ekranlarda kullanılan `blue-500` bile değil. Buradan korunması gereken bir marka kararı çıkmıyor.

---

## 3. Bilgi mimarisi

**A21. Üç sekme, tek "+", bir menü** (Yüksek, M)

| Yer | İçerik | Eylemler |
|---|---|---|
| **Bugün** (NFR-5) | İlerleme satırı, geçmişten kalanlar, görevler, alışkanlıklar, hedefler | `+` hızlı ekle; ilerleme satırı → gün özeti |
| **Hafta** | Gün şeridi, seçili gün, haftalık özet | `+` **seçili güne** ekler; özet satırı → hafta özeti |
| **Notlar** | Üstte bugünün notu, altında geçmiş | `+` yok; not alanı zaten açık |
| **⋮ menü** | Gün özeti, Ayarlar; ileride Yedekle ve Arama | Yeni işlevlerin varsayılan adresi |

- Ayarlar günlük bir hedef değil; alt gezinmede kalıcı yer tutmamalı. Bedeli: mevcut kullanıcı onu bir kez arayacak.
- **Yeni özellik kuralı:** önce var olan satıra dokunma, sonra bağlam menüsü, sonra `⋮`. Yeni görünür düğme en son seçenek.

**A22. Satır eylemleri** (Yüksek, M)

| Hareket | Sonuç |
|---|---|
| Kutuya dokun | Tamamla / geri al |
| Satıra dokun | Ayrıntı (aynı ekranda düzenleme) |
| Sola kaydır | Sil + altta 5 sn "Geri al" (§9.8) |
| Sağa kaydır (yalnız görev) | Yarına taşı + "Geri al" |
| Basılı tut | Menü: Düzenle · Yarına taşı · Güne taşı… · Sil |

Kaydırmanın her eylemi menüde ve ekran okuyucu eylemlerinde de bulunur. Sürükle-bırak ilk sürümde yok (§9.8 opsiyonel); "Güne taşı…" FR-7'yi karşılar.

---

## 4. Ekran önerileri

### A23. Üç türün ayrımı (Yüksek, M)

| | Görev | Alışkanlık | Hedef |
|---|---|---|---|
| Soru | Bugün bitecek mi? | Bu hafta kaç kez? | Ne kadar zaman kaldı? |
| Denetim | Kare kutu `☐` | Halka `○` | Bayraklı kutu `⚑` |
| İkinci satır | Saat (varsa) | 7 gün noktası, `2/3`, seri | Bitiş tarihi ve kalan gün |
| Dokununca | İş biter | **Yalnız bugün** işaretlenir | Onaydan sonra hedef kapanır |
| Bitince | Üstü çizili, bölümün sonunda | Halka dolar, satır kalır | Üstü çizili |

Tür adı bölüm başlığında ve satırın ekran okuyucu etiketinde yazar; §10.2'deki "doğru etiket" böyle karşılanır. Karışık listelerde (arama, geçmişten kalanlar) her satırda açıkça yazılır.

**Öncelik:** sağda üç basamaklı küçük çubuk: `▂` düşük, `▂▄` orta, `▂▄▆` yüksek. Yüksek olan eylem renginde ve kalın, diğerleri ikincil metin renginde. Yıldız "beğeni" çağrıştırıyor; bırakılmalı. **Zorunlu** ayrı kavramdır: başlığın altında `! Zorunlu` yazar.

### A24. Bugün (Yüksek, L)
Taslaktaki liste kısaltılmıştır; sayılar örnektir.
```
┌────────────────────────────────────┐
│ Bugün                            ⋮ │
│ 15 Aralık Salı                     │
│ ━━━━━━━━━━──────────  3/7 bitti  › │  → Gün özeti
│                                    │
│ Geçmişten kalan 2      Bugüne taşı │  yalnız varsa
│ ☐  Faturayı öde        Görev · Dün │
│ ────────────────────────────────── │
│ Görevler                           │
│ ☐  Haftalık raporu müşteriye   ▂▄▆ │
│    gönder                          │
│    14:00–15:00 · ! Zorunlu         │
│ ☐  Dişçiyi ara                 ▂▄  │
│ ☑  M̶a̶r̶k̶e̶t̶ ̶a̶l̶ı̶ş̶v̶e̶r̶i̶ş̶i̶             ▂   │
│ Alışkanlıklar                      │
│ ○  Kitap oku                   ▂▄  │
│    ● ● ○ · · · ·  2/3 · 4 hf seri  │
│ Hedefler                           │
│ ⚑  İngilizce sınavını geç      ▂▄▆ │
│    20 Ocak · 36 gün kaldı      (+) │
├────────────────────────────────────┤
│   [Bugün]      Hafta      Notlar   │
└────────────────────────────────────┘
```
- Üç istatistik kartı yerine tek satır. Aynı bilgi, yaklaşık 90 dp kazanç; 2,0 ölçekte satır alta kırılır.
- **Geçmişten kalan** işler kendiliğinden taşınmaz ve kaybolmaz (PM bulgusu 7). "Bugüne taşı" hepsini taşır, tek tek de yapılabilir.
- Sıralama: bitmemiş, zorunlu, öncelik, saat. Bölümler arası sıralama §10.4'ü tür içinde karşılar; PM onayı gerekir.
- Akşam 20:00 sonrası bitmemiş zorunlu iş varsa ilerleme satırının altında tek satırlık uyarı çıkar. Saat [T], Ajan 1 ile netleşmeli.
- Boş: "Bugün için kayıt yok. + ile ilk işini ekle." Yükleniyor: 200 ms geçerse satır iskeleti. Hata: "Kayıtlar açılamadı." + "Yeniden dene".

### A25. Hızlı ekleme (Yüksek, M)
```
│ ┌────────────────────────────────┐ │
│ │ Ne yapacaksın?                 │ │  klavye açık gelir
│ └────────────────────────────────┘ │
│ [☐ Görev ▾]  [Bugün ▾]             │
│ Detaylandır                 [Ekle] │
└──────────── klavye (Bitti = Ekle) ─┘
```
- `+` ve **Ekle**: 2 etkileşim (FR-15); yazma ayrı sayılmaz. Varsayılan görev, bugün, orta öncelik.
- Hedef seçilirse tarih çipi "Bitiş tarihi seç" olur ve **Ekle** tarih seçilene dek nedenini yazarak bekler. Alışkanlıkta çip "Haftada 3" olur.
- Boş başlıkta alanın altında "Başlık yaz" görünür. **Detaylandır** yazılan her şeyi ayrıntı ekranına taşır.

### A26. Ayrıntı ve düzenleme: tek ekran (Yüksek, L)
```
┌────────────────────────────────────┐
│ ✕  Görevi düzenle         Kaydet ⋮ │  ⋮: Yarına taşı, Sil
│ Haftalık raporu müşteriye gönder   │
│ [☐ Görev] [○ Alışkanlık] [⚑ Hedef] │
│ Gün                15 Aralık Salı ›│
│ Saat               14:00–15:00    ›│  bitiş isteğe bağlı
│ Öncelik      [Düşük|Orta|Yüksek]   │
│ Zorunlu                      (—●)  │
│ Açıklama                           │
│ Ek dosyaları unutma                │
└────────────────────────────────────┘
Alışkanlık: Sıklık [Her gün | Haftada X gün]  − 3 +
            Seri 4 hafta · En uzun 9 hafta     (salt okunur)
Hedef:      Bitiş tarihi (zorunlu)
```
Tam ekran, çünkü alttan panel klavye ve 2,0 yazı ölçeğiyle sıkışıyor. Değişiklik varken çıkışta "Değişiklikler kaydedilmedi" sorulur. Geçmişi olan kayıtta tür değişimi kapalı tutulmalı (Ajan 3 ile).

### A27. Hafta (Yüksek, M)
```
│ Hafta                  ‹  Bugün  › │
│ 14–20 Aralık                       │
│  Pzt  Sal  Çar  Per  Cum  Cmt  Paz │
│  14  ▓15▓  16   17   18   19   20  │  ▓ = bugün (sarı)
│  ▇    ▅    ·    ·    ·    ·    ·   │  bitme oranı
│  5/6  3/7  0/4  0/2   –    –   0/1 │
│ Bu hafta 8/20 · Alışkanlık 1/3   › │  → Hafta özeti
│ ────────────────────────────────── │
│ 15 Aralık Salı                     │
│ (Bugün ekranıyla aynı satırlar)(+) │
```
- Seçili gün mürekkep çerçeveli, bugün sarı; ikisi aynı anda görülebilir. Kayıtsız günde "0/0" yerine "–".
- 360 dp'de 8 dp kenar boşluğuyla gün hücresi 49 dp eder; 48 dp sınırı tutar. 320 dp'de 43 dp'ye düşer; orada da şerit yatay kaymalı.
- Geçmiş gün işaretlenebilir (A16). 1,5 ölçek üstünde şerit yatay kayar.

### A28. Notlar (Orta, M)
```
│ Notlar                           ⋮ │
│ Bugün · 15 Aralık Salı             │
│ ┌────────────────────────────────┐ │
│ │ Bugünü kısaca yaz…             │ │
│ └──────────────────── Kaydedildi ┘ │
│ Aralık 2026                        │
│ 14 Pzt  Toplantı notu: bütçe…      │  → tam ekran düzenle
│ 12 Cmt  Kitap bitti, sıradaki…     │
```
Yazma durunca ve ekrandan çıkınca otomatik kayıt. "Kaydedildi" yalnız gerçek kayıttan sonra görünür. Boş geçmiş: "Yazdığın günler burada sıralanır."

### A29. Özet (Yüksek, M)
```
│ ✕  Gün özeti        [Gün | Hafta]  │
│ 15 Aralık Salı                     │
│ 3/7 bitti                     %43  │
│ ━━━━━━━━━━──────────────           │
│ Yüksek   ━━━━━━━━────────   1/2    │
│ Orta     ━━━━━━━━────────   2/4    │
│ Düşük    ────────────────   0/1    │
│ Kalanlar                           │
│ ☐ Haftalık raporu…      Yarına taşı│
```
- İlerleme satırından ve 23:00 bildiriminden açılır; her saatte kullanılabilir (FR-19). Hafta sekmesi gün çubuklarını ve her alışkanlığın `2/3` sonucunu gösterir (FR-18).
- Kaydı olmayan öncelik satırı gizlenir; prototip bunu yanıltıcı biçimde %0 gösteriyor (`helpers.ts`, `calculateCompletionRate`).
- Bildirim izni yoksa ertesi açılışta kapatılabilir "Dün 5/8 bitti ›" satırı çıkar (§9.9).

### A30. Ayarlar (Orta, S)
```
│ ←  Ayarlar                         │
│ Görünüm                            │
│   Tema      [Sistem | Açık | Koyu] │
│ Bildirimler                        │
│   Gece 23:00 özeti           (—●)  │
│   İzin kapalı · Telefon ayarını aç │  yalnız izin yoksa
│ Uygulama                           │
│   Sürüm                     1.1.0  │
```
"Uygulama adı", "Yapımcı", "Son güncelleme" ve "Hakkında" penceresi kaldırılır. Sürüm elle yazılmamalı; bugün "1.0.0" iki yerde sabit (`settings_screen.dart:61`, `:141`). Bildirim izni ilk açılışta değil, kullanıcı bu anahtarı açınca veya ilk özet teklifinde istenir.

---

## 5. Görsel yön

### Yön 1: "Ajanda" (tavsiye)
**Fikir:** SRS §3.1'e göre kullanıcı bugün kağıt ajanda kullanıyor. Alınan şey süs değil, düzen: satır çizgileri, solda işaret kolonu, mürekkep ve tek fosforlu kalem.
- **Renk anlam taşır:** mavi = eylem ve bitmiş iş, sarı = yalnız bugün, kırmızı = gecikmiş, zorunlu uyarısı ve silme. Türün rengi yoktur.
- Kart ve gölge yok; 1 dp ayraç. Köşe 4/8/16 dp: kutu 4, alan 8, panel 16.
- Yazı: IBM Plex Sans; sayılarda eşit genişlikli rakam. Uygulamaya gömülür (çevrimdışı, NFR-10).
- **Riski:** fazla sade kalabilir. Karşılığı sarı bugün işareti ve tarih tipografisi.

### Yön 2: "Ritim"
**Fikir:** alışkanlık ve seri öne çıkar. Çam yeşili ana renk, erik moru hedef rengi, tonlu bloklar, 16–28 dp köşeler, sistem yazısı, dolan halkada belirgin hareket.
- **Gücü:** daha canlı, ilerleme hissi yüksek. **Riski:** blok sayısı arttıkça "sade ve dikkat dağıtmayan" arayüzden (NFR-6) uzaklaşır; çok kayıtta kalabalıklaşır. Yeşil, "tamamlandı" anlamıyla da karışır.

**A31. Tavsiye: Ajanda** (Yüksek, M). Asıl iş liste okumak; satır düzeni kayda daha çok yer bırakıyor, renk az olduğu için uyarı gerçekten fark ediliyor ve bakımı kolay. Ritim'den hafta noktaları ve halka alınmalı; taslakta ikisi de var.

### A32. Renk rolleri: Ajanda
| M3 rolü | Açık | Koyu | Kullanım |
|---|---|---|---|
| `surface` | `#F7F9F9` | `#11181B` | Zemin |
| `surfaceContainer` | `#ECF0F0` | `#1B2428` | Panel, gezinme |
| `surfaceContainerHigh` | `#E1E7E7` | `#263136` | Menü, basılı satır |
| `onSurface` | `#182023` | `#E3E9EA` | Ana metin |
| `onSurfaceVariant` | `#4A565A` | `#AFBCC0` | İkincil ve bitmiş metin |
| `outline` | `#6F7C80` | `#87959A` | Kutu, halka, alan çerçevesi |
| `outlineVariant` | `#C6D0D2` | `#3B484D` | Satır çizgisi (süs) |
| `primary` / `onPrimary` | `#17466B` / `#FFFFFF` | `#9CC9EC` / `#06304E` | Eylem, dolu kutu |
| `primaryContainer` / `on…` | `#D3E4F2` / `#0B2A42` | `#1F4A6B` / `#D3E4F2` | Seçili çip |
| `tertiary` | `#6B5B00` | `#E2CB5A` | Zeminde sarı aileden metin |
| `tertiaryContainer` / `on…` | `#F6E27A` / `#2B2500` | `#5A4D00` / `#FAE88A` | **Yalnız bugün** |
| `error` / `onError` | `#B3261E` / `#FFFFFF` | `#F2B8B5` / `#601410` | Gecikmiş, sil |
| `errorContainer` / `on…` | `#F9DEDC` / `#410E0B` | `#8C1D18` / `#F9DEDC` | Uyarı satırı |

**Hesaplanan kontrastlar [H]**

| Çift | Sınır | Ajanda açık | Ajanda koyu | Ritim açık | Ritim koyu |
|---|---|---|---|---|---|
| onSurface / surface | 4,5 | 15,65 | 14,61 | 16,46 | 14,57 |
| onSurfaceVariant / surface | 4,5 | 7,17 | 9,20 | 7,96 | 9,51 |
| onSurfaceVariant / containerHigh | 4,5 | 6,06 | 6,84 | 6,66 | 7,19 |
| primary / surface | 4,5 | 9,35 | 10,23 | 7,60 | 10,85 |
| onPrimary / primary | 4,5 | 9,88 | 7,77 | 7,92 | 7,69 |
| onPrimaryContainer / primaryContainer | 4,5 | 11,34 | 7,17 | 12,31 | 7,35 |
| tertiary / surface | 4,5 | 6,36 | 11,04 | 7,35 | 10,57 |
| onTertiaryContainer / tertiaryContainer | 4,5 | 11,75 | 6,79 | 12,69 | 8,31 |
| error / surface | 4,5 | 6,18 | 10,50 | 6,27 | 10,83 |
| onError / error | 4,5 | 6,53 | 7,66 | 6,53 | 7,66 |
| onErrorContainer / errorContainer | 4,5 | 12,77 | 7,16 | 12,77 | 7,16 |
| outline / surface | 3,0 | 4,08 | 5,80 | 4,29 | 5,99 |
| outline / containerHigh | 3,0 | 3,44 | 4,31 | 3,60 | 4,53 |

- **Yasak çift:** Ajanda koyu temada `onSurfaceVariant` / `tertiaryContainer` **4,31** ile kalıyor. Sarı zeminde yalnız `onTertiaryContainer` kullanılır.
- Sarı zeminin açık sayfaya kontrastı 1,23. Bugün bu yüzden yalnız renkle anlatılmaz: kalın rakam ve "Bugün" ekran okuyucu etiketi de gerekir.
- Bitmiş iş saydamlıkla soldurulmaz; `onSurfaceVariant` ve üst çizgi kullanılır.

Ritim ana renkleri (açık / koyu): `surface` `#FAFAFC`/`#121413`, `primary` `#0F5C4A`/`#84D6BB`, `primaryContainer` `#CDEBDF`/`#14503F`, `tertiary` `#7A3E6D`/`#EBB3DB`, `tertiaryContainer` `#F6DAEE`/`#5F2A54`.

### A33. Tipografi, ölçü, ikon, hareket (Orta, S)
- **Yazı (sp/satır):** ekran başlığı 28/34 yarı kalın; bölüm 14/20 yarı kalın; kayıt başlığı 16/24; ayrıntı 13/18; düğme 14/20. **En küçük 12.** Büyük harfli bölüm başlığı yok.
- **Boşluk:** 4/8/12/16/24. Sayfa kenarı 16. Satır en az 56 dp; tek satırlık görevde yaklaşık 56, iki satırlıkta 72 [T]. Bugünkü 117–221 dp yerine ekranda iki kattan fazla kayıt hedeflenir.
- **İkon:** Material Symbols, tek çizgi kalınlığı, 24 dp; dokunma alanı 48 dp. Tür ve öncelik işaretleri küçük özel çizim. Emoji yok.
- **Hareket:** kutu dolumu 150 ms; biten satırın bölüm sonuna inişi 250 ms; panel sistem varsayılanı. Kutlama animasyonu yok. `MediaQuery.disableAnimations` açıksa geçiş anında olur. Tamamlamada hafif titreşim.

---

## 6. Flutter tarafı

**A34. Tema** (Yüksek, M): `lib/theme/` altında `app_color_schemes.dart` (A32'deki iki açık `ColorScheme`), `app_theme.dart`, `app_spacing.dart`. `fromSeed` tek başına kullanılmaz; seçilen renkleri değiştirir ve mevcut genel görünüme götürür. `MaterialApp`: `theme`, `darkTheme`, `themeMode`. Ayar `runApp` öncesi okunur (A18). `isDarkMode` kaydı varsa Açık/Koyu'ya, yoksa Sistem'e çevrilir.
**Kural:** `lib/theme/` dışında `Colors.` ve `Color(0x` yasak; küçük bir testle denetlenir.

**A35. Bileşenler** (Yüksek, L)

| Bileşen | Yerine geçtiği |
|---|---|
| `ItemRow` + `TaskLeading`, `HabitLeading`, `GoalLeading` | İki ayrı kart |
| `HabitWeekDots`, `PriorityMark`, `SectionHeader` | Yıldız, etiketler, ilerleme çubuğu |
| `DayProgressLine` | `StatCard` ×3 |
| `WeekStrip` | Hafta günleri |
| `QuickAddSheet`, `ItemEditorScreen`, `FieldRow` | Pencere ve 685 satırlık form |
| `AsyncListView` (yükleniyor, boş, hata, dolu) | Üç kopya boş durum |
| `showUndoSnackBar` | Onaysız silmeler |

Ekranlar veritabanını doğrudan çağırmamalı. Sekmeler durumunu korumalı (bugün her geçişte yeniden kuruluyor: `main.dart:50`); bu, ortak veri akışı gelmeden yapılırsa ekranlar bayat kalır. Sıra Ajan 3 ile belirlenmeli.

**A36. Yerelleştirme** (Orta, S): `flutter_localizations`, `intl`, `lib/l10n/app_tr.arb`, `locale: Locale('tr')`. Tarihler `DateFormat`; elle yazılmış ay listeleri silinir. Çoğul ve ekler tek metinde kurulmalı ("7 işin 3'ü" eki sayıya göre değişir; güvenli biçim "3/7 bitti"). Tür adı veritabanında ekran metni olarak duruyor (`'Görev'`); sabit anahtar olmalı.

**A37. Testler** (Yüksek, M)
- **Widget:** 2 etkileşimle ekleme; boş başlık mesajı; "Detaylandır" başlığı korur; sil + geri al; geçmiş gün işaretlenir; alışkanlıkta yalnız bugünün kaydı değişir.
- **Erişilebilirlik (her ekran, açık ve koyu):** `androidTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`. Mevcut 5 ekranda açık ve koyu temayla yapılan 30 denetimin 19'u kaldı [Ö]; üçünden de geçen tek durum koyu temadaki Ayarlar.
- **Taşma:** 320 ve 360 dp genişlik × 1,0 / 1,3 / 2,0 ölçek.
- **Golden:** Bugün (dolu, boş, hata), hızlı ekleme, Hafta, Notlar, Özet; açık ve koyu. Gerçek yazı tipi testte yüklenmeli. Görüntüler işletim sistemine göre değişebildiğinden tek ortamda üretilmeli. Ayrı bir görüntüde `ğĞ üÜ şŞ ıI iİ öÖ çÇ` denetlenmeli; IBM Plex Sans'ın Türkçe kapsamı henüz doğrulanmadı [T].

**A38. Sıra** (Yüksek): 1) ürün sahibine görsel taslak, 2) tema ve yerelleştirme, 3) `ItemRow` ve durum bileşenleri, 4) Bugün ve hızlı ekleme, 5) ayrıntı, 6) Hafta, 7) Notlar, 8) Özet ve Ayarlar.

---

## Diğer rollerle tartışmak istediğim noktalar

1. **Ajan 1, seri birimi:** FR-4.1.2 seriyi "kesintisiz gün" diye tanımlıyor ama haftalık hedef tutmazsa sıfırlıyor. Haftada 3 gün hedefi olan biri için gün serisi anlamsız. Taslakta **hafta** yazdım. Hedef bitiş tarihine dek her gün mü görünecek, gün yüzdesine girecek mi? Önerim: görünsün, yüzdeye yalnız bittiği veya son günü girsin. FR-17.1 hedefleri de saydığı için bu bir gereksinim değişikliği olur.
2. **Ajan 3, veri:** Tamamlama gün bazlı kayıt olmalı; yoksa halka, hafta noktaları, özet ve geçmiş gün işaretleme kurulamaz. "Geri al" için geciktirilmiş veya yumuşak silme gerekli. Görevin günü ile hedefin bitiş tarihi ayrı alanlar olmalı; bugün ikisi de `deadline`.
3. **Ajan 3, öncelik geçişi:** 5'ten 3'e önerim 1–2 → düşük, 3 → orta, 4–5 → yüksek.
4. **Kalite/sürüm rolü:** Golden görüntüleri hangi ortamda üretilecek? Erişilebilirlik testleri sürüm engeli olsun mu? Önerim evet.
5. **PM:** Tür etiketinin her satırda değil bölüm başlığında yazması §9.3 ve §10.2 için yeterli sayılıyor mu?
6. **İtiraz ettiğim nokta:** PM bulgusu 6 yalnız "kartlar beyaz" diyor. Daha ağırı A1: form koyu modda okunmuyor. Önemi Kritik olmalı.

## Ürün sahibine sorulması gerekenler

1. **Görsel yön:** "Ajanda" (sade, satırlı, mürekkep mavisi ve sarı) mı, "Ritim" (canlı, bloklu, yeşil) mi? Önerim Ajanda; karar görsel taslak üzerinden verilmeli.
2. **Geçmişte kalan görevler:** Üstte "Geçmişten kalan" bölümünde mi beklesin, kendiliğinden bugüne mi geçsin? Önerim beklesin; tek dokunuşla taşınsın.
3. **Not:** Günde tek not yeterli mi? SRS öyle diyor, mevcut uygulama birden çok nota izin veriyor. Önerim günde tek not; eski notlar aynı gün altında birleştirilsin.
