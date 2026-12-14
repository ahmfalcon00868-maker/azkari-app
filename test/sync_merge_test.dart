import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/services/sync/sync_keys.dart';
import 'package:azkari/services/sync/sync_model.dart';

void main() {
  group('العدادات: max لكل جهاز والإجمالي مجموع', () {
    test('زيادة جهازين ⇒ الإجمالي مجموعهما', () {
      final a = DeviceCounter.empty.bump('A', 5);
      final b = DeviceCounter.empty.bump('B', 3);

      expect(a.total, 5);
      expect(b.total, 3);
      expect(a.merge(b).total, 8);
    });

    test('ترتيب الدمج لا يغيّر النتيجة', () {
      final a = DeviceCounter.empty.bump('A', 5);
      final b = DeviceCounter.empty.bump('B', 3);

      expect(a.merge(b).toJson(), b.merge(a).toJson());
    });

    test('رفع جهاز لا يمحو زيادات جهاز آخر', () {
      final a = DeviceCounter.empty.bump('A', 5);
      final b = DeviceCounter.empty.bump('B', 3);
      final cloud = a.merge(b); // A و B معًا = 8

      // A يرفع نسخته القديمة (5 فقط) بعد أن رفع B — لا يجب أن ينقص الإجمالي.
      final afterStaleUpload = cloud.merge(a);
      expect(afterStaleUpload.total, 8);
      expect(afterStaleUpload.entryFor('B').n, 3);

      // A يزيد بعد ذلك زيادة واحدة فقط.
      final aNext = a.bump('A', 1); // A = 6
      expect(afterStaleUpload.merge(aNext).total, 9);
    });

    test('تكرار نفس الرفع لا يضاعف العدّ', () {
      final a = DeviceCounter.empty.bump('A', 5);
      final once = a.merge(a);
      final twice = once.merge(a).merge(a.merge(a));

      expect(once.total, 5);
      expect(twice.total, 5);
    });

    test('نفس الجهاز: الأكبر يفوز، والأحدث يفوز عند التساوي', () {
      final newer = const CounterEntry(n: 7, seq: 9);
      final olderSame = const CounterEntry(n: 7, seq: 4);
      final smallerNewer = const CounterEntry(n: 2, seq: 30);

      final left = DeviceCounter(<String, CounterEntry>{'A': newer});
      final right = DeviceCounter(<String, CounterEntry>{'A': olderSame});
      expect(left.merge(right).entryFor('A'), newer);
      expect(left.merge(DeviceCounter(<String, CounterEntry>{'A': smallerNewer}))
          .entryFor('A'), newer);
    });

    test('التصفير ينقل المساهمات إلى صفر ويبدأ عدًّا جديدًا', () {
      final cloud = DeviceCounter.empty.bump('A', 5).merge(
            DeviceCounter.empty.bump('B', 3),
          );
      final reset = cloud.resetTo('A', 0);

      expect(reset.total, 0);
      expect(reset.bump('A', 2).total, 2);
    });

    test('التصحيح النزولي يفوز على قيمة أعلى، ولا يمسّ الأجهزة الأخرى', () {
      final a5 = DeviceCounter.empty.bump('A', 5);
      final b3 = DeviceCounter.empty.bump('B', 3);
      final cloud = a5.merge(b3); // 8

      final corrected = a5.reconcile('A', 2, at: 500); // المستخدم صحّح: 5 ⇒ 2
      expect(corrected.total, 2);

      expect(cloud.merge(corrected).total, 5, reason: '2 + 3');
      expect(corrected.merge(cloud).total, 5);
      expect(cloud.merge(corrected).entryFor('B').n, 3);
      expect(cloud.merge(corrected).entryFor('A').n, 2);
    });

    test('بعد التصحيح تبقى الزيادة اللاحقة محسوبة مرة واحدة', () {
      final corrected = DeviceCounter.empty
          .bump('A', 5)
          .reconcile('A', 2, at: 500)
          .bump('A', 1);

      expect(corrected.total, 3);
      expect(corrected.entryFor('A').corr, 500);
    });

    test('تغيير معرّف الجهاز لا يضاعف الإجمالي', () {
      final meta = DeviceCounter.empty.bump('A', 5); // 5 محفوظة باسم A

      // المعرّف تغيّر (ربط لاحق بهوية المستخدم) والمستند ما زال موجودًا.
      final renamed = meta.reconcile('A:user-1', 5);
      expect(renamed.total, 5, reason: 'لا مضاعفة');
      expect(renamed.entryFor('A').n, 5, reason: 'المساهمة القديمة تبقى');
      expect(renamed.entryFor('A:user-1').n, 0);
      expect(renamed.reconcile('A:user-1', 6).total, 6);
    });

    test('العدّاد التراكمي لا ينقص أبدًا (كتابة قديمة من الذاكرة)', () {
      final cloud = DeviceCounter.empty.bump('A', 5);
      final stale = cloud.reconcile('A', 3, at: 900, allowDecrease: false);

      expect(stale.total, 5, reason: 'لا نقصان ولا تصحيح لعدّاد تراكمي');
      expect(stale.entryFor('A').corr, 0);
    });

    test('الترميز/فك الترميز يحفظ مساهمة كل جهاز', () {
      final cloud = DeviceCounter.empty.bump('A', 5).merge(
            DeviceCounter.empty.bump('B', 3),
          );
      final restored = DeviceCounter.fromJson(cloud.toJson());

      expect(restored, cloud);
      expect(restored.total, 8);
    });
  });

  group('العناصر: الأحدث يفوز والحذف ينتشر', () {
    ItemMap mapWith(String id, Object? v, int t) =>
        ItemMap().put(id, v, t: t, d: 'A');

    test('القيمة الأحدث تفوز بغضّ النظر عن ترتيب الدمج', () {
      final old = mapWith('h1', <String, dynamic>{'title': 'قديم'}, 100);
      final fresh = mapWith('h1', <String, dynamic>{'title': 'جديد'}, 200);

      expect(old.merge(fresh)['h1']!.v, <String, dynamic>{'title': 'جديد'});
      expect(fresh.merge(old)['h1']!.v, <String, dynamic>{'title': 'جديد'});
    });

    test('الحذف (del) ينتشر ولا يُحييه إدخال أقدم', () {
      final live = mapWith('h1', <String, dynamic>{'title': 'عادة'}, 100);
      final deleted = live.drop('h1', t: 300, d: 'B');

      final merged = deleted.merge(live); // إدخال قديم من جهاز آخر
      expect(merged['h1']!.del, isTrue);
      expect(merged.visible, isEmpty);
    });

    test('الإضافة بعد الحذف تُعيد العنصر', () {
      final reAdded = mapWith('h1', <String, dynamic>{'title': 'رجعت'}, 400);
      final merged = ItemMap().drop('h1', t: 300, d: 'A').merge(reAdded);

      expect(merged.visible.containsKey('h1'), isTrue);
    });

    test('الدمج على مراحل يعطي نفس نتيجة الدمج مرة واحدة', () {
      final x = mapWith('a', 1, 10).put('b', 2, t: 20, d: 'A');
      final y = ItemMap().put('b', 3, t: 30, d: 'B').put('c', 4, t: 40, d: 'B');

      final step = x.merge(y).merge(x);
      expect(step.toJson(), x.merge(y).toJson());
    });

    test('المجموعة تُدمج كخريطة معرّفات', () {
      final a = ItemMap().put('2', true, t: 10, d: 'A');
      final b = ItemMap().put('18', true, t: 20, d: 'B');

      final merged = a.merge(b);
      expect(merged.visible.keys.toSet(), <String>{'2', '18'});

      final removed = merged.drop('2', t: 30, d: 'A');
      expect(removed.visible.keys.toSet(), <String>{'18'});
    });
  });

  group('القيم المفردة: الأحدث يفوز، وتاريخ التثبيت يأخذ الأصغر', () {
    test('قيمة أحدث تطغى', () {
      const old = SyncValue(v: 10, t: 100, d: 'A');
      const fresh = SyncValue(v: 20, t: 200, d: 'B');

      expect(old.merge(fresh).v, 20);
      expect(fresh.merge(old).v, 20);
    });

    test('تساوي الزمن يُحل بترتيب ثابت (لا تقلّب)', () {
      const a = SyncValue(v: 'ar', t: 100, d: 'aaa');
      const b = SyncValue(v: 'en', t: 100, d: 'bbb');

      expect(a.merge(b).v, b.merge(a).v);
    });

    test('firstInstallDate يأخذ الأقدم دائمًا', () {
      const first = SyncValue(v: '2025-01-01', t: 500, d: 'A', min: true);
      const later = SyncValue(v: '2026-05-05', t: 900, d: 'B', min: true);

      expect(first.merge(later).v, '2025-01-01');
      expect(later.merge(first).v, '2025-01-01');
    });
  });

  group('قائمة المفاتيح المسموحة', () {
    test('لا تحتوي أي مفتاح محظور (PRO/دفع/جهاز/مؤقت)', () {
      final allowed = <String>[
        ...SyncKeys.counters,
        ...SyncKeys.intValues,
        ...SyncKeys.stringValues,
        ...SyncKeys.boolValues,
        ...SyncKeys.minValues,
        ...SyncKeys.jsonListItems,
        SyncKeys.editedAzkarOverrides,
        ...SyncKeys.setKeys,
      ];
      for (final key in allowed) {
        expect(SyncKeys.isForbidden(key), isFalse, reason: 'مفتاح محظور: $key');
      }
    });

    test('مفاتيح PRO والدفع ممنوعة صراحةً', () {
      for (final key in <String>[
        'is_azkari_pro',
        'pro_support_total_egp',
        'pro_fatiha_trial_used',
        'pro_contributor_badge',
        'pro_linked_devices_count',
        'azkari_last_payment_ref',
        'fbUserId',
        'azkari_device_uid',
        'sabhaSkin',
        'qiblaCityIdx',
        'userName',
        'seenHomeTour',
        'taskDailyDone',
        'widget_last_update',
        'loyalty_points',
        'friday_reminder',
      ]) {
        expect(SyncKeys.isForbidden(key), isTrue, reason: 'يجب حجب: $key');
      }
    });
  });
}
