import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/skin.dart';
import '../data/item_repository.dart';
import '../domain/day.dart';
import '../domain/plan.dart';
import '../domain/views.dart';
import '../ui/chrome.dart';
import '../ui/format.dart';

/// Geriye doğru kaydırılabilen hafta sayısı.
const int _weeksBack = 5200;

/// Hafta'nın üst alanı: görünen yedi gün, iki ok ve yana kayan gün şeridi.
///
/// Kaydırmak yalnız bakmaktır; seçili gün dokununca ya da okla değişir.
class WeekStrip extends StatefulWidget {
  const WeekStrip({
    required this.selected,
    required this.today,
    required this.onSelect,
    super.key,
  });

  final Day selected;
  final Day today;
  final ValueChanged<Day> onSelect;

  @override
  State<WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends State<WeekStrip> {
  late final Day _origin = widget.selected.monday.plus(-7 * _weeksBack);
  final _pages = PageController(initialPage: _weeksBack);

  /// Soldaki ilk gün.
  Day get _first {
    final page = _pages.hasClients && _pages.position.hasContentDimensions
        ? _pages.page!
        : _weeksBack.toDouble();
    return _origin.plus((page * 7).round());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go({required bool forward}) {
    final first = _first;
    final monday = forward
        ? first.monday.plus(7)
        : first == first.monday
        ? first.plus(-7)
        : first.monday;
    final page = monday.daysSince(_origin) ~/ 7;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
    widget.onSelect(monday == widget.today.monday ? widget.today : monday);
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Material(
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
                      child: ListenableBuilder(
                        listenable: _pages,
                        builder: (context, _) => Text(
                          weekRange(_first),
                          style: skin.heading(25, color: skin.onCover),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Önceki hafta',
                    onPressed: () => _go(forward: false),
                    icon: Icon(Icons.chevron_left, color: skin.onCover),
                  ),
                  IconButton(
                    tooltip: 'Sonraki hafta',
                    onPressed: () => _go(forward: true),
                    icon: Icon(Icons.chevron_right, color: skin.onCover),
                  ),
                  MoreMenu(color: skin.onCover),
                ],
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 84,
              child: PageView.builder(
                controller: _pages,
                pageSnapping: false,
                physics: const _DaySnap(),
                itemBuilder: (context, index) {
                  final monday = _origin.plus(7 * index);
                  return _StripWeek(
                    monday,
                    key: ValueKey(monday),
                    today: widget.today,
                    selected: widget.selected,
                    onSelect: widget.onSelect,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bırakılınca soldaki kenar bir günün başına oturur.
class _DaySnap extends ScrollPhysics {
  const _DaySnap({super.parent});

  @override
  _DaySnap applyTo(ScrollPhysics? ancestor) =>
      _DaySnap(parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final free = super.createBallisticSimulation(position, velocity);
    final day = position.viewportDimension / 7;
    if (day == 0) return free;
    final end = free?.x(double.infinity) ?? position.pixels;
    final target = math.max(
      position.minScrollExtent,
      (end / day).round() * day,
    );
    final tolerance = toleranceFor(position);
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}

class _StripWeek extends StatefulWidget {
  const _StripWeek(
    this.monday, {
    required this.today,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final Day monday;
  final Day today;
  final Day selected;
  final ValueChanged<Day> onSelect;

  @override
  State<_StripWeek> createState() => _StripWeekState();
}

class _StripWeekState extends State<_StripWeek> {
  late Stream<WeekView> _week = _open();

  Stream<WeekView> _open() => context.read<ItemRepository>().watchWeek(
    widget.monday,
    today: widget.today,
  );

  @override
  void didUpdateWidget(_StripWeek old) {
    super.didUpdateWidget(old);
    if (old.today != widget.today) _week = _open();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _week,
    // Veri gelene kadar günler çizgisiz görünür, şerit boşalmaz.
    builder: (context, snapshot) => Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: _DayTab(
              widget.monday.plus(i),
              progress: snapshot.data?.days[i].progress ?? const Progress(0, 0),
              isToday: widget.monday.plus(i) == widget.today,
              selected: widget.monday.plus(i) == widget.selected,
              onTap: () => widget.onSelect(widget.monday.plus(i)),
            ),
          ),
      ],
    ),
  );
}

/// Şeritte bir gün: adı, tarihi ve planı varsa ince ilerleme çizgisi. Sayılar
/// seçili günün sayfasında yazar.
class _DayTab extends StatelessWidget {
  const _DayTab(
    this.day, {
    required this.progress,
    required this.isToday,
    required this.selected,
    required this.onTap,
  });

  final Day day;
  final Progress progress;
  final bool isToday;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final soft = selected ? skin.print : skin.onCoverSoft;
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
        color: selected ? skin.paper : skin.cover,
        borderRadius: BorderRadius.vertical(top: Radius.circular(skin.corner)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                weekdayShort[day.weekday - 1],
                textScaler: TextScaler.noScaling,
                style: skin.text(13, color: soft, height: 1.2),
              ),
              Container(
                width: 36,
                margin: const EdgeInsets.symmetric(vertical: 4),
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
                    24,
                    color: isToday
                        ? skin.onSpark
                        : selected
                        ? skin.print
                        : skin.onCover,
                  ),
                ),
              ),
              SizedBox(
                width: 24,
                height: 4,
                child: progress.total == 0
                    ? null
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: ColoredBox(
                          color: soft.withValues(alpha: .35),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: progress.done / progress.total,
                            child: ColoredBox(color: soft),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
