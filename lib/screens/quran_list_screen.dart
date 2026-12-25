import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../data/quran_data.dart';
import '../services/app_state.dart';
import '../services/quran_service.dart';
import '../widgets/islamic_pattern.dart';
import 'quran_reader_screen.dart';

class QuranListScreen extends StatefulWidget {
  final AppState appState;

  const QuranListScreen({super.key, required this.appState});

  @override
  State<QuranListScreen> createState() => _QuranListScreenState();
}

class _QuranListScreenState extends State<QuranListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _showBookmarksOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSurah(int surahNumber, {int initialAyah = 1}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuranReaderScreen(
          appState: widget.appState,
          surahNumber: surahNumber,
          initialAyah: initialAyah,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.appState;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final filteredSurahs = QuranService.searchSurahs(_query);
    final ayahMatches =
        _query.trim().length >= 2 ? QuranService.searchOfflineAyahs(_query) : [];

    final bookmarkedList = state.bookmarkedAyahs.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('القرآن الكريم'),
        actions: [
          IconButton(
            tooltip: 'المحفوظات',
            icon: Icon(
              _showBookmarksOnly
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: _showBookmarksOnly ? AppColors.gold : null,
            ),
            onPressed: () =>
                setState(() => _showBookmarksOnly = !_showBookmarksOnly),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Continue reading banner
          GestureDetector(
            onTap: () => _openSurah(
              state.lastRead.surahNumber,
              initialAyah: state.lastRead.ayahNumber,
            ),
            child: IslamicPatternBackground(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.auto_stories_rounded,
                        color: AppColors.goldLight,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'آخر موضع قراءة',
                            style: TextStyle(
                              color: AppColors.goldLight,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'سورة ${state.lastRead.surahName}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'الآية ${toArabicDigits(state.lastRead.ayahNumber)} • اضغط للمتابعة',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white70,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Search bar
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'ابحث باسم السورة أو رقمها أو بنص آية...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 14),

          if (_showBookmarksOnly) ...[
            Text('الآيات المحفوظة', style: theme.textTheme.titleLarge),
            const SizedBox(height: 10),
            if (bookmarkedList.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'لم تقم بحفظ أي آيات بعد. اضغط على علامة الحفظ بجانب أي آية أثناء القراءة.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
              )
            else
              ...bookmarkedList.map((key) {
                final parts = key.split(':');
                final surahNum = int.tryParse(parts[0]) ?? 1;
                final ayahNum = int.tryParse(parts[1]) ?? 1;
                final meta = QuranData.byNumber(surahNum);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.bookmark_rounded,
                        color: AppColors.gold,
                      ),
                      title: Text('سورة ${meta.name}'),
                      subtitle: Text('الآية ${toArabicDigits(ayahNum)}'),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                      onTap: () => _openSurah(surahNum, initialAyah: ayahNum),
                    ),
                  ),
                );
              }),
          ] else ...[
            // Ayah search matches (offline surahs)
            if (ayahMatches.isNotEmpty) ...[
              Text(
                'نتائج البحث في الآيات (${toArabicDigits(ayahMatches.length)})',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: isDark ? AppColors.goldLight : AppColors.emerald,
                ),
              ),
              const SizedBox(height: 8),
              ...ayahMatches.take(8).map((match) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      title: Text(
                        match.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(height: 1.7),
                      ),
                      subtitle: Text(
                        'سورة ${match.surah.name} — الآية ${toArabicDigits(match.ayahNumber)}',
                      ),
                      onTap: () => _openSurah(
                        match.surah.number,
                        initialAyah: match.ayahNumber,
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 14),
            ],

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('فهرس السور', style: theme.textTheme.titleLarge),
                Text(
                  '${toArabicDigits(filteredSurahs.length)} سورة',
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (filteredSurahs.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'لا توجد نتائج مطابقة للبحث.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
              )
            else
              ...filteredSurahs.map((surah) {
                final isOffline =
                    QuranData.offlineSurahs.containsKey(surah.number) ||
                        state.getCachedSurahAyahs(surah.number) != null;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _openSurah(surah.number),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            // Surah number badge
                            Container(
                              width: 42,
                              height: 42,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.emeraldDark
                                    : AppColors.emeraldSoft,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.gold.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                toArabicDigits(surah.number),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: isDark
                                      ? AppColors.goldLight
                                      : AppColors.emerald,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'سورة ${surah.name}',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${surah.revelationTypeAr} • ${toArabicDigits(surah.ayahCount)} آية • الجزء ${toArabicDigits(surah.juz)}',
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                            if (isOffline)
                              Tooltip(
                                message: 'متاحة بدون إنترنت',
                                child: Icon(
                                  Icons.offline_pin_rounded,
                                  size: 18,
                                  color: isDark
                                      ? AppColors.goldLight
                                      : AppColors.emerald,
                                ),
                              ),
                            const SizedBox(width: 6),
                            Text(
                              surah.englishName,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }
}
