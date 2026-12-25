class DhikrItem {
  final String text;
  final int targetCount;
  final String virtue;

  const DhikrItem({
    required this.text,
    required this.targetCount,
    this.virtue = '',
  });
}

class AdhkarCategory {
  final String id;
  final String titleAr;
  final List<DhikrItem> items;

  const AdhkarCategory({
    required this.id,
    required this.titleAr,
    required this.items,
  });
}

class TasbihPreset {
  final String phrase;
  final String meaning;
  final int defaultTarget;

  const TasbihPreset({
    required this.phrase,
    required this.meaning,
    this.defaultTarget = 33,
  });
}

class AdhkarData {
  AdhkarData._();

  static const List<TasbihPreset> tasbihPresets = [
    TasbihPreset(
      phrase: 'سُبْحَانَ اللَّهِ',
      meaning: 'تنزيه الله عن كل نقص',
      defaultTarget: 33,
    ),
    TasbihPreset(
      phrase: 'الْحَمْدُ لِلَّهِ',
      meaning: 'الثناء على الله بجميع المحامد',
      defaultTarget: 33,
    ),
    TasbihPreset(
      phrase: 'اللَّهُ أَكْبَرُ',
      meaning: 'الله أعظم من كل شيء',
      defaultTarget: 34,
    ),
    TasbihPreset(
      phrase: 'لَا إِلَٰهَ إِلَّا اللَّهُ',
      meaning: 'أفضل الذكر',
      defaultTarget: 100,
    ),
    TasbihPreset(
      phrase: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ',
      meaning: 'طلب المغفرة والرحمة',
      defaultTarget: 100,
    ),
    TasbihPreset(
      phrase: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
      meaning: 'الصلاة على النبي ﷺ',
      defaultTarget: 100,
    ),
    TasbihPreset(
      phrase: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      meaning: 'حُطّت خطاياه وإن كانت مثل زبد البحر',
      defaultTarget: 100,
    ),
  ];

  static const List<AdhkarCategory> categories = [
    AdhkarCategory(
      id: 'morning',
      titleAr: 'الصباح',
      items: [
        DhikrItem(
          text:
              'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.',
          targetCount: 1,
          virtue: 'رواه مسلم',
        ),
        DhikrItem(
          text:
              'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
          targetCount: 1,
          virtue: 'سيد الاستغفار — رواه البخاري',
        ),
        DhikrItem(
          text:
              'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
          targetCount: 3,
          virtue: 'لم يضره شيء — رواه أبو داود والترمذي',
        ),
        DhikrItem(
          text:
              'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا.',
          targetCount: 3,
          virtue: 'كان حقاً على الله أن يرضيه يوم القيامة',
        ),
        DhikrItem(
          text:
              'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.',
          targetCount: 7,
          virtue: 'كفاه الله ما أهمه',
        ),
        DhikrItem(
          text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
          targetCount: 100,
          virtue: 'لم يأت أحد يوم القيامة بأفضل مما جاء به',
        ),
        DhikrItem(
          text:
              'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا.',
          targetCount: 1,
          virtue: 'يُقال بعد الفجر',
        ),
      ],
    ),
    AdhkarCategory(
      id: 'evening',
      titleAr: 'المساء',
      items: [
        DhikrItem(
          text:
              'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.',
          targetCount: 1,
          virtue: 'رواه مسلم',
        ),
        DhikrItem(
          text:
              'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
          targetCount: 3,
          virtue: 'الحفظ من كل شر في الليل — رواه مسلم',
        ),
        DhikrItem(
          text:
              'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.',
          targetCount: 1,
          virtue: 'رواه الترمذي',
        ),
        DhikrItem(
          text:
              'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
          targetCount: 3,
          virtue: 'لم يضره شيء',
        ),
        DhikrItem(
          text:
              'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَىٰ نَفْسِي طَرْفَةَ عَيْنٍ.',
          targetCount: 3,
          virtue: 'رواه النسائي والحاكم',
        ),
        DhikrItem(
          text:
              'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَٰهَ إِلَّا أَنْتَ.',
          targetCount: 3,
          virtue: 'رواه أبو داود',
        ),
      ],
    ),
    AdhkarCategory(
      id: 'after_prayer',
      titleAr: 'بعد الصلاة',
      items: [
        DhikrItem(
          text: 'أَسْتَغْفِرُ اللَّهَ (ثلاثاً)، اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
          targetCount: 1,
          virtue: 'رواه مسلم',
        ),
        DhikrItem(
          text: 'سُبْحَانَ اللَّهِ.',
          targetCount: 33,
          virtue: 'من التسبيحات دبر كل صلاة',
        ),
        DhikrItem(
          text: 'الْحَمْدُ لِلَّهِ.',
          targetCount: 33,
          virtue: 'من التحميدات دبر كل صلاة',
        ),
        DhikrItem(
          text: 'اللَّهُ أَكْبَرُ.',
          targetCount: 33,
          virtue: 'من التكبيرات دبر كل صلاة',
        ),
        DhikrItem(
          text:
              'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.',
          targetCount: 1,
          virtue: 'تمام المائة — غُفرت خطاياه وإن كانت مثل زبد البحر',
        ),
        DhikrItem(
          text:
              'اللَّهُمَّ أَعِنِّي عَلَىٰ ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ.',
          targetCount: 1,
          virtue: 'وصية النبي ﷺ لمعاذ بن جبل',
        ),
      ],
    ),
    AdhkarCategory(
      id: 'sleep',
      titleAr: 'النوم',
      items: [
        DhikrItem(
          text: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.',
          targetCount: 1,
          virtue: 'رواه البخاري',
        ),
        DhikrItem(
          text: 'سُبْحَانَ اللَّهِ (٣٣)، الْحَمْدُ لِلَّهِ (٣٣)، اللَّهُ أَكْبَرُ (٣٤).',
          targetCount: 1,
          virtue: 'خير من خادم — متفق عليه',
        ),
        DhikrItem(
          text: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.',
          targetCount: 3,
          virtue: 'رواه أبو داود والترمذي',
        ),
        DhikrItem(
          text:
              'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ.',
          targetCount: 1,
          virtue: 'متفق عليه',
        ),
      ],
    ),
  ];
}
