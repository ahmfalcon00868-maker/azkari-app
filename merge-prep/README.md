# merge-prep — حزمة تجهيز الدمج النظيف

حزمة **تنفيذ فقط** لنقل كود التطبيق المختبَر `05e4dae` إلى فرع دمج نظيف من `main`، بلا دمج وبلا نشر.

## الملفات

| الملف | الوصف |
|---|---|
| `files.tsv` | بيان كل ملفات الفرق `main → 05e4dae` (296 صفًا) مع قرار `INCLUDE`/`EXCLUDE`/`DELETE` وسببه |
| `extra-files.txt` | 45 ملفًا تُؤخذ من رأس الفرع: 4 تقارير (r17/r18/r19/الإغلاق) + 41 ملف دليل مرجعي |
| `make_clean_branch.sh` | ينشئ الفرع، ينقل المشمول، يحذف `test/widget_test.dart`، يتحقق من الحرّاس، ثم يلتزم — **معاينة افتراضيًا** |
| `verify.sh` | فحص آلي للحزمة والحرّاس (لا يغيّر شيئًا) |
| `MERGE_REPORT.md` | التقرير الكامل: منقول/مستبعد/مخاطر/اختبارات/خطوات |
| `PR_BODY.md` | نص الـDraft PR الجاهز |

## التنفيذ في ثلاث خطوات

```bash
bash merge-prep/verify.sh                                  # تحقق (آمن)
bash merge-prep/make_clean_branch.sh                       # معاينة
bash merge-prep/make_clean_branch.sh --apply --push        # إنشاء + دفع (CI يعمل تلقائيًا)
```

ثم (اختياري) فتح Draft PR:

```bash
gh pr create --draft --base main --head merge/azkari-1.1.0-tested-05e4dae \
  --title "merge-prep: كود Azkari المختبَر 05e4dae (Draft — للمراجعة فقط)" \
  --body-file merge-prep/PR_BODY.md
```

## متغيّرات اختيارية

| المتغيّر | الافتراضي | الاستخدام |
|---|---|---|
| `CODE_SHA` | `05e4dae602861dfeafd2ad77ceb627485ccbb936` | كود التطبيق المختبَر |
| `QA_SHA` | رأس الفرع الحالي | مصدر التقارير وملخصات الأدلة |
| `BASE` | `origin/main` | أساس الدمج |
| `NEW_BRANCH` | `merge/azkari-1.1.0-tested-05e4dae` | اسم فرع الدمج |
| `WITH_SUMMARY` | `1` | `0` = استبعاد `summary.json` (أخف بـ~3.4MB) |

## ضمانات

- السكربت **لا يدمج ولا ينشر** ولا يلمس `version.json` ولا يفعّل تحديثات/مزامنة.
- يتوقف فورًا عند: عدم انحدار الكود من `main` · شجرة متسخة · فرع موجود · فشل Release Guard · تغيّر `version.json` · أي تفعيل تحديث/مزامنة.
- لا يحذف أي فرع ولا أي دليل من فرع التطوير — كل المستبعد يبقى هناك.
