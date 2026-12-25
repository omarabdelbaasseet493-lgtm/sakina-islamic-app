import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../models/city.dart';
import '../services/app_state.dart';
import '../services/hijri_service.dart';
import '../services/prayer_service.dart';
import '../widgets/islamic_pattern.dart';

class PrayerTimesScreen extends StatefulWidget {
  final AppState appState;

  const PrayerTimesScreen({super.key, required this.appState});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  DateTime _selectedDate = DateTime.now();

  IconData _iconForPrayer(String key) {
    switch (key) {
      case 'fajr':
        return Icons.nights_stay_outlined;
      case 'sunrise':
        return Icons.wb_twilight_rounded;
      case 'dhuhr':
        return Icons.wb_sunny_rounded;
      case 'asr':
        return Icons.sunny_snowing;
      case 'maghrib':
        return Icons.nights_stay_rounded;
      case 'isha':
        return Icons.bedtime_rounded;
      default:
        return Icons.access_time_rounded;
    }
  }

  void _showCityPicker() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    'اختر المدينة',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    controller: controller,
                    itemCount: IslamicCity.presets.length,
                    itemBuilder: (_, i) {
                      final city = IslamicCity.presets[i];
                      final selected = city.id == widget.appState.city.id;
                      return ListTile(
                        leading: Icon(
                          Icons.location_on_rounded,
                          color: selected
                              ? AppColors.emerald
                              : Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                        title: Text(city.nameAr),
                        subtitle: Text(city.countryAr),
                        trailing: selected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.emerald,
                              )
                            : null,
                        onTap: () {
                          widget.appState.setCity(city);
                          Navigator.pop(ctx);
                          setState(() {});
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showMethodPicker() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  'طريقة حساب المواقيت',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const Divider(height: 1),
              ...PrayerCalcMethod.values.map((m) {
                final selected = m == widget.appState.calcMethod;
                return ListTile(
                  title: Text(m.labelAr),
                  trailing: selected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.emerald,
                        )
                      : null,
                  onTap: () {
                    widget.appState.setCalcMethod(m);
                    Navigator.pop(ctx);
                    setState(() {});
                  },
                );
              }),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('حساب العصر على المذهب الحنفي'),
                subtitle: const Text('تأخير العصر حتى يصير ظل الشيء مثليه'),
                value: widget.appState.hanafiAsr,
                onChanged: (v) {
                  widget.appState.setHanafiAsr(v);
                  setState(() {});
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.appState;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final times = PrayerService.calculate(
      date: _selectedDate,
      city: state.city,
      method: state.calcMethod,
      hanafiAsr: state.hanafiAsr,
    );
    final nextInfo = PrayerService.nextPrayer(
      now: DateTime.now(),
      city: state.city,
      method: state.calcMethod,
      hanafiAsr: state.hanafiAsr,
    );
    final hijri = HijriService.fromGregorian(
      _selectedDate,
      offsetDays: state.hijriOffsetDays,
    );
    final isToday = _selectedDate.year == DateTime.now().year &&
        _selectedDate.month == DateTime.now().month &&
        _selectedDate.day == DateTime.now().day;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مواقيت الصلاة'),
        actions: [
          IconButton(
            tooltip: 'طريقة الحساب',
            icon: const Icon(Icons.tune_rounded),
            onPressed: _showMethodPicker,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          IslamicPatternBackground(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: _showCityPicker,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                color: AppColors.goldLight,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${state.city.nameAr}، ${state.city.countryAr}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Colors.white70,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (!isToday)
                        TextButton(
                          onPressed: () =>
                              setState(() => _selectedDate = DateTime.now()),
                          child: const Text(
                            'اليوم',
                            style: TextStyle(color: AppColors.goldLight),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () => setState(() {
                          _selectedDate = _selectedDate
                              .subtract(const Duration(days: 1));
                        }),
                      ),
                      Column(
                        children: [
                          Text(
                            hijri.formatLongAr(),
                            style: const TextStyle(
                              color: AppColors.goldLight,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            HijriService.formatGregorianAr(_selectedDate),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () => setState(() {
                          _selectedDate =
                              _selectedDate.add(const Duration(days: 1));
                        }),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Prayer schedule list
          ...times.all.map((entry) {
            final isNext = isToday &&
                entry.isObligatory &&
                entry.key == nextInfo.next.key &&
                nextInfo.next.time.day == _selectedDate.day;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                color: isNext
                    ? (isDark ? AppColors.emeraldDark : AppColors.emeraldSoft)
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isNext
                        ? (isDark ? AppColors.goldLight : AppColors.emerald)
                        : (isDark
                            ? AppColors.cardBorderDark
                            : AppColors.cardBorderLight),
                    width: isNext ? 1.5 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _iconForPrayer(entry.key),
                        color: isNext
                            ? (isDark
                                ? AppColors.goldLight
                                : AppColors.emerald)
                            : AppColors.gold,
                        size: 24,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.nameAr,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: isNext
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                              ),
                            ),
                            if (isNext)
                              Text(
                                'متبقي ${PrayerService.formatCountdown(nextInfo.remaining)}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: isDark
                                      ? AppColors.goldLight
                                      : AppColors.emerald,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        PrayerService.formatTimeAr(entry.time),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isNext
                              ? (isDark
                                  ? AppColors.goldLight
                                  : AppColors.emerald)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 6),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.info_outline_rounded,
                color: AppColors.gold,
              ),
              title: Text(
                'طريقة الحساب: ${state.calcMethod.labelAr}',
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
              ),
              subtitle: Text(
                'مذهب العصر: ${state.hanafiAsr ? 'حنفي' : 'شافعي / مالكي / حنبلي'}',
                style: theme.textTheme.labelSmall,
              ),
              trailing: TextButton(
                onPressed: _showMethodPicker,
                child: const Text('تغيير'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
