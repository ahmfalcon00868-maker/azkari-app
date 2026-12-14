#!/usr/bin/env python3
"""مشغّل سيناريوهات QA تفاعلي على جهاز/محاكي أندرويد حقيقي عبر `adb`.

الفكرة: أن يكتب المراجع (ChatGPT) خطوات السيناريو، فيُنفّذها هذا الملف فعليًا على
المحاكي — ضغط، كتابة، تمرير، رجوع، مفاتيح — ويجمع الدليل: صورة شاشة لكل خطوة،
شجرة الواجهة النصية (uiautomator)، مقاطع logcat، وملف نتيجة JSON.

الاستخدام:
    python3 tool/qa/scenario.py --apk app.apk --scenario qa/scenarios/smoke.json \
        --out qa/runs/<run_id> [--serial emulator-5554] [--api 34]

الخطوات المدعومة (action):
    launch {package, activity} · force_stop {package} · sleep {ms}
    wait_text {text, timeout} · tap_text {text, index} · tap_desc {desc}
    tap_xy {x, y} · type {text} · clear_text · key {code} · back
    swipe {x1,y1,x2,y2,ms} · scroll_up / scroll_down
    shot {name} · dump {name} · assert_text {text} · assert_no_text {text}
    assert_running {package} · assert_nodes {min} · logcat_mark {name}
    shell {cmd, name} · assert_shell_contains {name, contains, absent}
    prefs_snapshot {name} · assert_prefs_same {ref} · assert_prefs_differs {ref}

`shell` ينفّذ أمرًا خامًا على الجهاز (جذر adbd عندما يكون `adb root` فعّالًا) ويحفظ
مخرجاته في `shell/<name>.txt`؛ يقبل `{var:NAME}` لاستبدال قيم محفوظة (مثل صلاحيات
أصلية أُخذت بـ`stat` لاستعادتها لاحقًا) و`allow_fail: true` لتجاهل رمز الخروج.

`prefs_snapshot` و`assert_prefs_same/differs` تبني بصمة (SHA-256) لقيمة مفتاح
`azkarState` المقروءة من القرص لحظة التنفيذ، لتُثبت أن كتابة معينة **حدثت فعلًا**
أو **لم تحدث إطلاقًا** — لا مجرد أن صلاحيات ملف تغيّرت.

كل خطوة تقبل `optional: true` (لا تُسقط التشغيل) و`shot: true` (صورة بعد التنفيذ).
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

ADB_TIMEOUT = 120


# ─────────────────────────────── adb ────────────────────────────────────────
class Device:
    def __init__(self, serial: str | None = None) -> None:
        self.serial = serial or os.environ.get("QA_SERIAL") or None

    def _base(self) -> list[str]:
        return ["adb"] + (["-s", self.serial] if self.serial else [])

    def shell(self, *args: str, timeout: int = ADB_TIMEOUT) -> subprocess.CompletedProcess:
        return subprocess.run(
            self._base() + ["shell", *args], capture_output=True, timeout=timeout
        )

    def exec_out(self, *args: str, timeout: int = ADB_TIMEOUT) -> bytes:
        return subprocess.run(
            self._base() + ["exec-out", *args], capture_output=True, timeout=timeout
        ).stdout

    # ── الواجهة ────────────────────────────────────────────────────────────
    def dump_ui(self) -> tuple[list[dict], str]:
        """يعيد (العُقد, XML الخام). uiautomator يفشل أحيانًا أثناء الرسم ⇒ إعادة محاولة."""
        last = ""
        for _ in range(4):
            self.shell("uiautomator", "dump", "/sdcard/qa_ui.xml")
            raw = self.exec_out("cat", "/sdcard/qa_ui.xml").decode("utf-8", "replace")
            if "<hierarchy" in raw:
                try:
                    root = ET.fromstring(raw.strip())
                except ET.ParseError:
                    time.sleep(0.6)
                    last = raw
                    continue
                nodes: list[dict] = []
                for node in root.iter("node"):
                    bounds = node.get("bounds") or ""
                    match = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", bounds)
                    if not match:
                        continue
                    x1, y1, x2, y2 = (int(g) for g in match.groups())
                    nodes.append(
                        {
                            "text": (node.get("text") or "").strip(),
                            "desc": (node.get("content-desc") or "").strip(),
                            "id": node.get("resource-id") or "",
                            "cls": node.get("class") or "",
                            "clickable": node.get("clickable") == "true",
                            "enabled": node.get("enabled") != "false",
                            "x": (x1 + x2) // 2,
                            "y": (y1 + y2) // 2,
                            "area": max(1, (x2 - x1) * (y2 - y1)),
                        }
                    )
                return nodes, raw
            time.sleep(0.6)
            last = raw
        return [], last

    def find(self, text: str, index: int = 0) -> dict | None:
        target = text.strip().lower()
        nodes, _ = self.dump_ui()
        hits = [
            n
            for n in nodes
            if target in n["text"].lower()
            or target in n["desc"].lower()
            or (n["id"] and target in n["id"].lower())
        ]
        # الأفضل: قابل للضغط ثم الأصغر مساحة (العنصر الفعلي لا الحاوية).
        hits.sort(key=lambda n: (not n["clickable"], n["area"]))
        if not hits or index >= len(hits):
            return None
        return hits[index]

    def screenshot(self, path: str) -> bool:
        data = self.exec_out("screencap", "-p")
        if len(data) < 1000:
            return False
        with open(path, "wb") as handle:
            handle.write(data)
        # تصغير اختياري لتقليل حجم الدليل داخل المستودع.
        if shutil.which("convert"):
            tmp = path + ".small.png"
            done = subprocess.run(
                ["convert", path, "-resize", "720x>", tmp], capture_output=True
            )
            if done.returncode == 0 and os.path.exists(tmp):
                os.replace(tmp, path)
        return True


# ─────────────────────────────── السيناريو ──────────────────────────────────
class Runner:
    def __init__(self, dev: Device, out: str, scenario: dict, api: str | None) -> None:
        self.dev = dev
        self.out = out
        self.scenario = scenario
        self.api = api
        self.shots = os.path.join(out, "shots")
        self.uis = os.path.join(out, "ui")
        self.logs = os.path.join(out, "logcat")
        for path in (self.shots, self.uis, self.logs):
            os.makedirs(path, exist_ok=True)
        self.results: list[dict] = []
        self.logcat_lines: list[str] = []
        self.last_signature: str | None = None   # خط الأساس لمقارنة الانتقال
        self.last_strings: list[str] = []        # آخر نصوص مرئية (للأدلة)
        self.vars_file = os.path.join(out, "vars.json")
        self.vars: dict[str, str] = {}
        if os.path.exists(self.vars_file):
            try:
                with open(self.vars_file, encoding="utf-8") as handle:
                    self.vars = json.load(handle)
            except Exception:  # noqa: BLE001
                self.vars = {}
        self._save_vars()
        self._dump_logcat()

    # ── أدوات تحليل الشاشة ────────────────────────────────────────────────
    @staticmethod
    def _strings(nodes: list[dict]) -> list[str]:
        out: list[str] = []
        for node in nodes:
            for key in ("text", "desc"):
                value = (node.get(key) or "").strip()
                if value:
                    out.append(value)
        return out

    @classmethod
    def _signature(cls, nodes: list[dict]) -> str:
        joined = "\n".join(sorted(cls._strings(nodes)))
        return hashlib.sha1(joined.encode("utf-8")).hexdigest()[:16]

    def _now(self) -> tuple[list[dict], str, list[str]]:
        nodes, raw = self.dev.dump_ui()
        return nodes, self._signature(nodes), self._strings(nodes)

    def _save_vars(self) -> None:
        with open(self.vars_file, "w", encoding="utf-8") as handle:
            json.dump(self.vars, handle, ensure_ascii=False, indent=2)

    @staticmethod
    def _normalise_digits(value: str) -> str:
        table = {ord("٠") + i: str(i) for i in range(10)}
        return value.translate(table)

    # ── logcat ─────────────────────────────────────────────────────────────
    def _read_logcat(self) -> list[str]:
        text = self.dev.exec_out("logcat", "-d", "-v", "threadtime").decode(
            "utf-8", "replace"
        )
        return text.splitlines()

    def _dump_logcat(self) -> None:
        self.logcat_lines = self._read_logcat()

    def logcat_mark(self, name: str) -> str:
        before = len(self.logcat_lines)
        self._dump_logcat()
        new = self.logcat_lines[before:]
        path = os.path.join(self.logs, f"{_safe(name)}.txt")
        with open(path, "w", encoding="utf-8") as handle:
            handle.write("\n".join(new) + ("\n" if new else ""))
        return os.path.relpath(path, self.out)


    # ── أدوات حقن الفشل والتحقق من التخزين (QA فقط) ────────────────────────
    def _prefs_file(self, pkg: str) -> str:
        return f"/data/data/{pkg}/shared_prefs/FlutterSharedPreferences.xml"

    def _azkar_snapshot(self, pkg: str, key: str = "azkarState") -> dict:
        """بصمة قيمة المفتاح المقروءة من القرص الآن (وليس من ذاكرة التطبيق)."""
        path = self._prefs_file(pkg)
        content = self.dev.exec_out("cat", path)
        text = content.decode("utf-8", "replace")
        if "<map" not in text:
            raise RuntimeError(f"تعذّر قراءة {path} (هل adb root ناجح؟): {text[:120]!r}")
        match = re.search(
            rf'<string name="flutter\.{re.escape(key)}">(.*?)</string>', text, re.S
        )
        raw = match.group(1) if match else ""
        value = (
            raw.replace("&quot;", '"')
            .replace("&amp;", "&")
            .replace("&lt;", "<")
            .replace("&gt;", ">")
            .replace("&#10;", "\n")
        )
        items = None
        try:
            decoded = json.loads(value)
            if isinstance(decoded, list):
                items = decoded
        except Exception:  # noqa: BLE001 - قيمة غير قابلة للفك = بصمة فقط
            items = None
        stat = self.dev.shell("stat", "-c", "%a %s %y", path).stdout.decode(
            "utf-8", "replace"
        ).strip()
        return {
            "prefs_file": path,
            "key": key,
            "sha256": hashlib.sha256(value.encode("utf-8")).hexdigest(),
            "file_sha256": hashlib.sha256(content).hexdigest(),
            "value_len": len(value),
            "items": len(items) if items is not None else None,
            "favorites": (
                sorted(int(e["id"]) for e in items if e.get("favorite"))
                if items is not None
                else None
            ),
            "counts_sum": (
                sum(int(e.get("count") or 0) for e in items)
                if items is not None
                else None
            ),
            "file_stat": stat,
        }

    def _save_prefs_meta(self, name: str, meta: dict) -> str:
        folder = os.path.join(self.out, "prefs-meta")
        os.makedirs(folder, exist_ok=True)
        path = os.path.join(folder, f"{_safe(name)}.json")
        with open(path, "w", encoding="utf-8") as handle:
            json.dump(meta, handle, ensure_ascii=False, indent=2)
        self.vars[f"prefs:{name}"] = json.dumps(meta, ensure_ascii=False)
        self._save_vars()
        return os.path.relpath(path, self.out)

    def _load_prefs_meta(self, name: str) -> dict | None:
        raw = self.vars.get(f"prefs:{name}")
        if not raw:
            path = os.path.join(self.out, "prefs-meta", f"{_safe(name)}.json")
            if os.path.exists(path):
                with open(path, encoding="utf-8") as handle:
                    return json.load(handle)
            return None
        try:
            return json.loads(raw)
        except Exception:  # noqa: BLE001
            return None

    # ── خطوات ──────────────────────────────────────────────────────────────
    def _tap(self, node: dict, label: str) -> str:
        self.dev.shell("input", "tap", str(node["x"]), str(node["y"]))
        return f"tap '{label}' @ ({node['x']},{node['y']})"

    def run_step(self, i: int, step: dict) -> dict:
        action = (step.get("action") or "").strip()
        started = time.time()
        detail = ""
        ok = True
        try:
            detail = self._dispatch(action, step)
        except Exception as exc:  # noqa: BLE001 - نسجّل كل فشل كخطوة فاشلة
            ok = False
            detail = f"{type(exc).__name__}: {exc}"

        name = step.get("name") or action
        record: dict = {
            "i": i,
            "action": action,
            "name": name,
            "ok": ok,
            "status": "PASS" if ok else "FAIL",
            "detail": detail,
            "ms": int((time.time() - started) * 1000),
            "artifacts": [],
        }
        if ok and self.last_strings:
            record["visible"] = self.last_strings[:14]

        if ok and step.get("shot"):
            shot = os.path.join(self.shots, f"{i:02d}_{_safe(name)}.png")
            if self.dev.screenshot(shot):
                record["artifacts"].append(os.path.relpath(shot, self.out))
        if ok and step.get("dump"):
            nodes, raw = self.dev.dump_ui()
            xml = os.path.join(self.uis, f"{i:02d}_{_safe(name)}.xml")
            with open(xml, "w", encoding="utf-8") as handle:
                handle.write(raw)
            record["artifacts"].append(os.path.relpath(xml, self.out))
            record["nodes"] = len(nodes)
        if not ok:
            record["artifacts"].append(self.logcat_mark(f"fail_{i:02d}_{name}"))
            shot = os.path.join(self.shots, f"{i:02d}_{_safe(name)}_FAIL.png")
            if self.dev.screenshot(shot):
                record["artifacts"].append(os.path.relpath(shot, self.out))

        if step.get("optional"):
            record["optional"] = True
            if not ok:
                record["ok"] = True
                record["status"] = "PASS"
                record["detail"] = f"(optional) {detail}"
        self.results.append(record)
        return record

    def _dispatch(self, action: str, step: dict) -> str:
        dev = self.dev
        if action == "launch":
            pkg = step.get("package") or self.scenario.get("package") or "com.flc.azkari"
            act = step.get("activity") or self.scenario.get("activity")
            tried: list[str] = []

            def _start(component: str) -> str | None:
                res = dev.shell("am", "start", "-W", "-n", component)
                out = (res.stdout + res.stderr).decode("utf-8", "replace")
                tried.append(component)
                if "Error" in out or "Exception" in out or "does not exist" in out:
                    return None
                return f"launched {component} ({out.strip().splitlines()[0][:80]})"

            if act:
                component = f"{pkg}/{act}" if act.startswith(".") or "." not in act else act
                done = _start(component)
                if done:
                    return done

            # لا نفترض اسم الـActivity: نسأل الحزمة عن مكوّن المشغّل الفعلي.
            resolved = dev.shell(
                "cmd", "package", "resolve-activity", "--brief",
                "-c", "android.intent.category.LAUNCHER", pkg,
            ).stdout.decode("utf-8", "replace")
            for line in reversed([l.strip() for l in resolved.splitlines() if l.strip()]):
                if "/" in line and not line.startswith("priority"):
                    done = _start(line)
                    if done:
                        return done
                    break

            # الملاذ الأخير: نية المشغّل عبر monkey (لا تحتاج اسم المكوّن).
            res = dev.shell("monkey", "-p", pkg, "-c", "android.intent.category.LAUNCHER", "1")
            out = (res.stdout + res.stderr).decode("utf-8", "replace")
            if "No activities found" in out or "monkey aborted" in out:
                raise RuntimeError(
                    "تعذّر بدء التطبيق. tried=" + ", ".join(tried) + " | " + out.strip()[:200]
                )
            return f"launched {pkg} via monkey"
        if action == "force_stop":
            pkg = step.get("package") or self.scenario.get("package") or "com.flc.azkari"
            dev.shell("am", "force-stop", pkg)
            return f"stopped {pkg}"
        if action == "sleep":
            ms = int(step.get("ms") or 1000)
            time.sleep(ms / 1000)
            return f"slept {ms}ms"
        if action == "wait_text":
            text = step["text"]
            timeout = float(step.get("timeout") or 30)
            deadline = time.time() + timeout
            while time.time() < deadline:
                if dev.find(text):
                    return f"found '{text}'"
                time.sleep(0.8)
            raise TimeoutError(f"'{text}' لم يظهر خلال {timeout}s")
        if action in ("tap_text", "tap_desc"):
            value = step.get("desc") if action == "tap_desc" else step.get("text")
            value = value or step.get("text") or ""
            # Flutter يضع النص الملائم في content-desc أحيانًا وفي text أحيانًا أخرى،
            # فنبحث في الحقلين معًا (والملف resource-id كملاذ).
            fields = ("desc", "text") if action == "tap_desc" else ("text", "desc")
            node = None
            deadline = time.time() + float(step.get("timeout") or 15)
            while time.time() < deadline and node is None:
                nodes, _ = dev.dump_ui()
                target = value.strip().lower()
                hits = [
                    n
                    for n in nodes
                    if any(target in n[f].lower() for f in fields)
                    or (n["id"] and target in n["id"].lower())
                ]
                hits.sort(key=lambda n: (not n["clickable"], n["area"]))
                index = int(step.get("index") or 0)
                node = hits[index] if index < len(hits) else None
                if node is None:
                    time.sleep(0.8)
            if node is None:
                raise LookupError(f"لا عنصر يحتوي '{value}' ({'/'.join(fields)})")
            return self._tap(node, value)
        if action == "tap_xy":
            dev.shell("input", "tap", str(int(step["x"])), str(int(step["y"])))
            return f"tap ({step['x']},{step['y']})"
        if action == "type":
            text = str(step["text"])
            dev.shell("input", "text", _escape_input_text(text))
            return f"typed {len(text)} chars"
        if action == "clear_text":
            dev.shell("input", "keyevent", "KEYCODE_MOVE_END")
            for _ in range(int(step.get("keypresses") or 60)):
                dev.shell("input", "keyevent", "KEYCODE_DEL")
            return "cleared"
        if action == "key":
            code = str(step["code"])
            dev.shell("input", "keyevent", code)
            return f"key {code}"
        if action == "back":
            dev.shell("input", "keyevent", "KEYCODE_BACK")
            return "back"
        if action == "swipe":
            dev.shell(
                "input",
                "swipe",
                str(int(step["x1"])),
                str(int(step["y1"])),
                str(int(step["x2"])),
                str(int(step["y2"])),
                str(int(step.get("ms") or 300)),
            )
            return "swipe"
        if action in ("scroll_up", "scroll_down"):
            size = dev.shell("wm", "size").stdout.decode("utf-8", "replace")
            match = re.search(r"(\d+)x(\d+)", size)
            width, height = (int(match.group(1)), int(match.group(2))) if match else (1080, 2400)
            cx = width // 2
            if action == "scroll_down":
                y1, y2 = int(height * 0.75), int(height * 0.30)
            else:
                y1, y2 = int(height * 0.30), int(height * 0.75)
            dev.shell(
                "input", "swipe", str(cx), str(y1), str(cx), str(y2),
                str(int(step.get("ms") or 350)),
            )
            return f"{action} ({width}x{height})"
        if action == "shot":
            name = step.get("name") or f"shot_{len(self.results)}"
            path = os.path.join(self.shots, f"{_safe(name)}.png")
            if not dev.screenshot(path):
                raise RuntimeError("screencap أعاد صورة فارغة")
            return os.path.relpath(path, self.out)
        if action == "dump":
            nodes, raw = dev.dump_ui()
            name = step.get("name") or f"dump_{len(self.results)}"
            path = os.path.join(self.uis, f"{_safe(name)}.xml")
            with open(path, "w", encoding="utf-8") as handle:
                handle.write(raw)
            if not nodes:
                raise RuntimeError("شجرة الواجهة فارغة")
            return f"{os.path.relpath(path, self.out)} ({len(nodes)} nodes)"
        if action in ("assert_text", "assert_no_text"):
            text = step["text"]
            nodes, _ = dev.dump_ui()
            target = text.strip().lower()
            present = any(
                target in n["text"].lower() or target in n["desc"].lower() for n in nodes
            )
            if action == "assert_text" and not present:
                raise AssertionError(f"'{text}' غير موجود على الشاشة")
            if action == "assert_no_text" and present:
                raise AssertionError(f"'{text}' موجود على الشاشة (متوقع غيابه)")
            return f"{action} '{text}' ✓"
        if action == "assert_nodes":
            minimum = int(step.get("min") or 5)
            nodes, _ = dev.dump_ui()
            if len(nodes) < minimum:
                raise AssertionError(f"شجرة الواجهة فقيرة: {len(nodes)} < {minimum}")
            return f"{len(nodes)} nodes ≥ {minimum}"
        if action == "assert_running":
            pkg = step.get("package") or self.scenario.get("package") or "com.flc.azkari"
            out = dev.shell("pidof", pkg).stdout.decode().strip()
            if not out:
                raise AssertionError(f"{pkg} ليس قيد التشغيل")
            return f"{pkg} pid={out}"
        if action == "logcat_mark":
            name = step.get("name") or f"mark_{len(self.results)}"
            return self.logcat_mark(name)
        if action in ("snapshot", "screen"):
            nodes, raw = self.dev.dump_ui()
            signature, strings = self._signature(nodes), self._strings(nodes)
            name = step.get("name") or f"screen_{len(self.results)}"
            xml = os.path.join(self.uis, f"{_safe(name)}.xml")
            with open(xml, "w", encoding="utf-8") as handle:
                handle.write(raw)
            shot = os.path.join(self.shots, f"{_safe(name)}.png")
            self.dev.screenshot(shot)
            # snapshot للأدلة فقط؛ خط الأساس يُضبط بـ`mark` صراحةً.
            self.last_strings = strings
            return f"{signature} ({len(nodes)} nodes) -> {os.path.basename(shot)}"
        if action == "mark":
            nodes, signature, strings = self._now()
            self.last_signature, self.last_strings = signature, strings
            return f"baseline={signature} ({len(nodes)} nodes)"
        if action == "assert_changed":
            nodes, signature, strings = self._now()
            if self.last_signature is None:
                raise RuntimeError("assert_changed بلا خط أساس (استخدم mark قبل الضغط)")
            if signature == self.last_signature:
                raise AssertionError(
                    f"الشاشة لم تتغيّر (نفس التوقيع {signature}) — الضغط لم يُنتج انتقالًا"
                )
            previous = self.last_signature
            self.last_signature, self.last_strings = signature, strings
            return f"changed {previous} -> {signature} ({len(nodes)} nodes)"
        if action == "assert_screen":
            wanted = [str(w) for w in (step.get("any") or [])]
            if not wanted:
                raise ValueError("assert_screen يحتاج any=[...]")
            nodes, signature, strings = self._now()
            matched = [w for w in wanted if any(w in s for s in strings)]
            self.last_strings = strings
            if not matched:
                raise AssertionError(
                    "لا علامة مميزة للشاشة. المطلوب أحد: "
                    + ", ".join(wanted)
                    + " | الظاهر: "
                    + " / ".join(strings[:8])
                )
            return f"marker={matched[0]} ({len(nodes)} nodes, sig={signature})"
        if action == "tap_regex":
            pattern = str(step["pattern"])
            deadline = time.time() + float(step.get("timeout") or 15)
            node = None
            while time.time() < deadline and node is None:
                nodes, _ = dev.dump_ui()
                hits = [
                    n
                    for n in nodes
                    if re.search(pattern, self._normalise_digits(n["text"]), re.I)
                    or re.search(pattern, self._normalise_digits(n["desc"]), re.I)
                ]
                hits.sort(key=lambda n: (not n["clickable"], n["area"]))
                index = int(step.get("index") or 0)
                node = hits[index] if index < len(hits) else None
                if node is None:
                    time.sleep(0.8)
            if node is None:
                raise LookupError(f"لا عنصر يطابق النمط '{pattern}'")
            label = node["desc"] or node["text"] or pattern
            return self._tap(node, label.replace("\n", " / ")[:40])
        if action in ("probe_foreground", "assert_foreground"):
            pkg = step.get("package") or self.scenario.get("package") or "com.flc.azkari"
            out = dev.shell("dumpsys", "window").stdout.decode("utf-8", "replace")
            focus = ""
            for line in out.splitlines():
                if "mCurrentFocus" in line or "mFocusedApp" in line:
                    focus = line.strip()
                    if pkg in focus:
                        break
            self.last_strings = [focus]
            if action == "assert_foreground":
                if pkg not in focus:
                    raise AssertionError(f"التطبيق ليس في المقدمة: {focus[:160]}")
                return f"foreground ✓ ({focus[:100]})"
            return f"focus: {focus[:140]}"
        if action == "capture_longest":
            var = step["var"]
            min_len = int(step.get("min_len") or 20)
            _, _, strings = self._now()
            candidates = [x for x in strings if len(x) >= min_len]
            if not candidates:
                raise AssertionError(f"لا نص بطول ≥{min_len} لالتقاطه في '{var}'")
            best = max(candidates, key=len)
            self.vars[var] = " ".join(best.split())
            self._save_vars()
            return f"{var}={self.vars[var][:60]}… ({len(self.vars[var])} chars)"
        if action == "assert_var_text":
            var = step["var"]
            stored = self.vars.get(var)
            if not stored:
                raise AssertionError(f"لا قيمة محفوظة لـ'{var}'")
            _, _, strings = self._now()
            haystack = [" ".join(x.split()) for x in strings]
            if not any(stored in h for h in haystack):
                raise AssertionError(
                    f"'{var}' غير موجود على الشاشة (المحفوظ: {stored[:50]}…)"
                )
            return f"'{var}' ظاهر ✓ ({stored[:40]}…)"
        if action == "probe_clickables":
            nodes, _, _ = self._now()
            clickables = [
                n for n in nodes
                if n["clickable"] and not n["text"] and not n["desc"]
            ]
            clickables.sort(key=lambda n: (n["y"], n["x"]))
            self.last_strings = [
                f"#{i} @({n['x']},{n['y']}) {n['cls'].split('.')[-1]}"
                for i, n in enumerate(clickables)
            ]
            return f"{len(clickables)} unlabeled clickables: " + " | ".join(
                self.last_strings[:8]
            )
        if action == "tap_unlabeled_clickable":
            index = int(step.get("index") or 0)
            nodes, _, _ = self._now()
            clickables = [
                n for n in nodes
                if n["clickable"] and not n["text"] and not n["desc"]
            ]
            clickables.sort(key=lambda n: (n["y"], n["x"]))
            if index >= len(clickables):
                raise LookupError(
                    f"لا يوجد عنصر قابل للضغط بلا وصف بالفهرس {index} "
                    f"(المتاح {len(clickables)})"
                )
            node = clickables[index]
            return self._tap(node, f"unlabeled#{index}")
        if action == "tap_tab":
            # ضغط تبويب مع تراجع ذكي: إن لم يظهر التبويب (شاشة داخلية/تطبيق في الخلفية)
            # نضغط رجوعًا ثم نعيد المحاولة، بدل افتراض أن الشاشة الرئيسية ظاهرة.
            label = str(step["text"])
            attempts = int(step.get("attempts") or 4)
            for _ in range(attempts):
                nodes, _ = dev.dump_ui()
                hits = [
                    n for n in nodes
                    if label.lower() in n["text"].lower()
                    or label.lower() in n["desc"].lower()
                ]
                if hits:
                    hits.sort(key=lambda n: (not n["clickable"], n["area"]))
                    return self._tap(hits[0], label)
                dev.shell("input", "keyevent", "KEYCODE_BACK")
                time.sleep(1.5)
            raise LookupError(f"لم أصل إلى تبويب '{label}' بعد {attempts} محاولات")
        if action == "dump_prefs":
            pkg = step.get("package") or self.scenario.get("package") or "com.flc.azkari"
            name = step.get("name") or f"prefs_{len(self.results)}"
            target = os.path.join(self.out, "prefs")
            os.makedirs(target, exist_ok=True)
            listing = dev.shell("ls", f"/data/data/{pkg}/shared_prefs").stdout.decode(
                "utf-8", "replace"
            )
            files = [f for f in listing.split() if f.endswith(".xml")]
            if not files:
                raise RuntimeError(
                    f"لا ملفات shared_prefs قابلة للقراءة (هل adb root ناجح؟): {listing.strip()[:120]}"
                )
            saved = []
            for filename in files:
                content = dev.exec_out("cat", f"/data/data/{pkg}/shared_prefs/{filename}")
                path = os.path.join(target, f"{_safe(name)}_{filename}")
                with open(path, "wb") as handle:
                    handle.write(content)
                entries = dict(
                    re.findall(r'<string name="([^"]+)">([^<]*)</string>', content.decode("utf-8", "replace"))
                )
                entries.update(
                    dict(re.findall(r'<boolean name="([^"]+)" value="([^"]+)"', content.decode("utf-8", "replace")))
                )
                self.vars[f"{name}:{filename}"] = json.dumps(entries, ensure_ascii=False)
                saved.append(f"{filename}({len(entries)} keys)")
            self._save_vars()
            return "prefs: " + ", ".join(saved)
        if action == "dismiss_tips":
            labels = [str(x) for x in (step.get("labels") or ["تخطي", "تجاوز", "إغلاق", "تم"])]
            max_rounds = int(step.get("max") or 4)
            taps = 0
            for _ in range(max_rounds):
                nodes, _ = dev.dump_ui()
                strings = self._strings(nodes)
                hit = next(
                    (l for l in labels if any(l in s for s in strings)), None
                )
                if hit is None:
                    break
                pattern = re.escape(hit)
                target = None
                hits = [
                    n for n in nodes
                    if re.search(pattern, n["text"]) or re.search(pattern, n["desc"])
                ]
                hits.sort(key=lambda n: (not n["clickable"], n["area"]))
                if hits:
                    target = hits[0]
                if target is None:
                    break
                self._tap(target, hit)
                taps += 1
                time.sleep(1.0)
            return f"dismissed {taps} tip(s)" if taps else "no tips"
        if action == "assert_var_differs":
            var = step["var"]
            contains = step.get("contains") or ""
            regex = step.get("regex") or r"([0-9\u0660-\u0669]+)"
            _, _, strings = self._now()
            found = None
            for text in [x for x in strings if contains in x]:
                match = re.search(regex, self._normalise_digits(text))
                if match:
                    found = match.group(1)
                    break
            base = self.vars.get(var)
            if base is None:
                raise AssertionError(f"لا قيمة أساس لـ'{var}'")
            if found is None:
                raise AssertionError(f"لم أستخرج قيمة حالية لـ'{var}'")
            if found == base:
                raise AssertionError(
                    f"{var}: لم يتغيّر ({base}) — التفاعل لم يُسجَّل، الاختبار اللاحق سيكون أجوف"
                )
            return f"{var}: {base} -> {found} (تغيّر فعليًا)"
        if action == "probe":
            wanted = [str(w) for w in (step.get("any") or [])]
            _, _, strings = self._now()
            self.last_strings = strings
            found = [w for w in wanted if any(w in s for s in strings)]
            return "probe " + ("found: " + ", ".join(found) if found else "none of: " + ", ".join(wanted))
        if action == "assert_not_text":
            value = step["text"].strip().lower()
            _, signature, strings = self._now()
            self.last_strings = strings
            if any(value in s.lower() for s in strings):
                raise AssertionError(f"'{step['text']}' ما زال ظاهرًا")
            return f"absent '{step['text']}' ✓"
        if action in ("capture_text", "assert_var"):
            var = step["var"]
            contains = step.get("contains") or ""
            regex = step.get("regex") or r"([0-9\u0660-\u0669]+)"
            _, _, strings = self._now()
            candidates = [x for x in strings if contains in x]
            found = None
            for text in candidates:
                match = re.search(regex, self._normalise_digits(text))
                if match:
                    found = match.group(1)
                    break
            if action == "capture_text":
                if found is None:
                    raise AssertionError(
                        f"لم أستخرج قيمة لـ'{var}' (contains='{contains}') من: "
                        + " / ".join(strings[:8])
                    )
                self.vars[var] = found
                self._save_vars()
                return f"{var}={found}"
            expected = self.vars.get(var)
            if expected is None:
                raise AssertionError(f"لا قيمة محفوظة لـ'{var}' (capture_text أولًا)")
            if found != expected:
                raise AssertionError(f"{var}: قبل={expected} بعد={found} (لم تُحفظ)")
            return f"{var}={found} محفوظة ✓"
        if action == "shell":
            cmd = _expand_vars(str(step["cmd"]), self.vars)
            # نمرّر الأمر كسلسلة واحدة إلى adb shell كي تُفسَّر الرموز (&&, $(...))
            # على الجهاز نفسه؛ تمريره كوسائط منفصلة يُفكَّك `sh -c` بسبب إعادة الربط.
            res = dev.shell(cmd, timeout=int(step.get("timeout") or 90))
            out = (res.stdout or b"").decode("utf-8", "replace") + (
                res.stderr or b""
            ).decode("utf-8", "replace")
            name = step.get("name") or f"shell_{len(self.results)}"
            folder = os.path.join(self.out, "shell")
            os.makedirs(folder, exist_ok=True)
            path = os.path.join(folder, f"{_safe(name)}.txt")
            with open(path, "w", encoding="utf-8") as handle:
                handle.write(f"$ {cmd}\n--- rc={res.returncode} ---\n{out}\n")
            self.vars[f"shell:{name}"] = out.strip()
            self.vars[f"shellrc:{name}"] = str(res.returncode)
            self._save_vars()
            lines = [l for l in out.strip().splitlines() if l.strip()]
            first = lines[0][:150] if lines else ""
            if res.returncode != 0 and not step.get("allow_fail"):
                raise RuntimeError(f"أمر shell فشل (rc={res.returncode}): {first}")
            return f"[{name}] rc={res.returncode} {first}"
        if action == "assert_shell_contains":
            name = str(step.get("name") or step.get("var") or "")
            out = self.vars.get(f"shell:{name}")
            if out is None:
                raise AssertionError(f"لا مخرجات محفوظة للأمر '{name}' (shell name= أولًا)")
            needle = str(step["contains"])
            present = needle in out
            want_absent = bool(step.get("absent"))
            if present == want_absent:
                reason = (
                    f"'{needle}' ظاهر في '{name}' (كان يجب ألا يظهر)"
                    if want_absent
                    else f"'{needle}' غير موجود في '{name}'"
                )
                raise AssertionError(f"{reason}: {out[:200]}")
            return f"'{needle}' {'غائب' if want_absent else 'ظاهر'} ✓ في '{name}'"
        if action == "prefs_snapshot":
            pkg = step.get("package") or self.scenario.get("package") or "com.flc.azkari"
            name = step.get("name") or f"snap_{len(self.results)}"
            meta = self._azkar_snapshot(pkg, str(step.get("key") or "azkarState"))
            self._save_prefs_meta(name, meta)
            favs = meta["favorites"] or []
            return (
                f"snapshot {name}: sha={meta['sha256'][:12]} favorites={len(favs)} "
                f"items={meta['items']} counts_sum={meta['counts_sum']} stat=({meta['file_stat']})"
            )
        if action in ("assert_prefs_same", "assert_prefs_differs"):
            ref = str(step.get("ref") or "")
            base = self._load_prefs_meta(ref)
            if base is None:
                raise AssertionError(f"لا بصمة محفوظة لـ'{ref}' (prefs_snapshot name={ref} أولًا)")
            pkg = step.get("package") or self.scenario.get("package") or "com.flc.azkari"
            name = step.get("name") or f"{ref}_{'same' if action.endswith('same') else 'diff'}"
            meta = self._azkar_snapshot(pkg, str(step.get("key") or base.get("key") or "azkarState"))
            self._save_prefs_meta(name, meta)
            same = meta["sha256"] == base["sha256"]
            summary = (
                f"favorites={len(base['favorites'] or [])}->{len(meta['favorites'] or [])}, "
                f"items={base['items']}->{meta['items']}, "
                f"counts_sum={base['counts_sum']}->{meta['counts_sum']}, "
                f"sha {base['sha256'][:10]}->{meta['sha256'][:10]}"
            )
            if action == "assert_prefs_same" and not same:
                raise AssertionError(f"تغيّر المحفوظ على القرص (كان يجب ألا تُكتب أي قيمة) — {summary}")
            if action == "assert_prefs_differs" and same:
                raise AssertionError(f"لم يتغيّر المحفوظ على القرص (كان يجب أن تُكتب القيمة) — {summary}")
            verdict = "المحفوظ لم يتغيّر ✓" if same else "المحفوظ تغيّر ✓"
            return f"{verdict} [{ref}→{name}] {summary}"
        if action == "assert_no_crash":
            crash = self.dev.exec_out("logcat", "-d", "-b", "crash", "-v", "threadtime")
            text = crash.decode("utf-8", "replace")
            if "FATAL EXCEPTION" in text:
                first = next(
                    (l for l in text.splitlines() if "FATAL EXCEPTION" in l), ""
                )
                raise AssertionError(f"crash في السجل: {first[:160]}")
            return "no crash ✓"
        raise ValueError(f"خطوة غير معروفة: '{action}'")

    # ── التشغيل ────────────────────────────────────────────────────────────
    def run(self) -> int:
        steps = self.scenario.get("steps") or []
        blocked_reason: str | None = None
        for i, step in enumerate(steps, start=1):
            if blocked_reason is not None:
                # خطوة لم تُنفَّذ لأن شرطًا سابقًا فشل ⇒ BLOCKED لا FAIL.
                name = step.get("name") or step.get("action") or "step"
                self.results.append(
                    {
                        "i": i,
                        "action": step.get("action") or "",
                        "name": name,
                        "ok": False,
                        "status": "BLOCKED",
                        "detail": f"محجوبة بسبب: {blocked_reason}",
                        "ms": 0,
                        "artifacts": [],
                    }
                )
                continue
            record = self.run_step(i, step)
            flag = {"PASS": "OK  ", "FAIL": "FAIL"}.get(record["status"], "?   ")
            print(f"[qa] {flag} {i:02d} {record['action']:<14} {record['detail'][:160]}")
            if not record["ok"]:
                if step.get("gate"):
                    blocked_reason = f"بوّابة فاشلة: الخطوة {i} ({record['action']})"
                    record["gate"] = True
                    print(f"[qa] البوّابة فشلت ⇒ ما بعدها BLOCKED: {blocked_reason}")
                elif not self.scenario.get("continue_on_error"):
                    blocked_reason = f"توقف عند الخطوة {i}"
                    print("[qa] توقّف عند أول فشل (continue_on_error=false)")

        crash = self.dev.exec_out("logcat", "-d", "-b", "crash", "-v", "threadtime")
        with open(os.path.join(self.logs, "crash_buffer.txt"), "wb") as handle:
            handle.write(crash)
        self.logcat_mark("final")
        shutil.copyfile(
            os.path.join(self.logs, "final.txt"), os.path.join(self.logs, "full.txt")
        )

        failures = [r for r in self.results if r["status"] == "FAIL"]
        blocked = [r for r in self.results if r["status"] == "BLOCKED"]
        summary = {
            "scenario": self.scenario.get("name") or "unnamed",
            "api": self.api,
            "serial": self.dev.serial,
            "apk_sha256": self.scenario.get("_apk_sha256"),
            "started_at": self.scenario.get("_started_at"),
            "finished_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
            "steps_total": len(self.results),
            "steps_passed": len([r for r in self.results if r["status"] == "PASS"]),
            "steps_failed": len(failures),
            "steps_blocked": len(blocked),
            "passed": not failures and not blocked,
            "failures": [
                {"i": r["i"], "action": r["action"], "detail": r["detail"]}
                for r in failures
            ],
            "steps": self.results,
        }
        with open(os.path.join(self.out, "summary.json"), "w", encoding="utf-8") as handle:
            json.dump(summary, handle, ensure_ascii=False, indent=2)

        print(
            f"[qa] steps={len(self.results)} passed={len([r for r in self.results if r['status'] == 'PASS'])} "
            f"failed={len(failures)} blocked={len(blocked)}"
        )
        return 0 if not failures and not blocked else 1


# ─────────────────────────────── أدوات ──────────────────────────────────────
def _expand_vars(template: str, variables: dict) -> str:
    """يستبدل `{var:NAME}` بقيم محفوظة (مثل صلاحية أصلية لاستعادتها)."""
    def repl(match: re.Match) -> str:
        key = match.group(1)
        if key not in variables:
            raise KeyError(f"متغير غير معروف في الأمر: '{key}'")
        return variables[key]
    return re.sub(r"\{var:([A-Za-z0-9_.:\-]+)\}", repl, template)


def _safe(name: str) -> str:
    return re.sub(r"[^A-Za-z0-9_.-]+", "_", name)[:60] or "step"


def _escape_input_text(text: str) -> str:
    # `input text` لا يقبل المسافات حرفيًا ولا العربية؛ نكتب %s للمسافة.
    return text.replace(" ", "%s").replace("'", "")


def install_apk(dev: Device, apk: str) -> None:
    print(f"[qa] installing {apk}")
    res = subprocess.run(
        dev._base() + ["install", "-r", "-g", apk], capture_output=True, timeout=600
    )
    out = (res.stdout + res.stderr).decode("utf-8", "replace")
    print(f"[qa] install: {out.strip()[:400]}")
    if "Success" not in out:
        raise SystemExit(f"[qa] فشل التثبيت: {out.strip()[:600]}")


def grant_permissions(dev: Device, pkg: str) -> None:
    for perm in (
        "android.permission.POST_NOTIFICATIONS",
        "android.permission.RECORD_AUDIO",
    ):
        dev.shell("pm", "grant", pkg, perm)
    dev.shell("appops", "set", pkg, "SCHEDULE_EXACT_ALARM", "allow")


def device_info(dev: Device, api: str | None) -> str:
    getprop = lambda prop: dev.shell("getprop", prop).stdout.decode("utf-8", "replace").strip()
    lines = [
        f"serial={dev.serial}",
        f"api={api or getprop('ro.build.version.sdk')}",
        f"release={getprop('ro.build.version.release')}",
        f"model={getprop('ro.product.model')}",
        f"abi={getprop('ro.product.cpu.abi')}",
        f"size={dev.shell('wm', 'size').stdout.decode().strip()}",
    ]
    return "\n".join(lines) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description="QA scenario runner (adb)")
    parser.add_argument("--apk", required=True, help="مسار الـAPK المطلوب تثبيته")
    parser.add_argument("--scenario", required=True, help="ملف السيناريو JSON")
    parser.add_argument("--out", required=True, help="مجلد الدليل الناتج")
    parser.add_argument("--serial", default=None)
    parser.add_argument("--api", default=None)
    parser.add_argument("--keep-data", action="store_true", help="لا تُفرّغ بيانات التطبيق")
    args = parser.parse_args()

    if not os.path.exists(args.apk):
        print(f"[qa] APK غير موجود: {args.apk}", file=sys.stderr)
        return 2
    with open(args.scenario, encoding="utf-8") as handle:
        scenario = json.load(handle)

    pkg = scenario.get("package") or "com.flc.azkari"
    dev = Device(args.serial)
    os.makedirs(args.out, exist_ok=True)

    with open(os.path.join(args.out, "device.txt"), "w", encoding="utf-8") as handle:
        handle.write(device_info(dev, args.api))

    if not args.keep_data:
        dev.shell("pm", "clear", pkg)
    install_apk(dev, args.apk)
    grant_permissions(dev, pkg)
    dev.shell("logcat", "-c")
    dev.shell("settings", "put", "global", "window_animation_scale", "0")
    dev.shell("settings", "put", "global", "transition_animation_scale", "0")
    dev.shell("settings", "put", "global", "animator_duration_scale", "0")

    with open(args.apk, "rb") as handle:
        digest = hashlib.sha256(handle.read()).hexdigest()
    scenario["_apk_sha256"] = digest
    scenario["_started_at"] = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
    print(f"[qa] apk sha256={digest}")

    return Runner(dev, args.out, scenario, args.api).run()


if __name__ == "__main__":
    sys.exit(main())
