import 'package:dailyfocus/domain/day.dart';
import 'package:dailyfocus/domain/habit.dart';
import 'package:dailyfocus/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pazartesi.
final week0 = Day(2026, 9, 7);

/// [counts]: 0. haftadan başlayarak her haftada yapılan gün sayısı.
HabitRecord habit(
  List<int> counts, {
  int target = 3,
  Map<Day, int>? targets,
  Day? start,
  Day? archived,
}) => HabitRecord(
  Item(
    id: 'h',
    type: ItemType.habit,
    title: 'Kitap',
    startDay: start ?? week0,
    archivedDay: archived,
    createdAt: DateTime(2026, 9, 7),
  ),
  doneDays: {
    for (final (week, count) in counts.indexed)
      // Pazardan geriye doğru: yarım ilk haftada da geçerli günler.
      for (var i = 0; i < count; i++) week0.plus(week * 7 + 6 - i),
  },
  targets: targets ?? {week0: target},
);

void main() {
  test('D15 ardışık tutan haftalar sayılır, süren hafta bozmaz', () {
    final streak = habit([3, 3, 4, 1]).streak(week0.plus(3 * 7 + 6));
    expect(streak.current, 3);
    expect(streak.longest, 3);
  });

  test('D15 süren hafta tutunca hemen sayılır', () {
    expect(habit([3, 3, 3]).streak(week0.plus(2 * 7 + 6)).current, 3);
  });

  test('tutmayan hafta bitince seri sıfırlanır', () {
    final record = habit([3, 3, 2, 0]);
    expect(record.streak(week0.plus(20)).current, 2, reason: 'pazar');
    expect(record.streak(week0.plus(21)).current, 0, reason: 'pazartesi');
  });

  test('D16 her gün 7/7 dir, 6 gün tutmaz', () {
    expect(habit([7, 6, 0], target: 7).streak(week0.plus(14)).current, 0);
    expect(habit([7, 7, 0], target: 7).streak(week0.plus(14)).current, 2);
  });

  test('D17 seri bitince son 8 hafta ve en uzun seri', () {
    final counts = [...List.filled(9, 3), 1, 0];
    final streak = habit(counts).streak(week0.plus(10 * 7));
    expect(streak.current, 0);
    expect(streak.longest, 9);
    expect((streak.recentMet, streak.recentWeeks), (7, 8));
  });

  test('D19 eksik ilk hafta seriyi bozmaz ve değerlendirilmez', () {
    final record = habit([2, 3, 3, 0], start: week0.plus(4));
    final streak = record.streak(week0.plus(21));
    expect(streak.current, 2);
    expect((streak.recentMet, streak.recentWeeks), (2, 2));
    expect(
      record.weekOf(week0, today: week0.plus(21)).status,
      HabitWeekStatus.notEvaluated,
    );
  });

  test('D19 tutan ilk hafta sayılır', () {
    final record = habit([3, 3], start: week0.plus(4));
    expect(record.streak(week0.plus(14)).current, 2);
  });

  test('D19 tutmayan arşivleme haftası değerlendirilmez', () {
    final record = habit([3, 3, 1], archived: week0.plus(16));
    final streak = record.streak(week0.plus(100));
    expect((streak.current, streak.recentWeeks), (2, 2));
  });

  test('D18 haftalık sayı geçmiş haftaları yeniden yargılamaz', () {
    final targets = {week0: 3, week0.plus(14): 5};
    final record = habit([3, 3, 5, 3], targets: targets);
    expect(record.streak(week0.plus(21)).current, 3);
    expect(record.streak(week0.plus(28)).current, 0);
  });

  test('D18 değişikliğin geçerli olacağı hafta', () {
    final start = week0.plus(2);
    Day effective(int day) =>
        targetChangeWeek(startDay: start, today: week0.plus(day));
    expect(effective(3), week0);
    expect(effective(6), week0);
    expect(effective(7), week0.plus(14));
    expect(effective(13), week0.plus(14));
  });

  test('hedefin üstü de kaydedilir', () {
    final week = habit([5]).weekOf(week0, today: week0.plus(6));
    expect((week.count, week.target, week.isMet), (5, 3, true));
  });
}
