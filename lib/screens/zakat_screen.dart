import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../services/app_state.dart';
import '../widgets/islamic_pattern.dart';

class ZakatScreen extends StatefulWidget {
  final AppState appState;

  const ZakatScreen({super.key, required this.appState});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final _goldPriceCtrl = TextEditingController();
  final _cashCtrl = TextEditingController();
  final _gold24Ctrl = TextEditingController();
  final _gold21Ctrl = TextEditingController();
  final _gold18Ctrl = TextEditingController();
  final _silverValueCtrl = TextEditingController();
  final _investmentsCtrl = TextEditingController();
  final _debtsCtrl = TextEditingController();

  static const double _nisabGoldGrams = 85.0;
  static const List<String> _currencies = ['ج.م', 'ر.س', 'د.إ', '\$'];

  @override
  void initState() {
    super.initState();
    _goldPriceCtrl.text = widget.appState.goldPricePerGram.toStringAsFixed(0);
    for (final c in [
      _goldPriceCtrl,
      _cashCtrl,
      _gold24Ctrl,
      _gold21Ctrl,
      _gold18Ctrl,
      _silverValueCtrl,
      _investmentsCtrl,
      _debtsCtrl,
    ]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _goldPriceCtrl.dispose();
    _cashCtrl.dispose();
    _gold24Ctrl.dispose();
    _gold21Ctrl.dispose();
    _gold18Ctrl.dispose();
    _silverValueCtrl.dispose();
    _investmentsCtrl.dispose();
    _debtsCtrl.dispose();
    super.dispose();
  }

  double _val(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '')) ?? 0.0;

  @override
  Widget build(BuildContext context) {
    final state = widget.appState;
    final theme = Theme.of(context);
    final goldPrice = _val(_goldPriceCtrl);
    final nisabValue = goldPrice * _nisabGoldGrams;

    final pureGoldGrams =
        _val(_gold24Ctrl) + (_val(_gold21Ctrl) * 21 / 24) + (_val(_gold18Ctrl) * 18 / 24);
    final goldValue = pureGoldGrams * goldPrice;

    final totalAssets = _val(_cashCtrl) +
        goldValue +
        _val(_silverValueCtrl) +
        _val(_investmentsCtrl);
    final netWealth = (totalAssets - _val(_debtsCtrl)).clamp(0.0, double.infinity);
    final isDue = nisabValue > 0 && netWealth >= nisabValue;
    final zakatAmount = isDue ? netWealth * 0.025 : 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('حاسبة الزكاة')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          // Live Result Card
          IslamicPatternBackground(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    isDue ? 'تجب عليك الزكاة' : 'لم يبلغ المال النصاب بعد',
                    style: const TextStyle(
                      color: AppColors.goldLight,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${zakatAmount.toStringAsFixed(2)} ${state.currency}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'قيمة النصاب (٨٥ جرام ذهب عيار ٢٤): ${nisabValue.toStringAsFixed(0)} ${state.currency}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  const GoldOrnamentDivider(),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _SummaryMini(
                        label: 'إجمالي الأصول',
                        value: totalAssets.toStringAsFixed(0),
                      ),
                      _SummaryMini(
                        label: 'صافي الزكوي',
                        value: netWealth.toStringAsFixed(0),
                      ),
                      const _SummaryMini(
                        label: 'النسبة',
                        value: '٢.٥٪',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Currency & Gold price card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('إعدادات النصاب', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: _currencies.map((cur) {
                      return ChoiceChip(
                        label: Text(cur),
                        selected: state.currency == cur,
                        onSelected: (_) => state.setZakatPrefs(currency: cur),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _goldPriceCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (v) {
                      final parsed = double.tryParse(v);
                      if (parsed != null && parsed > 0) {
                        state.setZakatPrefs(goldPrice: parsed);
                      }
                    },
                    decoration: InputDecoration(
                      labelText:
                          'سعر جرام الذهب عيار ٢٤ اليوم (${state.currency})',
                      prefixIcon: const Icon(Icons.monetization_on_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Assets card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الأموال والمدخرات', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _numField(_cashCtrl, 'النقود والودائع البنكية (${state.currency})',
                      Icons.account_balance_wallet_outlined),
                  const SizedBox(height: 12),
                  _numField(_investmentsCtrl,
                      'الأسهم والبضائع التجارية (${state.currency})',
                      Icons.trending_up_rounded),
                  const SizedBox(height: 12),
                  _numField(_silverValueCtrl,
                      'قيمة الفضة المدخرة (${state.currency})',
                      Icons.diamond_outlined),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Gold card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الذهب المدخر (بالجرام)', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _numField(_gold24Ctrl, 'عيار ٢٤', Icons.auto_awesome),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _numField(_gold21Ctrl, 'عيار ٢١', Icons.auto_awesome),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _numField(_gold18Ctrl, 'عيار ١٨', Icons.auto_awesome),
                      ),
                    ],
                  ),
                  if (pureGoldGrams > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      'المكافئ من عيار ٢٤: ${pureGoldGrams.toStringAsFixed(1)} جرام (${goldValue.toStringAsFixed(0)} ${state.currency})',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Debts card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _numField(
                _debtsCtrl,
                'الديون المستحقة حالياً (${state.currency})',
                Icons.remove_circle_outline_rounded,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'ملاحظة: تجب الزكاة على المال البالغ للنصاب بعد مرور عام هجري كامل (حول). هذه الحاسبة إرشادية، ويُستحسن مراجعة دار الإفتاء للحالات الخاصة.',
            style: theme.textTheme.labelSmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _numField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      ),
    );
  }
}

class _SummaryMini extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryMini({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
