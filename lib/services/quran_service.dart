import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/quran_data.dart';
import 'app_state.dart';

class QuranLoadResult {
  final List<String> ayahs;
  final bool fromNetwork;
  final String? errorMessage;

  const QuranLoadResult({
    required this.ayahs,
    this.fromNetwork = false,
    this.errorMessage,
  });

  bool get hasError => errorMessage != null && ayahs.isEmpty;
}

class AyahSearchMatch {
  final SurahMeta surah;
  final int ayahNumber;
  final String text;

  const AyahSearchMatch({
    required this.surah,
    required this.ayahNumber,
    required this.text,
  });
}

class QuranService {
  QuranService._();

  /// Loads Surah ayahs from local cache -> built-in offline data -> api.alquran.cloud.
  static Future<QuranLoadResult> loadSurah(
    int surahNumber,
    AppState appState,
  ) async {
    final offline = QuranData.offlineSurahs[surahNumber];
    if (offline != null) {
      return QuranLoadResult(ayahs: offline);
    }

    final cached = appState.getCachedSurahAyahs(surahNumber);
    if (cached != null && cached.isNotEmpty) {
      return QuranLoadResult(ayahs: cached);
    }

    try {
      final uri = Uri.parse(
        'https://api.alquran.cloud/v1/surah/$surahNumber/quran-uthmani',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data = json['data'] as Map<String, dynamic>;
        final ayahsRaw = data['ayahs'] as List<dynamic>;
        final ayahs = ayahsRaw
            .map((a) => ((a as Map<String, dynamic>)['text'] as String).trim())
            .toList();
        await appState.cacheSurahAyahs(surahNumber, ayahs);
        return QuranLoadResult(ayahs: ayahs, fromNetwork: true);
      }
      return const QuranLoadResult(
        ayahs: [],
        errorMessage: 'تعذر تحميل السورة الآن، حاول مرة أخرى لاحقاً.',
      );
    } catch (_) {
      return const QuranLoadResult(
        ayahs: [],
        errorMessage:
            'لا يوجد اتصال بالإنترنت لتحميل هذه السورة. السور المحفوظة متاحة بدون إنترنت.',
      );
    }
  }

  /// Strips Arabic diacritics (tashkeel) for lenient Arabic search matching.
  static String normalizeArabic(String input) {
    final stripped = input.replaceAll(RegExp(r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]'), '');
    return stripped
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ٱ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .trim();
  }

  static List<SurahMeta> searchSurahs(String query) {
    final q = normalizeArabic(query);
    if (q.isEmpty) return QuranData.allSurahs;
    return QuranData.allSurahs.where((s) {
      return normalizeArabic(s.name).contains(q) ||
          s.englishName.toLowerCase().contains(query.toLowerCase()) ||
          s.number.toString() == query.trim();
    }).toList();
  }

  static List<AyahSearchMatch> searchOfflineAyahs(String query) {
    final q = normalizeArabic(query);
    if (q.length < 2) return [];
    final results = <AyahSearchMatch>[];
    for (final entry in QuranData.offlineSurahs.entries) {
      final meta = QuranData.byNumber(entry.key);
      for (int i = 0; i < entry.value.length; i++) {
        final text = entry.value[i];
        if (normalizeArabic(text).contains(q)) {
          results.add(
            AyahSearchMatch(
              surah: meta,
              ayahNumber: i + 1,
              text: text,
            ),
          );
        }
      }
    }
    return results;
  }
}
