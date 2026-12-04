import 'package:flutter/material.dart';

/// World-class Healthcare Executive & Luxury Wellness Design Tokens for Sehatku.
abstract final class SehatkuColors {
  // Primary Prestige Palette (Deep Emerald & Clinical Teal)
  static const Color deepForest = Color(0xFF0A3832);
  static const Color regalTeal = Color(0xFF0E5E55);
  static const Color primaryTeal = Color(0xFF117F73);
  static const Color vibrantEmerald = Color(0xFF18A696);
  static const Color mintGlow = Color(0xFF67D9CA);

  // Neutral & Architectural Surfaces
  static const Color canvasBg = Color(0xFFF3F7F6);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color subtleSurface = Color(0xFFF8FBFA);
  static const Color softTint = Color(0xFFE6F4F1);
  static const Color mistBorder = Color(0xFFE1ECE9);
  static const Color strongBorder = Color(0xFFCDE0DC);

  // Typography Ink Hierarchy
  static const Color inkPrimary = Color(0xFF0F2622);
  static const Color inkSecondary = Color(0xFF475E59);
  static const Color inkMuted = Color(0xFF788E89);
  static const Color inkSubtle = Color(0xFF9BAEAA);

  // Executive Accents
  static const Color champagneGold = Color(0xFFD99B26);
  static const Color goldSurface = Color(0xFFFFF6E3);
  static const Color coralAlert = Color(0xFFE55353);
  static const Color coralSurface = Color(0xFFFFEFEF);
  static const Color royalIndigo = Color(0xFF4F6BED);
  static const Color indigoSurface = Color(0xFFEEF2FF);
  static const Color skyCerulean = Color(0xFF2889C9);
  static const Color skySurface = Color(0xFFE6F4FC);
  static const Color amethyst = Color(0xFF845EC2);
  static const Color amethystSurface = Color(0xFFF3EEFA);

  // Premium Gradients
  static const LinearGradient executiveGradient = LinearGradient(
    colors: [Color(0xFF093A34), Color(0xFF0F6B60), Color(0xFF17998A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardHeroGradient = LinearGradient(
    colors: [Color(0xFF0C4A42), Color(0xFF137A6E), Color(0xFF1BA393)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient luxuryIdentityGradient = LinearGradient(
    colors: [Color(0xFF0B3F38), Color(0xFF126A5F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emergencyGradient = LinearGradient(
    colors: [Color(0xFFD9383A), Color(0xFFF25C54)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Soft Architectural Shadows
  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x0A0A3832),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x050A3832),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: Color(0x140A3832),
      blurRadius: 32,
      offset: Offset(0, 14),
    ),
    BoxShadow(
      color: Color(0x080A3832),
      blurRadius: 8,
      offset: Offset(0, 3),
    ),
  ];

  static List<BoxShadow> glowShadow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.28),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];
}

abstract final class SehatkuTheme {
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: SehatkuColors.primaryTeal,
      primary: SehatkuColors.primaryTeal,
      secondary: SehatkuColors.regalTeal,
      surface: SehatkuColors.cardSurface,
      error: SehatkuColors.coralAlert,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SehatkuColors.canvasBg,
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
          color: SehatkuColors.inkPrimary,
          height: 1.2,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          color: SehatkuColors.inkPrimary,
          height: 1.25,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: SehatkuColors.inkPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.1,
          color: SehatkuColors.inkPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 14,
          color: SehatkuColors.inkSecondary,
          height: 1.55,
        ),
        bodyMedium: TextStyle(
          fontSize: 13,
          color: SehatkuColors.inkSecondary,
          height: 1.5,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: SehatkuColors.mistBorder,
        thickness: 1,
        space: 24,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: SehatkuColors.deepForest,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}

/// Decorative glowing background mesh orb used inside hero banners.
class AmbientGlow extends StatelessWidget {
  const AmbientGlow({
    super.key,
    required this.size,
    this.color = Colors.white,
    this.opacity = 0.10,
  });

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable luxury surface card with refined hairline border & subtle shadow.
class ExecutiveCard extends StatelessWidget {
  const ExecutiveCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 20,
    this.color = Colors.white,
    this.borderColor = SehatkuColors.mistBorder,
    this.onTap,
    this.elevated = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color color;
  final Color borderColor;
  final VoidCallback? onTap;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: radius,
        border: Border.all(color: borderColor),
        boxShadow: elevated
            ? SehatkuColors.elevatedShadow
            : SehatkuColors.softShadow,
      ),
      child: child,
    );

    if (onTap == null) return box;

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: elevated
            ? SehatkuColors.elevatedShadow
            : SehatkuColors.softShadow,
      ),
      child: Material(
        color: color,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: SehatkuColors.primaryTeal.withValues(alpha: 0.06),
          highlightColor: SehatkuColors.primaryTeal.withValues(alpha: 0.03),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: borderColor),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
