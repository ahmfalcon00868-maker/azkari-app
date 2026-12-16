# إغلاق S3 — منع النسخ الاحتياطي على Android (الخيار أ)

**النطاق:** إعدادات Android فقط. لم يُمَس `main.dart` ولا منطق PRO/الدفع/المزامنة/قاعدة البيانات ولا `pubspec`.

---

## 1) الملفات والتغييرات

| الملف | الحالة | الأسطر | التغيير |
| --- | --- | --- | --- |
| `android_custom/app/src/main/res/xml/backup_rules.xml` | **جديد** | +22 | `full-backup-content` يستثني 9 مجالات |
| `android_custom/app/src/main/res/xml/data_extraction_rules.xml` | **جديد** | +33 | `cloud-backup` + `device-transfer`، 9 مجالات لكل منهما (18 استثناء) |
| `.github/workflows/build_apk.yml` | **معدّل** | +103/−1 | (أ) سكربت الترقيع يضيف `allowBackup="false"` + `fullBackupContent` + `dataExtractionRules` إلى الـManifest الناتج · (ب) فحص آلي على **APK النهائي**: السمات، معرّفات الموارد، فكّ XML المُحزَّم، المجالات، ومنع `<include>` |

**دمج CI (لا مجرد وجود الملفات):** `android_custom/.` يُنسخ فوق `android/` **قبل** الترقيع (`build_apk.yml:57-58` ثم `:100`)، والسمات تُكتب في `android/app/src/main/AndroidManifest.xml` نفسه، ثم يُبنى الـAPK — ولو لم تصل الموارد لكان `aapt` قد فشل عند `@xml/backup_rules` (البناء نفسه صار حارسًا).

## 2) محتوى القواعد

`backup_rules.xml` (كل مجال مستثنى كاملًا بـ`path="."`):
`root, file, database, sharedpref, external, device_root, device_file, device_database, device_sharedpref`.

`data_extraction_rules.xml`: نفس المجالات التسعة تحت **`cloud-backup`** ونفسها تحت **`device-transfer`** (نقل الجهاز على Android 12+ هو ما لا يكفيه `allowBackup=false` وحده).

## 3) دليل من الـAPK النهائي (لا من المصدر)

من `aapt2 dump xmltree/resources` على `app-release.apk` في تشغيل `46318849604`:

```
A: ...:allowBackup(0x01010280)=false
A: ...:fullBackupContent(0x010104eb)=@0x7f110001
A: ...:dataExtractionRules(0x0101063e)=@0x7f110002
packaged rules paths => res/Qq.xml | res/4j.xml      ← الأسماء مُقصّرة بالمحسِّن، والوصول بالموارد نجح
backup_rules excluded domains  => database,device_database,device_file,device_root,device_sharedpref,external,file,root,sharedpref
cloud-backup excluded domains  => database,device_database,device_file,device_root,device_sharedpref,external,file,root,sharedpref
device-transfer excluded domains => database,device_database,device_file,device_root,device_sharedpref,external,file,root,sharedpref
excluded domains => cloud-backup: 9 · device-transfer: 9
```

**ملاحظة أمانة:** أول نسخة من الفحص كانت تتحقق بـ«احتواء `0x0`» في سطر السمة، وهذا يطابق رقم السمة `0x01010280` ذاته ⇒ كان سيمرّ حتى لو كانت القيمة `true`. شُدِّد الفحص إلى `=(false|0x0)$` وأُعيد البناء للتأكد — الأرقام أعلاه من التشغيل بعد التشديد.

## 4) النتائج

| البند | التشغيل | النتيجة |
| --- | --- | --- |
| Code checks | `46318850449` (sha `de012f6`) | `tests +177: All tests passed` · صفر أخطاء/تحذيرات |
| Build APK (مع الفحص الجديد) | `46318849604` | **نجاح** — كل فحوص النسخ الاحتياطي مرّت |
| APK | — | `sha256 0809a845…769fa7e` · 66,217,215 بايت (+1,168 عن 66,216,047) · `1.1.0+2` · الشهادة `6656d653…7d3d` بلا تغيير |

## 5) تأكيد النطاق

لم يتغيّر: `main.dart`، منطق PRO/الدفع، المزامنة، قاعدة البيانات/RLS/Edge Functions، `pubspec.yaml/lock`، الإصدار، ولا أي ميزة. لا دمج إلى `main`، لا نشر، ولا بدء S4.
