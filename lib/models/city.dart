class IslamicCity {
  final String id;
  final String nameAr;
  final String countryAr;
  final double latitude;
  final double longitude;
  final double utcOffsetHours;

  const IslamicCity({
    required this.id,
    required this.nameAr,
    required this.countryAr,
    required this.latitude,
    required this.longitude,
    required this.utcOffsetHours,
  });

  static const List<IslamicCity> presets = [
    IslamicCity(
      id: 'cairo',
      nameAr: 'القاهرة',
      countryAr: 'مصر',
      latitude: 30.0444,
      longitude: 31.2357,
      utcOffsetHours: 2.0,
    ),
    IslamicCity(
      id: 'alexandria',
      nameAr: 'الإسكندرية',
      countryAr: 'مصر',
      latitude: 31.2001,
      longitude: 29.9187,
      utcOffsetHours: 2.0,
    ),
    IslamicCity(
      id: 'giza',
      nameAr: 'الجيزة',
      countryAr: 'مصر',
      latitude: 30.0131,
      longitude: 31.2089,
      utcOffsetHours: 2.0,
    ),
    IslamicCity(
      id: 'mansoura',
      nameAr: 'المنصورة',
      countryAr: 'مصر',
      latitude: 31.0409,
      longitude: 31.3785,
      utcOffsetHours: 2.0,
    ),
    IslamicCity(
      id: 'tanta',
      nameAr: 'طنطا',
      countryAr: 'مصر',
      latitude: 30.7865,
      longitude: 31.0004,
      utcOffsetHours: 2.0,
    ),
    IslamicCity(
      id: 'asyut',
      nameAr: 'أسيوط',
      countryAr: 'مصر',
      latitude: 27.1809,
      longitude: 31.1837,
      utcOffsetHours: 2.0,
    ),
    IslamicCity(
      id: 'luxor',
      nameAr: 'الأقصر',
      countryAr: 'مصر',
      latitude: 25.6872,
      longitude: 32.6396,
      utcOffsetHours: 2.0,
    ),
    IslamicCity(
      id: 'aswan',
      nameAr: 'أسوان',
      countryAr: 'مصر',
      latitude: 24.0889,
      longitude: 32.8998,
      utcOffsetHours: 2.0,
    ),
    IslamicCity(
      id: 'sharm',
      nameAr: 'شرم الشيخ',
      countryAr: 'مصر',
      latitude: 27.9158,
      longitude: 34.3300,
      utcOffsetHours: 2.0,
    ),
    IslamicCity(
      id: 'makkah',
      nameAr: 'مكة المكرمة',
      countryAr: 'السعودية',
      latitude: 21.4225,
      longitude: 39.8262,
      utcOffsetHours: 3.0,
    ),
    IslamicCity(
      id: 'madinah',
      nameAr: 'المدينة المنورة',
      countryAr: 'السعودية',
      latitude: 24.4672,
      longitude: 39.6111,
      utcOffsetHours: 3.0,
    ),
    IslamicCity(
      id: 'riyadh',
      nameAr: 'الرياض',
      countryAr: 'السعودية',
      latitude: 24.7136,
      longitude: 46.6753,
      utcOffsetHours: 3.0,
    ),
    IslamicCity(
      id: 'jeddah',
      nameAr: 'جدة',
      countryAr: 'السعودية',
      latitude: 21.4858,
      longitude: 39.1925,
      utcOffsetHours: 3.0,
    ),
    IslamicCity(
      id: 'dubai',
      nameAr: 'دبي',
      countryAr: 'الإمارات',
      latitude: 25.2048,
      longitude: 55.2708,
      utcOffsetHours: 4.0,
    ),
    IslamicCity(
      id: 'amman',
      nameAr: 'عمّان',
      countryAr: 'الأردن',
      latitude: 31.9454,
      longitude: 35.9284,
      utcOffsetHours: 3.0,
    ),
    IslamicCity(
      id: 'jerusalem',
      nameAr: 'القدس',
      countryAr: 'فلسطين',
      latitude: 31.7683,
      longitude: 35.2137,
      utcOffsetHours: 2.0,
    ),
    IslamicCity(
      id: 'rabat',
      nameAr: 'الرباط',
      countryAr: 'المغرب',
      latitude: 34.0209,
      longitude: -6.8416,
      utcOffsetHours: 1.0,
    ),
    IslamicCity(
      id: 'istanbul',
      nameAr: 'إسطنبول',
      countryAr: 'تركيا',
      latitude: 41.0082,
      longitude: 28.9784,
      utcOffsetHours: 3.0,
    ),
    IslamicCity(
      id: 'london',
      nameAr: 'لندن',
      countryAr: 'المملكة المتحدة',
      latitude: 51.5072,
      longitude: -0.1276,
      utcOffsetHours: 0.0,
    ),
  ];

  static IslamicCity byId(String id) {
    return presets.firstWhere(
      (c) => c.id == id,
      orElse: () => presets.first,
    );
  }
}

enum PrayerCalcMethod {
  egypt('egypt', 'الهيئة المصرية العامة للمساحة', 19.5, 17.5, null),
  ummAlQura('umm_al_qura', 'أم القرى (مكة المكرمة)', 18.5, 0.0, 90),
  mwl('mwl', 'رابطة العالم الإسلامي', 18.0, 17.0, null),
  karachi('karachi', 'جامعة العلوم الإسلامية (كراتشي)', 18.0, 18.0, null),
  isna('isna', 'الجمعية الإسلامية بأمريكا الشمالية', 15.0, 15.0, null);

  final String id;
  final String labelAr;
  final double fajrAngle;
  final double ishaAngle;
  final int? ishaMinutesAfterMaghrib;

  const PrayerCalcMethod(
    this.id,
    this.labelAr,
    this.fajrAngle,
    this.ishaAngle,
    this.ishaMinutesAfterMaghrib,
  );

  static PrayerCalcMethod byId(String id) {
    return values.firstWhere((m) => m.id == id, orElse: () => egypt);
  }
}
