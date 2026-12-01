# QA run

run_id: 46734419562
request: manual
scenario: r18r-layout-probe-slow-swipe
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: PASS** — steps 557 · pass 557 · fail 0 · blocked 0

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
| 10 | tap_text | **PASS** | tap 'تم' @ (500,1054) |  |
| 11 | sleep | **PASS** | slept 4000ms |  |
| 12 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 13 | sleep | **PASS** | slept 1500ms |  |
| 14 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=ba7db27f33406220) |  |
| 15 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 16 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 17 | sleep | **PASS** | slept 2500ms |  |
| 18 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 19 | sleep | **PASS** | slept 800ms |  |
| 20 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 21 | sleep | **PASS** | slept 500ms |  |
| 22 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 23 | sleep | **PASS** | slept 500ms |  |
| 24 | tap_text | **PASS** | tap 'أذكار النوم' @ (529,770) |  |
| 25 | sleep | **PASS** | slept 2500ms |  |
| 26 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 27 | sleep | **PASS** | slept 1200ms |  |
| 28 | sleep | **PASS** | slept 900ms |  |
| 29 | dump | **PASS** | ui/sleep_00.xml (28 nodes) |  |
| 30 | swipe | **PASS** | swipe |  |
| 31 | sleep | **PASS** | slept 900ms |  |
| 32 | dump | **PASS** | ui/sleep_01.xml (26 nodes) |  |
| 33 | swipe | **PASS** | swipe |  |
| 34 | sleep | **PASS** | slept 900ms |  |
| 35 | dump | **PASS** | ui/sleep_02.xml (29 nodes) |  |
| 36 | swipe | **PASS** | swipe |  |
| 37 | sleep | **PASS** | slept 900ms |  |
| 38 | dump | **PASS** | ui/sleep_03.xml (28 nodes) |  |
| 39 | swipe | **PASS** | swipe |  |
| 40 | sleep | **PASS** | slept 900ms |  |
| 41 | dump | **PASS** | ui/sleep_04.xml (29 nodes) |  |
| 42 | swipe | **PASS** | swipe |  |
| 43 | sleep | **PASS** | slept 900ms |  |
| 44 | dump | **PASS** | ui/sleep_05.xml (29 nodes) |  |
| 45 | swipe | **PASS** | swipe |  |
| 46 | sleep | **PASS** | slept 900ms |  |
| 47 | dump | **PASS** | ui/sleep_06.xml (31 nodes) |  |
| 48 | swipe | **PASS** | swipe |  |
| 49 | sleep | **PASS** | slept 900ms |  |
| 50 | dump | **PASS** | ui/sleep_07.xml (32 nodes) |  |
| 51 | swipe | **PASS** | swipe |  |
| 52 | sleep | **PASS** | slept 900ms |  |
| 53 | dump | **PASS** | ui/sleep_08.xml (32 nodes) |  |
| 54 | swipe | **PASS** | swipe |  |
| 55 | sleep | **PASS** | slept 900ms |  |
| 56 | dump | **PASS** | ui/sleep_09.xml (32 nodes) |  |
| 57 | swipe | **PASS** | swipe |  |
| 58 | sleep | **PASS** | slept 900ms |  |
| 59 | dump | **PASS** | ui/sleep_10.xml (31 nodes) |  |
| 60 | swipe | **PASS** | swipe |  |
| 61 | sleep | **PASS** | slept 900ms |  |
| 62 | dump | **PASS** | ui/sleep_11.xml (29 nodes) |  |
| 63 | swipe | **PASS** | swipe |  |
| 64 | sleep | **PASS** | slept 900ms |  |
| 65 | dump | **PASS** | ui/sleep_12.xml (28 nodes) |  |
| 66 | swipe | **PASS** | swipe |  |
| 67 | sleep | **PASS** | slept 900ms |  |
| 68 | dump | **PASS** | ui/sleep_13.xml (28 nodes) |  |
| 69 | swipe | **PASS** | swipe |  |
| 70 | back | **PASS** | back |  |
| 71 | sleep | **PASS** | slept 1800ms |  |
| 72 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 73 | sleep | **PASS** | slept 500ms |  |
| 74 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 75 | sleep | **PASS** | slept 500ms |  |
| 76 | tap_text | **PASS** | tap 'أذكار الصباح' @ (529,306) |  |
| 77 | sleep | **PASS** | slept 2500ms |  |
| 78 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 79 | sleep | **PASS** | slept 1200ms |  |
| 80 | sleep | **PASS** | slept 900ms |  |
| 81 | dump | **PASS** | ui/morning_00.xml (28 nodes) |  |
| 82 | swipe | **PASS** | swipe |  |
| 83 | sleep | **PASS** | slept 900ms |  |
| 84 | dump | **PASS** | ui/morning_01.xml (26 nodes) |  |
| 85 | swipe | **PASS** | swipe |  |
| 86 | sleep | **PASS** | slept 900ms |  |
| 87 | dump | **PASS** | ui/morning_02.xml (29 nodes) |  |
| 88 | swipe | **PASS** | swipe |  |
| 89 | sleep | **PASS** | slept 900ms |  |
| 90 | dump | **PASS** | ui/morning_03.xml (29 nodes) |  |
| 91 | swipe | **PASS** | swipe |  |
| 92 | sleep | **PASS** | slept 900ms |  |
| 93 | dump | **PASS** | ui/morning_04.xml (29 nodes) |  |
| 94 | swipe | **PASS** | swipe |  |
| 95 | sleep | **PASS** | slept 900ms |  |
| 96 | dump | **PASS** | ui/morning_05.xml (29 nodes) |  |
| 97 | swipe | **PASS** | swipe |  |
| 98 | sleep | **PASS** | slept 900ms |  |
| 99 | dump | **PASS** | ui/morning_06.xml (28 nodes) |  |
| 100 | swipe | **PASS** | swipe |  |
| 101 | sleep | **PASS** | slept 900ms |  |
| 102 | dump | **PASS** | ui/morning_07.xml (29 nodes) |  |
| 103 | swipe | **PASS** | swipe |  |
| 104 | sleep | **PASS** | slept 900ms |  |
| 105 | dump | **PASS** | ui/morning_08.xml (29 nodes) |  |
| 106 | swipe | **PASS** | swipe |  |
| 107 | sleep | **PASS** | slept 900ms |  |
| 108 | dump | **PASS** | ui/morning_09.xml (26 nodes) |  |
| 109 | swipe | **PASS** | swipe |  |
| 110 | sleep | **PASS** | slept 900ms |  |
| 111 | dump | **PASS** | ui/morning_10.xml (29 nodes) |  |
| 112 | swipe | **PASS** | swipe |  |
| 113 | sleep | **PASS** | slept 900ms |  |
| 114 | dump | **PASS** | ui/morning_11.xml (26 nodes) |  |
| 115 | swipe | **PASS** | swipe |  |
| 116 | sleep | **PASS** | slept 900ms |  |
| 117 | dump | **PASS** | ui/morning_12.xml (26 nodes) |  |
| 118 | swipe | **PASS** | swipe |  |
| 119 | sleep | **PASS** | slept 900ms |  |
| 120 | dump | **PASS** | ui/morning_13.xml (29 nodes) |  |
| 121 | swipe | **PASS** | swipe |  |
| 122 | sleep | **PASS** | slept 900ms |  |
| 123 | dump | **PASS** | ui/morning_14.xml (28 nodes) |  |
| 124 | swipe | **PASS** | swipe |  |
| 125 | sleep | **PASS** | slept 900ms |  |
| 126 | dump | **PASS** | ui/morning_15.xml (29 nodes) |  |
| 127 | swipe | **PASS** | swipe |  |
| 128 | sleep | **PASS** | slept 900ms |  |
| 129 | dump | **PASS** | ui/morning_16.xml (29 nodes) |  |
| 130 | swipe | **PASS** | swipe |  |
| 131 | sleep | **PASS** | slept 900ms |  |
| 132 | dump | **PASS** | ui/morning_17.xml (31 nodes) |  |
| 133 | swipe | **PASS** | swipe |  |
| 134 | sleep | **PASS** | slept 900ms |  |
| 135 | dump | **PASS** | ui/morning_18.xml (29 nodes) |  |
| 136 | swipe | **PASS** | swipe |  |
| 137 | sleep | **PASS** | slept 900ms |  |
| 138 | dump | **PASS** | ui/morning_19.xml (29 nodes) |  |
| 139 | swipe | **PASS** | swipe |  |
| 140 | sleep | **PASS** | slept 900ms |  |
| 141 | dump | **PASS** | ui/morning_20.xml (29 nodes) |  |
| 142 | swipe | **PASS** | swipe |  |
| 143 | sleep | **PASS** | slept 900ms |  |
| 144 | dump | **PASS** | ui/morning_21.xml (31 nodes) |  |
| 145 | swipe | **PASS** | swipe |  |
| 146 | sleep | **PASS** | slept 900ms |  |
| 147 | dump | **PASS** | ui/morning_22.xml (29 nodes) |  |
| 148 | swipe | **PASS** | swipe |  |
| 149 | sleep | **PASS** | slept 900ms |  |
| 150 | dump | **PASS** | ui/morning_23.xml (31 nodes) |  |
| 151 | swipe | **PASS** | swipe |  |
| 152 | sleep | **PASS** | slept 900ms |  |
| 153 | dump | **PASS** | ui/morning_24.xml (32 nodes) |  |
| 154 | swipe | **PASS** | swipe |  |
| 155 | sleep | **PASS** | slept 900ms |  |
| 156 | dump | **PASS** | ui/morning_25.xml (29 nodes) |  |
| 157 | swipe | **PASS** | swipe |  |
| 158 | sleep | **PASS** | slept 900ms |  |
| 159 | dump | **PASS** | ui/morning_26.xml (29 nodes) |  |
| 160 | swipe | **PASS** | swipe |  |
| 161 | sleep | **PASS** | slept 900ms |  |
| 162 | dump | **PASS** | ui/morning_27.xml (29 nodes) |  |
| 163 | swipe | **PASS** | swipe |  |
| 164 | sleep | **PASS** | slept 900ms |  |
| 165 | dump | **PASS** | ui/morning_28.xml (32 nodes) |  |
| 166 | swipe | **PASS** | swipe |  |
| 167 | sleep | **PASS** | slept 900ms |  |
| 168 | dump | **PASS** | ui/morning_29.xml (29 nodes) |  |
| 169 | swipe | **PASS** | swipe |  |
| 170 | sleep | **PASS** | slept 900ms |  |
| 171 | dump | **PASS** | ui/morning_30.xml (32 nodes) |  |
| 172 | swipe | **PASS** | swipe |  |
| 173 | sleep | **PASS** | slept 900ms |  |
| 174 | dump | **PASS** | ui/morning_31.xml (29 nodes) |  |
| 175 | swipe | **PASS** | swipe |  |
| 176 | sleep | **PASS** | slept 900ms |  |
| 177 | dump | **PASS** | ui/morning_32.xml (32 nodes) |  |
| 178 | swipe | **PASS** | swipe |  |
| 179 | sleep | **PASS** | slept 900ms |  |
| 180 | dump | **PASS** | ui/morning_33.xml (29 nodes) |  |
| 181 | swipe | **PASS** | swipe |  |
| 182 | sleep | **PASS** | slept 900ms |  |
| 183 | dump | **PASS** | ui/morning_34.xml (29 nodes) |  |
| 184 | swipe | **PASS** | swipe |  |
| 185 | sleep | **PASS** | slept 900ms |  |
| 186 | dump | **PASS** | ui/morning_35.xml (29 nodes) |  |
| 187 | swipe | **PASS** | swipe |  |
| 188 | sleep | **PASS** | slept 900ms |  |
| 189 | dump | **PASS** | ui/morning_36.xml (29 nodes) |  |
| 190 | swipe | **PASS** | swipe |  |
| 191 | sleep | **PASS** | slept 900ms |  |
| 192 | dump | **PASS** | ui/morning_37.xml (29 nodes) |  |
| 193 | swipe | **PASS** | swipe |  |
| 194 | sleep | **PASS** | slept 900ms |  |
| 195 | dump | **PASS** | ui/morning_38.xml (29 nodes) |  |
| 196 | swipe | **PASS** | swipe |  |
| 197 | sleep | **PASS** | slept 900ms |  |
| 198 | dump | **PASS** | ui/morning_39.xml (29 nodes) |  |
| 199 | swipe | **PASS** | swipe |  |
| 200 | sleep | **PASS** | slept 900ms |  |
| 201 | dump | **PASS** | ui/morning_40.xml (29 nodes) |  |
| 202 | swipe | **PASS** | swipe |  |
| 203 | sleep | **PASS** | slept 900ms |  |
| 204 | dump | **PASS** | ui/morning_41.xml (29 nodes) |  |
| 205 | swipe | **PASS** | swipe |  |
| 206 | sleep | **PASS** | slept 900ms |  |
| 207 | dump | **PASS** | ui/morning_42.xml (29 nodes) |  |
| 208 | swipe | **PASS** | swipe |  |
| 209 | sleep | **PASS** | slept 900ms |  |
| 210 | dump | **PASS** | ui/morning_43.xml (29 nodes) |  |
| 211 | swipe | **PASS** | swipe |  |
| 212 | sleep | **PASS** | slept 900ms |  |
| 213 | dump | **PASS** | ui/morning_44.xml (29 nodes) |  |
| 214 | swipe | **PASS** | swipe |  |
| 215 | sleep | **PASS** | slept 900ms |  |
| 216 | dump | **PASS** | ui/morning_45.xml (29 nodes) |  |
| 217 | swipe | **PASS** | swipe |  |
| 218 | sleep | **PASS** | slept 900ms |  |
| 219 | dump | **PASS** | ui/morning_46.xml (32 nodes) |  |
| 220 | swipe | **PASS** | swipe |  |
| 221 | sleep | **PASS** | slept 900ms |  |
| 222 | dump | **PASS** | ui/morning_47.xml (32 nodes) |  |
| 223 | swipe | **PASS** | swipe |  |
| 224 | sleep | **PASS** | slept 900ms |  |
| 225 | dump | **PASS** | ui/morning_48.xml (31 nodes) |  |
| 226 | swipe | **PASS** | swipe |  |
| 227 | sleep | **PASS** | slept 900ms |  |
| 228 | dump | **PASS** | ui/morning_49.xml (30 nodes) |  |
| 229 | swipe | **PASS** | swipe |  |
| 230 | sleep | **PASS** | slept 900ms |  |
| 231 | dump | **PASS** | ui/morning_50.xml (29 nodes) |  |
| 232 | swipe | **PASS** | swipe |  |
| 233 | sleep | **PASS** | slept 900ms |  |
| 234 | dump | **PASS** | ui/morning_51.xml (32 nodes) |  |
| 235 | swipe | **PASS** | swipe |  |
| 236 | sleep | **PASS** | slept 900ms |  |
| 237 | dump | **PASS** | ui/morning_52.xml (29 nodes) |  |
| 238 | swipe | **PASS** | swipe |  |
| 239 | sleep | **PASS** | slept 900ms |  |
| 240 | dump | **PASS** | ui/morning_53.xml (32 nodes) |  |
| 241 | swipe | **PASS** | swipe |  |
| 242 | sleep | **PASS** | slept 900ms |  |
| 243 | dump | **PASS** | ui/morning_54.xml (29 nodes) |  |
| 244 | swipe | **PASS** | swipe |  |
| 245 | sleep | **PASS** | slept 900ms |  |
| 246 | dump | **PASS** | ui/morning_55.xml (32 nodes) |  |
| 247 | swipe | **PASS** | swipe |  |
| 248 | sleep | **PASS** | slept 900ms |  |
| 249 | dump | **PASS** | ui/morning_56.xml (29 nodes) |  |
| 250 | swipe | **PASS** | swipe |  |
| 251 | sleep | **PASS** | slept 900ms |  |
| 252 | dump | **PASS** | ui/morning_57.xml (28 nodes) |  |
| 253 | swipe | **PASS** | swipe |  |
| 254 | sleep | **PASS** | slept 900ms |  |
| 255 | dump | **PASS** | ui/morning_58.xml (26 nodes) |  |
| 256 | swipe | **PASS** | swipe |  |
| 257 | sleep | **PASS** | slept 900ms |  |
| 258 | dump | **PASS** | ui/morning_59.xml (28 nodes) |  |
| 259 | swipe | **PASS** | swipe |  |
| 260 | sleep | **PASS** | slept 900ms |  |
| 261 | dump | **PASS** | ui/morning_60.xml (28 nodes) |  |
| 262 | swipe | **PASS** | swipe |  |
| 263 | sleep | **PASS** | slept 900ms |  |
| 264 | dump | **PASS** | ui/morning_61.xml (28 nodes) |  |
| 265 | swipe | **PASS** | swipe |  |
| 266 | sleep | **PASS** | slept 900ms |  |
| 267 | dump | **PASS** | ui/morning_62.xml (28 nodes) |  |
| 268 | swipe | **PASS** | swipe |  |
| 269 | sleep | **PASS** | slept 900ms |  |
| 270 | dump | **PASS** | ui/morning_63.xml (28 nodes) |  |
| 271 | swipe | **PASS** | swipe |  |
| 272 | sleep | **PASS** | slept 900ms |  |
| 273 | dump | **PASS** | ui/morning_64.xml (28 nodes) |  |
| 274 | swipe | **PASS** | swipe |  |
| 275 | sleep | **PASS** | slept 900ms |  |
| 276 | dump | **PASS** | ui/morning_65.xml (28 nodes) |  |
| 277 | swipe | **PASS** | swipe |  |
| 278 | sleep | **PASS** | slept 900ms |  |
| 279 | dump | **PASS** | ui/morning_66.xml (28 nodes) |  |
| 280 | swipe | **PASS** | swipe |  |
| 281 | sleep | **PASS** | slept 900ms |  |
| 282 | dump | **PASS** | ui/morning_67.xml (28 nodes) |  |
| 283 | swipe | **PASS** | swipe |  |
| 284 | sleep | **PASS** | slept 900ms |  |
| 285 | dump | **PASS** | ui/morning_68.xml (28 nodes) |  |
| 286 | swipe | **PASS** | swipe |  |
| 287 | sleep | **PASS** | slept 900ms |  |
| 288 | dump | **PASS** | ui/morning_69.xml (28 nodes) |  |
| 289 | swipe | **PASS** | swipe |  |
| 290 | back | **PASS** | back |  |
| 291 | sleep | **PASS** | slept 1800ms |  |
| 292 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 293 | sleep | **PASS** | slept 500ms |  |
| 294 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 295 | sleep | **PASS** | slept 500ms |  |
| 296 | tap_text | **PASS** | tap 'أذكار المساء' @ (191,306) |  |
| 297 | sleep | **PASS** | slept 2500ms |  |
| 298 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 299 | sleep | **PASS** | slept 1200ms |  |
| 300 | sleep | **PASS** | slept 900ms |  |
| 301 | dump | **PASS** | ui/evening_00.xml (28 nodes) |  |
| 302 | swipe | **PASS** | swipe |  |
| 303 | sleep | **PASS** | slept 900ms |  |
| 304 | dump | **PASS** | ui/evening_01.xml (26 nodes) |  |
| 305 | swipe | **PASS** | swipe |  |
| 306 | sleep | **PASS** | slept 900ms |  |
| 307 | dump | **PASS** | ui/evening_02.xml (26 nodes) |  |
| 308 | swipe | **PASS** | swipe |  |
| 309 | sleep | **PASS** | slept 900ms |  |
| 310 | dump | **PASS** | ui/evening_03.xml (26 nodes) |  |
| 311 | swipe | **PASS** | swipe |  |
| 312 | sleep | **PASS** | slept 900ms |  |
| 313 | dump | **PASS** | ui/evening_04.xml (26 nodes) |  |
| 314 | swipe | **PASS** | swipe |  |
| 315 | sleep | **PASS** | slept 900ms |  |
| 316 | dump | **PASS** | ui/evening_05.xml (26 nodes) |  |
| 317 | swipe | **PASS** | swipe |  |
| 318 | sleep | **PASS** | slept 900ms |  |
| 319 | dump | **PASS** | ui/evening_06.xml (29 nodes) |  |
| 320 | swipe | **PASS** | swipe |  |
| 321 | sleep | **PASS** | slept 900ms |  |
| 322 | dump | **PASS** | ui/evening_07.xml (29 nodes) |  |
| 323 | swipe | **PASS** | swipe |  |
| 324 | sleep | **PASS** | slept 900ms |  |
| 325 | dump | **PASS** | ui/evening_08.xml (29 nodes) |  |
| 326 | swipe | **PASS** | swipe |  |
| 327 | sleep | **PASS** | slept 900ms |  |
| 328 | dump | **PASS** | ui/evening_09.xml (29 nodes) |  |
| 329 | swipe | **PASS** | swipe |  |
| 330 | sleep | **PASS** | slept 900ms |  |
| 331 | dump | **PASS** | ui/evening_10.xml (28 nodes) |  |
| 332 | swipe | **PASS** | swipe |  |
| 333 | sleep | **PASS** | slept 900ms |  |
| 334 | dump | **PASS** | ui/evening_11.xml (29 nodes) |  |
| 335 | swipe | **PASS** | swipe |  |
| 336 | sleep | **PASS** | slept 900ms |  |
| 337 | dump | **PASS** | ui/evening_12.xml (29 nodes) |  |
| 338 | swipe | **PASS** | swipe |  |
| 339 | sleep | **PASS** | slept 900ms |  |
| 340 | dump | **PASS** | ui/evening_13.xml (26 nodes) |  |
| 341 | swipe | **PASS** | swipe |  |
| 342 | sleep | **PASS** | slept 900ms |  |
| 343 | dump | **PASS** | ui/evening_14.xml (29 nodes) |  |
| 344 | swipe | **PASS** | swipe |  |
| 345 | sleep | **PASS** | slept 900ms |  |
| 346 | dump | **PASS** | ui/evening_15.xml (28 nodes) |  |
| 347 | swipe | **PASS** | swipe |  |
| 348 | sleep | **PASS** | slept 900ms |  |
| 349 | dump | **PASS** | ui/evening_16.xml (26 nodes) |  |
| 350 | swipe | **PASS** | swipe |  |
| 351 | sleep | **PASS** | slept 900ms |  |
| 352 | dump | **PASS** | ui/evening_17.xml (29 nodes) |  |
| 353 | swipe | **PASS** | swipe |  |
| 354 | sleep | **PASS** | slept 900ms |  |
| 355 | dump | **PASS** | ui/evening_18.xml (29 nodes) |  |
| 356 | swipe | **PASS** | swipe |  |
| 357 | sleep | **PASS** | slept 900ms |  |
| 358 | dump | **PASS** | ui/evening_19.xml (29 nodes) |  |
| 359 | swipe | **PASS** | swipe |  |
| 360 | sleep | **PASS** | slept 900ms |  |
| 361 | dump | **PASS** | ui/evening_20.xml (29 nodes) |  |
| 362 | swipe | **PASS** | swipe |  |
| 363 | sleep | **PASS** | slept 900ms |  |
| 364 | dump | **PASS** | ui/evening_21.xml (31 nodes) |  |
| 365 | swipe | **PASS** | swipe |  |
| 366 | sleep | **PASS** | slept 900ms |  |
| 367 | dump | **PASS** | ui/evening_22.xml (29 nodes) |  |
| 368 | swipe | **PASS** | swipe |  |
| 369 | sleep | **PASS** | slept 900ms |  |
| 370 | dump | **PASS** | ui/evening_23.xml (31 nodes) |  |
| 371 | swipe | **PASS** | swipe |  |
| 372 | sleep | **PASS** | slept 900ms |  |
| 373 | dump | **PASS** | ui/evening_24.xml (29 nodes) |  |
| 374 | swipe | **PASS** | swipe |  |
| 375 | sleep | **PASS** | slept 900ms |  |
| 376 | dump | **PASS** | ui/evening_25.xml (32 nodes) |  |
| 377 | swipe | **PASS** | swipe |  |
| 378 | sleep | **PASS** | slept 900ms |  |
| 379 | dump | **PASS** | ui/evening_26.xml (29 nodes) |  |
| 380 | swipe | **PASS** | swipe |  |
| 381 | sleep | **PASS** | slept 900ms |  |
| 382 | dump | **PASS** | ui/evening_27.xml (32 nodes) |  |
| 383 | swipe | **PASS** | swipe |  |
| 384 | sleep | **PASS** | slept 900ms |  |
| 385 | dump | **PASS** | ui/evening_28.xml (29 nodes) |  |
| 386 | swipe | **PASS** | swipe |  |
| 387 | sleep | **PASS** | slept 900ms |  |
| 388 | dump | **PASS** | ui/evening_29.xml (31 nodes) |  |
| 389 | swipe | **PASS** | swipe |  |
| 390 | sleep | **PASS** | slept 900ms |  |
| 391 | dump | **PASS** | ui/evening_30.xml (29 nodes) |  |
| 392 | swipe | **PASS** | swipe |  |
| 393 | sleep | **PASS** | slept 900ms |  |
| 394 | dump | **PASS** | ui/evening_31.xml (31 nodes) |  |
| 395 | swipe | **PASS** | swipe |  |
| 396 | sleep | **PASS** | slept 900ms |  |
| 397 | dump | **PASS** | ui/evening_32.xml (29 nodes) |  |
| 398 | swipe | **PASS** | swipe |  |
| 399 | sleep | **PASS** | slept 900ms |  |
| 400 | dump | **PASS** | ui/evening_33.xml (29 nodes) |  |
| 401 | swipe | **PASS** | swipe |  |
| 402 | sleep | **PASS** | slept 900ms |  |
| 403 | dump | **PASS** | ui/evening_34.xml (29 nodes) |  |
| 404 | swipe | **PASS** | swipe |  |
| 405 | sleep | **PASS** | slept 900ms |  |
| 406 | dump | **PASS** | ui/evening_35.xml (31 nodes) |  |
| 407 | swipe | **PASS** | swipe |  |
| 408 | sleep | **PASS** | slept 900ms |  |
| 409 | dump | **PASS** | ui/evening_36.xml (30 nodes) |  |
| 410 | swipe | **PASS** | swipe |  |
| 411 | sleep | **PASS** | slept 900ms |  |
| 412 | dump | **PASS** | ui/evening_37.xml (29 nodes) |  |
| 413 | swipe | **PASS** | swipe |  |
| 414 | sleep | **PASS** | slept 900ms |  |
| 415 | dump | **PASS** | ui/evening_38.xml (29 nodes) |  |
| 416 | swipe | **PASS** | swipe |  |
| 417 | sleep | **PASS** | slept 900ms |  |
| 418 | dump | **PASS** | ui/evening_39.xml (26 nodes) |  |
| 419 | swipe | **PASS** | swipe |  |
| 420 | sleep | **PASS** | slept 900ms |  |
| 421 | dump | **PASS** | ui/evening_40.xml (29 nodes) |  |
| 422 | swipe | **PASS** | swipe |  |
| 423 | sleep | **PASS** | slept 900ms |  |
| 424 | dump | **PASS** | ui/evening_41.xml (27 nodes) |  |
| 425 | swipe | **PASS** | swipe |  |
| 426 | sleep | **PASS** | slept 900ms |  |
| 427 | dump | **PASS** | ui/evening_42.xml (29 nodes) |  |
| 428 | swipe | **PASS** | swipe |  |
| 429 | sleep | **PASS** | slept 900ms |  |
| 430 | dump | **PASS** | ui/evening_43.xml (29 nodes) |  |
| 431 | swipe | **PASS** | swipe |  |
| 432 | sleep | **PASS** | slept 900ms |  |
| 433 | dump | **PASS** | ui/evening_44.xml (29 nodes) |  |
| 434 | swipe | **PASS** | swipe |  |
| 435 | sleep | **PASS** | slept 900ms |  |
| 436 | dump | **PASS** | ui/evening_45.xml (29 nodes) |  |
| 437 | swipe | **PASS** | swipe |  |
| 438 | sleep | **PASS** | slept 900ms |  |
| 439 | dump | **PASS** | ui/evening_46.xml (26 nodes) |  |
| 440 | swipe | **PASS** | swipe |  |
| 441 | sleep | **PASS** | slept 900ms |  |
| 442 | dump | **PASS** | ui/evening_47.xml (29 nodes) |  |
| 443 | swipe | **PASS** | swipe |  |
| 444 | sleep | **PASS** | slept 900ms |  |
| 445 | dump | **PASS** | ui/evening_48.xml (31 nodes) |  |
| 446 | swipe | **PASS** | swipe |  |
| 447 | sleep | **PASS** | slept 900ms |  |
| 448 | dump | **PASS** | ui/evening_49.xml (29 nodes) |  |
| 449 | swipe | **PASS** | swipe |  |
| 450 | sleep | **PASS** | slept 900ms |  |
| 451 | dump | **PASS** | ui/evening_50.xml (32 nodes) |  |
| 452 | swipe | **PASS** | swipe |  |
| 453 | sleep | **PASS** | slept 900ms |  |
| 454 | dump | **PASS** | ui/evening_51.xml (29 nodes) |  |
| 455 | swipe | **PASS** | swipe |  |
| 456 | sleep | **PASS** | slept 900ms |  |
| 457 | dump | **PASS** | ui/evening_52.xml (32 nodes) |  |
| 458 | swipe | **PASS** | swipe |  |
| 459 | sleep | **PASS** | slept 900ms |  |
| 460 | dump | **PASS** | ui/evening_53.xml (29 nodes) |  |
| 461 | swipe | **PASS** | swipe |  |
| 462 | sleep | **PASS** | slept 900ms |  |
| 463 | dump | **PASS** | ui/evening_54.xml (31 nodes) |  |
| 464 | swipe | **PASS** | swipe |  |
| 465 | sleep | **PASS** | slept 900ms |  |
| 466 | dump | **PASS** | ui/evening_55.xml (30 nodes) |  |
| 467 | swipe | **PASS** | swipe |  |
| 468 | sleep | **PASS** | slept 900ms |  |
| 469 | dump | **PASS** | ui/evening_56.xml (29 nodes) |  |
| 470 | swipe | **PASS** | swipe |  |
| 471 | sleep | **PASS** | slept 900ms |  |
| 472 | dump | **PASS** | ui/evening_57.xml (32 nodes) |  |
| 473 | swipe | **PASS** | swipe |  |
| 474 | sleep | **PASS** | slept 900ms |  |
| 475 | dump | **PASS** | ui/evening_58.xml (31 nodes) |  |
| 476 | swipe | **PASS** | swipe |  |
| 477 | sleep | **PASS** | slept 900ms |  |
| 478 | dump | **PASS** | ui/evening_59.xml (32 nodes) |  |
| 479 | swipe | **PASS** | swipe |  |
| 480 | sleep | **PASS** | slept 900ms |  |
| 481 | dump | **PASS** | ui/evening_60.xml (29 nodes) |  |
| 482 | swipe | **PASS** | swipe |  |
| 483 | sleep | **PASS** | slept 900ms |  |
| 484 | dump | **PASS** | ui/evening_61.xml (29 nodes) |  |
| 485 | swipe | **PASS** | swipe |  |
| 486 | sleep | **PASS** | slept 900ms |  |
| 487 | dump | **PASS** | ui/evening_62.xml (26 nodes) |  |
| 488 | swipe | **PASS** | swipe |  |
| 489 | sleep | **PASS** | slept 900ms |  |
| 490 | dump | **PASS** | ui/evening_63.xml (29 nodes) |  |
| 491 | swipe | **PASS** | swipe |  |
| 492 | sleep | **PASS** | slept 900ms |  |
| 493 | dump | **PASS** | ui/evening_64.xml (28 nodes) |  |
| 494 | swipe | **PASS** | swipe |  |
| 495 | sleep | **PASS** | slept 900ms |  |
| 496 | dump | **PASS** | ui/evening_65.xml (28 nodes) |  |
| 497 | swipe | **PASS** | swipe |  |
| 498 | sleep | **PASS** | slept 900ms |  |
| 499 | dump | **PASS** | ui/evening_66.xml (28 nodes) |  |
| 500 | swipe | **PASS** | swipe |  |
| 501 | sleep | **PASS** | slept 900ms |  |
| 502 | dump | **PASS** | ui/evening_67.xml (28 nodes) |  |
| 503 | swipe | **PASS** | swipe |  |
| 504 | sleep | **PASS** | slept 900ms |  |
| 505 | dump | **PASS** | ui/evening_68.xml (28 nodes) |  |
| 506 | swipe | **PASS** | swipe |  |
| 507 | sleep | **PASS** | slept 900ms |  |
| 508 | dump | **PASS** | ui/evening_69.xml (28 nodes) |  |
| 509 | swipe | **PASS** | swipe |  |
| 510 | sleep | **PASS** | slept 900ms |  |
| 511 | dump | **PASS** | ui/evening_70.xml (28 nodes) |  |
| 512 | swipe | **PASS** | swipe |  |
| 513 | sleep | **PASS** | slept 900ms |  |
| 514 | dump | **PASS** | ui/evening_71.xml (28 nodes) |  |
| 515 | swipe | **PASS** | swipe |  |
| 516 | back | **PASS** | back |  |
| 517 | sleep | **PASS** | slept 1800ms |  |
| 518 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 519 | sleep | **PASS** | slept 500ms |  |
| 520 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 521 | sleep | **PASS** | slept 500ms |  |
| 522 | tap_text | **PASS** | tap 'أذكار الاستيقاظ' @ (191,770) |  |
| 523 | sleep | **PASS** | slept 2500ms |  |
| 524 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 525 | sleep | **PASS** | slept 1200ms |  |
| 526 | sleep | **PASS** | slept 900ms |  |
| 527 | dump | **PASS** | ui/wakeup_00.xml (31 nodes) |  |
| 528 | swipe | **PASS** | swipe |  |
| 529 | sleep | **PASS** | slept 900ms |  |
| 530 | dump | **PASS** | ui/wakeup_01.xml (29 nodes) |  |
| 531 | swipe | **PASS** | swipe |  |
| 532 | sleep | **PASS** | slept 900ms |  |
| 533 | dump | **PASS** | ui/wakeup_02.xml (30 nodes) |  |
| 534 | swipe | **PASS** | swipe |  |
| 535 | sleep | **PASS** | slept 900ms |  |
| 536 | dump | **PASS** | ui/wakeup_03.xml (28 nodes) |  |
| 537 | swipe | **PASS** | swipe |  |
| 538 | sleep | **PASS** | slept 900ms |  |
| 539 | dump | **PASS** | ui/wakeup_04.xml (28 nodes) |  |
| 540 | swipe | **PASS** | swipe |  |
| 541 | sleep | **PASS** | slept 900ms |  |
| 542 | dump | **PASS** | ui/wakeup_05.xml (28 nodes) |  |
| 543 | swipe | **PASS** | swipe |  |
| 544 | sleep | **PASS** | slept 900ms |  |
| 545 | dump | **PASS** | ui/wakeup_06.xml (28 nodes) |  |
| 546 | swipe | **PASS** | swipe |  |
| 547 | sleep | **PASS** | slept 900ms |  |
| 548 | dump | **PASS** | ui/wakeup_07.xml (28 nodes) |  |
| 549 | swipe | **PASS** | swipe |  |
| 550 | sleep | **PASS** | slept 900ms |  |
| 551 | dump | **PASS** | ui/wakeup_08.xml (28 nodes) |  |
| 552 | swipe | **PASS** | swipe |  |
| 553 | sleep | **PASS** | slept 900ms |  |
| 554 | dump | **PASS** | ui/wakeup_09.xml (28 nodes) |  |
| 555 | swipe | **PASS** | swipe |  |
| 556 | assert_no_crash | **PASS** | no crash ✓ |  |
| 557 | logcat_mark | **PASS** | logcat/final.txt |  |
