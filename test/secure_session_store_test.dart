import 'package:azkari/services/auth/secure_session_store.dart';
import 'package:flutter_test/flutter_test.dart';

/// بديل في الذاكرة: يسمح باختبار المنطق بلا قنوات منصة ولا Keystore.
class _MemoryStore implements SecureKeyValueStore {
  final Map<String, String> values = <String, String>{};
  bool throwOnRead = false;
  bool throwOnWrite = false;
  bool throwOnContains = false;
  bool throwOnDelete = false;

  @override
  Future<void> write(String key, String value) async {
    if (throwOnWrite) throw StateError('write failed');
    values[key] = value;
  }

  @override
  Future<String?> read(String key) async {
    if (throwOnRead) throw StateError('read failed');
    return values[key];
  }

  @override
  Future<void> delete(String key) async {
    if (throwOnDelete) throw StateError('delete failed');
    values.remove(key);
  }

  @override
  Future<bool> containsKey(String key) async {
    if (throwOnContains) throw StateError('contains failed');
    return values.containsKey(key);
  }

  /// S3: فحص صحة التخزين — يُستخدم قبل أول تسجيل مجهول.
  @override
  Future<bool> probe() async {
    if (throwOnWrite || throwOnRead || throwOnDelete) return false;
    return true;
  }
}

void main() {
  group('فحص صحة التخزين الآمن (probe)', () {
    test('صحة التخزين تُكتشف من دون آثار جانبية', () async {
      final memory = _MemoryStore();
      final store = SecureSessionStore(store: memory);

      expect(await store.probe(), isTrue);
      expect(memory.values, isEmpty, reason: 'المفتاح المؤقت يُحذف');
    });

    test('تعطّل الكتابة أو القراءة ⇒ false', () async {
      final writeBroken = _MemoryStore()..throwOnWrite = true;
      expect(await SecureSessionStore(store: writeBroken).probe(), isFalse);

      final readBroken = _MemoryStore()..throwOnRead = true;
      expect(await SecureSessionStore(store: readBroken).probe(), isFalse);

      final deleteBroken = _MemoryStore()..throwOnDelete = true;
      expect(await SecureSessionStore(store: deleteBroken).probe(), isFalse);
    });
  });

  group('SecureSessionStore', () {
    test('لا جلسة عند البداية', () async {
      final store = SecureSessionStore(store: _MemoryStore());
      expect(await store.accessToken(), isNull);
      expect(await store.hasAccessToken(), isFalse);
    });

    test('يحفظ ويقرأ خيط الجلسة كاملًا', () async {
      final memory = _MemoryStore();
      final store = SecureSessionStore(store: memory);
      const session = '{"access_token":"a.b.c","refresh_token":"r-1"}';

      await store.persistSession(session);

      expect(await store.accessToken(), session);
      expect(await store.hasAccessToken(), isTrue);
    });

    test('الحذف يزيل الجلسة بالكامل', () async {
      final memory = _MemoryStore();
      final store = SecureSessionStore(store: memory);
      await store.persistSession('{"x":1}');
      await store.removePersistedSession();

      expect(await store.accessToken(), isNull);
      expect(await store.hasAccessToken(), isFalse);
      expect(memory.values, isEmpty);
    });

    test('يستخدم مفتاحًا واحدًا فقط', () async {
      final memory = _MemoryStore();
      final store = SecureSessionStore(store: memory);
      await store.persistSession('{"x":1}');

      expect(memory.values.keys.toList(), [SecureSessionStore.kSessionKey]);
    });

    test('لا يرمي عند فشل التخزين الآمن (قراءة/كتابة/حذف/فحص)', () async {
      final memory = _MemoryStore()
        ..throwOnRead = true
        ..throwOnContains = true
        ..throwOnWrite = true
        ..throwOnDelete = true;
      final store = SecureSessionStore(store: memory);

      expect(await store.accessToken(), isNull);
      expect(await store.hasAccessToken(), isFalse);
      await expectLater(store.persistSession('{"x":1}'), completes);
      await expectLater(store.removePersistedSession(), completes);
    });

    test('initialize لا يفعل شيئًا ولا يرمي', () async {
      final store = SecureSessionStore(store: _MemoryStore());
      await expectLater(store.initialize(), completes);
    });
  });
}
