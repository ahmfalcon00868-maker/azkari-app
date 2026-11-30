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
        self._dump_logcat()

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
            "detail": detail,
            "ms": int((time.time() - started) * 1000),
            "artifacts": [],
        }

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
        raise ValueError(f"خطوة غير معروفة: '{action}'")

    # ── التشغيل ────────────────────────────────────────────────────────────
    def run(self) -> int:
        steps = self.scenario.get("steps") or []
        for i, step in enumerate(steps, start=1):
            record = self.run_step(i, step)
            flag = "OK  " if record["ok"] else "FAIL"
            print(f"[qa] {flag} {i:02d} {record['action']:<14} {record['detail'][:160]}")
            if not record["ok"] and not self.scenario.get("continue_on_error"):
                print("[qa] توقّف عند أول فشل (continue_on_error=false)")
                break

        crash = self.dev.exec_out("logcat", "-d", "-b", "crash", "-v", "threadtime")
        with open(os.path.join(self.logs, "crash_buffer.txt"), "wb") as handle:
            handle.write(crash)
        self.logcat_mark("final")
        shutil.copyfile(
            os.path.join(self.logs, "final.txt"), os.path.join(self.logs, "full.txt")
        )

        failures = [r for r in self.results if not r["ok"]]
        summary = {
            "scenario": self.scenario.get("name") or "unnamed",
            "api": self.api,
            "serial": self.dev.serial,
            "apk_sha256": self.scenario.get("_apk_sha256"),
            "started_at": self.scenario.get("_started_at"),
            "finished_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
            "steps_total": len(self.results),
            "steps_failed": len(failures),
            "passed": not failures,
            "failures": [
                {"i": r["i"], "action": r["action"], "detail": r["detail"]}
                for r in failures
            ],
            "steps": self.results,
        }
        with open(os.path.join(self.out, "summary.json"), "w", encoding="utf-8") as handle:
            json.dump(summary, handle, ensure_ascii=False, indent=2)

        print(f"[qa] steps={len(self.results)} failed={len(failures)}")
        return 0 if not failures else 1


# ─────────────────────────────── أدوات ──────────────────────────────────────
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
