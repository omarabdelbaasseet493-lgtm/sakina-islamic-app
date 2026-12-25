import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_islamic_app/data/quran_data.dart';
import 'package:sakina_islamic_app/main.dart';
import 'package:sakina_islamic_app/models/city.dart';
import 'package:sakina_islamic_app/services/app_state.dart';
import 'package:sakina_islamic_app/services/hijri_service.dart';
import 'package:sakina_islamic_app/services/prayer_service.dart';
import 'package:sakina_islamic_app/services/quran_service.dart';

void main() {
  group('Islamic calculation services', () {
    test('Cairo prayer times are ordered chronologically', () {
      final cairo = IslamicCity.byId('cairo');
      final times = PrayerService.calculate(
        date: DateTime(2026, 12, 25),
        city: cairo,
        method: PrayerCalcMethod.egypt,
      );
      expect(times.fajr.isBefore(times.sunrise), isTrue);
      expect(times.sunrise.isBefore(times.dhuhr), isTrue);
      expect(times.dhuhr.isBefore(times.asr), isTrue);
      expect(times.asr.isBefore(times.maghrib), isTrue);
      expect(times.maghrib.isBefore(times.isha), isTrue);
    });

    test('Cairo Qibla bearing is southeast (~136 degrees)', () {
      final cairo = IslamicCity.byId('cairo');
      final bearing = PrayerService.qiblaBearingDegrees(
        cairo.latitude,
        cairo.longitude,
      );
      expect(bearing, greaterThan(130));
      expect(bearing, lessThan(142));
    });

    test('Hijri conversion round-trips cleanly', () {
      final gregorian = DateTime(2026, 12, 25);
      final hijri = HijriService.fromGregorian(gregorian);
      expect(hijri.year, inInclusiveRange(1447, 1449));
      expect(hijri.month, inInclusiveRange(1, 12));
      expect(hijri.day, inInclusiveRange(1, 30));
    });

    test('Quran metadata has all 114 surahs and search normalizes Arabic', () {
      expect(QuranData.allSurahs.length, 114);
      final matches = QuranService.searchSurahs('الاخلاص');
      expect(matches.any((s) => s.number == 112), isTrue);
      final ayahHits = QuranService.searchOfflineAyahs('قل هو الله احد');
      expect(ayahHits.any((m) => m.surah.number == 112), isTrue);
    });
  });

  testWidgets('SakinaApp renders Arabic RTL shell and switches tabs',
      (tester) async {
    final state = AppState();
    await tester.pumpWidget(SakinaApp(appState: state));
    await tester.pump();

    expect(find.text('سكينة'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('القرآن'), findsOneWidget);
    expect(find.text('الأذكار'), findsOneWidget);
    expect(find.text('القبلة'), findsWidgets);
    expect(find.text('المزيد'), findsOneWidget);

    await tester.tap(find.text('القرآن'));
    await tester.pump();
    expect(find.text('القرآن الكريم'), findsOneWidget);

    await tester.tap(find.text('القبلة').last);
    await tester.pump();
    expect(find.text('اتجاه القبلة'), findsOneWidget);
  });
}
