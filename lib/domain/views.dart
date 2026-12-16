import 'day.dart';
import 'habit.dart';
import 'models.dart';
import 'plan.dart';

/// Bir günün ekranda gösterilecek bütün verisi.
class DayView {
  const DayView({
    required this.day,
    required this.today,
    required this.summary,
    required this.overdue,
    required this.tasks,
    required this.goals,
    required this.habits,
  });

  factory DayView.of({
    required Day day,
    required Day today,
    required Iterable<PlanRecord> plans,
    required Iterable<HabitRecord> habits,
  }) {
    final counted = [
      for (final record in plans)
        if (record.countsOn(day)) record,
    ]..sort(comparePlans);
    final dayGoals = counted.where((r) => r.item.type == ItemType.goal);
    final isToday = day == today;
    return DayView(
      day: day,
      today: today,
      summary: DaySummary.of(day, plans),
      overdue: isToday ? overdueTasks(plans, today) : const [],
      tasks: [
        for (final record in counted)
          if (record.item.type == ItemType.task) record,
      ],
      goals: isToday
          ? [...openGoals(plans), ...dayGoals.where((r) => !r.isOpen)]
          : dayGoals.toList(),
      habits: [
        for (final habit in habits)
          if (habit.isActiveOn(day)) habit,
      ],
    );
  }

  final Day day;
  final Day today;
  final DaySummary summary;

  /// Yalnız bugünün görünümünde dolu.
  final List<PlanRecord> overdue;

  final List<PlanRecord> tasks;

  /// Bugün: bütün açık hedefler ve bugün bitenler. Diğer günler: o günün
  /// oranına giren hedefler.
  final List<PlanRecord> goals;

  final List<HabitRecord> habits;

  /// O günün oranında olup yapılmamış görev ve hedefler (D14).
  List<PlanRecord> get remaining => [
    for (final record in [...tasks, ...goals])
      if (record.countsOn(day) && !record.isDoneOn(day)) record,
  ];

  List<HabitRecord> get unmarkedHabits => [
    for (final habit in habits)
      if (!habit.isDoneOn(day)) habit,
  ];
}

class WeekView {
  const WeekView({
    required this.week,
    required this.days,
    required this.progressToDate,
    required this.slips,
    required this.habits,
  });

  factory WeekView.of({
    required Day week,
    required Day today,
    required Iterable<PlanRecord> plans,
    required Iterable<HabitRecord> habits,
  }) {
    final days = [
      for (var i = 0; i < 7; i++) DaySummary.of(week.plus(i), plans),
    ];
    final past = days.map((s) => s.day).where((day) => day <= today).toList();
    var done = 0, total = 0, slips = 0;
    for (final record in plans) {
      final counted = past.where(record.countsOn);
      if (counted.isEmpty) continue;
      total++;
      if (past.any(record.isDoneOn)) done++;
      slips += counted
          .where((day) => record.moves[day]?.kind == MoveKind.missed)
          .length;
    }
    return WeekView(
      week: week,
      days: days,
      progressToDate: Progress(done, total),
      slips: slips,
      habits: [
        if (week <= today)
          for (final habit in habits)
            if (habit.isActiveInWeek(week))
              (habit: habit, result: habit.weekOf(week, today: today)),
      ],
    );
  }

  final Day week;
  final List<DaySummary> days;

  /// Haftanın bugüne kadarki işleri. Birkaç güne sarkan iş bir kez sayılır.
  final Progress progressToDate;

  /// İşlerin yapılmadan ertesi güne kalma sayısı.
  final int slips;

  final List<({HabitRecord habit, HabitWeek result})> habits;
}
