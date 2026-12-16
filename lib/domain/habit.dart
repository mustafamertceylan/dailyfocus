import 'day.dart';
import 'models.dart';

enum HabitWeekStatus {
  met,

  /// Süren hafta; henüz tutmadı ama seriyi bozmaz (D15).
  ongoing,
  missed,

  /// Hedefi tutmayan oluşturma ya da arşivleme haftası (D19).
  notEvaluated,
}

class HabitWeek {
  const HabitWeek({
    required this.week,
    required this.target,
    required this.doneDays,
    required this.status,
  });

  /// Haftanın pazartesisi.
  final Day week;
  final int target;
  final Set<Day> doneDays;
  final HabitWeekStatus status;

  int get count => doneDays.length;
  bool get isMet => count >= target;
}

class HabitStreak {
  const HabitStreak({
    required this.current,
    required this.longest,
    required this.recentMet,
    required this.recentWeeks,
  });

  /// Hedefi tutan ardışık hafta sayısı.
  final int current;
  final int longest;

  /// Değerlendirilen son (en çok 8) haftanın kaçı tuttu (D17).
  final int recentMet;
  final int recentWeeks;
}

const int _recentWeekLimit = 8;

class HabitRecord {
  const HabitRecord(this.item, {required this.doneDays, required this.targets});

  final Item item;
  final Set<Day> doneDays;

  /// Geçerli olduğu haftanın pazartesisine göre haftalık sayı. Boş olamaz.
  final Map<Day, int> targets;

  bool isDoneOn(Day day) => doneDays.contains(day);

  bool isActiveOn(Day day) =>
      item.deletedDay == null &&
      item.startDay <= day &&
      (item.archivedDay == null || day < item.archivedDay!);

  bool isActiveInWeek(Day week) =>
      item.deletedDay == null &&
      item.startDay.monday <= week &&
      (item.archivedDay == null || week <= item.archivedDay!.monday);

  /// O hafta geçerli olan sayı: en son başlamış değer.
  int targetFor(Day week) {
    final started = targets.keys.where((from) => from <= week);
    final from = started.isEmpty
        ? targets.keys.reduce((a, b) => a < b ? a : b)
        : started.reduce((a, b) => a > b ? a : b);
    return targets[from]!;
  }

  HabitWeek weekOf(Day day, {required Day today}) {
    final week = day.monday;
    final done = {
      for (var i = 0; i < 7; i++)
        if (doneDays.contains(week.plus(i))) week.plus(i),
    };
    final target = targetFor(week);
    final HabitWeekStatus status;
    if (done.length >= target) {
      status = HabitWeekStatus.met;
    } else if (week == item.archivedDay?.monday) {
      status = HabitWeekStatus.notEvaluated;
    } else if (week >= today.monday) {
      status = HabitWeekStatus.ongoing;
    } else if (week == item.startDay.monday) {
      status = HabitWeekStatus.notEvaluated;
    } else {
      status = HabitWeekStatus.missed;
    }
    return HabitWeek(
      week: week,
      target: target,
      doneDays: done,
      status: status,
    );
  }

  /// Süren haftanın kalan günleri hedefe yetiyor mu?
  bool canStillMeet(HabitWeek week, {required Day today}) {
    final left = [
      for (var i = 0; i < 7; i++)
        if (week.week.plus(i) case final day
            when day >= today && isActiveOn(day) && !isDoneOn(day))
          day,
    ];
    return week.count + left.length >= week.target;
  }

  HabitStreak streak(Day today) {
    final archived = item.archivedDay;
    final last = archived != null && archived < today ? archived : today;
    var current = 0;
    var longest = 0;
    final evaluated = <bool>[];
    for (var week = item.startDay.monday; week <= last; week = week.plus(7)) {
      switch (weekOf(week, today: today).status) {
        case HabitWeekStatus.met:
          current++;
          if (current > longest) longest = current;
          evaluated.add(true);
        case HabitWeekStatus.missed:
          current = 0;
          evaluated.add(false);
        case HabitWeekStatus.ongoing:
        case HabitWeekStatus.notEvaluated:
          break;
      }
    }
    final recent = evaluated.length > _recentWeekLimit
        ? evaluated.sublist(evaluated.length - _recentWeekLimit)
        : evaluated;
    return HabitStreak(
      current: current,
      longest: longest,
      recentMet: recent.where((met) => met).length,
      recentWeeks: recent.length,
    );
  }
}

/// Haftalık sayı değişikliğinin geçerli olacağı pazartesi (D18).
Day targetChangeWeek({required Day startDay, required Day today}) =>
    today.monday == startDay.monday ? today.monday : today.monday.plus(7);
