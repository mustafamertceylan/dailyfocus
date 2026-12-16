import 'day.dart';
import 'models.dart';

/// [name] değerleri veritabanına yazılır.
enum MoveKind {
  /// Günü geçtikten sonra taşındı: o günün oranında "yapılmadı" kalır (D2).
  missed,

  /// Kendi gününde ileri alındı: orandan çıkar, sayısı özette yazar (D3).
  postponed,
}

class Move {
  const Move(this.kind, this.to);

  final MoveKind kind;

  /// O günden ayrılırken taşındığı gün.
  final Day to;
}

/// Bir görev ya da hedefin, oran hesabına yeten geçmişi.
class PlanRecord {
  const PlanRecord(this.item, {this.completedDay, this.moves = const {}});

  final Item item;
  final Day? completedDay;

  /// Kaynak güne göre taşımalar.
  final Map<Day, Move> moves;

  bool get isOpen => completedDay == null;

  bool isDoneOn(Day day) => completedDay == day && !_deletedBy(day);

  /// Kayıt [day] gününün oranında yer alır mı?
  bool countsOn(Day day) {
    if (_deletedBy(day)) return false;
    if (completedDay == day) return true;
    if (!_stillOpenAfter(day)) return false;
    return item.dueDay == day || moves[day]?.kind == MoveKind.missed;
  }

  /// [day] gününde ileri alınıp o gün de yapılmadıysa taşındığı gün.
  Day? postponedTo(Day day) {
    final move = moves[day];
    if (move?.kind != MoveKind.postponed) return null;
    return _deletedBy(day) || !_stillOpenAfter(day) ? null : move!.to;
  }

  bool _deletedBy(Day day) =>
      item.deletedDay != null && item.deletedDay! <= day;

  bool _stillOpenAfter(Day day) => completedDay == null || completedDay! > day;
}

class Progress {
  const Progress(this.done, this.total);

  final int done;
  final int total;

  /// Aşağı yuvarlanır; plan yoksa null (D13).
  int? get percent => total == 0 ? null : done * 100 ~/ total;

  Progress operator +(Progress other) =>
      Progress(done + other.done, total + other.total);

  @override
  bool operator ==(Object other) =>
      other is Progress && other.done == done && other.total == total;

  @override
  int get hashCode => Object.hash(done, total);

  @override
  String toString() => '$done/$total';
}

class DaySummary {
  const DaySummary({
    required this.day,
    required this.progress,
    required this.byPriority,
    required this.postponedTo,
  });

  factory DaySummary.of(Day day, Iterable<PlanRecord> records) {
    var all = const Progress(0, 0);
    final byPriority = <Priority, Progress>{};
    final postponedTo = <Day>[];
    for (final record in records) {
      final target = record.postponedTo(day);
      if (target != null) postponedTo.add(target);
      if (!record.countsOn(day)) continue;
      final one = Progress(record.isDoneOn(day) ? 1 : 0, 1);
      all += one;
      byPriority.update(
        record.item.priority,
        (sum) => sum + one,
        ifAbsent: () => one,
      );
    }
    return DaySummary(
      day: day,
      progress: all,
      byPriority: {
        for (final priority in Priority.values.reversed)
          priority: ?byPriority[priority],
      },
      postponedTo: postponedTo,
    );
  }

  final Day day;
  final Progress progress;

  /// Yüksekten düşüğe; kaydı olmayan öncelik yer almaz (D13).
  final Map<Priority, Progress> byPriority;

  /// O gün ileri alınan her işin hedef günü (D3).
  final List<Day> postponedTo;

  int get postponedCount => postponedTo.length;

  /// "N iş yarına taşındı" denebilir mi, yoksa başka günler de var mı?
  bool get allPostponedToNextDay => postponedTo.every((to) => to == day.next);
}

/// Sabit liste sırası (D21): açık olan, öncelik, zorunlu, eklenme sırası.
int comparePlans(PlanRecord a, PlanRecord b) {
  if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
  return _byImportance(a, b);
}

int _byImportance(PlanRecord a, PlanRecord b) {
  final priority = b.item.priority.value - a.item.priority.value;
  if (priority != 0) return priority;
  if (a.item.isMandatory != b.item.isMandatory) {
    return a.item.isMandatory ? -1 : 1;
  }
  final created = a.item.createdAt.compareTo(b.item.createdAt);
  return created != 0 ? created : a.item.id.compareTo(b.item.id);
}

/// Ajanda'nın [day] sayfası: satır numarasına göre işler. Satırı seçilmiş iş
/// yerinde durur; diğerleri öncelik sırasıyla ilk boş satırlara yerleşir.
/// Bitmek satırı değiştirmez.
Map<int, PlanRecord> placeOnLines(Iterable<PlanRecord> tasks, Day day) {
  final page = <int, PlanRecord>{};
  final rest = <PlanRecord>[];
  final byAge = [...tasks]
    ..sort((a, b) {
      final created = a.item.createdAt.compareTo(b.item.createdAt);
      return created != 0 ? created : a.item.id.compareTo(b.item.id);
    });
  for (final record in byAge) {
    final line = record.item.dueDay == day ? record.item.line : null;
    // Aynı satırı isteyen ikinci iş de boş bir yere geçer.
    if (line == null || page.containsKey(line)) {
      rest.add(record);
    } else {
      page[line] = record;
    }
  }
  var line = 0;
  for (final record in rest..sort(_byImportance)) {
    while (page.containsKey(line)) {
      line++;
    }
    page[line] = record;
  }
  return page;
}

/// Günü geçmiş açık görevler, en yenisi üstte (D1). Süresi geçen hedef burada
/// değil, hedefler bölümünde durur (D20).
List<PlanRecord> overdueTasks(Iterable<PlanRecord> records, Day today) {
  final result = [
    for (final record in records)
      if (record.item.type == ItemType.task &&
          record.isOpen &&
          record.item.deletedDay == null &&
          record.item.dueDay! < today)
        record,
  ];
  return result..sort((a, b) {
    final byDay = b.item.dueDay!.compareTo(a.item.dueDay!);
    return byDay != 0 ? byDay : comparePlans(a, b);
  });
}

/// Açık hedefler, bitişi yakın olan üstte.
List<PlanRecord> openGoals(Iterable<PlanRecord> records) {
  final result = [
    for (final record in records)
      if (record.item.type == ItemType.goal &&
          record.isOpen &&
          record.item.deletedDay == null)
        record,
  ];
  return result..sort((a, b) {
    final byDay = a.item.dueDay!.compareTo(b.item.dueDay!);
    return byDay != 0 ? byDay : comparePlans(a, b);
  });
}

const int _goalExpandDays = 7;

/// Hedef özet satırında kalmayıp kendi satırıyla mı gösterilir (D20)?
bool isGoalExpanded(Item goal, Day today) =>
    goal.dueDay!.daysSince(today) <= _goalExpandDays;

const int _mandatoryAlertHour = 20;

/// Zorunlu kayıt akşam vurgusu alır mı (D22)?
bool needsMandatoryAlert(PlanRecord record, DateTime now) =>
    record.item.isMandatory &&
    record.isOpen &&
    record.item.deletedDay == null &&
    record.item.dueDay == Day.of(now) &&
    now.hour >= _mandatoryAlertHour;
