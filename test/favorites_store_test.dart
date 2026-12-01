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

    test('معرّف غير موجود لا يغيّر أي شيء ويحفظ كما هو', () async {
      final prefs = await SharedPreferences.getInstance();
      final items = <ZikrItem>[zikr(id: 1, count: 4, favorite: true)];

      await FavoritesStore.setFavoriteNow(prefs, items, id: 999, favorite: false);

      final saved = FavoritesStore.decode(prefs.getString('azkarState'));
      expect(saved.single['id'], 1);
      expect(saved.single['count'], 4);
      expect(saved.single['favorite'], isTrue);
    });
  });
}
