import 'package:flutter/material.dart';

class TaskModel {
  String id;
  String title;
  String description;
  String type;
  int priority;
  bool isCompleted;
  bool isMandatory;
  DateTime createdAt;
  DateTime? deadline;
  String? timeRange;
  int? weeklyTarget;
  Map<int, bool>? weeklyProgress;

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
    this.weeklyProgress,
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
      'deadline': deadline != null
          ? '${deadline!.year}-${deadline!.month.toString().padLeft(2, '0')}-${deadline!.day.toString().padLeft(2, '0')}'
          : null,
      'timeRange': timeRange,
      'weeklyTarget': weeklyTarget,
      'weeklyProgress': weeklyProgress != null
          ? weeklyProgress!.entries.map((e) => '${e.key}:${e.value}').join(',')
          : null,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    Map<int, bool>? weeklyProgress;
    if (map['weeklyProgress'] != null && map['weeklyProgress'].toString().isNotEmpty) {
      weeklyProgress = {};
      final parts = map['weeklyProgress'].toString().split(',');
      for (var part in parts) {
        final kv = part.split(':');
        if (kv.length == 2) {
          weeklyProgress![int.parse(kv[0])] = kv[1] == 'true';
        }
      }
    }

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
      weeklyProgress: weeklyProgress,
    );
  }

  double get weeklyCompletionRate {
    if (weeklyProgress == null || weeklyTarget == null || weeklyTarget == 0) return 0;
    int completedCount = weeklyProgress!.values.where((v) => v == true).length;
    return completedCount / weeklyTarget!;
  }

  int get weeklyCompletedCount {
    if (weeklyProgress == null) return 0;
    return weeklyProgress!.values.where((v) => v == true).length;
  }
}