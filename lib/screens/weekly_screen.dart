import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/task_model.dart';
import '../utils/color_helper.dart';

class WeeklyScreen extends StatefulWidget {
  const WeeklyScreen({super.key});

  @override
  State<WeeklyScreen> createState() => _WeeklyScreenState();
}

class _WeeklyScreenState extends State<WeeklyScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  DateTime _currentWeekStart = DateTime.now();
  DateTime _selectedDate = DateTime.now();

  final List<DateTime> _weekDays = [];
  final Map<DateTime, List<TaskModel>> _tasksByDate = {};
  List<TaskModel> _selectedDateTasks = [];

  final List<String> _weekdayNames = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  @override
  void initState() {
    super.initState();
    _currentWeekStart = _getWeekStart(DateTime.now());
    _selectedDate = DateTime.now();
    _loadWeekData();
  }

  // Haftanın başlangıcını bul (Pazartesi)
  DateTime _getWeekStart(DateTime date) {
    final difference = date.weekday - 1; // 1=Pazartesi, 7=Pazar için düzeltme
    return date.subtract(Duration(days: difference));
  }

  // Haftanın tüm günlerini oluştur
  void _generateWeekDays() {
    _weekDays.clear();
    for (int i = 0; i < 7; i++) {
      _weekDays.add(_currentWeekStart.add(Duration(days: i)));
    }
  }

  // Haftalık verileri yükle
  Future<void> _loadWeekData() async {
    _generateWeekDays();
    _tasksByDate.clear();

    for (var date in _weekDays) {
      final tasks = await _dbHelper.getTasksByDate(date);
      _tasksByDate[date] = tasks;
    }

    // Seçili günün görevlerini güncelle
    await _loadSelectedDateTasks();

    setState(() {});
  }

  // Seçili günün görevlerini yükle
  Future<void> _loadSelectedDateTasks() async {
    _selectedDateTasks = await _dbHelper.getTasksByDate(_selectedDate);
    setState(() {});
  }

  // Önceki haftaya git
  Future<void> _previousWeek() async {
    setState(() {
      _currentWeekStart = _currentWeekStart.subtract(const Duration(days: 7));
      _generateWeekDays();
    });
    await _loadWeekData();
  }

  // Sonraki haftaya git
  Future<void> _nextWeek() async {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(const Duration(days: 7));
      _generateWeekDays();
    });
    await _loadWeekData();
  }

  // Gün seç
  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
    _loadSelectedDateTasks();
  }

  // Ay adını al
  String _getMonthName(int month) {
    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return months[month - 1];
  }

  // Bugün mü kontrolü
  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  // Geçmiş gün mü kontrolü
  bool _isPastDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);
    return targetDate.isBefore(today);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Haftalık Görünüm'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Ay/Yıl Başlığı ve Yön Butonları
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _previousWeek,
                ),
                Text(
                  '${_getMonthName(_currentWeekStart.month)} ${_currentWeekStart.year}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _nextWeek,
                ),
              ],
            ),
          ),

          // Haftanın Günleri
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (index) {
                final date = _weekDays[index];
                final tasks = _tasksByDate[date] ?? [];
                final completedCount = tasks.where((t) => t.isCompleted).length;
                final isSelected = _selectedDate.year == date.year &&
                    _selectedDate.month == date.month &&
                    _selectedDate.day == date.day;
                final isPast = _isPastDate(date);

                return GestureDetector(
                  onTap: () => _selectDate(date),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.deepPurple : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _weekdayNames[index],
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.2)
                                : (isPast ? Colors.grey[300] : Colors.deepPurple.withValues(alpha: 0.1)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            tasks.isEmpty
                                ? '0/0'
                                : '$completedCount/${tasks.length}',
                            style: TextStyle(
                              fontSize: 10,
                              color: isSelected ? Colors.white : Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 16),

          // Seçili Gün Başlığı
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.deepPurple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  _isToday(_selectedDate) ? Icons.today : Icons.calendar_today,
                  color: Colors.deepPurple,
                ),
                const SizedBox(width: 8),
                Text(
                  '${_weekdayNames[_selectedDate.weekday - 1]} ${_selectedDate.day} ${_getMonthName(_selectedDate.month)} ${_selectedDate.year}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (_isPastDate(_selectedDate))
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Geçmiş',
                      style: TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Görev Listesi
          Expanded(
            child: _selectedDateTasks.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.task_alt, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Bu güne ait görev yok',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            )
                : ListView.builder(
              itemCount: _selectedDateTasks.length,
              itemBuilder: (context, index) {
                final task = _selectedDateTasks[index];
                final isPast = _isPastDate(_selectedDate);

                // Yapılmayan görevler için arka plan rengi
                Color? cardColor;
                if (!task.isCompleted && !isPast) {
                  cardColor = const Color(0xFFFD5C5C); // Canlı kırmızı (#D21404)
                }

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  color: cardColor ?? Colors.white,
                  child: ListTile(
                    leading: Checkbox(
                      value: task.isCompleted,
                      onChanged: isPast ? null : (value) {
                        // Geçmiş günlerde düzenleme yapılamaz
                        if (!isPast) {
                          _toggleTaskCompletion(task);
                        }
                      },
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                        color: task.isCompleted ? Colors.grey : Colors.black87,
                      ),
                    ),
                    subtitle: task.description.isNotEmpty
                        ? Text(
                      task.description,
                      style: const TextStyle(fontSize: 12),
                    )
                        : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (task.timeRange != null)
                          Text(
                            task.timeRange!,
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        const SizedBox(width: 8),
                        Row(
                          children: List.generate(5, (starIndex) {
                            return Icon(
                              starIndex < task.priority ? Icons.star : Icons.star_border,
                              color: ColorHelper.getStarColor(task.priority, starIndex + 1),
                              size: 14,
                            );
                          }),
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
    );
  }

  // Görev tamamlama durumunu değiştir
  Future<void> _toggleTaskCompletion(TaskModel task) async {
    task.isCompleted = !task.isCompleted;
    await _dbHelper.updateTask(task);
    await _loadWeekData();
  }
}