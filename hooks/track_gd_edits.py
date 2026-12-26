"""PostToolUse hook for the Godot 4.8+ plugin.

Records edited/created .gd files that belong to a Godot project (excluding
addons/) into a per-conversation temp queue so the Stop hook can run
Godot 4.8 --headless --check-only validation before ending the turn.
"""

from __future__ import annotations

import json
import os
import re
import sys
import tempfile
from pathlib import Path


def queue_path(conversation_id: str) -> Path:
    safe_id = re.sub(r"[^A-Za-z0-9_.-]+", "_", conversation_id or "default")[:80]
    return Path(tempfile.gettempdir()) / f"agy_godot_gd_queue_{safe_id}.json"


def find_project_root(file_path: Path) -> Path | None:
    cur = file_path.parent
    for _ in range(12):
        if (cur / "project.godot").is_file():
            return cur
        if cur.parent == cur:
            break
        cur = cur.parent
    return None


def main() -> None:
    try:
        raw = sys.stdin.read()
        payload = json.loads(raw) if raw.strip() else {}
    except Exception:
        print("{}")
        return

    try:
        if payload.get("error"):
            print("{}")
            return

        tool_call = payload.get("toolCall")
        if not isinstance(tool_call, dict):
            print("{}")
            return

        args = tool_call.get("args")
        if not isinstance(args, dict):
            print("{}")
            return

        raw_path = (
            args.get("Path")
            or args.get("path")
            or args.get("TargetFile")
            or args.get("file_path")
        )
        if not isinstance(raw_path, str) or not raw_path.strip():
            print("{}")
            return

        file_path = Path(raw_path.strip()).resolve()
        if file_path.suffix.lower() != ".gd" or not file_path.is_file():
            print("{}")
            return

        project_root = find_project_root(file_path)
        if project_root is None:
            print("{}")
            return

        try:
            rel_parts = file_path.relative_to(project_root).parts
        except ValueError:
            print("{}")
            return

        # Never block on third-party addons unless explicitly audited.
        if any(part.lower() == "addons" for part in rel_parts):
            print("{}")
            return

        qfile = queue_path(str(payload.get("conversationId", "default")))
        entries: list[dict[str, str]] = []
        if qfile.is_file():
            try:
                loaded = json.loads(qfile.read_text(encoding="utf-8"))
                if isinstance(loaded, list):
                    entries = loaded
            except Exception:
                entries = []

        record = {"project_root": str(project_root), "file": str(file_path)}
        norm_key = os.path.normcase(record["file"])
        if not any(os.path.normcase(e.get("file", "")) == norm_key for e in entries):
            entries.append(record)
            qfile.write_text(json.dumps(entries, ensure_ascii=False), encoding="utf-8")
    except Exception:
        pass

    print("{}")


if __name__ == "__main__":
    main()
