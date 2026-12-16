# Ajan 3 – Backend / Mimari Raporu (Tur 1)

Tarih: 2026-12-15. Kapsam: veri katmanı, iş kuralları, bildirim, derleme, test. Proje kodu değiştirilmedi.

**Kanıt etiketleri:** **[D]** doğruladım (kod okuma, resmî belge veya çalıştırma). **[T]** tahmin / mühendislik yargısı. **[X]** doğrulayamadım.
Önem: Kritik / Yüksek / Orta / Düşük. Efor: S (yarım güne kadar), M (1–3 gün), L (3 günden fazla); insan geliştirici için kaba tahmindir [T].

---

## 1. Kararların özeti

| Konu | Öneri | Elenen |
|---|---|---|
| Çatı | Flutter'da kal, aynı repoda kal, `lib/` içini yeniden yaz | React Native / Kotlin; yeni repo; parça parça yama |
| Veritabanı | **drift** (SQLite) | sqflite'ta kalmak, Isar/Hive, ObjectBox |
| Durum yönetimi | **provider + ChangeNotifier** (zaten var) | Riverpod, Bloc |
| Şema | 5 tablo; streak, sayaç ve `status` **saklanmaz, hesaplanır** | SRS §7'nin birebir uygulanması |
| 23:00 bildirimi | **Her veri değişikliğinde metni hesaplanmış bildirimi yeniden zamanla**, 7 gün ileriye | 23:00'te arka planda Dart çalıştırmak, WorkManager |
| Zamanlama | Varsayılan yaklaşık; "tam saatinde" isteğe bağlı izin | `USE_EXACT_ALARM` |
| Yedek | Android Auto Backup + elle `.sqlite` dışa/içe aktarma | JSON şeması, bulut senkronu |
| Kimlik | İlk gerçek kullanımdan **önce** applicationId + kalıcı imza | Sonraya bırakmak |

**En önemli üç iş:** (1) tamamlama geçmişini tutan şema, (2) applicationId ve imzayı veri birikmeden sabitlemek, (3) migration testleri. Bu proje her açılışta veri silen bir sürümü commit'ledi; tekrarını disiplin değil test engellemeli.

**Neyi çalıştırarak sınadım [D]:** §4'teki şemayı ve §5'teki yüzde/streak kurallarını geçici bir projede, Flutter 3.41.7 üzerinde gerçek drift ile kurdum. 8 test geçti (§9.1). Aynı paketlerle Android release derlemesi de başarılı (B19).

---

## 2. Mevcut kodun değerlendirmesi

### 2.1 PM bulgularının sağlaması

| PM | Sonuç | Kanıt |
|---|---|---|
| 1 Alışkanlık görünmüyor | Doğru | `detail_add_screen.dart:133-143` deadline vermiyor; `database_helper.dart:86, 99` yalnız `deadline = ?` |
| 2 Geçmiş yok | Doğru | `task_model.dart:9`, `database_helper.dart:45` |
| 3 `onUpgrade` yok | Doğru | `database_helper.dart:29-33` |
| 4 Düzenleme/taşıma/bildirim yok | Doğru | `updateTask` yalnız tamamlama için çağrılıyor (`home_screen.dart:65`, `weekly_screen.dart` `_toggleTaskCompletion`) |
| 5 Öncelik 1–5 | Doğru | `detail_add_screen.dart:229`, `color_helper.dart:60-69` |
| 7 Geçmiş görev kayboluyor | Doğru; ayrıca haftalık ekranda geçmiş gün **işaretlenemiyor**, yani görev hiçbir yerden tamamlanamaz | `weekly_screen.dart` `onChanged: isPast ? null` |
| 8 applicationId, debug imza | Doğru | `build.gradle.kts:24, 37` |

### 2.2 Ek bulgular [D]

| No | Bulgu | Önem | Kanıt |
|---|---|---|---|
| B-a | **Haftalık ilerleme haftaya bağlı değil.** `weeklyProgress` yalnız "haftanın günü → bool"; hafta bilgisi yok, hiç sıfırlanmaz ve yalnız oluşturma formunda girilir. Alışkanlık görünür hâle getirilse bile yanlış sayardı. | Yüksek | `task_model.dart:15, 82-91`; `detail_add_screen.dart:616-618` |
| B-b | "Tamamlananları temizle" onaysız ve **kalıcı siler**; özet ekranı gelince yüzdeleri bozar. | Yüksek | `home_screen.dart:77-83` |
| B-c | Kimlik = milisaniye, çakışma = `replace`: aynı ms'de iki kayıt sessizce birbirini ezer. Olasılık düşük, sonucu veri kaybı. | Orta | `home_screen.dart:40`, `database_helper.dart:108` |
| B-d | "Bugün" yalnız `initState`'te yükleniyor; uygulama açık kalıp gece yarısı geçerse dünün listesi kalır. | Orta | `home_screen.dart:23-26` |
| B-e | Türkçe arayüz etiketi veritabanı değeri olarak saklanıyor (`'Görev'`); yanlışlıkla yapıştırılan kod ise `'habit'` yazıyor. | Orta | `color_helper.dart:24-49`, `notes_screen.dart:150` |
| B-f | İleri tarihli görevde bile başlangıç saati "şu andan önce olamaz". | Orta | `detail_add_screen.dart:399` |
| B-g | Bitiş seçilmezse `"10:00-"` gibi yarım değer kaydediliyor. | Düşük | `detail_add_screen.dart:418` |
| B-h | `build()` içinde durum değiştiriliyor. | Düşük | `detail_add_screen.dart:248-250` |
| B-i | Gün aritmetiği yerel saat + `Duration(days:)`; yaz saati uygulayan ülkede gün kayar/tekrarlanır. | Düşük (TR), Orta (yurt dışı) | `weekly_screen.dart:35, 42` |
| B-j | `path` paketi kullanılıyor ama pubspec'te yok; üretilmiş `android/build/reports/problems-report.html` repoda. | Düşük | `database_helper.dart:3`, `git ls-files` |

---

## 3. Çatı, paketler, yapı

### B1. Flutter'da kal, projeyi yerinde dönüştür — Yüksek, S
- **Neden:** SRS §8.3 Flutter'ı zaten sayıyor, araç zinciri kurulu, bilgi birikimi var. İhtiyaç (liste, SQLite, yerel bildirim) Flutter'a tam uyuyor.
- **Elenen – React Native:** Elde React prototipi var ama web bileşenleri (shadcn/Tailwind); RN'de yeniden kullanılamaz, yalnız görsel referanstır.
- **Elenen – yerel Kotlin:** Bildirimde en fazla denetimi verir; ancak B12 yerel kod ihtiyacını ortadan kaldırıyor ve iOS yolu kapanır.
- **Elenen – yeni repo:** Kazancı yok; git geçmişi ve kurulu Android iskeleti kaybolur.
- **Elenen – dosya dosya yama:** Model, şema ve ekranlar birlikte değişmek zorunda; ara durumlar iki veri modelini birden taşır.
- **Yöntem:** Repo aynı, `lib/` yeni yapıyla yazılır. Taşınabilecekler: tema çekirdeği, tarih/ay metinleri, form alanlarının davranış bilgisi. `task_model`, `database_helper` ve ekran içi veri erişimi atılır.

### B2. Yalnız Android'i hedefle, diğer platform klasörlerini kaldır — Orta, S
`ios/ linux/ macos/ web/ windows/` repoda 103 dosya [D], hiçbiri denenmiyor. Windows'ta iOS derlenemez. `flutter create --platforms=ios .` ile geri gelir. **Elenen:** "belki lazım olur" diye tutmak; her SDK yükseltmesinde bakım yükü. SRS §2.3 iOS'u da andığı için karar PM'in.

### B3. Katman yapısı — Yüksek, M
```
lib/
  main.dart, app.dart          # kurulum, provider ağacı, tema, gezinme
  domain/                      # SAF Dart: Flutter ve drift import'u yasak
    day.dart                   # Day: saat/dilim taşımayan takvim günü
    models.dart                # Item, Habit, DaySummary ...
    day_summary.dart  week_summary.dart  streak.dart  reminder_plan.dart
  data/
    db/  schema.drift, app_db.dart, migrations
    item_repository.dart  note_repository.dart
    settings_store.dart   backup_service.dart
  services/ reminder_scheduler.dart
  features/ today/ week/ notes/ settings/ item_form/   # ekran + view model
  shared/   widgets, theme
test/       aynı ağacın aynası
```
Veri akışı tek yönlü: ekran → view model → repository → drift; drift akışı (`watch`) → view model → ekran. Hiçbir ekran veritabanına dokunmaz.
- **Dayanak:** Flutter'ın mimari önerileri repository + MVVM'i "strongly recommend", use-case katmanını yalnız gerekirse öneriyor ([Flutter](https://docs.flutter.dev/app-architecture/recommendations)) [D].
- **Elenen – Clean Architecture (use-case sınıfları, her repository'ye arayüz):** Tek geliştirici için dosya sayısını katlar. Bu belge soyut repository'yi de öneriyor; bilerek uygulamıyorum, çünkü bellek içi SQLite zaten sahte nesne işini görüyor.
- **Elenen – şimdiki "ekran başına her şey":** Yüzde hesabı üç yerde tekrarlanırdı (ana ekran, hafta, bildirim).

### B4. Durum yönetimi: provider'da kal — Orta, S
Ekran sayısı az, asıl durum veritabanında; view model yalnız akışı dinler. **Elenen – Riverpod:** güçlü ama yeni kavram yükü; ayrıca son sürümü 3.5.0 Dart ≥3.12 istiyor, 3.41.7 ile en çok 3.3.2 [D]. **Elenen – Bloc:** olay/durum sınıfları bu boyutta fazlalık.

### B5. Veritabanı: drift — Yüksek, M
- **Neden:** (1) `drift_dev make-migrations` şema anlık görüntüsü ve **migration testi üretiyor** ([belge](https://drift.simonbinder.eu/migrations/)) [D]; projenin yaşadığı hata tam burada. (2) `watch()` akışları "kaydettikten sonra listeyi elle yenile" kodunu ve B-d türü bayatlamayı azaltır. (3) Şema düz SQL dosyasında kalır, sorgular derlemede denetlenir. (4) Testler telefonsuz koşar.
- **Bedeli:** kod üretimi (ilk üretim bu makinede 89 sn sürdü [D], sonrakiler önbellekli), APK'ya gömülü SQLite.
- **Elenen – sqflite:** Çalışır ve bağımlılığı azdır; ama migration testi, akış ve tip güvenliği elle yazılır. *Kod üretimi istenmezse makul B planıdır.*
- **Elenen – Isar (son sürüm 2023-04), Hive (2022-06):** bakımsız [D]. **ObjectBox:** bakımlı, ancak SQL ve CHECK kısıtı yok, dosya standart SQLite araçlarıyla açılamaz.

### B6. Paket listesi (pub.dev API, 2026-12-15) [D]
"3.41.7 ile" sütunu, gerçek `flutter pub get` ile **birlikte çözülen** sürümdür.

| Paket | En yeni (tarih) | 3.41.7 ile | Not |
|---|---|---|---|
| [drift](https://pub.dev/packages/drift) | 2.36.0 (12-09) | 2.34.4 | aşağıdaki uyarı |
| [drift_dev](https://pub.dev/packages/drift_dev) (dev) | 2.36.0 (12-09) | 2.34.0 | |
| [drift_flutter](https://pub.dev/packages/drift_flutter) | 0.3.1 (07-11) | 0.3.1 | |
| [build_runner](https://pub.dev/packages/build_runner) (dev) | 2.17.1 (10-14) | 2.15.1 | aşağıdaki uyarı |
| [provider](https://pub.dev/packages/provider) | 6.1.6 (12-10) | 6.1.6 | |
| [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) | 23.2.0 (12-15) | **22.3.3** (10-25) | 23.x Flutter ≥3.44 ve compileSdk 37 istiyor |
| [timezone](https://pub.dev/packages/timezone) | 0.11.2 (10-12) | 0.11.2 | |
| [flutter_timezone](https://pub.dev/packages/flutter_timezone) | 5.1.1 (10-03) | 5.1.1 | cihazın dilim adı |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | 2.5.6 (10-05) | 2.5.6 | yalnız ayarlar |
| [uuid](https://pub.dev/packages/uuid) | 4.7.0 (12-09) | 4.7.0 | |
| [intl](https://pub.dev/packages/intl) | 0.20.3 (06-25) | 0.20.2 | `flutter_localizations` ile; tr tarihleri |
| [clock](https://pub.dev/packages/clock) | 1.1.3 (08-28) | 1.1.2 | testte saati sabitleme |
| [share_plus](https://pub.dev/packages/share_plus) | 13.3.1 (10-01) | 13.3.1 | yedeği paylaş |
| [file_picker](https://pub.dev/packages/file_picker) | 13.6.3 (12-13) | 13.6.3 | yedeği seç |
| [package_info_plus](https://pub.dev/packages/package_info_plus) | 10.2.2 (10-01) | 10.2.2 | sabit yazılı "1.0.0" yerine |
| [flutter_lints](https://pub.dev/packages/flutter_lints) (dev) | 6.0.0 (2025-05) | 6.0.0 | şu an ^3.0.0 |

**Uyarı:** SDK aralığı tek başına yetmiyor. `build_runner ^2.17.1` kâğıtta Dart 3.11 ile uyumlu, ama `analyzer` üzerinden `meta ^1.18.3` istiyor; Flutter 3.41.7 `meta`yı 1.17.0'a sabitliyor ve çözümleme **başarısız** [D]. Sürümleri elle yazmak yerine `flutter pub add` ile ekleyip `pubspec.lock`'u commit'leyin.
Bilerek eklenmeyenler: go_router (4 sekme için `Navigator` yeter), get_it, freezed, permission_handler (bildirim ve alarm iznini bildirim eklentisi istiyor).

### B7. Flutter sürümü: V1'i 3.41.7'de bitir, sonra yükselt — Orta, M
Güncel kararlı sürüm **3.50.3 / Dart 3.14.3** (2026-12-10) [D, Flutter sürüm listesi]. 3.41.7 geride, ama ihtiyaç duyulan her paketin uyumlu sürümü var ve targetSdk varsayılanı 36; Play'in 31 Ağustos 2026'dan beri istediği düzey de 36 ([kaynak](https://developer.android.com/google/play/requirements/target-sdk)) [D]. **Elenen – hemen yükseltme:** yeniden yazımla aynı anda AGP 9 / compileSdk 37 geçişi iki belirsizliği üst üste koyar. Yükseltme V1 sonrasında ayrı tur olmalı; ertelendikçe paket farkı büyür.

---

## 4. Şema

### 4.1 SRS §7 eleştirisi

| SRS | Sorun | Karar |
|---|---|---|
| `User`, `user_id` | Tek kullanıcı, giriş yok | **Çıkar.** Senkron gelirse migration ile eklenir |
| `Item.status` **ve** `Completion Log` | Aynı bilgi iki yerde; alışkanlıkta tek `status` anlamsız | `status` yok; tamamlandı = `completions` satırı var |
| `CompletionLog.completed` | "Yapılmadı" satırı gereksiz | Satırın varlığı yeter |
| `Schedule.current_week_count` | Pazartesi sıfırlaması bir işin çalışmasına bağlı; uygulama açılmazsa yanlış kalır | **Hesapla** |
| `HabitStreak` tablosu | İşaret geri alınınca veya geçmiş düzeltilince sapar; `longest_streak` geri sarılamaz | **Hesapla** |
| `Schedule.weekly_target` tek değer | FR-4.1.1 ile hedef değişince **geçmiş haftalar yeni hedefle yargılanır** | `habit_targets` (haftadan itibaren geçerli) |
| `Schedule` 1-N, `repeat_type` | Görevin tek günü var; "günlük" = haftada 7 | `items.due_day` + `habit_targets` |
| `Note.date` | FR-20.1 "o güne özel **bir** not"; teklik kısıtı yok | `day` birincil anahtar |
| Taşıma (FR-7) | Geçmişten bugüne taşınan görev eski günün kaçırılmış kaydını siler, geçmiş günler yapay %100 olur | `missed_plans` |

**Hesaplama pahalı mı?** Hayır: 5 yıl × günde 10 görev (18.250 kayıt) ile yedi günlük özet toplam 132 ms, ~6.000 devreden kaydın tamamı 226 ms sürdü (masaüstü, test modu) [D]. Telefonda ölçülmedi; NFR-3 sınırı 1 sn.

### 4.2 SQL (`schema.drift`, v1) — drift ile derlendi ve sınandı [D]
```sql
CREATE TABLE items (
  id           TEXT    NOT NULL PRIMARY KEY,                 -- UUID v4
  type         TEXT    NOT NULL CHECK (type IN ('task','habit','goal')),
  title        TEXT    NOT NULL CHECK (length(trim(title)) BETWEEN 1 AND 200),
  description  TEXT    NOT NULL DEFAULT '',
  priority     INTEGER NOT NULL DEFAULT 2 CHECK (priority BETWEEN 1 AND 3),
  is_mandatory INTEGER NOT NULL DEFAULT 0 CHECK (is_mandatory IN (0,1)),
  due_day      TEXT    CHECK (due_day IS NULL OR
               due_day GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'),
               -- görevde planlanan gün, hedefte bitiş tarihi
  start_min    INTEGER CHECK (start_min BETWEEN 0 AND 1439), -- mevcut saat aralığı
  end_min      INTEGER CHECK (end_min   BETWEEN 0 AND 1439),
  start_day    TEXT    NOT NULL,                             -- oluşturulduğu gün
  archived_day TEXT,                                         -- alışkanlığı bırakma
  created_at   INTEGER NOT NULL,                             -- UTC epoch ms
  updated_at   INTEGER NOT NULL,
  CHECK ((type = 'habit' AND due_day IS NULL AND is_mandatory = 0)
      OR (type <> 'habit' AND due_day IS NOT NULL)),
  CHECK (end_min IS NULL OR (start_min IS NOT NULL AND end_min > start_min))
);
CREATE INDEX idx_items_due ON items (due_day) WHERE due_day IS NOT NULL;

CREATE TABLE completions (
  item_id      TEXT    NOT NULL REFERENCES items (id) ON DELETE CASCADE,
  day          TEXT    NOT NULL,                             -- yerel takvim günü
  completed_at INTEGER NOT NULL,
  PRIMARY KEY (item_id, day)
) WITHOUT ROWID;
CREATE INDEX idx_completions_day ON completions (day);

-- Görev/hedef en çok bir kez tamamlanır; alışkanlık günde bir kez.
CREATE TRIGGER trg_single_completion BEFORE INSERT ON completions
WHEN (SELECT type FROM items WHERE id = NEW.item_id) <> 'habit'
 AND EXISTS (SELECT 1 FROM completions WHERE item_id = NEW.item_id)
BEGIN SELECT RAISE(ABORT, 'task/goal already completed'); END;

-- Yalnız GEÇMİŞ günden taşınan görevde yazılır: "o gün yapılmadı".
CREATE TABLE missed_plans (
  item_id TEXT NOT NULL REFERENCES items (id) ON DELETE CASCADE,
  day     TEXT NOT NULL,
  PRIMARY KEY (item_id, day)
) WITHOUT ROWID;
CREATE INDEX idx_missed_day ON missed_plans (day);

CREATE TABLE habit_targets (
  habit_id      TEXT    NOT NULL REFERENCES items (id) ON DELETE CASCADE,
  from_week     TEXT    NOT NULL,                            -- haftanın pazartesisi
  weekly_target INTEGER NOT NULL CHECK (weekly_target BETWEEN 1 AND 7),
  PRIMARY KEY (habit_id, from_week)
) WITHOUT ROWID;

CREATE TABLE day_notes (
  day        TEXT    NOT NULL PRIMARY KEY,
  content    TEXT    NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);
```
Her bağlantıda `PRAGMA foreign_keys = ON` (`beforeOpen`).

### B8. Tek `items` tablosu — Yüksek, M
Günlük liste ve öncelik yüzdesi üç türü birlikte okur; tür farkları CHECK ile korunur. **Elenen – tür başına tablo:** kısıtlar daha temiz, ama her sorgu UNION, tür değiştirme (FR-15.1) satır taşıma olur.

### B9. Migration stratejisi — Kritik, M
1. **Eski veritabanından otomatik taşıma yazma, v1'den başla.** HEAD her açılışta veriyi siliyor, çalışma kopyası derlenmiyor; korunacak veri büyük olasılıkla yok [T]. Üstelik applicationId değişince yeni uygulama eski dosyaya **erişemez**. Fiziksel cihazda korunacak not varsa elle aktarılır (Soru 1).
2. `schemaVersion` 1; her değişiklikte `make-migrations`, adım adım `onUpgrade`, anlık görüntüler `drift_schemas/` altında commit'li.
3. CI, v1…vN'den son sürüme geçişi **örnek veriyle** sınar.
4. Yükseltmeden hemen önce dosyanın bir kopyası alınır (son 1 kopya).
5. Kodda veritabanı dosyası silen satır bulunmaz; CLAUDE.md kuralı olur.

**Elenen – elle `onUpgrade` + `if (old < n)`:** çalışır ama sınanmayan yolu ilk kullanıcı dener.

---

## 5. İş kuralları (saf Dart + sınanmış tek SQL)

### B10. Kurallar — Kritik, M
**Gün:** `Day` yalnız `yyyy-MM-dd` taşır; aritmetiği UTC üzerinden yapılır, yaz saatinden etkilenmez. Hafta pazartesi başlar. Gün gece yarısı değişir. **Elenen:** "gün 03:00'te biter" ayarı; 23:00 özetiyle çelişir, V1 için fazla.

**D gününün sayılan kümesi S(D)** — yalnız görev ve hedef:
- `due_day = D` ve henüz tamamlanmamış ya da D'de veya **sonra** tamamlanmış, **veya**
- D gününde tamamlanmış (asıl günü başka olsa da), **veya**
- `missed_plans` içinde D var.

Yapılan = S(D) içinde tamamlanma günü D olanlar. Sonuçlar [D, testli]:
- Pazartesinin işi salı yapılırsa pazartesi 0/1 kalır, salı 1/1 olur; geçmiş sonradan güzelleşmez.
- Erken yapılan iş yalnız yapıldığı gün sayılır.

**Yüzde:** `floor(yapılan × 100 / toplam)`; toplam 0 ise **değer yok** ("planlı iş yoktu"), %0 ya da %100 değil. Aşağı yuvarlama, her şey bitmeden %100 görünmesini engeller. Haftalık oran günlük yüzdelerin ortalaması değil, toplam yapılan / toplam sayılandır; süren haftada yalnız bugüne kadarki günler girer.

**Alışkanlık günlük yüzdeye girmez.** FR-17.1 bildirimi "görevlerin ve hedeflerin" yüzdesi diye tanımlıyor; "haftada 3" alışkanlığın hangi gün yapılacağı belli olmadığından paydaya koymak kullanıcıyı 4 gün haksız yere cezalandırır. Alışkanlık kendi satırında `bu hafta 2/3` gösterir.

**Bugün ekranı:** (1) Devreden: `due_day < bugün`, tamamlanmamış; (2) bugünün görev/hedefleri; (3) etkin alışkanlıklar. Sıralama: tamamlanmamış önce, öncelik azalan, saat, oluşturma.

**Devreden:** Otomatik taşınmaz. Kullanıcı tamamlar, "bugüne al" der, tarih verir ya da siler. Bugünün paydasına ancak tamamlanınca veya bugüne alınınca girer. **Elenen – gece otomatik taşıma:** geçmiş günü siler ve arka plan işine bağımlıdır.

**Hedef:** Yalnız bitiş gününün paydasında; öncesinde "yaklaşan" olarak görünebilir. Her gün sayılsaydı 30 günlük hedef 30 gün yüzdeyi düşürürdü.

**Haftalık hedef:** O hafta farklı gün sayısı ≥ o hafta geçerli `weekly_target`. Hedef değişikliği içinde bulunulan haftadan geçerlidir.

**Streak:** SRS kendi içinde çelişkili: §1.3 ve FR-4.1.2 "kesintisiz **gün**" derken sıfırlama **hafta** sonunda. Haftada 3 kez hedefinde gün serisi zorunlu olarak kopar. Öneri: **hedefi tutan ardışık hafta sayısı**. Süren hafta seriyi bozmaz, hedef tutunca +1 yapar; en uzun seri aynı geçişte bulunur. İlk eksik hafta başarısız olsa da seri zaten 0'dır. **Elenen:** "son başarısız haftadan beri yapılan gün sayısı"; SRS metnine daha yakın ama sayı anlaşılması güç. İkisi de aynı kayıtlardan çıktığı için sonradan değiştirmek ucuz.

**Geriye dönük işaretleme:** Serbest, ama açıkça "bu gün yapıldı" denerek; kayıttan hesaplandığı için streak ve özet kendiliğinden düzelir.

**Silme:** Kalıcı silme + "Geri al". "Tamamlananları temizle" yerine **gizle** (B-b). Alışkanlıkta varsayılan "arşivle": geçmiş kalır.

**Gün değişimi:** Uygulama öne gelince ve sonraki yerel gece yarısına kurulan zamanlayıcıda `bugün` yeniden hesaplanır; ekranlar buna bağlıdır. Saat `clock` üzerinden okunur, testte sabitlenir.

**Saat dilimi:** Günler yerel takvim günü, anlar UTC. Seyahatte geçmiş günler değişmez; işaret, o an cihazın gösterdiği güne yazılır.

### B11. Öncelik 1–3, varsayılan 2 — Yüksek, S
FR-12/13. Sıralama mevcut sorgu gibi azalan.

---

## 6. 23:00 bildirimi

### 6.1 Resmî kısıtlar [D]
- **Tam alarm:** `SCHEDULE_EXACT_ALARM`, Android 14'te yeni kurulan ve 13+ hedefleyen uygulamalara **verilmez**; kullanıcı ayardan açar, geri alınırsa uygulama durur ve tam alarmlar silinir ([1](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms), [2](https://developer.android.com/develop/background-work/services/alarms)).
- **`USE_EXACT_ALARM`** takvim ve çalar saat uygulamaları içindir; koşulu sağlamayan Play'e yüklenemez (aynı kaynaklar). DailyFocus için uygun görmüyorum. Play politika sayfasının kendisini açamadım [X].
- **Yaklaşık alarm:** `setAndAllowWhileIdle` belirtilen saatten önce çalmaz; Android 12+ **bir saat içinde** çalar, pil tasarrufu ve Doze hariç (kaynak 2). Yani 23:00 bildirimi **gece yarısından sonra** gelebilir.
- **Doze:** normal alarmlar, JobScheduler ve **WorkManager ertelenir**; `...AllowWhileIdle` çalışır ([3](https://developer.android.com/training/monitoring-device-state/doze-standby)).
- **`POST_NOTIFICATIONS`:** Android 13+ varsayılan kapalı; bağlam içinde istenmesi öneriliyor ([4](https://developer.android.com/develop/ui/views/notifications/notification-permission)).
- **Yeniden başlatma:** bütün alarmlar silinir, `BOOT_COMPLETED` ile yeniden kurulmalıdır (kaynak 2).
- **Pil:** kullanıcı uygulamayı "kısıtlı" yaparsa alarm çalışmaz; "restricted" kovada günde 1 alarm ([5](https://developer.android.com/topic/performance/power/power-details)). Xiaomi, Huawei, Samsung, OnePlus ek kısıt uygulayabilir ([dontkillmyapp](https://dontkillmyapp.com/), topluluk kaynağı). Pil muafiyetini doğrudan istemek Play politikasınca sınırlı (kaynak 3).

### B12. Çözüm: yazdıkça yeniden zamanla — Kritik, M
Brifingin dediği gibi *sabit* bir ön zamanlama yetmez. Ama 23:00'te kod çalıştırmak da gerekmiyor: **veriyi yalnız bu uygulama değiştirir.** Son değişiklikten 23:00'e kadar yüzde değişemez; doğru metin son değişiklik anında bilinir.

1. Veri, ayar, izin veya saat dilimi değişince ve uygulama açılınca `ReminderScheduler.resync()` çalışır (kısa gecikmeyle birleştirilir, sırayla yürür).
2. Saf fonksiyon `buildReminderPlan(veri, şimdi)` önümüzdeki **7 gün** için metin üretir: bugün için gerçek durum, sonraki günler için "hiç dokunulmazsa" durumu (o günün planı, 0 tamamlanan). Uygulama hiç açılmasa da doğrudur.
3. Önceki planlar iptal edilir, 7 bildirim `zonedSchedule` ile kurulur. Planlı işi olmayan güne bildirim kurulmaz.
4. 7 gün açılmayan uygulama susar; istenmeyen dürtme olmaz.

Eklenti kaynağında (22.3.3) denetledim [D]: alıcı, kayıtlı hazır metni gösteriyor, Dart başlatmıyor; aynı kimlikle kurulum eskisini güncelliyor; `BOOT_COMPLETED` ve uygulama güncellemesinde yeniden kuruyor.

**Metin:** `15 Aralık özeti: 5/10 (%50) · Yüksek %70 · Orta %40 · Düşük %50`, varsa `1 zorunlu görev açık`. **Tarih metinde olmalı**, çünkü gecikirse "bugün" yanlış olur. Dokununca *o günün* özeti açılır.

**Zamanlama kipi:** varsayılan `inexactAllowWhileIdle`, izin gerektirmez. Ayarlarda "Tam saatinde gönder" açılırsa `SCHEDULE_EXACT_ALARM` istenir ve `exactAllowWhileIdle` kullanılır; izin yoksa sessizce yaklaşık kipe düşer. Eklenti izinsiz tam alarmda hata fırlatıyor [D], bu yüzden önce `canScheduleExactNotifications` denetlenir.

**Kenar durumlar:**
- 23:00 geçmiş ama bildirim gelmemişken uygulama açılırsa: bugünkü iptal edilir, uygulama içi özet gösterilir (bayat yüzde çıkmaz).
- Telefon 23:00'te kapalıysa: açılışta geç gelir; metindeki tarih bunu anlaşılır kılar.
- Dilim değişirse: uygulama bir kez açılana kadar eski dilimin 23:00'ünde gelir. V1'de kabul.
- "Zorla durdur": uygulama yeniden açılana kadar bildirim gelmez; çözümü yok.
- İzin yoksa (§9.9): ertesi ilk açılışta uygulama içi "dünün özeti" kartı. Bildirim asla tek kanal değildir.

| Elenen | Neden |
|---|---|
| WorkManager ([0.10.10](https://pub.dev/packages/workmanager)) | Doze'da ertelenir; saat güvencesi yok |
| 23:00'te Dart çalıştırma ([android_alarm_manager_plus 5.1.2](https://pub.dev/packages/android_alarm_manager_plus)) | Kaynağında işi `JobIntentService` kuyruğuna veriyor [D]; motor başlatma, ikinci DB bağlantısı, AGP ≥8.12.1 gereği ve üretici kısıtı ek kırılma noktası. Kazancı yok |
| Yerel Kotlin alıcısı SQLite okusun | Teknik olarak sağlam; ama yüzde kuralı iki dilde yazılır |
| Ön plan servisi | Sürekli bildirim ve pil; amaca aykırı |

**Ne zaman geçersizleşir:** veri uygulama dışından değişirse (bulut senkronu, bildirimden/widget'tan tamamlama). O yollar da yazmadan sonra `resync` çağırmalıdır.

### B13. Zorunlu görev uyarısı (FR-8.1) — Orta, S
Aynı mekanizma: açık zorunlu görev varsa kurulur, tamamlanınca iptal olur. Uygulama içi vurgu + 23:00 metnindeki satır FR-8.1'i karşılar. Ancak 23:00'te gün neredeyse bitmiştir; daha erken ayrı uyarı (ör. 20:00) ürün kararıdır (Soru 3). FR-17.1 "sadece yüzde" dediği için zorunlu satırı eklemek de onay ister.

---

## 7. Yedek, kimlik, imza, CI

### B14. Yedekleme — Yüksek, M
1. **Auto Backup'ı bilinçli kullan.** `allowBackup` varsayılanı `true`; 25 MB'a kadar kullanıcının Drive'ına, yaklaşık her gece, Android 9+ ekran kilidiyle uçtan uca şifreli ([belge](https://developer.android.com/identity/data/autobackup)) [D]. Manifestte açıkça yazılmalı, `dataExtractionRules` ile yalnız DB ve ayarlar alınmalı. Kullanıcı göremez ve zorlayamaz; tek başına yeterli değildir.
2. **Elle yedek:** Ayarlar → "Yedeği dışa aktar". `VACUUM INTO` ile tek dosya, share_plus ile paylaş. Türkçe karakterli veriyle yazıp geri açmayı sınadım [D].
3. **Geri yükleme:** geçici yere kopyala → `integrity_check` + şema sürümü ≤ uygulamanınki → mevcut DB'nin güvenlik kopyası → değiştir → yeniden aç → `resync()`. Eski sürüm yedek normal migration'dan geçer.

**Elenen – JSON:** okunur ama ayrı şema, sürümleme ve çevirici bakımı ister. **Elenen – CSV:** ilişkileri taşımaz; "dışarıda incele" isteği doğarsa yalnız dışa aktarma olarak eklenir.
Yedek dosyası **şifresizdir**; ekranda söylenmeli (NFR-7). Veritabanını SQLCipher ile şifrelemeyi önermiyorum: uygulama korumalı alanı NFR-8'i karşılar, anahtar kaybı veri kaybı demektir.

### B15. applicationId — Kritik, S
`com.example.dailyfocus` → kalıcı ad, örn. `com.mmc.dailyfocus` (biçim önerisi; son ad sahibin). `namespace` ve `MainActivity.kt` paketi birlikte değişir. Sonuçları: Android yeni kimliği **ayrı uygulama** sayar; eskisi telefonda kalır, verisi ve izinleri geçmez. Yayından sonra değiştirilemez ([belge](https://developer.android.com/build/configure-app-module)) [D]. Bu yüzden ilk gerçek kullanımdan önce yapılmalı. Geliştirme için `.dev` son ekli debug kimliği: test derlemesi gerçek veriye dokunmaz.

### B16. İmza — Kritik, S
Şu an release **debug anahtarıyla** imzalı. Anahtar değişince mevcut kurulum güncellenmez, kaldırmak gerekir ve **veri silinir**. Upload keystore + `android/key.properties` ([belge](https://docs.flutter.dev/deployment/android)); ikisi de `android/.gitignore`'da zaten var [D]. Keystore ve parola **iki ayrı yerde** yedeklenir. `key.properties` yoksa release derlemesi debug'a düşmek yerine **hata vermeli**. Play'e çıkılırsa Play App Signing.
**Play dışı dağıtım:** geliştirici doğrulaması 30 Eylül 2026'da dört ülkede başladı, 2027'de küresel genişliyor; 50 cihaza kadar ücretsiz sınırlı dağıtım hesabı var ([belge](https://developer.android.com/developer-verification)) [D].

### B17. CI: GitHub Actions — Yüksek, S
Her push/PR: `flutter pub get` → `dart format --set-exit-if-changed` → kod üretimi sonrası `git diff --exit-code` → `flutter analyze` → `flutter test` → `flutter build apk --debug`. Flutter sürümü sabit (3.41.7). Güncel eylemler: checkout v7, setup-java v6, [flutter-action](https://github.com/subosito/flutter-action) v2 [D]. Release imzası CI'a **konmaz**; sır yönetimi tek geliştiricide kazançtan çok risk. **Elenen – Codemagic/Fastlane:** Play'e düzenli yayın başlarsa düşünülür.
Derlenmeyen kodun `main`'e girmesini bu adım engeller.

### B18. Derleme ayarları — Orta, S
Bildirim eklentisi core library desugaring ve `compileSdk` ≥ 35 ister [D, 22.3.3 README]; varsayılan 36 yeterli, desugaring eklenmeli. Manifeste `RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM`, iki alıcı; bildirim ikonu için `keep.xml`. `android:label` "DailyFocus" olmalı.

### B19. Bu makinede Android derlemesini engelleyen ağ sorunu — Yüksek, S [D]
Prototipin release derlemesi önce "AGP 8.11.1 bulunamadı" ile düştü. Neden: bu makineden `dl.google.com` **IPv4 üzerinden 404, IPv6 üzerinden 200** dönüyor; Java varsayılan olarak IPv4'ü seçiyor. Kök neden (servis sağlayıcı, DNS, Google uç noktası) bilinmiyor [X], geçici olabilir.
- Derleme, ortam değişkeni `JAVA_TOOL_OPTIONS=-Djava.net.preferIPv6Addresses=true` ve `--refresh-dependencies` ile **başarılı oldu** (8 dk 27 sn, ilk indirmeler dahil). Aynı ayarı `gradle.properties` içindeki `org.gradle.jvmargs`'a koymak işe yaramadı.
- Böylece B6 paket kümesi, AGP 8.11.1 / Gradle 8.14 / Kotlin 2.2.20 ve desugaring ile derleniyor: arm64 release APK **18,5 MB**. Uygulama cihazda **çalıştırılmadı**.
- Denemeler ortak Gradle önbelleğini (`~/.gradle`) kullandı. DailyFocus derlemesi "Could not find …" verirse yukarıdaki iki adım uygulanmalı. Faz 0'ın ilk işi budur.

---

## 8. Riskler

| Risk | Olasılık / etki | Karşılığı |
|---|---|---|
| Bildirim bazı telefonlarda geç gelir veya gelmez | Yüksek / Orta | B12; uygulama içi özet; fiziksel cihazda en az 3 gece deneme |
| Veri kaybı (migration, yeniden kurulum) | Orta / Çok yüksek | B9, B14, B16 |
| Yeniden yazım uzar, kullanılabilir sürüm gecikir | Orta / Yüksek | Fazların her biri kurulabilir APK ile biter |
| İmza anahtarının kaybı | Düşük / Çok yüksek | İki yerde yedek |
| 3.41.7'de kalınca paketler eskir | Kesin / Düşük | V1 sonrası ayrı yükseltme turu |

---

## 9. Test planı

### 9.1 Bu turda çalıştırılan prototip [D]
10/5 → %50 (§10.6) · geç tamamlama geçmişi değiştirmez · erken tamamlama tek sayılır · geçmişten taşıma kaçanı saklar · şema kısıtları ve kademeli silme · streak (süren hafta, kopma, hedef değişimi) · hız · `VACUUM INTO` gidiş-dönüş. **8/8 geçti.** Bildirim planı, saat dilimi ve cihaz davranışı sınanmadı.

### 9.2 Kalıcı testler
| Katman | İçerik |
|---|---|
| Birim (`domain/`) | Yukarıdakiler + yıl/ay/hafta sınırı, yaz saati olan dilim, toplam 0, `buildReminderPlan` (7 gün, 22:59/23:00, boş gün, zorunlu) |
| Veri | Bellek içi SQLite ile repository; her migration adımı örnek veriyle |
| Widget | Ekle → listede gör; boş başlık reddi; işaretle → çizili; düzenle; taşı; koyu tema |
| Cihaz (elle, sürüm başına) | İzin ver/reddet; tam alarm aç/kapat; yeniden başlat; `adb shell dumpsys deviceidle force-idle`; 23:00'te gerçek gece; yedekle → kaldır → geri yükle; eski sürümün üstüne güncelleme |

Kapsama yüzdesi hedefi koymuyorum; kural "her FR kabul ölçütü ve her düzeltilen hata için bir test". Otomatik entegrasyon testi V1'de tek akışla sınırlı (ekle → tamamla → özet).

---

## 10. Uygulama sırası

| Faz | İş | Bitti ölçütü | Efor |
|---|---|---|---|
| **0 Zemin** | Derleme ağını doğrula (B19); yapıştırılan kodu temizle, şablon testi sil, veri silen bloğun kaldırıldığı hâli commit'le; platform klasörleri (B2); applicationId, imza, ad; lint 6; CI; CLAUDE.md | CI yeşil, imzalı APK telefonda | M |
| **1 Çekirdek** | `Day`, şema, drift, repository, kurallar ve testleri; migration altyapısı | §9.2 birim + veri testleri yeşil, **arayüz yok** | M–L |
| **2 Bugün** | Hızlı ekle, detay/düzenle, tamamla, sil + geri al, devreden, alışkanlık satırı (onaylı taslakla) | Günlük kullanılabilir sürüm; FR-1–5, 8–16 | L |
| **3 Hafta ve özet** | Haftalık görünüm, taşıma, gün/hafta özeti, streak | FR-6, 7, 17–19 | M |
| **4 Bildirim** | İzin akışı, `ReminderScheduler`, ayarlar, zorunlu uyarı | FR-17.1, 8.1, §9.9; 3 gece cihaz denemesi | M |
| **5 Not ve yedek** | Günün notu, Not Defteri, dışa/içe aktarma, Auto Backup kuralları | FR-20; yedek gidiş-dönüş | M |
| **6 Sürüm** | Erişilebilirlik, ikon, R8'li release denemesi, sürüm | Kabul listesi §10 tamam | S–M |
| Sonra | Flutter yükseltmesi, iOS, widget, senkron | Ayrı karar | – |

**Sıra gerekçesi:** Kimlik ve imza veri birikmeden sabitlenmeli. Sahip uygulamayı Faz 2'den itibaren gerçekten kullanacaksa **elle dışa aktarma Faz 2'ye çekilmeli** (S).

---

## Diğer rollerle tartışmak istediğim noktalar
1. **Analist:** Streak birimi hafta mı (B10)? Alışkanlığın günlük yüzde dışında kalması kabul mü? Hedefin yalnız bitiş gününde sayılması?
2. **Tasarım:** Devreden bölümü, toplam 0 günün gösterimi, "gizle" ile "sil" ayrımı, geçmiş günü işaretleme. Bunlar kuralları doğrudan görünür kılıyor.
3. **Analist/PM:** Saat aralığı SRS'te yok, kodda var. Sütunları koydum; çıkarılacaksa şema donmadan söylenmeli.
4. **Test:** §10.6 "23:00'te" ölçütü yaklaşık kipte karşılanamaz. Öneri: "izin verilmişse 23:00'te; değilse normal koşulda 00:00'a kadar".
5. **PM:** iOS'un V1 dışında bırakılması (B2) ve mevcut çoklu not davranışının günde tek nota inmesi.

## Ürün sahibine sorulması gerekenler
1. **Telefonunuzda şu anki DailyFocus'ta korunmasını istediğiniz kayıt ya da not var mı?** Yoksa temiz başlıyoruz; yeni sürüm eskisinin verisini göremeyecek.
2. **Uygulama Google Play'e çıkacak mı, yalnız sizin ve tanıdıklarınızın telefonunda mı kalacak?** Kalıcı uygulama kimliği, imza ve hesap işleri buna bağlı.
3. **Gece özeti birkaç dakika ile bir saat arasında gecikebilir. Bu yeterli mi, yoksa tam 23:00 için telefon ayarından ek izin vermeyi kabul eder misiniz?** Zorunlu görevler için daha erken ayrı bir uyarı ister misiniz?
