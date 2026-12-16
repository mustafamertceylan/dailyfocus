/// Eklenmeden bırakılmış başlıklar. Uygulama açık kaldıkça saklanır,
/// kendiliğinden kayda dönüşmez.
class Drafts {
  /// Bugün'deki yazma satırı.
  String line = '';

  /// Ajanda'da [line] metninin durduğu satır.
  int? lineAt;

  /// `+` sayfası.
  String sheet = '';
}
