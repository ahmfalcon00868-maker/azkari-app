/// سياسة ترتيب نتائج البحث في الشاشة الرئيسية.
///
/// الترتيب المطلوب والمختبر: **الأذكار ← الأدعية ← القرآن (سور ثم آيات)**.
/// كانت النتائج تُعرض بترتيب معاكس (السور والآيات قبل الأذكار) وهو ما شكا منه
/// المستخدم. هذا الملف منطق خالص بلا واجهة، ليسهل اختباره ومنع الانحدار.
library;

enum SearchSection { azkar, duas, quran }

/// معرّف فئة الأدعية في `azkar_data.dart`.
const String kDuasCategoryId = 'supplications';

/// رتبة القسم في العرض (الأصغر يُعرض أولًا).
int searchSectionRank(SearchSection section) {
  switch (section) {
    case SearchSection.azkar:
      return 0;
    case SearchSection.duas:
      return 1;
    case SearchSection.quran:
      return 2;
  }
}

/// القسم الذي تنتمي إليه فئة ذكر معيّنة.
SearchSection searchSectionForCategory(String category) =>
    category == kDuasCategoryId ? SearchSection.duas : SearchSection.azkar;

/// ترتيب الأقسام كما يُعرض في الواجهة.
const List<SearchSection> kSearchSectionOrder = <SearchSection>[
  SearchSection.azkar,
  SearchSection.duas,
  SearchSection.quran,
];
