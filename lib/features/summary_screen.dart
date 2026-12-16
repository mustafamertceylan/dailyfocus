import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/actions.dart';
import '../app/skin.dart';
import '../app/today.dart';
import '../data/item_repository.dart';
import '../data/note_repository.dart';
import '../domain/models.dart';
import '../domain/views.dart';
import '../ui/chrome.dart';
import '../ui/controls.dart';
import '../ui/format.dart';
import '../ui/live.dart';
import '../ui/note_field.dart';
import '../ui/paper.dart';
import '../ui/rows.dart';

/// Günü kapatma ekranı (D14): sonuç, kalanlar, alışkanlıklar, not.
class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final _scroll = ScrollController();

  /// Açılışta işaretsiz olan alışkanlıklar; işaretlenince listeden kaçmaz.
  final _shownHabits = <String>{};

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = context.watch<Today>().day;
    final items = context.read<ItemRepository>();
    return OverPage(
      title: 'Gün özeti',
      child: Live<DayView>(
        id: today,
        open: () => items.watchDay(today, today: today),
        builder: (context, view) {
          _shownHabits.addAll([for (final h in view.unmarkedHabits) h.item.id]);
          final remaining = [...view.remaining, ...view.overdue];
          final habits = view.habits.where(
            (habit) => _shownHabits.contains(habit.item.id),
          );
          final movable = [
            for (final record in remaining)
              if (record.item.type == ItemType.task) record.item,
          ];
          return Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  controller: _scroll,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isDayClosed(view))
                        _ClosedHeader(view)
                      else
                        _OpenHeader(view),
                      _Priorities(view),
                      RuledPage(
                        children: [
                          for (final (title, color, records) in [
                            ('Bugünden kalan', null, view.remaining),
                            (
                              'Geçmişten kalan',
                              Skin.of(context).late,
                              view.overdue,
                            ),
                          ])
                            if (records.isNotEmpty) ...[
                              SectionTitle(title, color: color),
                              for (final record in records)
                                PlanRow(
                                  record,
                                  day: today,
                                  kind: record.item.type == ItemType.goal
                                      ? RowKind.goal
                                      : RowKind.closing,
                                  key: ValueKey(record.item.id),
                                ),
                            ],
                        ],
                      ),
                      if (movable.length > 1)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: InkAction(
                            'Hepsini yarına al',
                            onPressed: () async {
                              final ok = await context
                                  .read<AppActions>()
                                  .allToTomorrow(movable);
                              if (ok && _scroll.hasClients) _scroll.jumpTo(0);
                            },
                          ),
                        ),
                      RuledPage(
                        children: [
                          if (habits.isNotEmpty) ...[
                            const SectionTitle('İşaretlenmemiş alışkanlıklar'),
                            for (final habit in habits)
                              HabitRow(
                                habit,
                                day: today,
                                showWeek: false,
                                key: ValueKey(habit.item.id),
                              ),
                          ],
                          const SectionTitle('Günün notu'),
                          Padding(
                            padding: const EdgeInsets.only(left: marginX),
                            child: Live<DayNote?>(
                              id: today,
                              open: () => context
                                  .read<NoteRepository>()
                                  .watchNote(today),
                              builder: (context, note) => NoteField(
                                day: today,
                                content: note?.content ?? '',
                                minLines: 3,
                                label: 'Günün notu',
                              ),
                            ),
                          ),
                          Stack(
                            children: [
                              const BlankLines(count: 2),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: PageCorner(torn: isDayClosed(view)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OpenHeader extends StatelessWidget {
  const _OpenHeader(this.view);

  final DayView view;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final progress = view.summary.progress;
    final moved = view.summary.postponedCount;
    final left = view.remaining.length;
    final old = view.overdue.length;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            if (progress.total > 0)
                              Positioned(
                                left: -16,
                                right: -8,
                                bottom: 14,
                                child: Highlighter(
                                  progress: progress.done == 0
                                      ? 0
                                      : .5 +
                                            .5 * progress.done / progress.total,
                                  height: 34,
                                ),
                              ),
                            Text(
                              progress.total == 0 ? '–' : '$progress',
                              textScaler: TextScaler.noScaling,
                              style: skin.heading(88, height: 1.05),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (progress.percent != null)
                      Text('%${progress.percent}', style: skin.text(24)),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              [
                '${progress.total == 0 ? 'Bugün için plan yok' : 'iş bitti'}'
                    '${moved == 0 ? '' : ' · $moved iş taşındı'}',
                if (left > 0 && old > 0)
                  'Bugünden $left, geçmişten $old iş karar bekliyor.'
                else if (old > 0)
                  'Geçmişten $old iş karar bekliyor.'
                else if (left > 0)
                  '$left iş karar bekliyor.',
              ].join('\n'),
              style: skin.text(17),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClosedHeader extends StatelessWidget {
  const _ClosedHeader(this.view);

  final DayView view;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final progress = view.summary.progress;
    final moved = view.summary.postponedCount;
    final movedText = moved == 0
        ? null
        : view.summary.allPostponedToNextDay
        ? '$moved iş yarına taşındı'
        : '$moved iş ileri taşındı';
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            alignment: Alignment.centerLeft,
            children: [
              const Positioned(
                left: 0,
                right: 0,
                child: Highlighter(progress: 1, height: 42),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '${dayMonth(view.today, view.today)} tamam.',
                  style: skin.heading(37, color: skin.onMark),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: Text(
              [
                if (progress.total > 0) '$progress bitti',
                ?movedText,
              ].join(' · '),
              style: skin.text(17),
            ),
          ),
        ],
      ),
    );
  }
}

class _Priorities extends StatelessWidget {
  const _Priorities(this.view);

  final DayView view;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: skin.print, width: 1.5)),
      ),
      child: Column(
        children: [
          for (final MapEntry(:key, :value) in view.summary.byPriority.entries)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: skin.rule)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(priorityName(key), style: skin.text(15)),
                  ),
                  Expanded(
                    flex: 3,
                    child: ExcludeSemantics(
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (var i = 0; i < value.total.clamp(0, 12); i++)
                            Container(
                              width: 22,
                              height: 11,
                              decoration: BoxDecoration(
                                color: i < value.done ? skin.ink : null,
                                border: Border.all(
                                  color: i < value.done ? skin.ink : skin.edge,
                                  width: 1.3,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Text('$value', style: skin.text(15)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
