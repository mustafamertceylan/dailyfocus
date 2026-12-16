import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/actions.dart';
import '../app/skin.dart';
import '../domain/day.dart';
import '../domain/habit.dart';
import '../domain/models.dart';
import '../domain/plan.dart';
import '../domain/views.dart';
import '../ui/chrome.dart';
import '../ui/controls.dart';
import '../ui/format.dart';
import '../ui/paper.dart';
import '../ui/rows.dart';
import 'edit_screen.dart';
import 'quick_add_sheet.dart';
import 'summary_screen.dart';

void _openSummary(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const SummaryScreen()));

/// Odak'ın büyük gösterdiği iş: geçmişten kalanlar ve bugünün kalanları
/// içinde liste sırasının (D21) ilki.
PlanRecord? nextUp(DayView view) =>
    ([...view.overdue, ...view.remaining]..sort(comparePlans)).firstOrNull;

class AjandaHeader extends StatelessWidget {
  const AjandaHeader(this.view, {super.key});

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
        : progress.done == 0
        ? 0.0
        // Kısa iz leke gibi durur; kesin ilerlemeyi alttaki cetvel gösterir.
        : .5 + .5 * progress.done / progress.total;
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 12, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // İz yalnız rakamların altında uzar; yazıya değmez.
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: -14,
                            right: -2,
                            bottom: 5,
                            child: Highlighter(progress: fill),
                          ),
                          Text(
                            '${day.date}',
                            textScaler: TextScaler.noScaling,
                            style: skin
                                .heading(100, height: .88)
                                .copyWith(letterSpacing: -3),
                          ),
                        ],
                      ),
                      const SizedBox(width: 18),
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
        _Ticks(progress.total, done: progress.done),
      ],
    );
  }
}

/// Cetvel: günün her işi için bir bölme.
class _Ticks extends StatelessWidget {
  const _Ticks(this.count, {required this.done});

  final int count;
  final int done;

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: Skin.of(context).print, width: 1.5);
    return Container(
      height: 11,
      decoration: BoxDecoration(border: Border(top: line)),
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: i < done ? Skin.of(context).ink : null,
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

/// Odak ve Ritim'in ortak üst satırı: tarih, sonuç, menü.
class _TopLine extends StatelessWidget {
  const _TopLine(this.view, {required this.size, required this.color});

  final DayView view;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final day = view.today;
    final progress = view.summary.progress;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Padding(
        padding: const EdgeInsets.only(left: 16, top: 2),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  '${dayMonth(day, day)} ${weekdayName(day)}',
                  style: skin.heading(size, color: color),
                ),
              ),
            ),
            Semantics(
              button: true,
              label: '${dayResult(view.summary)}. Gün özetini aç',
              onTap: () => _openSummary(context),
              excludeSemantics: true,
              child: InkWell(
                onTap: () => _openSummary(context),
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: 48,
                    minWidth: 48,
                  ),
                  padding: const EdgeInsets.only(left: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        progress.total == 0 ? 'Özet' : '$progress bitti',
                        style: skin.text(
                          15,
                          color: color,
                          weight: FontWeight.w500,
                        ),
                      ),
                      Icon(Icons.chevron_right, size: 20, color: color),
                    ],
                  ),
                ),
              ),
            ),
            MoreMenu(color: color),
          ],
        ),
      ),
    );
  }
}

/// Sıradaki tek iş büyük; bitince yerine sonraki gelir.
class OdakHeader extends StatelessWidget {
  const OdakHeader(this.view, {super.key});

  final DayView view;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final progress = view.summary.progress;
    final next = nextUp(view);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TopLine(view, size: 27, color: skin.print),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              for (var i = 0; i < progress.total; i++)
                Expanded(
                  child: Container(
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: i < progress.done ? skin.print : skin.rule,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          ),
        ),
        _NextSwitcher(child: _Plate(view, next, key: ValueKey(next?.item.id))),
      ],
    );
  }
}

/// Biten iş yukarı çıkar, sıradaki alttan gelir.
class _NextSwitcher extends StatelessWidget {
  const _NextSwitcher({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);
    return ClipRect(
      child: AnimatedSize(
        duration: duration,
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: duration,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [
              // Giden kart yer kaplamaz ve dokunulmaz.
              for (final old in previous)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(child: ExcludeSemantics(child: old)),
                ),
              ?current,
            ],
          ),
          transitionBuilder: (card, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: Offset(0, card.key == child.key ? .4 : -.4),
                end: Offset.zero,
              ).animate(animation),
              child: card,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _Plate extends StatefulWidget {
  const _Plate(this.view, this.next, {super.key});

  final DayView view;
  final PlanRecord? next;

  @override
  State<_Plate> createState() => _PlateState();
}

class _PlateState extends State<_Plate> {
  /// İkinci dokunuş aynı işlemi yinelemesin.
  bool _busy = false;

  Future<void> _run(Future<bool> Function(AppActions actions) action) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await action(context.read<AppActions>());
    if (!ok && mounted) setState(() => _busy = false);
  }

  @override
  void didUpdateWidget(_Plate old) {
    super.didUpdateWidget(old);
    if (old.view != widget.view) _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final view = widget.view;
    final today = view.today;
    final item = widget.next?.item;
    final closed = isDayClosed(view);
    final title = item?.title ?? (closed ? 'Bugün tamam.' : 'Bugün boş.');
    final titleText = Text(
      title,
      style: title.length > 34
          ? skin.heading(31, color: skin.onPlate, height: 1.13)
          : skin.heading(44, color: skin.onPlate, height: 1.05),
    );
    return AnimatedOpacity(
      opacity: _busy ? .55 : 1,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: Material(
          color: skin.plate,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (item != null)
                    Text(
                      [
                        item.dueDay! < today ? 'Geçmişten kalan' : 'Sırada',
                        if (item.isMandatory) '! Zorunlu',
                        if (item.priority == Priority.high) 'Yüksek öncelik',
                      ].join(' · '),
                      style: skin.text(
                        15,
                        color: skin.onPlate,
                        weight: FontWeight.w500,
                      ),
                    ),
                  if (item == null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: titleText,
                    )
                  else
                    Semantics(
                      button: true,
                      child: InkWell(
                        onTap: () => openEdit(context, item),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          alignment: Alignment.centerLeft,
                          child: titleText,
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: switch (item) {
                            final item? => () => _run(
                              (actions) =>
                                  actions.toggle(item, today, done: true),
                            ),
                            null when closed => () => _openSummary(context),
                            null => () => showQuickAdd(context, day: today),
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(48, 58),
                            backgroundColor: skin.go,
                            foregroundColor: skin.onGo,
                            textStyle: skin.heading(22),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            item != null
                                ? 'Bitti'
                                : closed
                                ? 'Gün özetini aç'
                                : 'İş ekle',
                          ),
                        ),
                      ),
                      if (item?.type == ItemType.task) ...[
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => _run(
                            (actions) => actions.moveTo(item!, today.next),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(48, 58),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            foregroundColor: skin.onPlate,
                            side: BorderSide(color: skin.onPlate, width: 2),
                            textStyle: skin.text(16, weight: FontWeight.w600),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Yarına al'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Günün işleri çubuk, haftanın alışkanlıkları pano.
class RitimHeader extends StatelessWidget {
  const RitimHeader(this.view, {super.key});

  final DayView view;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final today = view.today;
    final plans = [
      for (final record in [...view.tasks, ...view.goals])
        if (record.countsOn(today)) record,
    ]..sort(comparePlans);
    final done = plans.where((record) => record.isDoneOn(today)).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: skin.plate,
          child: Column(
            children: [
              _TopLine(view, size: 23, color: skin.onPlate),
              ExcludeSemantics(
                child: Container(
                  height: plans.isEmpty ? 10 : 26,
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 14),
                  child: Row(
                    children: [
                      for (var i = 0; i < plans.length; i++)
                        Expanded(
                          child: Container(
                            height: 10,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: i < done ? skin.barDone : skin.bar,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        _HabitBoard(view),
      ],
    );
  }
}

class _HabitBoard extends StatelessWidget {
  const _HabitBoard(this.view);

  final DayView view;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final today = view.today;
    return Material(
      color: skin.paperSoft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Text(
                        i + 1 == today.weekday ? 'Bugün' : weekdayShort[i],
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        style: i + 1 == today.weekday
                            ? skin.heading(13, color: skin.ink)
                            : skin.text(13, color: skin.printSoft),
                      ),
                    ),
                ],
              ),
            ),
            if (view.habits.isEmpty) ...[
              const SizedBox(height: 8),
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Container(
                          height: 42,
                          margin: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: i + 1 == today.weekday
                                  ? skin.ink
                                  : skin.rule,
                              width: i + 1 == today.weekday ? 2.5 : 1.5,
                            ),
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Center(
                child: TextAction(
                  'İlk alışkanlığını ekle',
                  onPressed: () => showQuickAdd(context, day: today),
                ),
              ),
            ],
            for (final habit in view.habits) ...[
              _BoardTitle(habit, today: today),
              Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: HabitDayToggle(
                        habit,
                        day: today.monday.plus(i),
                        today: today,
                        builder: (done, enabled) => _square(
                          skin,
                          done: done,
                          enabled: enabled,
                          isToday: i + 1 == today.weekday,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _square(
    Skin skin, {
    required bool done,
    required bool enabled,
    required bool isToday,
  }) {
    if (!done && !enabled) {
      return CircleAvatar(radius: 3, backgroundColor: skin.edge);
    }
    return Container(
      margin: const EdgeInsets.all(3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: done
            ? skin.ink
            : isToday
            ? skin.paper
            : skin.rule,
        border: isToday ? Border.all(color: skin.ink, width: 2.5) : null,
        borderRadius: BorderRadius.circular(9),
      ),
      child: done ? Icon(Icons.check, size: 22, color: skin.onInk) : null,
    );
  }
}

class _BoardTitle extends StatelessWidget {
  const _BoardTitle(this.habit, {required this.today});

  final HabitRecord habit;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final week = habit.weekOf(today, today: today);
    final streak = streakText(habit.streak(today));
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => openEdit(context, habit.item),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 3),
          alignment: Alignment.bottomLeft,
          // Büyük yazıda sayı alt satıra iner.
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 8,
              children: [
                Text(
                  habit.item.title,
                  style: skin.text(
                    17,
                    color: skin.title,
                    weight: FontWeight.w600,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${week.count}/${week.target}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: skin.print,
                        ),
                      ),
                      if (streak.isNotEmpty) TextSpan(text: ' · $streak'),
                    ],
                  ),
                  style: skin.text(14, color: skin.printSoft),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
