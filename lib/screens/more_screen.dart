import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../services/app_state.dart';
import 'calendar_screen.dart';
import 'duas_screen.dart';
import 'prayer_times_screen.dart';
import 'zakat_screen.dart';

class MoreScreen extends StatelessWidget {
  final AppState appState;

  const MoreScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('المزيد من الخدمات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          _MoreTile(
            icon: Icons.access_time_filled_rounded,
            title: 'مواقيت الصلاة الكاملة',
            subtitle:
                '${appState.city.nameAr} • ${appState.calcMethod.labelAr}',
            color: AppColors.emerald,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PrayerTimesScreen(appState: appState),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.calendar_month_rounded,
            title: 'التقويم الهجري والمناسبات',
            subtitle: 'تحويل التاريخ الهجري والميلادي وتعديل رؤية الهلال',
            color: const Color(0xFF1F6E5D),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CalendarScreen(appState: appState),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.volunteer_activism_rounded,
            title: 'حاسبة الزكاة',
            subtitle: 'حساب زكاة المال والذهب والفضة والأسهم بدقة',
            color: const Color(0xFFB5892E),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ZakatScreen(appState: appState),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.auto_awesome_rounded,
            title: 'الأحاديث النبوية والأدعية',
            subtitle: 'أحاديث صحيحة وأدعية قرآنية ونبوية مأثورة',
            color: const Color(0xFF6B5324),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => DuasScreen(appState: appState),
              ),
            ),
          ),
          const SizedBox(height: 22),

          Text('الإعدادات', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: AppColors.gold,
                  ),
                  title: const Text('الوضع الليلي'),
                  subtitle: const Text('مريح للقراءة في الإضاءة الهادئة'),
                  value: appState.isDarkMode,
                  onChanged: (_) => appState.toggleDarkMode(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.gold,
                  ),
                  title: const Text('المدينة الحالية'),
                  subtitle: Text(
                    '${appState.city.nameAr}، ${appState.city.countryAr}',
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PrayerTimesScreen(appState: appState),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.gold,
                  ),
                  title: const Text('عن تطبيق سكينة'),
                  subtitle: const Text(
                    'الإصدار 1.0.0 — رفيقك اليومي للقرآن والأذكار ومواقيت الصلاة',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.28 : 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: isDark ? AppColors.goldLight : color,
          ),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
        onTap: onTap,
      ),
    );
  }
}
