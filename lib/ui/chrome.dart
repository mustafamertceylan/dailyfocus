import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/skin.dart';
import '../features/settings_screen.dart';
import '../features/summary_screen.dart';

/// Durum çubuğu simgelerini üstteki zemine uydurur.
class StatusBar extends StatelessWidget {
  const StatusBar({required this.onCover, required this.child, super.key});

  final bool onCover;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final light = onCover || Skin.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: light ? Brightness.light : Brightness.dark,
        statusBarBrightness: light ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
      ),
      child: child,
    );
  }
}

/// `⋮`: yeni özellik buraya gelir, yeni düğme açılmaz (K4).
class MoreMenu extends StatelessWidget {
  const MoreMenu({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) => PopupMenuButton<WidgetBuilder>(
    tooltip: 'Menü',
    icon: Icon(Icons.more_vert, color: color ?? Skin.of(context).print),
    onSelected: (screen) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: screen)),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: (_) => const SummaryScreen(),
        child: const Text('Gün özeti'),
      ),
      PopupMenuItem(
        value: (_) => const SettingsScreen(),
        child: const Text('Ayarlar'),
      ),
    ],
  );
}

/// Üstten açılan sayfaların ortak çerçevesi: başlık, içerik, alt kapak.
class OverPage extends StatelessWidget {
  const OverPage({
    required this.title,
    required this.child,
    this.actions = const [],
    this.closeLabel = 'Tamam',
    super.key,
  });

  final String title;
  final Widget child;

  /// Ana düğmenin solunda duran ikincil eylemler.
  final List<(String, VoidCallback)> actions;
  final String closeLabel;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final button = skin.text(16, weight: FontWeight.w600);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(skin.corner),
    );
    return StatusBar(
      onCover: false,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: skin.paper,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          titleSpacing: 0,
          title: Text(title, style: skin.heading(20)),
        ),
        body: child,
        bottomNavigationBar: ColoredBox(
          color: skin.cover,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Row(
                children: [
                  for (final (label, action) in actions) ...[
                    Expanded(
                      child: TextButton(
                        onPressed: action,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 50),
                          foregroundColor: skin.onCover,
                          textStyle: button,
                          shape: shape,
                        ),
                        child: Text(label, textAlign: TextAlign.center),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 50),
                        backgroundColor: skin.onCover,
                        foregroundColor: skin.brightness == Brightness.dark
                            ? skin.coverDeep
                            : skin.cover,
                        textStyle: button,
                        shape: shape,
                      ),
                      child: Text(closeLabel),
                    ),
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
