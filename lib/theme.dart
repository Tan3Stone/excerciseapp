import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'catalog.dart';
import 'l10n.dart';

const paper = Color(0xFFF6F5EF);
const card = Color(0xFFFFFEFA);
const ink = Color(0xFF222B24);
const muted = Color(0xFF58645B);
const pine = Color(0xFF234438);
const lime = Color(0xFFDDEC9D);
const line = Color(0xFFDFE3D9);
const mist = Color(0xFFE9EFE5);

const trainingSystemBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: paper,
  systemNavigationBarIconBrightness: Brightness.dark,
);

final trainingTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: pine).copyWith(
    primary: pine,
    onPrimary: Colors.white,
    primaryContainer: mist,
    onPrimaryContainer: ink,
    surface: card,
    onSurface: ink,
    onSurfaceVariant: muted,
    outline: muted,
    outlineVariant: line,
  ),
  scaffoldBackgroundColor: paper,
  dividerColor: line,
  appBarTheme: const AppBarTheme(
    centerTitle: false,
    backgroundColor: paper,
    foregroundColor: ink,
    surfaceTintColor: Colors.transparent,
    toolbarHeight: 62,
    titleTextStyle: TextStyle(
      color: ink,
      fontSize: 19,
      fontWeight: FontWeight.w700,
    ),
    systemOverlayStyle: trainingSystemBars,
  ),
  navigationBarTheme: const NavigationBarThemeData(
    height: 66,
    backgroundColor: card,
    surfaceTintColor: Colors.transparent,
    indicatorColor: mist,
    labelTextStyle: WidgetStatePropertyAll(
      TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    isDense: true,
    fillColor: card,
    filled: true,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: line),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
  ),
  textTheme: const TextTheme(
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
    headlineMedium: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
    titleLarge: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    bodyLarge: TextStyle(fontSize: 16, height: 1.55),
    bodyMedium: TextStyle(fontSize: 14, height: 1.45),
  ),
);

IconData familyIcon(ExerciseFamily family) => switch (family) {
      ExerciseFamily.push => Icons.arrow_forward_rounded,
      ExerciseFamily.squat => Icons.arrow_downward_rounded,
      ExerciseFamily.pull => Icons.vertical_align_top_rounded,
      ExerciseFamily.leg => Icons.north_east_rounded,
      ExerciseFamily.bridge => Icons.architecture_rounded,
      ExerciseFamily.handstand => Icons.swap_vert_rounded,
    };

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          color: pine,
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        child: SizedBox.square(
          dimension: 34,
          child: CustomPaint(painter: _MarkPainter()),
        ),
      );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = lime
      ..strokeWidth = 2.7
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < 3; index++) {
      final left = 9.0 + index * 5.3;
      canvas.drawLine(Offset(left, 22.5), Offset(left + 5.4, 11.5), stroke);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => false;
}

class ScreenWidth extends StatelessWidget {
  const ScreenWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: child,
          ),
        ),
      );
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.highlighted = false,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool highlighted;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Material(
        color: highlighted ? pine : card,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: highlighted ? pine : line),
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      );
}

class FamilyIcon extends StatelessWidget {
  const FamilyIcon(this.family, {super.key, this.highlighted = false});

  final ExerciseFamily family;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: highlighted ? lime : mist,
          borderRadius: BorderRadius.circular(12),
        ),
        child: SizedBox.square(
          dimension: 40,
          child: Icon(familyIcon(family), size: 23, color: pine),
        ),
      );
}

String dayLabel(DateTime day) => const L(AppLanguage.zh).dayLabel(day);
