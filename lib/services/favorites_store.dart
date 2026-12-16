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
/// دالة كتابة واحدة (مفتاح/قيمة) تُرجع نجاح الكتابة.
/// تُمرَّر في الاختبارات لمحاكاة فشل `SharedPreferences.setString`.
typedef ZikrStateWriter = Future<bool> Function(String key, String value);

class FavoritesStore {
  const FavoritesStore._();

  /// نفس المفتاح المستخدم في الحالة القائمة — لا مفتاح جديد.
  static const String key = 'azkarState';

  /// ترميز القائمة كاملة بنفس الصيغة التي يكتبها `saveAllState`/`saveLightState`.
  static String encode(Iterable<ZikrItem> items) =>
      jsonEncode(items.map((ZikrItem e) => e.toJson()).toList());

  /// يكتب القائمة كاملة عبر دالة كتابة معلنة وينتظر اكتمالها.
  ///
  /// **`false` = فشل** (كذلك أي استثناء)، وليس نجاحًا: لا نتجاهل القيمة
  /// الراجعة من `SharedPreferences.setString`.
  static Future<bool> saveWith(
    Iterable<ZikrItem> items,
    ZikrStateWriter write,
  ) async {
    try {
      return await write(key, encode(items));
    } catch (_) {
      return false;
    }
  }

  /// يكتب القائمة كاملة وينتظر اكتمال الكتابة؛ `false` تعني فشل الحفظ.
  static Future<bool> saveNow(
          SharedPreferences prefs, Iterable<ZikrItem> items) =>
      saveWith(items, prefs.setString);

  /// تفضيل/إزالة تفضيل عنصر واحد فقط دون المساس بغيره، ثم كتابة كاملة فورية
  /// بانتظار النتيجة. عند فشل الحفظ يُعاد `favorite` إلى قيمته السابقة
  /// (تراجع في الذاكرة) وتُعاد `false` — لا تُعتبر العملية ناجحة.
  static Future<bool> setFavoriteNow(
    SharedPreferences prefs,
    List<ZikrItem> items, {
    required int id,
    required bool favorite,
    ZikrStateWriter? write,
  }) async {
    ZikrItem? target;
    for (final ZikrItem item in items) {
      if (item.id == id) {
        target = item;
        break;
      }
    }
    if (target == null) return false;
    final bool previous = target.favorite;
    target.favorite = favorite;
    final bool ok = await saveWith(items, write ?? prefs.setString);
    if (!ok) {
      target.favorite = previous;
    }
    return ok;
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
