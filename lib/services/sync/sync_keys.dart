/// القائمة البيضاء الفعلية للمزامنة — مبنية على **المفاتيح الموجودة فعلًا في
/// الكود** ومصادر كتابتها (تحقق مباشر، لا تخمين):
///
/// | المفتاح | النوع | مكان الكتابة |
/// | --- | --- | --- |
/// | `tasbihLifetime` | int | `main.dart` (saveLightState / save) |
/// | `totalAzkarCompleted` | int | `main.dart` |
/// | `qada_days_done` | int | `more_screen.dart` |
/// | `customHabits` | JSON list | `tools_screen.dart` |
/// | `customAzkar` | JSON list | `main.dart` |
/// | `editedAzkarOverrides` | JSON map | `main.dart` |
/// | `bookmarkedSurahs` | StringList | `quran_screen.dart` |
/// | `deletedAzkarIds` | StringList | `main.dart` |
/// | `azkarState` | JSON list | `main.dart` (**المفضّلة فقط**) |
/// | `qada_days_total`, `lastQuranSurah`, `lastQuranAyah` | int | `more_screen` / `quran_screen` |
/// | `tasbihPhrase`, `quranReciterId`, `quranFontFamily` | String | `main.dart` / `quran_screen.dart` |
/// | `quranTajweedColors`, `volumeButtonsEnabled` | bool | `quran_screen.dart` / `main.dart` |
/// | `firstInstallDate` | String (min) | `main.dart` |
///
/// **مستثنى نهائيًا:** كل مفاتيح PRO والدفع، وهوية الجهاز/فيسبوك، وتفضيلات الجهاز
/// (`sabhaSkin`, `qiblaCityIdx`)، والمؤقتة اليومية (`task*`, `widget_*`, `seen*`,
/// `loyalty_*`, `friday_*`)، والمشتقة محليًا (`currentStreak`, `bestStreak`,
/// `lastActiveDate`, `tasbihCount` الجلسة الحالية).
class SyncKeys {
  SyncKeys._();

  // ── عدّادات تراكمية (عدّاد لكل جهاز) ────────────────────────────────
  static const String tasbihLifetime = 'tasbihLifetime';
  static const String totalAzkarCompleted = 'totalAzkarCompleted';
  static const String qadaDaysDone = 'qada_days_done';

  static const List<String> counters = <String>[
    tasbihLifetime,
    totalAzkarCompleted,
    qadaDaysDone,
  ];

  /// عدّادات تراكمية لا تنقص أبدًا في التطبيق (`+= 1` فقط، وأحيانًا `max`
  /// من الودجت). أي نقصان محلي هنا = كتابة قديمة من الذاكرة، وليس تصحيحًا،
  /// لذلك يُتجاهل ولا يُسجَّل كتصحيح.
  static const List<String> monotonicCounters = <String>[
    tasbihLifetime,
    totalAzkarCompleted,
  ];

  /// عدّادات يملك المستخدم تعديلها يدويًا (تصحيح نزولي مشروع).
  static const List<String> editableCounters = <String>[qadaDaysDone];

  // ── قيم مفردة (الأحدث يفوز) ─────────────────────────────────────────
  static const List<String> intValues = <String>[
    'qada_days_total',
    'lastQuranSurah',
    'lastQuranAyah',
  ];

  static const List<String> stringValues = <String>[
    'tasbihPhrase',
    'quranReciterId',
    'quranFontFamily',
  ];

  static const List<String> boolValues = <String>[
    'quranTajweedColors',
    'volumeButtonsEnabled',
  ];

  /// قيم تأخذ الأصغر دائمًا (لا تتغيّر للأمام).
  static const List<String> minValues = <String>['firstInstallDate'];

  // ── عناصر بمعرّف ثابت ──────────────────────────────────────────────
  /// قوائم JSON بلا معرّف حاليًا ⇒ يُضاف `id` مرة واحدة عند أول قراءة.
  static const String customAzkar = 'customAzkar';
  static const String customHabits = 'customHabits';

  static const List<String> jsonListItems = <String>[
    customAzkar,
    customHabits,
  ];

  /// خرائط JSON مفتاحها هو المعرّف أصلًا.
  static const String editedAzkarOverrides = 'editedAzkarOverrides';

  // ── مجموعات ────────────────────────────────────────────────────────
  static const String bookmarkedSurahs = 'bookmarkedSurahs';
  static const String deletedAzkarIds = 'deletedAzkarIds';

  static const List<String> setKeys = <String>[
    bookmarkedSurahs,
    deletedAzkarIds,
  ];

  /// مفاتيح المفضّلة داخل `azkarState` (مشتقّة، لا تُخزَّن منفصلة).
  static const String favoritesItemKey = 'favorites';
  static const String azkarState = 'azkarState';

  // ── تخزين محلي للطبقة نفسها (لا يُزامَن) ───────────────────────────
  static const String metaKey = 'azkari_sync_v2_meta';
  static const String deviceKey = 'azkari_sync_device_id';

  /// حقول العادات اليومية التي تبقى محلية.
  static const String habitDoneField = 'done';

  /// حظر صريح: يُستخدم في الاختبارات لمنع أي تسرّب مستقبلي.
  static const List<String> forbiddenExact = <String>[
    'is_azkari_pro',
    'pro_support_total_egp',
    'pro_fatiha_trial_used',
    'pro_contributor_badge',
    'pro_linked_devices_count',
    'azkari_last_payment_ref',
    'azkari_sync_v2_pushed_hash',
    'fbUserId',
    'azkari_device_uid',
    'sabhaSkin',
    'qiblaCityIdx',
    'userName',
    deviceKey,
    metaKey,
  ];

  static const List<String> forbiddenPrefixes = <String>[
    'pro_',
    'task',
    'widget_',
    'seen',
    'loyalty_',
    'friday_',
  ];

  static bool isForbidden(String key) {
    if (forbiddenExact.contains(key)) return true;
    for (final prefix in forbiddenPrefixes) {
      if (key.startsWith(prefix)) return true;
    }
    return false;
  }

  /// كل المفاتيح المسموح بوجودها في مستند المزامنة (وأي مفتاح خارجها يُسقَط
  /// عند فك ترميز أي مستند قادم، حتى لو كان مُلفّقًا).
  static final Set<String> synced = <String>{
    ...counters,
    ...intValues,
    ...stringValues,
    ...boolValues,
    ...minValues,
    ...jsonListItems,
    editedAzkarOverrides,
    ...setKeys,
    favoritesItemKey,
  };

  static bool isSynced(String key) => synced.contains(key);
}
