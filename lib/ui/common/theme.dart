import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final _textFont = GoogleFonts.notoSerifKrTextTheme();
final _displayFont = GoogleFonts.notoSansKrTextTheme();

final lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF5D4037), // Brown/Earth tone
    brightness: Brightness.light,
  ),
  textTheme: _textFont,
);

final darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF5D4037),
    brightness: Brightness.dark,
  ),
  textTheme: _textFont.apply(
    bodyColor: const Color(0xFFE0E0E0),
    displayColor: const Color(0xFFE0E0E0),
  ),
);

final sepiaTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF5D4037),
    brightness: Brightness.light,
  ).copyWith(
    surface: const Color(0xFFF4ECD8), // Sepia background
    onSurface: const Color(0xFF5D4037), // Dark text/Brown
    surfaceVariant: const Color(0xFFEFE0C5), // Slightly darker/warmer than surface
    onSurfaceVariant: const Color(0xFF4E342E),
    scaffoldBackgroundColor: const Color(0xFFF4ECD8),
  ),
  textTheme: _textFont.apply(
     bodyColor: const Color(0xFF433422),
     displayColor: const Color(0xFF433422),
  ),
);
