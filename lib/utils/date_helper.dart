class DateHelper {
  static String formattedDate() {
    final now = DateTime.now();
    final months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    final weekdays = [
      'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe',
      'Cuma', 'Cumartesi', 'Pazar'
    ];

    final day = now.day;
    final month = months[now.month - 1];
    final year = now.year;
    final weekday = weekdays[now.weekday - 1];

    return '$day $month $year, $weekday';
  }

  // Kısa tarih formatı (örn: 24 Nisan)
  static String shortDate(DateTime date) {
    final months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  // Haftanın günü (örn: Perşembe)
  static String weekdayName(DateTime date) {
    final weekdays = [
      'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe',
      'Cuma', 'Cumartesi', 'Pazar'
    ];
    return weekdays[date.weekday - 1];
  }
}