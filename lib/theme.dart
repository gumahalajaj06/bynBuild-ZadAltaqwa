import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const emerald = Color(0xFF0F5C4D);
const deep = Color(0xFF0B4A3E);
const gold = Color(0xFFC9A24B);

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: emerald, brightness: b, secondary: gold);
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: b);
  return base.copyWith(
    scaffoldBackgroundColor: dark ? const Color(0xFF0E1513) : const Color(0xFFF7F5EF),
    textTheme: GoogleFonts.cairoTextTheme(base.textTheme),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w700, color: scheme.onSurface),
    ),
    cardTheme: CardTheme(
      elevation: 0,
      color: dark ? const Color(0xFF17211E) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}
