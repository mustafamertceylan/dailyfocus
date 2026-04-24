import 'package:flutter/material.dart';

class ColorHelper {
  // Türlere göre ana renkler
  static Color taskColor = Colors.blue;
  static Color habitColor = Colors.green;
  static Color goalColor = Colors.orange;

  // Önem seviyesine göre renk yoğunluğu (1-5)
  static Color getPriorityColor(int priority, String type) {
    final baseColor = _getBaseColor(type);
    final opacity = _getOpacity(priority);
    return baseColor.withOpacity(opacity);
  }

  static Color getPriorityCardColor(int priority, String type) {
    final baseColor = _getBaseColor(type);
    final opacity = _getCardOpacity(priority);
    return baseColor.withOpacity(opacity);
  }

  static Color _getBaseColor(String type) {
    switch (type) {
      case 'Görev':
        return Colors.blue;
      case 'Alışkanlık':
        return Colors.green;
      case 'Hedef':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  static double _getOpacity(int priority) {
    switch (priority) {
      case 1: return 0.2;
      case 2: return 0.35;
      case 3: return 0.5;
      case 4: return 0.7;
      case 5: return 0.9;
      default: return 0.5;
    }
  }

  static double _getCardOpacity(int priority) {
    switch (priority) {
      case 1: return 0.05;
      case 2: return 0.1;
      case 3: return 0.15;
      case 4: return 0.2;
      case 5: return 0.25;
      default: return 0.1;
    }
  }

  // Renk metni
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