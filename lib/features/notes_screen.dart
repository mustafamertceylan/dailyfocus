import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/skin.dart';
import '../app/today.dart';
import '../data/note_repository.dart';
import '../domain/day.dart';
import '../ui/chrome.dart';
import '../ui/format.dart';
import '../ui/live.dart';
import '../ui/note_field.dart';
import '../ui/paper.dart';

/// Günde tek not (D24): bugünkü üstte, öncekiler aşağıda.
class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final today = context.watch<Today>().day;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 4, 0, 4),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: skin.print, width: 1.5)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Notlar', style: skin.heading(29)),
                  ),
                ),
                const MoreMenu(),
              ],
            ),
          ),
          Expanded(
            child: Live<List<DayNote>>(
              id: today,
              open: () => context.read<NoteRepository>().watchAll(),
              builder: (context, notes) => SingleChildScrollView(
                child: RuledPage(children: _rows(context, notes, today)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Ajanda'da bugünün sayfası, altındaki eski notlardan kalan yeri doldurur.
  int _todayLines(BuildContext context, int past) {
    if (!Skin.of(context).isNotebook) return 5;
    final lines =
        (MediaQuery.sizeOf(context).height - 240) /
        NoteField.lineHeight(context);
    return math.max(7, lines.floor() - 3 * past);
  }

  List<Widget> _rows(BuildContext context, List<DayNote> notes, Day today) {
    final byDay = {for (final note in notes) note.day: note.content};
    final past = byDay.keys.where((day) => day < today).toList();
    return [
      _NoteRow(
        today,
        content: byDay[today] ?? '',
        isToday: true,
        minLines: _todayLines(context, past.length),
        key: ValueKey(today),
      ),
      for (final (index, day) in past.indexed) ...[
        if (index == 0 ||
            past[index - 1].month != day.month ||
            past[index - 1].year != day.year)
          SectionTitle('${monthName(day)} ${day.year}'),
        _NoteRow(day, content: byDay[day]!, key: ValueKey(day)),
      ],
      const SizedBox(height: 32),
    ];
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow(
    this.day, {
    required this.content,
    this.isToday = false,
    this.minLines = 1,
    super.key,
  });

  final Day day;
  final String content;
  final bool isToday;
  final int minLines;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Container(
      decoration: bottomRule(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: marginX,
            child: Padding(
              padding: const EdgeInsets.only(top: 11),
              child: ExcludeSemantics(
                child: Column(
                  children: [
                    Container(
                      width: 38,
                      alignment: Alignment.center,
                      decoration: isToday
                          ? BoxDecoration(
                              color: skin.spark,
                              borderRadius: skin.sparkShape,
                            )
                          : null,
                      child: Text(
                        '${day.date}',
                        textScaler: TextScaler.noScaling,
                        style: skin.heading(
                          26,
                          color: isToday ? skin.onSpark : null,
                        ),
                      ),
                    ),
                    Text(
                      weekdayShort[day.weekday - 1],
                      textScaler: TextScaler.noScaling,
                      style: skin.text(13, color: skin.printSoft),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: NoteField(
              spareLines: isToday ? 2 : 0,
              savedInMargin: true,
              day: day,
              content: content,
              minLines: minLines,
              label: '${dayMonth(day, day)} notu',
            ),
          ),
        ],
      ),
    );
  }
}
