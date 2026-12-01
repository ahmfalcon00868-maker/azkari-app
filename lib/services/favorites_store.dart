import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/azkar_data.dart';

/// حفظ المفضلة **فورًا** (F11).
///
/// `saveLightState()` يؤجّل كتابة `azkarState` نحو 450ms؛ إغلاق التطبيق فورًا
/// بعد الضغط على النجمة قد يفقد الإضافة/الإزالة. هذا المسار يكتب المفتاح نفسه
/// (`azkarState`) بانتظار اكتمال الكتابة، بنفس صيغة التخزين القائمة:
/// قائمة `{id, count, favorite}` لكل عناصر `azkarList`.
///
/// لا يغيّر صيغة التخزين ولا يمسّ أي مفتاح آخر، ولا يحذف عناصر: يكتب القائمة
/// كاملة كما هي في الذاكرة.
class FavoritesStore {
  const FavoritesStore._();

  /// نفس المفتاح المستخدم في الحالة القائمة — لا مفتاح جديد.
  static const String key = 'azkarState';

  /// ترميز القائمة كاملة بنفس الصيغة التي يكتبها `saveAllState`/`saveLightState`.
  static String encode(Iterable<ZikrItem> items) =>
      jsonEncode(items.map((ZikrItem e) => e.toJson()).toList());

  /// يكتب القائمة كاملة وينتظر اكتمال الكتابة.
  static Future<bool> saveNow(
          SharedPreferences prefs, Iterable<ZikrItem> items) =>
      prefs.setString(key, encode(items));

  /// تفضيل/إزالة تفضيل عنصر واحد فقط دون المساس بغيره،
  /// ثم كتابة كاملة فورية. يعيد نتيجة الكتابة.
  static Future<bool> setFavoriteNow(
    SharedPreferences prefs,
    List<ZikrItem> items, {
    required int id,
    required bool favorite,
  }) {
    for (final ZikrItem item in items) {
      if (item.id == id) {
        item.favorite = favorite;
        break;
      }
    }
    return saveNow(prefs, items);
  }

  /// يقرأ ما حُفظ فعليًا في التخزين (للاختبار والتحقق).
  static List<Map<String, dynamic>> decode(String? raw) {
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    final Object? decoded = jsonDecode(raw);
    if (decoded is! List) return <Map<String, dynamic>>[];
    return decoded
        .whereType<Map<dynamic, dynamic>>()
        .map((Map<dynamic, dynamic> e) => e.cast<String, dynamic>())
        .toList(growable: false);
  }
}
