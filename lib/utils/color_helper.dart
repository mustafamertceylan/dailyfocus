import 'package:flutter/material.dart';

class ColorHelper {
  // Türlere göre ANA RENKLER (sadece ikon ve çizgiler için)
  static const Color taskColor = Color(0xFF2196F3);  // Mavi
  static const Color habitColor = Color(0xFF4CAF50); // Yeşil
  static const Color goalColor = Color(0xFFFF9800);  // Turuncu

  // Kart arka planı (her zaman beyaz)
  static const Color cardBackgroundColor = Colors.white;

  // Tamamlanmış görev yazı rengi
  static Color getCompletedTextColor() {
    return Colors.grey[400]!;
  }

  // Normal yazı rengi
  static const Color primaryTextColor = Colors.black87;

  // Alt yazı rengi (tarih, saat vb.)
  static const Color subtitleColor = Colors.grey;

  // Tür ikonu
  static IconData getTypeIcon(String type) {
    switch (type) {
      case 'Görev':
        return Icons.check_circle_outline;
      case 'Alışkanlık':
        return Icons.autorenew;
      case 'Hedef':
        return Icons.flag_outlined;
      default:
        return Icons.task_outlined;
    }
  }

  // Tür rengi (çizgi ve ikon için)
  static Color getTypeColor(String type) {
    switch (type) {
      case 'Görev':
        return taskColor;
      case 'Alışkanlık':
        return habitColor;
      case 'Hedef':
        return goalColor;
      default:
        return Colors.grey;
    }
  }

  // Önem seviyesine göre yıldız rengi
  static Color getStarColor(int priority, int starIndex) {
    if (starIndex <= priority) {
      return Colors.amber; // Seçili yıldızlar altın sarısı
    }
    return Colors.grey[300]!; // Seçili olmayanlar açık gri
  }

  // Önem seviyesi metni
  static String getPriorityText(int priority) {
    switch (priority) {
      case 1: return 'Çok Düşük';
      case 2: return 'Düşük';
      case 3: return 'Orta';
      case 4: return 'Yüksek';
      case 5: return 'Çok Yüksek';
      default: return 'Orta';
    }
  }
}