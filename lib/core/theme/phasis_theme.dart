import 'dart:ui';
import 'package:flutter/material.dart';

class PhasisColors {
  // Warm orangish-peach + pink palette
  static const blush = Color(0xFFF7A6C1);
  static const blushDeep = Color(0xFFE96B96);
  static const orange = Color(0xFFFF9B73);
  static const peach = Color(0xFFFFC7AD);
  static const lavender = Color(0xFFF3CFE3);
  static const cream = Color(0xFFFFF8F3);
  static const berry = Color(0xFFC24D6E);

  static const lightInk = Color(0xFF2E1E24);
  static const lightMuted = Color(0xFF7A5F68);
  static const navPillLight = Color(0xFF2C1D24);
}

class PhasisTheme {
  static const displayFont = 'Comfortaa';
  static const bodyFont = 'Nunito';

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: bodyFont,
      colorScheme: ColorScheme.fromSeed(
        seedColor: PhasisColors.berry,
        brightness: Brightness.light,
        primary: PhasisColors.berry,
        secondary: PhasisColors.orange,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: PhasisColors.cream,
    );

    final textTheme = base.textTheme
        .apply(
          fontFamily: bodyFont,
          bodyColor: PhasisColors.lightInk,
          displayColor: PhasisColors.lightInk,
        )
        .copyWith(
          displayLarge: const TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
            color: PhasisColors.lightInk,
          ),
          displayMedium: const TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: PhasisColors.lightInk,
          ),
          headlineLarge: const TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: PhasisColors.lightInk,
          ),
          headlineMedium: const TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
            color: PhasisColors.lightInk,
          ),
          titleLarge: const TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            color: PhasisColors.lightInk,
          ),
        );

    return base.copyWith(
      textTheme: textTheme,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
          elevation: 2,
          shadowColor: PhasisColors.berry.withValues(alpha: 0.28),
          surfaceTintColor: PhasisColors.peach,
          shape: StadiumBorder(
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.42),
              width: 1.0,
            ),
          ),
          overlayColor: Colors.white.withValues(alpha: 0.18),
          textStyle: const TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          backgroundColor: Colors.white.withValues(alpha: 0.56),
          foregroundColor: PhasisColors.berry,
          elevation: 0,
          shape: StadiumBorder(
            side: BorderSide(
              color: PhasisColors.berry.withValues(alpha: 0.22),
              width: 1.1,
            ),
          ),
          overlayColor: PhasisColors.blush.withValues(alpha: 0.22),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PhasisColors.berry,
          shape: const StadiumBorder(),
          overlayColor: PhasisColors.blush.withValues(alpha: 0.18),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return Colors.white.withValues(alpha: 0.95);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PhasisColors.berry;
          }
          return PhasisColors.blush.withValues(alpha: 0.34);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white.withValues(alpha: 0.45);
          }
          return PhasisColors.berry.withValues(alpha: 0.16);
        }),
        trackOutlineWidth: const WidgetStatePropertyAll(1.0),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: const StadiumBorder(),
        showCheckmark: false,
        backgroundColor: Colors.white.withValues(alpha: 0.78),
        selectedColor: PhasisColors.berry,
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        labelStyle: const TextStyle(
          fontFamily: bodyFont,
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
          letterSpacing: -0.1,
          color: PhasisColors.lightInk,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: bodyFont,
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
          letterSpacing: -0.1,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.5),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
          side: BorderSide.none,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.68),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.85)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.85)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.white.withValues(alpha: 0.94),
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: PhasisColors.berry.withValues(alpha: 0.16),
            width: 1,
          ),
        ),
        contentTextStyle: const TextStyle(
          fontFamily: bodyFont,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: PhasisColors.lightInk,
        ),
      ),
    );
  }
}

/// Reusable liquid-glass surface with crisp glossy bevel rim and warm shadows.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;
  final Color? tint;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.borderRadius = 32,
    this.blur = 30,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          // Soft warm peach-orange diffused elevation
          BoxShadow(
            color: PhasisColors.orange.withValues(alpha: 0.14),
            blurRadius: 38,
            spreadRadius: -4,
            offset: const Offset(0, 18),
          ),
          // Soft blush ambient lift
          BoxShadow(
            color: PhasisColors.blush.withValues(alpha: 0.14),
            blurRadius: 22,
            spreadRadius: -2,
            offset: const Offset(0, 8),
          ),
          // Crisp top-left glossy highlight
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.85),
            blurRadius: 10,
            offset: const Offset(-2, -2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: tint != null
                    ? [
                        tint!.withValues(alpha: 0.36),
                        tint!.withValues(alpha: 0.16),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.48),
                        const Color(0xFFFFF4EE).withValues(alpha: 0.30),
                      ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.88),
                width: 1.4,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Cute minimalist pastel doodle cluster (sparkle stars & tiny hearts).
class PhasisDoodle extends StatelessWidget {
  final double size;
  final Color? color;
  const PhasisDoodle({super.key, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _DoodlePainter(
            color: color ?? PhasisColors.blushDeep.withValues(alpha: 0.65),
          ),
        ),
      ),
    );
  }
}

class _DoodlePainter extends CustomPainter {
  final Color color;
  _DoodlePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    void drawStar(Offset c, double r) {
      final path = Path()
        ..moveTo(c.dx, c.dy - r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
        ..close();
      canvas.drawPath(path, p);
    }

    // Main 4-point sparkle
    drawStar(Offset(w * 0.42, h * 0.46), w * 0.34);
    // Tiny accent sparkle
    drawStar(Offset(w * 0.80, h * 0.24), w * 0.16);
    // Cute dot
    canvas.drawCircle(Offset(w * 0.78, h * 0.74), w * 0.08, p);
  }

  @override
  bool shouldRepaint(covariant _DoodlePainter old) => old.color != color;
}

/// Warm orangish-pink ambient background shared across all screens.
class PhasisAmbientBackground extends StatelessWidget {
  const PhasisAmbientBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(color: PhasisColors.cream),
          ),
          Positioned(
            top: -120,
            right: -90,
            child: Container(
              width: 390,
              height: 390,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    PhasisColors.orange.withValues(alpha: 0.52),
                    PhasisColors.orange.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            left: -100,
            child: Container(
              width: 420,
              height: 420,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    PhasisColors.blush.withValues(alpha: 0.65),
                    PhasisColors.blush.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 220,
            left: 90,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    PhasisColors.peach.withValues(alpha: 0.55),
                    PhasisColors.peach.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
