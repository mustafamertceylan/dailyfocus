# DailyFocus: Tur 2 öneri listesi

Tarih: 2026-12-16 · Sürüm 1.0.0 üzerinden. Durum: ürün sahibi Paket 1'i ve Paket 2'nin taslağını onayladı (2026-12-16). Paket 1 ile 15. maddenin tik düzeltmesi kodlandı (1.1.0). Paket 2 de onaylanıp kodlandı; istisna: Hafta şeridi taslaktaki hâliyle "çok dolu" bulundu ve sadeleştirildi (gün, tarih, ince çizgi). Simge (Yaprak) şimdilik kabul edildi, beğenilmedi. Açılışa "M.M.C." eklendi. 12. maddedeki yazı boylarını azaltma yapılmadı.
Yöntem: görsel tasarımcı, etkileşim tasarımcısı, kullanışlılık uzmanı ve denetçi, 84 ekran görüntüsü ve kod üzerinden bağımsız inceledi. [K] = PM kodda ya da görüntüde doğruladı.

## Paket 1: Güven (1.1)
1. [K] Üst sayfalardaki "Bitti" yalnız sayfayı kapatıyor, Odak'ta işi tamamlıyor. `OverPage.closeLabel` varsayılanı "Tamam" olur.
2. [K] Alışkanlık yalnız silinebiliyor, geçmişi de gidiyor; `archiveHabit` arayüze bağlı değil. "Sil" sorar: "Bırak, geçmişi kalsın / Tümüyle sil".
3. [K] Yeni bildirim öncekini kapatınca ilk silmenin "Geri al"ı bitiyor (`actions.dart`). Art arda silmeler birleşir.
4. [K] Enter'a basılmayan satır sekme değişince kayboluyor; taslak saklanır. Aynı şey `+` sayfasında.
5. [K] Boşaltılan not geri alınamadan siliniyor. "Not silindi · Geri al".
6. [K] `run` yalnız `RuleException` yakalıyor; kayıt hatası görünmüyor. "Kaydedilemedi" ve işaretin geri dönmesi.
7. [K] İkinci geri yükleme ilk "önceki kayıtlar" kopyasını eziyor. Son 3 kopya saklanır.
8. [K] Sayılar: alışkanlık başlamadan önceki gün boş daire; "7 kaldı" yerine yetişebilen gün; özette bugünden / geçmişten kalan ayrımı. Hafta toplamı taşınan işi birkaç kez sayıyor.

## Paket 2: Görünüm (1.2, önce taslak)
9. [K] Simge Flutter logosu; kendi simgemiz ve temaya uygun açılış ekranı.
10. [K] Ajanda: fosforlu çizgi yazıyla çakışıyor; delikli köşe satırların üstüne biniyor.
11. [K] Ritim: iş çubukları gün grafiği sanılıyor.
12. Bölümler arası boşluk ve daha az yazı boyu.
13. Boş ekranlar (özellikle Ritim ve Hafta).
14. Koyu temada küçük vurgular daha parlak.
15. [K] Görev tiki çizilmeden beliriyor; animasyon, satır geçişi, hafif titreşim.
16. Odak ve Ritim'in diğer ekranlarda da kendi biçim dili (S6'yı genişletir, ürün sahibi kararı).

## Paket 3: Günlük akış (1.3, kullanımdan sonra)
17. "Hepsini bugüne al".
18. Hafta'da gün sayfasına "Günün notu".
19. Biten işler "12 iş bitti" satırında toplanır.
20. Metinler: "Son 4 haftanın 0'ı", "Yeni satır" vb.; "Yarına al" tek ad.
21. `+` sayfasında "Yüksek öncelik".
22. Satıra uzun basınca menü.
23. Yedek hatırlatması; arama; uzun not listesinde hız.

## Yapılmayacaklar
Geçmiş işi kendiliğinden taşımak · alt iş, etiket, puan · ekleme sayfasını uzatmak.

## Anlaşmazlıklar ve PM kararı
- İlk iş: görselci simge, etkileşimci "Bitti", kullanışlılık "Hepsini bugüne al", denetçi "Bırak" dedi. Karar: gerçek kayıtlar tutulmaya başlanacağı için önce kayıp ve yanlış anlama (Paket 1).
- Odak ve Ritim daha da ayrışsın mı: kullanıcının temaları kullanması beklenir.
