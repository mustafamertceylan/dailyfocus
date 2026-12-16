import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/skin.dart';
import '../app/today.dart';
import '../domain/day.dart';
import '../ui/chrome.dart';
import 'notes_screen.dart';
import 'quick_add_sheet.dart';
import 'today_screen.dart';
import 'week_screen.dart';

/// Üç sekme ve tek `+` (K4).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  /// Hafta sekmesinde seçili gün; `+` ileri bir günse oraya ekler.
  Day? _weekDay;

  /// Sekmeye her dokunuşta artar; kaydırılan şerit bu haftaya döner.
  int _visit = 0;

  void _select(int tab) => setState(() {
    _tab = tab;
    _weekDay = null;
    _visit++;
  });

  void _add() {
    final today = context.read<Today>().day;
    final day = _tab == 1 ? _weekDay ?? today : today;
    showQuickAdd(context, day: day < today ? today : day);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _tab == 0,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) _select(0);
    },
    child: StatusBar(
      onCover:
          _tab == 1 || (_tab == 0 && Skin.of(context).style == AppStyle.ritim),
      child: Scaffold(
        body: switch (_tab) {
          0 => const TodayScreen(),
          1 => WeekScreen(
            key: ValueKey(_visit),
            selected: _weekDay ?? context.watch<Today>().day,
            onSelect: (day) => setState(() => _weekDay = day),
            onAdd: _add,
          ),
          _ => const NotesScreen(),
        },
        bottomNavigationBar: _CoverNav(
          selected: _tab,
          onSelect: _select,
          onAdd: _add,
        ),
      ),
    ),
  );
}

class _CoverNav extends StatelessWidget {
  const _CoverNav({
    required this.selected,
    required this.onSelect,
    required this.onAdd,
  });

  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  static const _tabs = [
    (Icons.article_outlined, 'Bugün'),
    (Icons.calendar_view_week_outlined, 'Hafta'),
    (Icons.edit_outlined, 'Notlar'),
  ];

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Material(
      color: skin.cover,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 12, 0),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, (icon, label)) in _tabs.indexed)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: index == selected,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: index == selected ? skin.paper : skin.cover,
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(skin.corner),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => onSelect(index),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    icon,
                                    size: 23,
                                    color: index == selected
                                        ? skin.print
                                        : skin.onCoverSoft,
                                  ),
                                  const SizedBox(height: 3),
                                  // Sekme adı büyük yazıda taşmasın.
                                  MediaQuery.withClampedTextScaling(
                                    maxScaleFactor: 1.4,
                                    child: Text(
                                      label,
                                      maxLines: 1,
                                      style: skin.text(
                                        13,
                                        weight: FontWeight.w500,
                                        color: index == selected
                                            ? skin.print
                                            : skin.onCoverSoft,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(width: 24),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: IconButton.filled(
                      tooltip: 'Yeni kayıt ekle',
                      onPressed: onAdd,
                      icon: const Icon(Icons.add, size: 28),
                      style: IconButton.styleFrom(
                        fixedSize: const Size(60, 52),
                        backgroundColor: skin.onCover,
                        foregroundColor: skin.brightness == Brightness.dark
                            ? skin.coverDeep
                            : skin.cover,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(skin.corner),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
