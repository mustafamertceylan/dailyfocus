/// Saat ve saat dilimi taşımayan takvim günü (`yyyy-MM-dd`).
///
/// Gün aritmetiği UTC üzerinden yapılır; yaz saati geçişleri günü kaydırmaz.
class Day implements Comparable<Day> {
  factory Day(int year, int month, int date) =>
      Day._(DateTime.utc(year, month, date));

  /// [moment] anının yerel takvim günü.
  factory Day.of(DateTime moment) => Day(moment.year, moment.month, moment.day);

  factory Day.parse(String iso) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso);
    if (match != null) {
      final day = Day(
        int.parse(match[1]!),
        int.parse(match[2]!),
        int.parse(match[3]!),
      );
      // DateTime 31 Şubat'ı mart ayına taşır; burada reddedilir.
      if (day.iso == iso) return day;
    }
    throw FormatException('Geçersiz gün', iso);
  }

  const Day._(this._utc);

  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get date => _utc.day;

  /// 1 = pazartesi … 7 = pazar.
  int get weekday => _utc.weekday;

  String get iso => _utc.toIso8601String().substring(0, 10);

  Day get next => plus(1);

  /// Haftanın pazartesisi.
  Day get monday => plus(1 - weekday);

  Day plus(int days) => Day(year, month, date + days);

  /// [other] gününden bu güne kaç gün var; geçmişse negatif.
  int daysSince(Day other) => _utc.difference(other._utc).inDays;

  bool operator <(Day other) => compareTo(other) < 0;
  bool operator <=(Day other) => compareTo(other) <= 0;
  bool operator >(Day other) => compareTo(other) > 0;
  bool operator >=(Day other) => compareTo(other) >= 0;

  @override
  int compareTo(Day other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is Day && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => iso;
}
