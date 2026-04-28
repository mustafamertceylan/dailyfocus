import 'package:flutter/material.dart';
import '../models/task_model.dart';

class DetailAddScreen extends StatefulWidget {
  final Function(TaskModel) onSave;

  const DetailAddScreen({Key? key, required this.onSave}) : super(key: key);

  @override
  _DetailAddScreenState createState() => _DetailAddScreenState();
}

class _DetailAddScreenState extends State<DetailAddScreen> {
  // ============ DEĞİŞKENLER ============
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedType = 'Görev';
  int _priority = 3;
  bool _isMandatory = false;
  DateTime? _deadline;
  String? _timeRange;
  int? _weeklyTarget;
  Map<int, bool> _weeklyProgress = {};

  // Saat seçimi için değişkenler
  TimeOfDay? _selectedStartTime;
  TimeOfDay? _selectedEndTime;

  final List<String> _types = ['Görev', 'Alışkanlık', 'Hedef'];

  // ============ YAŞAM DÖNGÜSÜ ============
  @override
  void initState() {
    super.initState();

    // Varsayılan deadline = bugün (eğer alışkanlık değilse)
    if (_selectedType != 'Alışkanlık' && _deadline == null) {
      _deadline = DateTime.now();
    }

    // Daha önce kaydedilmiş saat varsa yükle
    if (_timeRange != null && _timeRange!.contains('-')) {
      final parts = _timeRange!.split('-');
      if (parts.length == 2) {
        _selectedStartTime = _parseTime(parts[0]);
        _selectedEndTime = _parseTime(parts[1]);
      }
    }
  }
  // ============ YARDIMCI FONKSİYONLAR ============
  String _formatTimeOfDay(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  TimeOfDay _getSuggestedEndTime(TimeOfDay startTime) {
    int endHour = startTime.hour + 1;
    int endMinute = startTime.minute;

    if (endHour >= 24) {
      endHour = 23;
      endMinute = 59;
    }

    return TimeOfDay(hour: endHour, minute: endMinute);
  }

  bool _isTimeAfterByAtLeastOneHour(TimeOfDay endTime, TimeOfDay startTime) {
    final startMinutes = startTime.hour * 60 + startTime.minute;
    final endMinutes = endTime.hour * 60 + endTime.minute;
    return endMinutes - startMinutes >= 60;
  }

  TimeOfDay? _parseTime(String timeStr) {
    try {
      final parts = timeStr.split(':');
      if (parts.length == 2) {
        return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  void _updateTimeRange(String start, String end) {
    if (start.isNotEmpty && end.isNotEmpty) {
      _timeRange = '$start-$end';
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return months[month - 1];
  }

  Future<void> _showErrorDialogWithFix({
    required String message,
    required VoidCallback onFix,
    String fixButtonText = 'Düzelt',
  }) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hata'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onFix();
            },
            child: Text(fixButtonText),
          ),
        ],
      ),
    );
  }

  void _saveTask() {
    if (_titleController.text.isEmpty) return;

    TaskModel task;

    if (_selectedType == 'Alışkanlık') {
      task = TaskModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        description: _descriptionController.text,
        type: _selectedType,
        priority: _priority,
        isMandatory: _isMandatory,
        createdAt: DateTime.now(),
        weeklyTarget: _weeklyTarget,
        weeklyProgress: _weeklyProgress,
      );
    } else {
      task = TaskModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        description: _descriptionController.text,
        type: _selectedType,
        priority: _priority,
        isMandatory: _isMandatory,
        createdAt: DateTime.now(),
        deadline: _deadline,
        timeRange: _timeRange,
      );
    }

    widget.onSave(task);
    Navigator.pop(context);
  }

  // ============ UI BİLEŞENLERİ ============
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
              onTap: () {
                setState(() {
                  _selectedType = type;
                  if (_selectedType == 'Alışkanlık') {
                    _deadline = null;
                    _timeRange = null;
                  }
                });
              },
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
    // Varsayılan olarak deadline = bugün (eğer daha önce seçilmediyse)
    if (_deadline == null) {
      _deadline = DateTime.now();
    }

    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _deadline ?? DateTime.now(),  // Seçili tarih veya bugün
          firstDate: DateTime.now(),                // Geçmiş seçilemez
          lastDate: DateTime.now().add(const Duration(days: 365)), // 1 yıl sonrası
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
              '${_deadline!.day} ${_getMonthName(_deadline!.month)} ${_deadline!.year}',
              style: const TextStyle(color: Colors.black),
            ),
            const Icon(Icons.calendar_today, color: Colors.deepPurple),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyTargetSelector() {
    return DropdownButtonFormField<int>(
      value: _weeklyTarget,
      hint: const Text('Haftada kaç kez?'),
      decoration: _buildInputDecoration(''),
      items: List.generate(7, (index) => index + 1).map((value) {
        return DropdownMenuItem(value: value, child: Text('$value kez'));
      }).toList(),
      onChanged: (value) {
        setState(() {
          _weeklyTarget = value;
          if (_weeklyTarget != null) {
            int selectedCount = _weeklyProgress.values.where((v) => v == true).length;
            if (selectedCount > _weeklyTarget!) {
              _weeklyProgress.clear();
            }
          }
        });
      },
    );
  }

  Widget _buildDayProgressSelector() {
    final weekdays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

    int selectedCount = _weeklyProgress.values.where((v) => v == true).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: selectedCount == _weeklyTarget ? Colors.green[50] : Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '📊 Seçilen gün: $selectedCount / ${_weeklyTarget ?? 0}',
            style: TextStyle(
              fontSize: 12,
              color: selectedCount == _weeklyTarget ? Colors.green[700] : Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List.generate(7, (index) {
            final dayValue = index + 1;
            final isSelected = _weeklyProgress[dayValue] == true;

            bool isDisabled = !isSelected &&
                _weeklyTarget != null &&
                selectedCount >= _weeklyTarget!;

            return FilterChip(
              label: Text(weekdays[index]),
              selected: isSelected,
              onSelected: isDisabled ? null : (selected) {
                setState(() {
                  if (selected) {
                    _weeklyProgress[dayValue] = true;
                  } else {
                    _weeklyProgress.remove(dayValue);
                  }
                });
              },
              backgroundColor: isDisabled ? Colors.grey[300] : Colors.grey[200],
              selectedColor: Colors.deepPurple,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected
                    ? Colors.white
                    : (isDisabled ? Colors.grey[500] : Colors.black87),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: StadiumBorder(
                side: BorderSide(
                  color: isSelected
                      ? Colors.deepPurple
                      : (isDisabled ? Colors.grey[300]! : Colors.grey[400]!),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildTimeRangeSelector() {
    Widget buildStartButton() {
      return GestureDetector(
        onTap: () async {
          final now = TimeOfDay.now();

          final selectedTime = await showTimePicker(
            context: context,
            initialTime: _selectedStartTime ?? now,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                child: child!,
              );
            },
          );

          if (selectedTime != null) {
            final now = TimeOfDay.now();
            final nowInMinutes = now.hour * 60 + now.minute;
            final selectedInMinutes = selectedTime.hour * 60 + selectedTime.minute;

            if (selectedInMinutes < nowInMinutes) {
              _showErrorDialogWithFix(
                message: 'Başlangıç saati şu anki saatten önce olamaz!',
                onFix: () {
                  setState(() {
                    _selectedStartTime = now;
                    _selectedEndTime = null;
                    _timeRange = '${_formatTimeOfDay(now)}-';
                  });
                },
              );
              return;
            }

            setState(() {
              _selectedStartTime = selectedTime;
              if (_selectedEndTime != null) {
                _timeRange = '${_formatTimeOfDay(selectedTime)}-${_formatTimeOfDay(_selectedEndTime!)}';
              } else {
                _timeRange = '${_formatTimeOfDay(selectedTime)}-';
              }
            });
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
                _selectedStartTime != null
                    ? _formatTimeOfDay(_selectedStartTime!)
                    : 'Başlangıç',
                style: TextStyle(
                  color: _selectedStartTime != null ? Colors.black : Colors.grey[600],
                ),
              ),
              const Icon(Icons.access_time, color: Colors.deepPurple),
            ],
          ),
        ),
      );
    }

    Widget buildEndButton() {
      return GestureDetector(
        onTap: () async {
          if (_selectedStartTime == null) {
            _showErrorDialogWithFix(
              message: 'Önce başlangıç saatini seçin!',
              onFix: () async {
                final now = TimeOfDay.now();
                setState(() {
                  _selectedStartTime = now;
                  _timeRange = '${_formatTimeOfDay(now)}-';
                });
              },
            );
            return;
          }

          final selectedTime = await showTimePicker(
            context: context,
            initialTime: _selectedEndTime ?? _getSuggestedEndTime(_selectedStartTime!),
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                child: child!,
              );
            },
          );

          if (selectedTime != null) {
            final isValid = _isTimeAfterByAtLeastOneHour(selectedTime, _selectedStartTime!);

            if (!isValid) {
              final suggestedTime = _getSuggestedEndTime(_selectedStartTime!);
              _showErrorDialogWithFix(
                message: 'Bitiş saati, başlangıç saatinden en az 1 saat sonra olmalı!',
                onFix: () {
                  setState(() {
                    _selectedEndTime = suggestedTime;
                    _timeRange = '${_formatTimeOfDay(_selectedStartTime!)}-${_formatTimeOfDay(suggestedTime)}';
                  });
                },
                fixButtonText: 'Öner: ${_formatTimeOfDay(suggestedTime)}',
              );
              return;
            }

            setState(() {
              _selectedEndTime = selectedTime;
              _timeRange = '${_formatTimeOfDay(_selectedStartTime!)}-${_formatTimeOfDay(selectedTime)}';
            });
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
                _selectedEndTime != null
                    ? _formatTimeOfDay(_selectedEndTime!)
                    : 'Bitiş',
                style: TextStyle(
                  color: _selectedEndTime != null ? Colors.black : Colors.grey[600],
                ),
              ),
              const Icon(Icons.access_time, color: Colors.deepPurple),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(child: buildStartButton()),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Icon(Icons.arrow_forward),
        ),
        Expanded(child: buildEndButton()),
      ],
    );
  }

  // ============ BUILD METODU ============
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  const Text('Yeni Görev Ekle', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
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

                  // Önem seviyesi
                  const Text('Önem Seviyesi', style: TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  _buildPriorityStars(),
                  const SizedBox(height: 16),

                  // Bitiş tarihi (SADECE Görev ve Hedef için)
                  if (_selectedType != 'Alışkanlık') ...[
                    const Text('Bitiş Tarihi', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    _buildDeadlineSelector(),
                    const SizedBox(height: 16),
                  ],

                  // Saat aralığı (SADECE Görev ve Hedef için)
                  if (_selectedType != 'Alışkanlık') ...[
                    const Text('Saat Aralığı (Opsiyonel)', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    _buildTimeRangeSelector(),
                    const SizedBox(height: 16),
                  ],

                  // Alışkanlık için haftalık hedef
                  if (_selectedType == 'Alışkanlık') ...[
                    const Text('Haftada Kaç Kez?', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    _buildWeeklyTargetSelector(),
                    const SizedBox(height: 16),

                    const Text('Hangi Günler Yapıldı?', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    _buildDayProgressSelector(),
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

                  // Zorunlu görev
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
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}