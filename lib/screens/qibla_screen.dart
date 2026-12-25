import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../models/city.dart';
import '../services/app_state.dart';
import '../services/prayer_service.dart';

class QiblaScreen extends StatefulWidget {
  final AppState appState;

  const QiblaScreen({super.key, required this.appState});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double _deviceHeading = 0;

  void _showCityPicker() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          builder: (_, controller) {
            return ListView.builder(
              controller: controller,
              itemCount: IslamicCity.presets.length,
              itemBuilder: (_, i) {
                final city = IslamicCity.presets[i];
                final selected = city.id == widget.appState.city.id;
                return ListTile(
                  leading: Icon(
                    Icons.location_on_rounded,
                    color: selected ? AppColors.emerald : null,
                  ),
                  title: Text(city.nameAr),
                  subtitle: Text(city.countryAr),
                  trailing: selected
                      ? const Icon(Icons.check_circle_rounded,
                          color: AppColors.emerald)
                      : null,
                  onTap: () {
                    widget.appState.setCity(city);
                    Navigator.pop(ctx);
                    setState(() {});
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  String _cardinalDirectionAr(double deg) {
    if (deg >= 337.5 || deg < 22.5) return 'شمال';
    if (deg < 67.5) return 'شمال شرق';
    if (deg < 112.5) return 'شرق';
    if (deg < 157.5) return 'جنوب شرق';
    if (deg < 202.5) return 'جنوب';
    if (deg < 247.5) return 'جنوب غرب';
    if (deg < 292.5) return 'غرب';
    return 'شمال غرب';
  }

  @override
  Widget build(BuildContext context) {
    final city = widget.appState.city;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bearing = PrayerService.qiblaBearingDegrees(
      city.latitude,
      city.longitude,
    );
    final distanceKm = PrayerService.distanceToKaabaKm(
      city.latitude,
      city.longitude,
    );
    final diff = ((bearing - _deviceHeading + 540) % 360) - 180;
    final isAligned = diff.abs() <= 5;

    return Scaffold(
      appBar: AppBar(
        title: const Text('اتجاه القبلة'),
        actions: [
          IconButton(
            tooltip: 'تغيير المدينة',
            icon: const Icon(Icons.location_city_rounded),
            onPressed: _showCityPicker,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.emeraldDark
                          : AppColors.emeraldSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.location_on_rounded,
                      color: isDark ? AppColors.goldLight : AppColors.emerald,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${city.nameAr}، ${city.countryAr}',
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          'المسافة إلى الكعبة: ${toArabicDigits(distanceKm.round())} كم',
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _showCityPicker,
                    child: const Text('تغيير'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Status badge
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: isAligned
                    ? AppColors.emerald
                    : (isDark ? AppColors.surfaceDark : AppColors.goldSoft),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isAligned ? AppColors.goldLight : AppColors.gold,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isAligned
                        ? Icons.check_circle_rounded
                        : Icons.explore_rounded,
                    size: 18,
                    color: isAligned
                        ? AppColors.goldLight
                        : (isDark
                            ? AppColors.goldLight
                            : const Color(0xFF7D5D14)),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isAligned
                        ? 'أنت متجه الآن نحو القبلة تماماً'
                        : 'زاوية القبلة: ${toArabicDigits(bearing.toStringAsFixed(1))}° (${_cardinalDirectionAr(bearing)})',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: isAligned
                          ? Colors.white
                          : (isDark
                              ? AppColors.goldLight
                              : const Color(0xFF7D5D14)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),

          // Compass dial
          Center(
            child: SizedBox(
              width: 280,
              height: 280,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Transform.rotate(
                    angle: -_deviceHeading * math.pi / 180.0,
                    child: CustomPaint(
                      size: const Size(280, 280),
                      painter: _CompassDialPainter(
                        qiblaBearingDeg: bearing,
                        isDark: isDark,
                        isAligned: isAligned,
                      ),
                    ),
                  ),
                  // Fixed top indicator notch
                  Positioned(
                    top: 0,
                    child: Icon(
                      Icons.arrow_drop_down_rounded,
                      size: 32,
                      color: isAligned ? AppColors.emerald : AppColors.gold,
                    ),
                  ),
                  // Center emblem
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isAligned
                          ? AppColors.emerald
                          : (isDark
                              ? AppColors.surfaceDark
                              : AppColors.cream),
                      border: Border.all(
                        color: AppColors.gold,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.mosque_rounded,
                      color: isAligned ? AppColors.goldLight : AppColors.gold,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),

          // Interactive heading simulator (for emulator/web/testing)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'محاكاة اتجاه الهاتف',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '${toArabicDigits(_deviceHeading.round())}°',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Slider(
                    value: _deviceHeading,
                    min: 0,
                    max: 360,
                    divisions: 360,
                    activeColor:
                        isDark ? AppColors.goldLight : AppColors.emerald,
                    onChanged: (v) => setState(() => _deviceHeading = v),
                  ),
                  Text(
                    'حرّك المؤشر لمطابقة اتجاه الشمال في البوصلة. على الهاتف الحقيقي يمكن ربطها بحساس البوصلة (flutter_compass) و GPS مباشرةً.',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompassDialPainter extends CustomPainter {
  final double qiblaBearingDeg;
  final bool isDark;
  final bool isAligned;

  _CompassDialPainter({
    required this.qiblaBearingDeg,
    required this.isDark,
    required this.isAligned,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 14;

    // Outer background disc
    final bgPaint = Paint()
      ..color = isDark ? AppColors.surfaceDark : Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    // Outer gold border
    final ringPaint = Paint()
      ..color = isAligned ? AppColors.emerald : AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, ringPaint);

    // Inner subtle ring
    final innerRing = Paint()
      ..color = (isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius - 26, innerRing);

    // Degree ticks
    for (int i = 0; i < 360; i += 10) {
      final isMajor = i % 90 == 0;
      final isMed = i % 30 == 0;
      final angle = (i - 90) * math.pi / 180.0;
      final outer = Offset(
        center.dx + (radius - 4) * math.cos(angle),
        center.dy + (radius - 4) * math.sin(angle),
      );
      final inner = Offset(
        center.dx +
            (radius - (isMajor ? 16 : (isMed ? 11 : 7))) * math.cos(angle),
        center.dy +
            (radius - (isMajor ? 16 : (isMed ? 11 : 7))) * math.sin(angle),
      );
      final tickPaint = Paint()
        ..color = isMajor
            ? AppColors.gold
            : (isDark ? Colors.white38 : Colors.black26)
        ..strokeWidth = isMajor ? 2.4 : 1.1;
      canvas.drawLine(inner, outer, tickPaint);
    }

    // Cardinal Arabic labels
    const labels = [
      (0.0, 'ش'),
      (90.0, 'ق'),
      (180.0, 'ج'),
      (270.0, 'غ'),
    ];
    for (final (deg, text) in labels) {
      final angle = (deg - 90) * math.pi / 180.0;
      final pos = Offset(
        center.dx + (radius - 38) * math.cos(angle),
        center.dy + (radius - 38) * math.sin(angle),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: deg == 0
                ? Colors.redAccent
                : (isDark ? AppColors.textPrimaryDark : AppColors.emeraldDark),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    // Qibla needle
    final qiblaAngle = (qiblaBearingDeg - 90) * math.pi / 180.0;
    final tip = Offset(
      center.dx + (radius - 18) * math.cos(qiblaAngle),
      center.dy + (radius - 18) * math.sin(qiblaAngle),
    );
    final left = Offset(
      center.dx + 12 * math.cos(qiblaAngle + math.pi / 2),
      center.dy + 12 * math.sin(qiblaAngle + math.pi / 2),
    );
    final right = Offset(
      center.dx + 12 * math.cos(qiblaAngle - math.pi / 2),
      center.dy + 12 * math.sin(qiblaAngle - math.pi / 2),
    );

    final needlePath = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(right.dx, right.dy)
      ..close();

    canvas.drawPath(
      needlePath,
      Paint()..color = isAligned ? AppColors.emerald : AppColors.gold,
    );

    // Kaaba marker dot at tip
    canvas.drawCircle(
      tip,
      9,
      Paint()..color = isDark ? AppColors.goldLight : AppColors.emeraldDark,
    );
    canvas.drawCircle(
      tip,
      5,
      Paint()..color = AppColors.gold,
    );
  }

  @override
  bool shouldRepaint(covariant _CompassDialPainter oldDelegate) =>
      oldDelegate.qiblaBearingDeg != qiblaBearingDeg ||
      oldDelegate.isDark != isDark ||
      oldDelegate.isAligned != isAligned;
}
