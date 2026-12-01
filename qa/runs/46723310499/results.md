# QA run

run_id: 46723310499
request: manual
scenario: r18w-sleep-tap-diag-and-layout-probe
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: PASS** — steps 404 · pass 404 · fail 0 · blocked 0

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
| 10 | tap_text | **PASS** | tap 'تم' @ (500,1180) |  |
| 11 | sleep | **PASS** | slept 4000ms |  |
| 12 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 13 | sleep | **PASS** | slept 1500ms |  |
| 14 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=ba7db27f33406220) |  |
| 15 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 16 | sleep | **PASS** | slept 2500ms |  |
| 17 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 18 | sleep | **PASS** | slept 800ms |  |
| 19 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 20 | sleep | **PASS** | slept 400ms |  |
| 21 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 22 | sleep | **PASS** | slept 400ms |  |
| 23 | tap_text | **PASS** | tap 'أذكار النوم' @ (529,770) |  |
| 24 | sleep | **PASS** | slept 2500ms |  |
| 25 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 26 | sleep | **PASS** | slept 800ms |  |
| 27 | swipe | **PASS** | swipe |  |
| 28 | sleep | **PASS** | slept 700ms |  |
| 29 | swipe | **PASS** | swipe |  |
| 30 | sleep | **PASS** | slept 700ms |  |
| 31 | swipe | **PASS** | swipe |  |
| 32 | sleep | **PASS** | slept 700ms |  |
| 33 | swipe | **PASS** | swipe |  |
| 34 | sleep | **PASS** | slept 700ms |  |
| 35 | swipe | **PASS** | swipe |  |
| 36 | sleep | **PASS** | slept 700ms |  |
| 37 | swipe | **PASS** | swipe |  |
| 38 | sleep | **PASS** | slept 700ms |  |
| 39 | swipe | **PASS** | swipe |  |
| 40 | sleep | **PASS** | slept 700ms |  |
| 41 | swipe | **PASS** | swipe |  |
| 42 | sleep | **PASS** | slept 700ms |  |
| 43 | swipe | **PASS** | swipe |  |
| 44 | sleep | **PASS** | slept 700ms |  |
| 45 | swipe | **PASS** | swipe |  |
| 46 | sleep | **PASS** | slept 700ms |  |
| 47 | sleep | **PASS** | slept 2000ms |  |
| 48 | dump | **PASS** | ui/diag_A_bottom.xml (28 nodes) |  |
| 49 | shot | **PASS** | shots/diag_A_bottom.png |  |
| 50 | tap_xy | **PASS** | tap (360,1148) |  |
| 51 | sleep | **PASS** | slept 1200ms |  |
| 52 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 53 | dump | **PASS** | ui/diag_B_after_pill7.xml (28 nodes) |  |
| 54 | tap_regex | **PASS** | tap '7 / 7 / اللّهمّ أسلمت نفسي إليك، وفوّضت ' @ (360,837) |  |
| 55 | sleep | **PASS** | slept 1200ms |  |
| 56 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 57 | tap_xy | **PASS** | tap (360,1120) |  |
| 58 | sleep | **PASS** | slept 400ms |  |
| 59 | tap_xy | **PASS** | tap (360,1148) |  |
| 60 | sleep | **PASS** | slept 400ms |  |
| 61 | tap_xy | **PASS** | tap (360,1176) |  |
| 62 | sleep | **PASS** | slept 400ms |  |
| 63 | tap_xy | **PASS** | tap (360,1100) |  |
| 64 | sleep | **PASS** | slept 1200ms |  |
| 65 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 66 | dump | **PASS** | ui/diag_C_final.xml (28 nodes) |  |
| 67 | shot | **PASS** | shots/diag_C_final.png |  |
| 68 | back | **PASS** | back |  |
| 69 | sleep | **PASS** | slept 1500ms |  |
| 70 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 71 | sleep | **PASS** | slept 400ms |  |
| 72 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 73 | sleep | **PASS** | slept 400ms |  |
| 74 | tap_text | **PASS** | tap 'أذكار الصباح' @ (529,306) |  |
| 75 | sleep | **PASS** | slept 2500ms |  |
| 76 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 77 | sleep | **PASS** | slept 800ms |  |
| 78 | dump | **PASS** | ui/morning_00.xml (28 nodes) |  |
| 79 | swipe | **PASS** | swipe |  |
| 80 | sleep | **PASS** | slept 350ms |  |
| 81 | dump | **PASS** | ui/morning_01.xml (26 nodes) |  |
| 82 | swipe | **PASS** | swipe |  |
| 83 | sleep | **PASS** | slept 350ms |  |
| 84 | dump | **PASS** | ui/morning_02.xml (29 nodes) |  |
| 85 | swipe | **PASS** | swipe |  |
| 86 | sleep | **PASS** | slept 350ms |  |
| 87 | dump | **PASS** | ui/morning_03.xml (29 nodes) |  |
| 88 | swipe | **PASS** | swipe |  |
| 89 | sleep | **PASS** | slept 350ms |  |
| 90 | dump | **PASS** | ui/morning_04.xml (29 nodes) |  |
| 91 | swipe | **PASS** | swipe |  |
| 92 | sleep | **PASS** | slept 350ms |  |
| 93 | dump | **PASS** | ui/morning_05.xml (29 nodes) |  |
| 94 | swipe | **PASS** | swipe |  |
| 95 | sleep | **PASS** | slept 350ms |  |
| 96 | dump | **PASS** | ui/morning_06.xml (29 nodes) |  |
| 97 | swipe | **PASS** | swipe |  |
| 98 | sleep | **PASS** | slept 350ms |  |
| 99 | dump | **PASS** | ui/morning_07.xml (26 nodes) |  |
| 100 | swipe | **PASS** | swipe |  |
| 101 | sleep | **PASS** | slept 350ms |  |
| 102 | dump | **PASS** | ui/morning_08.xml (28 nodes) |  |
| 103 | swipe | **PASS** | swipe |  |
| 104 | sleep | **PASS** | slept 350ms |  |
| 105 | dump | **PASS** | ui/morning_09.xml (26 nodes) |  |
| 106 | swipe | **PASS** | swipe |  |
| 107 | sleep | **PASS** | slept 350ms |  |
| 108 | dump | **PASS** | ui/morning_10.xml (29 nodes) |  |
| 109 | swipe | **PASS** | swipe |  |
| 110 | sleep | **PASS** | slept 350ms |  |
| 111 | dump | **PASS** | ui/morning_11.xml (29 nodes) |  |
| 112 | swipe | **PASS** | swipe |  |
| 113 | sleep | **PASS** | slept 350ms |  |
| 114 | dump | **PASS** | ui/morning_12.xml (29 nodes) |  |
| 115 | swipe | **PASS** | swipe |  |
| 116 | sleep | **PASS** | slept 350ms |  |
| 117 | dump | **PASS** | ui/morning_13.xml (29 nodes) |  |
| 118 | swipe | **PASS** | swipe |  |
| 119 | sleep | **PASS** | slept 350ms |  |
| 120 | dump | **PASS** | ui/morning_14.xml (29 nodes) |  |
| 121 | swipe | **PASS** | swipe |  |
| 122 | sleep | **PASS** | slept 350ms |  |
| 123 | dump | **PASS** | ui/morning_15.xml (32 nodes) |  |
| 124 | swipe | **PASS** | swipe |  |
| 125 | sleep | **PASS** | slept 350ms |  |
| 126 | dump | **PASS** | ui/morning_16.xml (29 nodes) |  |
| 127 | swipe | **PASS** | swipe |  |
| 128 | sleep | **PASS** | slept 350ms |  |
| 129 | dump | **PASS** | ui/morning_17.xml (31 nodes) |  |
| 130 | swipe | **PASS** | swipe |  |
| 131 | sleep | **PASS** | slept 350ms |  |
| 132 | dump | **PASS** | ui/morning_18.xml (30 nodes) |  |
| 133 | swipe | **PASS** | swipe |  |
| 134 | sleep | **PASS** | slept 350ms |  |
| 135 | dump | **PASS** | ui/morning_19.xml (29 nodes) |  |
| 136 | swipe | **PASS** | swipe |  |
| 137 | sleep | **PASS** | slept 350ms |  |
| 138 | dump | **PASS** | ui/morning_20.xml (31 nodes) |  |
| 139 | swipe | **PASS** | swipe |  |
| 140 | sleep | **PASS** | slept 350ms |  |
| 141 | dump | **PASS** | ui/morning_21.xml (32 nodes) |  |
| 142 | swipe | **PASS** | swipe |  |
| 143 | sleep | **PASS** | slept 350ms |  |
| 144 | dump | **PASS** | ui/morning_22.xml (29 nodes) |  |
| 145 | swipe | **PASS** | swipe |  |
| 146 | sleep | **PASS** | slept 350ms |  |
| 147 | dump | **PASS** | ui/morning_23.xml (26 nodes) |  |
| 148 | swipe | **PASS** | swipe |  |
| 149 | sleep | **PASS** | slept 350ms |  |
| 150 | dump | **PASS** | ui/morning_24.xml (29 nodes) |  |
| 151 | swipe | **PASS** | swipe |  |
| 152 | sleep | **PASS** | slept 350ms |  |
| 153 | dump | **PASS** | ui/morning_25.xml (29 nodes) |  |
| 154 | swipe | **PASS** | swipe |  |
| 155 | sleep | **PASS** | slept 350ms |  |
| 156 | dump | **PASS** | ui/morning_26.xml (29 nodes) |  |
| 157 | swipe | **PASS** | swipe |  |
| 158 | sleep | **PASS** | slept 350ms |  |
| 159 | dump | **PASS** | ui/morning_27.xml (28 nodes) |  |
| 160 | swipe | **PASS** | swipe |  |
| 161 | sleep | **PASS** | slept 350ms |  |
| 162 | dump | **PASS** | ui/morning_28.xml (29 nodes) |  |
| 163 | swipe | **PASS** | swipe |  |
| 164 | sleep | **PASS** | slept 350ms |  |
| 165 | dump | **PASS** | ui/morning_29.xml (29 nodes) |  |
| 166 | swipe | **PASS** | swipe |  |
| 167 | sleep | **PASS** | slept 350ms |  |
| 168 | dump | **PASS** | ui/morning_30.xml (30 nodes) |  |
| 169 | swipe | **PASS** | swipe |  |
| 170 | sleep | **PASS** | slept 350ms |  |
| 171 | dump | **PASS** | ui/morning_31.xml (29 nodes) |  |
| 172 | swipe | **PASS** | swipe |  |
| 173 | sleep | **PASS** | slept 350ms |  |
| 174 | dump | **PASS** | ui/morning_32.xml (31 nodes) |  |
| 175 | swipe | **PASS** | swipe |  |
| 176 | sleep | **PASS** | slept 350ms |  |
| 177 | dump | **PASS** | ui/morning_33.xml (32 nodes) |  |
| 178 | swipe | **PASS** | swipe |  |
| 179 | sleep | **PASS** | slept 350ms |  |
| 180 | dump | **PASS** | ui/morning_34.xml (29 nodes) |  |
| 181 | swipe | **PASS** | swipe |  |
| 182 | sleep | **PASS** | slept 350ms |  |
| 183 | dump | **PASS** | ui/morning_35.xml (29 nodes) |  |
| 184 | swipe | **PASS** | swipe |  |
| 185 | sleep | **PASS** | slept 350ms |  |
| 186 | dump | **PASS** | ui/morning_36.xml (32 nodes) |  |
| 187 | swipe | **PASS** | swipe |  |
| 188 | sleep | **PASS** | slept 350ms |  |
| 189 | dump | **PASS** | ui/morning_37.xml (32 nodes) |  |
| 190 | swipe | **PASS** | swipe |  |
| 191 | sleep | **PASS** | slept 350ms |  |
| 192 | dump | **PASS** | ui/morning_38.xml (29 nodes) |  |
| 193 | swipe | **PASS** | swipe |  |
| 194 | sleep | **PASS** | slept 350ms |  |
| 195 | dump | **PASS** | ui/morning_39.xml (26 nodes) |  |
| 196 | swipe | **PASS** | swipe |  |
| 197 | sleep | **PASS** | slept 350ms |  |
| 198 | dump | **PASS** | ui/morning_40.xml (29 nodes) |  |
| 199 | swipe | **PASS** | swipe |  |
| 200 | sleep | **PASS** | slept 350ms |  |
| 201 | dump | **PASS** | ui/morning_41.xml (28 nodes) |  |
| 202 | swipe | **PASS** | swipe |  |
| 203 | sleep | **PASS** | slept 350ms |  |
| 204 | dump | **PASS** | ui/morning_42.xml (28 nodes) |  |
| 205 | swipe | **PASS** | swipe |  |
| 206 | sleep | **PASS** | slept 350ms |  |
| 207 | dump | **PASS** | ui/morning_43.xml (28 nodes) |  |
| 208 | swipe | **PASS** | swipe |  |
| 209 | sleep | **PASS** | slept 350ms |  |
| 210 | dump | **PASS** | ui/morning_44.xml (28 nodes) |  |
| 211 | swipe | **PASS** | swipe |  |
| 212 | sleep | **PASS** | slept 350ms |  |
| 213 | dump | **PASS** | ui/morning_45.xml (28 nodes) |  |
| 214 | swipe | **PASS** | swipe |  |
| 215 | sleep | **PASS** | slept 350ms |  |
| 216 | dump | **PASS** | ui/morning_46.xml (28 nodes) |  |
| 217 | swipe | **PASS** | swipe |  |
| 218 | sleep | **PASS** | slept 350ms |  |
| 219 | dump | **PASS** | ui/morning_47.xml (28 nodes) |  |
| 220 | swipe | **PASS** | swipe |  |
| 221 | sleep | **PASS** | slept 350ms |  |
| 222 | dump | **PASS** | ui/morning_48.xml (28 nodes) |  |
| 223 | swipe | **PASS** | swipe |  |
| 224 | sleep | **PASS** | slept 350ms |  |
| 225 | dump | **PASS** | ui/morning_49.xml (28 nodes) |  |
| 226 | swipe | **PASS** | swipe |  |
| 227 | sleep | **PASS** | slept 350ms |  |
| 228 | back | **PASS** | back |  |
| 229 | sleep | **PASS** | slept 1500ms |  |
| 230 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 231 | sleep | **PASS** | slept 400ms |  |
| 232 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 233 | sleep | **PASS** | slept 400ms |  |
| 234 | tap_text | **PASS** | tap 'أذكار المساء' @ (191,306) |  |
| 235 | sleep | **PASS** | slept 2500ms |  |
| 236 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 237 | sleep | **PASS** | slept 800ms |  |
| 238 | dump | **PASS** | ui/evening_00.xml (28 nodes) |  |
| 239 | swipe | **PASS** | swipe |  |
| 240 | sleep | **PASS** | slept 350ms |  |
| 241 | dump | **PASS** | ui/evening_01.xml (26 nodes) |  |
| 242 | swipe | **PASS** | swipe |  |
| 243 | sleep | **PASS** | slept 350ms |  |
| 244 | dump | **PASS** | ui/evening_02.xml (26 nodes) |  |
| 245 | swipe | **PASS** | swipe |  |
| 246 | sleep | **PASS** | slept 350ms |  |
| 247 | dump | **PASS** | ui/evening_03.xml (26 nodes) |  |
| 248 | swipe | **PASS** | swipe |  |
| 249 | sleep | **PASS** | slept 350ms |  |
| 250 | dump | **PASS** | ui/evening_04.xml (29 nodes) |  |
| 251 | swipe | **PASS** | swipe |  |
| 252 | sleep | **PASS** | slept 350ms |  |
| 253 | dump | **PASS** | ui/evening_05.xml (29 nodes) |  |
| 254 | swipe | **PASS** | swipe |  |
| 255 | sleep | **PASS** | slept 350ms |  |
| 256 | dump | **PASS** | ui/evening_06.xml (29 nodes) |  |
| 257 | swipe | **PASS** | swipe |  |
| 258 | sleep | **PASS** | slept 350ms |  |
| 259 | dump | **PASS** | ui/evening_07.xml (29 nodes) |  |
| 260 | swipe | **PASS** | swipe |  |
| 261 | sleep | **PASS** | slept 350ms |  |
| 262 | dump | **PASS** | ui/evening_08.xml (26 nodes) |  |
| 263 | swipe | **PASS** | swipe |  |
| 264 | sleep | **PASS** | slept 350ms |  |
| 265 | dump | **PASS** | ui/evening_09.xml (26 nodes) |  |
| 266 | swipe | **PASS** | swipe |  |
| 267 | sleep | **PASS** | slept 350ms |  |
| 268 | dump | **PASS** | ui/evening_10.xml (29 nodes) |  |
| 269 | swipe | **PASS** | swipe |  |
| 270 | sleep | **PASS** | slept 350ms |  |
| 271 | dump | **PASS** | ui/evening_11.xml (29 nodes) |  |
| 272 | swipe | **PASS** | swipe |  |
| 273 | sleep | **PASS** | slept 350ms |  |
| 274 | dump | **PASS** | ui/evening_12.xml (29 nodes) |  |
| 275 | swipe | **PASS** | swipe |  |
| 276 | sleep | **PASS** | slept 350ms |  |
| 277 | dump | **PASS** | ui/evening_13.xml (29 nodes) |  |
| 278 | swipe | **PASS** | swipe |  |
| 279 | sleep | **PASS** | slept 350ms |  |
| 280 | dump | **PASS** | ui/evening_14.xml (29 nodes) |  |
| 281 | swipe | **PASS** | swipe |  |
| 282 | sleep | **PASS** | slept 350ms |  |
| 283 | dump | **PASS** | ui/evening_15.xml (31 nodes) |  |
| 284 | swipe | **PASS** | swipe |  |
| 285 | sleep | **PASS** | slept 350ms |  |
| 286 | dump | **PASS** | ui/evening_16.xml (32 nodes) |  |
| 287 | swipe | **PASS** | swipe |  |
| 288 | sleep | **PASS** | slept 350ms |  |
| 289 | dump | **PASS** | ui/evening_17.xml (29 nodes) |  |
| 290 | swipe | **PASS** | swipe |  |
| 291 | sleep | **PASS** | slept 350ms |  |
| 292 | dump | **PASS** | ui/evening_18.xml (29 nodes) |  |
| 293 | swipe | **PASS** | swipe |  |
| 294 | sleep | **PASS** | slept 350ms |  |
| 295 | dump | **PASS** | ui/evening_19.xml (32 nodes) |  |
| 296 | swipe | **PASS** | swipe |  |
| 297 | sleep | **PASS** | slept 350ms |  |
| 298 | dump | **PASS** | ui/evening_20.xml (29 nodes) |  |
| 299 | swipe | **PASS** | swipe |  |
| 300 | sleep | **PASS** | slept 350ms |  |
| 301 | dump | **PASS** | ui/evening_21.xml (29 nodes) |  |
| 302 | swipe | **PASS** | swipe |  |
| 303 | sleep | **PASS** | slept 350ms |  |
| 304 | dump | **PASS** | ui/evening_22.xml (32 nodes) |  |
| 305 | swipe | **PASS** | swipe |  |
| 306 | sleep | **PASS** | slept 350ms |  |
| 307 | dump | **PASS** | ui/evening_23.xml (29 nodes) |  |
| 308 | swipe | **PASS** | swipe |  |
| 309 | sleep | **PASS** | slept 350ms |  |
| 310 | dump | **PASS** | ui/evening_24.xml (29 nodes) |  |
| 311 | swipe | **PASS** | swipe |  |
| 312 | sleep | **PASS** | slept 350ms |  |
| 313 | dump | **PASS** | ui/evening_25.xml (28 nodes) |  |
| 314 | swipe | **PASS** | swipe |  |
| 315 | sleep | **PASS** | slept 350ms |  |
| 316 | dump | **PASS** | ui/evening_26.xml (29 nodes) |  |
| 317 | swipe | **PASS** | swipe |  |
| 318 | sleep | **PASS** | slept 350ms |  |
| 319 | dump | **PASS** | ui/evening_27.xml (29 nodes) |  |
| 320 | swipe | **PASS** | swipe |  |
| 321 | sleep | **PASS** | slept 350ms |  |
| 322 | dump | **PASS** | ui/evening_28.xml (29 nodes) |  |
| 323 | swipe | **PASS** | swipe |  |
| 324 | sleep | **PASS** | slept 350ms |  |
| 325 | dump | **PASS** | ui/evening_29.xml (29 nodes) |  |
| 326 | swipe | **PASS** | swipe |  |
| 327 | sleep | **PASS** | slept 350ms |  |
| 328 | dump | **PASS** | ui/evening_30.xml (29 nodes) |  |
| 329 | swipe | **PASS** | swipe |  |
| 330 | sleep | **PASS** | slept 350ms |  |
| 331 | dump | **PASS** | ui/evening_31.xml (29 nodes) |  |
| 332 | swipe | **PASS** | swipe |  |
| 333 | sleep | **PASS** | slept 350ms |  |
| 334 | dump | **PASS** | ui/evening_32.xml (31 nodes) |  |
| 335 | swipe | **PASS** | swipe |  |
| 336 | sleep | **PASS** | slept 350ms |  |
| 337 | dump | **PASS** | ui/evening_33.xml (29 nodes) |  |
| 338 | swipe | **PASS** | swipe |  |
| 339 | sleep | **PASS** | slept 350ms |  |
| 340 | dump | **PASS** | ui/evening_34.xml (31 nodes) |  |
| 341 | swipe | **PASS** | swipe |  |
| 342 | sleep | **PASS** | slept 350ms |  |
| 343 | dump | **PASS** | ui/evening_35.xml (32 nodes) |  |
| 344 | swipe | **PASS** | swipe |  |
| 345 | sleep | **PASS** | slept 350ms |  |
| 346 | dump | **PASS** | ui/evening_36.xml (29 nodes) |  |
| 347 | swipe | **PASS** | swipe |  |
| 348 | sleep | **PASS** | slept 350ms |  |
| 349 | dump | **PASS** | ui/evening_37.xml (29 nodes) |  |
| 350 | swipe | **PASS** | swipe |  |
| 351 | sleep | **PASS** | slept 350ms |  |
| 352 | dump | **PASS** | ui/evening_38.xml (29 nodes) |  |
| 353 | swipe | **PASS** | swipe |  |
| 354 | sleep | **PASS** | slept 350ms |  |
| 355 | dump | **PASS** | ui/evening_39.xml (32 nodes) |  |
| 356 | swipe | **PASS** | swipe |  |
| 357 | sleep | **PASS** | slept 350ms |  |
| 358 | dump | **PASS** | ui/evening_40.xml (29 nodes) |  |
| 359 | swipe | **PASS** | swipe |  |
| 360 | sleep | **PASS** | slept 350ms |  |
| 361 | dump | **PASS** | ui/evening_41.xml (29 nodes) |  |
| 362 | swipe | **PASS** | swipe |  |
| 363 | sleep | **PASS** | slept 350ms |  |
| 364 | dump | **PASS** | ui/evening_42.xml (28 nodes) |  |
| 365 | swipe | **PASS** | swipe |  |
| 366 | sleep | **PASS** | slept 350ms |  |
| 367 | dump | **PASS** | ui/evening_43.xml (29 nodes) |  |
| 368 | swipe | **PASS** | swipe |  |
| 369 | sleep | **PASS** | slept 350ms |  |
| 370 | dump | **PASS** | ui/evening_44.xml (28 nodes) |  |
| 371 | swipe | **PASS** | swipe |  |
| 372 | sleep | **PASS** | slept 350ms |  |
| 373 | dump | **PASS** | ui/evening_45.xml (28 nodes) |  |
| 374 | swipe | **PASS** | swipe |  |
| 375 | sleep | **PASS** | slept 350ms |  |
| 376 | dump | **PASS** | ui/evening_46.xml (28 nodes) |  |
| 377 | swipe | **PASS** | swipe |  |
| 378 | sleep | **PASS** | slept 350ms |  |
| 379 | dump | **PASS** | ui/evening_47.xml (28 nodes) |  |
| 380 | swipe | **PASS** | swipe |  |
| 381 | sleep | **PASS** | slept 350ms |  |
| 382 | dump | **PASS** | ui/evening_48.xml (28 nodes) |  |
| 383 | swipe | **PASS** | swipe |  |
| 384 | sleep | **PASS** | slept 350ms |  |
| 385 | dump | **PASS** | ui/evening_49.xml (28 nodes) |  |
| 386 | swipe | **PASS** | swipe |  |
| 387 | sleep | **PASS** | slept 350ms |  |
| 388 | dump | **PASS** | ui/evening_50.xml (28 nodes) |  |
| 389 | swipe | **PASS** | swipe |  |
| 390 | sleep | **PASS** | slept 350ms |  |
| 391 | dump | **PASS** | ui/evening_51.xml (28 nodes) |  |
| 392 | swipe | **PASS** | swipe |  |
| 393 | sleep | **PASS** | slept 350ms |  |
| 394 | dump | **PASS** | ui/evening_52.xml (28 nodes) |  |
| 395 | swipe | **PASS** | swipe |  |
| 396 | sleep | **PASS** | slept 350ms |  |
| 397 | dump | **PASS** | ui/evening_53.xml (28 nodes) |  |
| 398 | swipe | **PASS** | swipe |  |
| 399 | sleep | **PASS** | slept 350ms |  |
| 400 | dump | **PASS** | ui/evening_54.xml (28 nodes) |  |
| 401 | swipe | **PASS** | swipe |  |
| 402 | sleep | **PASS** | slept 350ms |  |
| 403 | assert_no_crash | **PASS** | no crash ✓ |  |
| 404 | logcat_mark | **PASS** | logcat/final.txt |  |
