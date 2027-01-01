import 'package:material_ui/material_ui.dart';

import 'icons.dart';

import '../domain/models.dart';
import '../l10n/strings.dart';

typedef P = PhosphorIconsBold;
typedef F = PhosphorIconsFill;
typedef I = PhosphorIconsRegular;

abstract final class Palette {
  static const lime = Color(0xffc2fc58),
      ink = Color(0xff111318),
      purple = Color(0xff8C63FE),
      pink = Color(0xffff6090),
      gold = Color(0xffffbe47),
      aqua = Color(0xff58ebd5);
}

ThemeData playTheme({required bool dark, required bool ar}) {
  final bg = Color(dark ? 0xff0d0e14 : 0xfff8f9fc);
  final card = Color(dark ? 0xff1b1c26 : 0xffffffff);
  final ink = dark ? Colors.white : Palette.ink;
  final accent = dark ? Palette.lime : const Color(0xff6738dc);
  final line = Color(dark ? 0xff30323f : 0xffe6e7ef);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: Palette.purple,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        surface: bg,
        onSurface: ink,
        primary: accent,
        onPrimary: dark ? Palette.ink : Colors.white,
        surfaceContainer: card,
        onSurfaceVariant: Color(dark ? 0xffacafc0 : 0xff66697d),
        outlineVariant: line,
        error: Color(dark ? 0xffff94ad : 0xffbd1644),
      );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(17),
    borderSide: BorderSide(color: line),
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    fontFamily: ar ? 'Alexandria' : 'Outfit',
    fontFamilyFallback: const ['Outfit', 'Alexandria'],
    splashFactory: InkRipple.splashFactory,
    appBarTheme: AppBarThemeData(
      backgroundColor: bg,
      foregroundColor: ink,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 4,
      titleTextStyle: TextStyle(
        fontFamily: ar ? 'Alexandria' : 'Outfit',
        fontWeight: FontWeight.w700,
        fontSize: 21,
        color: ink,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: bg,
      showDragHandle: true,
      dragHandleColor: scheme.onSurfaceVariant,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
    ),
    dividerColor: line,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(50, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: TextStyle(
          fontFamily: ar ? 'Alexandria' : 'Outfit',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: card,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(width: 1.5, color: accent),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
    ),
  );
}

extension PlayContext on BuildContext {
  Strings get l => Strings.of(this);
  String get lang => l.localeName;
  bool get ar => lang == 'ar';
  bool get rtl => Directionality.of(this) == TextDirection.rtl;

  /// Letters in these scripts join, so spacing them breaks words.
  bool get joined => const {'ar', 'ur', 'hi', 'bn'}.contains(lang);
  ColorScheme get colors => Theme.of(this).colorScheme;
  bool get dark => colors.brightness == Brightness.dark;
  Color get muted => colors.onSurfaceVariant;
  Color get ink => colors.onSurface;
  Color get accent => colors.primary;
  Color get card => colors.surfaceContainer;
  Color get line => colors.outlineVariant;
  TextStyle heading([double size = 25]) => TextStyle(
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: 1.2,
    letterSpacing: joined ? 0 : -.7,
  );
  String explain(Problem? problem) => switch (problem) {
    Problem.offline => l.offline,
    Problem.invalid => l.invalid,
    Problem.credentials => l.credentials,
    Problem.invalidCode => l.invalidCode,
    Problem.verificationExpired => l.verificationExpired,
    Problem.registrationConflict => l.registrationConflict,
    Problem.badPhone => l.badPhone,
    Problem.mailUnavailable => l.mailUnavailable,
    Problem.expired => l.expired,
    Problem.forbidden => l.forbidden,
    Problem.missing => l.missing,
    Problem.limit => l.limit,
    Problem.timeout => l.timeout,
    Problem.conflict => l.conflict,
    Problem.unsupported => l.unsupported,
    Problem.storage => l.storage,
    _ => l.server,
  };
  String challengeName(Challenge c) => switch (c.type) {
    'daily' => l.daily,
    'weekly' => l.weekly,
    'sprint' => l.sprint,
    'friend' => l.friend,
    _ => c.label,
  };
  void notify(String text) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 3)),
      );
  }

  Future<T?> pushPage<T>(Widget page) =>
      Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => page));
}
