# Ajan 4: Kullanışlılık raporu (Tur 1, 2026-12-15)

**Yöntem:** SRS'in tamamı, prototipin tüm uygulama ekranları ve `lib/` altındaki ekranlar okundu; uygulama çalıştırılmadı, kullanıcıyla görüşülmedi.
**İşaretler:** **[D]** kodda, SRS'te veya kaynakta doğrulandı. **[T]** tasarım yargım ya da tahminim.
**Efor:** S, M, L tahmindir ve mimarın onayına muhtaçtır.

## 1. Sonuç

DailyFocus'u kullanılır kılacak şey yeni özellik değil, **her gün kapanan bir döngü**: sabah bak, gün içinde işaretle, akşam kapat. Bunu dört şey taşır:

1. **Doğru bir Bugün ekranı:** bugünün işleri, bugünün alışkanlıkları ve dünden kalanlar tek ekranda.
2. **Hiçbir şeyin sessizce kaybolmaması:** bitmeyen görev ertesi gün karar bekler, silinen geri alınır.
3. **Kaçırınca dönülebilmesi:** kaçırılan gün sıfır ve kırmızı olarak gösterilmez.
4. **Bir dakikalık akşam kapanışı:** kalanlar yarına aktarılır, sabah liste hazır olur.

Mevcut kod dördünü de karşılamıyor. Alışkanlık hiç görünmüyor, hedef yalnız son gününde görünüyor, bitmeyen görev gece yarısı kayboluyor, özet yok.

| SRS riski | Yanıt | Öneriler |
|---|---|---|
| Birkaç gün sonra bırakma (§3.2, §11.3-3) | Kaçırılan günden sonra dönüş kolay olsun; akşam tek ve işe yarar bir hatırlatma gelsin | U3, U7, U9, U10 |
| Aşırı basit kalma (§11.3-1) | Geçmiş birikip anlam kazansın: hafta şeridi, seri, hedefe atılan adım | U2, U7, U8, U14 |
| Karmaşıklaşma (§11.3-2) | Kartta ve formda alan azalsın; dört sekme dışında ekran açılmasın | U12, U24–U30 |

## 2. Koddan çıkan kullanışlılık sorunları

Brifingin 1, 2, 4, 5 ve 7. bulgularını kodda doğruladım. Aşağıdakiler bunlara ek ve hepsi **[D]**.

| No | Sorun | Kanıt | Önem |
|---|---|---|---|
| a | **Hedef yalnız bitiş gününde görünür.** Sorgu `deadline = gün`; 30 günlük hedef 29 gün ana ekranda yok. | `database_helper.dart:84-89` | Kritik |
| b | **"Tamamlananları temizle" onaysız ve kalıcı siler.** Geçmişi, dolayısıyla her özeti yok eder. | `home_screen.dart:77-83, 101-105` | Kritik |
| c | **"Detaylandır" yazılan başlığı atar.** Form başlığı almıyor, kullanıcı yeniden yazar. | `quick_add_dialog.dart:38-52` | Yüksek |
| d | Kaydırarak silmede geri alma yok. | `home_screen.dart:147-158` | Yüksek |
| e | **Alışkanlık formu "Hangi Günler Yapıldı?" diye soruyor**, yani yeni alışkanlıkta geçmişi. Listedeki kutu ise bu alanı değil `isCompleted`'i değiştiriyor; haftalık ilerleme işaretlemeyle hiç artmaz. | `detail_add_screen.dart:616-618`, `home_screen.dart:61-67` | Yüksek |
| f | Haftalık ekranda bugünün ve **gelecek günlerin** bekleyen her görevi kırmızı zeminli. | `weekly_screen.dart:283-287` | Yüksek |
| g | Geçmiş gün kilitli; dün yapılan iş bugün işaretlenemez. | `weekly_screen.dart:293-301` | Yüksek |
| h | Görev yarına konsa bile başlangıç saati şu andan önce seçilemez; aralık en az 1 saat. SRS'te saat alanı yok. | `detail_add_screen.dart:399-411, 477-491` | Orta |
| i | Uygulama açıkken gece yarısı geçerse liste dünde kalır; yükleme yalnız `initState`'te ve işlem sonrasında. | `home_screen.dart:23-34` | Orta |
| j | Yalnız boşluktan oluşan başlık kaydedilebilir (§10.1'e aykırı). | `quick_add_dialog.dart:31`, `detail_add_screen.dart:128` | Düşük |

**Prototip doğrudan örnek alınmamalı [D]:**
- Özet düğmesi 22:00'den önce hiçbir şey göstermez (`DailySummary.tsx:14-17`), FR-19'a aykırı.
- O öncelikte hiç görev yoksa "%0" yazar (`helpers.ts`, `calculateCompletionRate`); kullanıcı yapmadığı bir hata için başarısız görünür.
- `QuickAdd` hep bağlı kaldığı için düzenleme formu mevcut kayıtla dolmaz (`QuickAdd.tsx`, `useState` başlangıç değerleri); kod okumasıyla saptandı, çalıştırılmadı.
- Düzenlenen kayıt bugüne taşınır (`App.tsx:59`).

Prototipten alınmaya değer olanlar: alttan açılan ekleme paneli, tek dokunuşla düzenleme, tamamlananların alta inmesi, kendiliğinden kaydolan gün notu.

## 3. Günün akışı

### Sabah (hedef: 30 saniye)
Uygulama Bugün ekranında açılır (NFR-5). Araya ekran ya da sihirbaz girmez.

```
Bugün · 15 Aralık Salı                    ⋮
2 / 5 görev  ▓▓▓▓░░░░░░

DÜNDEN KALANLAR (2)          [Hepsini bugüne al]
 ○ Faturayı öde               Bugün · Yarın · ⋯

GÖREVLER
 ○ ! Raporu gönder                       zorunlu
 ○ Marketi ara

ALIŞKANLIKLAR
 ○ Kitap oku             ● ● ○ · · · ·   2/5
 ✓ Yürüyüş               ● ● · · · · ·   2/3

HEDEFLER
 Sunumu bitir            12 gün kaldı · 4 adım

 TAMAMLANANLAR (2) ▸                      (+)
```
Bu bir taslaktır, görünüm kararı değildir. Ürün sahibi değişiklikten önce mockup görmeli. Boş bölümün başlığı gösterilmez.

### Gün içi (hedef: 5 saniye)
İşaretle ya da ekle, çık. Kutu = tamamla, karta dokunma = düzenle, kaydırma = sil ve "Geri al". Gün içinde uygulama kendiliğinden bildirim göndermez.

### Akşam (hedef: 1 dakika)
Bildirime dokununca **Günü kapat** paneli açılır. Aynı panel ⋮ menüsünden her an açılabilir (FR-19).
1. Sonuç: "5 görevden 3'ü bitti." Alışkanlıklar ayrı satırda.
2. Kalanlar: "Hepsini yarına al" ya da tek tek Yarın / Başka gün / Sil.
3. Alışkanlıklar: unutulan işaretler burada tamamlanır.
4. İsteğe bağlı tek satır gün notu (FR-20.1 ile aynı kayıt).

Kapatılmayan gün hata değildir; kalanlar sabah "Dünden kalanlar"da bekler. Uzun aradan sonra da aynı bölüm çıkar, "5 gündür girmedin" gibi sitem yazılmaz.

## 4. Görev, alışkanlık, hedef

Kullanıcı türü ezberlememeli; her biri farklı bir soruya yanıt verir.

| | Görev | Alışkanlık | Hedef |
|---|---|---|---|
| Soru | Bugün ne yapacağım? | Bu hafta kaç kez yaptım? | Nereye varmak istiyorum? |
| Tarih | Planlanan gün | Yok, haftalık sayı | Bitiş tarihi (zorunlu) |
| Bugün'de ne zaman | Kendi gününde, bitmezse "Dünden kalanlar"da | Haftalık sayı dolana kadar her gün; dolunca işaretlenebilir kalır ama alta iner | Her zaman, altta tek satır |
| Kutu | Var, bir kez | Var, **her gün için ayrı** | Günlük kutu yok; hedef sayfasında "Hedefe ulaştım" |
| Günlük orana girer mi | Evet | Hayır, kendi haftasında | Hayır |
| Kaçırılınca | Karar bekler | Hafta içinde telafi edilir | Süre geçince: uzat / bitir / bırak |

### 4.1 Bitmeyen görev
- **Öneri:** görev kendiliğinden bugüne yazılmaz, kaybolmaz da. "Dünden kalanlar"da durur ve oradan doğrudan işaretlenebilir.
- **Neden sessiz taşıma değil [T]:** eski işler bugünün listesini şişirir, sabah başlamadan borç hissi doğar.
- En yeni 3 kayıt görünür, kalanı "4 tane daha" altında toplanır.
- Bugüne alınan görev bugünün sayısına eklenir. Dünün kaydında "taşındı" kalır; başarısız diye yazılmaz, dünün oranı da sonradan değişmez.

### 4.2 Alışkanlık ve seri
**SRS kendi içinde çelişiyor [D]:** §1.3 seriyi "kesintisiz gün sayısı" diye tanımlıyor, FR-4.1.2 hafta sonunda sıfırlıyor. Haftada 3 günlük bir alışkanlıkta gün serisi zaten anlamsız.

Öneri:
- **Seri birimi hafta olsun:** "4 haftadır tutuyor." Sıfırlama kuralı (§10.6) korunur ama hafta sonunda işler.
- Seri bitince "0" yazmak yerine kalıcı bilgi gösterilir: "Son 8 haftanın 6'sı · en uzun 5 hafta."
- Kaçırılan gün boş nokta olur; kırmızı ve çarpı kullanılmaz.
- İlk yarım hafta seriyi bozmaz. Perşembe eklenen "haftada 5", daha doğarken başarısız olurdu.
- Haftalık sayı değişirse (FR-4.1.1) geçmiş haftalar eski sayıyla değerlendirilir.
- Hedefin üstü de kaydedilir (4/3 olabilir).
- Son birkaç gün geriye dönük işaretlenebilir.
- "Her gün" seçeneğinde bir gün kaçırmak haftayı bozar. 6/7'yi yeterli saymayı öneririm **[T]**; karar ürün sahibinin (Bölüm 9).

**Dayanak:**
- Yedi deneylik bir çalışmada, kayıtta kırık seri görmek devam etme isteğini sağlam seri görmeye göre azaltıyor; seri onarılabiliyorsa etki zayıflıyor ([Silverman ve Barasch, 2023](https://www.colorado.edu/business/faculty-research/2023/04/19/or-track-how-broken-streaks-affect-consumer-decisions)). Etki büyük değil: bir deneyde yaklaşık %66'ya karşı %58 ([Psychology Today](https://www.psychologytoday.com/us/blog/ulterior-motives/202306/how-broken-streaks-sap-motivation)).
- Tek bir kaçırma alışkanlık oluşumunu anlamlı biçimde etkilemiyor, çok düzensiz yapmak ise engelliyor ([UCL](https://www.ucl.ac.uk/epidemiology-health-care/research/behavioural-science-health/research/healthy-habits/science-of-habits)).

### 4.3 Hedef
Hedefe günlük kutu koymak anlamsız: "Sunumu bitir" 30 gün boyunca işaretsiz durur ve oranı düşürür. Öneri:
- Hedef satırına dokununca "Bugün için adım ekle" çıkar; bu, hedefe bağlı sıradan bir görev yaratır. SRS §3.3'teki tümleştirme böyle karşılanır.
- İlerleme **sayıyla** gösterilir ("4 adım tamamlandı, 12 gün kaldı"). Yüzde yanıltır: tek adım ekleyip bitiren %100 görür.

## 5. Üç SRS fikri gerçek hayatta işler mi?

### 5.1 İki etkileşimle ekleme (FR-15): evet, ama tanımı netleşmeli
Yazma sayılmazsa bugünkü akış zaten iki dokunuş: `+`, "Hızlı Kaydet". Sorun dokunuş sayısı değil, akıştaki pürüzler. UC-1'deki "tür seçer" adımı ise bu sınırla çelişiyor **[D]**.
- `+` → alttan panel, klavye açık → yaz → **klavyedeki Bitti** = kaydet.
- Panel açık kalır, peş peşe ekleme yapılır.
- Panelde tek sıra seçenek: `Bugün` `Yarın` `Tarih` ve `Detay`. Varsayılan: görev, bugün, orta. Dokunulması gerekmez.
- "Detay" aynı paneli büyütür, **başlık korunur**.
- Haftalık ekranda seçili güne aynı panelle eklenir.

### 5.2 23:00 bildirimi (FR-17.1): bu haliyle hayır
- **Geç:** 23:00'te yapılacak bir şey kalmaz, yüzde yalnız karne olur **[T]**.
- **İçerik işe yaramaz:** 1–2 yüksek öncelikli görevde sonuç hep %0, %50 ya da %100'dür. Hiç yoksa yüzde tanımsızdır.
- **Saat garanti değil [D]:** Android'de kesin olmayan alarm verilen saatten önce çalmaz, pil kısıtı yoksa 1 saat içinde gelir ([Android belgeleri](https://developer.android.com/develop/background-work/services/alarms)). Yani 23:00 bildirimi 23:50'de gelebilir. Kesin alarm izni yeni kurulumda kapalıdır ve belge bunu saatin temel işlev olduğu uygulamalara ayırır.
- **İzin [D]:** Android 13+ yeni kurulumda bildirim kapalıdır; belge, izni kullanıcı uygulamayı tanıdıktan sonra istemeyi öneriyor ([Android belgeleri](https://developer.android.com/develop/ui/views/notifications/notification-permission)).
- **SRS çelişkisi [D]:** §8.4 bildirimi V1 dışı sayıyor, FR-17.1 ve §9.9 V1'e koyuyor.

Öneri:
- Varsayılan **21:30**, saat ayarlardan değişir, kapatılabilir. Kesin alarm izni istenmez; kabul ölçütü "seçilen saatten sonraki 1 saat içinde (pil kısıtları dışında)" olur.
- Metin eyleme çağırır: "2 iş kaldı: Faturayı öde, Raporu gönder. Yarına alalım mı?"
- O gün plan yoksa ya da her şey bittiyse bildirim gelmez.
- İzin ilk açılışta değil, ilk "Günü kapat" sonunda istenir. Reddedilirse uygulama içi panel yeter.
- **Uygulama notu [T]:** zamanlanmış yerel bildirimin metni önceden sabitlenir. Her değişiklikte akşam bildirimi güncel metinle yeniden kurulmalı, sonraki günlere genel bir metin konmalı, telefon yeniden başlayınca alarm tekrar kurulmalı.

### 5.3 Zorunlu görev (FR-8.1): yalnız nadir kalırsa
- "Zorunlu" ile "yüksek öncelik" kullanıcı için neredeyse aynı şey. Her şey zorunlu olunca uyarı görmezden gelinir **[T]**.
- Gün boyu duran kırmızı bant (prototip) sabah 09:00'da bile suçlar.
- **Öneri:** zorunlu görev listenin başında `!` ile durur; akşam bildiriminde adı önce geçer; akşam saatinden sonra vurgulanır. Ayrı bildirim, açılır pencere ve sabah uyarısı yok. Alışkanlıkta zorunlu seçeneği olmaz (§7.1 de böyle diyor; kodda var).

## 6. Benzer uygulamalar

Yıldızlı kaynakları arama sonucundaki alıntıdan aldım, sayfanın kendisini açmadım.

| Uygulama | Çözüm | Alınacak ders |
|---|---|---|
| **Todoist** | Gecikenler Bugün görünümünde ayrı bölümde, toplu "Reschedule" var; birikmesine izin vermemeyi öğütlüyor ([yardım](https://www.todoist.com/help/articles/plan-your-day-with-the-today-view-UVUXaiSs)) | Ayrı bölüm ve tek dokunuşla toplu taşıma (U3) |
| **TickTick** | "Plan Your Day" geciken ve bugünkü işleri tek tek gezdirir: ertele, bitir, sil. Günlük bildirimin saati seçilir, hafta sonu atlanabilir ([blog](https://blog.ticktick.com/2020/12/08/20-lesser-known-ticktick-features/)) | Akşam paneli ve ayarlanabilir saat (U9, U10) |
| **TickTick** | Alışkanlıklar Bugün listesinin altında ayrı bölümdür, kapatılabilir ([blog](https://blog.ticktick.com/?p=37))* | Tek ekran, ayrı bölüm (U1) |
| **Microsoft To Do** | "My Day" her gece boşalır, bitmeyenler ertesi gün öneri olarak çıkar ([destek](https://support.microsoft.com/en-us/ToDo/my-day-and-suggestions))* | Sessiz taşıma yok, unutma da yok (U3) |
| **Loop** | Tekrar puanı güçlendirir, kaçırma zayıflatır; uzun seriden sonra birkaç kaçırma ilerlemeyi yok etmez. "Haftada 3" destekli ([README](https://raw.githubusercontent.com/iSoron/uhabits/dev/README.md)) | Sıfırlama yerine süreklilik göster (U7). Puan formülünü kopyalamayın, açıklaması zor |
| **Streaks** | En çok 24 alışkanlık; "haftada birkaç kez" var; hatırlatma alışkanlığın genelde yapıldığı saatte ve yalnız yapılmadıysa gelir ([App Store](https://apps.apple.com/us/app/streaks/id963034692)) | Yapıldıysa sus (U10) |

Akşam yarını yazmanın olası ek yararı: 57 kişilik bir laboratuvar çalışmasında yatmadan önce yapılacaklar listesi yazanlar, bitirdiklerini yazanlardan ortalama 9 dakika erken uyudu ([PubMed](https://pubmed.ncbi.nlm.nih.gov/29058942/))*. Örneklem küçük; ürün vaadi yapılmamalı. Yine de akşam ekranının karneden çok yarına bakmasını destekliyor.

## 7. Öneriler (her grup değer/efor sırasında)

### 7.1 İlk sürümde mutlaka

| No | Öneri | Önem | Efor | Kanıt |
|---|---|---|---|---|
| **U6** | Silmede "Geri al"; "Tamamlananları temizle" kaldırılır, tamamlananlar katlanır bölüme iner | Kritik | S | 2b, 2d |
| **U4** | Hızlı ekleme: Bitti ile kaydet, panel açık kalsın, Bugün/Yarın/Tarih, başlık korunsun (5.1) | Kritik | S–M | FR-15, 2c |
| **U2** | Tamamlama **gün bazında** kaydedilir; alışkanlık her gün yeniden işaretlenir. U1, U7, U9, U14'ün ön koşulu | Kritik | M–L | §7.1 Completion Log, 2e |
| **U1** | Bugün ekranı tür bölümleriyle; üç sayaç kartı yerine tek ilerleme çubuğu | Kritik | M | FR-5, §9.1, 2a |
| **U3** | "Dünden kalanlar": Bugün / Yarın / Başka gün / Sil ve toplu taşıma (4.1) | Kritik | M | FR-7, brifing 7 |
| **U5** | Karta dokununca düzenleme; tarih değişikliği FR-7'yi karşılar | Kritik | M | FR-4, FR-7 |
| **U12** | Sadeleştirme: 3 öncelik, kartta yalnız yüksek öncelik işaretli, saat aralığı çıkar, bugünün tarihi karta yazılmaz | Yüksek | S | FR-12, NFR-6, 2h |
| **U13** | Geçmiş gün işaretlenebilir; haftalık ekranda kırmızı zemin kalkar | Yüksek | S | 2f, 2g |
| **U11** | Zorunlu: üstte sabit, akşam vurgusu, ayrı bildirim yok (5.3) | Orta | S | FR-8.1 |
| **U7** | Hafta şeridi ve hafta serisi; cezasız gösterim (4.2) | Yüksek | M | FR-4.1.2, §10.6 |
| **U9** | "Günü kapat" paneli, ⋮ menüsünden her an açılır | Yüksek | M | FR-17, FR-19, UC-3 |
| **U10** | Akşam bildirimi: 21:30, ayarlanabilir, eyleme dönük, gereksizse sessiz (5.2) | Yüksek | M | FR-17.1, §9.9 |
| **U8** | Hedef satırı: kalan gün ve "bugün için adım ekle" (4.3) | Yüksek | M | FR-1, §3.3, 2a |
| **U15** | İlk açılış: tanıtım ekranı yok; boş listede tek cümle ve odaklanmış ekleme. Gün değişince liste yenilenir | Orta | S | §2.3, 2i |
| **U14** | Haftalık özet, Haftalık sekmesinin üstünde: gün çubukları, toplam oran, alışkanlık hedefleri | Orta | M | FR-18 |

**Zaman daralırsa kesme sırası:** önce U14'ün çubukları, sonra U8'in adım bağlantısı (kalan gün satırı kalsın). **U1–U6 kesilmemeli**; biri eksikse günlük döngü kırılır.

**Önerilen başarı ölçütü [T]:** ürün sahibi uygulamayı kendi telefonunda 14 gün kullansın; en az 10 gün açılmış ve kaybolan kayıt olmamış olsun. Analitik gerekmez.

### 7.2 Sonraki sürümler

| No | Öneri | Önem | Efor | Not |
|---|---|---|---|---|
| U22 | Dosyaya yedekle / geri yükle (ayarlarda) | Yüksek | M | §11.4 veri kaybı. Başkalarına dağıtılacaksa V1'e alınmalı |
| U16 | Ana ekran widget'ı: bugün listesi ve `+` | Yüksek | M–L | Uygulamayı açmadan hatırlatır; ilk sürümden sonraki en değerli aday |
| U18 | Alışkanlığı duraklat (hastalık, tatil) | Orta | S–M | Seriyi dürüst biçimde korur |
| U19 | Tarihsiz "Bir ara" listesi | Orta | M | Sürekli ertelenen işlere yer; V1'de karmaşıklık katar |
| U17 | Başlıkta "yarın", "cuma" tanıma | Orta | M | Panel düğmeleri çoğu ihtiyacı görür |
| U20 | Alışkanlığa belirli günler ve kendi hatırlatma saati | Orta | M | Önce haftada X yeter mi görülsün |
| U23 | Aylık görünüm / ısı haritası | Düşük | M | Veri birikmeden boş görünür |
| U21 | İsteğe bağlı sabah bildirimi | Düşük | S | Varsayılan kapalı |

### 7.3 Yapılmamalı

| No | Ne | Neden |
|---|---|---|
| U24 | Öncelik bazında yüzdeli 23:00 bildirimi (FR-17.1'in şimdiki hali) | Geç, az sayıda görevde anlamsız, eylemsiz. Öncelik kırılımı da gerekmez; U10 yerine geçer |
| U25 | Gün bazında "kesintisiz gün" serisi | Haftada X modeliyle çelişir, tek günde her şeyi sıfırlar |
| U26 | Hedefi günlük kutulu kayıt olarak göstermek ve orana katmak | Her gün başarısız görünür |
| U27 | Puan, rozet, seviye, ateş simgesi | İşi değil uygulamayı ödüllendirir; sadelik vaadiyle çelişir |
| U28 | Saat aralığı / takvim gibi zaman bloklama | SRS'te yok, takvim uygulamalarının işi |
| U29 | Sürükle-bırakla günler arası taşıma | SRS'te zaten opsiyonel. Yarın / Tarih aynı işi daha erişilebilir yapar |
| U30 | V1'de hesap, bulut, yapay zekâ önerisi; yeni sekme veya ikinci yüzen düğme | Günlük döngüye katkısı yok; ürün sahibinin düğme tercihine de aykırı |

## 8. SRS'te değiştirilmesini önerdiğim maddeler

| Madde | Şimdi | Öneri |
|---|---|---|
| FR-17.1, §10.6 | 23:00, öncelik bazında yüzde | Ayarlanabilir (21:30), kalan işler ve eylem; 1 saatlik tolerans |
| FR-4.1.2, §1.3 | Gün serisi, haftada sıfırlanır | Hafta serisi; "son 8 haftanın kaçı" ve en uzun seri korunur |
| FR-8 | "Her kayıt" için kutu | Görevde bir kez, alışkanlıkta gün bazında, hedefte günlük kutu yok |
| FR-17 | Toplam görev | Yalnız görevler; taşınan ayrı sayılır; görev yoksa yüzde gösterilmez |
| FR-15 / UC-1 | 2 etkileşim ama tür seçimi adımda | "Yazma hariç 2 dokunuş"; tür seçimi isteğe bağlı |
| FR-15.1 | Kaydettikten sonra detaylandır | Kaydetmeden önce aynı panelde, sonra karta dokunarak |
| FR-2 (Tarih) | "Günlük veya haftalık bağlama", belirsiz | Görev: gün. Alışkanlık: haftalık sayı. Hedef: bitiş tarihi |
| FR-7 (ek) | Yalnız elle taşıma | Yeni madde: geçmişte kalan bitmemiş görev kaybolmaz |
| §7.1 | `current_week_count`, `HabitStreak` saklanır | Kayıttan hesaplansın; saklanan sayaç geriye dönük işaretlemede bozulur |
| §8.4 | Bildirim V1 dışı | V1'de |

## Diğer rollerle tartışmak istediğim noktalar

1. **Mimar / veri:** "Taşındı" bilgisi nasıl tutulacak? Yalnız tarih güncellenirse dünün oranı geriye dönük değişir. Taşıma kaydı ya da özgün tarih gerekir. Haftalık hedefin geçmişi de saklanmalı.
2. **Mimar:** Bildirim metnini her değişiklikte yeniden kurmak kabul edilebilir mi; gerçek cihazın pil kısıtlarında ne kadar gecikiyor?
3. **Tasarım:** Beş bölümlü Bugün ekranı küçük telefonda kalabalık olur mu? Boş bölümleri gizlemek yetmezse ilk katlanacak bölüm Hedefler olmalı.
4. **Test:** Şu kenar durumlar kabul ölçütüne girsin: gece yarısı açık uygulama, hafta ortasında eklenen alışkanlık, haftalık sayının değişmesi, birkaç gün aradan dönüş, o gün hiç görev olmaması.
5. **PM / kapsam:** 15 maddelik ilk sürüm tek geliştirici için büyük. U1–U6 ve U12–U13'ü önce çıkarıp ürün sahibine kullandırmayı, U7–U11'i ikinci adımda eklemeyi öneriyorum.

## Ürün sahibine sorulması gerekenler

1. **Akşam bildirimi 23:00 yerine 21:30'da gelsin (saat ayarlanabilir), yüzde yerine kalan işleri söyleyip yarına almayı önersin mi?** Önerim: evet.
2. **"Her gün" seçilen alışkanlıkta haftada bir gün kaçırmak seriyi bozsun mu?** Önerim: bozmasın, 6/7 yeterli sayılsın.
3. **"Zorunlu" ayrı bir işaret olarak kalsın mı, yoksa "yüksek öncelik" ile birleşsin mi?** Birleşmesi daha sade olur; ayrı kalacaksa U11'deki sınırlı haliyle öneriyorum.
