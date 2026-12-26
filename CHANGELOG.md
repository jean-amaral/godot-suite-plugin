# Changelog

## v1.0.0 — Lançamento Público Inicial
- **Suite completa Godot 4.8 Stable (2D & 3D):** **65 skills especializadas**, **2 subagentes auditores** (`godot-2d-auditor`, `godot-3d-auditor`), **3 hooks de ciclo de vida** (`SessionStart`, `PostToolUse`, `Stop`) e regras globais em `rules/AGENTS.md`.
- **Pipeline oficial em 5 fases:** Entrevista guiada (`/grill-me godot-interview`) → Bíblias do projeto (`.bibles/` + `.project_brain/`) → Referências visuais opcionais (`.references/`) → **Staging Universal (`.assets-downloads/`) com promoção sob demanda (*Just-In-Time*)** → Construção modular por partes (`Feature-Slice Lock`) & Auditoria final.
- **Atalho rápido:** gatilhos `!comandos` e `!commands` sempre listam comandos, fluxos, auditores e templates disponíveis.
- **Fluxos opcionais integrados e documentados:**
  - **Google Flow** (`Nano Banana 3`, `Flow Video → Extrator`, `Flow Music`) — catálogo de prompts e regras anti-deformação.
  - **Humanoit MCP (`criar-personagem`)** — criação de personagens humanoides 3D a partir de corpo base limpo (`*_base_clean.png`).
  - **NVIDIA Kimodo 3D (Google Colab)** — `templates/kimodo_godot_animations.ipynb` (`.glb` exclusivo, retarget `SkeletonProfileHumanoid`, `kimodo_soma_bonemap.tres`, `mixamo_bonemap.tres`).
  - **`TRELLIS.2` Q8 (`trellis.cpp`, Kaggle grátis `T4 x2` / Colab `T4`)** — `templates/trellis2_q8_kaggle_props.ipynb` (props e equipamentos 3D PBR `.glb`, `MIT` + `BiRefNet MIT`, sem RMBG, prompts de 7 blocos).
- **Portabilidade multi-agente:** caminhos locais sanitizados, `hooks.json` com separadores `/` (Windows/Linux/macOS) e guia de instalação por instrução para Antigravity, Claude Code, OpenCode, Codex e outros agentes.
