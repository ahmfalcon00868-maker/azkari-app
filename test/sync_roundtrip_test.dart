import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azkari/services/cloud_sync_service.dart';
import 'package:azkari/services/sync/sync_doc.dart';
import 'package:azkari/services/sync/sync_keys.dart';

/// ينشئ «جهازًا» جديدًا بتخزين محلي مستقل بمعرّف ثابت.
///
/// ملاحظة: `SharedPreferences.setMockInitialValues` تستبدل المخزن المشترك،
/// ولذلك يُنشأ جهاز واحد فقط لكل مرحلة في الاختبار (لا جهازان في اللحظة نفسها).
Future<SharedPreferences> device(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  group('التقاط الحالة المحلية وتطبيقها', () {
    test('الالتقاط ثم التطبيق على جهاز جديد يستعيد كل شيء', () async {
      final source = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-aaaa',
        'tasbihLifetime': 120,
        'totalAzkarCompleted': 40,
        'qada_days_done': 7,
        'qada_days_total': 30,
        'tasbihPhrase': 'سبحان الله',
        'volumeButtonsEnabled': true,
        'firstInstallDate': '2025-03-01',
        SyncKeys.bookmarkedSurahs: <String>['2', '18'],
        SyncKeys.deletedAzkarIds: <String>['1359'],
      });
      final doc = await SyncStore.capture(source, now: 1000);

      final target = await device(<String, Object>{});
      await SyncStore.apply(target, doc);

      expect(target.getInt('tasbihLifetime'), 120);
      expect(target.getInt('totalAzkarCompleted'), 40);
      expect(target.getInt('qada_days_done'), 7);
      expect(target.getInt('qada_days_total'), 30);
      expect(target.getString('tasbihPhrase'), 'سبحان الله');
      expect(target.getBool('volumeButtonsEnabled'), isTrue);
      expect(target.getString('firstInstallDate'), '2025-03-01');
      expect(target.getStringList(SyncKeys.bookmarkedSurahs),
          <String>['2', '18']);
      expect(target.getStringList(SyncKeys.deletedAzkarIds), <String>['1359']);
    });

    test('مفاتيح PRO والدفع لا تدخل المستند ولا نسخة التصدير', () async {
      final prefs = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-aaaa',
        'tasbihLifetime': 5,
        'is_azkari_pro': true,
        'pro_support_total_egp': 199,
        'azkari_last_payment_ref': 'REF-1',
        'fbUserId': '1234',
        'userName': 'اسم',
      });
      final doc = await SyncStore.capture(prefs, now: 1000);
      final docJson = jsonEncode(doc.toJson());
      final backup = await CloudSyncService.instance.exportSnapshotJson(prefs);

      for (final key in <String>[
        'is_azkari_pro',
        'pro_support_total_egp',
        'azkari_last_payment_ref',
        'fbUserId',
      ]) {
        expect(docJson.contains(key), isFalse, reason: 'تسرّب $key للمستند');
        expect(backup.contains(key), isFalse, reason: 'تسرّب $key للنسخة');
      }
      expect(doc.counter('tasbihLifetime').total, 5);
    });

    test('إضافة معرّفات للعناصر القديمة لا تفقد أي حقل', () async {
      final prefs = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-aaaa',
        'customAzkar': jsonEncode(<Map<String, Object?>>[
          <String, Object?>{
            'title': 'ذكر مخصص',
            'before': '',
            'text': 'سبحان الله وبحمده',
            'note': '',
            'target': 33,
          },
        ]),
      });
      final doc = await SyncStore.capture(prefs, now: 1000);

      final stored =
          (jsonDecode(prefs.getString('customAzkar')!) as List<dynamic>)
              .cast<Map<String, dynamic>>();
      expect(stored, hasLength(1));
      expect(stored.first['id'], isNotEmpty);
      expect(stored.first['title'], 'ذكر مخصص');
      expect(stored.first['text'], 'سبحان الله وبحمده');
      expect(stored.first['target'], 33);
      expect(doc.itemMap('customAzkar').visible, hasLength(1));
    });
  });

  group('استيراد/تصدير JSON', () {
    test('نسخة v2 تُصدَّر وتُستعاد على جهاز فارغ', () async {
      final source = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-aaaa',
        'tasbihLifetime': 33,
        'lastQuranAyah': 5,
        'quranReciterId': 'ar.alafasy',
        SyncKeys.bookmarkedSurahs: <String>['18'],
        'azkarState': jsonEncode(<Map<String, Object?>>[
          <String, Object?>{'id': 1, 'count': 4, 'favorite': true},
          <String, Object?>{'id': 2, 'count': 0, 'favorite': false},
        ]),
      });
      final json = await CloudSyncService.instance.exportSnapshotJson(source);
      expect(json.contains('azkari_sync_v2'), isTrue);

      final target = await device(<String, Object>{});
      final result =
          await CloudSyncService.instance.importSnapshotJson(target, json);

      expect(result.ok, isTrue, reason: result.message);
      expect(result.schema, 'azkari_sync_v2');
      expect(target.getInt('tasbihLifetime'), 33);
      expect(target.getInt('lastQuranAyah'), 5);
      expect(target.getString('quranReciterId'), 'ar.alafasy');
      expect(target.getStringList(SyncKeys.bookmarkedSurahs), <String>['18']);

      final state =
          (jsonDecode(target.getString('azkarState')!) as List<dynamic>)
              .cast<Map<String, dynamic>>();
      expect(state, hasLength(1), reason: 'المفضّلة فقط تُضاف على جهاز جديد');
      expect(state.first['id'], 1);
      expect(state.first['favorite'], isTrue);
      expect(state.first['count'], 0);
    });

    test('الاستيراد مرتين لا يضاعف العدّادات', () async {
      final source = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-aaaa',
        'tasbihLifetime': 10,
      });
      final json = await CloudSyncService.instance.exportSnapshotJson(source);

      final target = await device(<String, Object>{});
      await CloudSyncService.instance.importSnapshotJson(target, json);
      final first = target.getInt('tasbihLifetime');
      await CloudSyncService.instance.importSnapshotJson(target, json);

      expect(first, 10);
      expect(target.getInt('tasbihLifetime'), 10);
    });

    test('نسخة v1 القديمة: تملأ الناقص، ولا تستبدل الأحدث، وتتجاهل المحظور',
        () async {
      final prefs = await device(<String, Object>{
        'tasbihLifetime': 50,
        'userName': 'أحمد',
        'is_azkari_pro': true,
      });
      final legacy = jsonEncode(<String, Object?>{
        'schema': 'azkari_sync_v1',
        'exported_at': '2026-01-01T00:00:00.000',
        'data': <String, Object?>{
          'tasbihLifetime': 5,
          'quranReciterId': 'ar.alafasy',
          'userName': 'اسم آخر',
          'is_azkari_pro': false,
          'azkari_last_payment_ref': 'OLD-REF',
        },
      });

      final result =
          await CloudSyncService.instance.importSnapshotJson(prefs, legacy);

      expect(result.ok, isTrue, reason: result.message);
      expect(result.schema, 'azkari_sync_v1');
      expect(prefs.getInt('tasbihLifetime'), 50, reason: 'لا تُستبدل قيمة أحدث');
      expect(prefs.getString('quranReciterId'), 'ar.alafasy');
      expect(prefs.getString('userName'), 'أحمد');
      expect(prefs.getBool('is_azkari_pro'), isTrue);
      expect(prefs.getString('azkari_last_payment_ref'), isNull);
      // المحظور هنا: is_azkari_pro + azkari_last_payment_ref + userName.
      expect(result.skippedForbidden, 3);
      expect(result.appliedKeys, 1);
    });

    test('JSON غير صالح يُرفض بلا تغيير', () async {
      final prefs = await device(<String, Object>{'tasbihLifetime': 9});
      final result = await CloudSyncService.instance
          .importSnapshotJson(prefs, 'not-json');

      expect(result.ok, isFalse);
      expect(result.message, isNotEmpty);
      expect(prefs.getInt('tasbihLifetime'), 9);
    });
  });

  group('جهازان: لا تُفقد أي زيادة', () {
    test('زيادات جهازين تتجمع، ورفع نسخة قديمة لا يمحو الأخرى', () async {
      // 1) الجهاز A: 5 تسبيحات.
      final a = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-aaaa',
        'tasbihLifetime': 5,
      });
      final jsonA = await CloudSyncService.instance.exportSnapshotJson(a);

      // 2) الجهاز B: 3 محلية + نسخة A ⇒ 8، ثم تسبيح واحد ⇒ 9.
      final b = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-bbbb',
        'tasbihLifetime': 3,
      });
      await CloudSyncService.instance.importSnapshotJson(b, jsonA);
      expect(b.getInt('tasbihLifetime'), 8, reason: '5 + 3');
      await b.setInt('tasbihLifetime', (b.getInt('tasbihLifetime') ?? 0) + 1);
      final jsonB = await CloudSyncService.instance.exportSnapshotJson(b);

      // 3) A ما زال يرى 5 (نسخة متأخرة) ويستورد B ⇒ يجب أن يصل 9 لا 6.
      final a2 = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-aaaa',
        'tasbihLifetime': 5,
      });
      await CloudSyncService.instance.importSnapshotJson(a2, jsonB);
      expect(a2.getInt('tasbihLifetime'), 9);

      // 4) A يزيد 2 ⇒ 11، ثم جهاز ثالث يستورد ⇒ 11 (لا نقصان ولا مضاعفة).
      await a2.setInt('tasbihLifetime', (a2.getInt('tasbihLifetime') ?? 0) + 2);
      final jsonA2 = await CloudSyncService.instance.exportSnapshotJson(a2);
      final c = await device(<String, Object>{SyncKeys.deviceKey: 'device-cccc'});
      await CloudSyncService.instance.importSnapshotJson(c, jsonA2);
      expect(c.getInt('tasbihLifetime'), 11);
    });

    test('حذف ذكر مخصص على جهاز ينتشر لجهاز آخر (tombstone)', () async {
      final a = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-aaaa',
        'customAzkar': jsonEncode(<Map<String, Object?>>[
          <String, Object?>{'id': 'h1', 'title': 'أ', 'text': 'ذكر أ'},
          <String, Object?>{'id': 'h2', 'title': 'ب', 'text': 'ذكر ب'},
        ]),
      });
      final docA1 = await SyncStore.capture(a, now: 1000);
      final jsonA1 = await CloudSyncService.instance.exportSnapshotJson(a);

      // B يستقبل العنصرين.
      final b = await device(<String, Object>{SyncKeys.deviceKey: 'device-bbbb'});
      await CloudSyncService.instance.importSnapshotJson(b, jsonA1);
      expect(jsonDecode(b.getString('customAzkar')!) as List<dynamic>,
          hasLength(2));

      // A يحذف 'h1' محليًا ثم يرفع (علامة حذف بزمن أحدث من أي التقاط سابق).
      final deleteTs = DateTime.now().millisecondsSinceEpoch + 1000;
      final docA2 = docA1
        ..items['customAzkar'] = docA1
            .itemMap('customAzkar')
            .drop('h1', t: deleteTs, d: 'device-aaaa');
      final tombstoneSnapshot = jsonEncode(<String, Object?>{
        'schema': 'azkari_sync_v2',
        'doc': docA2.toJson(),
      });

      await CloudSyncService.instance.importSnapshotJson(b, tombstoneSnapshot);
      final remaining =
          (jsonDecode(b.getString('customAzkar')!) as List<dynamic>)
              .cast<Map<String, dynamic>>();
      expect(remaining, hasLength(1));
      expect(remaining.first['id'], 'h2');
      expect(remaining.first['text'], 'ذكر ب');
    });
  });

  group('العادات: العنوان ينتقل و«done» يبقى محليًا', () {
    test('done لا يُزامَن ولا يرفع زمن تعديل العنصر', () async {
      final a = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-aaaa',
        'customHabits': jsonEncode(<Map<String, Object?>>[
          <String, Object?>{'title': 'ورد يومي', 'done': true},
        ]),
      });
      final doc1 = await SyncStore.capture(a, now: 1000);
      final habitId = doc1.itemMap('customHabits').visible.keys.first;
      final firstTs = doc1.itemMap('customHabits')[habitId]!.t;

      // تغيير done فقط.
      await a.setString(
          'customHabits',
          jsonEncode(<Map<String, Object?>>[
            <String, Object?>{'id': habitId, 'title': 'ورد يومي', 'done': false},
          ]));
      final doc2 = await SyncStore.capture(a, now: 2000);
      expect(doc2.itemMap('customHabits')[habitId]!.t, firstTs,
          reason: 'done محلي ولا يجب أن يُحدّث العنصر');
      expect(
        (doc2.itemMap('customHabits')[habitId]!.v as Map).containsKey('done'),
        isFalse,
        reason: 'done لا يُرسل أبدًا',
      );

      // جهاز آخر: يصل العنوان، وdone يبدأ false محليًا.
      final b = await device(<String, Object>{SyncKeys.deviceKey: 'device-bbbb'});
      await SyncStore.acceptRemote(b, doc2);
      final bHabits =
          (jsonDecode(b.getString('customHabits')!) as List<dynamic>)
              .cast<Map<String, dynamic>>();
      expect(bHabits, hasLength(1));
      expect(bHabits.first['title'], 'ورد يومي');
      expect(bHabits.first['done'], isFalse);

      // إنجاز على B لا يرفع زمن العنصر ولا يُرسل done.
      bHabits.first['done'] = true;
      await b.setString('customHabits', jsonEncode(bHabits));
      final docB = await SyncStore.capture(b, now: 3000);
      expect(docB.itemMap('customHabits')[habitId]!.t, firstTs);
      expect(
        (docB.itemMap('customHabits')[habitId]!.v as Map).containsKey('done'),
        isFalse,
      );
    });
  });

  group('المفضّلة تنتقل و«count» يبقى محليًا', () {
    test('المفضّلة تُدمج والعدّاد اليومي لا يتغيّر', () async {
      final a = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-aaaa',
        'azkarState': jsonEncode(<Map<String, Object?>>[
          <String, Object?>{'id': 1, 'count': 3, 'favorite': false},
          <String, Object?>{'id': 2, 'count': 0, 'favorite': true},
        ]),
      });
      final docA = await SyncStore.capture(a, now: 1000);

      final b = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-bbbb',
        'azkarState': jsonEncode(<Map<String, Object?>>[
          <String, Object?>{'id': 1, 'count': 9, 'favorite': true},
          <String, Object?>{'id': 2, 'count': 0, 'favorite': false},
        ]),
      });
      await SyncStore.acceptRemote(b, docA);

      final state = (jsonDecode(b.getString('azkarState')!) as List<dynamic>)
          .cast<Map<String, dynamic>>();
      final byId = <int, Map<String, dynamic>>{
        for (final e in state) e['id'] as int: e,
      };
      expect(byId[1]!['favorite'], isTrue, reason: 'مفضّلة B الأحدث');
      expect(byId[2]!['favorite'], isTrue, reason: 'مفضّلة A انتقلت');
      expect(byId[1]!['count'], 9, reason: 'count يبقى محليًا كما هو');
      expect(byId[2]!['count'], 0);
    });
  });

  group('علامة «لم يُرفع بعد»', () {
    test('تتحوّل صحيحًا بعد كل تغيير، وتُصفَّر بعد الرفع فقط', () async {
      final prefs = await device(<String, Object>{
        SyncKeys.deviceKey: 'device-aaaa',
        'tasbihLifetime': 1,
      });

      expect(await SyncStore.isPending(prefs), isTrue, reason: 'لم يُرفع بعد');
      await SyncStore.markPushed(prefs);
      expect(prefs.getString(SyncStore.pushedHashKey), isNotNull);
      expect(await SyncStore.isPending(prefs), isFalse);

      await prefs.setInt('tasbihLifetime', 2);
      expect(await SyncStore.isPending(prefs), isTrue, reason: 'تغيير جديد');
      expect(prefs.getInt('tasbihLifetime'), 2);

      await SyncStore.markPushed(prefs);
      expect(await SyncStore.isPending(prefs), isFalse);
    });
  });
}
