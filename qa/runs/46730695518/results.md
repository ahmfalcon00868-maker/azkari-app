# QA run

run_id: 46730695518
request: manual
scenario: r18v-layout-probe-settled
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: PASS** — steps 468 · pass 468 · fail 0 · blocked 0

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
| 27 | sleep | **PASS** | slept 1200ms |  |
| 28 | dump | **PASS** | ui/sleep_00.xml (28 nodes) |  |
| 29 | swipe | **PASS** | swipe |  |
| 30 | sleep | **PASS** | slept 1200ms |  |
| 31 | dump | **PASS** | ui/sleep_01.xml (26 nodes) |  |
| 32 | swipe | **PASS** | swipe |  |
| 33 | sleep | **PASS** | slept 1200ms |  |
| 34 | dump | **PASS** | ui/sleep_02.xml (29 nodes) |  |
| 35 | swipe | **PASS** | swipe |  |
| 36 | sleep | **PASS** | slept 1200ms |  |
| 37 | dump | **PASS** | ui/sleep_03.xml (26 nodes) |  |
| 38 | swipe | **PASS** | swipe |  |
| 39 | sleep | **PASS** | slept 1200ms |  |
| 40 | dump | **PASS** | ui/sleep_04.xml (29 nodes) |  |
| 41 | swipe | **PASS** | swipe |  |
| 42 | sleep | **PASS** | slept 1200ms |  |
| 43 | dump | **PASS** | ui/sleep_05.xml (32 nodes) |  |
| 44 | swipe | **PASS** | swipe |  |
| 45 | sleep | **PASS** | slept 1200ms |  |
| 46 | dump | **PASS** | ui/sleep_06.xml (32 nodes) |  |
| 47 | swipe | **PASS** | swipe |  |
| 48 | sleep | **PASS** | slept 1200ms |  |
| 49 | dump | **PASS** | ui/sleep_07.xml (32 nodes) |  |
| 50 | swipe | **PASS** | swipe |  |
| 51 | sleep | **PASS** | slept 1200ms |  |
| 52 | dump | **PASS** | ui/sleep_08.xml (29 nodes) |  |
| 53 | swipe | **PASS** | swipe |  |
| 54 | sleep | **PASS** | slept 1200ms |  |
| 55 | dump | **PASS** | ui/sleep_09.xml (30 nodes) |  |
| 56 | swipe | **PASS** | swipe |  |
| 57 | sleep | **PASS** | slept 1200ms |  |
| 58 | dump | **PASS** | ui/sleep_10.xml (28 nodes) |  |
| 59 | swipe | **PASS** | swipe |  |
| 60 | sleep | **PASS** | slept 1200ms |  |
| 61 | dump | **PASS** | ui/sleep_11.xml (28 nodes) |  |
| 62 | swipe | **PASS** | swipe |  |
| 63 | sleep | **PASS** | slept 1200ms |  |
| 64 | dump | **PASS** | ui/sleep_12.xml (28 nodes) |  |
| 65 | swipe | **PASS** | swipe |  |
| 66 | sleep | **PASS** | slept 1200ms |  |
| 67 | dump | **PASS** | ui/sleep_13.xml (28 nodes) |  |
| 68 | swipe | **PASS** | swipe |  |
| 69 | back | **PASS** | back |  |
| 70 | sleep | **PASS** | slept 1500ms |  |
| 71 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 72 | sleep | **PASS** | slept 400ms |  |
| 73 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 74 | sleep | **PASS** | slept 400ms |  |
| 75 | tap_text | **PASS** | tap 'أذكار الصباح' @ (529,306) |  |
| 76 | sleep | **PASS** | slept 2500ms |  |
| 77 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 78 | sleep | **PASS** | slept 800ms |  |
| 79 | sleep | **PASS** | slept 1200ms |  |
| 80 | dump | **PASS** | ui/morning_00.xml (28 nodes) |  |
| 81 | swipe | **PASS** | swipe |  |
| 82 | sleep | **PASS** | slept 1200ms |  |
| 83 | dump | **PASS** | ui/morning_01.xml (26 nodes) |  |
| 84 | swipe | **PASS** | swipe |  |
| 85 | sleep | **PASS** | slept 1200ms |  |
| 86 | dump | **PASS** | ui/morning_02.xml (29 nodes) |  |
| 87 | swipe | **PASS** | swipe |  |
| 88 | sleep | **PASS** | slept 1200ms |  |
| 89 | dump | **PASS** | ui/morning_03.xml (28 nodes) |  |
| 90 | swipe | **PASS** | swipe |  |
| 91 | sleep | **PASS** | slept 1200ms |  |
| 92 | dump | **PASS** | ui/morning_04.xml (29 nodes) |  |
| 93 | swipe | **PASS** | swipe |  |
| 94 | sleep | **PASS** | slept 1200ms |  |
| 95 | dump | **PASS** | ui/morning_05.xml (28 nodes) |  |
| 96 | swipe | **PASS** | swipe |  |
| 97 | sleep | **PASS** | slept 1200ms |  |
| 98 | dump | **PASS** | ui/morning_06.xml (29 nodes) |  |
| 99 | swipe | **PASS** | swipe |  |
| 100 | sleep | **PASS** | slept 1200ms |  |
| 101 | dump | **PASS** | ui/morning_07.xml (28 nodes) |  |
| 102 | swipe | **PASS** | swipe |  |
| 103 | sleep | **PASS** | slept 1200ms |  |
| 104 | dump | **PASS** | ui/morning_08.xml (26 nodes) |  |
| 105 | swipe | **PASS** | swipe |  |
| 106 | sleep | **PASS** | slept 1200ms |  |
| 107 | dump | **PASS** | ui/morning_09.xml (28 nodes) |  |
| 108 | swipe | **PASS** | swipe |  |
| 109 | sleep | **PASS** | slept 1200ms |  |
| 110 | dump | **PASS** | ui/morning_10.xml (26 nodes) |  |
| 111 | swipe | **PASS** | swipe |  |
| 112 | sleep | **PASS** | slept 1200ms |  |
| 113 | dump | **PASS** | ui/morning_11.xml (29 nodes) |  |
| 114 | swipe | **PASS** | swipe |  |
| 115 | sleep | **PASS** | slept 1200ms |  |
| 116 | dump | **PASS** | ui/morning_12.xml (28 nodes) |  |
| 117 | swipe | **PASS** | swipe |  |
| 118 | sleep | **PASS** | slept 1200ms |  |
| 119 | dump | **PASS** | ui/morning_13.xml (29 nodes) |  |
| 120 | swipe | **PASS** | swipe |  |
| 121 | sleep | **PASS** | slept 1200ms |  |
| 122 | dump | **PASS** | ui/morning_14.xml (29 nodes) |  |
| 123 | swipe | **PASS** | swipe |  |
| 124 | sleep | **PASS** | slept 1200ms |  |
| 125 | dump | **PASS** | ui/morning_15.xml (29 nodes) |  |
| 126 | swipe | **PASS** | swipe |  |
| 127 | sleep | **PASS** | slept 1200ms |  |
| 128 | dump | **PASS** | ui/morning_16.xml (29 nodes) |  |
| 129 | swipe | **PASS** | swipe |  |
| 130 | sleep | **PASS** | slept 1200ms |  |
| 131 | dump | **PASS** | ui/morning_17.xml (32 nodes) |  |
| 132 | swipe | **PASS** | swipe |  |
| 133 | sleep | **PASS** | slept 1200ms |  |
| 134 | dump | **PASS** | ui/morning_18.xml (29 nodes) |  |
| 135 | swipe | **PASS** | swipe |  |
| 136 | sleep | **PASS** | slept 1200ms |  |
| 137 | dump | **PASS** | ui/morning_19.xml (31 nodes) |  |
| 138 | swipe | **PASS** | swipe |  |
| 139 | sleep | **PASS** | slept 1200ms |  |
| 140 | dump | **PASS** | ui/morning_20.xml (32 nodes) |  |
| 141 | swipe | **PASS** | swipe |  |
| 142 | sleep | **PASS** | slept 1200ms |  |
| 143 | dump | **PASS** | ui/morning_21.xml (29 nodes) |  |
| 144 | swipe | **PASS** | swipe |  |
| 145 | sleep | **PASS** | slept 1200ms |  |
| 146 | dump | **PASS** | ui/morning_22.xml (32 nodes) |  |
| 147 | swipe | **PASS** | swipe |  |
| 148 | sleep | **PASS** | slept 1200ms |  |
| 149 | dump | **PASS** | ui/morning_23.xml (29 nodes) |  |
| 150 | swipe | **PASS** | swipe |  |
| 151 | sleep | **PASS** | slept 1200ms |  |
| 152 | dump | **PASS** | ui/morning_24.xml (29 nodes) |  |
| 153 | swipe | **PASS** | swipe |  |
| 154 | sleep | **PASS** | slept 1200ms |  |
| 155 | dump | **PASS** | ui/morning_25.xml (32 nodes) |  |
| 156 | swipe | **PASS** | swipe |  |
| 157 | sleep | **PASS** | slept 1200ms |  |
| 158 | dump | **PASS** | ui/morning_26.xml (29 nodes) |  |
| 159 | swipe | **PASS** | swipe |  |
| 160 | sleep | **PASS** | slept 1200ms |  |
| 161 | dump | **PASS** | ui/morning_27.xml (31 nodes) |  |
| 162 | swipe | **PASS** | swipe |  |
| 163 | sleep | **PASS** | slept 1200ms |  |
| 164 | dump | **PASS** | ui/morning_28.xml (29 nodes) |  |
| 165 | swipe | **PASS** | swipe |  |
| 166 | sleep | **PASS** | slept 1200ms |  |
| 167 | dump | **PASS** | ui/morning_29.xml (26 nodes) |  |
| 168 | swipe | **PASS** | swipe |  |
| 169 | sleep | **PASS** | slept 1200ms |  |
| 170 | dump | **PASS** | ui/morning_30.xml (29 nodes) |  |
| 171 | swipe | **PASS** | swipe |  |
| 172 | sleep | **PASS** | slept 1200ms |  |
| 173 | dump | **PASS** | ui/morning_31.xml (29 nodes) |  |
| 174 | swipe | **PASS** | swipe |  |
| 175 | sleep | **PASS** | slept 1200ms |  |
| 176 | dump | **PASS** | ui/morning_32.xml (29 nodes) |  |
| 177 | swipe | **PASS** | swipe |  |
| 178 | sleep | **PASS** | slept 1200ms |  |
| 179 | dump | **PASS** | ui/morning_33.xml (29 nodes) |  |
| 180 | swipe | **PASS** | swipe |  |
| 181 | sleep | **PASS** | slept 1200ms |  |
| 182 | dump | **PASS** | ui/morning_34.xml (29 nodes) |  |
| 183 | swipe | **PASS** | swipe |  |
| 184 | sleep | **PASS** | slept 1200ms |  |
| 185 | dump | **PASS** | ui/morning_35.xml (29 nodes) |  |
| 186 | swipe | **PASS** | swipe |  |
| 187 | sleep | **PASS** | slept 1200ms |  |
| 188 | dump | **PASS** | ui/morning_36.xml (29 nodes) |  |
| 189 | swipe | **PASS** | swipe |  |
| 190 | sleep | **PASS** | slept 1200ms |  |
| 191 | dump | **PASS** | ui/morning_37.xml (29 nodes) |  |
| 192 | swipe | **PASS** | swipe |  |
| 193 | sleep | **PASS** | slept 1200ms |  |
| 194 | dump | **PASS** | ui/morning_38.xml (31 nodes) |  |
| 195 | swipe | **PASS** | swipe |  |
| 196 | sleep | **PASS** | slept 1200ms |  |
| 197 | dump | **PASS** | ui/morning_39.xml (30 nodes) |  |
| 198 | swipe | **PASS** | swipe |  |
| 199 | sleep | **PASS** | slept 1200ms |  |
| 200 | dump | **PASS** | ui/morning_40.xml (29 nodes) |  |
| 201 | swipe | **PASS** | swipe |  |
| 202 | sleep | **PASS** | slept 1200ms |  |
| 203 | dump | **PASS** | ui/morning_41.xml (29 nodes) |  |
| 204 | swipe | **PASS** | swipe |  |
| 205 | sleep | **PASS** | slept 1200ms |  |
| 206 | dump | **PASS** | ui/morning_42.xml (32 nodes) |  |
| 207 | swipe | **PASS** | swipe |  |
| 208 | sleep | **PASS** | slept 1200ms |  |
| 209 | dump | **PASS** | ui/morning_43.xml (32 nodes) |  |
| 210 | swipe | **PASS** | swipe |  |
| 211 | sleep | **PASS** | slept 1200ms |  |
| 212 | dump | **PASS** | ui/morning_44.xml (29 nodes) |  |
| 213 | swipe | **PASS** | swipe |  |
| 214 | sleep | **PASS** | slept 1200ms |  |
| 215 | dump | **PASS** | ui/morning_45.xml (28 nodes) |  |
| 216 | swipe | **PASS** | swipe |  |
| 217 | sleep | **PASS** | slept 1200ms |  |
| 218 | dump | **PASS** | ui/morning_46.xml (28 nodes) |  |
| 219 | swipe | **PASS** | swipe |  |
| 220 | sleep | **PASS** | slept 1200ms |  |
| 221 | dump | **PASS** | ui/morning_47.xml (28 nodes) |  |
| 222 | swipe | **PASS** | swipe |  |
| 223 | sleep | **PASS** | slept 1200ms |  |
| 224 | dump | **PASS** | ui/morning_48.xml (28 nodes) |  |
| 225 | swipe | **PASS** | swipe |  |
| 226 | sleep | **PASS** | slept 1200ms |  |
| 227 | dump | **PASS** | ui/morning_49.xml (28 nodes) |  |
| 228 | swipe | **PASS** | swipe |  |
| 229 | sleep | **PASS** | slept 1200ms |  |
| 230 | dump | **PASS** | ui/morning_50.xml (28 nodes) |  |
| 231 | swipe | **PASS** | swipe |  |
| 232 | sleep | **PASS** | slept 1200ms |  |
| 233 | dump | **PASS** | ui/morning_51.xml (28 nodes) |  |
| 234 | swipe | **PASS** | swipe |  |
| 235 | sleep | **PASS** | slept 1200ms |  |
| 236 | dump | **PASS** | ui/morning_52.xml (28 nodes) |  |
| 237 | swipe | **PASS** | swipe |  |
| 238 | sleep | **PASS** | slept 1200ms |  |
| 239 | dump | **PASS** | ui/morning_53.xml (28 nodes) |  |
| 240 | swipe | **PASS** | swipe |  |
| 241 | sleep | **PASS** | slept 1200ms |  |
| 242 | dump | **PASS** | ui/morning_54.xml (28 nodes) |  |
| 243 | swipe | **PASS** | swipe |  |
| 244 | sleep | **PASS** | slept 1200ms |  |
| 245 | dump | **PASS** | ui/morning_55.xml (28 nodes) |  |
| 246 | swipe | **PASS** | swipe |  |
| 247 | sleep | **PASS** | slept 1200ms |  |
| 248 | dump | **PASS** | ui/morning_56.xml (28 nodes) |  |
| 249 | swipe | **PASS** | swipe |  |
| 250 | sleep | **PASS** | slept 1200ms |  |
| 251 | dump | **PASS** | ui/morning_57.xml (28 nodes) |  |
| 252 | swipe | **PASS** | swipe |  |
| 253 | sleep | **PASS** | slept 1200ms |  |
| 254 | dump | **PASS** | ui/morning_58.xml (28 nodes) |  |
| 255 | swipe | **PASS** | swipe |  |
| 256 | sleep | **PASS** | slept 1200ms |  |
| 257 | dump | **PASS** | ui/morning_59.xml (28 nodes) |  |
| 258 | swipe | **PASS** | swipe |  |
| 259 | sleep | **PASS** | slept 1200ms |  |
| 260 | dump | **PASS** | ui/morning_60.xml (28 nodes) |  |
| 261 | swipe | **PASS** | swipe |  |
| 262 | sleep | **PASS** | slept 1200ms |  |
| 263 | dump | **PASS** | ui/morning_61.xml (28 nodes) |  |
| 264 | swipe | **PASS** | swipe |  |
| 265 | back | **PASS** | back |  |
| 266 | sleep | **PASS** | slept 1500ms |  |
| 267 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 268 | sleep | **PASS** | slept 400ms |  |
| 269 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 270 | sleep | **PASS** | slept 400ms |  |
| 271 | tap_text | **PASS** | tap 'أذكار المساء' @ (191,306) |  |
| 272 | sleep | **PASS** | slept 2500ms |  |
| 273 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 274 | sleep | **PASS** | slept 800ms |  |
| 275 | sleep | **PASS** | slept 1200ms |  |
| 276 | dump | **PASS** | ui/evening_00.xml (28 nodes) |  |
| 277 | swipe | **PASS** | swipe |  |
| 278 | sleep | **PASS** | slept 1200ms |  |
| 279 | dump | **PASS** | ui/evening_01.xml (26 nodes) |  |
| 280 | swipe | **PASS** | swipe |  |
| 281 | sleep | **PASS** | slept 1200ms |  |
| 282 | dump | **PASS** | ui/evening_02.xml (26 nodes) |  |
| 283 | swipe | **PASS** | swipe |  |
| 284 | sleep | **PASS** | slept 1200ms |  |
| 285 | dump | **PASS** | ui/evening_03.xml (26 nodes) |  |
| 286 | swipe | **PASS** | swipe |  |
| 287 | sleep | **PASS** | slept 1200ms |  |
| 288 | dump | **PASS** | ui/evening_04.xml (26 nodes) |  |
| 289 | swipe | **PASS** | swipe |  |
| 290 | sleep | **PASS** | slept 1200ms |  |
| 291 | dump | **PASS** | ui/evening_05.xml (29 nodes) |  |
| 292 | swipe | **PASS** | swipe |  |
| 293 | sleep | **PASS** | slept 1200ms |  |
| 294 | dump | **PASS** | ui/evening_06.xml (29 nodes) |  |
| 295 | swipe | **PASS** | swipe |  |
| 296 | sleep | **PASS** | slept 1200ms |  |
| 297 | dump | **PASS** | ui/evening_07.xml (31 nodes) |  |
| 298 | swipe | **PASS** | swipe |  |
| 299 | sleep | **PASS** | slept 1200ms |  |
| 300 | dump | **PASS** | ui/evening_08.xml (29 nodes) |  |
| 301 | swipe | **PASS** | swipe |  |
| 302 | sleep | **PASS** | slept 1200ms |  |
| 303 | dump | **PASS** | ui/evening_09.xml (29 nodes) |  |
| 304 | swipe | **PASS** | swipe |  |
| 305 | sleep | **PASS** | slept 1200ms |  |
| 306 | dump | **PASS** | ui/evening_10.xml (29 nodes) |  |
| 307 | swipe | **PASS** | swipe |  |
| 308 | sleep | **PASS** | slept 1200ms |  |
| 309 | dump | **PASS** | ui/evening_11.xml (26 nodes) |  |
| 310 | swipe | **PASS** | swipe |  |
| 311 | sleep | **PASS** | slept 1200ms |  |
| 312 | dump | **PASS** | ui/evening_12.xml (29 nodes) |  |
| 313 | swipe | **PASS** | swipe |  |
| 314 | sleep | **PASS** | slept 1200ms |  |
| 315 | dump | **PASS** | ui/evening_13.xml (26 nodes) |  |
| 316 | swipe | **PASS** | swipe |  |
| 317 | sleep | **PASS** | slept 1200ms |  |
| 318 | dump | **PASS** | ui/evening_14.xml (26 nodes) |  |
| 319 | swipe | **PASS** | swipe |  |
| 320 | sleep | **PASS** | slept 1200ms |  |
| 321 | dump | **PASS** | ui/evening_15.xml (29 nodes) |  |
| 322 | swipe | **PASS** | swipe |  |
| 323 | sleep | **PASS** | slept 1200ms |  |
| 324 | dump | **PASS** | ui/evening_16.xml (29 nodes) |  |
| 325 | swipe | **PASS** | swipe |  |
| 326 | sleep | **PASS** | slept 1200ms |  |
| 327 | dump | **PASS** | ui/evening_17.xml (29 nodes) |  |
| 328 | swipe | **PASS** | swipe |  |
| 329 | sleep | **PASS** | slept 1200ms |  |
| 330 | dump | **PASS** | ui/evening_18.xml (29 nodes) |  |
| 331 | swipe | **PASS** | swipe |  |
| 332 | sleep | **PASS** | slept 1200ms |  |
| 333 | dump | **PASS** | ui/evening_19.xml (31 nodes) |  |
| 334 | swipe | **PASS** | swipe |  |
| 335 | sleep | **PASS** | slept 1200ms |  |
| 336 | dump | **PASS** | ui/evening_20.xml (29 nodes) |  |
| 337 | swipe | **PASS** | swipe |  |
| 338 | sleep | **PASS** | slept 1200ms |  |
| 339 | dump | **PASS** | ui/evening_21.xml (29 nodes) |  |
| 340 | swipe | **PASS** | swipe |  |
| 341 | sleep | **PASS** | slept 1200ms |  |
| 342 | dump | **PASS** | ui/evening_22.xml (31 nodes) |  |
| 343 | swipe | **PASS** | swipe |  |
| 344 | sleep | **PASS** | slept 1200ms |  |
| 345 | dump | **PASS** | ui/evening_23.xml (31 nodes) |  |
| 346 | swipe | **PASS** | swipe |  |
| 347 | sleep | **PASS** | slept 1200ms |  |
| 348 | dump | **PASS** | ui/evening_24.xml (29 nodes) |  |
| 349 | swipe | **PASS** | swipe |  |
| 350 | sleep | **PASS** | slept 1200ms |  |
| 351 | dump | **PASS** | ui/evening_25.xml (29 nodes) |  |
| 352 | swipe | **PASS** | swipe |  |
| 353 | sleep | **PASS** | slept 1200ms |  |
| 354 | dump | **PASS** | ui/evening_26.xml (29 nodes) |  |
| 355 | swipe | **PASS** | swipe |  |
| 356 | sleep | **PASS** | slept 1200ms |  |
| 357 | dump | **PASS** | ui/evening_27.xml (29 nodes) |  |
| 358 | swipe | **PASS** | swipe |  |
| 359 | sleep | **PASS** | slept 1200ms |  |
| 360 | dump | **PASS** | ui/evening_28.xml (32 nodes) |  |
| 361 | swipe | **PASS** | swipe |  |
| 362 | sleep | **PASS** | slept 1200ms |  |
| 363 | dump | **PASS** | ui/evening_29.xml (29 nodes) |  |
| 364 | swipe | **PASS** | swipe |  |
| 365 | sleep | **PASS** | slept 1200ms |  |
| 366 | dump | **PASS** | ui/evening_30.xml (28 nodes) |  |
| 367 | swipe | **PASS** | swipe |  |
| 368 | sleep | **PASS** | slept 1200ms |  |
| 369 | dump | **PASS** | ui/evening_31.xml (29 nodes) |  |
| 370 | swipe | **PASS** | swipe |  |
| 371 | sleep | **PASS** | slept 1200ms |  |
| 372 | dump | **PASS** | ui/evening_32.xml (26 nodes) |  |
| 373 | swipe | **PASS** | swipe |  |
| 374 | sleep | **PASS** | slept 1200ms |  |
| 375 | dump | **PASS** | ui/evening_33.xml (29 nodes) |  |
| 376 | swipe | **PASS** | swipe |  |
| 377 | sleep | **PASS** | slept 1200ms |  |
| 378 | dump | **PASS** | ui/evening_34.xml (29 nodes) |  |
| 379 | swipe | **PASS** | swipe |  |
| 380 | sleep | **PASS** | slept 1200ms |  |
| 381 | dump | **PASS** | ui/evening_35.xml (26 nodes) |  |
| 382 | swipe | **PASS** | swipe |  |
| 383 | sleep | **PASS** | slept 1200ms |  |
| 384 | dump | **PASS** | ui/evening_36.xml (29 nodes) |  |
| 385 | swipe | **PASS** | swipe |  |
| 386 | sleep | **PASS** | slept 1200ms |  |
| 387 | dump | **PASS** | ui/evening_37.xml (29 nodes) |  |
| 388 | swipe | **PASS** | swipe |  |
| 389 | sleep | **PASS** | slept 1200ms |  |
| 390 | dump | **PASS** | ui/evening_38.xml (32 nodes) |  |
| 391 | swipe | **PASS** | swipe |  |
| 392 | sleep | **PASS** | slept 1200ms |  |
| 393 | dump | **PASS** | ui/evening_39.xml (30 nodes) |  |
| 394 | swipe | **PASS** | swipe |  |
| 395 | sleep | **PASS** | slept 1200ms |  |
| 396 | dump | **PASS** | ui/evening_40.xml (31 nodes) |  |
| 397 | swipe | **PASS** | swipe |  |
| 398 | sleep | **PASS** | slept 1200ms |  |
| 399 | dump | **PASS** | ui/evening_41.xml (32 nodes) |  |
| 400 | swipe | **PASS** | swipe |  |
| 401 | sleep | **PASS** | slept 1200ms |  |
| 402 | dump | **PASS** | ui/evening_42.xml (29 nodes) |  |
| 403 | swipe | **PASS** | swipe |  |
| 404 | sleep | **PASS** | slept 1200ms |  |
| 405 | dump | **PASS** | ui/evening_43.xml (29 nodes) |  |
| 406 | swipe | **PASS** | swipe |  |
| 407 | sleep | **PASS** | slept 1200ms |  |
| 408 | dump | **PASS** | ui/evening_44.xml (31 nodes) |  |
| 409 | swipe | **PASS** | swipe |  |
| 410 | sleep | **PASS** | slept 1200ms |  |
| 411 | dump | **PASS** | ui/evening_45.xml (32 nodes) |  |
| 412 | swipe | **PASS** | swipe |  |
| 413 | sleep | **PASS** | slept 1200ms |  |
| 414 | dump | **PASS** | ui/evening_46.xml (29 nodes) |  |
| 415 | swipe | **PASS** | swipe |  |
| 416 | sleep | **PASS** | slept 1200ms |  |
| 417 | dump | **PASS** | ui/evening_47.xml (28 nodes) |  |
| 418 | swipe | **PASS** | swipe |  |
| 419 | sleep | **PASS** | slept 1200ms |  |
| 420 | dump | **PASS** | ui/evening_48.xml (29 nodes) |  |
| 421 | swipe | **PASS** | swipe |  |
| 422 | sleep | **PASS** | slept 1200ms |  |
| 423 | dump | **PASS** | ui/evening_49.xml (26 nodes) |  |
| 424 | swipe | **PASS** | swipe |  |
| 425 | sleep | **PASS** | slept 1200ms |  |
| 426 | dump | **PASS** | ui/evening_50.xml (28 nodes) |  |
| 427 | swipe | **PASS** | swipe |  |
| 428 | sleep | **PASS** | slept 1200ms |  |
| 429 | dump | **PASS** | ui/evening_51.xml (28 nodes) |  |
| 430 | swipe | **PASS** | swipe |  |
| 431 | sleep | **PASS** | slept 1200ms |  |
| 432 | dump | **PASS** | ui/evening_52.xml (28 nodes) |  |
| 433 | swipe | **PASS** | swipe |  |
| 434 | sleep | **PASS** | slept 1200ms |  |
| 435 | dump | **PASS** | ui/evening_53.xml (28 nodes) |  |
| 436 | swipe | **PASS** | swipe |  |
| 437 | sleep | **PASS** | slept 1200ms |  |
| 438 | dump | **PASS** | ui/evening_54.xml (28 nodes) |  |
| 439 | swipe | **PASS** | swipe |  |
| 440 | sleep | **PASS** | slept 1200ms |  |
| 441 | dump | **PASS** | ui/evening_55.xml (28 nodes) |  |
| 442 | swipe | **PASS** | swipe |  |
| 443 | sleep | **PASS** | slept 1200ms |  |
| 444 | dump | **PASS** | ui/evening_56.xml (28 nodes) |  |
| 445 | swipe | **PASS** | swipe |  |
| 446 | sleep | **PASS** | slept 1200ms |  |
| 447 | dump | **PASS** | ui/evening_57.xml (28 nodes) |  |
| 448 | swipe | **PASS** | swipe |  |
| 449 | sleep | **PASS** | slept 1200ms |  |
| 450 | dump | **PASS** | ui/evening_58.xml (28 nodes) |  |
| 451 | swipe | **PASS** | swipe |  |
| 452 | sleep | **PASS** | slept 1200ms |  |
| 453 | dump | **PASS** | ui/evening_59.xml (28 nodes) |  |
| 454 | swipe | **PASS** | swipe |  |
| 455 | sleep | **PASS** | slept 1200ms |  |
| 456 | dump | **PASS** | ui/evening_60.xml (28 nodes) |  |
| 457 | swipe | **PASS** | swipe |  |
| 458 | sleep | **PASS** | slept 1200ms |  |
| 459 | dump | **PASS** | ui/evening_61.xml (28 nodes) |  |
| 460 | swipe | **PASS** | swipe |  |
| 461 | sleep | **PASS** | slept 1200ms |  |
| 462 | dump | **PASS** | ui/evening_62.xml (28 nodes) |  |
| 463 | swipe | **PASS** | swipe |  |
| 464 | sleep | **PASS** | slept 1200ms |  |
| 465 | dump | **PASS** | ui/evening_63.xml (28 nodes) |  |
| 466 | swipe | **PASS** | swipe |  |
| 467 | assert_no_crash | **PASS** | no crash ✓ |  |
| 468 | logcat_mark | **PASS** | logcat/final.txt |  |
