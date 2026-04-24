import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../utils/color_helper.dart';

class DetailAddScreen extends StatefulWidget {
  final Function(TaskModel) onSave;

  const DetailAddScreen({Key? key, required this.onSave}) : super(key: key);

  @override
  _DetailAddScreenState createState() => _DetailAddScreenState();
}

class _DetailAddScreenState extends State<DetailAddScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedType = 'Görev';
  int _priority = 3;
  bool _isMandatory = false;
  DateTime? _deadline;
  String? _timeRange;
  int? _weeklyTarget;
  List<int> _selectedDays = [];

  final List<String> _types = ['Görev', 'Alışkanlık', 'Hedef'];
  final List<String> _weekDays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Üst çizgi
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Yeni Görev Ekle',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Başlık
            const Text('Başlık *', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            TextField(
              controller: _titleController,
              decoration: _buildInputDecoration('Görev başlığı...'),
            ),
            const SizedBox(height: 16),

            // Tür seçimi
            const Text('Tür', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            _buildTypeSelector(),
            const SizedBox(height: 16),

            // Önem seviyesi (5 yıldız)
            const Text('Önem Seviyesi', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            _buildPriorityStars(),
            const SizedBox(height: 16),

            // Bitiş tarihi (tüm türler için)
            const Text('Bitiş Tarihi', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            _buildDeadlineSelector(),
            const SizedBox(height: 16),

            // Alışkanlık için ekstra alanlar
            if (_selectedType == 'Alışkanlık') ...[
              const Text('Haftalık Hedef', style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              _buildWeeklyTargetSelector(),
              const SizedBox(height: 16),

              const Text('Hangi Günler?', style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              _buildDaySelector(),
              const SizedBox(height: 16),
            ],

            // Hedef veya Görev için saat aralığı
            if (_selectedType != 'Alışkanlık') ...[
              const Text('Saat Aralığı (Opsiyonel)', style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              _buildTimeRangeSelector(),
              const SizedBox(height: 16),
            ],

            // Açıklama
            const Text('Açıklama', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            TextField(
              controller: _descriptionController,
              maxLines: 2,
              decoration: _buildInputDecoration('Opsiyonel açıklama...'),
            ),
            const SizedBox(height: 16),

            // Zorunlu görev checkbox
            Row(
              children: [
                Checkbox(
                  value: _isMandatory,
                  onChanged: (value) {
                    setState(() {
                      _isMandatory = value ?? false;
                    });
                  },
                  activeColor: Colors.deepPurple,
                ),
                const Text('Zorunlu görev olarak işaretle'),
              ],
            ),
            const SizedBox(height: 16),

            // Butonlar
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      side: BorderSide(color: Colors.grey[400]!),
                    ),
                    child: const Text('İptal'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Kaydet', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
      ),
      filled: true,
      fillColor: Colors.grey[50],
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: _types.map((type) {
          final isSelected = _selectedType == type;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedType = type),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.deepPurple : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    type,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey[700],
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPriorityStars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        return GestureDetector(
          onTap: () => setState(() => _priority = starValue),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              starValue <= _priority ? Icons.star : Icons.star_border,
              color: starValue <= _priority ? Colors.amber : Colors.grey[400],
              size: 32,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildDeadlineSelector() {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _deadline ?? DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (date != null) {
          setState(() => _deadline = date);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _deadline != null
                  ? '${_deadline!.day} ${_getMonthName(_deadline!.month)} ${_deadline!.year}'
                  : 'Tarih seçin',
              style: TextStyle(color: _deadline != null ? Colors.black : Colors.grey[600]),
            ),
            const Icon(Icons.calendar_today, color: Colors.deepPurple),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyTargetSelector() {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<int>(
            value: _weeklyTarget,
            hint: const Text('Haftada kaç kez?'),
            decoration: _buildInputDecoration(''),
            items: List.generate(7, (index) => index + 1).map((value) {
              return DropdownMenuItem(value: value, child: Text('$value kez'));
            }).toList(),
            onChanged: (value) => setState(() => _weeklyTarget = value),
          ),
        ),
      ],
    );
  }

  Widget _buildDaySelector() {
    return Wrap(
      spacing: 8,
      children: List.generate(7, (index) {
        final dayValue = index + 1;
        final isSelected = _selectedDays.contains(dayValue);
        return FilterChip(
          label: Text(_weekDays[index]),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedDays.add(dayValue);
              } else {
                _selectedDays.remove(dayValue);
              }
            });
          },
          backgroundColor: Colors.grey[200],
          selectedColor: Colors.deepPurple.withOpacity(0.3),
          checkmarkColor: Colors.deepPurple,
        );
      }),
    );
  }

  Widget _buildTimeRangeSelector() {
    TextEditingController startController = TextEditingController();
    TextEditingController endController = TextEditingController();

    if (_timeRange != null && _timeRange!.contains('-')) {
      final parts = _timeRange!.split('-');
      startController.text = parts[0];
      endController.text = parts[1];
    }

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () async {
              final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
              if (time != null) {
                startController.text = time.format(context);
                _updateTimeRange(startController.text, endController.text);
              }
            },
            child: AbsorbPointer(
              child: TextField(
                controller: startController,
                decoration: _buildInputDecoration('Başlangıç'),
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Icon(Icons.arrow_forward),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () async {
              final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
              if (time != null) {
                endController.text = time.format(context);
                _updateTimeRange(startController.text, endController.text);
              }
            },
            child: AbsorbPointer(
              child: TextField(
                controller: endController,
                decoration: _buildInputDecoration('Bitiş'),
              ),
            ),
          ),
        ),
      ],
    );
  }
  String _getMonthName(int month) {
    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return months[month - 1];
  }

  void _updateTimeRange(String start, String end) {
    if (start.isNotEmpty && end.isNotEmpty) {
      _timeRange = '$start-$end';
    }
  }

  void _saveTask() {
    if (_titleController.text.isEmpty) return;

    final task = TaskModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text,
      description: _descriptionController.text,
      type: _selectedType,
      priority: _priority,
      isMandatory: _isMandatory,
      createdAt: DateTime.now(),
      deadline: _deadline,
      timeRange: _timeRange,
      weeklyTarget: _weeklyTarget,
      weeklyDays: _selectedDays.isNotEmpty ? _selectedDays : null,
    );

    widget.onSave(task);
    Navigator.pop(context);
  }
}