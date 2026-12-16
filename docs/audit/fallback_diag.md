# تشخيص واجهة quran.com

- `https://api.quran.com/api/v4/resources/recitations?language=ar` → **200** · 1812 بايت
```json
{"recitations":[{"id":8,"reciter_name":"Mohamed Siddiq al-Minshawi","style":"Mujawwad","translated_name":{"name":"محمد صديق المنشاوي","language_name":"arabic"}},{"id":2,"reciter_name":"AbdulBaset AbdulSamad","style":"Murattal","translated_name":{"name":"عبد الباسط عبد ا�
```
- عدد العناصر: **12**
- نموذج: {"id": 8, "reciter_name": "Mohamed Siddiq al-Minshawi", "style": "Mujawwad", "translated_name": {"name": "محمد صديق المنشاوي", "language_name": "arabic"}}
- نموذج: {"id": 2, "reciter_name": "AbdulBaset AbdulSamad", "style": "Murattal", "translated_name": {"name": "عبد الباسط عبد الصمد", "language_name": "arabic"}}
- نموذج: {"id": 1, "reciter_name": "AbdulBaset AbdulSamad", "style": "Mujawwad", "translated_name": {"name": "عبد الباسط عبد الصمد", "language_name": "arabic"}}
- `https://api.quran.com/api/v4/resources/recitations` → **200** · 1710 بايت
```json
{"recitations":[{"id":2,"reciter_name":"AbdulBaset AbdulSamad","style":"Murattal","translated_name":{"name":"AbdulBaset AbdulSamad","language_name":"english"}},{"id":1,"reciter_name":"AbdulBaset AbdulSamad","style":"Mujawwad","translated_name":{"name":"AbdulBaset AbdulSamad","language_name":"english
```
- عدد العناصر: **12**
- نموذج: {"id": 2, "reciter_name": "AbdulBaset AbdulSamad", "style": "Murattal", "translated_name": {"name": "AbdulBaset AbdulSamad", "language_name": "english"}}
- نموذج: {"id": 1, "reciter_name": "AbdulBaset AbdulSamad", "style": "Mujawwad", "translated_name": {"name": "AbdulBaset AbdulSamad", "language_name": "english"}}
- نموذج: {"id": 3, "reciter_name": "Abdur-Rahman as-Sudais", "style": null, "translated_name": {"name": "Abdur-Rahman as-Sudais", "language_name": "english"}}
- `https://api.qurancdn.com/api/qdc/resources/recitations?language=ar` → **404** · 34 بايت
```json
{"status":404,"error":"Not Found"}
```
- عدد العناصر: **0**
