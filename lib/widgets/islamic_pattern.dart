import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Subtle 8-point Islamic star geometric pattern painted on hero banners.
class IslamicPatternBackground extends StatelessWidget {
  final Widget child;
  final Color? startColor;
  final Color? endColor;
  final Color patternColor;
  final BorderRadius? borderRadius;

  const IslamicPatternBackground({
    super.key,
    required this.child,
    this.startColor,
    this.endColor,
    this.patternColor = const Color(0x18E5C97B),
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(24);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            startColor ?? const Color(0xFF0F5132),
            endColor ?? const Color(0xFF08311F),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F5132).withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: CustomPaint(
          painter: _IslamicStarPainter(color: patternColor),
          child: child,
        ),
      ),
    );
  }
}

class _IslamicStarPainter extends CustomPainter {
  final Color color;

  _IslamicStarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    const spacing = 56.0;
    const radius = 20.0;

    for (double y = -spacing / 2; y < size.height + spacing; y += spacing) {
      for (double x = -spacing / 2; x < size.width + spacing; x += spacing) {
        _drawEightPointStar(canvas, Offset(x, y), radius, paint);
      }
    }
  }

  void _drawEightPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final inner = radius * 0.48;
    final path = Path();
    for (int i = 0; i < 16; i++) {
      final angle = (math.pi / 8) * i;
      final r = i.isEven ? radius : inner;
      final pt = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(center, radius * 0.22, paint);
  }

  @override
  bool shouldRepaint(covariant _IslamicStarPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Decorative gold section ornament divider.
class GoldOrnamentDivider extends StatelessWidget {
  const GoldOrnamentDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: const Color(0xFFC89D3C).withValues(alpha: 0.35),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: const Color(0xFFC89D3C).withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: const Color(0xFFC89D3C).withValues(alpha: 0.35),
          ),
        ),
      ],
    );
  }
}
