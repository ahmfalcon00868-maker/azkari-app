import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azkari/data/azkar_data.dart';
import 'package:azkari/services/favorites_store.dart';

ZikrItem zikr({
  required int id,
  int count = 0,
  int target = 3,
  bool favorite = false,
}) =>
    ZikrItem(
      id: id,
      category: 'morning',
      categoryLabel: 'أذكار الصباح',
      text: 'ذكر $id',
      source: 'مصدر',
      target: target,
      count: count,
      favorite: favorite,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('F11 — الحفظ الفوري للمفضلة', () {
    test('يكتب مفتاح azkarState نفسه (لا مفتاح جديد)', () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[zikr(id: 1, favorite: true)];

      final ok = await FavoritesStore.saveNow(prefs, items);

      expect(ok, isTrue);
      expect(prefs.getString('azkarState'), isNotNull);
      expect(FavoritesStore.key, 'azkarState');
      // لا مفاتيح أخرى تُكتب من هذا المسار.
      expect(prefs.getKeys(), <String>{'azkarState'});
    });

    test('الكتابة تكتمل قبل عودة الدالة (لا مؤقّت تأجيل)', () async {
      final prefs = await SharedPreferences.getInstance();
      await FavoritesStore.saveNow(prefs, <ZikrItem>[zikr(id: 1)]);

      // فورًا بعد await: القيمة موجودة في التخزين.
      final saved = FavoritesStore.decode(prefs.getString('azkarState'));
      expect(saved, hasLength(1));
      expect(saved.single['id'], 1);
    });

    test('إضافة تفضيل تحفظ القائمة كاملة بلا فقدان عناصر أو تغيير عدادات',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[
        zikr(id: 1, count: 7, favorite: false),
        zikr(id: 2, count: 3, favorite: true),
        zikr(id: 3, count: 0, favorite: false),
      ];

      await FavoritesStore.setFavoriteNow(prefs, items, id: 1, favorite: true);

      final saved = FavoritesStore.decode(prefs.getString('azkarState'));
      expect(saved.map((e) => e['id']).toList(), <int>[1, 2, 3]);
      expect(saved.map((e) => e['count']).toList(), <int>[7, 3, 0]);
      expect(saved.map((e) => e['favorite']).toList(), <bool>[true, true, false]);
    });

    test('إزالة تفضيل تحفظ القائمة كاملة وتُبقي بقية المفضلات والعدادات',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[
        zikr(id: 11, count: 5, favorite: true),
        zikr(id: 22, count: 2, favorite: true),
        zikr(id: 33, count: 9, favorite: false),
      ];

      await FavoritesStore.setFavoriteNow(prefs, items, id: 11, favorite: false);

      final saved = FavoritesStore.decode(prefs.getString('azkarState'));
      expect(saved.map((e) => e['id']).toList(), <int>[11, 22, 33]);
      expect(saved.map((e) => e['count']).toList(), <int>[5, 2, 9]);
      expect(saved.map((e) => e['favorite']).toList(), <bool>[false, true, false]);
      // الذكر نفسه لم يُحذف من القائمة.
      expect(saved, hasLength(3));
    });

    test('الكتابة الفورية تستبدل القيمة السابقة بالكامل (لا دمج جزئي)', () async {
      final prefs = await SharedPreferences.getInstance();
      await FavoritesStore.saveNow(
        prefs,
        <ZikrItem>[zikr(id: 1, favorite: true), zikr(id: 2)],
      );
      await FavoritesStore.saveNow(prefs, <ZikrItem>[zikr(id: 2, favorite: true)]);

      final saved = FavoritesStore.decode(prefs.getString('azkarState'));
      expect(saved.map((e) => e['id']).toList(), <int>[2]);
      expect(saved.single['favorite'], isTrue);
    });

    test('الترميز يطابق صيغة التخزين القائمة (id/count/favorite)', () async {
      final items = <ZikrItem>[zikr(id: 4, count: 2, favorite: true)];
      final encoded = FavoritesStore.encode(items);
      final decoded = jsonDecode(encoded) as List<dynamic>;
      expect(decoded.single, <String, dynamic>{
        'id': 4,
        'count': 2,
        'favorite': true,
      });
    });

    test('قيمة غير صالحة أو فارغة تُقرأ كقائمة فارغة بلا استثناء', () {
      expect(FavoritesStore.decode(null), isEmpty);
      expect(FavoritesStore.decode(''), isEmpty);
      expect(FavoritesStore.decode('{}'), isEmpty);
    });

    test('معرّف غير موجود: لا تغيير ولا كتابة، ويعيد false', () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[zikr(id: 1, count: 4, favorite: true)];

      final ok =
          await FavoritesStore.setFavoriteNow(prefs, items, id: 999, favorite: false);

      expect(ok, isFalse);
      expect(items.single.favorite, isTrue);
      expect(prefs.getString('azkarState'), isNull);
    });

    test('نجاح الكتابة يعيد true ويخزّن القائمة كاملة', () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[
        zikr(id: 1, count: 3, favorite: false),
        zikr(id: 2, count: 8, favorite: true),
      ];

      final ok =
          await FavoritesStore.setFavoriteNow(prefs, items, id: 1, favorite: true);

      expect(ok, isTrue);
      final saved = FavoritesStore.decode(prefs.getString('azkarState'));
      expect(saved.map((e) => e['favorite']).toList(), <bool>[true, true]);
      expect(saved.map((e) => e['count']).toList(), <int>[3, 8]);
    });

    test('فشل الكتابة (false) يُعامل كفشل: لا يُتجاهل ولا يُحفظ', () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[zikr(id: 5, count: 2, favorite: true)];

      final ok = await FavoritesStore.setFavoriteNow(
        prefs,
        items,
        id: 5,
        favorite: false,
        write: (String key, String value) async => false,
      );

      expect(ok, isFalse);
      // تراجع في الذاكرة: العنصر بقي مفضلًا.
      expect(items.single.favorite, isTrue);
      // لا شيء كُتب في التخزين: لا فقدان للتفضيل.
      expect(prefs.getString('azkarState'), isNull);
    });

    test('فشل الكتابة لا يمسّ بقية القائمة ولا العدادات', () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[
        zikr(id: 1, count: 7, favorite: true),
        zikr(id: 2, count: 4, favorite: true),
        zikr(id: 3, count: 1, favorite: false),
      ];
      // حالة سابقة محفوظة بنجاح.
      await FavoritesStore.saveNow(prefs, items);
      final before = prefs.getString('azkarState');

      final ok = await FavoritesStore.setFavoriteNow(
        prefs,
        items,
        id: 1,
        favorite: false,
        write: (String key, String value) async => false,
      );

      expect(ok, isFalse);
      expect(items.map((e) => e.favorite).toList(), <bool>[true, true, false]);
      expect(items.map((e) => e.count).toList(), <int>[7, 4, 1]);
      expect(items.map((e) => e.id).toList(), <int>[1, 2, 3]);
      // التخزين كما هو تمامًا (لم تُكتب نسخة ناقصة).
      expect(prefs.getString('azkarState'), before);
    });

    test('استثناء أثناء الكتابة يُعامل كفشل ولا يرمي للخارج', () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[zikr(id: 9, count: 5, favorite: true)];

      final ok = await FavoritesStore.setFavoriteNow(
        prefs,
        items,
        id: 9,
        favorite: false,
        write: (String key, String value) async =>
            throw StateError('disk full'),
      );

      expect(ok, isFalse);
      expect(items.single.favorite, isTrue);
      expect(prefs.getString('azkarState'), isNull);
    });

    test('saveWith: تُعيد ما ترجعه الكتابة بالضبط', () async {
      final items = <ZikrItem>[zikr(id: 1)];
      expect(
        await FavoritesStore.saveWith(items, (k, v) async => true),
        isTrue,
      );
      expect(
        await FavoritesStore.saveWith(items, (k, v) async => false),
        isFalse,
      );
      expect(
        await FavoritesStore.saveWith(
            items, (k, v) async => throw Exception('boom')),
        isFalse,
      );
    });

    test('saveNow تُعيد bool ولا تتجاهل نتيجة setString', () async {
      final prefs = await SharedPreferences.getInstance();
      final ok = await FavoritesStore.saveNow(prefs, <ZikrItem>[zikr(id: 2)]);
      expect(ok, isTrue);
      expect(prefs.getString('azkarState'), isNotNull);
    });
  });

  group('F11 — تعارض الحفظ المؤجّل (saveLightState / 450ms) مع الفوري', () {
    // محاكاة ما يفعله saveLightState بعد 450ms: قراءة الحالة الحالية من الذاكرة
    // وكتابتها عبر نفس الترميز (azkarList.map(toJson)).
    Future<bool> deferredWrite(
      SharedPreferences prefs,
      List<ZikrItem> items,
    ) async {
      await Future<void>.delayed(const Duration(milliseconds: 460));
      return FavoritesStore.saveWith(items, prefs.setString);
    }

    test('فشل الحفظ الفوري لا يُفسد الكتابة المؤجّلة اللاحقة (التخزين يبقى مطابقًا)',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[
        zikr(id: 11, count: 5, favorite: true),
        zikr(id: 22, count: 2, favorite: true),
        zikr(id: 33, count: 9, favorite: false),
      ];
      await FavoritesStore.saveNow(prefs, items); // حالة محفوظة سليمة
      final String before = prefs.getString('azkarState')!;

      // محاولة إزالة تفضيل تفشل (كتابة false).
      final bool ok = await FavoritesStore.setFavoriteNow(
        prefs,
        items,
        id: 11,
        favorite: false,
        write: (String key, String value) async => false,
      );
      expect(ok, isFalse);

      // المؤقّت المؤجّل يعمل بعدها: يكتب الحالة الحالية (بعد التراجع).
      final bool okDeferred = await deferredWrite(prefs, items);

      expect(okDeferred, isTrue);
      expect(prefs.getString('azkarState'), before,
          reason: 'الكتابة المؤجّلة يجب أن تكتب نفس الحالة السليمة حرفيًا');
      final saved = FavoritesStore.decode(prefs.getString('azkarState'));
      expect(saved.map((e) => e['favorite']).toList(), <bool>[true, true, false]);
      expect(saved.map((e) => e['count']).toList(), <int>[5, 2, 9]);
    });

    test('بعد نجاح الإزالة: الكتابة المؤجّلة لا تعيد التفضيل المحذوف', () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[
        zikr(id: 11, count: 5, favorite: true),
        zikr(id: 22, count: 2, favorite: true),
      ];
      await FavoritesStore.saveNow(prefs, items);

      final bool ok =
          await FavoritesStore.setFavoriteNow(prefs, items, id: 11, favorite: false);
      expect(ok, isTrue);
      final String afterImmediate = prefs.getString('azkarState')!;

      final bool okDeferred = await deferredWrite(prefs, items);

      expect(okDeferred, isTrue);
      expect(prefs.getString('azkarState'), afterImmediate);
      final saved = FavoritesStore.decode(prefs.getString('azkarState'));
      expect(saved.map((e) => e['favorite']).toList(), <bool>[false, true]);
      expect(saved.map((e) => e['count']).toList(), <int>[5, 2]);
    });

    test('تقدّم العدادات أثناء الفشل يُحفظ كما هو (لا تراجع للعدادات)', () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[
        zikr(id: 11, count: 5, favorite: true),
        zikr(id: 22, count: 2, favorite: true),
      ];
      await FavoritesStore.saveNow(prefs, items);

      final bool ok = await FavoritesStore.setFavoriteNow(
        prefs,
        items,
        id: 11,
        favorite: false,
        write: (String key, String value) async => false,
      );
      expect(ok, isFalse);

      // القارئ يزيد عدّاد ذكر آخر أثناء نفس الجلسة.
      items[1].count = 7;
      await deferredWrite(prefs, items);

      final saved = FavoritesStore.decode(prefs.getString('azkarState'));
      expect(saved.map((e) => e['count']).toList(), <int>[5, 7],
          reason: 'العدادات الحديثة تُحفظ، والتراجع لا يمسّها');
      expect(saved.map((e) => e['favorite']).toList(), <bool>[true, true],
          reason: 'الفشل يعيد التفضيل كما كان');
    });

    test('الحفظ المؤجّل لا يكتب مفاتيح أخرى (العدادات/التسبيح خارج هذا المسار)',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[zikr(id: 11, count: 1, favorite: true)];
      await FavoritesStore.saveNow(prefs, items);
      await deferredWrite(prefs, items);

      expect(prefs.getKeys(), <String>{'azkarState'});
    });
  });
}
