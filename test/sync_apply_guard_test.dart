import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azkari/services/sync/sync_doc.dart';
import 'package:azkari/services/sync/sync_keys.dart';
import 'package:azkari/services/sync/sync_model.dart';

import 'sync_fakes.dart';

/// T29–T31: حرس المحتوى أثناء `apply(expected:)`.
///
/// القاعدة: أي تعديل محلي على **محتوى** عنصر (ولو بقي `id` نفسه) أثناء الدورة
/// يمنع الكتابة فوق ذلك المفتاح، ويبقى محليًا ويُرفع في الدورة التالية.
void main() {
  DeviceState stateOf(SharedPreferences prefs) => <String, Object?>{
        for (final String key in prefs.getKeys()) key: prefs.get(key),
      };

  group('حرس المحتوى (لا المعرّفات فقط)', () {
    test('T29: customAzkar — تعديل نص عنصر بنفس id لا يُكتب فوقه ويُرفع لاحقًا',
        () async {
      final SharedPreferences prefs = await device(<String, Object>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.customAzkar: jsonEncode(<Map<String, Object?>>[
          <String, Object?>{'id': 'a1', 'text': 'الأول'},
        ]),
      });
      final SyncDoc snapshot = await SyncStore.capture(prefs);

      // المستخدم يعدّل نص العنصر نفسه أثناء الدورة.
      await prefs.setString(
        SyncKeys.customAzkar,
        jsonEncode(<Map<String, Object?>>[
          <String, Object?>{'id': 'a1', 'text': 'معدّل محليًا'},
        ]),
      );

      final SyncDoc remote = SyncDoc(device: 'dev-bbbb');
      remote.items[SyncKeys.customAzkar] = ItemMap(<String, SyncItem>{
        'a1': const SyncItem(
            v: <String, Object?>{'id': 'a1', 'text': 'من الجهاز الآخر'},
            t: 99,
            d: 'dev-bbbb'),
      });

      await SyncStore.apply(prefs, remote, expected: snapshot);

      final List<dynamic> after =
          jsonDecode(prefs.getString(SyncKeys.customAzkar)!) as List<dynamic>;
      expect((after.first as Map<String, dynamic>)['text'], 'معدّل محليًا',
          reason: 'تعديل المستخدم لم يُكتب فوقه');

      // الدورة التالية تلتقطه وترفعه فعلًا.
      final FakeSyncServer server = FakeSyncServer();
      final SyncRun run = await syncState(stateOf(prefs), server);
      expect(run.outcome.ok, isTrue);
      expect(jsonEncode(server.payload), contains('معدّل محليًا'));
    });

    test('T30: customHabits — habitDone محلي لا يمنع، وتغيير الاسم يمنع',
        () async {
      final SharedPreferences prefs = await device(<String, Object>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.customHabits: jsonEncode(<Map<String, Object?>>[
          <String, Object?>{'id': 'h1', 'name': 'ورد', 'done': false},
        ]),
      });
      final SyncDoc snapshot = await SyncStore.capture(prefs);

      // (أ) تغيير حقل محلي فقط ⇒ يجب أن يُطبَّق البعيد.
      await prefs.setString(
        SyncKeys.customHabits,
        jsonEncode(<Map<String, Object?>>[
          <String, Object?>{'id': 'h1', 'name': 'ورد', 'done': true},
        ]),
      );
      final SyncDoc remote = SyncDoc(device: 'dev-bbbb');
      remote.items[SyncKeys.customHabits] = ItemMap(<String, SyncItem>{
        'h1': const SyncItem(
            v: <String, Object?>{'id': 'h1', 'name': 'من الآخر'}, t: 99, d: 'dev-bbbb'),
      });
      await SyncStore.apply(prefs, remote, expected: snapshot);

      List<dynamic> habits =
          jsonDecode(prefs.getString(SyncKeys.customHabits)!) as List<dynamic>;
      expect((habits.first as Map<String, dynamic>)['name'], 'من الآخر');
      expect((habits.first as Map<String, dynamic>)[SyncKeys.habitDoneField],
          isTrue,
          reason: 'الحقل المحلي محفوظ');

      // (ب) تغيير المحتوى المُزامَن محليًا ⇒ لا يُكتب فوقه.
      final SyncDoc snapshot2 = await SyncStore.capture(prefs);
      await prefs.setString(
        SyncKeys.customHabits,
        jsonEncode(<Map<String, Object?>>[
          <String, Object?>{'id': 'h1', 'name': 'معدّل محليًا', 'done': true},
        ]),
      );
      final SyncDoc remote2 = SyncDoc(device: 'dev-bbbb');
      remote2.items[SyncKeys.customHabits] = ItemMap(<String, SyncItem>{
        'h1': const SyncItem(
            v: <String, Object?>{'id': 'h1', 'name': 'ثالث'}, t: 200, d: 'dev-bbbb'),
      });
      await SyncStore.apply(prefs, remote2, expected: snapshot2);

      habits = jsonDecode(prefs.getString(SyncKeys.customHabits)!) as List<dynamic>;
      expect((habits.first as Map<String, dynamic>)['name'], 'معدّل محليًا');

      final FakeSyncServer server = FakeSyncServer();
      await syncState(stateOf(prefs), server);
      expect(jsonEncode(server.payload), contains('معدّل محليًا'));
    });

    test('T31: editedAzkarOverrides — تعديل قيمة نفس المعرّف لا يُكتب فوقه',
        () async {
      final SharedPreferences prefs = await device(<String, Object>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.editedAzkarOverrides: jsonEncode(<String, Object?>{
          '1359': <String, Object?>{'text': 'الأصل'},
        }),
      });
      final SyncDoc snapshot = await SyncStore.capture(prefs);

      await prefs.setString(
        SyncKeys.editedAzkarOverrides,
        jsonEncode(<String, Object?>{
          '1359': <String, Object?>{'text': 'تعديل محلي'},
        }),
      );

      final SyncDoc remote = SyncDoc(device: 'dev-bbbb');
      remote.items[SyncKeys.editedAzkarOverrides] = ItemMap(<String, SyncItem>{
        '1359': const SyncItem(
            v: <String, Object?>{'text': 'من الآخر'}, t: 99, d: 'dev-bbbb'),
      });
      await SyncStore.apply(prefs, remote, expected: snapshot);

      final Map<String, dynamic> after =
          jsonDecode(prefs.getString(SyncKeys.editedAzkarOverrides)!)
              as Map<String, dynamic>;
      expect((after['1359'] as Map<String, dynamic>)['text'], 'تعديل محلي');

      final FakeSyncServer server = FakeSyncServer();
      await syncState(stateOf(prefs), server);
      expect(jsonEncode(server.payload), contains('تعديل محلي'));
    });
  });
}
