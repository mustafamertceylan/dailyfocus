# DailyFocus

Kişisel günlük plan uygulaması (Flutter, Türkçe, çevrimdışı). Kararlar ve fazlar: `docs/tur1-kararlar.md` (D numaraları kodda ve testlerde geçer).

## Katmanlar
- `lib/domain/`: saf Dart iş kuralları (gün, plan, alışkanlık). Flutter ve drift içermez.
- `lib/data/`: drift veritabanı ve depolar. Tablo değişince `dart run build_runner build`, üretilen dosya commit edilir.
- `lib/app/`: uygulama kökü, `Skin` (tema renkleri), `Settings`, `Today`, `AppActions` (geri alınabilir işlemler).
- `lib/ui/`: ortak parçalar. `lib/features/`: ekranlar.

## Temalar
Üç tema var: Ajanda, Odak, Ritim. Ajanda varsayılandır ve yalnız kullanıcı Ayarlar'dan değiştirir. Düğme ve sekme yerleri her temada aynıdır; renk, yazı tipi ve Bugün'ün üst kısmı değişir. Üst kısımlar `today_headers.dart` içinde. Yeni tema: `AppStyle`, `Skin.resolve`, üst kısım, Ayarlar'daki küçük resim. Onaylı taslak: `docs/tur1-ekler/taslak/uc-tema.html`.

## Komutlar
- `flutter analyze`, `flutter test`, `dart format lib test`
- Telefon için: `flutter build apk --debug --target-platform android-arm64`
- Gradle bu bilgisayarda ağ hatası verirse: `JAVA_TOOL_OPTIONS=-Djava.net.preferIPv6Addresses=true`

## Dikkat
- Debug sürümü `com.mmc.dailyfocus.dev` ("DailyFocus Dev") olarak ayrı kurulur. Release, `android/key.properties` olmadan bilerek derlenmez.
- MIUI, USB kurulumunda telefonda "Yükle" onayı ister (`INSTALL_FAILED_USER_RESTRICTED`).
- Widget testlerinde veritabanı çağrıları `tester.runAsync` içinde yapılır; yoksa test takılır.
- `textContrastGuideline` fosforlu çizgide yanılır; renkler `test/app/skin_test.dart` içinde ölçülür.
