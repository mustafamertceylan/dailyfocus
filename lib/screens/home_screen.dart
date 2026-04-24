import 'package:flutter/material.dart';
import '../widgets/stat_card.dart';
import '../widgets/quick_add_dialog.dart';
import '../utils/date_helper.dart';
import '../utils/color_helper.dart';
import '../models/task_model.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TaskModel> tasks = [];

  int get totalTasks => tasks.length;
  int get completedTasks => tasks.where((t) => t.isCompleted == true).length;
  int get remainingTasks => totalTasks - completedTasks;

  void _addTask(String title) {
    setState(() {
      final newTask = TaskModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: '',
        type: 'Görev',
        priority: 3,
        isMandatory: false,
        createdAt: DateTime.now(),
      );
      tasks.add(newTask);
    });
  }

  void _addDetailTask(TaskModel task) {
    setState(() {
      tasks.add(task);
    });
  }

  void _toggleTaskCompletion(int index, bool? value) {
    setState(() {
      tasks[index].isCompleted = value ?? false;
    });
  }

  void _deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
  }

  void _clearCompletedTasks() {
    setState(() {
      tasks.removeWhere((task) => task.isCompleted == true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bugün'),
        centerTitle: false,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _clearCompletedTasks,
            tooltip: 'Tamamlananları temizle',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateHelper.formattedDate(),
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                StatCard(title: 'Toplam', value: totalTasks.toString(), color: Colors.blue),
                StatCard(title: 'Tamamlanan', value: completedTasks.toString(), color: Colors.green),
                StatCard(title: 'Kalan', value: remainingTasks.toString(), color: Colors.orange),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Görevler', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: tasks.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.task_alt, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text('Henüz görev yok', style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(height: 8),
                    Text('+ butonuna tıklayarak ekle', style: TextStyle(color: Colors.grey[500])),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return Dismissible(
                    key: Key(task.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 16),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (direction) {
                      _deleteTask(index);
                    },
                    child: Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: ColorHelper.getPriorityCardColor(task.priority, task.type),
                      child: CheckboxListTile(
                        title: Text(
                          task.title,
                          style: TextStyle(
                            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                            fontWeight: task.isMandatory ? FontWeight.bold : FontWeight.normal,
                            color: task.priority == 5 ? Colors.white : null,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (task.description.isNotEmpty)
                              Text(task.description, maxLines: 1, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                            if (task.deadline != null)
                              Text('📅 ${DateHelper.shortDate(task.deadline!)}', style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                            if (task.timeRange != null)
                              Text('⏰ ${task.timeRange}', style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                            if (task.type == 'Alışkanlık' && task.weeklyTarget != null)
                              Text('🎯 Haftada ${task.weeklyTarget} kez', style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                          ],
                        ),
                        value: task.isCompleted,
                        onChanged: (value) => _toggleTaskCompletion(index, value),
                        secondary: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (task.isMandatory)
                              const Icon(Icons.warning, color: Colors.orange, size: 18),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 16,
                            ),
                            Text(
                              ' ${task.priority}',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.amber[700]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showQuickAddDialog(
          context: context,
          onSave: _addTask,
          onDetailSave: _addDetailTask,
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}