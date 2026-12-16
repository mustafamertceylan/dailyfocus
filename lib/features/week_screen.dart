import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/actions.dart';
import '../app/skin.dart';
import '../app/today.dart';
import '../data/item_repository.dart';
import '../domain/day.dart';
import '../domain/habit.dart';
import '../domain/plan.dart';
import '../domain/views.dart';
import '../ui/chrome.dart';
import '../ui/controls.dart';
import '../ui/format.dart';
import '../ui/live.dart';
import '../ui/paper.dart';
import '../ui/rows.dart';
import 'edit_screen.dart';
import 'today_screen.dart';

class WeekScreen extends StatelessWidget {
  const WeekScreen({
    required this.selected,
    required this.onSelect,
    required this.onAdd,
    super.key,
  });

  final Day selected;
  final ValueChanged<Day> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final today = context.watch<Today>().day;
    final items = context.read<ItemRepository>();
    final week = selected.monday;

    void go(int weeks) {
      final monday = week.plus(7 * weeks);
      onSelect(monday == today.monday ? today : monday);
    }

    return Live<WeekView>(
      id: (week, today),
      open: () => items.watchWeek(week, today: today),
      builder: (context, view) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: skin.cover,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 16, top: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.3,
                            child: Text(
                              weekRange(week),
                              style: skin.heading(25, color: skin.onCover),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Önceki hafta',
                          onPressed: () => go(-1),
                          icon: Icon(Icons.chevron_left, color: skin.onCover),
                        ),
                        IconButton(
                          tooltip: 'Sonraki hafta',
                          onPressed: () => go(1),
                          icon: Icon(Icons.chevron_right, color: skin.onCover),
                        ),
                        MoreMenu(color: skin.onCover),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      for (final summary in view.days)
                        Expanded(
                          child: _DayTab(
                            summary,
                            isToday: summary.day == today,
                            selected: summary.day == selected,
                            onTap: () => onSelect(summary.day),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              key: ValueKey(selected),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Live<DayView>(
                    id: (selected, today),
                    open: () => items.watchDay(selected, today: today),
                    builder: (context, day) => _DayPage(day, onAdd: onAdd),
                  ),
                  const SizedBox(height: 28),
                  _WeekSummary(view, selected: selected, today: today),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const int _maxBlocks = 6;

/// Gün sütunu: her iş bir blok, biten dolu.
class _DayTab extends StatelessWidget {
  const _DayTab(
    this.summary, {
    required this.isToday,
    required this.selected,
    required this.onTap,
  });

  final DaySummary summary;
  final bool isToday;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final day = summary.day;
    final progress = summary.progress;
    final soft = selected ? skin.print : skin.onCoverSoft;
    final blocks = progress.total.clamp(0, _maxBlocks);
    final filled = progress.total == 0
        ? 0
        : (progress.done * blocks / progress.total).round();
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${day.date} ${monthName(day)} ${weekdayName(day)}'
          '${isToday ? ', bugün' : ''}, '
          '${progress.total == 0 ? 'kayıt yok' : '$progress bitti'}',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? skin.paper : skin.coverDeep,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 146,
            padding: const EdgeInsets.only(bottom: 7),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: skin.cover)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (var i = blocks - 1; i >= 0; i--)
                  Container(
                    width: 26,
                    height: 8,
                    margin: const EdgeInsets.only(bottom: 2),
                    decoration: BoxDecoration(
                      color: i < filled ? soft : null,
                      border: Border.all(color: soft, width: 1.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  weekdayShort[day.weekday - 1],
                  textScaler: TextScaler.noScaling,
                  style: skin.text(13, color: soft, height: 1.2),
                ),
                Container(
                  width: 37,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  alignment: Alignment.center,
                  decoration: isToday
                      ? BoxDecoration(
                          color: skin.mark,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(3),
                            topRight: Radius.circular(8),
                            bottomRight: Radius.circular(4),
                            bottomLeft: Radius.circular(9),
                          ),
                        )
                      : null,
                  child: Text(
                    '${day.date}',
                    textScaler: TextScaler.noScaling,
                    style: skin.heading(
                      26,
                      color: isToday
                          ? skin.onMark
                          : selected
                          ? skin.print
                          : skin.onCover,
                    ),
                  ),
                ),
                Text(
                  progress.total == 0 ? '–' : '$progress',
                  textScaler: TextScaler.noScaling,
                  style: skin.text(13, color: soft, height: 1.2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayPage extends StatelessWidget {
  const _DayPage(this.view, {required this.onAdd});

  final DayView view;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final day = view.day;
    // Bugünün görünümü uzak hedefleri de getirir; burada o günün orana giren
    // kayıtları listelenir.
    final rows = [
      ...view.tasks,
      ...view.goals,
    ].where((record) => record.countsOn(day)).toList();
    final name = weekdayName(day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeading(
          day == view.today ? 'Bugün, $name' : name,
          trailing: rows.isEmpty && view.summary.postponedCount == 0
              ? dayMonth(day, view.today)
              : dayResult(view.summary),
        ),
        RuledPage(
          children: [
            if (rows.isEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(textX, 24, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      day < view.today
                          ? 'Bu sayfa boş geçmiş.'
                          : 'Bu sayfa henüz boş.',
                      style: skin.text(17),
                    ),
                    if (day >= view.today)
                      Transform.translate(
                        offset: const Offset(-12, 0),
                        child: TextAction('$name gününe yaz', onPressed: onAdd),
                      ),
                  ],
                ),
              ),
              const BlankLines(count: 1),
            ] else
              for (final record in rows)
                PlanRow(record, day: day, key: ValueKey(record.item.id)),
          ],
        ),
      ],
    );
  }
}

/// Sayfa içi büyük başlık ve sağındaki sonuç.
class PageHeading extends StatelessWidget {
  const PageHeading(
    this.text, {
    required this.trailing,
    this.ruled = true,
    super.key,
  });

  final String text;
  final String trailing;
  final bool ruled;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      decoration: ruled
          ? BoxDecoration(
              border: Border(bottom: BorderSide(color: skin.print, width: 1.5)),
            )
          : null,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Semantics(header: true, child: Text(text, style: skin.heading(24))),
          Text(trailing, style: skin.text(15, weight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _WeekSummary extends StatelessWidget {
  const _WeekSummary(this.view, {required this.selected, required this.today});

  final WeekView view;
  final Day selected;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final progress = view.progressToDate;
    final planned = view.days.fold(0, (sum, day) => sum + day.progress.total);
    final text = view.week > today
        ? (planned == 0 ? 'Plan yok' : '$planned iş planlı')
        : progress.total == 0
        ? 'Kayıt yok'
        : view.week == today.monday
        ? 'Bugüne kadar $progress bitti'
        : '$progress bitti';
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: skin.print, width: 1.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeading('Hafta özeti', trailing: text, ruled: false),
          for (final (:habit, :result) in view.habits)
            _HabitWeekRow(habit, result, selected: selected, today: today),
        ],
      ),
    );
  }
}

class _HabitWeekRow extends StatelessWidget {
  const _HabitWeekRow(
    this.habit,
    this.week, {
    required this.selected,
    required this.today,
  });

  final HabitRecord habit;
  final HabitWeek week;
  final Day selected;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final status = switch (week.status) {
      HabitWeekStatus.met => 'tuttu',
      HabitWeekStatus.ongoing => '${week.target - week.count} kaldı',
      HabitWeekStatus.missed => 'tutmadı',
      HabitWeekStatus.notEvaluated => 'yarım hafta',
    };
    return Container(
      decoration: bottomRule(context),
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          InkWell(
            onTap: () => openEdit(context, habit.item),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      habit.item.title,
                      style: skin.text(
                        17,
                        color: skin.ink,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${week.count}/${week.target}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: skin.print,
                          ),
                        ),
                        TextSpan(text: ' · $status'),
                      ],
                    ),
                    style: skin.text(13, color: skin.printSoft),
                  ),
                ],
              ),
            ),
          ),
          HabitCells(habit, week: week.week, today: today, selected: selected),
        ],
      ),
    );
  }
}

/// Alışkanlığın yedi günü; geçmiş günler de buradan işaretlenir.
class HabitCells extends StatelessWidget {
  const HabitCells(
    this.habit, {
    required this.week,
    required this.today,
    this.selected,
    super.key,
  });

  final HabitRecord habit;
  final Day week;
  final Day today;
  final Day? selected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < 7; i++) Expanded(child: _cell(context, week.plus(i))),
    ],
  );

  Widget _cell(BuildContext context, Day day) {
    final skin = Skin.of(context);
    final done = habit.isDoneOn(day);
    final enabled = day <= today && habit.isActiveOn(day);
    void toggle() =>
        context.read<AppActions>().toggle(habit.item, day, done: !done);
    return Semantics(
      checked: done,
      enabled: enabled,
      label: '${habit.item.title}, ${weekdayName(day)}',
      onTap: enabled ? toggle : null,
      excludeSemantics: true,
      child: Material(
        color: day == selected ? skin.paperSoft : Colors.transparent,
        child: InkWell(
          onTap: enabled ? toggle : null,
          child: SizedBox(
            height: 48,
            child: Center(
              child: enabled || done
                  ? Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? skin.ink : null,
                        border: Border.all(
                          color: done ? skin.ink : skin.edge,
                          width: 1.8,
                        ),
                      ),
                      child: done
                          ? Icon(Icons.check, size: 18, color: skin.onInk)
                          : null,
                    )
                  : CircleAvatar(radius: 2, backgroundColor: skin.edge),
            ),
          ),
        ),
      ),
    );
  }
}
