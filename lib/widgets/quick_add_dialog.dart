import 'package:flutter/material.dart';
import '../screens/detail_add_screen.dart';
import '../models/task_model.dart';

Future<void> showQuickAddDialog({
  required BuildContext context,
  required Function(String title) onSave,
  required Function(TaskModel) onDetailSave,  // ← Map yerine TaskModel
}) async {
  final controller = TextEditingController();

  await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Hızlı Ekle'),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(
          hintText: 'Görev başlığı...',
          labelText: 'Başlık *',
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        TextButton(
          onPressed: () {
            if (controller.text.isNotEmpty) {
              onSave(controller.text);
              Navigator.pop(context);
            }
          },
          child: const Text('Hızlı Kaydet'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            // Detaylı ekleme - BOTTOM SHEET olarak aç
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => DetailAddScreen(
                onSave: (taskData) {
                  onDetailSave(taskData);
                },
              ),
            );
          },
          child: const Text('Detaylandır'),
        ),
      ],
    ),
  );
}