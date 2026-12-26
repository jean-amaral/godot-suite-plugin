import configparser
import os
import platform
import subprocess


class GodotBase:
    def __init__(self, godot_path=None, godot_console_path=None):
        self.os_type = platform.system().lower()
        env_godot = os.environ.get("GODOT_PATH")
        env_console = os.environ.get("GODOT_CONSOLE_PATH")
        if self.os_type == 'windows':
            default_win = r"C:\Godot Engine\4.8\Godot_v4.8.exe"
            self.godot_path = godot_path or env_godot or default_win
            candidate_console = godot_console_path or env_console
            if not candidate_console:
                stem, ext = os.path.splitext(self.godot_path)
                guessed_console = f"{stem}_console{ext}"
                candidate_console = guessed_console if os.path.exists(guessed_console) else self.godot_path
            self.godot_console_path = candidate_console
        else:
            self.godot_path = godot_path or env_godot or "godot"
            self.godot_console_path = godot_console_path or env_console or self.godot_path

    def normalize(self, path):
        return os.path.abspath(path).replace("\\", "/")

    def run(self, args, console=True, headless=True, project=None):
        exe = self.godot_console_path if console and self.os_type == 'windows' else self.godot_path
        cmd = [exe]
        if headless:
            cmd.append("--headless")
        if project:
            cmd.extend(["--path", self.normalize(project)])
        cmd.extend(args)
        return subprocess.run(cmd, capture_output=True, text=True)

    def write_worker(self, project, code):
        import time
        path = os.path.join(project, f".tmp_{int(time.time())}.gd")
        with open(path, "w", encoding="utf-8") as f:
            f.write(code)
        return path

    def run_temp_script(self, project, code, console=True, headless=True):
        worker = self.write_worker(project, code)
        try:
            return self.run(["-s", os.path.basename(worker)], console=console, headless=headless, project=project)
        finally:
            if os.path.exists(worker):
                os.remove(worker)

    def get_project_info(self, project_path):
        project_dir = self.normalize(project_path)
        godot_file = os.path.join(project_dir, "project.godot")
        if not os.path.exists(godot_file):
            raise FileNotFoundError(f"project.godot not found in {project_dir}")

        parser = configparser.ConfigParser(strict=False)
        with open(godot_file, "r", encoding="utf-8", errors="ignore") as f:
            content = "[_root]\n" + f.read()
        parser.read_string(content)

        def _strip_quotes(val):
            return val.strip().strip('"') if val else ""

        return {
            "path": project_dir,
            "name": _strip_quotes(parser.get("application", "config/name", fallback="Unnamed")),
            "main_scene": _strip_quotes(parser.get("application", "run/main_scene", fallback="")),
            "features": _strip_quotes(parser.get("application", "config/features", fallback="")),
            "renderer": _strip_quotes(parser.get("rendering", "renderer/rendering_method", fallback="")),
            "godot_path": self.godot_path,
        }

    def list_projects(self, root_path):
        root_dir = self.normalize(root_path)
        projects = []
        for dirpath, dirnames, filenames in os.walk(root_dir):
            dirnames[:] = [d for d in dirnames if not d.startswith(".") and d != ".godot"]
            if "project.godot" in filenames:
                projects.append(self.normalize(dirpath))
                dirnames[:] = []
        return sorted(projects)

# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html
# - https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html
# - https://docs.godotengine.org/en/stable/classes/class_os.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-project-foundations/SKILL.md — GODOT_PATH / project root discovery
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-export-builds/SKILL.md — headless export flags shared with CI
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-gdscript-mastery/SKILL.md — SceneTree worker scripts written by write_worker
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-builder/SKILL.md
# =============================================================================
