import 'package:flutter/material.dart';
import '../widgets/stat_card.dart';
import '../widgets/quick_add_dialog.dart';
import '../utils/date_helper.dart';
import '../utils/color_helper.dart';
import '../models/task_model.dart';
import '../database/database_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TaskModel> tasks = [];
  final DatabaseHelper _dbHelper = DatabaseHelper();

  int get totalTasks => tasks.length;
  int get completedTasks => tasks.where((t) => t.isCompleted == true).length;
  int get remainingTasks => totalTasks - completedTasks;

  @override
  void initState() {
    super.initState();
    _loadTodayTasks();
  }

  // Bugünün görevlerini veritabanından yükle
  Future<void> _loadTodayTasks() async {
    final todayTasks = await _dbHelper.getTodayTasks();
    setState(() {
      tasks = todayTasks;
    });
  }

  // Hızlı görev ekleme (sadece başlık)
  void _addTask(String title) async {
    final now = DateTime.now();
    final newTask = TaskModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: '',
      type: 'Görev',
      priority: 3,
      isMandatory: false,
      createdAt: now,
      deadline: now, // Bugünün tarihi
    );

    await _dbHelper.insertTask(newTask);
    await _loadTodayTasks(); // Listeyi yenile
  }

  // Detaylı görev ekleme
  void _addDetailTask(TaskModel task) async {
    await _dbHelper.insertTask(task);
    await _loadTodayTasks(); // Listeyi yenile
  }

  // Görev tamamlama durumunu değiştir
  void _toggleTaskCompletion(int index, bool? value) async {
    final task = tasks[index];
    task.isCompleted = value ?? false;

    await _dbHelper.updateTask(task);
    await _loadTodayTasks(); // Listeyi yenile
  }

  // Görev sil
  void _deleteTask(int index) async {
    final task = tasks[index];
    await _dbHelper.deleteTask(task.id);
    await _loadTodayTasks(); // Listeyi yenile
  }

  // Tamamlanan görevleri temizle
  void _clearCompletedTasks() async {
    final completedTasks = tasks.where((t) => t.isCompleted == true).toList();
    for (var task in completedTasks) {
      await _dbHelper.deleteTask(task.id);
    }
    await _loadTodayTasks(); // Listeyi yenile
  }

  String _formatDate(DateTime date) {
    final months = [
      'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz',
      'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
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
                StatCard(title: 'Toplam', value: totalTasks.toString(), color: ColorHelper.taskColor),
                StatCard(title: 'Tamamlanan', value: completedTasks.toString(), color: ColorHelper.habitColor),
                StatCard(title: 'Kalan', value: remainingTasks.toString(), color: ColorHelper.goalColor),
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
                      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey[200]!, width: 1),
                      ),
                      color: Colors.white,
                      child: Row(
                        children: [
                          // Sol taraftaki renkli çizgi (türü belirtir)
                          Container(
                            width: 5,
                            decoration: BoxDecoration(
                              color: ColorHelper.getTypeColor(task.type),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(12),
                                bottomLeft: Radius.circular(12),
                              ),
                            ),
                          ),
                          // Ana içerik
                          Expanded(
                            child: CheckboxListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              title: Text(
                                task.title,
                                style: TextStyle(
                                  decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                  fontWeight: task.isMandatory ? FontWeight.bold : FontWeight.w500,
                                  color: task.isCompleted ? Colors.grey : Colors.black87,
                                  fontSize: 15,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Açıklama (varsa)
                                  if (task.description.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4, bottom: 4),
                                      child: Text(
                                        task.description,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ),
                                  // Bilgi etiketleri (yan yana)
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      // Tür etiketi
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: ColorHelper.getTypeColor(task.type).withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              ColorHelper.getTypeIcon(task.type),
                                              size: 12,
                                              color: ColorHelper.getTypeColor(task.type),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              task.type,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: ColorHelper.getTypeColor(task.type),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Deadline (varsa)
                                      if (task.type != 'Alışkanlık' && task.deadline != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[100],
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.calendar_today, size: 11, color: Colors.grey),
                                              const SizedBox(width: 4),
                                              Text(
                                                _formatDate(task.deadline!),
                                                style: const TextStyle(fontSize: 11, color: Colors.black54),
                                              ),
                                            ],
                                          ),
                                        ),
                                      // Saat aralığı (varsa)
                                      if (task.type != 'Alışkanlık' && task.timeRange != null && task.timeRange!.isNotEmpty && task.timeRange != '-')
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[100],
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.access_time, size: 11, color: Colors.grey),
                                              const SizedBox(width: 4),
                                              Text(
                                                task.timeRange!,
                                                style: const TextStyle(fontSize: 11, color: Colors.black54),
                                              ),
                                            ],
                                          ),
                                        ),
                                      // Alışkanlık hedefi
                                      if (task.type == 'Alışkanlık' && task.weeklyTarget != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: ColorHelper.habitColor.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.repeat, size: 11, color: Colors.green),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Haftada ${task.weeklyTarget} kez',
                                                style: const TextStyle(fontSize: 11, color: Colors.green),
                                              ),
                                            ],
                                          ),
                                        ),
                                      // Zorunlu görev etiketi
                                      if (task.isMandatory)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.warning, size: 11, color: Colors.orange),
                                              SizedBox(width: 4),
                                              Text('Zorunlu', style: TextStyle(fontSize: 11, color: Colors.orange)),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                  // Alışkanlık ilerleme çubuğu
                                  if (task.type == 'Alışkanlık' && task.weeklyTarget != null) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: LinearProgressIndicator(
                                            value: task.weeklyCompletionRate,
                                            backgroundColor: Colors.grey[200],
                                            color: ColorHelper.habitColor,
                                            borderRadius: BorderRadius.circular(4),
                                            minHeight: 4,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${task.weeklyCompletedCount}/${task.weeklyTarget}',
                                          style: const TextStyle(fontSize: 10, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                              value: task.isCompleted,
                              onChanged: (value) => _toggleTaskCompletion(index, value),
                              controlAffinity: ListTileControlAffinity.leading,
                              secondary: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(5, (starIndex) {
                                  return Icon(
                                    starIndex < task.priority ? Icons.star : Icons.star_border,
                                    color: ColorHelper.getStarColor(task.priority, starIndex + 1),
                                    size: 16,
                                  );
                                }),
                              ),
                            ),
                          ),
                        ],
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