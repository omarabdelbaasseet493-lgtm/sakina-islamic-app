import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../data/adhkar_data.dart';
import '../services/app_state.dart';

class AdhkarScreen extends StatefulWidget {
  final AppState appState;

  const AdhkarScreen({super.key, required this.appState});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: AdhkarData.categories.length + 1,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الأذكار والمسبحة'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: isDark ? AppColors.goldLight : AppColors.emerald,
          indicatorColor: AppColors.gold,
          unselectedLabelColor: theme.textTheme.bodyMedium?.color,
          tabs: [
            ...AdhkarData.categories.map((c) => Tab(text: c.titleAr)),
            const Tab(text: 'المسبحة'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          ...AdhkarData.categories.map(
            (cat) => _AdhkarCategoryTab(
              category: cat,
              appState: widget.appState,
            ),
          ),
          _TasbihTab(appState: widget.appState),
        ],
      ),
    );
  }
}

class _AdhkarCategoryTab extends StatelessWidget {
  final AdhkarCategory category;
  final AppState appState;

  const _AdhkarCategoryTab({
    required this.category,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    int completedItems = 0;
    for (int i = 0; i < category.items.length; i++) {
      if (appState.adhkarCount(category.id, i) >=
          category.items[i].targetCount) {
        completedItems++;
      }
    }

    final progress = category.items.isEmpty
        ? 0.0
        : completedItems / category.items.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        // Progress header
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'أذكار ${category.titleAr}',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          backgroundColor: isDark
                              ? AppColors.cardBorderDark
                              : AppColors.emeraldSoft,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.emerald,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'أنجزت ${toArabicDigits(completedItems)} من ${toArabicDigits(category.items.length)}',
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'إعادة ضبط الأذكار',
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () => appState.resetAdhkarCategory(category.id),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        ...List.generate(category.items.length, (i) {
          final item = category.items[i];
          final count = appState.adhkarCount(category.id, i);
          final done = count >= item.targetCount;
          final ratio = item.targetCount > 0
              ? (count / item.targetCount).clamp(0.0, 1.0)
              : 0.0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              color: done
                  ? (isDark ? AppColors.emeraldDark : AppColors.emeraldSoft)
                  : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: done
                      ? AppColors.emerald
                      : (isDark
                          ? AppColors.cardBorderDark
                          : AppColors.cardBorderLight),
                  width: done ? 1.4 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  HapticFeedback.lightImpact();
                  appState.incrementDhikr(category.id, i, item.targetCount);
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        item.text,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontSize: 17,
                          height: 1.9,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (item.virtue.isNotEmpty)
                            Expanded(
                              child: Text(
                                item.virtue,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.gold,
                                ),
                              ),
                            )
                          else
                            const Spacer(),
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: ratio,
                                  strokeWidth: 4,
                                  backgroundColor: isDark
                                      ? AppColors.cardBorderDark
                                      : AppColors.cardBorderLight,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    done ? AppColors.emerald : AppColors.gold,
                                  ),
                                ),
                                done
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: AppColors.emerald,
                                        size: 22,
                                      )
                                    : Text(
                                        '${toArabicDigits(count)}/${toArabicDigits(item.targetCount)}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ],
                            ),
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
      ],
    );
  }
}

class _TasbihTab extends StatelessWidget {
  final AppState appState;

  const _TasbihTab({required this.appState});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final preset = AdhkarData.tasbihPresets[
        appState.tasbihPresetIndex % AdhkarData.tasbihPresets.length];
    final target = appState.tasbihTarget;
    final progress = target > 0 ? (appState.tasbihCount % target) / target : 0.0;
    final cycles = target > 0 ? appState.tasbihCount ~/ target : 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        // Preset chips
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: AdhkarData.tasbihPresets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final p = AdhkarData.tasbihPresets[i];
              final selected = i == appState.tasbihPresetIndex;
              return ChoiceChip(
                label: Text(p.phrase),
                selected: selected,
                selectedColor:
                    isDark ? AppColors.emeraldDark : AppColors.emeraldSoft,
                onSelected: (_) => appState.setTasbihPreset(i),
              );
            },
          ),
        ),
        const SizedBox(height: 22),

        // Selected phrase
        Center(
          child: Text(
            preset.phrase,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: isDark ? AppColors.goldLight : AppColors.emerald,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            preset.meaning,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 26),

        // Big interactive counter ring
        Center(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              appState.incrementTasbih();
            },
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? AppColors.surfaceDark : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.emerald.withValues(alpha: 0.16),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 214,
                    height: 214,
                    child: CircularProgressIndicator(
                      value: target > 0
                          ? (appState.tasbihCount > 0 && progress == 0
                              ? 1.0
                              : progress)
                          : 1.0,
                      strokeWidth: 10,
                      backgroundColor: isDark
                          ? AppColors.cardBorderDark
                          : AppColors.emeraldSoft,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDark ? AppColors.goldLight : AppColors.emerald,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        toArabicDigits(appState.tasbihCount),
                        style: TextStyle(
                          fontSize: 54,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.emeraldDark,
                        ),
                      ),
                      Text(
                        target > 0
                            ? 'الهدف: ${toArabicDigits(target)} • الدورة ${toArabicDigits(cycles)}'
                            : 'عدّ مفتوح',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.gold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'اضغط للتسبيح',
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 26),

        // Target selector
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Text('الهدف لكل دورة', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [33, 99, 100, 0].map((t) {
                    return ChoiceChip(
                      label: Text(t == 0 ? 'مفتوح' : toArabicDigits(t)),
                      selected: appState.tasbihTarget == t,
                      onSelected: (_) => appState.setTasbihTarget(t),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Totals & reset buttons
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('إجمالي التسبيحات', style: theme.textTheme.labelSmall),
                      Text(
                        toArabicDigits(appState.tasbihTotal),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: appState.resetTasbihCount,
                  icon: const Icon(Icons.replay_rounded, size: 18),
                  label: const Text('تصفير الحالي'),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'تصفير الكل',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: appState.resetTasbihAll,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
