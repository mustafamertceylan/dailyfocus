import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:provider/provider.dart';

import '../app/actions.dart';
import '../app/skin.dart';
import '../app/today.dart';
import '../domain/day.dart';
import '../domain/habit.dart';
import '../domain/models.dart';
import '../domain/plan.dart';
import '../features/edit_screen.dart';
import 'controls.dart';
import 'format.dart';
import 'paper.dart';

enum RowKind {
  /// Gününün listesinde.
  plain,

  /// Geçmişten kalan; "Bugüne al" düğmesi taşır.
  overdue,

  /// Gün özetindeki kalan; "Yarına" düğmesi taşır.
  closing,

  /// Hedefler bölümünde; kalan günü gösterir.
  goal,
}

/// Görev ya da hedef satırı. Kutu [day] gününe yazar.
class PlanRow extends StatefulWidget {
  const PlanRow(
    this.record, {
    required this.day,
    this.kind = RowKind.plain,
    super.key,
  });

  final PlanRecord record;
  final Day day;
  final RowKind kind;

  @override
  State<PlanRow> createState() => _PlanRowState();
}

class _PlanRowState extends State<PlanRow> {
  /// Veritabanı yanıtı gelene kadar ekranda görünen işaret.
  bool? _pending;

  @override
  void didUpdateWidget(PlanRow old) {
    super.didUpdateWidget(old);
    _pending = null;
  }

  Future<void> _toggle(bool done) async {
    setState(() => _pending = done);
    final ok = await context.read<AppActions>().toggle(
      widget.record.item,
      widget.day,
      done: done,
    );
    if (!ok && mounted) setState(() => _pending = null);
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final today = context.watch<Today>();
    final actions = context.read<AppActions>();
    final item = widget.record.item;
    final due = item.dueDay!;
    final deleted = item.deletedDay != null;
    final done = _pending ?? widget.record.isDoneOn(widget.day);
    final doneLater = widget.record.completedDay != null && !done;
    // Geçmiş günde, o günden sonra taşınmış ya da başka gün bitmiş iş.
    final elsewhere =
        !done &&
        (doneLater || (widget.kind == RowKind.plain && due != widget.day));
    final late = widget.kind == RowKind.overdue || due < today.day;
    final canToggle = !deleted && !elsewhere && widget.day <= today.day;
    final open = !done && !elsewhere && !deleted;
    final canMove = open && item.type == ItemType.task && due != today.day.next;

    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: done ? 48 : 58),
      child: Row(
        children: [
          Semantics(
            checked: done,
            enabled: canToggle,
            label: '${item.title}, ${typeName(item.type)}',
            onTap: canToggle ? () => _toggle(!done) : null,
            excludeSemantics: true,
            child: InkResponse(
              onTap: canToggle ? () => _toggle(!done) : null,
              radius: 28,
              child: SizedBox(
                width: 54,
                height: 48,
                child: Center(
                  child: Opacity(
                    opacity: canToggle ? 1 : .55,
                    child: CheckMark(
                      type: item.type,
                      done: done,
                      strong: item.priority == Priority.high && !done,
                      late: late && open,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: deleted ? null : () => openEdit(context, item),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.fromLTRB(14, 7, 8, 7),
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deleted && item.title.isEmpty
                          ? 'Silinmiş iş'
                          : item.title,
                      style: skin
                          .text(
                            done ? 16 : 17,
                            color: done || deleted
                                ? skin.printSoft
                                : skin.title,
                            weight: done ? FontWeight.w400 : FontWeight.w500,
                          )
                          .copyWith(
                            decoration: done
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: skin.ink,
                          ),
                    ),
                    if (!done) ?_meta(skin, today, elsewhere: elsewhere),
                  ],
                ),
              ),
            ),
          ),
          if (open) ?_trailing(skin, today.day, actions),
        ],
      ),
    );

    final content = DecoratedBox(
      decoration: bottomRule(context, color: skin.paper, indent: textX),
      child: row,
    );
    // Sarmal kapalı satırda da durur: kalksa kutu baştan kurulur, işaretin
    // çizilişi görünmezdi.
    return Semantics(
      customSemanticsActions: {
        if (canMove)
          const CustomSemanticsAction(label: 'Yarına al'): () =>
              actions.moveTo(item, today.day.next),
        if (open)
          const CustomSemanticsAction(label: 'Sil'): () => actions.delete(item),
      },
      child: Dismissible(
        key: ValueKey('swipe-${item.id}'),
        direction: !open
            ? DismissDirection.none
            : canMove
            ? DismissDirection.horizontal
            : DismissDirection.endToStart,
        background: _SwipeHint(
          'Yarına',
          alignment: Alignment.centerLeft,
          color: skin.inkSoft,
          textColor: skin.brightness == Brightness.dark ? skin.print : skin.ink,
        ),
        secondaryBackground: _SwipeHint(
          'Sil',
          alignment: Alignment.centerRight,
          color: skin.late,
          textColor: skin.paper,
        ),
        confirmDismiss: (direction) async {
          // Satırı liste kendisi kaldırır; burada hep false döner.
          direction == DismissDirection.startToEnd
              ? await actions.moveTo(item, today.day.next)
              : await actions.delete(item);
          return false;
        },
        child: content,
      ),
    );
  }

  Widget? _meta(Skin skin, Today today, {required bool elsewhere}) {
    final record = widget.record;
    final item = record.item;
    final due = item.dueDay!;
    final soft = skin.text(13, color: skin.printSoft);
    final strong = soft.copyWith(
      fontWeight: FontWeight.w600,
      color: skin.print,
    );
    final parts = <InlineSpan>[
      if (item.deletedDay != null)
        const TextSpan(text: 'Silindi')
      else if (elsewhere)
        TextSpan(
          text: record.completedDay != null
              ? 'Bitti: ${relativeDay(record.completedDay!, today.day)}'
              : 'Taşındı: ${relativeDay(due, today.day)}',
        )
      else ...[
        if (widget.kind == RowKind.overdue ||
            (widget.kind == RowKind.plain && item.type == ItemType.goal))
          TextSpan(text: typeName(item.type)),
        if (due < today.day && widget.kind != RowKind.plain)
          TextSpan(
            text: item.type == ItemType.goal
                ? 'Süresi geçti'
                : relativeDay(due, today.day),
            style: strong.copyWith(color: skin.late),
          ),
        if (item.isMandatory)
          TextSpan(
            text: '! Zorunlu',
            style: needsMandatoryAlert(record, today.now)
                ? strong.copyWith(color: skin.late)
                : strong,
          ),
        if (item.priority == Priority.high)
          const TextSpan(text: 'Yüksek öncelik'),
        if (widget.kind == RowKind.goal)
          TextSpan(text: dayMonth(due, today.day)),
        if (item.description.isNotEmpty)
          TextSpan(text: item.description.replaceAll('\n', ' ')),
      ],
    ];
    if (parts.isEmpty) return null;
    return Text.rich(
      TextSpan(
        children: [
          for (final (index, part) in parts.indexed) ...[
            if (index > 0) const TextSpan(text: ' · '),
            part,
          ],
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: soft,
    );
  }

  Widget? _trailing(Skin skin, Day today, AppActions actions) {
    final item = widget.record.item;
    switch (widget.kind) {
      case RowKind.plain:
        return null;
      case RowKind.overdue:
        return TextAction(
          'Bugüne al',
          onPressed: () => actions.moveTo(item, today),
        );
      case RowKind.closing:
        return TextAction(
          'Yarına',
          semanticLabel: 'Yarına al',
          onPressed: () => actions.moveTo(item, today.next),
        );
      case RowKind.goal:
        final left = item.dueDay!.daysSince(today);
        if (left < 0) return null;
        return Padding(
          padding: const EdgeInsets.only(right: 16),
          child: left == 0
              ? Text('Son gün', style: skin.heading(17))
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$left', style: skin.heading(27, height: 1)),
                    Text('gün', style: skin.text(12, color: skin.printSoft)),
                  ],
                ),
        );
    }
  }
}

class _SwipeHint extends StatelessWidget {
  const _SwipeHint(
    this.text, {
    required this.alignment,
    required this.color,
    required this.textColor,
  });

  final String text;
  final Alignment alignment;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Container(
    color: color,
    alignment: alignment,
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: Text(
      text,
      style: Skin.of(
        context,
      ).text(15, color: textColor, weight: FontWeight.w600),
    ),
  );
}

/// Bugünün alışkanlık satırı: kutu, haftalık durum ve minik hafta çizelgesi.
class HabitRow extends StatefulWidget {
  const HabitRow(
    this.habit, {
    required this.day,
    this.showWeek = true,
    super.key,
  });

  final HabitRecord habit;
  final Day day;
  final bool showWeek;

  @override
  State<HabitRow> createState() => _HabitRowState();
}

class _HabitRowState extends State<HabitRow> {
  bool? _pending;

  @override
  void didUpdateWidget(HabitRow old) {
    super.didUpdateWidget(old);
    _pending = null;
  }

  Future<void> _toggle(bool done) async {
    setState(() => _pending = done);
    final ok = await context.read<AppActions>().toggle(
      widget.habit.item,
      widget.day,
      done: done,
    );
    if (!ok && mounted) setState(() => _pending = null);
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final habit = widget.habit;
    final day = widget.day;
    final done = _pending ?? habit.isDoneOn(day);
    final week = habit.weekOf(day, today: day);
    final streak = streakText(habit.streak(day));
    final count = week.count + (done ? 1 : 0) - (habit.isDoneOn(day) ? 1 : 0);
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      decoration: bottomRule(context, color: skin.paper, indent: textX),
      child: Row(
        children: [
          Semantics(
            checked: done,
            label: '${habit.item.title}, bugün, Alışkanlık',
            onTap: () => _toggle(!done),
            excludeSemantics: true,
            child: InkResponse(
              onTap: () => _toggle(!done),
              radius: 28,
              child: SizedBox(
                width: 54,
                height: 48,
                child: Center(
                  child: CheckMark(type: ItemType.habit, done: done),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => openEdit(context, habit.item),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.fromLTRB(14, 7, 8, 7),
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.item.title,
                      style: skin.text(
                        17,
                        color: skin.title,
                        weight: FontWeight.w500,
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$count/${week.target}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: skin.print,
                            ),
                          ),
                          if (week.target == 7)
                            const TextSpan(text: ' · Her gün'),
                          if (streak.isNotEmpty) TextSpan(text: ' · $streak'),
                        ],
                      ),
                      style: skin.text(13, color: skin.printSoft),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (widget.showWeek && !hidesMiniWeek(context))
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      _dot(
                        skin,
                        day.monday.plus(i),
                        done: day.monday.plus(i) == day
                            ? done
                            : habit.isDoneOn(day.monday.plus(i)),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dot(Skin skin, Day date, {required bool done}) => SizedBox(
    width: miniDayWidth,
    child: Center(
      child: date > widget.day || !(done || widget.habit.isActiveOn(date))
          ? CircleAvatar(radius: 1.5, backgroundColor: skin.edge)
          : Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? skin.ink : null,
                border: Border.all(
                  color: done ? skin.ink : skin.edge,
                  width: 1.3,
                ),
              ),
            ),
    ),
  );
}

const double miniDayWidth = 18;

/// Büyük yazıda minik çizelge başlığı sıkıştırır; hafta sekmesinde hep vardır.
bool hidesMiniWeek(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 14;

/// Alışkanlığın tek günü; görünüşü [builder] verir. İşaret dokununca hemen
/// değişir.
class HabitDayToggle extends StatefulWidget {
  const HabitDayToggle(
    this.habit, {
    required this.day,
    required this.today,
    required this.builder,
    this.color = Colors.transparent,
    super.key,
  });

  final HabitRecord habit;
  final Day day;
  final Day today;
  final Color color;
  final Widget Function(bool done, bool enabled) builder;

  @override
  State<HabitDayToggle> createState() => _HabitDayToggleState();
}

class _HabitDayToggleState extends State<HabitDayToggle> {
  bool? _pending;

  @override
  void didUpdateWidget(HabitDayToggle old) {
    super.didUpdateWidget(old);
    _pending = null;
  }

  Future<void> _toggle(bool done) async {
    setState(() => _pending = done);
    final ok = await context.read<AppActions>().toggle(
      widget.habit.item,
      widget.day,
      done: done,
    );
    if (!ok && mounted) setState(() => _pending = null);
  }

  @override
  Widget build(BuildContext context) {
    final habit = widget.habit;
    final day = widget.day;
    final done = _pending ?? habit.isDoneOn(day);
    final enabled = day <= widget.today && habit.isActiveOn(day);
    final onTap = enabled ? () => _toggle(!done) : null;
    return Semantics(
      checked: done,
      enabled: enabled,
      label: '${habit.item.title}, ${weekdayName(day)}',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: widget.color,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(child: widget.builder(done, enabled)),
          ),
        ),
      ),
    );
  }
}
