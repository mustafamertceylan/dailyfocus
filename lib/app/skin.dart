import 'package:flutter/material.dart';

/// Kullanıcının Ayarlar'dan seçtiği görünüm. [name] tercih olarak saklanır.
enum AppStyle { ajanda, odak, ritim }

/// Bir görünümün renkleri ve yazı tipleri. Ekranlar rengi yalnız buradan alır.
@immutable
class Skin extends ThemeExtension<Skin> {
  const Skin({
    required this.style,
    required this.brightness,
    required this.paper,
    required this.paperSoft,
    required this.rule,
    required this.margin,
    required this.print,
    required this.printSoft,
    required this.edge,
    required this.ink,
    required this.onInk,
    required this.inkSoft,
    required this.mark,
    required this.onMark,
    required this.late,
    required this.cover,
    required this.coverDeep,
    required this.onCover,
    required this.onCoverSoft,
    required this.bodyFont,
    required this.headingFont,
    this.headingWeight = FontWeight.w600,
    Color? title,
    Color? plate,
    Color? onPlate,
    Color? go,
    Color? onGo,
    this.bar = const Color(0x00000000),
    this.barDone = const Color(0x00000000),
  }) : title = title ?? ink,
       plate = plate ?? paper,
       onPlate = onPlate ?? print,
       go = go ?? ink,
       onGo = onGo ?? onInk;

  static Skin of(BuildContext context) => Theme.of(context).extension<Skin>()!;

  static Skin resolve(AppStyle style, Brightness brightness) =>
      switch ((style, brightness)) {
        (AppStyle.ajanda, Brightness.light) => _ajandaLight,
        (AppStyle.ajanda, Brightness.dark) => _ajandaDark,
        (AppStyle.odak, Brightness.light) => _odakLight,
        (AppStyle.odak, Brightness.dark) => _odakDark,
        (AppStyle.ritim, Brightness.light) => _ritimLight,
        (AppStyle.ritim, Brightness.dark) => _ritimDark,
      };

  final AppStyle style;
  final Brightness brightness;

  /// Zemin, seçili/ikincil zemin, satır çizgisi, kenar boşluğu çizgisi.
  final Color paper, paperSoft, rule, margin;

  /// Basılı metin, ikincil metin, boş kutu kenarı.
  final Color print, printSoft, edge;

  /// Kullanıcının yazdığı ve dokunduğu her şey.
  final Color ink, onInk, inkSoft;

  /// Bugün ve ilerleme vurgusu.
  final Color mark, onMark;

  final Color late;
  final Color cover, coverDeep, onCover, onCoverSoft;
  final String bodyFont, headingFont;
  final FontWeight headingWeight;

  /// Kullanıcının yazdığı başlık ve notlar.
  final Color title;

  /// Bugün'ün üst kısmındaki renkli alan ve içindeki ana düğme.
  final Color plate, onPlate, go, onGo;

  /// Ritim'in iş çubukları: kalan ve biten. Yalnız süs, sayısı yanında yazar.
  final Color bar, barDone;

  /// Küçük "bugün" işaretleri; koyu temada da parlaktır.
  Color get spark => switch (style) {
    AppStyle.ajanda => const Color(0xFFF6E27A),
    AppStyle.odak => const Color(0xFFFFC629),
    AppStyle.ritim => const Color(0xFFC8E35B),
  };
  Color get onSpark => switch (style) {
    AppStyle.ajanda => const Color(0xFF2B2500),
    AppStyle.odak => const Color(0xFF12292B),
    AppStyle.ritim => const Color(0xFF26300A),
  };

  /// Düğme ve kutuların köşesi: defter keskin, diğerleri yuvarlak.
  double get corner => switch (style) {
    AppStyle.ajanda => 4,
    AppStyle.odak => 12,
    AppStyle.ritim => 18,
  };

  /// "Bugün" işaretinin köşeleri.
  BorderRadius get sparkShape => switch (style) {
    AppStyle.ajanda => const BorderRadius.only(
      topLeft: Radius.circular(3),
      topRight: Radius.circular(8),
      bottomRight: Radius.circular(4),
      bottomLeft: Radius.circular(9),
    ),
    AppStyle.odak => BorderRadius.circular(8),
    AppStyle.ritim => BorderRadius.circular(16),
  };

  /// Defter çizgileri ve delikli köşe yalnız Ajanda'dadır.
  bool get isNotebook => style == AppStyle.ajanda;

  TextStyle heading(double size, {Color? color, double height = 1.15}) =>
      TextStyle(
        fontFamily: headingFont,
        fontWeight: headingWeight,
        fontSize: size,
        height: height,
        color: color ?? print,
      );

  TextStyle text(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w400,
    double height = 1.35,
  }) => TextStyle(
    fontFamily: bodyFont,
    fontWeight: weight,
    fontSize: size,
    height: height,
    color: color ?? print,
  );

  @override
  Skin copyWith() => this;

  @override
  Skin lerp(Skin? other, double t) => t < 0.5 || other == null ? this : other;
}

const _ajandaLight = Skin(
  style: AppStyle.ajanda,
  brightness: Brightness.light,
  paper: Color(0xFFF7F9F9),
  paperSoft: Color(0xFFECF0F0),
  rule: Color(0xFFC9D4D8),
  margin: Color(0xFFA9BCC6),
  print: Color(0xFF182023),
  printSoft: Color(0xFF4A565A),
  edge: Color(0xFF6F7C80),
  ink: Color(0xFF17466B),
  onInk: Color(0xFFFFFFFF),
  inkSoft: Color(0xFFD3E4F2),
  mark: Color(0xFFF6E27A),
  onMark: Color(0xFF2B2500),
  late: Color(0xFFB3261E),
  cover: Color(0xFF143A58),
  coverDeep: Color(0xFF0F2D45),
  onCover: Color(0xFFFFFFFF),
  onCoverSoft: Color(0xFFC5D8E6),
  bodyFont: 'PlexSans',
  headingFont: 'PlexCondensed',
);

const _ajandaDark = Skin(
  style: AppStyle.ajanda,
  brightness: Brightness.dark,
  paper: Color(0xFF172025),
  paperSoft: Color(0xFF222D33),
  rule: Color(0xFF33424A),
  margin: Color(0xFF4B606B),
  print: Color(0xFFE3E9EA),
  printSoft: Color(0xFFAFBCC0),
  edge: Color(0xFF87959A),
  ink: Color(0xFFA9D1F0),
  onInk: Color(0xFF06304E),
  inkSoft: Color(0xFF1F4A6B),
  mark: Color(0xFF665800),
  onMark: Color(0xFFFFF3B0),
  late: Color(0xFFF2B8B5),
  cover: Color(0xFF0A0F12),
  coverDeep: Color(0xFF05080A),
  onCover: Color(0xFFE3E9EA),
  onCoverSoft: Color(0xFFAFBCC0),
  bodyFont: 'PlexSans',
  headingFont: 'PlexCondensed',
);

const _odakLight = Skin(
  style: AppStyle.odak,
  brightness: Brightness.light,
  paper: Color(0xFFE6ECEB),
  paperSoft: Color(0xFFD6E0DF),
  rule: Color(0xFFC2CFCE),
  margin: Color(0x00000000),
  print: Color(0xFF12292B),
  printSoft: Color(0xFF456064),
  edge: Color(0xFF61797B),
  ink: Color(0xFF12292B),
  onInk: Color(0xFFFFFFFF),
  inkSoft: Color(0xFFFFE08A),
  mark: Color(0xFFFFC629),
  onMark: Color(0xFF12292B),
  late: Color(0xFFA92E1E),
  cover: Color(0xFF12292B),
  coverDeep: Color(0xFF0B1C1E),
  onCover: Color(0xFFFFFFFF),
  onCoverSoft: Color(0xFFC3D3D1),
  plate: Color(0xFFFFC629),
  onPlate: Color(0xFF12292B),
  go: Color(0xFF12292B),
  onGo: Color(0xFFFFFFFF),
  bodyFont: 'Barlow',
  headingFont: 'BarlowCondensed',
);

const _odakDark = Skin(
  style: AppStyle.odak,
  brightness: Brightness.dark,
  paper: Color(0xFF0F2224),
  paperSoft: Color(0xFF1B3335),
  rule: Color(0xFF2F4A4B),
  margin: Color(0x00000000),
  print: Color(0xFFE4EEEB),
  printSoft: Color(0xFFA3B8B6),
  edge: Color(0xFF7F9A98),
  ink: Color(0xFFE4EEEB),
  onInk: Color(0xFF0F2224),
  inkSoft: Color(0xFF5C4808),
  mark: Color(0xFF6B5200),
  onMark: Color(0xFFFFF3B0),
  late: Color(0xFFFF9C8A),
  cover: Color(0xFF071314),
  coverDeep: Color(0xFF030A0B),
  onCover: Color(0xFFE4EEEB),
  onCoverSoft: Color(0xFFA3B8B6),
  plate: Color(0xFFE0AC22),
  onPlate: Color(0xFF0B1C1E),
  go: Color(0xFF0F2224),
  onGo: Color(0xFFFFF6DC),
  bodyFont: 'Barlow',
  headingFont: 'BarlowCondensed',
);

const _ritimLight = Skin(
  style: AppStyle.ritim,
  brightness: Brightness.light,
  paper: Color(0xFFFFFAF9),
  paperSoft: Color(0xFFFBE6E6),
  rule: Color(0xFFEDD8D9),
  margin: Color(0x00000000),
  print: Color(0xFF2A0F17),
  printSoft: Color(0xFF6E4A54),
  edge: Color(0xFF9A6C77),
  ink: Color(0xFFA0153E),
  onInk: Color(0xFFFFFFFF),
  inkSoft: Color(0xFFFFC6CE),
  mark: Color(0xFFC8E35B),
  onMark: Color(0xFF26300A),
  late: Color(0xFFA63A00),
  cover: Color(0xFFA0153E),
  coverDeep: Color(0xFF7C1234),
  onCover: Color(0xFFFFFFFF),
  onCoverSoft: Color(0xFFFFD6DE),
  title: Color(0xFF2A0F17),
  plate: Color(0xFFA0153E),
  onPlate: Color(0xFFFFFFFF),
  bar: Color(0xFFC9567A),
  barDone: Color(0xFFC8E35B),
  bodyFont: 'Gabarito',
  headingFont: 'Gabarito',
  headingWeight: FontWeight.w800,
);

const _ritimDark = Skin(
  style: AppStyle.ritim,
  brightness: Brightness.dark,
  paper: Color(0xFF1A0D11),
  paperSoft: Color(0xFF29161C),
  rule: Color(0xFF43272F),
  margin: Color(0x00000000),
  print: Color(0xFFFCEBED),
  printSoft: Color(0xFFD3AFB7),
  edge: Color(0xFFA67C86),
  ink: Color(0xFFFF93A9),
  onInk: Color(0xFF3D0518),
  inkSoft: Color(0xFF5A2233),
  mark: Color(0xFF55661A),
  onMark: Color(0xFFF2FAD0),
  late: Color(0xFFFFB98C),
  cover: Color(0xFF5E0D27),
  coverDeep: Color(0xFF3F0819),
  onCover: Color(0xFFFCEBED),
  onCoverSoft: Color(0xFFFFCBD5),
  title: Color(0xFFFCEBED),
  plate: Color(0xFF7C1234),
  onPlate: Color(0xFFFFFFFF),
  bar: Color(0xFFB14C6C),
  barDone: Color(0xFFC8E35B),
  bodyFont: 'Gabarito',
  headingFont: 'Gabarito',
  headingWeight: FontWeight.w800,
);

ThemeData buildTheme(Skin skin) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: skin.ink,
        brightness: skin.brightness,
      ).copyWith(
        primary: skin.ink,
        onPrimary: skin.onInk,
        surface: skin.paper,
        onSurface: skin.print,
        onSurfaceVariant: skin.printSoft,
        outline: skin.edge,
        error: skin.late,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: skin.bodyFont,
    scaffoldBackgroundColor: skin.paper,
    extensions: [skin],
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: skin.ink,
      selectionHandleColor: skin.ink,
      selectionColor: skin.ink.withValues(alpha: 0.3),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: skin.print,
      contentTextStyle: skin.text(15, color: skin.paper),
      actionTextColor: skin.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: skin.paper,
      surfaceTintColor: Colors.transparent,
      textStyle: skin.text(16),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: skin.print, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}
