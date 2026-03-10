import 'package:flutter/material.dart';

// ── Core palette ──────────────────────────────
const kBg         = Color(0xFF0F1117);
const kCard       = Color(0xFF181920);
const kCardBorder = Color(0xFF22232E);

// Coral → orange (primary accent)
const kCoral  = Color(0xFFFF6348);
const kOrange = Color(0xFFFF9F43);

// Secondary accents
const kTeal   = Color(0xFF48C9FF);
const kViolet = Color(0xFFA78BFA);

// Status
const kGreen = Color(0xFF2ECC71);
const kRed   = Color(0xFFFF3B5C);

// Primary gradient — coral → orange
const kHeroGradient = LinearGradient(
  colors: [kCoral, kOrange],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Category colours cycling per item index
const List<Color> kCatColors = [kCoral, kTeal, kViolet, kOrange];

// Icon helpers — reused across screens
IconData iconFor(String title) {
  final t = title.toLowerCase();
  if (t.contains('grocer') || t.contains('food'))    return Icons.shopping_cart_rounded;
  if (t.contains('electric') || t.contains('bill'))  return Icons.bolt_rounded;
  if (t.contains('coffee') || t.contains('cafe'))    return Icons.coffee_rounded;
  if (t.contains('rent') || t.contains('house'))     return Icons.home_rounded;
  if (t.contains('transport') || t.contains('grab')) return Icons.directions_car_rounded;
  return Icons.receipt_rounded;
}

ThemeData buildAppTheme() => ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: kBg,
      colorScheme: const ColorScheme.dark(
        primary: kCoral,
        secondary: kTeal,
        surface: kCard,
        background: kBg,
      ),
      useMaterial3: true,
    );