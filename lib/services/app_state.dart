import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/city.dart';

class LastReadPosition {
  final int surahNumber;
  final String surahName;
  final int ayahNumber;

  const LastReadPosition({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
  });

  Map<String, dynamic> toJson() => {
        'surahNumber': surahNumber,
        'surahName': surahName,
        'ayahNumber': ayahNumber,
      };

  factory LastReadPosition.fromJson(Map<String, dynamic> json) {
    return LastReadPosition(
      surahNumber: (json['surahNumber'] as num?)?.toInt() ?? 1,
      surahName: (json['surahName'] as String?) ?? 'الفاتحة',
      ayahNumber: (json['ayahNumber'] as num?)?.toInt() ?? 1,
    );
  }
}

/// Persistent app state backed by SharedPreferences.
class AppState extends ChangeNotifier {
  SharedPreferences? _prefs;

  IslamicCity _city = IslamicCity.presets.first;
  PrayerCalcMethod _calcMethod = PrayerCalcMethod.egypt;
  bool _hanafiAsr = false;
  bool _isDarkMode = false;
  int _hijriOffsetDays = 0;

  LastReadPosition _lastRead = const LastReadPosition(
    surahNumber: 1,
    surahName: 'الفاتحة',
    ayahNumber: 1,
  );
  Set<String> _bookmarkedAyahs = {};
  double _quranFontSize = 24.0;

  // Tasbih state
  int _tasbihPresetIndex = 0;
  int _tasbihCount = 0;
  int _tasbihTarget = 33;
  int _tasbihTotal = 0;

  // Adhkar progress: key = "<categoryId>_<index>" -> count done
  Map<String, int> _adhkarProgress = {};

  // Saved Duas / Hadiths
  Set<String> _favoriteDuas = {};

  // Zakat preferences
  String _currency = 'ج.م';
  double _goldPricePerGram = 4200.0;

  IslamicCity get city => _city;
  PrayerCalcMethod get calcMethod => _calcMethod;
  bool get hanafiAsr => _hanafiAsr;
  bool get isDarkMode => _isDarkMode;
  int get hijriOffsetDays => _hijriOffsetDays;

  LastReadPosition get lastRead => _lastRead;
  Set<String> get bookmarkedAyahs => _bookmarkedAyahs;
  double get quranFontSize => _quranFontSize;

  int get tasbihPresetIndex => _tasbihPresetIndex;
  int get tasbihCount => _tasbihCount;
  int get tasbihTarget => _tasbihTarget;
  int get tasbihTotal => _tasbihTotal;

  Set<String> get favoriteDuas => _favoriteDuas;
  String get currency => _currency;
  double get goldPricePerGram => _goldPricePerGram;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;

    _city = IslamicCity.byId(p.getString('cityId') ?? 'cairo');
    _calcMethod = PrayerCalcMethod.byId(p.getString('calcMethod') ?? 'egypt');
    _hanafiAsr = p.getBool('hanafiAsr') ?? false;
    _isDarkMode = p.getBool('isDarkMode') ?? false;
    _hijriOffsetDays = p.getInt('hijriOffsetDays') ?? 0;

    final lastReadRaw = p.getString('lastRead');
    if (lastReadRaw != null) {
      try {
        _lastRead = LastReadPosition.fromJson(
          jsonDecode(lastReadRaw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    _bookmarkedAyahs = (p.getStringList('bookmarkedAyahs') ?? []).toSet();
    _quranFontSize = p.getDouble('quranFontSize') ?? 24.0;

    _tasbihPresetIndex = p.getInt('tasbihPresetIndex') ?? 0;
    _tasbihCount = p.getInt('tasbihCount') ?? 0;
    _tasbihTarget = p.getInt('tasbihTarget') ?? 33;
    _tasbihTotal = p.getInt('tasbihTotal') ?? 0;

    final adhkarRaw = p.getString('adhkarProgress');
    if (adhkarRaw != null) {
      try {
        final decoded = jsonDecode(adhkarRaw) as Map<String, dynamic>;
        _adhkarProgress = decoded.map(
          (k, v) => MapEntry(k, (v as num).toInt()),
        );
      } catch (_) {}
    }

    _favoriteDuas = (p.getStringList('favoriteDuas') ?? []).toSet();
    _currency = p.getString('currency') ?? 'ج.م';
    _goldPricePerGram = p.getDouble('goldPricePerGram') ?? 4200.0;

    notifyListeners();
  }

  Future<void> setCity(IslamicCity value) async {
    _city = value;
    await _prefs?.setString('cityId', value.id);
    notifyListeners();
  }

  Future<void> setCalcMethod(PrayerCalcMethod value) async {
    _calcMethod = value;
    await _prefs?.setString('calcMethod', value.id);
    notifyListeners();
  }

  Future<void> setHanafiAsr(bool value) async {
    _hanafiAsr = value;
    await _prefs?.setBool('hanafiAsr', value);
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    await _prefs?.setBool('isDarkMode', _isDarkMode);
    notifyListeners();
  }

  Future<void> setHijriOffset(int offset) async {
    _hijriOffsetDays = offset.clamp(-2, 2);
    await _prefs?.setInt('hijriOffsetDays', _hijriOffsetDays);
    notifyListeners();
  }

  Future<void> setLastRead(int surahNumber, String surahName, int ayahNumber) async {
    _lastRead = LastReadPosition(
      surahNumber: surahNumber,
      surahName: surahName,
      ayahNumber: ayahNumber,
    );
    await _prefs?.setString('lastRead', jsonEncode(_lastRead.toJson()));
    notifyListeners();
  }

  Future<void> toggleBookmarkAyah(int surahNumber, int ayahNumber) async {
    final key = '$surahNumber:$ayahNumber';
    if (_bookmarkedAyahs.contains(key)) {
      _bookmarkedAyahs.remove(key);
    } else {
      _bookmarkedAyahs.add(key);
    }
    await _prefs?.setStringList('bookmarkedAyahs', _bookmarkedAyahs.toList());
    notifyListeners();
  }

  bool isAyahBookmarked(int surahNumber, int ayahNumber) {
    return _bookmarkedAyahs.contains('$surahNumber:$ayahNumber');
  }

  Future<void> setQuranFontSize(double size) async {
    _quranFontSize = size.clamp(18.0, 36.0);
    await _prefs?.setDouble('quranFontSize', _quranFontSize);
    notifyListeners();
  }

  Future<void> setTasbihPreset(int index) async {
    _tasbihPresetIndex = index;
    _tasbihCount = 0;
    await _prefs?.setInt('tasbihPresetIndex', index);
    await _prefs?.setInt('tasbihCount', 0);
    notifyListeners();
  }

  Future<void> setTasbihTarget(int target) async {
    _tasbihTarget = target;
    await _prefs?.setInt('tasbihTarget', target);
    notifyListeners();
  }

  Future<void> incrementTasbih() async {
    _tasbihCount++;
    _tasbihTotal++;
    await _prefs?.setInt('tasbihCount', _tasbihCount);
    await _prefs?.setInt('tasbihTotal', _tasbihTotal);
    notifyListeners();
  }

  Future<void> resetTasbihCount() async {
    _tasbihCount = 0;
    await _prefs?.setInt('tasbihCount', 0);
    notifyListeners();
  }

  Future<void> resetTasbihAll() async {
    _tasbihCount = 0;
    _tasbihTotal = 0;
    await _prefs?.setInt('tasbihCount', 0);
    await _prefs?.setInt('tasbihTotal', 0);
    notifyListeners();
  }

  int adhkarCount(String categoryId, int index) {
    return _adhkarProgress['${categoryId}_$index'] ?? 0;
  }

  Future<void> incrementDhikr(String categoryId, int index, int target) async {
    final key = '${categoryId}_$index';
    final current = _adhkarProgress[key] ?? 0;
    if (current < target) {
      _adhkarProgress[key] = current + 1;
      await _prefs?.setString('adhkarProgress', jsonEncode(_adhkarProgress));
      notifyListeners();
    }
  }

  Future<void> resetAdhkarCategory(String categoryId) async {
    _adhkarProgress.removeWhere((key, _) => key.startsWith('${categoryId}_'));
    await _prefs?.setString('adhkarProgress', jsonEncode(_adhkarProgress));
    notifyListeners();
  }

  bool isFavoriteDua(String id) => _favoriteDuas.contains(id);

  Future<void> toggleFavoriteDua(String id) async {
    if (_favoriteDuas.contains(id)) {
      _favoriteDuas.remove(id);
    } else {
      _favoriteDuas.add(id);
    }
    await _prefs?.setStringList('favoriteDuas', _favoriteDuas.toList());
    notifyListeners();
  }

  Future<void> setZakatPrefs({String? currency, double? goldPrice}) async {
    if (currency != null) {
      _currency = currency;
      await _prefs?.setString('currency', currency);
    }
    if (goldPrice != null && goldPrice > 0) {
      _goldPricePerGram = goldPrice;
      await _prefs?.setDouble('goldPricePerGram', goldPrice);
    }
    notifyListeners();
  }

  Future<void> cacheSurahAyahs(int surahNumber, List<String> ayahs) async {
    await _prefs?.setString('surah_cache_$surahNumber', jsonEncode(ayahs));
  }

  List<String>? getCachedSurahAyahs(int surahNumber) {
    final raw = _prefs?.getString('surah_cache_$surahNumber');
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return null;
    }
  }
}
