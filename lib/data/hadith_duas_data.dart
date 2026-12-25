class HadithItem {
  final String id;
  final String text;
  final String narrator;
  final String source;
  final String topic;

  const HadithItem({
    required this.id,
    required this.text,
    required this.narrator,
    required this.source,
    required this.topic,
  });
}

class DuaItem {
  final String id;
  final String category;
  final String title;
  final String text;
  final String reference;

  const DuaItem({
    required this.id,
    required this.category,
    required this.title,
    required this.text,
    required this.reference,
  });
}

class HadithDuasData {
  HadithDuasData._();

  static const List<HadithItem> hadiths = [
    HadithItem(
      id: 'h1',
      text: '«إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى»',
      narrator: 'عن عمر بن الخطاب رضي الله عنه',
      source: 'متفق عليه',
      topic: 'النية والإخلاص',
    ),
    HadithItem(
      id: 'h2',
      text: '«خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ»',
      narrator: 'عن عثمان بن عفان رضي الله عنه',
      source: 'صحيح البخاري',
      topic: 'فضل القرآن',
    ),
    HadithItem(
      id: 'h3',
      text: '«مَن سَلَكَ طَرِيقًا يَلْتَمِسُ فيه عِلْمًا، سَهَّلَ اللَّهُ له به طَرِيقًا إلى الجَنَّةِ»',
      narrator: 'عن أبي هريرة رضي الله عنه',
      source: 'صحيح مسلم',
      topic: 'طلب العلم',
    ),
    HadithItem(
      id: 'h4',
      text: '«أَحَبُّ الْأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ»',
      narrator: 'عن عائشة رضي الله عنها',
      source: 'متفق عليه',
      topic: 'المداومة على الطاعة',
    ),
    HadithItem(
      id: 'h5',
      text: '«تَبَسُّمُكَ فِي وَجْهِ أَخِيكَ لَكَ صَدَقَةٌ»',
      narrator: 'عن أبي ذر رضي الله عنه',
      source: 'جامع الترمذي',
      topic: 'حسن الخلق',
    ),
    HadithItem(
      id: 'h6',
      text: '«الْكَلِمَةُ الطَّيِّبَةُ صَدَقَةٌ»',
      narrator: 'عن أبي هريرة رضي الله عنه',
      source: 'متفق عليه',
      topic: 'الكلمة الطيبة',
    ),
    HadithItem(
      id: 'h7',
      text: '«كَلِمَتَانِ خَفِيفَتَانِ عَلَى اللِّسَانِ، ثَقِيلَتَانِ فِي الْمِيزَانِ، حَبِيبَتَانِ إِلَى الرَّحْمَٰنِ: سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ»',
      narrator: 'عن أبي هريرة رضي الله عنه',
      source: 'متفق عليه',
      topic: 'فضل الذكر',
    ),
  ];

  static HadithItem get hadithOfTheDay {
    final day = DateTime.now().difference(DateTime(2026, 1, 1)).inDays.abs();
    return hadiths[day % hadiths.length];
  }

  static const List<String> duaCategories = [
    'الكل',
    'قرآنية',
    'نبوية',
    'الرزق والبركة',
    'الشفاء والفرج',
  ];

  static const List<DuaItem> duas = [
    DuaItem(
      id: 'd1',
      category: 'قرآنية',
      title: 'خيرية الدنيا والآخرة',
      text: '﴿رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ﴾',
      reference: 'سورة البقرة: ٢٠١',
    ),
    DuaItem(
      id: 'd2',
      category: 'قرآنية',
      title: 'الثبات على الهداية',
      text: '﴿رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِن لَّدُنكَ رَحْمَةً ۚ إِنَّكَ أَنتَ الْوَهَّابُ﴾',
      reference: 'سورة آل عمران: ٨',
    ),
    DuaItem(
      id: 'd3',
      category: 'قرآنية',
      title: 'شرح الصدر وتيسير الأمر',
      text: '﴿رَبِّ اشْرَحْ لِي صَدْرِي * وَيَسِّرْ لِي أَمْرِي﴾',
      reference: 'سورة طه: ٢٥-٢٦',
    ),
    DuaItem(
      id: 'd4',
      category: 'نبوية',
      title: 'دعاء الهداية والتقوى',
      text: '«اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى»',
      reference: 'صحيح مسلم',
    ),
    DuaItem(
      id: 'd5',
      category: 'نبوية',
      title: 'دعاء العفو',
      text: '«اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي»',
      reference: 'سنن الترمذي',
    ),
    DuaItem(
      id: 'd6',
      category: 'الرزق والبركة',
      title: 'الغنى بالحلال',
      text: '«اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ، وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ»',
      reference: 'سنن الترمذي',
    ),
    DuaItem(
      id: 'd7',
      category: 'الشفاء والفرج',
      title: 'دعاء الشفاء',
      text: '«اللَّهُمَّ رَبَّ النَّاسِ أَذْهِبِ الْبَاسَ، اشْفِهِ وَأَنْتَ الشَّافِي، لَا شِفَاءَ إِلَّا شِفَاؤُكَ، شِفَاءً لَا يُغَادِرُ سَقَمًا»',
      reference: 'متفق عليه',
    ),
    DuaItem(
      id: 'd8',
      category: 'الشفاء والفرج',
      title: 'دعاء تفريج الهم والكرب',
      text: '«لَا إِلَٰهَ إِلَّا أَنتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ الظَّالِمِينَ»',
      reference: 'سورة الأنبياء: ٨٧',
    ),
  ];
}
