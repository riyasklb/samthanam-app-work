import 'package:flutter/material.dart';

/// The colours of Samadhanam. Three of them carry meaning: blue is the person
/// holding the phone, amber is the other person, green is what they share.
abstract final class Tones {
  static const ground = Color(0xFFF3F7F8);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF15302B);
  static const inkSoft = Color(0xFF3F5751);
  static const inkQuiet = Color(0xFF4C635E);
  static const line = Color(0xFFD3DEDD);
  static const you = Color(0xFF3E86C8);
  static const youText = Color(0xFF1F598F);
  static const youTint = Color(0xFFE1EEF9);
  static const them = Color(0xFFE3A32E);
  static const themText = Color(0xFF7A5205);
  static const shared = Color(0xFF2C9471);
  static const sharedText = Color(0xFF17644C);
  static const sharedTint = Color(0xFFDCF1E7);
  static const deep = Color(0xFF164F40);

  /// On the water, which is dark, the same three meanings glow.
  static const youGlow = Color(0xFF8CC6F5);
  static const themGlow = Color(0xFFF6C566);
  static const sharedGlow = Color(0xFF93ECC8);
  static const onWater = Color(0xFFFFFFFF);
  static const onWaterSoft = Color(0xFFD5EBE3);
  static const onWaterCare = Color(0xFFFFD9A0);

  /// For things that need care. Warm, never alarming.
  static const care = Color(0xFF8A3A20);
}

ThemeData appTheme({required bool malayalam}) {
  final family = malayalam ? 'Anek Malayalam' : 'Anek Latin';
  final fallback = [malayalam ? 'Anek Latin' : 'Anek Malayalam'];
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: family,
    fontFamilyFallback: fallback,
    scaffoldBackgroundColor: Tones.ground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Tones.deep,
      primary: Tones.deep,
      onPrimary: Tones.surface,
      surface: Tones.ground,
      onSurface: Tones.ink,
      error: Tones.care,
    ),
  );
  TextStyle style(double size, double height, [FontWeight? weight]) =>
      TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback,
        fontSize: size,
        height: height,
        fontWeight: weight ?? FontWeight.w400,
        color: Tones.ink,
        letterSpacing: 0,
      );
  final button = style(20, 1.3, FontWeight.w600);
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineLarge: style(38, 1.2, FontWeight.w600),
      headlineMedium: style(34, 1.25, FontWeight.w600),
      titleMedium: style(18, 1.35, FontWeight.w600),
      bodyLarge: style(18, 1.5),
      bodyMedium: style(17, 1.45),
      bodySmall: style(15, 1.4),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(64),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        textStyle: button,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Tones.deep,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        textStyle: style(17, 1.3, FontWeight.w600),
      ),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Tones.deep,
      selectionColor: Color(0x553E86C8),
      selectionHandleColor: Tones.deep,
    ),
  );
}
