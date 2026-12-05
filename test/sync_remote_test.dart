import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azkari/services/sync/sync_doc.dart';
import 'package:azkari/services/sync/sync_engine.dart';
import 'package:azkari/services/sync/sync_keys.dart';
import 'package:azkari/services/sync/sync_remote.dart';

import 'sync_fakes.dart';

int _sizeOf(Map<String, dynamic> json) => utf8.encode(jsonEncode(json)).length;

String _customAzkar(int textLength) => jsonEncode(<Map<String, Object?>>[
      <String, Object?>{'id': 'a1', 'text': 'x' * textLength},
    ]);

void main() {
  group('سقف المستند (256 KiB)', () {
    test('T16: تجاوز السقف ⇒ رفض كامل بلا اقتطاع ولا كتابة', () async {
      final FakeSyncServer server = FakeSyncServer();
      final String big = _customAzkar(300 * 1024);
      final SyncRun run = await syncState(<String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.customAzkar: big,
      }, server);

      expect(run.outcome.kind, SyncOutcomeKind.tooLarge);
      expect(server.insertCalls + server.updateCalls, 0);
      expect(run.state[SyncKeys.customAzkar], big,
          reason: 'لا اقتطاع: البيانات المحلية كما هي');
      expect(run.state[SyncStore.pushedHashKey], isNull);
    });

    test('T17: حدّ السقف الدقيق — يساوي السقف مقبول، وزائد واحد مرفوض',
        () async {
      final int emptySize = _sizeOf(<String, dynamic>{'a': ''});
      final Map<String, dynamic> exact = <String, dynamic>{
        'a': 'x' * (kSyncMaxPayloadBytes - emptySize),
      };
      final Map<String, dynamic> over = <String, dynamic>{
        'a': 'x' * (kSyncMaxPayloadBytes - emptySize + 1),
      };

      expect(_sizeOf(exact), kSyncMaxPayloadBytes);
      expect(withinPayloadLimit(exact), isTrue);
      expect(withinPayloadLimit(over), isFalse);
    });

    test('T22: بعد تقليل المستند تعود المزامنة للنجاح', () async {
      final FakeSyncServer server = FakeSyncServer();
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.customAzkar: _customAzkar(300 * 1024),
      };

      final SyncRun tooBig = await syncState(a, server);
      expect(tooBig.outcome.kind, SyncOutcomeKind.tooLarge);
      expect(server.payload, isNull);

      final SyncRun small = await syncState(tooBig.state, server,
          prepare: (SharedPreferences prefs) async {
        await prefs.setString(SyncKeys.customAzkar, _customAzkar(1024));
      });

      expect(small.outcome.kind, SyncOutcomeKind.pushed);
      expect(small.state[SyncStore.pushedHashKey], isNotNull);
      expect(server.payload, isNotNull);
    });
  });
}
