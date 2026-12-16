import 'day.dart';

/// [name] değerleri veritabanına yazılır; değiştirmek migration gerektirir.
enum ItemType {
  task,
  habit,
  goal;

  bool get isHabit => this == habit;
}

enum Priority {
  low(1),
  medium(2),
  high(3);

  const Priority(this.value);

  final int value;

  static Priority fromValue(int value) =>
      values.firstWhere((priority) => priority.value == value);
}

const int maxTitleLength = 200;

/// Yeni alışkanlığın varsayılan haftalık sayısı (D16).
const int defaultWeeklyTarget = 5;

class Item {
  const Item({
    required this.id,
    required this.type,
    required this.title,
    required this.startDay,
    required this.createdAt,
    this.description = '',
    this.priority = Priority.medium,
    this.isMandatory = false,
    this.dueDay,
    this.archivedDay,
    this.deletedDay,
  });

  final String id;
  final ItemType type;
  final String title;
  final String description;
  final Priority priority;
  final bool isMandatory;

  /// Görevde planlanan gün, hedefte bitiş günü; alışkanlıkta yoktur.
  final Day? dueDay;

  final Day startDay;

  /// Alışkanlığın bırakıldığı gün.
  final Day? archivedDay;

  /// Silindiği gün; bu günden önceki oranlarda sayılmaya devam eder (D10).
  final Day? deletedDay;

  final DateTime createdAt;
}

/// Ekleme formunun verisi.
class ItemDraft {
  const ItemDraft({
    required this.title,
    this.type = ItemType.task,
    this.description = '',
    this.priority = Priority.medium,
    this.isMandatory = false,
    this.dueDay,
    this.weeklyTarget = defaultWeeklyTarget,
  });

  final String title;
  final ItemType type;
  final String description;
  final Priority priority;

  /// Alışkanlıkta yok sayılır (D22).
  final bool isMandatory;

  /// Görevde boşsa bugün; hedefte zorunlu; alışkanlıkta yok sayılır.
  final Day? dueDay;

  /// Yalnız alışkanlıkta kullanılır.
  final int weeklyTarget;
}

/// Reddedilen işlemin nedeni. Kullanıcı metni arayüzün işidir.
enum Violation {
  blankTitle,
  titleTooLong,
  dueDayRequired,
  pastDate,
  futureCompletion,
  beforeStart,
  afterArchive,
  completedDateLocked,
  typeHasHistory,
  wrongType,
  invalidWeeklyTarget,
  futureNote,
  staleScreen,
  notFound,
}

class RuleException implements Exception {
  const RuleException(this.violation);

  final Violation violation;

  @override
  String toString() => 'RuleException(${violation.name})';
}
