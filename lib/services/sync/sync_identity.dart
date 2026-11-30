import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_session_manager.dart';
import '../auth/supabase_auth_port.dart';

/// بوابة الهوية قبل أي مزامنة.
///
/// لا يكفي أن يكون «هناك هوية»: يجب أن تكون **نفس** الهوية التي أكّدها S3،
/// مع جلسة فعلية قابلة للاستخدام. الشروط الخمسة كلها لازمة:
/// 1. `ensureIdentity()` ناجحة (لا `localOnly`).
/// 2. `result.userId` موجود.
/// 3. `currentSession.accessToken` موجود وغير فارغ.
/// 4. `currentUser.id` موجود.
/// 5. `currentUser.id == result.userId`.
///
/// ويُعاد `currentUser.id` حصرًا — لا مفتاح anon، ولا معرّف محلي.
class SyncIdentityGate {
  SyncIdentityGate({
    required this.ensureIdentity,
    required this.sessionToken,
    required this.currentUserId,
  });

  final Future<AuthIdentityResult> Function() ensureIdentity;
  final String? Function() sessionToken;
  final String? Function() currentUserId;

  /// البوابة الحقيقية: نفس عميل Supabase الذي يملك الجلسة المستعادة
  /// من `SecureSessionStore` (S3) — لا مسار آخر.
  static SyncIdentityGate supabase() => SyncIdentityGate(
        ensureIdentity: () => SupabaseAuthPort.manager.ensureIdentity(),
        sessionToken: () =>
            Supabase.instance.client.auth.currentSession?.accessToken,
        currentUserId: () => Supabase.instance.client.auth.currentUser?.id,
      );

  /// يُعيد `uid` الصالح للمزامنة، أو `null` (⇒ `needsAuth`، بلا شبكة).
  Future<String?> resolveUid() async {
    final AuthIdentityResult result = await ensureIdentity();

    // (1) لا هوية حقيقية الآن.
    if (result.status == AuthIdentityStatus.localOnly) return null;

    // (2) هوية معلنة من S3.
    final String? expected = result.userId;
    if (expected == null || expected.isEmpty) return null;

    // (3) جلسة قابلة للاستخدام فعلًا (التوكن لا يُقرأ من أي مكان آخر).
    final String? token = sessionToken();
    if (token == null || token.isEmpty) return null;

    // (4) هوية العميل الحالية.
    final String? uid = currentUserId();
    if (uid == null || uid.isEmpty) return null;

    // (5) تطابق تام: لا نُزامن باسم هوية لم يؤكدها S3.
    if (uid != expected) return null;

    return uid;
  }
}
