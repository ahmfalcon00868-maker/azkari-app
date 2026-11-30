import 'package:shared_preferences/shared_preferences.dart';

import 'sync_doc.dart';
import 'sync_model.dart';

/// أدوات «المعلّق» و«الاحتواء».
///
/// الفكرة الحاسمة في S4: لا يُعتبر الرفع ناجحًا لأن HTTP أعاد 2xx، بل لأن
/// **النسخة المقروءة بعد الرفع تحتوي كل ما رُفع**. ولذلك يجب أن يكون تعريف
/// «مساهمتي» و«الاحتواء» صريحًا وقابلًا للاختبار.
class SyncPending {
  SyncPending._();

  /// محتوى المستند بلا `schema/device/updated` — للمقارنة الدلالية فقط.
  static Map<String, dynamic> contentJson(SyncDoc doc) {
    final Map<String, dynamic> json = Map<String, dynamic>.from(doc.toJson());
    json.remove('schema');
    json.remove('device');
    json.remove('updated');
    return json;
  }

  static String contentKey(SyncDoc doc) => canonicalJson(contentJson(doc));

  /// هل المحتوى متطابق تمامًا (بلا رمز إصدار/طوابع)؟
  static bool sameContent(SyncDoc a, SyncDoc b) =>
      contentKey(a) == contentKey(b);

  /// هل [remote] يحتوي كل ما في [pushed] (بقيم مساوية أو أحدث)؟
  ///
  /// الاتجاه مهم: دمج المرفوع في البعيد يجب ألّا يغيّر البعيد
  /// (`merge(pushed, remote) == remote`) ⇒ البعيد ⊇ المرفوع.
  /// العكس (`merge == pushed`) يعني «المرفوع ⊇ البعيد»، وهو ليس فحصًا.
  static bool remoteContains(SyncDoc pushed, SyncDoc remote) =>
      contentKey(remote) == contentKey(pushed.merge(remote));

  /// الجزء الذي يخصّ [device] وحده: مساهماته في العدادات والعناصر والقيم.
  ///
  /// لا يُستخدم للرفع (المرفوع هو المستند الكامل)، بل للاختبار والفحص:
  /// «هل مساهمتي موجودة سحابيًا؟».
  static SyncDoc contributionOf(SyncDoc doc, String device) {
    final SyncDoc out = SyncDoc(device: device)..updated = doc.updated;

    doc.counters.forEach((String key, DeviceCounter counter) {
      final CounterEntry? entry = counter.devices[device];
      if (entry != null) {
        out.counters[key] =
            DeviceCounter(<String, CounterEntry>{device: entry});
      }
    });

    doc.items.forEach((String key, ItemMap map) {
      final Map<String, SyncItem> mine = <String, SyncItem>{};
      map.items.forEach((String id, SyncItem item) {
        if (item.d == device) mine[id] = item;
      });
      if (mine.isNotEmpty) out.items[key] = ItemMap(mine);
    });

    doc.values.forEach((String key, SyncValue value) {
      if (value.d == device) out.values[key] = value;
    });

    return out;
  }

  /// هل مساهمة [device] موجودة في [remote]؟
  static bool remoteHasContribution(SyncDoc remote, SyncDoc local, String device) =>
      remoteContains(contributionOf(local, device), remote);

  /// «معلّق» بمعنى S2 (بصمة أحدث التقاط ≠ بصمة آخر رفع).
  static Future<bool> isPending(SharedPreferences prefs) =>
      SyncStore.isPending(prefs);
}
