import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/settings.dart';
import '../app/skin.dart';
import '../ui/chrome.dart';
import '../ui/controls.dart';
import '../ui/paper.dart';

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
          Container(
            padding: const EdgeInsets.all(16),
            decoration: bottomRule(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ajanda', style: skin.text(18, weight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  'Odak ve Ritim temaları hazırlanıyor. Gelince buradan '
                  'seçeceksin.',
                  style: soft,
                ),
              ],
            ),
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
          ListTile(
            title: Text('Lisanslar', style: skin.text(16)),
            trailing: Icon(Icons.chevron_right, color: skin.printSoft),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'DailyFocus',
            ),
          ),
        ],
      ),
    );
  }
}
