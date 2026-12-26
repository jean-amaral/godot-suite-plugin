"""SessionStart hook for the Godot 4.8+ plugin.

Detects if the active workspace is a Godot project, checks whether the Godot
editor is running, reads key project.godot settings, and injects a concise
environment status message for the agent. Silent ({}) outside Godot projects.
"""

from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

DEFAULT_GODOT_BIN = r"C:\Godot Engine\4.8\Godot_v4.8.exe"


def resolve_godot_bin() -> str:
    env_val = os.environ.get("GODOT_PATH", "").strip()
    if env_val and os.path.isfile(env_val):
        return env_val
    if os.name == "nt":
        try:
            import winreg

            with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r"Environment") as key:
                reg_val, _ = winreg.QueryValueEx(key, "GODOT_PATH")
                if isinstance(reg_val, str) and os.path.isfile(reg_val.strip()):
                    return reg_val.strip()
        except OSError:
            pass
    return DEFAULT_GODOT_BIN if os.path.isfile(DEFAULT_GODOT_BIN) else ""


def resolve_godot_console_bin(godot_bin: str) -> str:
    if not godot_bin:
        return ""
    if os.name == "nt":
        p = Path(godot_bin)
        if not p.stem.lower().endswith("_console"):
            candidate = p.with_name(f"{p.stem}_console{p.suffix}")
            if candidate.is_file():
                return str(candidate)
    return godot_bin


def is_godot_editor_running() -> bool:
    try:
        if os.name == "nt":
            flags = getattr(subprocess, "CREATE_NO_WINDOW", 0)
            proc = subprocess.run(
                ["tasklist", "/FI", "IMAGENAME eq Godot*", "/FO", "CSV", "/NH"],
                capture_output=True,
                timeout=1.5,
                creationflags=flags,
            )
            stdout_text = proc.stdout.decode("utf-8", errors="replace")
            return any(
                line.strip().startswith('"') and "godot" in line.lower()
                for line in stdout_text.splitlines()
            )
        proc = subprocess.run(
            ["pgrep", "-f", "godot.*--editor"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=1.5,
        )
        return proc.returncode == 0
    except Exception:
        return False


def find_project_godot(payload: dict) -> Path | None:
    candidates: list[str] = []
    ws = payload.get("workspacePaths")
    if isinstance(ws, list):
        candidates.extend(str(p) for p in ws if p)
    cwd = payload.get("cwd")
    if isinstance(cwd, str) and cwd:
        candidates.append(cwd)

    seen: set[str] = set()
    for raw in candidates:
        norm = os.path.normcase(os.path.abspath(raw))
        if norm in seen:
            continue
        seen.add(norm)
        proj_file = Path(raw) / "project.godot"
        if proj_file.is_file():
            return proj_file
    return None


def parse_project_godot(proj_file: Path) -> dict[str, str]:
    text = proj_file.read_text(encoding="utf-8", errors="replace")
    info: dict[str, str] = {}

    name_m = re.search(r'^config/name="([^"]*)"', text, re.MULTILINE)
    if name_m:
        info["name"] = name_m.group(1)

    feat_m = re.search(r"^config/features=PackedStringArray\(([^)]*)\)", text, re.MULTILINE)
    if feat_m:
        info["features"] = feat_m.group(1).replace('"', "").strip()

    phys_m = re.search(r'^3d/physics_engine="([^"]*)"', text, re.MULTILINE)
    if phys_m:
        info["physics_3d"] = phys_m.group(1)

    strict_keys = (
        "gdscript/warnings/untyped_declaration=2",
        "gdscript/warnings/unsafe_property_access=2",
        "gdscript/warnings/unsafe_method_access=2",
        "gdscript/warnings/unsafe_cast=2",
    )
    enabled_count = sum(1 for k in strict_keys if k in text)
    info["strict_typing"] = (
        f"ATIVA ({enabled_count}/4 warnings como erro)"
        if enabled_count > 0
        else "DESATIVADA (warnings padrão)"
    )
    return info


def is_port_open(host: str, port: int, timeout: float = 0.35) -> bool:
    try:
        with socket.create_connection((host, port), timeout=timeout):
            return True
    except OSError:
        return False


def has_cli_tool(name: str) -> bool:
    if shutil.which(name):
        return True
    local_bin = Path.home() / ".local" / "bin"
    for suffix in (".exe", ".cmd", ".bat", ""):
        if (local_bin / f"{name}{suffix}").is_file():
            return True
    return False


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
        print("{}")
        return

    try:
        proj_file = find_project_godot(payload)
        if proj_file is None:
            print("{}")
            return

        proj_dir = proj_file.parent
        info = parse_project_godot(proj_file)
        godot_running = is_godot_editor_running()
        godot_bin = resolve_godot_bin()
        godot_cli_bin = resolve_godot_console_bin(godot_bin)
        has_gdlint = has_cli_tool("gdlint")
        has_gdformat = has_cli_tool("gdformat")

        if godot_running:
            editor_status = (
                "ABERTO (NUNCA execute Stop-Process/taskkill no editor do usuário; "
                "edite arquivos direto ou valide via Godot_v4.8_console.exe --headless --check-only)"
            )
        else:
            editor_status = (
                "FECHADO (fluxo direto em código + CLI headless + prints; "
                "peça ao usuário para abrir o editor se precisar testar F5/F6)"
            )

        cli_tools = []
        if has_gdlint:
            cli_tools.append("gdlint")
        if has_gdformat:
            cli_tools.append("gdformat")
        cli_status = ", ".join(cli_tools) if cli_tools else "nenhum"

        staging_dir = proj_dir / ".assets-downloads"
        legacy_staging = [d for d in (proj_dir / ".assets_downloads", proj_dir / ".assets-download") if d.is_dir()]
        has_staging_packs = False
        if staging_dir.is_dir():
            manifest_path = staging_dir / "manifest.json"
            pack_count = 0
            if manifest_path.is_file():
                try:
                    mdata = json.loads(manifest_path.read_text(encoding="utf-8"))
                    if isinstance(mdata, dict) and isinstance(mdata.get("packs"), dict):
                        pack_count = len(mdata["packs"])
                except Exception:
                    pack_count = 0
            staged_files = sum(1 for p in staging_dir.rglob("*") if p.is_file() and p.name not in (".gdignore", "manifest.json"))
            has_staging_packs = pack_count > 0 or staged_files > 0
            gdignore_note = "" if (staging_dir / ".gdignore").is_file() else " (AVISO: sem .gdignore!)"
            legacy_note = f" | legado detectado: {', '.join(d.name for d in legacy_staging)}" if legacy_staging else ""
            assets_staging_status = f"ATIVA ({pack_count} pacote(s) no manifest, {staged_files} arquivo(s) em inbox){gdignore_note}{legacy_note}"
        elif legacy_staging:
            has_staging_packs = True
            names = ", ".join(d.name for d in legacy_staging)
            assets_staging_status = f"LEGADO ({names} — padronize para .assets-downloads/ com .gdignore)"
        else:
            assets_staging_status = "pronta sob demanda (inbox universal em .assets-downloads/ para Humanoit, TRELLIS.2, Kimodo, Flow e assets free)"

        bibles_dir = proj_dir / ".bibles"
        has_bibles = False
        if bibles_dir.is_dir():
            md_count = len(list(bibles_dir.glob("*.md")))
            has_index = (bibles_dir / "00-indice.md").is_file()
            bibles_gdignore = "" if (bibles_dir / ".gdignore").is_file() else " (AVISO: sem .gdignore!)"
            has_bibles = md_count > 0
            bibles_status = (
                f"ATIVA ({md_count} doc(s), índice={'ok' if has_index else 'ausente'}){bibles_gdignore}"
            )
        else:
            bibles_status = "AUSENTE (Fase 1: iniciar em .bibles/ com godot-project-bibles)"

        refs_dir = proj_dir / ".references"
        has_refs = False
        if refs_dir.is_dir():
            ref_manifest = refs_dir / "manifest.json"
            total_refs = 0
            approved_refs = 0
            if ref_manifest.is_file():
                try:
                    rdata = json.loads(ref_manifest.read_text(encoding="utf-8"))
                    frames = rdata.get("frames", {}) if isinstance(rdata, dict) else {}
                    if isinstance(frames, dict):
                        total_refs = len(frames)
                        approved_refs = sum(1 for v in frames.values() if isinstance(v, dict) and v.get("status") == "approved")
                except Exception:
                    pass
            img_count = sum(1 for ext in ("*.png", "*.webp", "*.jpg", "*.jpeg") for _ in refs_dir.rglob(ext))
            has_refs = total_refs > 0 or img_count > 0
            refs_gdignore = "" if (refs_dir / ".gdignore").is_file() else " (AVISO: sem .gdignore!)"
            refs_summary = f"{approved_refs}/{total_refs} aprovado(s)" if total_refs > 0 else f"{img_count} imagem(ns)"
            refs_status = f"ATIVA ({refs_summary}){refs_gdignore}"
        else:
            refs_status = "opcional (pasta .references/ com .gdignore para referências visuais externas)"

        if not has_bibles:
            pipeline_hint = "Fase 1 — Estruturar Bíblias & UI/UX em .bibles/ (godot-project-bibles)"
        elif not has_staging_packs and not (proj_dir / "assets" / "CREDITS.md").is_file():
            pipeline_hint = (
                "Fase 2/3 — Revisar referências visuais (se houver) e buscar assets free via .assets-downloads/ (godot-free-assets)"
                if has_refs
                else "Fase 2/3 — (Opcional) salvar referências visuais em .references/ e buscar assets free via .assets-downloads/ (godot-free-assets)"
            )
        else:
            pipeline_hint = "Fase 4/5 — Construção, integração & QA no Godot 4.8+"

        brain_mem = proj_dir / ".project_brain" / "MEMORY.md"
        brain_status = (
            "ATIVA (.project_brain/MEMORY.md — leia MEMORY.md e CHANGELOG_BUGFIXES.md no início da sessão)"
            if brain_mem.is_file()
            else "não configurada"
        )

        lines = [
            "[Godot 4.8 Hook — Radar de Ambiente]",
            f"- Projeto: {info.get('name', proj_dir.name)} ({proj_dir})",
            f"- Features: {info.get('features', 'não especificado')}",
            f"- Física 3D: {info.get('physics_3d', 'padrão (Jolt no 4.8)')}",
            f"- Tipagem estrita GDScript: {info.get('strict_typing', 'desconhecida')}",
            f"- Pipeline oficial ativo: {pipeline_hint}",
            f"- Bíblias (.bibles/): {bibles_status}",
            f"- Referências visuais (.references/): {refs_status}",
            f"- Editor Godot: {editor_status}",
            f"- Fluxo de trabalho: Código direto + CLI headless (Godot_v4.8_console.exe) + prints (godot-agent-vision)",
            f"- Binário Godot (GODOT_PATH): {godot_bin or 'NÃO ENCONTRADO'} (CLI headless: {godot_cli_bin or 'N/A'})",
            f"- Ferramentas CLI GDScript: {cli_status}",
            f"- Staging universal (.assets-downloads/): {assets_staging_status}",
            f"- Memória do projeto: {brain_status}",
        ]

        output = {
            "injectSteps": [
                {
                    "systemMessage": {
                        "systemMessage": "\n".join(lines),
                    }
                }
            ]
        }
        print(json.dumps(output, ensure_ascii=True))
    except Exception:
        print("{}")


if __name__ == "__main__":
    main()
