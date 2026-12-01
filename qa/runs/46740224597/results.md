# QA run

run_id: 46740224597
request: manual
scenario: r18q-habits-morning
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: PASS** — steps 1366 · pass 1366 · fail 0 · blocked 0

| # | action | status | detail | evidence |
|---|--------|--------|--------|----------|
| 1 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 2 | sleep | **PASS** | slept 9000ms |  |
| 3 | tap_text | **PASS** | tap 'متابعة' @ (360,1225) |  |
| 4 | sleep | **PASS** | slept 3000ms |  |
| 5 | tap_text | **PASS** | tap 'مركز الإشعارات' @ (360,328) |  |
| 6 | sleep | **PASS** | slept 2500ms |  |
| 7 | tap_text | **PASS** | tap 'متوازن' @ (360,1007) |  |
| 8 | sleep | **PASS** | slept 2500ms |  |
| 9 | tap_text | **PASS** | tap 'متابعة' @ (360,1104) |  |
| 10 | tap_text | **PASS** | tap 'تم' @ (500,1096) |  |
| 11 | sleep | **PASS** | slept 4000ms |  |
| 12 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 13 | sleep | **PASS** | slept 1500ms |  |
| 14 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=ba7db27f33406220) |  |
| 15 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 16 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 17 | sleep | **PASS** | slept 2500ms |  |
| 18 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 19 | sleep | **PASS** | slept 800ms |  |
| 20 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 21 | sleep | **PASS** | slept 400ms |  |
| 22 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 23 | sleep | **PASS** | slept 400ms |  |
| 24 | tap_text | **PASS** | tap 'أذكار الصباح' @ (529,306) |  |
| 25 | sleep | **PASS** | slept 2500ms |  |
| 26 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 27 | sleep | **PASS** | slept 1200ms |  |
| 28 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 29 | logcat_mark | **PASS** | logcat/reader_open.txt |  |
| 30 | sleep | **PASS** | slept 1200ms |  |
| 31 | swipe | **PASS** | swipe |  |
| 32 | sleep | **PASS** | slept 1200ms |  |
| 33 | swipe | **PASS** | swipe |  |
| 34 | sleep | **PASS** | slept 1200ms |  |
| 35 | tap_xy | **PASS** | tap (360,586) |  |
| 36 | sleep | **PASS** | slept 120ms |  |
| 37 | tap_xy | **PASS** | tap (360,616) |  |
| 38 | sleep | **PASS** | slept 120ms |  |
| 39 | tap_xy | **PASS** | tap (360,646) |  |
| 40 | sleep | **PASS** | slept 120ms |  |
| 41 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_41_tap_text.txt, shots/41_tap_text_FAIL.png |
| 42 | sleep | **PASS** | slept 400ms |  |
| 43 | swipe | **PASS** | swipe |  |
| 44 | sleep | **PASS** | slept 1200ms |  |
| 45 | swipe | **PASS** | swipe |  |
| 46 | sleep | **PASS** | slept 1200ms |  |
| 47 | tap_xy | **PASS** | tap (360,672) |  |
| 48 | sleep | **PASS** | slept 120ms |  |
| 49 | tap_xy | **PASS** | tap (360,702) |  |
| 50 | sleep | **PASS** | slept 120ms |  |
| 51 | tap_xy | **PASS** | tap (360,732) |  |
| 52 | sleep | **PASS** | slept 120ms |  |
| 53 | tap_xy | **PASS** | tap (360,672) |  |
| 54 | sleep | **PASS** | slept 120ms |  |
| 55 | tap_xy | **PASS** | tap (360,702) |  |
| 56 | sleep | **PASS** | slept 120ms |  |
| 57 | tap_xy | **PASS** | tap (360,732) |  |
| 58 | sleep | **PASS** | slept 120ms |  |
| 59 | tap_xy | **PASS** | tap (360,672) |  |
| 60 | sleep | **PASS** | slept 120ms |  |
| 61 | tap_xy | **PASS** | tap (360,702) |  |
| 62 | sleep | **PASS** | slept 120ms |  |
| 63 | tap_xy | **PASS** | tap (360,732) |  |
| 64 | sleep | **PASS** | slept 120ms |  |
| 65 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_65_tap_text.txt, shots/65_tap_text_FAIL.png |
| 66 | sleep | **PASS** | slept 400ms |  |
| 67 | swipe | **PASS** | swipe |  |
| 68 | sleep | **PASS** | slept 1200ms |  |
| 69 | swipe | **PASS** | swipe |  |
| 70 | sleep | **PASS** | slept 1200ms |  |
| 71 | swipe | **PASS** | swipe |  |
| 72 | sleep | **PASS** | slept 1200ms |  |
| 73 | tap_xy | **PASS** | tap (360,476) |  |
| 74 | sleep | **PASS** | slept 120ms |  |
| 75 | tap_xy | **PASS** | tap (360,506) |  |
| 76 | sleep | **PASS** | slept 120ms |  |
| 77 | tap_xy | **PASS** | tap (360,536) |  |
| 78 | sleep | **PASS** | slept 120ms |  |
| 79 | tap_xy | **PASS** | tap (360,476) |  |
| 80 | sleep | **PASS** | slept 120ms |  |
| 81 | tap_xy | **PASS** | tap (360,506) |  |
| 82 | sleep | **PASS** | slept 120ms |  |
| 83 | tap_xy | **PASS** | tap (360,536) |  |
| 84 | sleep | **PASS** | slept 120ms |  |
| 85 | tap_xy | **PASS** | tap (360,476) |  |
| 86 | sleep | **PASS** | slept 120ms |  |
| 87 | tap_xy | **PASS** | tap (360,506) |  |
| 88 | sleep | **PASS** | slept 120ms |  |
| 89 | tap_xy | **PASS** | tap (360,536) |  |
| 90 | sleep | **PASS** | slept 120ms |  |
| 91 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_91_tap_text.txt, shots/91_tap_text_FAIL.png |
| 92 | sleep | **PASS** | slept 400ms |  |
| 93 | swipe | **PASS** | swipe |  |
| 94 | sleep | **PASS** | slept 1200ms |  |
| 95 | swipe | **PASS** | swipe |  |
| 96 | sleep | **PASS** | slept 1200ms |  |
| 97 | tap_xy | **PASS** | tap (360,580) |  |
| 98 | sleep | **PASS** | slept 120ms |  |
| 99 | tap_xy | **PASS** | tap (360,610) |  |
| 100 | sleep | **PASS** | slept 120ms |  |
| 101 | tap_xy | **PASS** | tap (360,640) |  |
| 102 | sleep | **PASS** | slept 120ms |  |
| 103 | tap_xy | **PASS** | tap (360,580) |  |
| 104 | sleep | **PASS** | slept 120ms |  |
| 105 | tap_xy | **PASS** | tap (360,610) |  |
| 106 | sleep | **PASS** | slept 120ms |  |
| 107 | tap_xy | **PASS** | tap (360,640) |  |
| 108 | sleep | **PASS** | slept 120ms |  |
| 109 | tap_xy | **PASS** | tap (360,580) |  |
| 110 | sleep | **PASS** | slept 120ms |  |
| 111 | tap_xy | **PASS** | tap (360,610) |  |
| 112 | sleep | **PASS** | slept 120ms |  |
| 113 | tap_xy | **PASS** | tap (360,640) |  |
| 114 | sleep | **PASS** | slept 120ms |  |
| 115 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_115_tap_text.txt, shots/115_tap_text_FAIL.png |
| 116 | sleep | **PASS** | slept 400ms |  |
| 117 | swipe | **PASS** | swipe |  |
| 118 | sleep | **PASS** | slept 1200ms |  |
| 119 | swipe | **PASS** | swipe |  |
| 120 | sleep | **PASS** | slept 1200ms |  |
| 121 | swipe | **PASS** | swipe |  |
| 122 | sleep | **PASS** | slept 1200ms |  |
| 123 | tap_xy | **PASS** | tap (360,703) |  |
| 124 | sleep | **PASS** | slept 120ms |  |
| 125 | tap_xy | **PASS** | tap (360,733) |  |
| 126 | sleep | **PASS** | slept 120ms |  |
| 127 | tap_xy | **PASS** | tap (360,763) |  |
| 128 | sleep | **PASS** | slept 120ms |  |
| 129 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_129_tap_text.txt, shots/129_tap_text_FAIL.png |
| 130 | sleep | **PASS** | slept 400ms |  |
| 131 | swipe | **PASS** | swipe |  |
| 132 | sleep | **PASS** | slept 1200ms |  |
| 133 | swipe | **PASS** | swipe |  |
| 134 | sleep | **PASS** | slept 1200ms |  |
| 135 | swipe | **PASS** | swipe |  |
| 136 | sleep | **PASS** | slept 1200ms |  |
| 137 | tap_xy | **PASS** | tap (360,629) |  |
| 138 | sleep | **PASS** | slept 120ms |  |
| 139 | tap_xy | **PASS** | tap (360,659) |  |
| 140 | sleep | **PASS** | slept 120ms |  |
| 141 | tap_xy | **PASS** | tap (360,689) |  |
| 142 | sleep | **PASS** | slept 120ms |  |
| 143 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_143_tap_text.txt, shots/143_tap_text_FAIL.png |
| 144 | sleep | **PASS** | slept 400ms |  |
| 145 | swipe | **PASS** | swipe |  |
| 146 | sleep | **PASS** | slept 1200ms |  |
| 147 | swipe | **PASS** | swipe |  |
| 148 | sleep | **PASS** | slept 1200ms |  |
| 149 | tap_xy | **PASS** | tap (360,567) |  |
| 150 | sleep | **PASS** | slept 120ms |  |
| 151 | tap_xy | **PASS** | tap (360,597) |  |
| 152 | sleep | **PASS** | slept 120ms |  |
| 153 | tap_xy | **PASS** | tap (360,627) |  |
| 154 | sleep | **PASS** | slept 120ms |  |
| 155 | tap_xy | **PASS** | tap (360,567) |  |
| 156 | sleep | **PASS** | slept 120ms |  |
| 157 | tap_xy | **PASS** | tap (360,597) |  |
| 158 | sleep | **PASS** | slept 120ms |  |
| 159 | tap_xy | **PASS** | tap (360,627) |  |
| 160 | sleep | **PASS** | slept 120ms |  |
| 161 | tap_xy | **PASS** | tap (360,567) |  |
| 162 | sleep | **PASS** | slept 120ms |  |
| 163 | tap_xy | **PASS** | tap (360,597) |  |
| 164 | sleep | **PASS** | slept 120ms |  |
| 165 | tap_xy | **PASS** | tap (360,627) |  |
| 166 | sleep | **PASS** | slept 120ms |  |
| 167 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_167_tap_text.txt, shots/167_tap_text_FAIL.png |
| 168 | sleep | **PASS** | slept 400ms |  |
| 169 | swipe | **PASS** | swipe |  |
| 170 | sleep | **PASS** | slept 1200ms |  |
| 171 | swipe | **PASS** | swipe |  |
| 172 | sleep | **PASS** | slept 1200ms |  |
| 173 | tap_xy | **PASS** | tap (360,701) |  |
| 174 | sleep | **PASS** | slept 120ms |  |
| 175 | tap_xy | **PASS** | tap (360,731) |  |
| 176 | sleep | **PASS** | slept 120ms |  |
| 177 | tap_xy | **PASS** | tap (360,761) |  |
| 178 | sleep | **PASS** | slept 120ms |  |
| 179 | tap_xy | **PASS** | tap (360,701) |  |
| 180 | sleep | **PASS** | slept 120ms |  |
| 181 | tap_xy | **PASS** | tap (360,731) |  |
| 182 | sleep | **PASS** | slept 120ms |  |
| 183 | tap_xy | **PASS** | tap (360,761) |  |
| 184 | sleep | **PASS** | slept 120ms |  |
| 185 | tap_xy | **PASS** | tap (360,701) |  |
| 186 | sleep | **PASS** | slept 120ms |  |
| 187 | tap_xy | **PASS** | tap (360,731) |  |
| 188 | sleep | **PASS** | slept 120ms |  |
| 189 | tap_xy | **PASS** | tap (360,761) |  |
| 190 | sleep | **PASS** | slept 120ms |  |
| 191 | tap_xy | **PASS** | tap (360,701) |  |
| 192 | sleep | **PASS** | slept 120ms |  |
| 193 | tap_xy | **PASS** | tap (360,731) |  |
| 194 | sleep | **PASS** | slept 120ms |  |
| 195 | tap_xy | **PASS** | tap (360,761) |  |
| 196 | sleep | **PASS** | slept 120ms |  |
| 197 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_197_tap_text.txt, shots/197_tap_text_FAIL.png |
| 198 | sleep | **PASS** | slept 400ms |  |
| 199 | swipe | **PASS** | swipe |  |
| 200 | sleep | **PASS** | slept 1200ms |  |
| 201 | swipe | **PASS** | swipe |  |
| 202 | sleep | **PASS** | slept 1200ms |  |
| 203 | tap_xy | **PASS** | tap (360,691) |  |
| 204 | sleep | **PASS** | slept 120ms |  |
| 205 | tap_xy | **PASS** | tap (360,721) |  |
| 206 | sleep | **PASS** | slept 120ms |  |
| 207 | tap_xy | **PASS** | tap (360,751) |  |
| 208 | sleep | **PASS** | slept 120ms |  |
| 209 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_209_tap_text.txt, shots/209_tap_text_FAIL.png |
| 210 | sleep | **PASS** | slept 400ms |  |
| 211 | swipe | **PASS** | swipe |  |
| 212 | sleep | **PASS** | slept 1200ms |  |
| 213 | swipe | **PASS** | swipe |  |
| 214 | sleep | **PASS** | slept 1200ms |  |
| 215 | tap_xy | **PASS** | tap (360,593) |  |
| 216 | sleep | **PASS** | slept 120ms |  |
| 217 | tap_xy | **PASS** | tap (360,623) |  |
| 218 | sleep | **PASS** | slept 120ms |  |
| 219 | tap_xy | **PASS** | tap (360,653) |  |
| 220 | sleep | **PASS** | slept 120ms |  |
| 221 | tap_xy | **PASS** | tap (360,593) |  |
| 222 | sleep | **PASS** | slept 120ms |  |
| 223 | tap_xy | **PASS** | tap (360,623) |  |
| 224 | sleep | **PASS** | slept 120ms |  |
| 225 | tap_xy | **PASS** | tap (360,653) |  |
| 226 | sleep | **PASS** | slept 120ms |  |
| 227 | tap_xy | **PASS** | tap (360,593) |  |
| 228 | sleep | **PASS** | slept 120ms |  |
| 229 | tap_xy | **PASS** | tap (360,623) |  |
| 230 | sleep | **PASS** | slept 120ms |  |
| 231 | tap_xy | **PASS** | tap (360,653) |  |
| 232 | sleep | **PASS** | slept 120ms |  |
| 233 | tap_xy | **PASS** | tap (360,593) |  |
| 234 | sleep | **PASS** | slept 120ms |  |
| 235 | tap_xy | **PASS** | tap (360,623) |  |
| 236 | sleep | **PASS** | slept 120ms |  |
| 237 | tap_xy | **PASS** | tap (360,653) |  |
| 238 | sleep | **PASS** | slept 120ms |  |
| 239 | tap_xy | **PASS** | tap (360,593) |  |
| 240 | sleep | **PASS** | slept 120ms |  |
| 241 | tap_xy | **PASS** | tap (360,623) |  |
| 242 | sleep | **PASS** | slept 120ms |  |
| 243 | tap_xy | **PASS** | tap (360,653) |  |
| 244 | sleep | **PASS** | slept 120ms |  |
| 245 | tap_xy | **PASS** | tap (360,593) |  |
| 246 | sleep | **PASS** | slept 120ms |  |
| 247 | tap_xy | **PASS** | tap (360,623) |  |
| 248 | sleep | **PASS** | slept 120ms |  |
| 249 | tap_xy | **PASS** | tap (360,653) |  |
| 250 | sleep | **PASS** | slept 120ms |  |
| 251 | tap_xy | **PASS** | tap (360,593) |  |
| 252 | sleep | **PASS** | slept 120ms |  |
| 253 | tap_xy | **PASS** | tap (360,623) |  |
| 254 | sleep | **PASS** | slept 120ms |  |
| 255 | tap_xy | **PASS** | tap (360,653) |  |
| 256 | sleep | **PASS** | slept 120ms |  |
| 257 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_257_tap_text.txt, shots/257_tap_text_FAIL.png |
| 258 | sleep | **PASS** | slept 400ms |  |
| 259 | swipe | **PASS** | swipe |  |
| 260 | sleep | **PASS** | slept 1200ms |  |
| 261 | swipe | **PASS** | swipe |  |
| 262 | sleep | **PASS** | slept 1200ms |  |
| 263 | tap_xy | **PASS** | tap (360,567) |  |
| 264 | sleep | **PASS** | slept 120ms |  |
| 265 | tap_xy | **PASS** | tap (360,597) |  |
| 266 | sleep | **PASS** | slept 120ms |  |
| 267 | tap_xy | **PASS** | tap (360,627) |  |
| 268 | sleep | **PASS** | slept 120ms |  |
| 269 | tap_xy | **PASS** | tap (360,567) |  |
| 270 | sleep | **PASS** | slept 120ms |  |
| 271 | tap_xy | **PASS** | tap (360,597) |  |
| 272 | sleep | **PASS** | slept 120ms |  |
| 273 | tap_xy | **PASS** | tap (360,627) |  |
| 274 | sleep | **PASS** | slept 120ms |  |
| 275 | tap_xy | **PASS** | tap (360,567) |  |
| 276 | sleep | **PASS** | slept 120ms |  |
| 277 | tap_xy | **PASS** | tap (360,597) |  |
| 278 | sleep | **PASS** | slept 120ms |  |
| 279 | tap_xy | **PASS** | tap (360,627) |  |
| 280 | sleep | **PASS** | slept 120ms |  |
| 281 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_281_tap_text.txt, shots/281_tap_text_FAIL.png |
| 282 | sleep | **PASS** | slept 400ms |  |
| 283 | swipe | **PASS** | swipe |  |
| 284 | sleep | **PASS** | slept 1200ms |  |
| 285 | swipe | **PASS** | swipe |  |
| 286 | sleep | **PASS** | slept 1200ms |  |
| 287 | tap_xy | **PASS** | tap (360,469) |  |
| 288 | sleep | **PASS** | slept 120ms |  |
| 289 | tap_xy | **PASS** | tap (360,499) |  |
| 290 | sleep | **PASS** | slept 120ms |  |
| 291 | tap_xy | **PASS** | tap (360,529) |  |
| 292 | sleep | **PASS** | slept 120ms |  |
| 293 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_293_tap_text.txt, shots/293_tap_text_FAIL.png |
| 294 | sleep | **PASS** | slept 400ms |  |
| 295 | swipe | **PASS** | swipe |  |
| 296 | sleep | **PASS** | slept 1200ms |  |
| 297 | swipe | **PASS** | swipe |  |
| 298 | sleep | **PASS** | slept 1200ms |  |
| 299 | tap_xy | **PASS** | tap (360,587) |  |
| 300 | sleep | **PASS** | slept 120ms |  |
| 301 | tap_xy | **PASS** | tap (360,617) |  |
| 302 | sleep | **PASS** | slept 120ms |  |
| 303 | tap_xy | **PASS** | tap (360,647) |  |
| 304 | sleep | **PASS** | slept 120ms |  |
| 305 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_305_tap_text.txt, shots/305_tap_text_FAIL.png |
| 306 | sleep | **PASS** | slept 400ms |  |
| 307 | swipe | **PASS** | swipe |  |
| 308 | sleep | **PASS** | slept 1200ms |  |
| 309 | swipe | **PASS** | swipe |  |
| 310 | sleep | **PASS** | slept 1200ms |  |
| 311 | tap_xy | **PASS** | tap (360,489) |  |
| 312 | sleep | **PASS** | slept 120ms |  |
| 313 | tap_xy | **PASS** | tap (360,519) |  |
| 314 | sleep | **PASS** | slept 120ms |  |
| 315 | tap_xy | **PASS** | tap (360,549) |  |
| 316 | sleep | **PASS** | slept 120ms |  |
| 317 | tap_xy | **PASS** | tap (360,489) |  |
| 318 | sleep | **PASS** | slept 120ms |  |
| 319 | tap_xy | **PASS** | tap (360,519) |  |
| 320 | sleep | **PASS** | slept 120ms |  |
| 321 | tap_xy | **PASS** | tap (360,549) |  |
| 322 | sleep | **PASS** | slept 120ms |  |
| 323 | tap_xy | **PASS** | tap (360,489) |  |
| 324 | sleep | **PASS** | slept 120ms |  |
| 325 | tap_xy | **PASS** | tap (360,519) |  |
| 326 | sleep | **PASS** | slept 120ms |  |
| 327 | tap_xy | **PASS** | tap (360,549) |  |
| 328 | sleep | **PASS** | slept 120ms |  |
| 329 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_329_tap_text.txt, shots/329_tap_text_FAIL.png |
| 330 | sleep | **PASS** | slept 400ms |  |
| 331 | swipe | **PASS** | swipe |  |
| 332 | sleep | **PASS** | slept 1200ms |  |
| 333 | swipe | **PASS** | swipe |  |
| 334 | sleep | **PASS** | slept 1200ms |  |
| 335 | tap_xy | **PASS** | tap (360,479) |  |
| 336 | sleep | **PASS** | slept 120ms |  |
| 337 | tap_xy | **PASS** | tap (360,509) |  |
| 338 | sleep | **PASS** | slept 120ms |  |
| 339 | tap_xy | **PASS** | tap (360,539) |  |
| 340 | sleep | **PASS** | slept 120ms |  |
| 341 | tap_xy | **PASS** | tap (360,479) |  |
| 342 | sleep | **PASS** | slept 120ms |  |
| 343 | tap_xy | **PASS** | tap (360,509) |  |
| 344 | sleep | **PASS** | slept 120ms |  |
| 345 | tap_xy | **PASS** | tap (360,539) |  |
| 346 | sleep | **PASS** | slept 120ms |  |
| 347 | tap_xy | **PASS** | tap (360,479) |  |
| 348 | sleep | **PASS** | slept 120ms |  |
| 349 | tap_xy | **PASS** | tap (360,509) |  |
| 350 | sleep | **PASS** | slept 120ms |  |
| 351 | tap_xy | **PASS** | tap (360,539) |  |
| 352 | sleep | **PASS** | slept 120ms |  |
| 353 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_353_tap_text.txt, shots/353_tap_text_FAIL.png |
| 354 | sleep | **PASS** | slept 400ms |  |
| 355 | swipe | **PASS** | swipe |  |
| 356 | sleep | **PASS** | slept 1200ms |  |
| 357 | swipe | **PASS** | swipe |  |
| 358 | sleep | **PASS** | slept 1200ms |  |
| 359 | tap_xy | **PASS** | tap (360,453) |  |
| 360 | sleep | **PASS** | slept 120ms |  |
| 361 | tap_xy | **PASS** | tap (360,483) |  |
| 362 | sleep | **PASS** | slept 120ms |  |
| 363 | tap_xy | **PASS** | tap (360,513) |  |
| 364 | sleep | **PASS** | slept 120ms |  |
| 365 | tap_xy | **PASS** | tap (360,453) |  |
| 366 | sleep | **PASS** | slept 120ms |  |
| 367 | tap_xy | **PASS** | tap (360,483) |  |
| 368 | sleep | **PASS** | slept 120ms |  |
| 369 | tap_xy | **PASS** | tap (360,513) |  |
| 370 | sleep | **PASS** | slept 120ms |  |
| 371 | tap_xy | **PASS** | tap (360,453) |  |
| 372 | sleep | **PASS** | slept 120ms |  |
| 373 | tap_xy | **PASS** | tap (360,483) |  |
| 374 | sleep | **PASS** | slept 120ms |  |
| 375 | tap_xy | **PASS** | tap (360,513) |  |
| 376 | sleep | **PASS** | slept 120ms |  |
| 377 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_377_tap_text.txt, shots/377_tap_text_FAIL.png |
| 378 | sleep | **PASS** | slept 400ms |  |
| 379 | swipe | **PASS** | swipe |  |
| 380 | sleep | **PASS** | slept 1200ms |  |
| 381 | swipe | **PASS** | swipe |  |
| 382 | sleep | **PASS** | slept 1200ms |  |
| 383 | swipe | **PASS** | swipe |  |
| 384 | sleep | **PASS** | slept 1200ms |  |
| 385 | tap_xy | **PASS** | tap (360,487) |  |
| 386 | sleep | **PASS** | slept 120ms |  |
| 387 | tap_xy | **PASS** | tap (360,517) |  |
| 388 | sleep | **PASS** | slept 120ms |  |
| 389 | tap_xy | **PASS** | tap (360,547) |  |
| 390 | sleep | **PASS** | slept 120ms |  |
| 391 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_391_tap_text.txt, shots/391_tap_text_FAIL.png |
| 392 | sleep | **PASS** | slept 400ms |  |
| 393 | swipe | **PASS** | swipe |  |
| 394 | sleep | **PASS** | slept 1200ms |  |
| 395 | swipe | **PASS** | swipe |  |
| 396 | sleep | **PASS** | slept 1200ms |  |
| 397 | tap_xy | **PASS** | tap (360,461) |  |
| 398 | sleep | **PASS** | slept 120ms |  |
| 399 | tap_xy | **PASS** | tap (360,491) |  |
| 400 | sleep | **PASS** | slept 120ms |  |
| 401 | tap_xy | **PASS** | tap (360,521) |  |
| 402 | sleep | **PASS** | slept 120ms |  |
| 403 | tap_xy | **PASS** | tap (360,461) |  |
| 404 | sleep | **PASS** | slept 120ms |  |
| 405 | tap_xy | **PASS** | tap (360,491) |  |
| 406 | sleep | **PASS** | slept 120ms |  |
| 407 | tap_xy | **PASS** | tap (360,521) |  |
| 408 | sleep | **PASS** | slept 120ms |  |
| 409 | tap_xy | **PASS** | tap (360,461) |  |
| 410 | sleep | **PASS** | slept 120ms |  |
| 411 | tap_xy | **PASS** | tap (360,491) |  |
| 412 | sleep | **PASS** | slept 120ms |  |
| 413 | tap_xy | **PASS** | tap (360,521) |  |
| 414 | sleep | **PASS** | slept 120ms |  |
| 415 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_415_tap_text.txt, shots/415_tap_text_FAIL.png |
| 416 | sleep | **PASS** | slept 400ms |  |
| 417 | swipe | **PASS** | swipe |  |
| 418 | sleep | **PASS** | slept 1200ms |  |
| 419 | swipe | **PASS** | swipe |  |
| 420 | sleep | **PASS** | slept 1200ms |  |
| 421 | tap_xy | **PASS** | tap (360,579) |  |
| 422 | sleep | **PASS** | slept 120ms |  |
| 423 | tap_xy | **PASS** | tap (360,609) |  |
| 424 | sleep | **PASS** | slept 120ms |  |
| 425 | tap_xy | **PASS** | tap (360,639) |  |
| 426 | sleep | **PASS** | slept 120ms |  |
| 427 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_427_tap_text.txt, shots/427_tap_text_FAIL.png |
| 428 | sleep | **PASS** | slept 400ms |  |
| 429 | swipe | **PASS** | swipe |  |
| 430 | sleep | **PASS** | slept 1200ms |  |
| 431 | swipe | **PASS** | swipe |  |
| 432 | sleep | **PASS** | slept 1200ms |  |
| 433 | swipe | **PASS** | swipe |  |
| 434 | sleep | **PASS** | slept 1200ms |  |
| 435 | tap_xy | **PASS** | tap (360,486) |  |
| 436 | sleep | **PASS** | slept 120ms |  |
| 437 | tap_xy | **PASS** | tap (360,516) |  |
| 438 | sleep | **PASS** | slept 120ms |  |
| 439 | tap_xy | **PASS** | tap (360,546) |  |
| 440 | sleep | **PASS** | slept 120ms |  |
| 441 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_441_tap_text.txt, shots/441_tap_text_FAIL.png |
| 442 | sleep | **PASS** | slept 400ms |  |
| 443 | swipe | **PASS** | swipe |  |
| 444 | sleep | **PASS** | slept 1200ms |  |
| 445 | tap_xy | **PASS** | tap (360,688) |  |
| 446 | sleep | **PASS** | slept 120ms |  |
| 447 | tap_xy | **PASS** | tap (360,718) |  |
| 448 | sleep | **PASS** | slept 120ms |  |
| 449 | tap_xy | **PASS** | tap (360,748) |  |
| 450 | sleep | **PASS** | slept 120ms |  |
| 451 | tap_xy | **PASS** | tap (360,688) |  |
| 452 | sleep | **PASS** | slept 120ms |  |
| 453 | tap_xy | **PASS** | tap (360,718) |  |
| 454 | sleep | **PASS** | slept 120ms |  |
| 455 | tap_xy | **PASS** | tap (360,748) |  |
| 456 | sleep | **PASS** | slept 120ms |  |
| 457 | tap_xy | **PASS** | tap (360,688) |  |
| 458 | sleep | **PASS** | slept 120ms |  |
| 459 | tap_xy | **PASS** | tap (360,718) |  |
| 460 | sleep | **PASS** | slept 120ms |  |
| 461 | tap_xy | **PASS** | tap (360,748) |  |
| 462 | sleep | **PASS** | slept 120ms |  |
| 463 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_463_tap_text.txt, shots/463_tap_text_FAIL.png |
| 464 | sleep | **PASS** | slept 400ms |  |
| 465 | swipe | **PASS** | swipe |  |
| 466 | sleep | **PASS** | slept 1200ms |  |
| 467 | swipe | **PASS** | swipe |  |
| 468 | sleep | **PASS** | slept 1200ms |  |
| 469 | tap_xy | **PASS** | tap (360,590) |  |
| 470 | sleep | **PASS** | slept 120ms |  |
| 471 | tap_xy | **PASS** | tap (360,620) |  |
| 472 | sleep | **PASS** | slept 120ms |  |
| 473 | tap_xy | **PASS** | tap (360,650) |  |
| 474 | sleep | **PASS** | slept 120ms |  |
| 475 | tap_xy | **PASS** | tap (360,590) |  |
| 476 | sleep | **PASS** | slept 120ms |  |
| 477 | tap_xy | **PASS** | tap (360,620) |  |
| 478 | sleep | **PASS** | slept 120ms |  |
| 479 | tap_xy | **PASS** | tap (360,650) |  |
| 480 | sleep | **PASS** | slept 120ms |  |
| 481 | tap_xy | **PASS** | tap (360,590) |  |
| 482 | sleep | **PASS** | slept 120ms |  |
| 483 | tap_xy | **PASS** | tap (360,620) |  |
| 484 | sleep | **PASS** | slept 120ms |  |
| 485 | tap_xy | **PASS** | tap (360,650) |  |
| 486 | sleep | **PASS** | slept 120ms |  |
| 487 | tap_xy | **PASS** | tap (360,590) |  |
| 488 | sleep | **PASS** | slept 120ms |  |
| 489 | tap_xy | **PASS** | tap (360,620) |  |
| 490 | sleep | **PASS** | slept 120ms |  |
| 491 | tap_xy | **PASS** | tap (360,650) |  |
| 492 | sleep | **PASS** | slept 120ms |  |
| 493 | tap_xy | **PASS** | tap (360,590) |  |
| 494 | sleep | **PASS** | slept 120ms |  |
| 495 | tap_xy | **PASS** | tap (360,620) |  |
| 496 | sleep | **PASS** | slept 120ms |  |
| 497 | tap_xy | **PASS** | tap (360,650) |  |
| 498 | sleep | **PASS** | slept 120ms |  |
| 499 | tap_xy | **PASS** | tap (360,590) |  |
| 500 | sleep | **PASS** | slept 120ms |  |
| 501 | tap_xy | **PASS** | tap (360,620) |  |
| 502 | sleep | **PASS** | slept 120ms |  |
| 503 | tap_xy | **PASS** | tap (360,650) |  |
| 504 | sleep | **PASS** | slept 120ms |  |
| 505 | tap_xy | **PASS** | tap (360,590) |  |
| 506 | sleep | **PASS** | slept 120ms |  |
| 507 | tap_xy | **PASS** | tap (360,620) |  |
| 508 | sleep | **PASS** | slept 120ms |  |
| 509 | tap_xy | **PASS** | tap (360,650) |  |
| 510 | sleep | **PASS** | slept 120ms |  |
| 511 | tap_xy | **PASS** | tap (360,590) |  |
| 512 | sleep | **PASS** | slept 120ms |  |
| 513 | tap_xy | **PASS** | tap (360,620) |  |
| 514 | sleep | **PASS** | slept 120ms |  |
| 515 | tap_xy | **PASS** | tap (360,650) |  |
| 516 | sleep | **PASS** | slept 120ms |  |
| 517 | tap_xy | **PASS** | tap (360,590) |  |
| 518 | sleep | **PASS** | slept 120ms |  |
| 519 | tap_xy | **PASS** | tap (360,620) |  |
| 520 | sleep | **PASS** | slept 120ms |  |
| 521 | tap_xy | **PASS** | tap (360,650) |  |
| 522 | sleep | **PASS** | slept 120ms |  |
| 523 | tap_xy | **PASS** | tap (360,590) |  |
| 524 | sleep | **PASS** | slept 120ms |  |
| 525 | tap_xy | **PASS** | tap (360,620) |  |
| 526 | sleep | **PASS** | slept 120ms |  |
| 527 | tap_xy | **PASS** | tap (360,650) |  |
| 528 | sleep | **PASS** | slept 120ms |  |
| 529 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_529_tap_text.txt, shots/529_tap_text_FAIL.png |
| 530 | sleep | **PASS** | slept 400ms |  |
| 531 | swipe | **PASS** | swipe |  |
| 532 | sleep | **PASS** | slept 1200ms |  |
| 533 | swipe | **PASS** | swipe |  |
| 534 | sleep | **PASS** | slept 1200ms |  |
| 535 | tap_xy | **PASS** | tap (360,492) |  |
| 536 | sleep | **PASS** | slept 120ms |  |
| 537 | tap_xy | **PASS** | tap (360,522) |  |
| 538 | sleep | **PASS** | slept 120ms |  |
| 539 | tap_xy | **PASS** | tap (360,552) |  |
| 540 | sleep | **PASS** | slept 120ms |  |
| 541 | tap_xy | **PASS** | tap (360,492) |  |
| 542 | sleep | **PASS** | slept 120ms |  |
| 543 | tap_xy | **PASS** | tap (360,522) |  |
| 544 | sleep | **PASS** | slept 120ms |  |
| 545 | tap_xy | **PASS** | tap (360,552) |  |
| 546 | sleep | **PASS** | slept 120ms |  |
| 547 | tap_xy | **PASS** | tap (360,492) |  |
| 548 | sleep | **PASS** | slept 120ms |  |
| 549 | tap_xy | **PASS** | tap (360,522) |  |
| 550 | sleep | **PASS** | slept 120ms |  |
| 551 | tap_xy | **PASS** | tap (360,552) |  |
| 552 | sleep | **PASS** | slept 120ms |  |
| 553 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_553_tap_text.txt, shots/553_tap_text_FAIL.png |
| 554 | sleep | **PASS** | slept 400ms |  |
| 555 | swipe | **PASS** | swipe |  |
| 556 | sleep | **PASS** | slept 1200ms |  |
| 557 | swipe | **PASS** | swipe |  |
| 558 | sleep | **PASS** | slept 1200ms |  |
| 559 | tap_xy | **PASS** | tap (360,554) |  |
| 560 | sleep | **PASS** | slept 120ms |  |
| 561 | tap_xy | **PASS** | tap (360,584) |  |
| 562 | sleep | **PASS** | slept 120ms |  |
| 563 | tap_xy | **PASS** | tap (360,614) |  |
| 564 | sleep | **PASS** | slept 120ms |  |
| 565 | tap_xy | **PASS** | tap (360,554) |  |
| 566 | sleep | **PASS** | slept 120ms |  |
| 567 | tap_xy | **PASS** | tap (360,584) |  |
| 568 | sleep | **PASS** | slept 120ms |  |
| 569 | tap_xy | **PASS** | tap (360,614) |  |
| 570 | sleep | **PASS** | slept 120ms |  |
| 571 | tap_xy | **PASS** | tap (360,554) |  |
| 572 | sleep | **PASS** | slept 120ms |  |
| 573 | tap_xy | **PASS** | tap (360,584) |  |
| 574 | sleep | **PASS** | slept 120ms |  |
| 575 | tap_xy | **PASS** | tap (360,614) |  |
| 576 | sleep | **PASS** | slept 120ms |  |
| 577 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_577_tap_text.txt, shots/577_tap_text_FAIL.png |
| 578 | sleep | **PASS** | slept 400ms |  |
| 579 | swipe | **PASS** | swipe |  |
| 580 | sleep | **PASS** | slept 1200ms |  |
| 581 | swipe | **PASS** | swipe |  |
| 582 | sleep | **PASS** | slept 1200ms |  |
| 583 | tap_xy | **PASS** | tap (360,472) |  |
| 584 | sleep | **PASS** | slept 120ms |  |
| 585 | tap_xy | **PASS** | tap (360,502) |  |
| 586 | sleep | **PASS** | slept 120ms |  |
| 587 | tap_xy | **PASS** | tap (360,532) |  |
| 588 | sleep | **PASS** | slept 120ms |  |
| 589 | tap_xy | **PASS** | tap (360,472) |  |
| 590 | sleep | **PASS** | slept 120ms |  |
| 591 | tap_xy | **PASS** | tap (360,502) |  |
| 592 | sleep | **PASS** | slept 120ms |  |
| 593 | tap_xy | **PASS** | tap (360,532) |  |
| 594 | sleep | **PASS** | slept 120ms |  |
| 595 | tap_xy | **PASS** | tap (360,472) |  |
| 596 | sleep | **PASS** | slept 120ms |  |
| 597 | tap_xy | **PASS** | tap (360,502) |  |
| 598 | sleep | **PASS** | slept 120ms |  |
| 599 | tap_xy | **PASS** | tap (360,532) |  |
| 600 | sleep | **PASS** | slept 120ms |  |
| 601 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_601_tap_text.txt, shots/601_tap_text_FAIL.png |
| 602 | sleep | **PASS** | slept 400ms |  |
| 603 | swipe | **PASS** | swipe |  |
| 604 | sleep | **PASS** | slept 1200ms |  |
| 605 | tap_xy | **PASS** | tap (360,674) |  |
| 606 | sleep | **PASS** | slept 120ms |  |
| 607 | tap_xy | **PASS** | tap (360,704) |  |
| 608 | sleep | **PASS** | slept 120ms |  |
| 609 | tap_xy | **PASS** | tap (360,734) |  |
| 610 | sleep | **PASS** | slept 120ms |  |
| 611 | tap_xy | **PASS** | tap (360,674) |  |
| 612 | sleep | **PASS** | slept 120ms |  |
| 613 | tap_xy | **PASS** | tap (360,704) |  |
| 614 | sleep | **PASS** | slept 120ms |  |
| 615 | tap_xy | **PASS** | tap (360,734) |  |
| 616 | sleep | **PASS** | slept 120ms |  |
| 617 | tap_xy | **PASS** | tap (360,674) |  |
| 618 | sleep | **PASS** | slept 120ms |  |
| 619 | tap_xy | **PASS** | tap (360,704) |  |
| 620 | sleep | **PASS** | slept 120ms |  |
| 621 | tap_xy | **PASS** | tap (360,734) |  |
| 622 | sleep | **PASS** | slept 120ms |  |
| 623 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_623_tap_text.txt, shots/623_tap_text_FAIL.png |
| 624 | sleep | **PASS** | slept 400ms |  |
| 625 | swipe | **PASS** | swipe |  |
| 626 | sleep | **PASS** | slept 1200ms |  |
| 627 | swipe | **PASS** | swipe |  |
| 628 | sleep | **PASS** | slept 1200ms |  |
| 629 | tap_xy | **PASS** | tap (360,664) |  |
| 630 | sleep | **PASS** | slept 120ms |  |
| 631 | tap_xy | **PASS** | tap (360,694) |  |
| 632 | sleep | **PASS** | slept 120ms |  |
| 633 | tap_xy | **PASS** | tap (360,724) |  |
| 634 | sleep | **PASS** | slept 120ms |  |
| 635 | tap_xy | **PASS** | tap (360,664) |  |
| 636 | sleep | **PASS** | slept 120ms |  |
| 637 | tap_xy | **PASS** | tap (360,694) |  |
| 638 | sleep | **PASS** | slept 120ms |  |
| 639 | tap_xy | **PASS** | tap (360,724) |  |
| 640 | sleep | **PASS** | slept 120ms |  |
| 641 | tap_xy | **PASS** | tap (360,664) |  |
| 642 | sleep | **PASS** | slept 120ms |  |
| 643 | tap_xy | **PASS** | tap (360,694) |  |
| 644 | sleep | **PASS** | slept 120ms |  |
| 645 | tap_xy | **PASS** | tap (360,724) |  |
| 646 | sleep | **PASS** | slept 120ms |  |
| 647 | tap_xy | **PASS** | tap (360,664) |  |
| 648 | sleep | **PASS** | slept 120ms |  |
| 649 | tap_xy | **PASS** | tap (360,694) |  |
| 650 | sleep | **PASS** | slept 120ms |  |
| 651 | tap_xy | **PASS** | tap (360,724) |  |
| 652 | sleep | **PASS** | slept 120ms |  |
| 653 | tap_xy | **PASS** | tap (360,664) |  |
| 654 | sleep | **PASS** | slept 120ms |  |
| 655 | tap_xy | **PASS** | tap (360,694) |  |
| 656 | sleep | **PASS** | slept 120ms |  |
| 657 | tap_xy | **PASS** | tap (360,724) |  |
| 658 | sleep | **PASS** | slept 120ms |  |
| 659 | tap_xy | **PASS** | tap (360,664) |  |
| 660 | sleep | **PASS** | slept 120ms |  |
| 661 | tap_xy | **PASS** | tap (360,694) |  |
| 662 | sleep | **PASS** | slept 120ms |  |
| 663 | tap_xy | **PASS** | tap (360,724) |  |
| 664 | sleep | **PASS** | slept 120ms |  |
| 665 | tap_xy | **PASS** | tap (360,664) |  |
| 666 | sleep | **PASS** | slept 120ms |  |
| 667 | tap_xy | **PASS** | tap (360,694) |  |
| 668 | sleep | **PASS** | slept 120ms |  |
| 669 | tap_xy | **PASS** | tap (360,724) |  |
| 670 | sleep | **PASS** | slept 120ms |  |
| 671 | tap_xy | **PASS** | tap (360,664) |  |
| 672 | sleep | **PASS** | slept 120ms |  |
| 673 | tap_xy | **PASS** | tap (360,694) |  |
| 674 | sleep | **PASS** | slept 120ms |  |
| 675 | tap_xy | **PASS** | tap (360,724) |  |
| 676 | sleep | **PASS** | slept 120ms |  |
| 677 | tap_xy | **PASS** | tap (360,664) |  |
| 678 | sleep | **PASS** | slept 120ms |  |
| 679 | tap_xy | **PASS** | tap (360,694) |  |
| 680 | sleep | **PASS** | slept 120ms |  |
| 681 | tap_xy | **PASS** | tap (360,724) |  |
| 682 | sleep | **PASS** | slept 120ms |  |
| 683 | tap_xy | **PASS** | tap (360,664) |  |
| 684 | sleep | **PASS** | slept 120ms |  |
| 685 | tap_xy | **PASS** | tap (360,694) |  |
| 686 | sleep | **PASS** | slept 120ms |  |
| 687 | tap_xy | **PASS** | tap (360,724) |  |
| 688 | sleep | **PASS** | slept 120ms |  |
| 689 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_689_tap_text.txt, shots/689_tap_text_FAIL.png |
| 690 | sleep | **PASS** | slept 400ms |  |
| 691 | swipe | **PASS** | swipe |  |
| 692 | sleep | **PASS** | slept 1200ms |  |
| 693 | swipe | **PASS** | swipe |  |
| 694 | sleep | **PASS** | slept 1200ms |  |
| 695 | swipe | **PASS** | swipe |  |
| 696 | sleep | **PASS** | slept 1200ms |  |
| 697 | swipe | **PASS** | swipe |  |
| 698 | sleep | **PASS** | slept 1200ms |  |
| 699 | swipe | **PASS** | swipe |  |
| 700 | sleep | **PASS** | slept 1200ms |  |
| 701 | swipe | **PASS** | swipe |  |
| 702 | sleep | **PASS** | slept 1200ms |  |
| 703 | swipe | **PASS** | swipe |  |
| 704 | sleep | **PASS** | slept 1200ms |  |
| 705 | swipe | **PASS** | swipe |  |
| 706 | sleep | **PASS** | slept 1200ms |  |
| 707 | swipe | **PASS** | swipe |  |
| 708 | sleep | **PASS** | slept 1200ms |  |
| 709 | swipe | **PASS** | swipe |  |
| 710 | sleep | **PASS** | slept 1200ms |  |
| 711 | swipe | **PASS** | swipe |  |
| 712 | sleep | **PASS** | slept 1200ms |  |
| 713 | swipe | **PASS** | swipe |  |
| 714 | sleep | **PASS** | slept 1200ms |  |
| 715 | tap_xy | **PASS** | tap (360,688) |  |
| 716 | sleep | **PASS** | slept 120ms |  |
| 717 | tap_xy | **PASS** | tap (360,718) |  |
| 718 | sleep | **PASS** | slept 120ms |  |
| 719 | tap_xy | **PASS** | tap (360,748) |  |
| 720 | sleep | **PASS** | slept 120ms |  |
| 721 | tap_xy | **PASS** | tap (360,1118) |  |
| 722 | sleep | **PASS** | slept 120ms |  |
| 723 | tap_xy | **PASS** | tap (360,1148) |  |
| 724 | sleep | **PASS** | slept 120ms |  |
| 725 | tap_xy | **PASS** | tap (360,1178) |  |
| 726 | sleep | **PASS** | slept 120ms |  |
| 727 | tap_xy | **PASS** | tap (360,1118) |  |
| 728 | sleep | **PASS** | slept 120ms |  |
| 729 | tap_xy | **PASS** | tap (360,1148) |  |
| 730 | sleep | **PASS** | slept 120ms |  |
| 731 | tap_xy | **PASS** | tap (360,1178) |  |
| 732 | sleep | **PASS** | slept 120ms |  |
| 733 | tap_xy | **PASS** | tap (360,1118) |  |
| 734 | sleep | **PASS** | slept 120ms |  |
| 735 | tap_xy | **PASS** | tap (360,1148) |  |
| 736 | sleep | **PASS** | slept 120ms |  |
| 737 | tap_xy | **PASS** | tap (360,1178) |  |
| 738 | sleep | **PASS** | slept 120ms |  |
| 739 | tap_xy | **PASS** | tap (360,1118) |  |
| 740 | sleep | **PASS** | slept 120ms |  |
| 741 | tap_xy | **PASS** | tap (360,1148) |  |
| 742 | sleep | **PASS** | slept 120ms |  |
| 743 | tap_xy | **PASS** | tap (360,1178) |  |
| 744 | sleep | **PASS** | slept 120ms |  |
| 745 | tap_xy | **PASS** | tap (360,1118) |  |
| 746 | sleep | **PASS** | slept 120ms |  |
| 747 | tap_xy | **PASS** | tap (360,1148) |  |
| 748 | sleep | **PASS** | slept 120ms |  |
| 749 | tap_xy | **PASS** | tap (360,1178) |  |
| 750 | sleep | **PASS** | slept 120ms |  |
| 751 | tap_xy | **PASS** | tap (360,1118) |  |
| 752 | sleep | **PASS** | slept 120ms |  |
| 753 | tap_xy | **PASS** | tap (360,1148) |  |
| 754 | sleep | **PASS** | slept 120ms |  |
| 755 | tap_xy | **PASS** | tap (360,1178) |  |
| 756 | sleep | **PASS** | slept 120ms |  |
| 757 | tap_xy | **PASS** | tap (360,1118) |  |
| 758 | sleep | **PASS** | slept 120ms |  |
| 759 | tap_xy | **PASS** | tap (360,1148) |  |
| 760 | sleep | **PASS** | slept 120ms |  |
| 761 | tap_xy | **PASS** | tap (360,1178) |  |
| 762 | sleep | **PASS** | slept 120ms |  |
| 763 | tap_xy | **PASS** | tap (360,1118) |  |
| 764 | sleep | **PASS** | slept 120ms |  |
| 765 | tap_xy | **PASS** | tap (360,1148) |  |
| 766 | sleep | **PASS** | slept 120ms |  |
| 767 | tap_xy | **PASS** | tap (360,1178) |  |
| 768 | sleep | **PASS** | slept 120ms |  |
| 769 | tap_xy | **PASS** | tap (360,1118) |  |
| 770 | sleep | **PASS** | slept 120ms |  |
| 771 | tap_xy | **PASS** | tap (360,1148) |  |
| 772 | sleep | **PASS** | slept 120ms |  |
| 773 | tap_xy | **PASS** | tap (360,1178) |  |
| 774 | sleep | **PASS** | slept 120ms |  |
| 775 | tap_xy | **PASS** | tap (360,1118) |  |
| 776 | sleep | **PASS** | slept 120ms |  |
| 777 | tap_xy | **PASS** | tap (360,1148) |  |
| 778 | sleep | **PASS** | slept 120ms |  |
| 779 | tap_xy | **PASS** | tap (360,1178) |  |
| 780 | sleep | **PASS** | slept 120ms |  |
| 781 | tap_xy | **PASS** | tap (360,1118) |  |
| 782 | sleep | **PASS** | slept 120ms |  |
| 783 | tap_xy | **PASS** | tap (360,1148) |  |
| 784 | sleep | **PASS** | slept 120ms |  |
| 785 | tap_xy | **PASS** | tap (360,1178) |  |
| 786 | sleep | **PASS** | slept 120ms |  |
| 787 | tap_xy | **PASS** | tap (360,1118) |  |
| 788 | sleep | **PASS** | slept 120ms |  |
| 789 | tap_xy | **PASS** | tap (360,1148) |  |
| 790 | sleep | **PASS** | slept 120ms |  |
| 791 | tap_xy | **PASS** | tap (360,1178) |  |
| 792 | sleep | **PASS** | slept 120ms |  |
| 793 | tap_xy | **PASS** | tap (360,1118) |  |
| 794 | sleep | **PASS** | slept 120ms |  |
| 795 | tap_xy | **PASS** | tap (360,1148) |  |
| 796 | sleep | **PASS** | slept 120ms |  |
| 797 | tap_xy | **PASS** | tap (360,1178) |  |
| 798 | sleep | **PASS** | slept 120ms |  |
| 799 | tap_xy | **PASS** | tap (360,1118) |  |
| 800 | sleep | **PASS** | slept 120ms |  |
| 801 | tap_xy | **PASS** | tap (360,1148) |  |
| 802 | sleep | **PASS** | slept 120ms |  |
| 803 | tap_xy | **PASS** | tap (360,1178) |  |
| 804 | sleep | **PASS** | slept 120ms |  |
| 805 | tap_xy | **PASS** | tap (360,1118) |  |
| 806 | sleep | **PASS** | slept 120ms |  |
| 807 | tap_xy | **PASS** | tap (360,1148) |  |
| 808 | sleep | **PASS** | slept 120ms |  |
| 809 | tap_xy | **PASS** | tap (360,1178) |  |
| 810 | sleep | **PASS** | slept 120ms |  |
| 811 | tap_xy | **PASS** | tap (360,1118) |  |
| 812 | sleep | **PASS** | slept 120ms |  |
| 813 | tap_xy | **PASS** | tap (360,1148) |  |
| 814 | sleep | **PASS** | slept 120ms |  |
| 815 | tap_xy | **PASS** | tap (360,1178) |  |
| 816 | sleep | **PASS** | slept 120ms |  |
| 817 | tap_xy | **PASS** | tap (360,1118) |  |
| 818 | sleep | **PASS** | slept 120ms |  |
| 819 | tap_xy | **PASS** | tap (360,1148) |  |
| 820 | sleep | **PASS** | slept 120ms |  |
| 821 | tap_xy | **PASS** | tap (360,1178) |  |
| 822 | sleep | **PASS** | slept 120ms |  |
| 823 | tap_xy | **PASS** | tap (360,1118) |  |
| 824 | sleep | **PASS** | slept 120ms |  |
| 825 | tap_xy | **PASS** | tap (360,1148) |  |
| 826 | sleep | **PASS** | slept 120ms |  |
| 827 | tap_xy | **PASS** | tap (360,1178) |  |
| 828 | sleep | **PASS** | slept 120ms |  |
| 829 | tap_xy | **PASS** | tap (360,1118) |  |
| 830 | sleep | **PASS** | slept 120ms |  |
| 831 | tap_xy | **PASS** | tap (360,1148) |  |
| 832 | sleep | **PASS** | slept 120ms |  |
| 833 | tap_xy | **PASS** | tap (360,1178) |  |
| 834 | sleep | **PASS** | slept 120ms |  |
| 835 | tap_xy | **PASS** | tap (360,1118) |  |
| 836 | sleep | **PASS** | slept 120ms |  |
| 837 | tap_xy | **PASS** | tap (360,1148) |  |
| 838 | sleep | **PASS** | slept 120ms |  |
| 839 | tap_xy | **PASS** | tap (360,1178) |  |
| 840 | sleep | **PASS** | slept 120ms |  |
| 841 | tap_xy | **PASS** | tap (360,1118) |  |
| 842 | sleep | **PASS** | slept 120ms |  |
| 843 | tap_xy | **PASS** | tap (360,1148) |  |
| 844 | sleep | **PASS** | slept 120ms |  |
| 845 | tap_xy | **PASS** | tap (360,1178) |  |
| 846 | sleep | **PASS** | slept 120ms |  |
| 847 | tap_xy | **PASS** | tap (360,1118) |  |
| 848 | sleep | **PASS** | slept 120ms |  |
| 849 | tap_xy | **PASS** | tap (360,1148) |  |
| 850 | sleep | **PASS** | slept 120ms |  |
| 851 | tap_xy | **PASS** | tap (360,1178) |  |
| 852 | sleep | **PASS** | slept 120ms |  |
| 853 | tap_xy | **PASS** | tap (360,1118) |  |
| 854 | sleep | **PASS** | slept 120ms |  |
| 855 | tap_xy | **PASS** | tap (360,1148) |  |
| 856 | sleep | **PASS** | slept 120ms |  |
| 857 | tap_xy | **PASS** | tap (360,1178) |  |
| 858 | sleep | **PASS** | slept 120ms |  |
| 859 | tap_xy | **PASS** | tap (360,1118) |  |
| 860 | sleep | **PASS** | slept 120ms |  |
| 861 | tap_xy | **PASS** | tap (360,1148) |  |
| 862 | sleep | **PASS** | slept 120ms |  |
| 863 | tap_xy | **PASS** | tap (360,1178) |  |
| 864 | sleep | **PASS** | slept 120ms |  |
| 865 | tap_xy | **PASS** | tap (360,1118) |  |
| 866 | sleep | **PASS** | slept 120ms |  |
| 867 | tap_xy | **PASS** | tap (360,1148) |  |
| 868 | sleep | **PASS** | slept 120ms |  |
| 869 | tap_xy | **PASS** | tap (360,1178) |  |
| 870 | sleep | **PASS** | slept 120ms |  |
| 871 | tap_xy | **PASS** | tap (360,1118) |  |
| 872 | sleep | **PASS** | slept 120ms |  |
| 873 | tap_xy | **PASS** | tap (360,1148) |  |
| 874 | sleep | **PASS** | slept 120ms |  |
| 875 | tap_xy | **PASS** | tap (360,1178) |  |
| 876 | sleep | **PASS** | slept 120ms |  |
| 877 | tap_xy | **PASS** | tap (360,1118) |  |
| 878 | sleep | **PASS** | slept 120ms |  |
| 879 | tap_xy | **PASS** | tap (360,1148) |  |
| 880 | sleep | **PASS** | slept 120ms |  |
| 881 | tap_xy | **PASS** | tap (360,1178) |  |
| 882 | sleep | **PASS** | slept 120ms |  |
| 883 | tap_xy | **PASS** | tap (360,1118) |  |
| 884 | sleep | **PASS** | slept 120ms |  |
| 885 | tap_xy | **PASS** | tap (360,1148) |  |
| 886 | sleep | **PASS** | slept 120ms |  |
| 887 | tap_xy | **PASS** | tap (360,1178) |  |
| 888 | sleep | **PASS** | slept 120ms |  |
| 889 | tap_xy | **PASS** | tap (360,1118) |  |
| 890 | sleep | **PASS** | slept 120ms |  |
| 891 | tap_xy | **PASS** | tap (360,1148) |  |
| 892 | sleep | **PASS** | slept 120ms |  |
| 893 | tap_xy | **PASS** | tap (360,1178) |  |
| 894 | sleep | **PASS** | slept 120ms |  |
| 895 | tap_xy | **PASS** | tap (360,1118) |  |
| 896 | sleep | **PASS** | slept 120ms |  |
| 897 | tap_xy | **PASS** | tap (360,1148) |  |
| 898 | sleep | **PASS** | slept 120ms |  |
| 899 | tap_xy | **PASS** | tap (360,1178) |  |
| 900 | sleep | **PASS** | slept 120ms |  |
| 901 | tap_xy | **PASS** | tap (360,1118) |  |
| 902 | sleep | **PASS** | slept 120ms |  |
| 903 | tap_xy | **PASS** | tap (360,1148) |  |
| 904 | sleep | **PASS** | slept 120ms |  |
| 905 | tap_xy | **PASS** | tap (360,1178) |  |
| 906 | sleep | **PASS** | slept 120ms |  |
| 907 | tap_xy | **PASS** | tap (360,1118) |  |
| 908 | sleep | **PASS** | slept 120ms |  |
| 909 | tap_xy | **PASS** | tap (360,1148) |  |
| 910 | sleep | **PASS** | slept 120ms |  |
| 911 | tap_xy | **PASS** | tap (360,1178) |  |
| 912 | sleep | **PASS** | slept 120ms |  |
| 913 | tap_xy | **PASS** | tap (360,1118) |  |
| 914 | sleep | **PASS** | slept 120ms |  |
| 915 | tap_xy | **PASS** | tap (360,1148) |  |
| 916 | sleep | **PASS** | slept 120ms |  |
| 917 | tap_xy | **PASS** | tap (360,1178) |  |
| 918 | sleep | **PASS** | slept 120ms |  |
| 919 | tap_xy | **PASS** | tap (360,1118) |  |
| 920 | sleep | **PASS** | slept 120ms |  |
| 921 | tap_xy | **PASS** | tap (360,1148) |  |
| 922 | sleep | **PASS** | slept 120ms |  |
| 923 | tap_xy | **PASS** | tap (360,1178) |  |
| 924 | sleep | **PASS** | slept 120ms |  |
| 925 | tap_xy | **PASS** | tap (360,1118) |  |
| 926 | sleep | **PASS** | slept 120ms |  |
| 927 | tap_xy | **PASS** | tap (360,1148) |  |
| 928 | sleep | **PASS** | slept 120ms |  |
| 929 | tap_xy | **PASS** | tap (360,1178) |  |
| 930 | sleep | **PASS** | slept 120ms |  |
| 931 | tap_xy | **PASS** | tap (360,1118) |  |
| 932 | sleep | **PASS** | slept 120ms |  |
| 933 | tap_xy | **PASS** | tap (360,1148) |  |
| 934 | sleep | **PASS** | slept 120ms |  |
| 935 | tap_xy | **PASS** | tap (360,1178) |  |
| 936 | sleep | **PASS** | slept 120ms |  |
| 937 | tap_xy | **PASS** | tap (360,1118) |  |
| 938 | sleep | **PASS** | slept 120ms |  |
| 939 | tap_xy | **PASS** | tap (360,1148) |  |
| 940 | sleep | **PASS** | slept 120ms |  |
| 941 | tap_xy | **PASS** | tap (360,1178) |  |
| 942 | sleep | **PASS** | slept 120ms |  |
| 943 | tap_xy | **PASS** | tap (360,1118) |  |
| 944 | sleep | **PASS** | slept 120ms |  |
| 945 | tap_xy | **PASS** | tap (360,1148) |  |
| 946 | sleep | **PASS** | slept 120ms |  |
| 947 | tap_xy | **PASS** | tap (360,1178) |  |
| 948 | sleep | **PASS** | slept 120ms |  |
| 949 | tap_xy | **PASS** | tap (360,1118) |  |
| 950 | sleep | **PASS** | slept 120ms |  |
| 951 | tap_xy | **PASS** | tap (360,1148) |  |
| 952 | sleep | **PASS** | slept 120ms |  |
| 953 | tap_xy | **PASS** | tap (360,1178) |  |
| 954 | sleep | **PASS** | slept 120ms |  |
| 955 | tap_xy | **PASS** | tap (360,1118) |  |
| 956 | sleep | **PASS** | slept 120ms |  |
| 957 | tap_xy | **PASS** | tap (360,1148) |  |
| 958 | sleep | **PASS** | slept 120ms |  |
| 959 | tap_xy | **PASS** | tap (360,1178) |  |
| 960 | sleep | **PASS** | slept 120ms |  |
| 961 | tap_xy | **PASS** | tap (360,1118) |  |
| 962 | sleep | **PASS** | slept 120ms |  |
| 963 | tap_xy | **PASS** | tap (360,1148) |  |
| 964 | sleep | **PASS** | slept 120ms |  |
| 965 | tap_xy | **PASS** | tap (360,1178) |  |
| 966 | sleep | **PASS** | slept 120ms |  |
| 967 | tap_xy | **PASS** | tap (360,1118) |  |
| 968 | sleep | **PASS** | slept 120ms |  |
| 969 | tap_xy | **PASS** | tap (360,1148) |  |
| 970 | sleep | **PASS** | slept 120ms |  |
| 971 | tap_xy | **PASS** | tap (360,1178) |  |
| 972 | sleep | **PASS** | slept 120ms |  |
| 973 | tap_xy | **PASS** | tap (360,1118) |  |
| 974 | sleep | **PASS** | slept 120ms |  |
| 975 | tap_xy | **PASS** | tap (360,1148) |  |
| 976 | sleep | **PASS** | slept 120ms |  |
| 977 | tap_xy | **PASS** | tap (360,1178) |  |
| 978 | sleep | **PASS** | slept 120ms |  |
| 979 | tap_xy | **PASS** | tap (360,1118) |  |
| 980 | sleep | **PASS** | slept 120ms |  |
| 981 | tap_xy | **PASS** | tap (360,1148) |  |
| 982 | sleep | **PASS** | slept 120ms |  |
| 983 | tap_xy | **PASS** | tap (360,1178) |  |
| 984 | sleep | **PASS** | slept 120ms |  |
| 985 | tap_xy | **PASS** | tap (360,1118) |  |
| 986 | sleep | **PASS** | slept 120ms |  |
| 987 | tap_xy | **PASS** | tap (360,1148) |  |
| 988 | sleep | **PASS** | slept 120ms |  |
| 989 | tap_xy | **PASS** | tap (360,1178) |  |
| 990 | sleep | **PASS** | slept 120ms |  |
| 991 | tap_xy | **PASS** | tap (360,1118) |  |
| 992 | sleep | **PASS** | slept 120ms |  |
| 993 | tap_xy | **PASS** | tap (360,1148) |  |
| 994 | sleep | **PASS** | slept 120ms |  |
| 995 | tap_xy | **PASS** | tap (360,1178) |  |
| 996 | sleep | **PASS** | slept 120ms |  |
| 997 | tap_xy | **PASS** | tap (360,1118) |  |
| 998 | sleep | **PASS** | slept 120ms |  |
| 999 | tap_xy | **PASS** | tap (360,1148) |  |
| 1000 | sleep | **PASS** | slept 120ms |  |
| 1001 | tap_xy | **PASS** | tap (360,1178) |  |
| 1002 | sleep | **PASS** | slept 120ms |  |
| 1003 | tap_xy | **PASS** | tap (360,1118) |  |
| 1004 | sleep | **PASS** | slept 120ms |  |
| 1005 | tap_xy | **PASS** | tap (360,1148) |  |
| 1006 | sleep | **PASS** | slept 120ms |  |
| 1007 | tap_xy | **PASS** | tap (360,1178) |  |
| 1008 | sleep | **PASS** | slept 120ms |  |
| 1009 | tap_xy | **PASS** | tap (360,1118) |  |
| 1010 | sleep | **PASS** | slept 120ms |  |
| 1011 | tap_xy | **PASS** | tap (360,1148) |  |
| 1012 | sleep | **PASS** | slept 120ms |  |
| 1013 | tap_xy | **PASS** | tap (360,1178) |  |
| 1014 | sleep | **PASS** | slept 120ms |  |
| 1015 | tap_xy | **PASS** | tap (360,1118) |  |
| 1016 | sleep | **PASS** | slept 120ms |  |
| 1017 | tap_xy | **PASS** | tap (360,1148) |  |
| 1018 | sleep | **PASS** | slept 120ms |  |
| 1019 | tap_xy | **PASS** | tap (360,1178) |  |
| 1020 | sleep | **PASS** | slept 120ms |  |
| 1021 | tap_xy | **PASS** | tap (360,1118) |  |
| 1022 | sleep | **PASS** | slept 120ms |  |
| 1023 | tap_xy | **PASS** | tap (360,1148) |  |
| 1024 | sleep | **PASS** | slept 120ms |  |
| 1025 | tap_xy | **PASS** | tap (360,1178) |  |
| 1026 | sleep | **PASS** | slept 120ms |  |
| 1027 | tap_xy | **PASS** | tap (360,1118) |  |
| 1028 | sleep | **PASS** | slept 120ms |  |
| 1029 | tap_xy | **PASS** | tap (360,1148) |  |
| 1030 | sleep | **PASS** | slept 120ms |  |
| 1031 | tap_xy | **PASS** | tap (360,1178) |  |
| 1032 | sleep | **PASS** | slept 120ms |  |
| 1033 | tap_xy | **PASS** | tap (360,1118) |  |
| 1034 | sleep | **PASS** | slept 120ms |  |
| 1035 | tap_xy | **PASS** | tap (360,1148) |  |
| 1036 | sleep | **PASS** | slept 120ms |  |
| 1037 | tap_xy | **PASS** | tap (360,1178) |  |
| 1038 | sleep | **PASS** | slept 120ms |  |
| 1039 | tap_xy | **PASS** | tap (360,1118) |  |
| 1040 | sleep | **PASS** | slept 120ms |  |
| 1041 | tap_xy | **PASS** | tap (360,1148) |  |
| 1042 | sleep | **PASS** | slept 120ms |  |
| 1043 | tap_xy | **PASS** | tap (360,1178) |  |
| 1044 | sleep | **PASS** | slept 120ms |  |
| 1045 | tap_xy | **PASS** | tap (360,1118) |  |
| 1046 | sleep | **PASS** | slept 120ms |  |
| 1047 | tap_xy | **PASS** | tap (360,1148) |  |
| 1048 | sleep | **PASS** | slept 120ms |  |
| 1049 | tap_xy | **PASS** | tap (360,1178) |  |
| 1050 | sleep | **PASS** | slept 120ms |  |
| 1051 | tap_xy | **PASS** | tap (360,1118) |  |
| 1052 | sleep | **PASS** | slept 120ms |  |
| 1053 | tap_xy | **PASS** | tap (360,1148) |  |
| 1054 | sleep | **PASS** | slept 120ms |  |
| 1055 | tap_xy | **PASS** | tap (360,1178) |  |
| 1056 | sleep | **PASS** | slept 120ms |  |
| 1057 | tap_xy | **PASS** | tap (360,1118) |  |
| 1058 | sleep | **PASS** | slept 120ms |  |
| 1059 | tap_xy | **PASS** | tap (360,1148) |  |
| 1060 | sleep | **PASS** | slept 120ms |  |
| 1061 | tap_xy | **PASS** | tap (360,1178) |  |
| 1062 | sleep | **PASS** | slept 120ms |  |
| 1063 | tap_xy | **PASS** | tap (360,1118) |  |
| 1064 | sleep | **PASS** | slept 120ms |  |
| 1065 | tap_xy | **PASS** | tap (360,1148) |  |
| 1066 | sleep | **PASS** | slept 120ms |  |
| 1067 | tap_xy | **PASS** | tap (360,1178) |  |
| 1068 | sleep | **PASS** | slept 120ms |  |
| 1069 | tap_xy | **PASS** | tap (360,1118) |  |
| 1070 | sleep | **PASS** | slept 120ms |  |
| 1071 | tap_xy | **PASS** | tap (360,1148) |  |
| 1072 | sleep | **PASS** | slept 120ms |  |
| 1073 | tap_xy | **PASS** | tap (360,1178) |  |
| 1074 | sleep | **PASS** | slept 120ms |  |
| 1075 | tap_xy | **PASS** | tap (360,1118) |  |
| 1076 | sleep | **PASS** | slept 120ms |  |
| 1077 | tap_xy | **PASS** | tap (360,1148) |  |
| 1078 | sleep | **PASS** | slept 120ms |  |
| 1079 | tap_xy | **PASS** | tap (360,1178) |  |
| 1080 | sleep | **PASS** | slept 120ms |  |
| 1081 | tap_xy | **PASS** | tap (360,1118) |  |
| 1082 | sleep | **PASS** | slept 120ms |  |
| 1083 | tap_xy | **PASS** | tap (360,1148) |  |
| 1084 | sleep | **PASS** | slept 120ms |  |
| 1085 | tap_xy | **PASS** | tap (360,1178) |  |
| 1086 | sleep | **PASS** | slept 120ms |  |
| 1087 | tap_xy | **PASS** | tap (360,1118) |  |
| 1088 | sleep | **PASS** | slept 120ms |  |
| 1089 | tap_xy | **PASS** | tap (360,1148) |  |
| 1090 | sleep | **PASS** | slept 120ms |  |
| 1091 | tap_xy | **PASS** | tap (360,1178) |  |
| 1092 | sleep | **PASS** | slept 120ms |  |
| 1093 | tap_xy | **PASS** | tap (360,1118) |  |
| 1094 | sleep | **PASS** | slept 120ms |  |
| 1095 | tap_xy | **PASS** | tap (360,1148) |  |
| 1096 | sleep | **PASS** | slept 120ms |  |
| 1097 | tap_xy | **PASS** | tap (360,1178) |  |
| 1098 | sleep | **PASS** | slept 120ms |  |
| 1099 | tap_xy | **PASS** | tap (360,1118) |  |
| 1100 | sleep | **PASS** | slept 120ms |  |
| 1101 | tap_xy | **PASS** | tap (360,1148) |  |
| 1102 | sleep | **PASS** | slept 120ms |  |
| 1103 | tap_xy | **PASS** | tap (360,1178) |  |
| 1104 | sleep | **PASS** | slept 120ms |  |
| 1105 | tap_xy | **PASS** | tap (360,1118) |  |
| 1106 | sleep | **PASS** | slept 120ms |  |
| 1107 | tap_xy | **PASS** | tap (360,1148) |  |
| 1108 | sleep | **PASS** | slept 120ms |  |
| 1109 | tap_xy | **PASS** | tap (360,1178) |  |
| 1110 | sleep | **PASS** | slept 120ms |  |
| 1111 | tap_xy | **PASS** | tap (360,1118) |  |
| 1112 | sleep | **PASS** | slept 120ms |  |
| 1113 | tap_xy | **PASS** | tap (360,1148) |  |
| 1114 | sleep | **PASS** | slept 120ms |  |
| 1115 | tap_xy | **PASS** | tap (360,1178) |  |
| 1116 | sleep | **PASS** | slept 120ms |  |
| 1117 | tap_xy | **PASS** | tap (360,1118) |  |
| 1118 | sleep | **PASS** | slept 120ms |  |
| 1119 | tap_xy | **PASS** | tap (360,1148) |  |
| 1120 | sleep | **PASS** | slept 120ms |  |
| 1121 | tap_xy | **PASS** | tap (360,1178) |  |
| 1122 | sleep | **PASS** | slept 120ms |  |
| 1123 | tap_xy | **PASS** | tap (360,1118) |  |
| 1124 | sleep | **PASS** | slept 120ms |  |
| 1125 | tap_xy | **PASS** | tap (360,1148) |  |
| 1126 | sleep | **PASS** | slept 120ms |  |
| 1127 | tap_xy | **PASS** | tap (360,1178) |  |
| 1128 | sleep | **PASS** | slept 120ms |  |
| 1129 | tap_xy | **PASS** | tap (360,1118) |  |
| 1130 | sleep | **PASS** | slept 120ms |  |
| 1131 | tap_xy | **PASS** | tap (360,1148) |  |
| 1132 | sleep | **PASS** | slept 120ms |  |
| 1133 | tap_xy | **PASS** | tap (360,1178) |  |
| 1134 | sleep | **PASS** | slept 120ms |  |
| 1135 | tap_xy | **PASS** | tap (360,1118) |  |
| 1136 | sleep | **PASS** | slept 120ms |  |
| 1137 | tap_xy | **PASS** | tap (360,1148) |  |
| 1138 | sleep | **PASS** | slept 120ms |  |
| 1139 | tap_xy | **PASS** | tap (360,1178) |  |
| 1140 | sleep | **PASS** | slept 120ms |  |
| 1141 | tap_xy | **PASS** | tap (360,1118) |  |
| 1142 | sleep | **PASS** | slept 120ms |  |
| 1143 | tap_xy | **PASS** | tap (360,1148) |  |
| 1144 | sleep | **PASS** | slept 120ms |  |
| 1145 | tap_xy | **PASS** | tap (360,1178) |  |
| 1146 | sleep | **PASS** | slept 120ms |  |
| 1147 | tap_xy | **PASS** | tap (360,1118) |  |
| 1148 | sleep | **PASS** | slept 120ms |  |
| 1149 | tap_xy | **PASS** | tap (360,1148) |  |
| 1150 | sleep | **PASS** | slept 120ms |  |
| 1151 | tap_xy | **PASS** | tap (360,1178) |  |
| 1152 | sleep | **PASS** | slept 120ms |  |
| 1153 | tap_xy | **PASS** | tap (360,1118) |  |
| 1154 | sleep | **PASS** | slept 120ms |  |
| 1155 | tap_xy | **PASS** | tap (360,1148) |  |
| 1156 | sleep | **PASS** | slept 120ms |  |
| 1157 | tap_xy | **PASS** | tap (360,1178) |  |
| 1158 | sleep | **PASS** | slept 120ms |  |
| 1159 | tap_xy | **PASS** | tap (360,1118) |  |
| 1160 | sleep | **PASS** | slept 120ms |  |
| 1161 | tap_xy | **PASS** | tap (360,1148) |  |
| 1162 | sleep | **PASS** | slept 120ms |  |
| 1163 | tap_xy | **PASS** | tap (360,1178) |  |
| 1164 | sleep | **PASS** | slept 120ms |  |
| 1165 | tap_xy | **PASS** | tap (360,1118) |  |
| 1166 | sleep | **PASS** | slept 120ms |  |
| 1167 | tap_xy | **PASS** | tap (360,1148) |  |
| 1168 | sleep | **PASS** | slept 120ms |  |
| 1169 | tap_xy | **PASS** | tap (360,1178) |  |
| 1170 | sleep | **PASS** | slept 120ms |  |
| 1171 | tap_xy | **PASS** | tap (360,1118) |  |
| 1172 | sleep | **PASS** | slept 120ms |  |
| 1173 | tap_xy | **PASS** | tap (360,1148) |  |
| 1174 | sleep | **PASS** | slept 120ms |  |
| 1175 | tap_xy | **PASS** | tap (360,1178) |  |
| 1176 | sleep | **PASS** | slept 120ms |  |
| 1177 | tap_xy | **PASS** | tap (360,1118) |  |
| 1178 | sleep | **PASS** | slept 120ms |  |
| 1179 | tap_xy | **PASS** | tap (360,1148) |  |
| 1180 | sleep | **PASS** | slept 120ms |  |
| 1181 | tap_xy | **PASS** | tap (360,1178) |  |
| 1182 | sleep | **PASS** | slept 120ms |  |
| 1183 | tap_xy | **PASS** | tap (360,1118) |  |
| 1184 | sleep | **PASS** | slept 120ms |  |
| 1185 | tap_xy | **PASS** | tap (360,1148) |  |
| 1186 | sleep | **PASS** | slept 120ms |  |
| 1187 | tap_xy | **PASS** | tap (360,1178) |  |
| 1188 | sleep | **PASS** | slept 120ms |  |
| 1189 | tap_xy | **PASS** | tap (360,1118) |  |
| 1190 | sleep | **PASS** | slept 120ms |  |
| 1191 | tap_xy | **PASS** | tap (360,1148) |  |
| 1192 | sleep | **PASS** | slept 120ms |  |
| 1193 | tap_xy | **PASS** | tap (360,1178) |  |
| 1194 | sleep | **PASS** | slept 120ms |  |
| 1195 | tap_xy | **PASS** | tap (360,1118) |  |
| 1196 | sleep | **PASS** | slept 120ms |  |
| 1197 | tap_xy | **PASS** | tap (360,1148) |  |
| 1198 | sleep | **PASS** | slept 120ms |  |
| 1199 | tap_xy | **PASS** | tap (360,1178) |  |
| 1200 | sleep | **PASS** | slept 120ms |  |
| 1201 | tap_xy | **PASS** | tap (360,1118) |  |
| 1202 | sleep | **PASS** | slept 120ms |  |
| 1203 | tap_xy | **PASS** | tap (360,1148) |  |
| 1204 | sleep | **PASS** | slept 120ms |  |
| 1205 | tap_xy | **PASS** | tap (360,1178) |  |
| 1206 | sleep | **PASS** | slept 120ms |  |
| 1207 | tap_xy | **PASS** | tap (360,1118) |  |
| 1208 | sleep | **PASS** | slept 120ms |  |
| 1209 | tap_xy | **PASS** | tap (360,1148) |  |
| 1210 | sleep | **PASS** | slept 120ms |  |
| 1211 | tap_xy | **PASS** | tap (360,1178) |  |
| 1212 | sleep | **PASS** | slept 120ms |  |
| 1213 | tap_xy | **PASS** | tap (360,1118) |  |
| 1214 | sleep | **PASS** | slept 120ms |  |
| 1215 | tap_xy | **PASS** | tap (360,1148) |  |
| 1216 | sleep | **PASS** | slept 120ms |  |
| 1217 | tap_xy | **PASS** | tap (360,1178) |  |
| 1218 | sleep | **PASS** | slept 120ms |  |
| 1219 | tap_xy | **PASS** | tap (360,1118) |  |
| 1220 | sleep | **PASS** | slept 120ms |  |
| 1221 | tap_xy | **PASS** | tap (360,1148) |  |
| 1222 | sleep | **PASS** | slept 120ms |  |
| 1223 | tap_xy | **PASS** | tap (360,1178) |  |
| 1224 | sleep | **PASS** | slept 120ms |  |
| 1225 | tap_xy | **PASS** | tap (360,1118) |  |
| 1226 | sleep | **PASS** | slept 120ms |  |
| 1227 | tap_xy | **PASS** | tap (360,1148) |  |
| 1228 | sleep | **PASS** | slept 120ms |  |
| 1229 | tap_xy | **PASS** | tap (360,1178) |  |
| 1230 | sleep | **PASS** | slept 120ms |  |
| 1231 | tap_xy | **PASS** | tap (360,1118) |  |
| 1232 | sleep | **PASS** | slept 120ms |  |
| 1233 | tap_xy | **PASS** | tap (360,1148) |  |
| 1234 | sleep | **PASS** | slept 120ms |  |
| 1235 | tap_xy | **PASS** | tap (360,1178) |  |
| 1236 | sleep | **PASS** | slept 120ms |  |
| 1237 | tap_xy | **PASS** | tap (360,1118) |  |
| 1238 | sleep | **PASS** | slept 120ms |  |
| 1239 | tap_xy | **PASS** | tap (360,1148) |  |
| 1240 | sleep | **PASS** | slept 120ms |  |
| 1241 | tap_xy | **PASS** | tap (360,1178) |  |
| 1242 | sleep | **PASS** | slept 120ms |  |
| 1243 | tap_xy | **PASS** | tap (360,1118) |  |
| 1244 | sleep | **PASS** | slept 120ms |  |
| 1245 | tap_xy | **PASS** | tap (360,1148) |  |
| 1246 | sleep | **PASS** | slept 120ms |  |
| 1247 | tap_xy | **PASS** | tap (360,1178) |  |
| 1248 | sleep | **PASS** | slept 120ms |  |
| 1249 | tap_xy | **PASS** | tap (360,1118) |  |
| 1250 | sleep | **PASS** | slept 120ms |  |
| 1251 | tap_xy | **PASS** | tap (360,1148) |  |
| 1252 | sleep | **PASS** | slept 120ms |  |
| 1253 | tap_xy | **PASS** | tap (360,1178) |  |
| 1254 | sleep | **PASS** | slept 120ms |  |
| 1255 | tap_xy | **PASS** | tap (360,1118) |  |
| 1256 | sleep | **PASS** | slept 120ms |  |
| 1257 | tap_xy | **PASS** | tap (360,1148) |  |
| 1258 | sleep | **PASS** | slept 120ms |  |
| 1259 | tap_xy | **PASS** | tap (360,1178) |  |
| 1260 | sleep | **PASS** | slept 120ms |  |
| 1261 | tap_xy | **PASS** | tap (360,1118) |  |
| 1262 | sleep | **PASS** | slept 120ms |  |
| 1263 | tap_xy | **PASS** | tap (360,1148) |  |
| 1264 | sleep | **PASS** | slept 120ms |  |
| 1265 | tap_xy | **PASS** | tap (360,1178) |  |
| 1266 | sleep | **PASS** | slept 120ms |  |
| 1267 | tap_xy | **PASS** | tap (360,1118) |  |
| 1268 | sleep | **PASS** | slept 120ms |  |
| 1269 | tap_xy | **PASS** | tap (360,1148) |  |
| 1270 | sleep | **PASS** | slept 120ms |  |
| 1271 | tap_xy | **PASS** | tap (360,1178) |  |
| 1272 | sleep | **PASS** | slept 120ms |  |
| 1273 | tap_xy | **PASS** | tap (360,1118) |  |
| 1274 | sleep | **PASS** | slept 120ms |  |
| 1275 | tap_xy | **PASS** | tap (360,1148) |  |
| 1276 | sleep | **PASS** | slept 120ms |  |
| 1277 | tap_xy | **PASS** | tap (360,1178) |  |
| 1278 | sleep | **PASS** | slept 120ms |  |
| 1279 | tap_xy | **PASS** | tap (360,1118) |  |
| 1280 | sleep | **PASS** | slept 120ms |  |
| 1281 | tap_xy | **PASS** | tap (360,1148) |  |
| 1282 | sleep | **PASS** | slept 120ms |  |
| 1283 | tap_xy | **PASS** | tap (360,1178) |  |
| 1284 | sleep | **PASS** | slept 120ms |  |
| 1285 | tap_xy | **PASS** | tap (360,1118) |  |
| 1286 | sleep | **PASS** | slept 120ms |  |
| 1287 | tap_xy | **PASS** | tap (360,1148) |  |
| 1288 | sleep | **PASS** | slept 120ms |  |
| 1289 | tap_xy | **PASS** | tap (360,1178) |  |
| 1290 | sleep | **PASS** | slept 120ms |  |
| 1291 | tap_xy | **PASS** | tap (360,1118) |  |
| 1292 | sleep | **PASS** | slept 120ms |  |
| 1293 | tap_xy | **PASS** | tap (360,1148) |  |
| 1294 | sleep | **PASS** | slept 120ms |  |
| 1295 | tap_xy | **PASS** | tap (360,1178) |  |
| 1296 | sleep | **PASS** | slept 120ms |  |
| 1297 | tap_xy | **PASS** | tap (360,1118) |  |
| 1298 | sleep | **PASS** | slept 120ms |  |
| 1299 | tap_xy | **PASS** | tap (360,1148) |  |
| 1300 | sleep | **PASS** | slept 120ms |  |
| 1301 | tap_xy | **PASS** | tap (360,1178) |  |
| 1302 | sleep | **PASS** | slept 120ms |  |
| 1303 | tap_xy | **PASS** | tap (360,1118) |  |
| 1304 | sleep | **PASS** | slept 120ms |  |
| 1305 | tap_xy | **PASS** | tap (360,1148) |  |
| 1306 | sleep | **PASS** | slept 120ms |  |
| 1307 | tap_xy | **PASS** | tap (360,1178) |  |
| 1308 | sleep | **PASS** | slept 120ms |  |
| 1309 | tap_xy | **PASS** | tap (360,1118) |  |
| 1310 | sleep | **PASS** | slept 120ms |  |
| 1311 | tap_xy | **PASS** | tap (360,1148) |  |
| 1312 | sleep | **PASS** | slept 120ms |  |
| 1313 | tap_xy | **PASS** | tap (360,1178) |  |
| 1314 | sleep | **PASS** | slept 120ms |  |
| 1315 | tap_xy | **PASS** | tap (360,1118) |  |
| 1316 | sleep | **PASS** | slept 120ms |  |
| 1317 | tap_xy | **PASS** | tap (360,1148) |  |
| 1318 | sleep | **PASS** | slept 120ms |  |
| 1319 | tap_xy | **PASS** | tap (360,1178) |  |
| 1320 | sleep | **PASS** | slept 120ms |  |
| 1321 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_1321_tap_text.txt, shots/1321_tap_text_FAIL.png |
| 1322 | sleep | **PASS** | slept 400ms |  |
| 1323 | sleep | **PASS** | slept 1500ms |  |
| 1324 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 1325 | logcat_mark | **PASS** | logcat/after_complete.txt |  |
| 1326 | dump | **PASS** | ui/zz_reader_done.xml (28 nodes) |  |
| 1327 | shot | **PASS** | shots/zz_reader_done.png |  |
| 1328 | tap_xy | **PASS** | tap (360,120) |  |
| 1329 | sleep | **PASS** | slept 600ms |  |
| 1330 | tap_xy | **PASS** | tap (360,120) |  |
| 1331 | sleep | **PASS** | slept 800ms |  |
| 1332 | tap_xy | **PASS** | tap (360,1148) |  |
| 1333 | sleep | **PASS** | slept 250ms |  |
| 1334 | tap_xy | **PASS** | tap (360,1148) |  |
| 1335 | sleep | **PASS** | slept 250ms |  |
| 1336 | tap_xy | **PASS** | tap (360,1148) |  |
| 1337 | sleep | **PASS** | slept 250ms |  |
| 1338 | tap_xy | **PASS** | tap (360,1148) |  |
| 1339 | sleep | **PASS** | slept 250ms |  |
| 1340 | tap_xy | **PASS** | tap (360,1148) |  |
| 1341 | sleep | **PASS** | slept 250ms |  |
| 1342 | sleep | **PASS** | slept 1200ms |  |
| 1343 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 1344 | logcat_mark | **PASS** | logcat/after_extra_taps.txt |  |
| 1345 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 1346 | sleep | **PASS** | slept 1500ms |  |
| 1347 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 1348 | sleep | **PASS** | slept 9000ms |  |
| 1349 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 1350 | sleep | **PASS** | slept 1500ms |  |
| 1351 | dump | **PASS** | ui/zz_home_after_restart.xml (38 nodes) |  |
| 1352 | shot | **PASS** | shots/zz_home_after_restart.png |  |
| 1353 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 1354 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 1355 | sleep | **PASS** | slept 2000ms |  |
| 1356 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 1357 | sleep | **PASS** | slept 600ms |  |
| 1358 | tap_text | **PASS** | tap 'أذكار الصباح' @ (529,306) |  |
| 1359 | sleep | **PASS** | slept 2500ms |  |
| 1360 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 1361 | sleep | **PASS** | slept 1200ms |  |
| 1362 | dump | **PASS** | ui/zz_reader_after_restart.xml (28 nodes) |  |
| 1363 | shot | **PASS** | shots/zz_reader_after_restart.png |  |
| 1364 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 1365 | assert_no_crash | **PASS** | no crash ✓ |  |
| 1366 | logcat_mark | **PASS** | logcat/final.txt |  |
