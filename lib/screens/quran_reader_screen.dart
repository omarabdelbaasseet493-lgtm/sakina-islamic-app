import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../data/quran_data.dart';
import '../services/app_state.dart';
import '../services/quran_service.dart';
import '../widgets/islamic_pattern.dart';

class QuranReaderScreen extends StatefulWidget {
  final AppState appState;
  final int surahNumber;
  final int initialAyah;

  const QuranReaderScreen({
    super.key,
    required this.appState,
    required this.surahNumber,
    this.initialAyah = 1,
  });

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  late SurahMeta _surah;
  bool _loading = true;
  QuranLoadResult? _result;

  @override
  void initState() {
    super.initState();
    _surah = QuranData.byNumber(widget.surahNumber);
    _loadSurah();
  }

  Future<void> _loadSurah() async {
    setState(() => _loading = true);
    final result = await QuranService.loadSurah(_surah.number, widget.appState);
    if (!mounted) return;
    setState(() {
      _result = result;
      _loading = false;
    });
    if (result.ayahs.isNotEmpty) {
      await widget.appState.setLastRead(
        _surah.number,
        _surah.name,
        widget.initialAyah.clamp(1, result.ayahs.length),
      );
    }
  }

  void _showFontControls() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (_, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'حجم خط المصحف',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('أ', style: TextStyle(fontSize: 16)),
                        Expanded(
                          child: Slider(
                            value: widget.appState.quranFontSize,
                            min: 18,
                            max: 36,
                            divisions: 9,
                            activeColor: AppColors.emerald,
                            onChanged: (v) {
                              widget.appState.setQuranFontSize(v);
                              setModalState(() {});
                              setState(() {});
                            },
                          ),
                        ),
                        const Text('أ', style: TextStyle(fontSize: 28)),
                      ],
                    ),
                    Text(
                      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                      style: TextStyle(
                        fontSize: widget.appState.quranFontSize,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.appState;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final showBasmalaHeader = _surah.number != 1 && _surah.number != 9;

    return Scaffold(
      appBar: AppBar(
        title: Text('سورة ${_surah.name}'),
        actions: [
          IconButton(
            tooltip: 'حجم الخط',
            icon: const Icon(Icons.format_size_rounded),
            onPressed: _showFontControls,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_result == null || _result!.hasError)
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_rounded,
                          size: 48,
                          color: AppColors.gold,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _result?.errorMessage ?? 'حدث خطأ أثناء التحميل.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadSurah,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
                  children: [
                    // Surah header banner
                    IslamicPatternBackground(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 20,
                        ),
                        child: Column(
                          children: [
                            Text(
                              'سورة ${_surah.name}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_surah.revelationTypeAr} • ${toArabicDigits(_surah.ayahCount)} آية • الجزء ${toArabicDigits(_surah.juz)}',
                              style: const TextStyle(
                                color: AppColors.goldLight,
                                fontSize: 13,
                              ),
                            ),
                            if (showBasmalaHeader) ...[
                              const SizedBox(height: 12),
                              const GoldOrnamentDivider(),
                              const SizedBox(height: 10),
                              const Text(
                                QuranData.basmala,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  height: 1.7,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Ayah list
                    ...List.generate(_result!.ayahs.length, (index) {
                      final ayahNum = index + 1;
                      final text = _result!.ayahs[index];
                      final isBookmarked =
                          state.isAyahBookmarked(_surah.number, ayahNum);
                      final isLastRead =
                          state.lastRead.surahNumber == _surah.number &&
                              state.lastRead.ayahNumber == ayahNum;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          color: isLastRead
                              ? (isDark
                                  ? AppColors.emeraldDark
                                  : AppColors.emeraldSoft)
                              : null,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isLastRead
                                  ? AppColors.gold
                                  : (isDark
                                      ? AppColors.cardBorderDark
                                      : AppColors.cardBorderLight),
                              width: isLastRead ? 1.4 : 1,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () async {
                              await state.setLastRead(
                                _surah.number,
                                _surah.name,
                                ayahNum,
                              );
                              if (!context.mounted) return;
                              setState(() {});
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  duration: const Duration(seconds: 1),
                                  content: Text(
                                    'تم حفظ موضع القراءة: سورة ${_surah.name}، آية ${toArabicDigits(ayahNum)}',
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    '$text  ﴿${toArabicDigits(ayahNum)}﴾',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: state.quranFontSize,
                                      height: 2.0,
                                      fontWeight: FontWeight.w500,
                                      color: isDark
                                          ? AppColors.textPrimaryDark
                                          : AppColors.textPrimaryLight,
                                      fontFamilyFallback: const [
                                        'Amiri',
                                        'Noto Naskh Arabic',
                                        'sans-serif',
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        isLastRead
                                            ? 'موضع القراءة الحالي'
                                            : 'اضغط لتحديد آخر موضع قراءة',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: isLastRead
                                              ? AppColors.gold
                                              : null,
                                        ),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        tooltip: isBookmarked
                                            ? 'إزالة من المحفوظات'
                                            : 'حفظ الآية',
                                        icon: Icon(
                                          isBookmarked
                                              ? Icons.bookmark_rounded
                                              : Icons.bookmark_border_rounded,
                                          color: isBookmarked
                                              ? AppColors.gold
                                              : theme.textTheme.bodyMedium
                                                  ?.color,
                                        ),
                                        onPressed: () async {
                                          await state.toggleBookmarkAyah(
                                            _surah.number,
                                            ayahNum,
                                          );
                                          if (mounted) setState(() {});
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),

                    // Next / Previous Surah buttons
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (_surah.number > 1)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.of(context)
                                  .pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => QuranReaderScreen(
                                    appState: state,
                                    surahNumber: _surah.number - 1,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.chevron_right_rounded),
                              label: Text(
                                QuranData.byNumber(_surah.number - 1).name,
                              ),
                            ),
                          ),
                        if (_surah.number > 1 && _surah.number < 114)
                          const SizedBox(width: 10),
                        if (_surah.number < 114)
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => Navigator.of(context)
                                  .pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => QuranReaderScreen(
                                    appState: state,
                                    surahNumber: _surah.number + 1,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.chevron_left_rounded),
                              label: Text(
                                QuranData.byNumber(_surah.number + 1).name,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
    );
  }
}
