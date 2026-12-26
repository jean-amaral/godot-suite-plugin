# Godot 2D & 3D Suite Plugin (`v1.0.0`)

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/J1Z52D6HLV)

Suite completa para desenvolvimento profissional de jogos e aplicações **2D e 3D** na **Godot 4.8 Stable**, com **65 skills especializadas**, **2 subagentes auditores** (`godot-2d-auditor` e `godot-3d-auditor`), **3 hooks automáticos de ciclo de vida** (`hooks.json`), pipeline estruturado de pré-produção (**Bíblias → Referências → Staging Universal → Construção por Partes → Auditoria**) e **fluxos opcionais** para **Google Flow**, **Humanoit (MCP)**, **NVIDIA Kimodo (Colab)** e **`TRELLIS.2` Q8 (Kaggle/Colab)**.

> **Compatibilidade:** alvo principal **Godot `4.8 Stable`** (`GDScript 2.0` com tipagem estática rigorosa e **Jolt Physics 5.6+** no 3D). Para projetos antigos (`1.x`, `2.x`, `3.x` ou `4.0–4.7`), utilize a skill **`godot-version-migration`**.

---

## ⚡ Instalação Universal (em qualquer agente)

Você **não** precisa configurar tudo na mão: copie e cole o prompt abaixo no seu agente (**Antigravity**, **Claude Code**, **OpenCode**, **Codex**, **Cursor** ou outro agente com acesso a arquivos/terminal).

### Prompt de Instalação (copiar e colar no seu agente)

```text
Instale o plugin Godot 2D & 3D Suite a partir do repositório:
https://github.com/jean-amaral/godot-suite-plugin.git

1. Clone o repositório (sem copiar .git para a pasta de destino, ou clone direto se seu ambiente suportar atualização via git pull).
2. Detecte a pasta oficial de plugins/skills/regras do seu próprio agente:
   - Antigravity: ~/.gemini/config/plugins/godot/ (mantendo plugin.json, hooks.json, hooks/, rules/, agents/, skills/, assets/)
   - Claude Code: copie skills/ para ~/.claude/skills/, agents/ para ~/.claude/agents/ e integre rules/AGENTS.md no CLAUDE.md
   - OpenCode: copie skills/ para ~/.config/opencode/skills/ e integre rules/AGENTS.md nas instruções globais (AGENTS.md)
   - Codex: copie skills/ para ~/.codex/skills/ e integre rules/AGENTS.md no AGENTS.md global
   - Outro agente compatível com skills/AGENTS.md: instale skills/, agents/ e rules/AGENTS.md nos diretórios equivalentes.
3. NÃO instale automaticamente os fluxos opcionais (Google Flow, Humanoit MCP, Kimodo ou TRELLIS.2) — apenas me avise que eles existem e pergunte se quero ativar algum deles.
4. Confira se Python 3 e o binário Godot 4.8 (ou GODOT_PATH / GODOT_CONSOLE_PATH) estão disponíveis no sistema e me diga se preciso configurar alguma variável de ambiente.
5. Ao concluir, confirme quais arquivos foram instalados e rode "!comandos" para me mostrar o resumo rápido.
```

> **Windows / Linux / macOS:** os scripts em `hooks/` e `skills/` usam apenas **Python 3 stdlib** e caminhos com `/` em `hooks.json`.

### Variáveis de Ambiente Recomendadas (Opcional)

| Variável | Função | Exemplo |
| :--- | :--- | :--- |
| **`GODOT_PATH`** | Caminho do executável gráfico do Godot 4.8 | `C:\Godot Engine\4.8\Godot_v4.8.exe` (Win) / `/usr/local/bin/godot` (Linux/macOS) |
| **`GODOT_CONSOLE_PATH`** | Binário de console no Windows para CLI `--headless` sem interferir no editor aberto | `C:\Godot Engine\4.8\Godot_v4.8_console.exe` |
| **`HUMANOIT_DIR`** | Pasta local do Humanoit (somente se usar o fluxo opcional `criar-personagem`) | `/caminho/para/Humanoit` |

*(No **Antigravity**, se o plugin estiver em `plugins/godot/`, ele aparece automaticamente em Customizations/Plugins. Os hooks de `hooks.json` rodam nativamente no Antigravity; em outros agentes, `skills/`, `agents/` e `rules/AGENTS.md` funcionam diretamente.)*

---

## 🎮 Como Usar (Resumo Rápido)

Digite **`!comandos`** ou **`!commands`** a qualquer momento para o agente listar todos os gatilhos disponíveis:

| Comando / Gatilho | O que faz |
| :--- | :--- |
| **`!comandos`** / **`!commands`** | Lista todos os comandos, gatilhos, fluxos e auditores do plugin. |
| **`/grill-me godot-interview`** | Inicia a entrevista guiada de concepção (2D/3D/Híbrido, gênero, estilo visual, personagem completo, cenários, props e UI/UX). |
| **`criar-personagem`** | *(Opcional — requer Humanoit MCP)* Cria personagem humanoide 3D a partir de referência limpa (`*_base_clean.png`). |
| **`godot-project-bibles`** | Cria e audita `.bibles/` + `.project_brain/` (história, personagens, cenários, UI/UX, prompts e inventário P0/P1/P2). |
| **`godot-free-assets`** | Busca e baixa apenas assets gratuitos (`CC0`/`CC-BY`/`MIT`) para `.assets-downloads/`, registrando licenças em `res://assets/CREDITS.md`. |
| **`godot-builder`** | Automatiza cenas, `TileMapLayer`, `GridMap`, `MeshLibrary`, navegação e checagens headless. |
| **`godot-agent-vision`** | Tira screenshots em WebP com orçamento controlado para revisão visual. |
| **`godot-2d-auditor`** / **`godot-3d-auditor`** | Subagentes auditores especializados em Godot 4.8+ (2D e 3D/VR). |
| **`godot-analyst`** / **`godot-auditor`** | Avaliação de arquitetura/saúde (`Anara`) e *never-lists*/vazamentos (`Aurelius`). |
| **`godot-version-migration`** | Migração segura de projetos Godot `1.x` / `2.x` / `3.x` / `4.x` para `4.8 Stable`. |

### Pipeline Oficial (5 Fases)

1. **Fase 1 — Entrevista & Bíblias (`.bibles/` + `.project_brain/`):** rode `/grill-me godot-interview` → valide com `init_bibles.py audit`.
2. **Fase 2 — Referências Visuais (Opcional, `.references/`):** imagens de estilo/turnaround (sempre com `.gdignore` e no `.gitignore`).
3. **Fase 3 — Staging Universal (`.assets-downloads/`):** **TUDO** que for criado ou baixado (**Humanoit**, **`TRELLIS.2`**, **Kimodo**, **Google Flow** ou **Assets Free**) entra primeiro em `<projeto>/.assets-downloads/` (com `.gdignore` e no `.gitignore`).
4. **Fase 4 — Construção & Promoção Sob Demanda (`Feature-Slice Lock`):** construa **um bloco fechado por vez** (`Player → Inimigo → Chefe → Cenário → UI → Integração`), puxando de `.assets-downloads/` **apenas os arquivos necessários para o bloco ativo** e validando com `--headless --check-only` + prints (`godot-agent-vision`).
5. **Fase 5 — Auditoria Final:** execute `godot-2d-auditor` ou `godot-3d-auditor` + validação final `F5`/`F6` na Godot.

---

## 🧩 Fluxos Opcionais (Instale/Use Só o Que Precisar!)

> **Nenhum fluxo pago ou de nuvem é obrigatório.** Você pode criar jogos completos usando apenas o núcleo do plugin + assets gratuitos (`godot-free-assets`).

### 1. Google Flow — Arte Conceitual, Sprites 2D, Vídeo & Áudio (Opcional)
- **Para que serve:** gerar moodboards, fichas mestre, cenários limpos, UI/UX (`Nano Banana 3`), animações 2D em tira ou **Vídeo → Extrator** (`Flow Video` com travas anti-deformação) e trilhas/SFX (`Flow Music`).
- **Como usar/instalar o fluxo:** não exige instalação local — basta usar no navegador com o catálogo gerado automaticamente em `.bibles/` (`19-catalogo-prompts-google-flow.md` ou `05-prompts-referencias.md`).
  - Salve **referências visuais** em `<projeto>/.references/`.
  - Salve **sprites/áudios finais extraídos** em `<projeto>/.assets-downloads/animações/` e `<projeto>/.assets-downloads/SFX/`.
  - Guia completo no plugin: `skills/godot-project-bibles/references/nano-banana-3-flow-guide.md` e `prompt-blueprints-2d-3d.md`.
- **Alternativa gratuita:** pacotes `CC0`/`CC-BY` via `godot-free-assets` (Kenney, itch.io free, OpenGameArt, Freesound).

### 2. Humanoit MCP — Criação de Personagens 3D Humanoides (Opcional)
- **Repositório oficial:** **[github.com/azakhary/humanoit](https://github.com/azakhary/humanoit)** *(open-source, licença **MIT** — editor 3D para escultura de corpo/rosto, cabelo por fios, roupas e animação)*.
- **Para que serve:** modelar o **corpo base limpo (`char_XX_*_base_clean.png`)** e roupas modulares via MCP local, exportando `.glb` para `<projeto>/.assets-downloads/characters/<personagem_id>/`.
- **Como instalar o fluxo opcional:** adicione ao `mcp_config.json` do seu agente (ajustando `<HUMANOIT_DIR>` para a sua pasta local do Humanoit):
  ```json
  {
    "mcpServers": {
      "humanoit": {
        "command": "node",
        "args": [
          "<HUMANOIT_DIR>/mcp/server.mjs",
          "http://localhost:5848"
        ]
      }
    }
  }
  ```
- **Como usar:** digite **`criar-personagem`** — o agente verifica se a porta `5848` está ativa, pergunta antes de iniciar o servidor, pede o código de pareamento (`Settings → Integrations → AI assistant (MCP)`) e cria o personagem passo a passo.
- **Alternativa gratuita:** personagens `CC0`/rigados de Quaternius, itch.io free ou Mixamo.

### 3. NVIDIA Kimodo 3D — Animações 3D Humanoides no Google Colab (Opcional)
- **Template pronto:** `skills/godot-project-bibles/templates/kimodo_godot_animations.ipynb` + `kimodo_soma_bonemap.tres` + `mixamo_bonemap.tres`.
- **Requisito de plano / hardware:** **Google Colab Pro (ou AI Pro+)** com **`L4`** *(22,5 GB VRAM, recomendado)* ou **`T4 High-RAM`** *(51 GB RAM / 15 GB VRAM, encoder em CPU/RAM)*.
  - ⚠️ **Não funciona na T4 grátis (~12,7 GB RAM)** — falta RAM do sistema ao carregar o encoder.
- **Como instalar e usar (`kimodo_godot_animations.ipynb`):**
  1. No **Hugging Face** (conta gratuita): aceite a licença de `meta-llama/Meta-Llama-3-8B-Instruct`, verifique acesso a `nvidia/Kimodo-SOMA-RP-v1.2` e crie um token **`Read`**.
  2. Abra [colab.research.google.com](https://colab.research.google.com/) → **Upload Notebook** → selecione `skills/godot-project-bibles/templates/kimodo_godot_animations.ipynb`.
  3. Em **Runtime → Alterar tipo de ambiente de execução**, escolha **`L4`** (ou `T4 High-RAM`).
  4. Na aba lateral **Secrets (ícone 🔑)**, adicione `HF_TOKEN` com o seu token `Read` e ative o acesso ao notebook.
  5. Execute as células para abrir o **Gradio Studio**: cole os prompts de 5 partes gerados em `.bibles/*-prompts-animacoes-3d-kimodo.md`, aprove visualmente (vistas 3/4 + lateral), baixe o `.zip` (exclusivo **`.glb`**, sem `.bvh`/`.npz`) e salve em `<projeto>/.assets-downloads/characters/<personagem_id>/`.
  6. Peça ao agente para aplicar retarget (`SkeletonProfileHumanoid`) usando os `BoneMap`s em `templates/` e promover para `res://assets/characters/<personagem_id>/`.
- **Alternativa gratuita (sem Colab Pro):** Mixamo, Quaternius ou pacotes gratuitos de animação via `godot-free-assets`.

### 4. `TRELLIS.2` Q8 (`trellis.cpp`) — Props & Equipamentos 3D PBR `.glb` (Opcional)
- **Template pronto:** `skills/godot-project-bibles/templates/trellis2_q8_kaggle_props.ipynb`.
- **Requisito:** **100% gratuito no Kaggle (`GPU T4 x2`)** *ou* **`T4` padrão do Google Colab (12,7 GB RAM)** — **não precisa de High-RAM nem de token do Hugging Face!**
- **Licenças comerciais limpas:** `TRELLIS.2-4B` (**MIT**), `BiRefNet` (**MIT** — nunca usa `RMBG`, que é `CC BY-NC 4.0`), `DINOv3` (`timm` ungated, Meta DINOv3 License).
- **Como instalar e usar no Kaggle (grátis — 30 h/semana):**
  1. Acesse [kaggle.com/code](https://www.kaggle.com/code) → **New Notebook → File → Import Notebook** → envie `skills/godot-project-bibles/templates/trellis2_q8_kaggle_props.ipynb`.
  2. Em **Settings**: **`Accelerator: GPU T4 x2`** e **`Internet: On`** (exige conta verificada por SMS).
     - *Nota sobre contas novas:* o Kaggle exibe *"Your account is too new to use accelerators"* até concluir verificação por telefone + período de carência anti-abuso (geralmente 1–7 dias).
  3. Execute a **Célula 1** (baixa `trellis.cpp` CUDA + ~9,31 GiB `Q8` em `/tmp/trellis_studio/` sem lotar os ~20 GB da aba *Output* do Kaggle; compila da fonte automaticamente se o driver exigir) e a **Célula 2** (abre o **Gradio Studio Pro Dark**).
  4. Use a aba **Single / Multi-View 360°** ou **Lote (`T4 x2` paralelo)** com imagens geradas no padrão de 7 blocos (`17b-*` / `05b-*`, fundo `#D9D9D9`, sem fumaça/glow). Teste em `res=512` e gere a `seed` final em `res=1024`.
  5. Aprove no preview 3D (`gr.Model3D`), exporte o `.zip` e salve em `<projeto>/.assets-downloads/props_trellis2/`.
- **Como usar no Google Colab (se preferir ou enquanto o Kaggle libera a conta):**
  1. Abra o mesmo `trellis2_q8_kaggle_props.ipynb` no Colab → **`T4 GPU`** (padrão serve!).
  2. Rode a **Célula 1** e a **Célula 2**.
  3. *Dicas reais:* o `trellis.cpp` em `Q8` usa **~1,7 GiB de VRAM por estágio** com **100% `GPU-Util` / 70W TDP** (~240 s em `res=1024`). Como o processo fecha ao concluir, o Colab pode exibir um aviso falso de *"não está usando a GPU"* — **apenas feche o aviso (`×`), não mude para ambiente padrão**. Caso a conexão do Gradio caia, clique no botão **`🔄`** para recarregar qualquer `.glb` já salvo no disco.
- **Alternativa gratuita / offline:** `godot-free-assets` (Kenney, Quaternius, Poly Haven, Poly Pizza, ambientCG, itch.io free).

---

## ✅ Boas Práticas de Uso

- **Sempre comece pelas Bíblias (Fase 1):** não pule direto para gerar assets ou programar cenas — `.bibles/` evita contradições, *softlocks* e retrabalho visual.
- **Staging Universal rigoroso:** mantenha `.bibles/`, `.references/` e `.assets-downloads/` com **`.gdignore`** (e `.references/` + `.assets-downloads/` no **`.gitignore`**). Nunca jogue `.assets-downloads/` inteiro dentro de `res://assets/`.
- **Em 3D, corpo base separado de itens:** gere a referência do personagem **sem roupas/armaduras/armas** (`*_base_clean.png`) e cada item em prompt próprio (`item_*`) — depois reúna tudo em `res://assets/characters/<personagem_id>/` (mesh + `bonemap` + `animations/*.glb` + `animation_library.res` + `items/*.glb`).
- **Um bloco por vez (`Feature-Slice Lock`):** finalize e valide `Player` antes de partir para `Inimigo`, `Chefe`, `Cenário` e `UI`.
- **Nunca feche o editor Godot aberto pelo usuário:** use `Godot_v4.8_console.exe --headless --check-only` para checar scripts sem interromper a sessão gráfica; deixe o editor reimportar em foco.
- **GDScript 2.0 estrito & `Signal Up, Call Down`:** declare tipos explícitos em variáveis, coleções (`Array[T]`, `Dictionary[K, V]`) e retornos, e evite `get_parent().get_parent()`.
- **Licenças & créditos:** registre todo asset de terceiros em `res://assets/CREDITS.md` e evite `CC BY-NC` (como `RMBG`) em jogos comerciais.
- **Validação visual & segurança:** use `godot-agent-vision` para conferir escala/UI/iluminação em WebP, e **nunca** use `str_to_var()` / `get_var(true)` em saves ou dados externos.

---

## 🗂️ Estrutura do Repositório

```text
godot-suite-plugin/
├── plugin.json                 # Manifesto do plugin (v1.0.0)
├── hooks.json                  # Hooks automáticos (SessionStart, PostToolUse, Stop)
├── hooks/                      # Scripts Python stdlib (radar + quality gate GDScript)
├── rules/AGENTS.md             # Regras globais, !comandos, pipeline e Staging Universal
├── agents/                     # godot-2d-auditor.md e godot-3d-auditor.md
├── assets/logo.png             # Logo do plugin
├── CHANGELOG.md                # Histórico de versões
└── skills/                     # 65 skills especializadas
    ├── godot-interview/        # /grill-me godot-interview
    ├── criar-personagem/       # Humanoit MCP (opcional)
    ├── godot-free-assets/      # Staging + stage_asset_pack.py + CREDITS.md
    ├── godot-project-bibles/   # init_bibles.py + guias + templates/
    │   ├── references/         # Flow, Kimodo, TRELLIS.2 Q8, blueprints e entrevista
    │   └── templates/          # Notebooks (.ipynb) e BoneMaps (.tres) prontos
    └── ...                     # Core 2D/3D, 27 gêneros, 5 plataformas, QA e migração
```

## 📜 Licença & Avisos de Terceiros

- Este plugin é distribuído sob a **[Apache License 2.0](LICENSE)** (`Copyright 2026 Jean Amaral`).
- Ferramentas, bibliotecas e modelos opcionais referenciados (Godot Engine, Humanoit, `TRELLIS.2`, `BiRefNet`, `DINOv3`, NVIDIA Kimodo, Meta Llama 3, etc.) seguem suas próprias licenças — veja **[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)**.

## ☕ Apoie o Projeto

Se este plugin te ajudou a estruturar ou acelerar seu jogo na Godot, deixe uma ⭐ no repositório, compartilhe com outros devs ou pague um café:

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/J1Z52D6HLV)
