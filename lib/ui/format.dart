import '../domain/day.dart';
import '../domain/habit.dart';
import '../domain/models.dart';
import '../domain/plan.dart';
import '../domain/views.dart';

const monthNames = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', //
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];
const weekdayNames = [
  'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar', //
];
const weekdayShort = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
const weekdayLetters = ['P', 'S', 'Ç', 'P', 'C', 'C', 'P'];

String monthName(Day day) => monthNames[day.month - 1];
String weekdayName(Day day) => weekdayNames[day.weekday - 1];

/// "15 Aralık"; yıl bugünkünden farklıysa "20 Ocak 2027".
String dayMonth(Day day, Day today) =>
    '${day.date} ${monthName(day)}${day.year == today.year ? '' : ' ${day.year}'}';

/// "Bugün", "Yarın", "Dün" ya da "17 Aralık Perşembe".
String relativeDay(Day day, Day today) => switch (day.daysSince(today)) {
  0 => 'Bugün',
  1 => 'Yarın',
  -1 => 'Dün',
  _ => '${dayMonth(day, today)} ${weekdayName(day)}',
};

String weekRange(Day monday) {
  final end = monday.plus(6);
  return monday.month == end.month
      ? '${monday.date}–${end.date} ${monthName(end)}'
      : '${monday.date} ${monthName(monday).substring(0, 3)} – '
            '${end.date} ${monthName(end).substring(0, 3)}';
}

/// ISO hafta numarası: perşembesi o yıla düşen hafta sayılır.
int weekNumber(Day day) {
  final thursday = day.monday.plus(3);
  return thursday.daysSince(Day(thursday.year, 1, 1)) ~/ 7 + 1;
}

String typeName(ItemType type) => switch (type) {
  ItemType.task => 'Görev',
  ItemType.habit => 'Alışkanlık',
  ItemType.goal => 'Hedef',
};

String priorityName(Priority priority) => switch (priority) {
  Priority.low => 'Düşük',
  Priority.medium => 'Orta',
  Priority.high => 'Yüksek',
};

String frequency(int target) => target == 7 ? 'Her gün' : 'Haftada $target';

String _possessive(int n) =>
    "$n'${const ['ı', 'i', 'si', 'ü', 'ü', 'i', 'sı', 'si', 'i'][n]}";

/// "4 haftadır tutuyor" ya da "Son 8 haftanın 6'sı". Geçmiş yoksa boş.
String streakText(HabitStreak streak) {
  if (streak.current >= 2) return '${streak.current} haftadır tutuyor';
  if (streak.recentWeeks == 0) return '';
  return 'Son ${streak.recentWeeks} haftanın ${_possessive(streak.recentMet)}';
}

const saveFailedText =
    'Kaydedilemedi. Telefonda boş yer olduğuna bakıp yeniden dene.';

String violationText(Violation violation) => switch (violation) {
  Violation.blankTitle => 'Önce bir başlık yaz.',
  Violation.titleTooLong => 'Başlık en çok $maxTitleLength harf olabilir.',
  Violation.dueDayRequired => 'Hedef için son günü seç.',
  Violation.pastDate => 'Geçmiş bir gün seçilemez.',
  Violation.futureCompletion => 'Günü gelmeden işaretlenemez.',
  Violation.beforeStart => 'Eklendiği günden öncesine işaretlenemez.',
  Violation.afterArchive => 'Bırakıldıktan sonrası işaretlenemez.',
  Violation.completedDateLocked =>
    'Bitmiş işin günü değişmez. Önce işareti kaldır.',
  Violation.typeHasHistory => 'Geçmişi olan kaydın türü değişmez.',
  Violation.wrongType => 'Bu işlem bu kayıt türünde yapılamaz.',
  Violation.invalidWeeklyTarget => 'Haftada 1 ile 7 gün arasında seç.',
  Violation.futureNote => 'Gelecek güne not yazılamaz.',
  Violation.staleScreen => 'Gün değişti. Ekran yenilendi, yeniden dene.',
  Violation.notFound => 'Bu kayıt artık yok.',
};

/// Günün bütün işi bitti ya da ileri alındı mı?
bool isDayClosed(DayView view) =>
    view.remaining.isEmpty &&
    view.overdue.isEmpty &&
    view.summary.progress.total + view.summary.postponedCount > 0;

/// "2/4 bitti · 1 taşındı"
String dayResult(DaySummary summary) {
  final progress = summary.progress;
  final moved = summary.postponedCount;
  if (progress.total == 0) return moved == 0 ? 'Plan yok' : '$moved iş taşındı';
  return '${progress.done}/${progress.total} bitti'
      '${moved == 0 ? '' : ' · $moved taşındı'}';
}
