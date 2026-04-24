class TaskModel {
  String id;
  String title;
  String description;
  String type; // 'Görev', 'Alışkanlık', 'Hedef'
  int priority; // 1-5
  bool isCompleted;
  bool isMandatory;
  DateTime createdAt;
  DateTime? deadline; // Bitiş tarihi
  String? timeRange; // Saat aralığı (örn: "14:00-15:00")
  int? weeklyTarget; // Haftada kaç kez (Alışkanlık için)
  List<int>? weeklyDays; // Hangi günler (1=Pazartesi...7=Pazar)

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.type,
    this.priority = 3,
    this.isCompleted = false,
    this.isMandatory = false,
    required this.createdAt,
    this.deadline,
    this.timeRange,
    this.weeklyTarget,
    this.weeklyDays,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type,
      'priority': priority,
      'isCompleted': isCompleted ? 1 : 0,
      'isMandatory': isMandatory ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
      'timeRange': timeRange,
      'weeklyTarget': weeklyTarget,
      'weeklyDays': weeklyDays?.join(','),
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      type: map['type'],
      priority: map['priority'],
      isCompleted: map['isCompleted'] == 1,
      isMandatory: map['isMandatory'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
      deadline: map['deadline'] != null ? DateTime.parse(map['deadline']) : null,
      timeRange: map['timeRange'],
      weeklyTarget: map['weeklyTarget'],
      weeklyDays: map['weeklyDays'] != null ? map['weeklyDays'].split(',').map(int.parse).toList() : null,
    );
  }
}