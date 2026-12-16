import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/settings.dart';
import '../app/skin.dart';
import '../app/today.dart';
import '../app/version.dart';
import '../ui/chrome.dart';
import '../ui/controls.dart';
import '../ui/paper.dart';
import 'backup_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final settings = context.watch<Settings>();
    final soft = skin.text(14, color: skin.printSoft);
    return OverPage(
      title: 'Ayarlar',
      closeLabel: 'Tamam',
      child: ListView(
        children: [
          const SectionTitle('Tema', indent: 16),
          for (final style in AppStyle.values)
            _StyleOption(
              style,
              selected: style == settings.style,
              onTap: () => settings.style = style,
            ),
          const SectionTitle('Açık / koyu', indent: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: bottomRule(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Segments<ThemeMode>(
                  options: const {
                    ThemeMode.system: 'Telefon',
                    ThemeMode.light: 'Açık',
                    ThemeMode.dark: 'Koyu',
                  },
                  selected: settings.mode,
                  onSelect: (mode) => settings.mode = mode,
                ),
                const SizedBox(height: 8),
                Text(
                  'Telefon seçiliyken telefonun açık, koyu ayarını izler.',
                  style: soft,
                ),
              ],
            ),
          ),
          const SectionTitle('Kayıtlar', indent: 16),
          ListTile(
            title: Text('Yedekleme', style: skin.text(16)),
            subtitle: Text(
              lastBackupText(settings.lastBackup, context.watch<Today>().day),
              style: soft,
            ),
            trailing: Icon(Icons.chevron_right, color: skin.printSoft),
            shape: Border(bottom: BorderSide(color: skin.rule)),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const BackupScreen()),
            ),
          ),
          ListTile(
            title: Text('Lisanslar', style: skin.text(16)),
            trailing: Icon(Icons.chevron_right, color: skin.printSoft),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'DailyFocus',
              applicationVersion: appVersion,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              'MMC · $appVersion',
              textAlign: TextAlign.center,
              style: skin.text(12, color: skin.printSoft),
            ),
          ),
        ],
      ),
    );
  }
}

class _StyleOption extends StatelessWidget {
  const _StyleOption(this.style, {required this.selected, required this.onTap});

  final AppStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final (name, about) = switch (style) {
      AppStyle.ajanda => (
        'Ajanda',
        'Büyük tarih ve ilerleme çizgisi. Uygulama bununla açılır.',
      ),
      AppStyle.odak => ('Odak', 'Sıradaki tek iş büyük, geri kalanı altında.'),
      AppStyle.ritim => ('Ritim', 'Haftalık alışkanlık panosu en üstte.'),
    };
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: '$name. $about',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? skin.paperSoft : skin.paper,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: bottomRule(context),
            child: Row(
              children: [
                Container(
                  foregroundDecoration: BoxDecoration(
                    border: Border.all(color: skin.edge),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: CustomPaint(
                      size: const Size(62, 88),
                      painter: _Thumbnail(Skin.resolve(style, skin.brightness)),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: skin.text(18, weight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(about, style: skin.text(14, color: skin.printSoft)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 26,
                  color: selected ? skin.ink : skin.edge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Temanın Bugün ekranının küçük resmi.
class _Thumbnail extends CustomPainter {
  const _Thumbnail(this.skin);

  final Skin skin;

  @override
  void paint(Canvas canvas, Size size) {
    void box(
      double x,
      double y,
      double w,
      double h,
      Color color, [
      double radius = 0,
    ]) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        Radius.circular(radius),
      ),
      Paint()..color = color,
    );
    box(0, 0, 62, 88, skin.paper);
    switch (skin.style) {
      case AppStyle.ajanda:
        box(0, 18, 30, 7, skin.mark);
        box(6, 9, 15, 15, skin.print);
        box(0, 29, 62, 1.5, skin.print);
        for (final y in [40.0, 51.0, 62.0]) {
          box(0, y, 62, 1, skin.rule);
        }
        box(13, 30, 1, 46, skin.margin);
        box(18, 34, 30, 3, skin.ink);
        box(18, 45, 22, 3, skin.ink);
        box(18, 56, 27, 3, skin.ink);
      case AppStyle.odak:
        box(5, 9, 52, 38, skin.plate, 5);
        box(10, 15, 36, 4, skin.onPlate);
        box(10, 23, 24, 4, skin.onPlate);
        box(10, 33, 28, 9, skin.go, 2);
        box(14, 55, 34, 3, skin.print);
        box(14, 66, 26, 3, skin.print);
      case AppStyle.ritim:
        box(0, 0, 62, 22, skin.plate);
        box(5, 14, 12, 8, skin.barDone);
        box(19, 9, 12, 13, skin.bar);
        box(33, 16, 12, 6, skin.barDone);
        box(47, 12, 11, 10, skin.bar);
        box(0, 22, 62, 30, skin.paperSoft);
        box(5, 27, 9, 9, skin.ink, 2);
        box(5, 39, 9, 9, skin.ink, 2);
        box(17, 39, 9, 9, skin.ink, 2);
        box(8, 59, 40, 3, skin.print);
        box(8, 68, 30, 3, skin.print);
    }
    box(0, 76, 62, 12, skin.cover);
  }

  @override
  bool shouldRepaint(_Thumbnail old) => old.skin != skin;
}
