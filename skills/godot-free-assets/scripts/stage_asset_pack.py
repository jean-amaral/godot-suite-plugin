"""Staging and licensing helper for free Godot 4.8+ assets (.assets-downloads/).

Subcommands:
  init    Initialize <project>/.assets-downloads/ (.gdignore, manifest.json, .gitignore)
  unpack  Copy & safely extract a downloaded .zip pack into .assets-downloads/extracted/<slug>/
  credit  Record license attribution in <project>/assets/CREDITS.md and mark pack promoted
  status  Show staged/promoted packs and hygiene checks for <project>/.assets-downloads/
"""

from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import shutil
import sys
import zipfile
from pathlib import Path

STAGING_DIR_NAME = ".assets-downloads"
GITIGNORE_ENTRY = ".assets-downloads/"

EXT_GROUPS: dict[str, set[str]] = {
    "3d_ready": {".glb", ".gltf"},
    "3d_legacy": {".fbx", ".obj", ".dae", ".stl"},
    "2d_ready": {".png", ".webp", ".svg", ".jpg", ".jpeg"},
    "audio": {".ogg", ".wav", ".mp3"},
    "fonts": {".ttf", ".otf", ".woff2"},
    "raw_sources": {".blend", ".psd", ".ase", ".aseprite", ".xcf", ".kra", ".spp", ".c4d", ".max", ".ma", ".mb"},
}

LICENSE_NAME_RE = re.compile(r"(license|licence|credit|readme|attribution|copyright)", re.IGNORECASE)


def now_iso() -> str:
    return dt.datetime.now(dt.timezone.utc).replace(microsecond=0).isoformat()


def slugify(text: str) -> str:
    cleaned = re.sub(r"[^a-z0-9]+", "_", text.strip().lower()).strip("_")
    return cleaned or "asset_pack"


def staging_paths(project: Path) -> dict[str, Path]:
    root = project / STAGING_DIR_NAME
    return {
        "root": root,
        "archives": root / "archives",
        "extracted": root / "extracted",
        "gdignore": root / ".gdignore",
        "manifest": root / "manifest.json",
        "gitignore": project / ".gitignore",
        "credits": project / "assets" / "CREDITS.md",
    }


def load_manifest(path: Path) -> dict:
    if path.is_file():
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
            if isinstance(data, dict) and isinstance(data.get("packs"), dict):
                return data
        except Exception:
            pass
    return {"schema_version": 1, "staging_dir": STAGING_DIR_NAME, "packs": {}}


def save_manifest(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def ensure_gitignore(gitignore: Path) -> str:
    if gitignore.is_file():
        content = gitignore.read_text(encoding="utf-8", errors="replace")
        lines = [line.strip() for line in content.splitlines()]
        if GITIGNORE_ENTRY in lines or STAGING_DIR_NAME in lines:
            return "already_present"
        sep = "" if (not content or content.endswith("\n")) else "\n"
        addition = f"{sep}\n# Local free-asset staging (raw downloads & archives)\n{GITIGNORE_ENTRY}\n"
        gitignore.write_text(content + addition, encoding="utf-8")
        return "appended"

    default_ignore = (
        "# Godot 4+ specific ignores\n"
        ".godot/\n"
        "\n"
        "# Local free-asset staging (raw downloads & archives)\n"
        f"{GITIGNORE_ENTRY}\n"
    )
    gitignore.write_text(default_ignore, encoding="utf-8")
    return "created"


def cmd_init(project: Path) -> dict:
    paths = staging_paths(project)
    paths["archives"].mkdir(parents=True, exist_ok=True)
    paths["extracted"].mkdir(parents=True, exist_ok=True)

    if not paths["gdignore"].is_file():
        paths["gdignore"].write_text("", encoding="utf-8")

    manifest = load_manifest(paths["manifest"])
    save_manifest(paths["manifest"], manifest)
    gitignore_state = ensure_gitignore(paths["gitignore"])

    return {
        "ok": True,
        "action": "init",
        "project": str(project),
        "staging_root": str(paths["root"]),
        "gdignore": str(paths["gdignore"]),
        "manifest": str(paths["manifest"]),
        "gitignore": gitignore_state,
    }


def safe_extract_zip(archive_path: Path, dest_dir: Path) -> list[Path]:
    extracted_files: list[Path] = []
    dest_resolved = dest_dir.resolve()
    dest_resolved.mkdir(parents=True, exist_ok=True)

    with zipfile.ZipFile(archive_path, "r") as zf:
        for member in zf.infolist():
            member_path = Path(member.filename)
            if member_path.is_absolute() or ".." in member_path.parts:
                raise ValueError(f"Unsafe zip entry rejected (Zip Slip): {member.filename}")
            target = (dest_resolved / member_path).resolve()
            try:
                target.relative_to(dest_resolved)
            except ValueError as exc:
                raise ValueError(f"Zip entry escapes destination: {member.filename}") from exc

            if member.is_dir():
                target.mkdir(parents=True, exist_ok=True)
                continue

            target.parent.mkdir(parents=True, exist_ok=True)
            with zf.open(member, "r") as src, open(target, "wb") as dst:
                shutil.copyfileobj(src, dst)
            extracted_files.append(target)

    return extracted_files


def inventory_dir(root_dir: Path) -> dict:
    counts: dict[str, int] = {k: 0 for k in EXT_GROUPS}
    counts["other"] = 0
    samples: dict[str, list[str]] = {k: [] for k in EXT_GROUPS}
    license_files: list[str] = []

    for item in sorted(root_dir.rglob("*")):
        if not item.is_file():
            continue
        rel = item.relative_to(root_dir).as_posix()
        ext = item.suffix.lower()

        if LICENSE_NAME_RE.search(item.name) and ext in {".txt", ".md", ".pdf", ""}:
            license_files.append(rel)

        matched = False
        for group, exts in EXT_GROUPS.items():
            if ext in exts:
                counts[group] += 1
                if len(samples[group]) < 10:
                    samples[group].append(rel)
                matched = True
                break
        if not matched:
            counts["other"] += 1

    return {
        "counts": counts,
        "samples": {k: v for k, v in samples.items() if v},
        "license_files": license_files[:10],
    }


def cmd_unpack(args: argparse.Namespace) -> dict:
    project = Path(args.project).resolve()
    cmd_init(project)
    paths = staging_paths(project)

    src_archive = Path(args.archive).resolve()
    if not src_archive.is_file():
        raise FileNotFoundError(f"Archive not found: {src_archive}")

    slug = slugify(args.slug or src_archive.stem)
    archived_copy = paths["archives"] / src_archive.name
    if os.path.normcase(str(src_archive)) != os.path.normcase(str(archived_copy.resolve())):
        shutil.copy2(src_archive, archived_copy)
    else:
        archived_copy = src_archive

    extract_dir = paths["extracted"] / slug
    if extract_dir.exists() and args.force:
        shutil.rmtree(extract_dir)
    extract_dir.mkdir(parents=True, exist_ok=True)

    ext = archived_copy.suffix.lower()
    if ext == ".zip":
        safe_extract_zip(archived_copy, extract_dir)
    else:
        # Single direct asset file (e.g. .glb, .png, .ogg) — copy straight into extracted/<slug>/
        shutil.copy2(archived_copy, extract_dir / archived_copy.name)

    inv = inventory_dir(extract_dir)
    manifest = load_manifest(paths["manifest"])
    manifest["packs"][slug] = {
        "slug": slug,
        "title": args.title or slug,
        "category": args.category,
        "source_url": args.source,
        "author": args.author,
        "license": args.license,
        "archive": archived_copy.relative_to(paths["root"]).as_posix(),
        "extracted_dir": extract_dir.relative_to(paths["root"]).as_posix(),
        "status": "staged",
        "updated_at": now_iso(),
        "inventory": inv["counts"],
        "license_files": inv["license_files"],
    }
    save_manifest(paths["manifest"], manifest)

    return {
        "ok": True,
        "action": "unpack",
        "slug": slug,
        "archive": str(archived_copy),
        "extracted_dir": str(extract_dir),
        "inventory": inv,
        "license_warning": (
            "Verifique termos comerciais: licença contém NC/ND ou ainda é desconhecida."
            if any(tok in args.license.upper() for tok in ("NC", "ND", "UNKNOWN", "TBD"))
            else ""
        ),
    }


def cmd_credit(args: argparse.Namespace) -> dict:
    project = Path(args.project).resolve()
    paths = staging_paths(project)
    manifest = load_manifest(paths["manifest"])

    slug = slugify(args.slug)
    existing = manifest["packs"].get(slug, {})
    title = args.title or existing.get("title") or slug
    author = args.author or existing.get("author") or "Unknown"
    source = args.source or existing.get("source_url") or ""
    lic = args.license or existing.get("license") or "VERIFY_LICENSE"
    promoted_to = args.promoted_to or "res://assets/"
    date_str = dt.date.today().isoformat()

    credits_file = paths["credits"]
    credits_file.parent.mkdir(parents=True, exist_ok=True)
    header = (
        "# Asset Credits & Licenses\n\n"
        "Registro automático de assets gratuitos promovidos a partir de `.assets-downloads/`.\n\n"
        "| Slug | Pacote | Autor | Licença | Origem | Destino no Projeto | Data |\n"
        "| :--- | :--- | :--- | :--- | :--- | :--- | :--- |\n"
    )
    if not credits_file.is_file():
        credits_file.write_text(header, encoding="utf-8")

    content = credits_file.read_text(encoding="utf-8")
    row = f"| `{slug}` | {title} | {author} | {lic} | {source} | `{promoted_to}` | {date_str} |"
    marker = f"| `{slug}` |"

    lines = content.splitlines()
    replaced = False
    for idx, line in enumerate(lines):
        if line.startswith(marker):
            lines[idx] = row
            replaced = True
            break
    if not replaced:
        lines.append(row)

    credits_file.write_text("\n".join(lines).rstrip() + "\n", encoding="utf-8")

    if slug in manifest["packs"]:
        manifest["packs"][slug]["status"] = "promoted"
        manifest["packs"][slug]["promoted_to"] = promoted_to
        manifest["packs"][slug]["license"] = lic
        manifest["packs"][slug]["author"] = author
        manifest["packs"][slug]["source_url"] = source
        manifest["packs"][slug]["updated_at"] = now_iso()
        save_manifest(paths["manifest"], manifest)

    return {
        "ok": True,
        "action": "credit",
        "slug": slug,
        "credits_file": str(credits_file),
        "updated_existing": replaced,
    }


def cmd_status(project: Path) -> dict:
    paths = staging_paths(project)
    manifest = load_manifest(paths["manifest"])
    gitignore_has_entry = False
    if paths["gitignore"].is_file():
        lines = [line.strip() for line in paths["gitignore"].read_text(encoding="utf-8", errors="replace").splitlines()]
        gitignore_has_entry = GITIGNORE_ENTRY in lines or STAGING_DIR_NAME in lines

    return {
        "ok": True,
        "action": "status",
        "project": str(project),
        "staging_exists": paths["root"].is_dir(),
        "gdignore_exists": paths["gdignore"].is_file(),
        "gitignore_configured": gitignore_has_entry,
        "credits_exists": paths["credits"].is_file(),
        "pack_count": len(manifest.get("packs", {})),
        "packs": {
            slug: {
                "title": info.get("title"),
                "category": info.get("category"),
                "license": info.get("license"),
                "status": info.get("status"),
                "promoted_to": info.get("promoted_to", ""),
            }
            for slug, info in manifest.get("packs", {}).items()
        },
    }


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Manage free Godot asset downloads in .assets-downloads/")
    sub = parser.add_subparsers(dest="command", required=True)

    p_init = sub.add_parser("init", help="Initialize .assets-downloads/ and .gitignore entry")
    p_init.add_argument("--project", required=True, help="Godot project root directory")

    p_unpack = sub.add_parser("unpack", help="Copy and safely unpack a free asset archive into .assets-downloads/")
    p_unpack.add_argument("--project", required=True, help="Godot project root directory")
    p_unpack.add_argument("--archive", required=True, help="Path to downloaded .zip or raw asset file")
    p_unpack.add_argument("--slug", default="", help="Clean snake_case identifier for the pack")
    p_unpack.add_argument("--title", default="", help="Human-readable pack title")
    p_unpack.add_argument("--source", default="", help="Original free source URL (e.g. itch.io page)")
    p_unpack.add_argument("--author", default="Unknown", help="Asset author / creator")
    p_unpack.add_argument("--license", default="UNKNOWN", help="License (e.g. CC0, CC-BY-4.0, MIT)")
    p_unpack.add_argument("--category", default="mixed", choices=["2d", "3d", "audio", "ui", "fonts", "mixed"])
    p_unpack.add_argument("--force", action="store_true", help="Overwrite extracted/<slug> if it already exists")

    p_credit = sub.add_parser("credit", help="Record attribution in assets/CREDITS.md and mark pack promoted")
    p_credit.add_argument("--project", required=True, help="Godot project root directory")
    p_credit.add_argument("--slug", required=True, help="Pack slug")
    p_credit.add_argument("--title", default="", help="Pack title")
    p_credit.add_argument("--author", default="", help="Author name")
    p_credit.add_argument("--source", default="", help="Source URL")
    p_credit.add_argument("--license", default="", help="License identifier")
    p_credit.add_argument("--promoted-to", default="res://assets/", help="Target res:// directory in the project")

    p_status = sub.add_parser("status", help="Show .assets-downloads/ hygiene and staged packs")
    p_status.add_argument("--project", required=True, help="Godot project root directory")

    return parser


def main() -> None:
    parser = build_parser()
    args = parser.parse_args()
    try:
        if args.command == "init":
            result = cmd_init(Path(args.project).resolve())
        elif args.command == "unpack":
            result = cmd_unpack(args)
        elif args.command == "credit":
            result = cmd_credit(args)
        elif args.command == "status":
            result = cmd_status(Path(args.project).resolve())
        else:
            raise ValueError(f"Unknown command: {args.command}")
        print(json.dumps(result, indent=2, ensure_ascii=False))
    except Exception as exc:
        print(json.dumps({"ok": False, "error": str(exc)}, ensure_ascii=False), file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
