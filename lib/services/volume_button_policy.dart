/// قرار تفعيل اعتراض أزرار الصوت الجانبية.
///
/// المشكلة الأصلية: كان الاعتراض يُفعَّل عند النقر على تبويب السبحة فقط، فإذا
/// وصل المستخدم للتبويب بالتمرير بقي معطّلًا؛ وبالمقابل كان يبقى مفعّلًا عند
/// فتح شاشة فرعية (قارئ سورة مثلًا) أو عند خروج التطبيق من المقدمة.
/// هذا الملف يحوّل القرار إلى دالة خالصة قابلة للاختبار.
library;

/// ترتيب تبويب السبحة في شريط التنقل السفلي.
const int kTasbihTabIndex = 3;

/// هل يجب أن يعترض التطبيق أزرار الصوت الآن؟
///
/// [prefEnabled] إعداد المستخدم («التسبيح بأزرار الصوت»).
/// [tabIndex] التبويب الحالي.
/// [routeIsCurrent] هل شاشة الشل هي الشاشة الظاهرة (لا توجد شاشة فرعية فوقها).
/// [appResumed] هل التطبيق في المقدمة.
bool shouldCaptureVolumeButtons({
  required bool prefEnabled,
  required int tabIndex,
  required bool routeIsCurrent,
  required bool appResumed,
}) =>
    prefEnabled &&
    tabIndex == kTasbihTabIndex &&
    routeIsCurrent &&
    appResumed;
