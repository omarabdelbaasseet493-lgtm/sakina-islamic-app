import 'dart:math' as math;
import '../models/city.dart';

class DailyPrayerTimes {
  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  const DailyPrayerTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  List<PrayerEntry> get all => [
        PrayerEntry(key: 'fajr', nameAr: 'الفجر', time: fajr, isObligatory: true),
        PrayerEntry(key: 'sunrise', nameAr: 'الشروق', time: sunrise, isObligatory: false),
        PrayerEntry(key: 'dhuhr', nameAr: 'الظهر', time: dhuhr, isObligatory: true),
        PrayerEntry(key: 'asr', nameAr: 'العصر', time: asr, isObligatory: true),
        PrayerEntry(key: 'maghrib', nameAr: 'المغرب', time: maghrib, isObligatory: true),
        PrayerEntry(key: 'isha', nameAr: 'العشاء', time: isha, isObligatory: true),
      ];
}

class PrayerEntry {
  final String key;
  final String nameAr;
  final DateTime time;
  final bool isObligatory;

  const PrayerEntry({
    required this.key,
    required this.nameAr,
    required this.time,
    required this.isObligatory,
  });
}

class NextPrayerInfo {
  final PrayerEntry next;
  final Duration remaining;
  final double progress;

  const NextPrayerInfo({
    required this.next,
    required this.remaining,
    required this.progress,
  });
}

/// Pure-Dart astronomical prayer times and Qibla direction calculator.
/// Uses the standard solar declination and equation of time equations
/// (accurate within ~1-2 minutes of official timetables).
class PrayerService {
  PrayerService._();

  static const double kaabaLat = 21.422487;
  static const double kaabaLng = 39.826206;

  static DailyPrayerTimes calculate({
    required DateTime date,
    required IslamicCity city,
    required PrayerCalcMethod method,
    bool hanafiAsr = false,
  }) {
    final dayOfYear = _dayOfYear(date);
    final lat = city.latitude;
    final lng = city.longitude;
    final tz = city.utcOffsetHours;

    // Fractional year (radians)
    final gamma = 2 * math.pi / 365.0 * (dayOfYear - 1);

    // Equation of time (minutes)
    final eqTime = 229.18 *
        (0.000075 +
            0.001868 * math.cos(gamma) -
            0.032077 * math.sin(gamma) -
            0.014615 * math.cos(2 * gamma) -
            0.040849 * math.sin(2 * gamma));

    // Solar declination (radians)
    final decl = 0.006918 -
        0.399912 * math.cos(gamma) +
        0.070257 * math.sin(gamma) -
        0.006758 * math.cos(2 * gamma) +
        0.000907 * math.sin(2 * gamma) -
        0.002697 * math.cos(3 * gamma) +
        0.00148 * math.sin(3 * gamma);

    final latRad = _deg2rad(lat);

    // Solar noon in local hours
    final dhuhrHours = 12.0 + tz - (lng / 15.0) - (eqTime / 60.0);

    // Helper: hour angle in hours for a given solar altitude angle (degrees)
    double hourAngleForAltitude(double altDeg) {
      final altRad = _deg2rad(altDeg);
      final cosHa = (math.sin(altRad) - math.sin(latRad) * math.sin(decl)) /
          (math.cos(latRad) * math.cos(decl));
      final clamped = cosHa.clamp(-1.0, 1.0);
      return _rad2deg(math.acos(clamped)) / 15.0;
    }

    final sunriseHa = hourAngleForAltitude(-0.833);
    final fajrHa = hourAngleForAltitude(-method.fajrAngle);

    // Asr altitude: acot(shadowFactor + tan(|lat - decl|))
    final shadowFactor = hanafiAsr ? 2.0 : 1.0;
    final asrAltRad =
        math.atan(1.0 / (shadowFactor + math.tan((latRad - decl).abs())));
    final asrHa = hourAngleForAltitude(_rad2deg(asrAltRad));

    final fajrHours = dhuhrHours - fajrHa;
    final sunriseHours = dhuhrHours - sunriseHa;
    final asrHours = dhuhrHours + asrHa;
    final maghribHours = dhuhrHours + sunriseHa;
    final ishaHours = method.ishaMinutesAfterMaghrib != null
        ? maghribHours + (method.ishaMinutesAfterMaghrib! / 60.0)
        : dhuhrHours + hourAngleForAltitude(-method.ishaAngle);

    return DailyPrayerTimes(
      date: DateTime(date.year, date.month, date.day),
      fajr: _hoursToDateTime(date, fajrHours),
      sunrise: _hoursToDateTime(date, sunriseHours),
      dhuhr: _hoursToDateTime(date, dhuhrHours + 0.03), // ~2m precaution
      asr: _hoursToDateTime(date, asrHours),
      maghrib: _hoursToDateTime(date, maghribHours + 0.03),
      isha: _hoursToDateTime(date, ishaHours),
    );
  }

  static NextPrayerInfo nextPrayer({
    required DateTime now,
    required IslamicCity city,
    required PrayerCalcMethod method,
    bool hanafiAsr = false,
  }) {
    final today = calculate(
      date: now,
      city: city,
      method: method,
      hanafiAsr: hanafiAsr,
    );
    final entries = today.all.where((e) => e.isObligatory).toList();

    for (int i = 0; i < entries.length; i++) {
      if (now.isBefore(entries[i].time)) {
        final prevTime = i > 0
            ? entries[i - 1].time
            : calculate(
                date: now.subtract(const Duration(days: 1)),
                city: city,
                method: method,
                hanafiAsr: hanafiAsr,
              ).isha;
        final total = entries[i].time.difference(prevTime).inSeconds;
        final elapsed = now.difference(prevTime).inSeconds;
        return NextPrayerInfo(
          next: entries[i],
          remaining: entries[i].time.difference(now),
          progress: total > 0 ? (elapsed / total).clamp(0.0, 1.0) : 0.0,
        );
      }
    }

    // After Isha -> next is tomorrow's Fajr
    final tomorrow = calculate(
      date: now.add(const Duration(days: 1)),
      city: city,
      method: method,
      hanafiAsr: hanafiAsr,
    );
    final nextEntry = PrayerEntry(
      key: 'fajr',
      nameAr: 'الفجر',
      time: tomorrow.fajr,
      isObligatory: true,
    );
    final total = tomorrow.fajr.difference(today.isha).inSeconds;
    final elapsed = now.difference(today.isha).inSeconds;
    return NextPrayerInfo(
      next: nextEntry,
      remaining: tomorrow.fajr.difference(now),
      progress: total > 0 ? (elapsed / total).clamp(0.0, 1.0) : 0.0,
    );
  }

  /// Great-circle initial bearing from (lat, lng) to the Kaaba, degrees 0..360.
  static double qiblaBearingDegrees(double latitude, double longitude) {
    final lat1 = _deg2rad(latitude);
    final lat2 = _deg2rad(kaabaLat);
    final dLng = _deg2rad(kaabaLng - longitude);

    final y = math.sin(dLng);
    final x = math.cos(lat1) * math.tan(lat2) - math.sin(lat1) * math.cos(dLng);
    final bearing = _rad2deg(math.atan2(y, x));
    return (bearing + 360.0) % 360.0;
  }

  /// Haversine distance from (lat, lng) to the Kaaba in kilometers.
  static double distanceToKaabaKm(double latitude, double longitude) {
    const earthRadiusKm = 6371.0;
    final dLat = _deg2rad(kaabaLat - latitude);
    final dLng = _deg2rad(kaabaLng - longitude);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_deg2rad(latitude)) *
            math.cos(_deg2rad(kaabaLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static int _dayOfYear(DateTime d) {
    final start = DateTime(d.year, 1, 1);
    return d.difference(start).inDays + 1;
  }

  static DateTime _hoursToDateTime(DateTime date, double hours) {
    final normalized = (hours % 24 + 24) % 24;
    final totalMinutes = (normalized * 60).round();
    final h = (totalMinutes ~/ 60) % 24;
    final m = totalMinutes % 60;
    return DateTime(date.year, date.month, date.day, h, m);
  }

  static double _deg2rad(double d) => d * math.pi / 180.0;
  static double _rad2deg(double r) => r * 180.0 / math.pi;

  static String formatTimeAr(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour < 12 ? 'ص' : 'م';
    return '$hour12:$min $period';
  }

  static String formatCountdown(Duration d) {
    if (d.isNegative) return '00:00:00';
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
