# DailyFocus: Tur 1 ekip brifingi (2026-12-15)

Hazırlayan: Proje Yöneticisi (ana oturum). Ürün sahibi Türkçe iletişim kurar; raporlar ve arayüz Türkçe.

## Amaç
Ürün sahibinin sözü: "Daha önce bazı kodlamalar yapmıştım ama şimdi daha profesyonel bir uygulama yapmak niyetindeyim."
Bu aşama **yalnız analiz ve tartışmadır. Kaynak kod değiştirilmez.** Çıktı, PM'in karar dokümanına girdi olacak raporlardır.

## Kaynaklar
- Mevcut kod: `C:/Users/MMC/AndroidStudioProjects/dailyfocus` (Flutter, ~2.580 satır Dart, sqflite + provider + shared_preferences)
- SRS: `C:/Users/MMC/Desktop/DailyFocus Mobile Productivity App/src/imports/srs_Dokümanı_ToDoList.txt` (docx ile metni aynı, docx'i okumaya gerek yok)
- Figma Make'ten çıkmış React prototipi: aynı masaüstü klasöründe `src/app/` (`components/ui/` hazır shadcn bileşenleri, önemsiz)

## PM'in doğruladığı durum
- Flutter 3.41.7 / Dart 3.11.5; `flutter doctor` temiz. Android SDK 34–36. AVD `research` var; bir fiziksel Android cihaz bağlı.
- `main` = `origin/main` (github.com/mustafamertceylan/dailyfocus), 2 commit. Commit'lenmemiş 2 dosya var.
- `flutter analyze`: 60 bulgu. **Çalışma kopyası derlenmiyor**: `notes_screen.dart`'a yanlışlıkla üç kez örnek kod yapıştırılmış (satır ~141–203). `test/widget_test.dart` Flutter'ın şablon sayaç testi, o da derlenmiyor.
- Commit'li sürüm (HEAD) **her açılışta veritabanını siliyor**; silen blok yalnız commit'lenmemiş değişiklikte kaldırılmış.

## PM'in kod okuyarak gördüğü ilk bulgular (doğrulayın, çürütün, genişletin)
1. Alışkanlıklar `deadline` olmadan kaydediliyor, oysa ana ekran ve haftalık ekran yalnız `deadline = gün` ile sorguluyor: alışkanlık hiçbir ekranda görünmüyor.
2. Tamamlama tek `isCompleted` bayrağı; tamamlama geçmişi (SRS Completion Log), streak, özet yok.
3. `openDatabase(version: 4)` için `onUpgrade` yok.
4. Kayıt düzenleme yok (FR-4); görev taşıma yok (FR-7); bildirim yok (FR-17.1, FR-8.1).
5. Öncelik kodda 1–5, SRS'te 1–3.
6. Karanlık modda kartlar sabit beyaz; renkler sabit kodlu.
7. Geçmişte kalan tamamlanmamış görevler ana ekrandan sessizce kayboluyor.
8. `applicationId = com.example.dailyfocus`, release debug anahtarıyla imzalı, varsayılan ikon.

## Ürün sahibinin bilinen tercihleri (Radio_Timer projesinden)
- Her yeni özellik için ekrana yeni düğme eklenmez; menüde toplanır. Görünür arayüz değişikliğinden önce taslak (mockup) görmek ister.
- Doğrulanmış her tur sürüm numarasını artırır, CLAUDE.md güncellenir.

## Rapor kuralları
- Her bulgu/öneri numaralı (önek rolünüzde), önem (Kritik/Yüksek/Orta/Düşük), efor (S/M/L), kanıt (`dosya:satır` veya FR no).
- Doğrulanan ile tahmin edileni ayırın. Süslemeyin; en önemli şey en üstte.
- Yalnız kendi rapor dosyanızı yazın. Uygulama kodu, git, cihaz ve emülatöre dokunmayın.
- Sona iki bölüm: "Diğer rollerle tartışmak istediğim noktalar" ve "Ürün sahibine sorulması gerekenler" (en çok 3, yalnız gerçekten onun kararı olanlar).
