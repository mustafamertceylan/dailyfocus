# DailyFocus

Kişisel günlük plan uygulaması (Flutter, Türkçe, çevrimdışı). Kararlar ve fazlar: `docs/tur1-kararlar.md` (D numaraları kodda ve testlerde geçer).

## Katmanlar
- `lib/domain/`: saf Dart iş kuralları (gün, plan, alışkanlık). Flutter ve drift içermez.
- `lib/data/`: drift veritabanı ve depolar. Tablo değişince `dart run build_runner build`, üretilen dosya commit edilir. Şema sürümü artınca ayrıca:
  - `dart run drift_dev schema dump lib/data/db/app_db.dart drift_schemas/app_db/`
  - `dart run drift_dev schema steps drift_schemas/app_db lib/data/db/app_db.steps.dart`
  - `dart run drift_dev schema generate drift_schemas/app_db test/data/generated`
- `lib/app/`: uygulama kökü, `Skin` (tema renkleri), `Settings`, `Today`, `AppActions` (geri alınabilir işlemler).
- `lib/ui/`: ortak parçalar. `lib/features/`: ekranlar.

## Temalar
Üç tema var: Ajanda, Odak, Ritim. Ajanda varsayılandır ve yalnız kullanıcı Ayarlar'dan değiştirir. Düğme ve sekme yerleri her temada aynıdır; renk, yazı tipi ve Bugün'ün üst kısmı değişir. Üst kısımlar `today_headers.dart` içinde. Yeni tema: `AppStyle`, `Skin.resolve`, üst kısım, Ayarlar'daki küçük resim. Onaylı taslak: `docs/tur1-ekler/taslak/uc-tema.html`. Köşe biçimi ve "bugün" işareti de temaya göredir (`Skin.corner`, `Skin.spark`).

## Ajanda'da satırlar
İş yazıldığı satırda kalır (`items.line`, yalnız `due_day` sayfası için), bitince de yerinden oynamaz. Yerleştirme `placeOnLines`, ekran `task_lines.dart`. Satırsız işler (`+` ile eklenen, başka günden gelen) ilk boş satıra geçer. Odak ve Ritim sıralı listeyi kullanır.

## Simge ve açılış ekranı
Simge `drawable/ic_launcher_foreground.xml` ("Gün doğumu", kullanıcı seçti; diğer seçenekler `docs/tur2-ekler/simge/`), eski Android için `mipmap-*/ic_launcher.png`. Açılışta altta "M.M.C." (`splash_signature.xml`); Android 12+ `values-v31`, eskiler `launch_background.xml` kullanır. Açılış en az 1,5 saniye durur (`_splashTime`, `lib/main.dart`). Kaynak dosyası silinince release derlemesi "not found" derse `build/app/intermediates` silinir.

## Yedekleme
`BackupService` dosyayı yazar ve geri yükler, `Backups` (lib/app) ekranın işlemlerini yapar. Dosya seçici `MainActivity.kt` içindeki `dailyfocus/backup_files` kanalıdır, yalnız Android. Geri yüklemeden önceki kayıtların son üç kopyası `onceki-kayitlar-*.sqlite` olarak saklanır. Tablo eklenince `_replaceFrom` listesine de eklenir.

## Komutlar
- `flutter analyze`, `flutter test`, `dart format lib test`
- Telefon için: `flutter build apk --debug --target-platform android-arm64`
- Gradle bu bilgisayarda ağ hatası verirse: `JAVA_TOOL_OPTIONS=-Djava.net.preferIPv6Addresses=true`

## Dikkat
- Debug sürümü `com.mmc.dailyfocus.dev` ("DailyFocus Dev") olarak ayrı kurulur. Release, `android/key.properties` olmadan bilerek derlenmez.
- Asıl sürüm: `flutter build apk --release --target-platform android-arm64`. İmza dosyası depo dışındadır; `key.properties` içeriği okunmaz, yazdırılmaz.
- Sürüm yükseltirken `pubspec.yaml` (`+` sonrası sayı da artar) ve `lib/app/version.dart` birlikte değişir.
- MIUI, USB kurulumunda telefonda "Yükle" onayı ister (`INSTALL_FAILED_USER_RESTRICTED`).
- Widget testlerinde veritabanı çağrıları `tester.runAsync` içinde yapılır; yoksa test takılır.
- `textContrastGuideline` fosforlu çizgide yanılır; renkler `test/app/skin_test.dart` içinde ölçülür.
