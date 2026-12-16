/// سياسة الذكر العائم — منطق خالص قابل للاختبار بلا أي منصة أو واجهة.
///
/// تفصل هذه السياسة قرارات «متى نطلب الصلاحية، ومتى نشغّل الخدمة، ومتى نوقفها»
/// عن الكود الأصلي، حتى تُختبر هذه القرارات فعليًا في CI.
library;

/// القرار التالي بشأن خدمة الذكر العائم.
enum ZikrOverlayAction {
  /// لا شيء مطلوب.
  none,

  /// نحتاج طلب صلاحية «الظهور فوق التطبيقات» من المستخدم.
  requestPermission,

  /// نشغّل الخدمة الأمامية (بعد تحقق الصلاحية، ومن داخل التطبيق فقط).
  start,

  /// نوقف الخدمة ونُزيل النافذة والإشعار.
  stop,
}

/// أقل مدة مسموحة بين ذكرين (دقائق) — مطابقة `ZikrOverlayLogic` في Kotlin.
const int kOverlayMinIntervalMinutes = 5;

/// أطول مدة مسموحة بين ذكرين (دقائق).
const int kOverlayMaxIntervalMinutes = 60;

/// حدود المدة المسموحة بلا رمي استثناء على قيمة شاذة.
int clampOverlayIntervalMinutes(int value) {
  if (value < kOverlayMinIntervalMinutes) return kOverlayMinIntervalMinutes;
  if (value > kOverlayMaxIntervalMinutes) return kOverlayMaxIntervalMinutes;
  return value;
}

/// قرار المزامنة الكامل.
///
/// القواعد:
/// - الميزة مطفأة ⇒ أوقف الخدمة إن كانت تعمل.
/// - مطفأة وتعمل ⇒ إيقاف.
/// - مفعّلة بلا صلاحية ⇒ اطلبها مرة واحدة (كي لا نُغرق المستخدم بطلب متكرر)،
///   وإن سبق الطلب فلا نفعل شيئًا حتى يعود من إعدادات النظام.
/// - مفعّلة وبصلاحية والخدمة متوقفة ⇒ تشغيل (من داخل التطبيق فقط).
/// - تعمل بالفعل ⇒ لا شيء (لا نُعيد التشغيل ولا نُظهر ذكرًا إضافيًا).
ZikrOverlayAction decideOverlayAction({
  required bool enabled,
  required bool permissionGranted,
  required bool running,
  required bool permissionRequested,
}) {
  if (!enabled) {
    return running ? ZikrOverlayAction.stop : ZikrOverlayAction.none;
  }
  if (!permissionGranted) {
    return permissionRequested
        ? ZikrOverlayAction.none
        : ZikrOverlayAction.requestPermission;
  }
  if (!running) return ZikrOverlayAction.start;
  return ZikrOverlayAction.none;
}

/// هل نص الذكر يحتاج تشغيل صوت الصلاة على النبي؟
///
/// القرار النهائي للتشغيل يبقى لبوابة القرآن (`QuranPlaybackGate`): أثناء
/// التلاوة يظهر الذكر بلا صوت دائمًا.
bool isSalawatZikr(String zikr) {
  return zikr.contains('صل على') ||
      zikr.contains('صلي على') ||
      zikr.contains('محمد');
}

/// يُشغَّل صوت الصلاة فقط إن كان الذكر صلاةً **و** سمحت البوابة بالصوت.
bool shouldPlaySalawatSound({
  required String zikr,
  required bool soundAllowed,
}) {
  if (!soundAllowed) return false;
  return isSalawatZikr(zikr);
}

/// نص الحالة المختصرة المعروض في الإعدادات (اختبارات + واجهة).
///
/// تُرجع مفتاحًا لا نصًا جاهزًا كي تبقى الترجمة في طبقة الواجهة فقط.
String overlayStatusKey({
  required bool enabled,
  required bool permissionGranted,
  required bool running,
  String? lastError,
}) {
  if (lastError != null && lastError.isNotEmpty) return 'error';
  if (!enabled) return 'off';
  if (!permissionGranted) return 'permission_missing';
  if (running) return 'running';
  return 'idle';
}
