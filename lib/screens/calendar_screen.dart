import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../services/app_state.dart';
import '../services/hijri_service.dart';
import '../widgets/islamic_pattern.dart';

class CalendarScreen extends StatefulWidget {
  final AppState appState;

  const CalendarScreen({super.key, required this.appState});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late int _displayYear;
  late int _displayMonth;

  @override
  void initState() {
    super.initState();
    final today = HijriService.fromGregorian(
      DateTime.now(),
      offsetDays: widget.appState.hijriOffsetDays,
    );
    _displayYear = today.year;
    _displayMonth = today.month;
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayMonth += delta;
      if (_displayMonth > 12) {
        _displayMonth = 1;
        _displayYear++;
      } else if (_displayMonth < 1) {
        _displayMonth = 12;
        _displayYear--;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.appState;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final todayHijri = HijriService.fromGregorian(
      DateTime.now(),
      offsetDays: state.hijriOffsetDays,
    );
    final totalDays =
        HijriService.daysInHijriMonth(_displayYear, _displayMonth);
    final firstGregorian = HijriService.toGregorian(
      HijriDate(year: _displayYear, month: _displayMonth, day: 1),
      offsetDays: state.hijriOffsetDays,
    );
    // Align grid start to Saturday (weekday 6 -> index 0)
    final startOffset = (firstGregorian.weekday % 7 + 1) % 7;
    final monthEvents = HijriService.eventsForMonth(_displayMonth);

    return Scaffold(
      appBar: AppBar(title: const Text('التقويم الهجري')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          IslamicPatternBackground(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'اليوم: ${todayHijri.formatLongAr()}',
                    style: const TextStyle(
                      color: AppColors.goldLight,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    HijriService.formatGregorianAr(DateTime.now()),
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () => _changeMonth(-1),
                      ),
                      Text(
                        '${HijriService.monthNamesAr[_displayMonth - 1]} ${toArabicDigits(_displayYear)} هـ',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () => _changeMonth(1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Calendar Grid
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _DayHeader('س'),
                      _DayHeader('ح'),
                      _DayHeader('ن'),
                      _DayHeader('ث'),
                      _DayHeader('ر'),
                      _DayHeader('خ'),
                      _DayHeader('ج'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      childAspectRatio: 0.9,
                    ),
                    itemCount: startOffset + totalDays,
                    itemBuilder: (_, index) {
                      if (index < startOffset) {
                        return const SizedBox.shrink();
                      }
                      final hDay = index - startOffset + 1;
                      final gDate = HijriService.toGregorian(
                        HijriDate(
                          year: _displayYear,
                          month: _displayMonth,
                          day: hDay,
                        ),
                        offsetDays: state.hijriOffsetDays,
                      );
                      final isToday = _displayYear == todayHijri.year &&
                          _displayMonth == todayHijri.month &&
                          hDay == todayHijri.day;
                      final hasEvent = monthEvents.any((e) => e.day == hDay);

                      return Container(
                        decoration: BoxDecoration(
                          color: isToday
                              ? (isDark
                                  ? AppColors.gold
                                  : AppColors.emerald)
                              : (hasEvent
                                  ? (isDark
                                      ? AppColors.emeraldDark
                                      : AppColors.goldSoft)
                                  : Colors.transparent),
                          borderRadius: BorderRadius.circular(10),
                          border: hasEvent && !isToday
                              ? Border.all(
                                  color: AppColors.gold.withValues(alpha: 0.6),
                                )
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              toArabicDigits(hDay),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isToday || hasEvent
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isToday
                                    ? (isDark
                                        ? AppColors.emeraldDark
                                        : Colors.white)
                                    : null,
                              ),
                            ),
                            Text(
                              toArabicDigits(gDate.day),
                              style: TextStyle(
                                fontSize: 9,
                                color: isToday
                                    ? (isDark
                                        ? AppColors.emeraldDark
                                        : Colors.white70)
                                    : theme.textTheme.labelSmall?.color,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Hijri sighting adjustment
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تعديل رؤية الهلال',
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          'عدّل اليوم الهجري لمطابقة الرؤية المحلية',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        state.setHijriOffset(state.hijriOffsetDays - 1),
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  Text(
                    '${state.hijriOffsetDays > 0 ? '+' : ''}${toArabicDigits(state.hijriOffsetDays)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.gold,
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        state.setHijriOffset(state.hijriOffsetDays + 1),
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Islamic events list
          Text(
            'المناسبات الإسلامية في هذا الشهر',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (monthEvents.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'لا توجد مناسبات كبرى مسجلة في هذا الشهر.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else
            ...monthEvents.map(
              (ev) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.goldSoft,
                      child: Text(
                        toArabicDigits(ev.day),
                        style: const TextStyle(
                          color: AppColors.emeraldDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(ev.titleAr),
                    subtitle: Text(ev.descriptionAr),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  final String text;
  const _DayHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      child: Center(
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.gold,
              ),
        ),
      ),
    );
  }
}
