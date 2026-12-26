"""Stop hook for the Godot 4.8+ plugin.

Validates any .gd scripts modified during the turn using Godot 4.8 headless
--check-only. If parse or strict-typing errors are detected, blocks turn
termination once (guarded by continuationActive and queue cleanup) and sends
the exact compiler errors back to the agent for immediate correction.
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

DEFAULT_GODOT_BIN = r"C:\Godot Engine\4.8\Godot_v4.8.exe"
MAX_FILES_PER_GATE = 8
PER_FILE_TIMEOUT_SEC = 10


def queue_path(conversation_id: str) -> Path:
    safe_id = re.sub(r"[^A-Za-z0-9_.-]+", "_", conversation_id or "default")[:80]
    return Path(tempfile.gettempdir()) / f"agy_godot_gd_queue_{safe_id}.json"


def resolve_godot_bin() -> str:
    base_bin = ""
    env_val = os.environ.get("GODOT_PATH", "").strip()
    if env_val and os.path.isfile(env_val):
        base_bin = env_val
    elif os.name == "nt":
        try:
            import winreg

            with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r"Environment") as key:
                reg_val, _ = winreg.QueryValueEx(key, "GODOT_PATH")
                if isinstance(reg_val, str) and os.path.isfile(reg_val.strip()):
                    base_bin = reg_val.strip()
        except OSError:
            pass
    if not base_bin and os.path.isfile(DEFAULT_GODOT_BIN):
        base_bin = DEFAULT_GODOT_BIN
    if not base_bin:
        return ""
    if os.name == "nt":
        p = Path(base_bin)
        if not p.stem.lower().endswith("_console"):
            console_candidate = p.with_name(f"{p.stem}_console{p.suffix}")
            if console_candidate.is_file():
                return str(console_candidate)
    return base_bin


def allow() -> None:
    print(json.dumps({"decision": "allow"}))


def main() -> None:
    for stream in (sys.stdin, sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            try:
                stream.reconfigure(encoding="utf-8", errors="replace")
            except Exception:
                pass
    try:
        raw = sys.stdin.read()
        payload = json.loads(raw) if raw.strip() else {}
    except Exception:
        allow()
        return

    try:
        qfile = queue_path(str(payload.get("conversationId", "default")))

        # Strict anti-loop & non-normal-stop guards (also clear stale queue)
        if payload.get("continuationActive") or payload.get("terminationReason", "NO_TOOL_CALL") != "NO_TOOL_CALL":
            try:
                qfile.unlink(missing_ok=True)
            except OSError:
                pass
            allow()
            return

        if not qfile.is_file():
            allow()
            return

        try:
            entries = json.loads(qfile.read_text(encoding="utf-8"))
        except Exception:
            entries = []
        finally:
            try:
                qfile.unlink(missing_ok=True)
            except OSError:
                pass

        if not isinstance(entries, list) or not entries:
            allow()
            return

        godot_bin = resolve_godot_bin()
        if not godot_bin:
            allow()
            return

        creationflags = getattr(subprocess, "CREATE_NO_WINDOW", 0) if os.name == "nt" else 0
        failures: list[str] = []

        for item in entries[:MAX_FILES_PER_GATE]:
            if not isinstance(item, dict):
                continue
            proj_root = Path(item.get("project_root", ""))
            script_path = Path(item.get("file", ""))
            if not proj_root.is_dir() or not script_path.is_file():
                continue
            try:
                rel = script_path.resolve().relative_to(proj_root.resolve()).as_posix()
            except ValueError:
                continue

            res_path = f"res://{rel}"
            try:
                proc = subprocess.run(
                    [
                        godot_bin,
                        "--headless",
                        "--path",
                        str(proj_root),
                        "--check-only",
                        "--script",
                        res_path,
                    ],
                    capture_output=True,
                    text=True,
                    encoding="utf-8",
                    errors="replace",
                    timeout=PER_FILE_TIMEOUT_SEC,
                    creationflags=creationflags,
                )
            except subprocess.TimeoutExpired:
                continue
            except OSError:
                continue

            if proc.returncode != 0:
                err_lines = [
                    line.rstrip()
                    for line in (proc.stderr or proc.stdout or "").splitlines()
                    if line.strip()
                ]
                snippet = "\n".join(err_lines[:15])
                failures.append(f"- {res_path} ({script_path}):\n{snippet}")

        if failures:
            reason = (
                "[Godot 4.8 Hook — Gate de GDScript] Foram detectados erros de parse ou "
                "tipagem estrita nos scripts editados neste turno. Corrija os erros abaixo "
                "e valide novamente antes de finalizar:\n\n" + "\n\n".join(failures)
            )
            print(json.dumps({"decision": "continue", "reason": reason}, ensure_ascii=True))
            return
    except Exception:
        pass

    allow()


if __name__ == "__main__":
    main()
