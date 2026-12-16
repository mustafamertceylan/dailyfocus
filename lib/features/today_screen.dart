import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/actions.dart';
import '../app/skin.dart';
import '../app/today.dart';
import '../data/item_repository.dart';
import '../domain/models.dart';
import '../domain/plan.dart';
import '../domain/views.dart';
import '../ui/chrome.dart';
import '../ui/format.dart';
import '../ui/live.dart';
import '../ui/paper.dart';
import '../ui/rows.dart';
import 'summary_screen.dart';

const int _overdueLimit = 2;

/// Günün bütün işi bitti ya da ileri alındı mı?
bool isDayClosed(DayView view) =>
    view.remaining.isEmpty &&
    view.overdue.isEmpty &&
    view.summary.progress.total + view.summary.postponedCount > 0;

/// "2/4 bitti · 1 taşındı"
String dayResult(DaySummary summary) {
  final progress = summary.progress;
  final moved = summary.postponedCount;
  if (progress.total == 0) return moved == 0 ? 'Plan yok' : '$moved iş taşındı';
  return '${progress.done}/${progress.total} bitti'
      '${moved == 0 ? '' : ' · $moved taşındı'}';
}

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  bool _allOverdue = false;
  bool _allGoals = false;

  @override
  Widget build(BuildContext context) {
    final today = context.watch<Today>().day;
    return Live<DayView>(
      id: today,
      open: () => context.read<ItemRepository>().watchDay(today, today: today),
      builder: (context, view) => Stack(
        children: [
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Üst kısım görünüme göre değişen tek yerdir (S5).
                    switch (Skin.of(context).style) {
                      AppStyle.ajanda => _AjandaHeader(view),
                    },
                    RuledPage(children: _rows(context, view)),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: PageCorner(torn: isDayClosed(view)),
          ),
        ],
      ),
    );
  }

  List<Widget> _rows(BuildContext context, DayView view) {
    final today = view.today;
    final skin = Skin.of(context);
    final overdue = _allOverdue
        ? view.overdue
        : view.overdue.take(_overdueLimit).toList();
    final hidden = view.overdue.length - _overdueLimit;
    final open = view.tasks.where((r) => r.isOpen);
    final done = [...view.tasks, ...view.goals].where((r) => r.isDoneOn(today));
    final goals = view.goals.where((r) => r.isOpen).toList();
    final near = goals.where((r) => isGoalExpanded(r.item, today)).toList();
    final far = goals.skip(near.length).toList();

    Widget plan(PlanRecord record, [RowKind kind = RowKind.plain]) =>
        PlanRow(record, day: today, kind: kind, key: ValueKey(record.item.id));

    return [
      if (overdue.isNotEmpty) ...[
        SectionTitle('Geçmişten kalan', color: skin.late),
        for (final record in overdue) plan(record, RowKind.overdue),
        if (hidden > 0)
          _MoreRow(
            _allOverdue ? 'Daha az göster' : '$hidden tane daha',
            expanded: _allOverdue,
            onTap: () => setState(() => _allOverdue = !_allOverdue),
          ),
      ],
      const SectionTitle('Görevler'),
      for (final record in open) plan(record),
      const _WriteLine(),
      for (final record in done) plan(record),
      if (view.habits.isNotEmpty) ...[
        SectionTitle(
          'Alışkanlıklar',
          trailing: hidesMiniWeek(context)
              ? null
              : _WeekLetters(weekday: today.weekday),
        ),
        for (final habit in view.habits)
          HabitRow(habit, day: today, key: ValueKey(habit.item.id)),
      ],
      if (goals.isNotEmpty) ...[
        const SectionTitle('Hedefler'),
        for (final record in [...near, if (_allGoals) ...far])
          plan(record, RowKind.goal),
        if (far.isNotEmpty)
          _MoreRow(
            _allGoals
                ? 'Uzaktakileri gizle'
                : '${far.length} hedef${near.isEmpty ? '' : ' daha'} · '
                      'en yakını ${far.first.item.dueDay!.daysSince(today)} gün',
            expanded: _allGoals,
            onTap: () => setState(() => _allGoals = !_allGoals),
          ),
      ],
      BlankLines.fill(
        rows: overdue.length + view.tasks.length + view.habits.length,
      ),
    ];
  }
}

class _AjandaHeader extends StatelessWidget {
  const _AjandaHeader(this.view);

  final DayView view;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final day = view.today;
    final progress = view.summary.progress;
    final closed = isDayClosed(view);
    final fill = closed
        ? 1.0
        : progress.total == 0
        ? 0.0
        : (progress.done / progress.total).clamp(.05, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, top: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${monthName(day)} ${day.year} · ${weekNumber(day)}. hafta',
                  style: skin.text(14, color: skin.printSoft),
                ),
              ),
              const MoreMenu(),
            ],
          ),
        ),
        Semantics(
          button: true,
          label:
              '${dayMonth(day, day)} ${weekdayName(day)}, '
              '${dayResult(view.summary)}. Gün özetini aç',
          excludeSemantics: true,
          onTap: () => _openSummary(context),
          child: InkWell(
            onTap: () => _openSummary(context),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 5,
                  child: Highlighter(progress: fill),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 12, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${day.date}',
                        textScaler: TextScaler.noScaling,
                        style: skin
                            .heading(100, height: .88)
                            .copyWith(letterSpacing: -3),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MediaQuery.withClampedTextScaling(
                                maxScaleFactor: 1.4,
                                child: Text(
                                  weekdayName(day),
                                  maxLines: 1,
                                  style: skin.heading(31),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      dayResult(view.summary),
                                      style: skin.text(
                                        16,
                                        weight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  if (!hidesMiniWeek(context))
                                    Text('Özet', style: skin.text(14)),
                                  Icon(
                                    Icons.chevron_right,
                                    size: 20,
                                    color: skin.print,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        _Ticks(progress.total),
      ],
    );
  }

  void _openSummary(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const SummaryScreen()));
}

/// Cetvel: günün her işi için bir bölme.
class _Ticks extends StatelessWidget {
  const _Ticks(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: Skin.of(context).print, width: 1.5);
    return Container(
      height: 7,
      decoration: BoxDecoration(border: Border(top: line)),
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    right: i == count - 1 ? BorderSide.none : line,
                  ),
                ),
                child: const SizedBox.expand(),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekLetters extends StatelessWidget {
  const _WeekLetters({required this.weekday});

  final int weekday;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final (index, letter) in weekdayLetters.indexed)
            Container(
              width: miniDayWidth,
              height: 18,
              alignment: Alignment.center,
              color: index + 1 == weekday ? skin.mark : null,
              child: Text(
                letter,
                textScaler: TextScaler.noScaling,
                style: skin.text(
                  12,
                  color: index + 1 == weekday ? skin.onMark : skin.printSoft,
                  weight: index + 1 == weekday
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow(this.text, {required this.expanded, required this.onTap});

  final String text;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Semantics(
      button: true,
      expanded: expanded,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          decoration: bottomRule(context),
          padding: const EdgeInsets.fromLTRB(textX, 6, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(text, style: skin.text(15, color: skin.printSoft)),
              ),
              Icon(
                expanded ? Icons.expand_less : Icons.expand_more,
                color: skin.printSoft,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Listenin sonundaki boş satır: yaz, Enter'a bas, bugüne eklensin.
class _WriteLine extends StatefulWidget {
  const _WriteLine();

  @override
  State<_WriteLine> createState() => _WriteLineState();
}

class _WriteLineState extends State<_WriteLine> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _text.text;
    if (title.trim().isEmpty) return _focus.unfocus();
    final actions = context.read<AppActions>();
    final today = context.read<Today>().day;
    final ok = await actions.run(
      () => actions.items.create(
        ItemDraft(title: title, dueDay: today),
        shownToday: today,
      ),
    );
    if (!ok || !mounted) return;
    _text.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Container(
      decoration: bottomRule(context),
      padding: const EdgeInsets.only(left: textX, right: 12),
      child: TextField(
        controller: _text,
        focusNode: _focus,
        onEditingComplete: _submit,
        maxLength: maxTitleLength,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        style: skin.text(17, color: skin.ink),
        decoration: InputDecoration(
          hintText: 'Bu satıra yaz',
          hintStyle: skin.text(17, color: skin.printSoft),
          border: InputBorder.none,
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }
}
