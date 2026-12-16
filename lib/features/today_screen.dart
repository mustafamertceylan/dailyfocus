import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/actions.dart';
import '../app/drafts.dart';
import '../app/skin.dart';
import '../app/today.dart';
import '../data/item_repository.dart';
import '../domain/models.dart';
import '../domain/plan.dart';
import '../domain/views.dart';
import '../ui/format.dart';
import '../ui/live.dart';
import '../ui/paper.dart';
import '../ui/rows.dart';
import 'today_headers.dart';

const int _overdueLimit = 2;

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
    final skin = Skin.of(context);
    final today = context.watch<Today>().day;
    return Live<DayView>(
      id: today,
      open: () => context.read<ItemRepository>().watchDay(today, today: today),
      builder: (context, view) => Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(
              // Ritim'in renkli üst alanı durum çubuğunun altına uzanır.
              color: skin.style == AppStyle.ritim ? skin.plate : skin.paper,
              child: SafeArea(
                bottom: false,
                child: Material(
                  color: skin.paper,
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Üst kısım görünüme göre değişen tek yerdir (S5).
                                switch (skin.style) {
                                  AppStyle.ajanda => AjandaHeader(view),
                                  AppStyle.odak => OdakHeader(view),
                                  AppStyle.ritim => RitimHeader(view),
                                },
                                RuledPage(
                                  glide: true,
                                  children: _rows(context, view),
                                ),
                              ],
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: PageCorner(torn: isDayClosed(view)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _rows(BuildContext context, DayView view) {
    final today = view.today;
    final skin = Skin.of(context);
    // Odak'ta sıradaki iş üstte büyük durur, listede yinelenmez.
    final next = skin.style == AppStyle.odak ? nextUp(view) : null;
    final allOverdue = view.overdue.where((r) => r != next).toList();
    final overdue = _allOverdue
        ? allOverdue
        : allOverdue.take(_overdueLimit).toList();
    final hidden = allOverdue.length - _overdueLimit;
    final open = view.tasks.where((r) => r.isOpen && r != next);
    final done = [...view.tasks, ...view.goals].where((r) => r.isDoneOn(today));
    final goals = view.goals.where((r) => r.isOpen && r != next).toList();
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
      // Anahtar, çevresindeki satırlar değişince yazılanın silinmesini önler.
      const _WriteLine(key: ValueKey('yazma-satiri')),
      for (final record in done) plan(record),
      if (view.habits.isNotEmpty && skin.style != AppStyle.ritim) ...[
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
              decoration: index + 1 == weekday
                  ? BoxDecoration(
                      color: skin.spark,
                      borderRadius: BorderRadius.circular(
                        skin.isNotebook ? 2 : 6,
                      ),
                    )
                  : null,
              child: Text(
                letter,
                textScaler: TextScaler.noScaling,
                style: skin.text(
                  12,
                  color: index + 1 == weekday ? skin.onSpark : skin.printSoft,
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
          decoration: bottomRule(context, indent: textX),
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
  const _WriteLine({super.key});

  @override
  State<_WriteLine> createState() => _WriteLineState();
}

class _WriteLineState extends State<_WriteLine> {
  late final _drafts = context.read<Drafts>();
  late final _text = TextEditingController(text: _drafts.line);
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
    if (!ok) return;
    if (_drafts.line == title) _drafts.line = '';
    if (!mounted) return;
    _text.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Container(
      decoration: bottomRule(context, indent: textX),
      padding: const EdgeInsets.only(left: textX, right: 12),
      child: TextField(
        controller: _text,
        focusNode: _focus,
        onChanged: (text) => _drafts.line = text,
        onEditingComplete: _submit,
        maxLength: maxTitleLength,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        style: skin.text(17, color: skin.title),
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
