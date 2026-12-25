import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../data/hadith_duas_data.dart';
import '../services/app_state.dart';
import '../services/hijri_service.dart';
import '../services/prayer_service.dart';
import '../widgets/islamic_pattern.dart';
import 'calendar_screen.dart';
import 'duas_screen.dart';
import 'prayer_times_screen.dart';
import 'quran_reader_screen.dart';
import 'zakat_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppState appState;
  final void Function(int tabIndex) onSelectTab;

  const HomeScreen({
    super.key,
    required this.appState,
    required this.onSelectTab,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.appState;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hijri = HijriService.fromGregorian(
      _now,
      offsetDays: state.hijriOffsetDays,
    );
    final todayPrayers = PrayerService.calculate(
      date: _now,
      city: state.city,
      method: state.calcMethod,
      hanafiAsr: state.hanafiAsr,
    );
    final nextInfo = PrayerService.nextPrayer(
      now: _now,
      city: state.city,
      method: state.calcMethod,
      hanafiAsr: state.hanafiAsr,
    );
    final hadith = HadithDuasData.hadithOfTheDay;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.mosque_rounded,
              color: isDark ? AppColors.goldLight : AppColors.emerald,
              size: 24,
            ),
            const SizedBox(width: 8),
            const Text('سكينة'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'الوضع النهاري' : 'الوضع الليلي',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_outlined,
            ),
            onPressed: state.toggleDarkMode,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Date & City Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hijri.formatLongAr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: isDark ? AppColors.goldLight : AppColors.emerald,
                      ),
                    ),
                    Text(
                      HijriService.formatGregorianAr(_now),
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PrayerTimesScreen(appState: state),
                  ),
                ),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.surfaceDark
                        : AppColors.emeraldSoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? AppColors.cardBorderDark
                          : AppColors.emerald.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 16,
                        color: isDark ? AppColors.goldLight : AppColors.emerald,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        state.city.nameAr,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color:
                              isDark ? AppColors.goldLight : AppColors.emerald,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Hero Prayer Countdown Card
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PrayerTimesScreen(appState: state),
              ),
            ),
            child: IslamicPatternBackground(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'الصلاة القادمة',
                            style: TextStyle(
                              color: AppColors.goldLight,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white70,
                          size: 15,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'صلاة ${nextInfo.next.nameAr}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'موعد الأذان: ${PrayerService.formatTimeAr(nextInfo.next.time)}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.goldLight.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'المتبقي',
                                style: TextStyle(
                                  color: AppColors.goldLight,
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                PrayerService.formatCountdown(
                                  nextInfo.remaining,
                                ),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: nextInfo.progress,
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.18),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.goldLight,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Compact prayer strip
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: todayPrayers.all
                          .where((p) => p.isObligatory)
                          .map((entry) {
                        final isNext = entry.key == nextInfo.next.key &&
                            nextInfo.next.time.day == _now.day;
                        return Column(
                          children: [
                            Text(
                              entry.nameAr,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isNext
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isNext
                                    ? AppColors.goldLight
                                    : Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              PrayerService.formatTimeAr(entry.time)
                                  .replaceAll(' ص', '')
                                  .replaceAll(' م', ''),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isNext
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isNext ? Colors.white : Colors.white70,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Continue reading Quran card
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => QuranReaderScreen(
                    appState: state,
                    surahNumber: state.lastRead.surahNumber,
                    initialAyah: state.lastRead.ayahNumber,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.emeraldDark
                            : AppColors.emeraldSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.menu_book_rounded,
                        color: isDark ? AppColors.goldLight : AppColors.emerald,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'متابعة القراءة',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.gold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'سورة ${state.lastRead.surahName}',
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            'الآية ${toArabicDigits(state.lastRead.ayahNumber)}',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: theme.textTheme.bodyMedium?.color,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Quick actions grid
          Text('الخدمات السريعة', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.88,
            children: [
              _QuickActionTile(
                icon: Icons.explore_rounded,
                label: 'القبلة',
                color: const Color(0xFF0F5132),
                onTap: () => widget.onSelectTab(3),
              ),
              _QuickActionTile(
                icon: Icons.volunteer_activism_rounded,
                label: 'الزكاة',
                color: const Color(0xFFB5892E),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ZakatScreen(appState: state),
                  ),
                ),
              ),
              _QuickActionTile(
                icon: Icons.calendar_month_rounded,
                label: 'الهجري',
                color: const Color(0xFF1F6E5D),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CalendarScreen(appState: state),
                  ),
                ),
              ),
              _QuickActionTile(
                icon: Icons.auto_awesome_rounded,
                label: 'الأدعية',
                color: const Color(0xFF6B5324),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DuasScreen(appState: state),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Daily Hadith card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.format_quote_rounded,
                        color: AppColors.gold,
                        size: 22,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'حديث اليوم',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: isDark
                              ? AppColors.goldLight
                              : AppColors.emerald,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.cardBorderDark
                              : AppColors.goldSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          hadith.topic,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.goldLight
                                : const Color(0xFF8A6719),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const GoldOrnamentDivider(),
                  const SizedBox(height: 12),
                  Text(
                    hadith.text,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 17,
                      height: 1.85,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      '${hadith.narrator} • ${hadith.source}',
                      style: theme.textTheme.labelSmall,
                      textAlign: TextAlign.center,
                    ),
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

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.28 : 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isDark ? AppColors.goldLight : color,
                  size: 22,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
