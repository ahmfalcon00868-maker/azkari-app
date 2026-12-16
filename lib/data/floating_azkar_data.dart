/// قاعدة أذكار الذكر العائم — محلية بالكامل (Offline-first)، بلا شبكة ولا
/// تخزين بعيد، وكل ذكر فيها مصحوب بمصدره ودرجته.
///
/// قواعد التحرير:
/// 1) لا نص بلا مصدر: كل نص إما آية من القرآن الكريم بسورتها وآيتها، أو ذكر
///    نبوي من الصحيحين أو السنن مع بيان درجته (صحيح/حسن) على وجه الإجمال.
/// 2) لا اختلاق ولا نسبة نص للنبي ﷺ بلا تخريج.
/// 3) التمييز بين الوحيين: [FloatingZikr.kind] يفصل القرآن عن الحديث، ويظهر
///    المصدر على البطاقة نفسها.
/// 4) القائمة قابلة للتوسع: أضف عنصرًا فقط، والاختيار (Shuffle Bag في Kotlin)
///    يوزّع الجديد تلقائيًا على الدورات دون تعديل كود.
///
/// ملاحظة أمانة: اكتُفي بأسماء المصادر (البخاري، مسلم، أبو داود، الترمذي،
/// ابن ماجه، أحمد) دون أرقام الحديث عن قصد، لأن ذكر رقم خاطئ أوهم للقارئ من
/// إغفاله. الدرجات المذكورة هي المشهورة عند أهل العلم لهذه النصوص.
library;

/// نوع النص: قرآن كريم أو ذكر نبوي.
enum FloatingZikrKind {
  /// آية قرآنية.
  quran,

  /// ذكر/دعاء نبوي.
  hadith,
}

/// ذكر واحد في قاعدة الذكر العائم.
class FloatingZikr {
  const FloatingZikr({
    required this.text,
    required this.source,
    required this.category,
    required this.kind,
  });

  /// النص المعروض.
  final String text;

  /// المصدر/التخريج المعروض تحت النص.
  final String source;

  /// التصنيف المستخدم في توزيع الاختيار (لا يُعرض للمستخدم).
  final String category;

  /// قرآن أم حديث.
  final FloatingZikrKind kind;

  Map<String, String> toChannelMap() => <String, String>{
        'text': text,
        'source': source,
        'category': category,
      };
}

/// أسماء التصنيفات (توزيع التناوب في الاختيار).
class FloatingZikrCategory {
  static const String quran = 'quran';
  static const String tasbih = 'tasbih';
  static const String istighfar = 'istighfar';
  static const String salawat = 'salawat';
  static const String morning = 'morning';
  static const String evening = 'evening';
  static const String prophetic = 'prophetic';
  static const String sleep = 'sleep';
  static const String prayer = 'prayer';
}

const String _quran = 'القرآن الكريم';
const String _muttafaq = 'متفق عليه — البخاري ومسلم';

/// قاعدة الأذكار (قابلة للتوسع: أضف عناصر جديدة في أي موضع).
const List<FloatingZikr> kFloatingZikrDatabase = <FloatingZikr>[
  // ─── القرآن الكريم ───────────────────────────────────────────
  FloatingZikr(
    text: 'فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ',
    source: _quran + ' — البقرة: 152',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'يَا أَيُّهَا الَّذِينَ آمَنُوا اذْكُرُوا اللَّهَ ذِكْرًا كَثِيرًا',
    source: _quran + ' — الأحزاب: 41',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'وَسَبِّحُوهُ بُكْرَةً وَأَصِيلًا',
    source: _quran + ' — الأحزاب: 42',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'فَسُبْحَانَ اللَّهِ حِينَ تُمْسُونَ وَحِينَ تُصْبِحُونَ',
    source: _quran + ' — الروم: 17',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'وَلَهُ الْحَمْدُ فِي السَّمَاوَاتِ وَالْأَرْضِ وَعَشِيًّا وَحِينَ تُظْهِرُونَ',
    source: _quran + ' — الروم: 18',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
    source: _quran + ' — الأنبياء: 87',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
    source: _quran + ' — التوبة: 129',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'وَمَنْ يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ',
    source: _quran + ' — الطلاق: 3',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبِّ زِدْنِي عِلْمًا',
    source: _quran + ' — طه: 114',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    source: _quran + ' — البقرة: 201',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً إِنَّكَ أَنْتَ الْوَهَّابُ',
    source: _quran + ' — آل عمران: 8',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبِّ اجْعَلْنِي مُقِيمَ الصَّلَاةِ وَمِنْ ذُرِّيَّتِي رَبَّنَا وَتَقَبَّلْ دُعَاءِ',
    source: _quran + ' — إبراهيم: 40',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبَّنَا آتِنَا مِنْ لَدُنْكَ رَحْمَةً وَهَيِّئْ لَنَا مِنْ أَمْرِنَا رَشَدًا',
    source: _quran + ' — الكهف: 10',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي',
    source: _quran + ' — طه: 25-26',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'وَاذْكُرْ رَبَّكَ إِذَا نَسِيتَ',
    source: _quran + ' — الكهف: 24',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا',
    source: _quran + ' — الشرح: 5',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبَّنَا اغْفِرْ لَنَا ذُنُوبَنَا وَإِسْرَافَنَا فِي أَمْرِنَا وَثَبِّتْ أَقْدَامَنَا',
    source: _quran + ' — آل عمران: 147',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبَّنَا ظَلَمْنَا أَنْفُسَنَا وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ',
    source: _quran + ' — الأعراف: 23',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبَّنَا تُبْ عَلَيْنَا إِنَّكَ أَنْتَ التَّوَّابُ الرَّحِيمُ',
    source: _quran + ' — البقرة: 128',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبِّ اغْفِرْ لِي وَلِوَالِدَيَّ وَلِمَنْ دَخَلَ بَيْتِيَ مُؤْمِنًا',
    source: _quran + ' — نوح: 28',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'لَئِنْ شَكَرْتُمْ لَأَزِيدَنَّكُمْ',
    source: _quran + ' — إبراهيم: 7',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'وَأَقِمِ الصَّلَاةَ لِذِكْرِي',
    source: _quran + ' — طه: 14',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'وَالذَّاكِرِينَ اللَّهَ كَثِيرًا وَالذَّاكِرَاتِ أَعَدَّ اللَّهُ لَهُمْ مَغْفِرَةً وَأَجْرًا عَظِيمًا',
    source: _quran + ' — الأحزاب: 35',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ إِنَّهُ كَانَ تَوَّابًا',
    source: _quran + ' — النصر: 3',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'يَا أَيُّهَا الَّذِينَ آمَنُوا اسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ إِنَّ اللَّهَ مَعَ الصَّابِرِينَ',
    source: _quran + ' — البقرة: 153',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبِّ لَا تَذَرْنِي فَرْدًا وَأَنْتَ خَيْرُ الْوَارِثِينَ',
    source: _quran + ' — الأنبياء: 89',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبِّ هَبْ لِي مِنْ لَدُنْكَ ذُرِّيَّةً طَيِّبَةً إِنَّكَ سَمِيعُ الدُّعَاءِ',
    source: _quran + ' — آل عمران: 38',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا',
    source: _quran + ' — البقرة: 286',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبَّنَا اصْرِفْ عَنَّا عَذَابَ جَهَنَّمَ إِنَّ عَذَابَهَا كَانَ غَرَامًا',
    source: _quran + ' — الفرقان: 65',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),
  FloatingZikr(
    text: 'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
    source: _quran + ' — الفرقان: 74',
    category: FloatingZikrCategory.quran,
    kind: FloatingZikrKind.quran,
  ),

  // ─── التسبيح والتحميد والتهليل والتكبير ──────────────────────
  const FloatingZikr(
    text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    source: _muttafaq,
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'سُبْحَانَ اللَّهِ الْعَظِيمِ',
    source: _muttafaq,
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
    source: _muttafaq,
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    source: _muttafaq,
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    source: _muttafaq,
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'سُبْحَانَ اللَّهِ وَالْحَمْدُ لِلَّهِ وَلَا إِلَهَ إِلَّا اللَّهُ وَاللَّهُ أَكْبَرُ',
    source: 'رواه مسلم (الباقيات الصالحات)',
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'لَا إِلَهَ إِلَّا اللَّهُ الْعَظِيمُ الْحَلِيمُ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ الْعَرْشِ الْعَظِيمِ',
    source: _muttafaq + ' (دعاء الكرب)',
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ يُحْيِي وَيُمِيتُ وَهُوَ حَيٌّ لَا يَمُوتُ بِيَدِهِ الْخَيْرُ',
    source: 'رواه الترمذي — حسن',
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُ أَكْبَرُ كَبِيرًا، وَالْحَمْدُ لِلَّهِ كَثِيرًا، وَسُبْحَانَ اللَّهِ بُكْرَةً وَأَصِيلًا',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'سُبْحَانَ اللَّهِ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'الْحَمْدُ لِلَّهِ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُ أَكْبَرُ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'لَا إِلَهَ إِلَّا اللَّهُ',
    source: 'رواه مسلم (أفضل الذكر)',
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'سُبُّوحٌ قُدُّوسٌ رَبُّ الْمَلَائِكَةِ وَالرُّوحِ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.tasbih,
    kind: FloatingZikrKind.hadith,
  ),

  // ─── الاستغفار والتوبة ──────────────────────────────────────
  const FloatingZikr(
    text: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
    source: _muttafaq,
    category: FloatingZikrCategory.istighfar,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ وَأَتُوبُ إِلَيْهِ',
    source: 'رواه أبو داود — صحيح',
    category: FloatingZikrCategory.istighfar,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي',
    source: 'رواه البخاري (سيد الاستغفار)',
    category: FloatingZikrCategory.istighfar,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'رَبِّ اغْفِرْ لِي وَتُبْ عَلَيَّ إِنَّكَ أَنْتَ التَّوَّابُ الْغَفُورُ',
    source: 'رواه الترمذي — صحيح',
    category: FloatingZikrCategory.istighfar,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ اغْفِرْ لِي ذَنْبِي كُلَّهُ، دِقَّهُ وَجِلَّهُ، وَأَوَّلَهُ وَآخِرَهُ، وَعَلَانِيَتَهُ وَسِرَّهُ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.istighfar,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي ظُلْمًا كَثِيرًا، وَلَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ، فَاغْفِرْ لِي مَغْفِرَةً مِنْ عِنْدِكَ وَارْحَمْنِي',
    source: _muttafaq,
    category: FloatingZikrCategory.istighfar,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ أَنْ أُشْرِكَ بِكَ وَأَنَا أَعْلَمُ، وَأَسْتَغْفِرُكَ لِمَا لَا أَعْلَمُ',
    source: 'رواه أحمد — حسن',
    category: FloatingZikrCategory.istighfar,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'يَا حَيُّ يَا قَيُّومُ لَا إِلَهَ إِلَّا أَنْتَ أَسْتَغْفِرُكَ وَأَتُوبُ إِلَيْكَ',
    source: 'رواه الترمذي — حسن',
    category: FloatingZikrCategory.istighfar,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ اغْفِرْ لِي وَارْحَمْنِي وَاهْدِنِي وَعَافِنِي وَارْزُقْنِي',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.istighfar,
    kind: FloatingZikrKind.hadith,
  ),

  // ─── الصلاة على النبي ﷺ ────────────────────────────────────
  const FloatingZikr(
    text: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ',
    source: _muttafaq + ' (الصلاة الإبراهيمية)',
    category: FloatingZikrCategory.salawat,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى أَزْوَاجِهِ وَذُرِّيَّتِهِ، كَمَا صَلَّيْتَ عَلَى آلِ إِبْرَاهِيمَ، وَبَارِكْ عَلَى مُحَمَّدٍ وَعَلَى أَزْوَاجِهِ وَذُرِّيَّتِهِ، كَمَا بَارَكْتَ عَلَى آلِ إِبْرَاهِيمَ',
    source: _muttafaq,
    category: FloatingZikrCategory.salawat,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ عَبْدِكَ وَرَسُولِكَ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ',
    source: _muttafaq,
    category: FloatingZikrCategory.salawat,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ وَبَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ',
    source: _muttafaq,
    category: FloatingZikrCategory.salawat,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'صَلَّى اللَّهُ عَلَى مُحَمَّدٍ وَسَلَّمَ',
    source: 'رواه مسلم في فضل الصلاة على النبي',
    category: FloatingZikrCategory.salawat,
    kind: FloatingZikrKind.hadith,
  ),

  // ─── أذكار الصباح ──────────────────────────────────────────
  const FloatingZikr(
    text: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.morning,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ',
    source: 'رواه الترمذي — حسن',
    category: FloatingZikrCategory.morning,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا',
    source: 'رواه أبو داود — حسن',
    category: FloatingZikrCategory.morning,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
    source: 'رواه أبو داود والترمذي — صحيح',
    category: FloatingZikrCategory.morning,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ',
    source: 'رواه أبو داود — حسن',
    category: FloatingZikrCategory.morning,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي',
    source: 'رواه أبو داود وابن ماجه — صحيح',
    category: FloatingZikrCategory.morning,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا',
    source: 'رواه ابن ماجه — حسن',
    category: FloatingZikrCategory.morning,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَصْبَحْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَهَ إِلَّا أَنْتَ، وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّدًا عَبْدُكَ وَرَسُولُكَ',
    source: 'رواه أبو داود — حسن',
    category: FloatingZikrCategory.morning,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.morning,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
    source: 'رواه البخاري',
    category: FloatingZikrCategory.morning,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ مَا أَصْبَحَ بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ',
    source: 'رواه أبو داود — حسن',
    category: FloatingZikrCategory.morning,
    kind: FloatingZikrKind.hadith,
  ),

  // ─── أذكار المساء ──────────────────────────────────────────
  const FloatingZikr(
    text: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.evening,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ',
    source: 'رواه الترمذي — حسن',
    category: FloatingZikrCategory.evening,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَمْسَيْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَهَ إِلَّا أَنْتَ، وَحْدَكَ لَا شَرِيكَ لَكَ',
    source: 'رواه أبو داود — حسن',
    category: FloatingZikrCategory.evening,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ مَا أَمْسَى بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ',
    source: 'رواه أبو داود — حسن',
    category: FloatingZikrCategory.evening,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفَقْرِ، وَأَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ',
    source: 'رواه أبو داود — حسن',
    category: FloatingZikrCategory.evening,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ زَوَالِ نِعْمَتِكَ، وَتَحَوُّلِ عَافِيَتِكَ، وَفُجَاءَةِ نِقْمَتِكَ، وَجَمِيعِ سَخَطِكَ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.evening,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ جَهْدِ الْبَلَاءِ، وَدَرَكِ الشَّقَاءِ، وَسُوءِ الْقَضَاءِ، وَشَمَاتَةِ الْأَعْدَاءِ',
    source: _muttafaq,
    category: FloatingZikrCategory.evening,
    kind: FloatingZikrKind.hadith,
  ),

  // ─── أدعية نبوية عامة ──────────────────────────────────────
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ أَصْلِحْ لِي دِينِي الَّذِي هُوَ عِصْمَةُ أَمْرِي، وَأَصْلِحْ لِي دُنْيَايَ الَّتِي فِيهَا مَعَاشِي، وَأَصْلِحْ لِي آخِرَتِي الَّتِي فِيهَا مَعَادِي',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
    source: 'رواه الترمذي — حسن',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ مُصَرِّفَ الْقُلُوبِ صَرِّفْ قُلُوبَنَا عَلَى طَاعَتِكَ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عِلْمٍ لَا يَنْفَعُ، وَمِنْ قَلْبٍ لَا يَخْشَعُ، وَمِنْ دُعَاءٍ لَا يُسْمَعُ، وَمِنْ نَفْسٍ لَا تَشْبَعُ',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْجَنَّةَ وَأَعُوذُ بِكَ مِنَ النَّارِ',
    source: 'رواه أبو داود — صحيح',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ بِأَنَّكَ أَنْتَ اللَّهُ الْأَحَدُ الصَّمَدُ الَّذِي لَمْ يَلِدْ وَلَمْ يُولَدْ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ',
    source: 'رواه أبو داود — صحيح',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الثَّبَاتَ فِي الْأَمْرِ، وَالْعَزِيمَةَ عَلَى الرُّشْدِ',
    source: 'رواه الترمذي والنسائي — حسن',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ اهْدِنِي وَسَدِّدْنِي',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ آتِ نَفْسِي تَقْوَاهَا، وَزَكِّهَا أَنْتَ خَيْرُ مَنْ زَكَّاهَا، أَنْتَ وَلِيُّهَا وَمَوْلَاهَا',
    source: 'رواه مسلم',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْبَرَصِ وَالْجُنُونِ وَالْجُذَامِ وَمِنْ سَيِّئِ الْأَسْقَامِ',
    source: 'رواه أبو داود — صحيح',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ اغْفِرْ لِي مَا قَدَّمْتُ وَمَا أَخَّرْتُ، وَمَا أَسْرَرْتُ وَمَا أَعْلَنْتُ، وَمَا أَسْرَفْتُ، وَمَا أَنْتَ أَعْلَمُ بِهِ مِنِّي',
    source: _muttafaq,
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ، وَمِنْ عَذَابِ جَهَنَّمَ، وَمِنْ فِتْنَةِ الْمَحْيَا وَالْمَمَاتِ، وَمِنْ شَرِّ فِتْنَةِ الْمَسِيحِ الدَّجَّالِ',
    source: _muttafaq,
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ',
    source: 'رواه أبو داود — صحيح',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْعَجْزِ وَالْكَسَلِ، وَالْجُبْنِ وَالْبُخْلِ، وَالْهَرَمِ وَالْقَسْوَةِ وَالْغَفْلَةِ',
    source: 'رواه مسلم (بمعناه)',
    category: FloatingZikrCategory.prophetic,
    kind: FloatingZikrKind.hadith,
  ),

  // ─── أذكار النوم ───────────────────────────────────────────
  const FloatingZikr(
    text: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
    source: 'رواه البخاري',
    category: FloatingZikrCategory.sleep,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ',
    source: 'رواه أبو داود — صحيح',
    category: FloatingZikrCategory.sleep,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'اللَّهُمَّ أَسْلَمْتُ نَفْسِي إِلَيْكَ، وَوَجَّهْتُ وَجْهِي إِلَيْكَ، وَفَوَّضْتُ أَمْرِي إِلَيْكَ، وَأَلْجَأْتُ ظَهْرِي إِلَيْكَ، رَغْبَةً وَرَهْبَةً إِلَيْكَ',
    source: _muttafaq,
    category: FloatingZikrCategory.sleep,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'سُبْحَانَ اللَّهِ ثَلَاثًا وَثَلَاثِينَ، وَالْحَمْدُ لِلَّهِ ثَلَاثًا وَثَلَاثِينَ، وَاللَّهُ أَكْبَرُ أَرْبَعًا وَثَلَاثِينَ',
    source: _muttafaq,
    category: FloatingZikrCategory.sleep,
    kind: FloatingZikrKind.hadith,
  ),

  // ─── أذكار الصلاة ──────────────────────────────────────────
  const FloatingZikr(
    text: 'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
    source: 'رواه أبو داود — صحيح (في الركوع)',
    category: FloatingZikrCategory.prayer,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'سُبْحَانَ رَبِّيَ الْأَعْلَى',
    source: 'رواه أبو داود — صحيح (في السجود)',
    category: FloatingZikrCategory.prayer,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'رَبَّنَا وَلَكَ الْحَمْدُ حَمْدًا كَثِيرًا طَيِّبًا مُبَارَكًا فِيهِ',
    source: 'رواه البخاري',
    category: FloatingZikrCategory.prayer,
    kind: FloatingZikrKind.hadith,
  ),
  const FloatingZikr(
    text: 'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ، وَتَبَارَكَ اسْمُكَ، وَتَعَالَى جَدُّكَ، وَلَا إِلَهَ غَيْرُكَ',
    source: 'رواه أبو داود — صحيح (دعاء الاستفتاح)',
    category: FloatingZikrCategory.prayer,
    kind: FloatingZikrKind.hadith,
  ),
];

/// عناصر القناة الأصلية (نفس ترتيب القاعدة؛ الترتيب لا يحدد الظهور لأن
/// الاختيار في الخدمة يستخدم Shuffle Bag).
List<Map<String, String>> floatingZikrChannelItems() =>
    kFloatingZikrDatabase.map((z) => z.toChannelMap()).toList(growable: false);
