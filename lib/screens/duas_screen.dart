import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../data/hadith_duas_data.dart';
import '../services/app_state.dart';

class DuasScreen extends StatefulWidget {
  final AppState appState;

  const DuasScreen({super.key, required this.appState});

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _selectedCategory = 'الكل';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(seconds: 1),
        content: Text('تم النسخ بنجاح'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final filteredDuas = _selectedCategory == 'الكل'
        ? HadithDuasData.duas
        : HadithDuasData.duas
            .where((d) => d.category == _selectedCategory)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الأحاديث والأدعية'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: isDark ? AppColors.goldLight : AppColors.emerald,
          indicatorColor: AppColors.gold,
          tabs: const [
            Tab(text: 'الأدعية المختارة'),
            Tab(text: 'الأحاديث النبوية'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Duas Tab
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: HadithDuasData.duaCategories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cat = HadithDuasData.duaCategories[i];
                    return ChoiceChip(
                      label: Text(cat),
                      selected: _selectedCategory == cat,
                      selectedColor: isDark
                          ? AppColors.emeraldDark
                          : AppColors.emeraldSoft,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              ...filteredDuas.map((dua) {
                final fav = widget.appState.isFavoriteDua(dua.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  dua.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: isDark
                                        ? AppColors.goldLight
                                        : AppColors.emerald,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  fav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  color: fav ? Colors.redAccent : null,
                                  size: 20,
                                ),
                                onPressed: () async {
                                  await widget.appState
                                      .toggleFavoriteDua(dua.id);
                                  if (mounted) setState(() {});
                                },
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.copy_rounded, size: 19),
                                onPressed: () =>
                                    _copy('${dua.text}\n(${dua.reference})'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            dua.text,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontSize: 17,
                              height: 1.9,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${dua.category} • ${dua.reference}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),

          // Hadiths Tab
          ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            itemCount: HadithDuasData.hadiths.length,
            itemBuilder: (_, i) {
              final h = HadithDuasData.hadiths[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.emeraldDark
                                    : AppColors.goldSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                h.topic,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.goldLight
                                      : const Color(0xFF8A6719),
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.copy_rounded, size: 19),
                              onPressed: () =>
                                  _copy('${h.text}\n${h.narrator} — ${h.source}'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          h.text,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontSize: 17,
                            height: 1.9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${h.narrator} • ${h.source}',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
