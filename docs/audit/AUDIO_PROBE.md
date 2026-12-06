# نتيجة فحص روابط القراء (CI)

التشغيل 47654571002 · الالتزام 31b4a796ddc3ca14b7c8ad73fd466a93a76e2ad5 · الآيات: 001001 · 002255 · 036001

| القارئ | المجلد الحالي | الأكواد | الحكم |
|---|---|---|---|
| `ar.ibrahimakhdar` | `Ibrahim_Akhdar_32kbps` | 200, 200, 200 | OK |
| `ar.abubakrshatri` | `Abu_Bakr_Ash-Shaatree_128kbps` | 200, 200, 200 | OK |
| `ar.ahmedajamy` | `Ahmed_ibn_Ali_al-Ajamy_128kbps_ketaballah.net` | 200, 200, 200 | OK |
| `ar.akramalaqimy` | `Akram_AlAlaqimy_128kbps` | 200, 200, 200 | OK |
| `ar.aymansowaid` | `Ayman_Sowaid_64kbps` | 200, 200, 200 | OK |
| `ar.khalifaltunaiji` | `khalefa_al_tunaiji_64kbps` | 200, 200, 200 | OK |
| `ar.saadalghamdi` | `Ghamadi_40kbps` | 200, 200, 200 | OK |
| `ar.saudalshuraim` | `Saood_ash-Shuraym_128kbps` | 200, 200, 200 | OK |
| `ar.sahl` | `Sahl_Yassin_128kbps` | 200, 200, 200 | OK |
| `ar.salahbudair` | `Salah_Al_Budair_128kbps` | 200, 200, 200 | OK |
| `ar.salahbukhatir` | `Salaah_AbdulRahman_Bukhatir_128kbps` | 200, 200, 200 | OK |
| `ar.abdulbasitmurattal` | `Abdul_Basit_Murattal_192kbps` | 200, 200, 200 | OK |
| `ar.abdurrahmaansudais` | `Abdurrahmaan_As-Sudais_192kbps` | 200, 200, 200 | OK |
| `ar.abdullahbasfar` | `Abdullah_Basfar_192kbps` | 200, 200, 200 | OK |
| `ar.abdullahjuhany` | `Abdullaah_3awwaad_Al-Juhaynee_128kbps` | 200, 200, 200 | OK |
| `ar.abdullahmatroud` | `Abdullah_Matroud_128kbps` | 200, 200, 200 | OK |
| `ar.abdulmuhsinalqasim` | `Abdul_Muhsin_Al_Qasim_192kbps` | 404, 404, 404 | FAIL |
| `ar.hudhaify` | `Hudhaify_128kbps` | 200, 200, 200 | OK |
| `ar.alijaber` | `Ali_Jaber_64kbps` | 200, 200, 200 | OK |
| `ar.faresabbad` | `Fares_Abbad_64kbps` | 200, 200, 200 | OK |
| `ar.mahermuaiqly` | `MaherAlMuaiqly128kbps` | 200, 200, 200 | OK |
| `ar.muhammadayyub` | `Muhammad_Ayyoub_128kbps` | 200, 200, 200 | OK |
| `ar.muhammadjibreel` | `Muhammad_Jibreel_128kbps` | 200, 200, 200 | OK |
| `ar.minshawi` | `Minshawy_Murattal_128kbps` | 200, 200, 200 | OK |
| `ar.muhammadtablawi` | `Mohammad_al_Tablaway_128kbps` | 200, 200, 200 | OK |
| `ar.husary` | `Husary_128kbps` | 200, 200, 200 | OK |
| `ar.mahmoudbanna` | `mahmoud_ali_al_banna_32kbps` | 200, 200, 200 | OK |
| `ar.alafasy` | `Alafasy_128kbps` | 200, 200, 200 | OK |
| `ar.mustafaismail` | `Mustafa_Ismail_48kbps` | 200, 200, 404 | FAIL |
| `ar.nasseralqatami` | `Nasser_Alqatami_128kbps` | 200, 200, 200 | OK |
| `ar.haniarrifai` | `Hani_Rifai_192kbps` | 200, 200, 200 | OK |
| `ar.yasseraldossari` | `Yasser_Ad-Dussary_128kbps` | 200, 200, 200 | OK |
| `ar.yassinaljazaery` | `Yassin_Al_Jazaery_64kbps` | 404, 404, 404 | FAIL |

المعطّل: 3 من 33

## مجلدات بديلة تعمل (3/3)

| المجلد | الأكواد |
|---|---|
| `Abu_Bakr_Ash-Shaatree_128kbps` | 200, 200, 200 |

## مصادر صوت بديلة

| المصدر | القارئ | الأكواد |
|---|---|---|
| `islamic.network` | `ar.abdulmuhsinalqasim` | 403, 403, 403 |
| `islamic.network` | `ar.mustafaismail` | 403, 403, 403 |
| `islamic.network` | `ar.abubakrshatri` | 403, 403, 403 |
| `islamic.network` | `ar.alafasy` | 200, 200, 200 |
| `verses.quran.com` | `ar.abdulmuhsinalqasim` | 404, 404, 404 |
| `verses.quran.com` | `ar.mustafaismail` | 404, 404, 404 |

## ملاحظات تحقق (بعد إصلاح الشاطري)

| القارئ | قبل | بعد |
|---|---|---|
| أبو بكر الشاطري | `Abu_Bakr_Ash-Shatri_128kbps` → 404×3 | **`Abu_Bakr_Ash-Shaatree_128kbps` → 200×3** ✅ |
| بقية القراء (30) | 200×3 | 200×3 بلا تغيير ✅ |
| عبد المحسن القاسم | 404×3 | 404×3 (موسوم «غير متاح مؤقتًا») |
| مصطفى إسماعيل | 200·200·404 | كما هو (موسوم «غير متاح مؤقتًا») |
| ياسين الجزائري | 404×3 | 404×3 (**9 إملاءات بديلة كلها 404**) |
