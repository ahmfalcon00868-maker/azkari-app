# تقرير عطل: `Unable to start receiver com.flc.azkari.AyahWidgetProvider`

- **التاريخ:** 2026-12-16
- **النظام:** Android 16 (API 36) — مُعاد إنتاجه على محاكي `sdk_gphone64_x86_64`، ومُلاحَظ أصلًا على جهاز المستخدم (arm64)
- **الحالة:** مُثبت السبب ومُصلَح، والتحقق بعد الإصلاح ناجح
- **الإصدار:** `1.1.0+2` (لم يُغيَّر)

## 1) الـ Stack Trace الكامل (من CrashRecorder على API 36)

```
time: 2026-12-16 10:33:47
thread: main
device: Google sdk_gphone64_x86_64 sdk=36
exception: java.lang.RuntimeException: Unable to start receiver
  com.flc.azkari.AyahWidgetProvider: java.lang.IllegalArgumentException:
  pendingIntentBackgroundActivityStartMode must not be set when creating a PendingIntent
stack:
java.lang.RuntimeException: Unable to start receiver com.flc.azkari.AyahWidgetProvider: java.lang.IllegalArgumentException: pendingIntentBackgroundActivityStartMode must not be set when creating a PendingIntent
	at android.app.ActivityThread.handleReceiver(ActivityThread.java:5038)
	at android.app.ActivityThread.-$$Nest$mhandleReceiver(Unknown Source:0)
	at android.app.ActivityThread$H.handleMessage(ActivityThread.java:2577)
	at android.os.Handler.dispatchMessage(Handler.java:110)
	at android.os.Looper.loopOnce(Looper.java:248)
	at android.os.Looper.loop(Looper.java:338)
	at android.app.ActivityThread.main(ActivityThread.java:9067)
	at java.lang.reflect.Method.invoke(Native Method)
	at com.android.internal.os.RuntimeInit$MethodAndArgsCaller.run(RuntimeInit.java:593)
	at com.android.internal.os.ZygoteInit.main(ZygoteInit.java:932)
Caused by: java.lang.IllegalArgumentException: pendingIntentBackgroundActivityStartMode must not be set when creating a PendingIntent
	at android.os.Parcel.createExceptionOrNull(Parcel.java:3344)
	at android.os.Parcel.createException(Parcel.java:3324)
	at android.os.Parcel.readException(Parcel.java:3307)
	at android.os.Parcel.readException(Parcel.java:3249)
	at android.app.IActivityManager$Stub$Proxy.getIntentSenderWithFeature(IActivityManager.java:7082)
	at android.app.PendingIntent.getActivityAsUser(PendingIntent.java:579)
	at android.app.PendingIntent.getActivity(PendingIntent.java:560)
	at a2.c(r8-map-id-...:45)                    // es.antonborri.home_widget.HomeWidgetLaunchIntent.getActivity
	at com.flc.azkari.AyahWidgetProvider.a(...:85) // render()
	at com.flc.azkari.AyahWidgetProvider.onUpdate(...:16)
	at android.appwidget.AppWidgetProvider.onReceive(AppWidgetProvider.java:71)
	at com.flc.azkari.AyahWidgetProvider.onReceive(...:7)
	at android.app.ActivityThread.handleReceiver(ActivityThread.java:5029)
	... 9 more
Caused by: android.os.RemoteException: Remote stack trace:
	at com.android.server.am.PendingIntentController.getIntentSender(PendingIntentController.java:145)
	at com.android.server.am.ActivityManagerService.getIntentSenderWithFeatureAsApp(ActivityManagerService.java:5579)
	at com.android.server.am.ActivityManagerService.getIntentSenderWithFeature(ActivityManagerService.java:5472)
	at android.app.IActivityManager$Stub.onTransact(IActivityManager.java:3508)
	at com.android.server.am.ActivityManagerService.onTransact(ActivityManagerService.java:2735)
```

> أسماء `a2.c` و`AyahWidgetProvider.a` هي نتائج R8 (البناء المُصغَّر). الملف المصدر
> والسطر: `AyahWidgetProvider.kt` → `render()` (السطر 66 قبل الإصلاح).

## 2) السبب الجذري

`home_widget 0.6.0` في `HomeWidgetLaunchIntent.getActivity()` تنفّذ، على
`Build.VERSION.SDK_INT >= 34`:

```kotlin
val options = ActivityOptions.makeBasic()
options.pendingIntentBackgroundActivityStartMode =
    ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED
return PendingIntent.getActivity(context, 0, intent, flags, options.toBundle())
```

`pendingIntentBackgroundActivityStartMode` خيار خاص بـ**إرسال** `PendingIntent`
لا بإنشائه؛ فيرفضه النظام في `PendingIntentController.getIntentSender`
بـ`IllegalArgumentException`. الاستثناء يخرج من `onReceive`، فيُغلِّف النظام
الخطأ بـ`RuntimeException: Unable to start receiver …` **ويموت التطبيق كله**
(وليس الويدجت فقط). لذلك لا يظهر السبب في رسالة الاستثناء العليا.

- يحدث على **أندرويد 14+ (API 34)** فقط ⇒ لا يظهر على أندرويد 8–13.
- يحدث **عند بثّ تحديث الويدجت** لا عند فتح التطبيق. وبما أن
  `updatePeriodMillis = 1800000` (كل 30 دقيقة) ومشغّل الشاشة يطلب تحديثًا بعد
  التثبيت/التحديث، يبدو للمستخدم كأن التطبيق «يُغلق» بعد فتحه أو من تلقاء نفسه.

## 3) الإصلاح

`WidgetLaunchIntents.openApp(context, uri, requestCode)` جديد يبني الـ PendingIntent
بلا `ActivityOptions` إطلاقًا، مع الحفاظ على عقد home_widget:
`action = HOME_WIDGET_LAUNCH_ACTION`، `data = azkari://azkar` أو `azkari://tasbih`،
و`FLAG_IMMUTABLE`.

| الملف | التغيير |
|---|---|
| `WidgetLaunchIntents.kt` (جديد) | بناء الـ PendingIntent الصحيح |
| `AyahWidgetProvider.kt` | استبدال `HomeWidgetLaunchIntent.getActivity(...)` (سطر 66) وحذف الاستيراد |
| `TasbihWidgetProvider.kt` | نفس العلة (سطر 118) — أُصلحت بنفس الطريقة |
| `CrashRecorder.kt` | المختصر يعرض `Caused by` + أول إطار من كود التطبيق؛ الإشعار يعرض 6 إطارات |
| `MainActivity.kt` | قناة `com.flc.azkari/crash` (`last`/`summary`/`clear`) |
| `lib/services/crash_report_service.dart` (جديد) | قراءة التقرير من Dart |
| `lib/main.dart` | بطاقة «تقرير آخر عطل» في الإعدادات مع «نسخ التقرير كاملًا» و«مسح» |
| `test/widget_pending_intent_test.dart` (جديد) | 5 حراس يمنعون رجوع الاستدعاء المسبب |

## 4) الأدلة (قبل/بعد على API 36، نفس البثّ ونفس المعرّف)

| القياس | قبل الإصلاح `af5f04a5…` | بعد الإصلاح `0bcc1448…` |
|---|---|---|
| عملية التطبيق قبل البثّ | 2476 | 2176 |
| عملية التطبيق بعد بثّ ويدجت الآية | **DEAD** | 2176 (حية) |
| سجل `AzkariCrash` | الـ stack أعلاه | فارغ |
| `logcat -b crash` | يحتوي الحادث | فارغ |
| ويدجت التسبيح | DEAD | حي |

مهمة التشخيص: `widget-receiver-diagnosis` (مدخل `widget_repro=true`) في
`.github/workflows/build_apk.yml`.

## 5) ملاحظة عن ARM64

لم يُشغَّل محاكي arm64 (بلا KVM على رانرات x86_64). لكن العطل **لوحظ على جهاز
المستخدم arm64** و**أُعيد إنتاجه على x86_64** ⇒ لا علاقة له بالمعمارية: الاستثناء
يُطلقه إطار النظام نفسه (`PendingIntent.getActivityAsUser`) بشرط `SDK_INT >= 34`
غير المشروط.
