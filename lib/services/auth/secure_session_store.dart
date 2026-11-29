import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// مخزن مفتاح/قيمة آمن، مجرَّد عن المنصة كي يكون قابلًا للاختبار بلا قنوات.
///
/// الهدف: لا يلمس أي كود اختبار أو منطق `flutter_secure_storage` مباشرة، ولا
/// تُرمى استثناءات من الطبقة العليا أبدًا (فشل التخزين الآمن يجب ألا يُسقط التطبيق).
abstract class SecureKeyValueStore {
  Future<void> write(String key, String value);
  Future<String?> read(String key);
  Future<void> delete(String key);
  Future<bool> containsKey(String key);

  /// فحص ذاتي: هل التخزين يكتب ويقرأ فعلًا؟
  ///
  /// يُستخدم قبل أول تسجيل مجهول: لو كان التخزين معطّلًا لصار لكل تشغيل هوية
  /// جديدة، وهو ما نرفضه. الفحص يكتب مفتاحًا مؤقتًا ثم يحذفه.
  Future<bool> probe() async {
    const String probeKey = 'azkari_secure_probe_v1';
    try {
      await write(probeKey, 'ok');
      final String? value = await read(probeKey);
      await delete(probeKey);
      return value == 'ok';
    } catch (_) {
      return false;
    }
  }
}

/// التنفيذ الحقيقي: Keychain على iOS، وRSA-OAEP + AES-GCM على أندروید
/// (الافتراضي في `flutter_secure_storage` ≥ 10)، ولا يحتاج أي صلاحية إضافية.
class PlatformSecureKeyValueStore implements SecureKeyValueStore {
  PlatformSecureKeyValueStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<bool> containsKey(String key) => _storage.containsKey(key: key);
}

/// خزن جلسة Supabase في مكان آمن بدل `SharedPreferences` الافتراضي (غير المشفّر).
///
/// يُمرَّر إلى `Supabase.initialize(authOptions: FlutterAuthClientOptions(localStorage: …))`.
///
/// **S1:** هذا الملف لا ينشئ جلسة ولا يقرأ شيئًا عند الإقلاع إلا إذا استُدعي؛
/// ولا يُستدعى إلا من `Supabase.initialize` نفسه (وهو بلا جلسة الآن).
///
/// ملاحظات أمان:
/// - مفتاح واحد فقط يُحفظ: خيط الجلسة (JSON) الذي يضم access + refresh tokens.
/// - لا يُكتب أي شيء في `SharedPreferences`.
/// - كل عمليات التخزين مُغلَّفة: أي فشل (جهاز قديم/Keystore تالف) يُسجَّل ويُرجِع
///   `null`/`false` بدل رمي استثناء يُسقط الإقلاع.
class SecureSessionStore extends LocalStorage {
  SecureSessionStore({SecureKeyValueStore? store, this.storageKey = kSessionKey})
      : _store = store ?? PlatformSecureKeyValueStore();

  /// مفتاح ثابت ومستقل عن أسماء الحزم الداخلية لـSupabase.
  static const String kSessionKey = 'azkari_supabase_session_v1';

  /// النسخة المستخدمة في التطبيق: تُمرَّر إلى `Supabase.initialize` وإلى طبقة
  /// المصادقة معًا، حتى تفحص وتقرأ **نفس** المخزن الذي يكتب فيه العميل.
  static final SecureSessionStore shared = SecureSessionStore();

  /// فحص صحة التخزين الآمن (كتابة/قراءة/حذف) قبل إنشاء أي هوية.
  Future<bool> probe() => _store.probe();

  final SecureKeyValueStore _store;
  final String storageKey;

  /// يُنادى من Supabase قبل الاستخدام. لا شيء مطلوب (الخزن جاهز).
  @override
  Future<void> initialize() async {}

  /// اسم الدالة تاريخي في Supabase: يُرجِع **خيط الجلسة** كاملًا لا التوكن وحده.
  @override
  Future<String?> accessToken() async {
    try {
      final String? value = await _store.read(storageKey);
      if (value == null || value.isEmpty) return null;
      return value;
    } catch (error) {
      _logFailure('secure-session-read', error);
      return null;
    }
  }

  @override
  Future<bool> hasAccessToken() async {
    try {
      return await _store.containsKey(storageKey);
    } catch (error) {
      _logFailure('secure-session-contains', error);
      return false;
    }
  }

  @override
  Future<void> persistSession(String persistSessionString) async {
    try {
      await _store.write(storageKey, persistSessionString);
    } catch (error) {
      // لا نرمي: فشل الحفظ يعني جلسة غير محفوظة، لا انهيار تطبيق.
      _logFailure('secure-session-write', error);
    }
  }

  @override
  Future<void> removePersistedSession() async {
    try {
      await _store.delete(storageKey);
    } catch (error) {
      _logFailure('secure-session-delete', error);
    }
  }

  void _logFailure(String label, Object error) {
    // في الإصدارات المبنية لا نطبع شيئًا يحتوي بيانات جلسة، فقط الوسم والخطأ.
    if (kDebugMode) {
      debugPrint('[secure-session] $label: $error');
    }
  }
}
