"""Project Bible initializer and cross-check auditor for Godot 4.8+ projects.

Subcommands:
  init   Create <project>/.bibles/ (.gdignore + Nano Banana 3 & Kimodo 3D prompt guides) and .project_brain/
  audit  Verify .gdignore, 00-indice.md, UI/UX, assets, concept/character/2D-or-3D-anim prompts, and unresolved markers
"""

from __future__ import annotations

import argparse
import datetime as dt
import re
import sys
from pathlib import Path

CAMPAIGN_BASE_FILES: list[tuple[str, str]] = [
    ("00-indice.md", "Índice Mestre das Bíblias"),
    ("01-historia.md", "Bíblia de História, Cânone e Cronologia"),
    ("02-personagens.md", "Bíblia de Personagens e Silhuetas"),
    ("03-cenarios-ato-1.md", "Cenários e Level Design — Ato I"),
    ("08-colecionaveis-fitas.md", "Colecionáveis Narrativos / Fitas"),
    ("09-documentos.md", "Documentos Legíveis e Pistas"),
    ("10-dialogos.md", "Roteiro e Estrutura de Diálogos"),
    ("11-puzzles-e-flags.md", "Puzzles, Flags e Matriz de Finais"),
    ("12-assets-por-ato.md", "Inventário de Assets e Orçamentos"),
    ("13-diario-ou-codice.md", "Diário / Códice do Protagonista"),
    ("14-prologo-ou-extras.md", "Prólogo Opcional / Extras"),
    ("15-prompts-cenarios-ato-1.md", "Prompts Nano Banana 3 — Cenários Limpos"),
    ("16-prompts-arte-conceitual.md", "Prompts Nano Banana 3 — Arte Conceitual & Moodboards"),
    ("17-prompts-personagens.md", "Prompts Nano Banana 3 — Personagens & Turnarounds"),
    ("19-catalogo-prompts-google-flow.md", "Catálogo Mestre Google Flow — Todos os Prompts (Personagens, Props, Backgrounds & Ambientação)"),
    ("20-ui-ux-direcao.md", "Direção de UI/UX, Telas e Fluxos"),
    ("21-prompts-ui-ux.md", "Prompts Nano Banana 3 — Referência Visual UI/UX"),
]

COMPACT_BASE_FILES: list[tuple[str, str]] = [
    ("00-indice.md", "Índice Mestre das Bíblias"),
    ("01-visao-regras-e-progressao.md", "Visão, Regras do Mundo e Progressão"),
    ("02-personagens-entidades-e-dialogos.md", "Personagens, Entidades e Diálogos"),
    ("03-cenarios-e-ui-ux.md", "Cenários, Escalas e Direção UI/UX"),
    ("04-assets-inventario.md", "Inventário de Assets, Orçamento e Licenças"),
    ("05-prompts-referencias.md", "Prompts Nano Banana 3 — Conceito, Personagens, Cenários & UI/UX"),
]

ANIM_2D_CAMPAIGN_ENTRY = ("18-prompts-animacoes-2d.md", "Prompts Nano Banana 3 — Animações & Sprite Sheets 2D")
ANIM_2D_COMPACT_ENTRY = ("06-prompts-animacoes-2d.md", "Prompts Nano Banana 3 — Animações & Sprite Sheets 2D")
ANIM_3D_CAMPAIGN_ENTRY = ("18-prompts-animacoes-3d-kimodo.md", "Prompts Kimodo (Colab) — Animações 3D .glb & Retarget Godot 4.8")
ANIM_3D_HYBRID_CAMPAIGN_ENTRY = ("18b-prompts-animacoes-3d-kimodo.md", "Prompts Kimodo (Colab) — Animações 3D .glb & Retarget Godot 4.8")
ANIM_3D_COMPACT_ENTRY = ("06-prompts-animacoes-3d-kimodo.md", "Prompts Kimodo (Colab) — Animações 3D .glb & Retarget Godot 4.8")
ANIM_3D_HYBRID_COMPACT_ENTRY = ("07-prompts-animacoes-3d-kimodo.md", "Prompts Kimodo (Colab) — Animações 3D .glb & Retarget Godot 4.8")
PROPS_3D_CAMPAIGN_ENTRY = ("17b-prompts-props-equipamentos-3d-trellis2.md", "Prompts TRELLIS.2 Q8 (Kaggle/Colab) — Props & Equipamentos 3D PBR .glb")
PROPS_3D_COMPACT_ENTRY = ("05b-prompts-props-equipamentos-3d-trellis2.md", "Prompts TRELLIS.2 Q8 (Kaggle/Colab) — Props & Equipamentos 3D PBR .glb")

UNRESOLVED_RE = re.compile(r"\b(?:TODO|TBD|FIXME)\b|\?\?\?|(?i:\[(?:a definir|em aberto|rascunho|talvez)\])")


def today_iso() -> str:
    return dt.date.today().isoformat()


def ensure_file(path: Path, content: str) -> str:
    if path.exists():
        return "exists"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")
    return "created"


def resolve_profile_files(profile: str, dimension: str) -> list[tuple[str, str]]:
    files = list(CAMPAIGN_BASE_FILES if profile == "campaign" else COMPACT_BASE_FILES)
    to_insert: list[tuple[str, str]] = []
    if dimension == "2d":
        to_insert.append(ANIM_2D_CAMPAIGN_ENTRY if profile == "campaign" else ANIM_2D_COMPACT_ENTRY)
    elif dimension == "3d":
        to_insert.extend(
            [PROPS_3D_CAMPAIGN_ENTRY, ANIM_3D_CAMPAIGN_ENTRY]
            if profile == "campaign"
            else [PROPS_3D_COMPACT_ENTRY, ANIM_3D_COMPACT_ENTRY]
        )
    elif dimension == "hybrid":
        if profile == "campaign":
            to_insert.extend([PROPS_3D_CAMPAIGN_ENTRY, ANIM_2D_CAMPAIGN_ENTRY, ANIM_3D_HYBRID_CAMPAIGN_ENTRY])
        else:
            to_insert.extend([PROPS_3D_COMPACT_ENTRY, ANIM_2D_COMPACT_ENTRY, ANIM_3D_HYBRID_COMPACT_ENTRY])

    if to_insert:
        if profile == "campaign":
            idx = next((i + 1 for i, (name, _) in enumerate(files) if name.startswith("17-")), len(files))
            for offset, entry in enumerate(to_insert):
                files.insert(idx + offset, entry)
        else:
            idx = next((i + 1 for i, (name, _) in enumerate(files) if name.startswith("05-")), len(files))
            for offset, entry in enumerate(to_insert):
                files.insert(idx + offset, entry)
    return files


def build_index_template(
    title: str,
    profile: str,
    dimension: str,
    genre: str,
    style: str,
    files: list[tuple[str, str]],
) -> str:
    rows = "\n".join(f"| `{fname}` | {desc} | Rascunho |" for fname, desc in files if fname != "00-indice.md")
    notes: list[str] = []
    if dimension in ("2d", "hybrid"):
        notes.append(
            "\n- **Pipeline 2D / Sprite Sheets:** obrigatório preencher o guia de animações 2D (`*-prompts-animacoes-2d.md`) alinhado ao estilo e ao gênero antes de gerar sprites no Flow."
        )
    if dimension in ("3d", "hybrid"):
        notes.append(
            "\n- **Pipeline 3D / Props & Equipamentos (`TRELLIS.2` Q8 → `.glb` PBR):** obrigatório preencher `*-prompts-props-equipamentos-3d-trellis2.md` com todos os itens/props separados do corpo base do personagem (7 blocos de detalhe, `#D9D9D9`, `BiRefNet MIT`, sem RMBG)."
        )
        notes.append(
            "\n- **Pipeline 3D / Kimodo (Colab → `.glb`):** obrigatório preencher o guia de animações 3D (`*-prompts-animacoes-3d-kimodo.md`) com prompts em frase única (inglês), durações e plano de retarget (`SkeletonProfileHumanoid`)."
        )
    anim_note = "".join(notes)
    return (
        f"# {title} — Bíblias do Projeto\n\n"
        f"**Versão:** 1.0  \n"
        f"**Data:** {today_iso()}  \n"
        f"**Perfil:** `{profile}`  \n"
        f"**Dimensão:** `{dimension}`  \n"
        f"**Gênero:** {genre}  \n"
        f"**Estilo Artístico Canônico:** {style}  \n"
        f"**Motor / Modelo Visual:** Godot 4.8+ & Nano Banana 3 (Google Flow)  \n"
        f"**Status:** Fase 1 (Em elaboração — concluir antes de pesquisar assets ou construir cenas)\n\n"
        f"## Arquivos\n\n"
        f"| Arquivo | Conteúdo | Estado |\n"
        f"| :--- | :--- | :--- |\n"
        f"{rows}\n\n"
        f"## Ordem de leitura para implementar\n\n"
        f"1. História/visão (`01-*`) e regras/flags (`11-*` ou `01-*`).\n"
        f"2. UI/UX (`20-ui-ux-direcao.md` ou `03-*`) e personagens (`02-*`).\n"
        f"3. Cenários técnicos (`03–07`), inventário (`12-*`/`04-*`) e guias de prompts Nano Banana 3 (`15–21` ou `05–06`).{anim_note}\n\n"
        f"## Princípios do Projeto\n\n"
        f"1. Definir primeiro o cânone, escalas, flags e UI/UX antes de baixar assets ou programar cenas.\n"
        f"2. Separar especificações técnicas (escalas, props, luz, áudio) dos guias de prompts otimizados para Nano Banana 3 no Google Flow.\n"
        f"3. Gerar referências visuais em sequência hierárquica no Flow (**Arte Conceitual → Ficha Mestre do Personagem → Animações/Variações & Cenários via Ingredients → UI/UX**) e salvar em `.references/`.\n"
        f"4. Zero softlock: toda tranca ou código tem pista rastreável e alternativa segura.\n\n"
        f"## Cânone em Uma Página\n\n"
        f"- **Cenário / Ambientação:** <descrever>\n"
        f"- **Gênero / Câmera / Motor:** Godot 4.8+ (`{dimension}`), {genre}\n"
        f"- **Estilo & Paleta HEX Mestre:** {style}\n"
        f"- **Protagonista:** <descrever>\n"
        f"- **Escopo / Finais:** <descrever>\n"
    )


def _prompt_block_skeleton(asset_id: str, ratio: str, resolution: str, background: str, ingredients: str) -> str:
    return (
        f"### `{asset_id}`\n"
        f"- **Arquivo Alvo em `.references/`:** `{asset_id}.png`\n"
        f"- **Configuração Google Flow (Nano Banana 3):** Aspect `{ratio}` | Resolução `{resolution}` | Fundo `{background}`\n"
        f"- **Ingredients (Multi-Referência):** {ingredients}\n"
        f"- **Checklist de Cânone:**\n"
        f"  - Paleta HEX travada: `<#HEX_PRIMARIA>`, `<#HEX_SECUNDARIA>`, `<#HEX_ACENTO>`\n"
        f"  - Regra de separação visual / escala: `<detalhar>`\n"
        f"- **Prompt Final (Inglês — Nano Banana 3 / Prosa Natural):**\n"
        f"```text\n"
        f"<Escrever briefing completo em inglês natural contínuo (70–130 palavras): propósito da peça, sujeito e proporções, materiais e códigos #HEX exatos, iluminação/atmosfera, câmera/enquadramento e negação semântica positiva (sem tags soltas e sem --ar/--no).>\n"
        f"```\n"
        f"- **Critério de Aprovação / Mask Tool:** `<o que conferir antes de salvar ou corrigir com máscara>`\n"
    )


def build_stub(title: str, fname: str, desc: str, dimension: str, genre: str, style: str) -> str:
    if "historia" in fname or "visao" in fname:
        body = (
            "\n## 1. Identidade & Limites de Conteúdo\n\n"
            f"- **Gênero & Dimensão:** {genre} (`{dimension}`)\n"
            f"- **Direção Estética:** {style}\n"
            "- **Classificação / Limites explícitos:** <listar o que nunca aparece>\n"
            "- **Logline & Tema central:** <resumo>\n"
            "- **Referências de tom:** <obras>\n\n"
            "## 2. Cronologia Unificada & Finais\n\n"
            "| Data / Marco | Evento | Personagens / Idades |\n"
            "| :--- | :--- | :--- |\n"
            "| <data> | <evento> | <idades coerentes> |\n"
        )
    elif "personagens" in fname and "prompts" not in fname:
        body = (
            "\n## 1. Princípios de Design & Leitura\n\n"
            f"- Estilo visual obrigatório: **{style}** em projeção **`{dimension}`** ({genre}).\n"
            "- Cada personagem precisa de **identidade fechada** (sexo/gênero, idade, raça/espécie), **silhueta única**, **paleta HEX exata** e **kit claro de habilidades**.\n\n"
            "## 2. Guia Rápido, Demografia, Escala & Paletas\n\n"
            "| Personagem | Papel | Sexo / Gênero | Idade | Raça / Espécie | Escala | Cor Dominante | Acessório-Assinatura |\n"
            "| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |\n"
            "| <nome> | <protagonista/inimigo/chefe> | <M/F/NB> | <idade> | <espécie> | <ex.: 1.75m ou 64x64 px> | `#000000` | <acessório> |\n\n"
            "## 3. Ficha Completa do Personagem (Concepção & Gameplay)\n\n"
            "### Identidade & Aparência Física\n"
            "- **Nome / Origem:** <nome completo, origem, linhagem ou raça>\n"
            "- **Porte, Rosto & Cabelo:** <estatura, pele, olhos, cabelo, marcas/cicatrizes>\n"
            "- **Vestuário em Camadas & `#HEX`:** <peças, materiais, armas visíveis, cores HEX>\n\n"
            "### Personalidade, Arco & Voz\n"
            "- **Traços & Motivação:** <temperamento, objetivo, fraqueza trágica, tom nos diálogos>\n\n"
            "### Habilidades, Mobilidade & Combate\n"
            "- **Movimentação Base:** <idle, andar, correr, pular, agachar, dash/esquiva>\n"
            "- **Ataques & Combos:** <arma/estilo principal, combos, alcance>\n"
            "- **Skills / Magias / Gadgets:** <habilidades especiais, custo/cooldown, impacto visual>\n"
        )
    elif "cenarios" in fname and "prompts" not in fname:
        scale_hint = (
            "largura/altura em `px` e tamanho de célula do `TileMapLayer` + profundidade das camadas `Parallax2D`"
            if dimension == "2d"
            else "largura de ruas/salas em metros, pé-direito, distância focal e modularidade 3D (`GridMap` / kits)"
        )
        body = (
            "\n## 1. Mapa Topológico (ASCII) & Escalas\n\n"
            "```text\n[Área A] -- [Área B] -- [Área C]\n```\n\n"
            f"- **Escalas (`{dimension}`):** {scale_hint}.\n\n"
            "## 2. Partes do Cenário\n\n"
            "### Parte 1 — <Nome>\n"
            "- **Função / Planta / Arquitetura:** <descrever>\n"
            "- **Materiais & Paleta HEX:** <cores hex e texturas>\n"
            "- **Props (lista fechada):** <listar>\n"
            "- **Iluminação / Áudio / Gameplay:** <descrever>\n"
        )
    elif "puzzles" in fname:
        body = (
            "\n## 1. Regras Anti-Softlock\n\n"
            "1. Toda pista visual ou documental está próxima e relível.\n"
            "2. Falha suave: nenhum final ou passagem depende de um único item consumível perdível.\n\n"
            "## 2. Tabela de Flags & Desfechos\n\n"
            "| Flag | Tipo | Onde Muda | Impacto |\n"
            "| :--- | :--- | :--- | :--- |\n"
            "| <flag> | `bool` | <cena/puzzle> | <efeito> |\n"
        )
    elif "ui-ux" in fname and "prompt" not in fname:
        body = (
            "\n## 1. Identidade Visual da Interface (Anti-Slop)\n\n"
            f"- **Contexto do Projeto:** {genre} (`{dimension}`) — estilo **{style}**.\n"
            "- **Superfícies:** scrims escuros limpos e divisórias finas de `1 px` (evitar bordas pesadas, gradientes neon/roxos genéricos ou cards redundantes).\n"
            "- **Tipografia (`TYPE-DISPLAY-HUD-SPLIT`):** Sans-Serif limpa para botões/menus, Monoespaçada tabular para números/HP/munição/timers e Display apenas no título principal.\n"
            "- **Paleta Semântica:** Fundo fosco, linha `1 px`, acento primário de foco (`3 px` barra lateral ou cantoneiras), texto principal (`>= 4.5:1`), alerta e perigo.\n\n"
            "## 2. Mapa de Telas, Fluxos e Estados (`AFF-*`)\n\n"
            "| Tela | Objetivo | Gatilho | Prioridade |\n"
            "| :--- | :--- | :--- | :--- |\n"
            "| `TitleScreen` | Entrada e acesso a saves/opções | Boot | P0 |\n"
            "| `GameHUD` | Vitais, equipamento e prompt contextual | Gameplay | P0 |\n"
            "| `PauseSettingsMenu` | Pausa, controles, idioma e acessibilidade | `Esc`/`Start` | P0 |\n\n"
            "- **Estados obrigatórios:** `normal`, `hover`, `focus` (navegação completa via `focus_neighbor_*` teclado/gamepad), `disabled`, `alert`.\n"
            "- **Higiene `Control`:** `MOUSE_FILTER_IGNORE` em containers/decorativos e `STOP` apenas em controles interativos/modais.\n"
        )
    elif "arte-conceitual" in fname:
        body = (
            "\n## 1. Regras para Arte Conceitual no Nano Banana 3 (Google Flow)\n\n"
            f"- **Estilo Canônico:** {style} | **Dimensão:** `{dimension}` | **Gênero:** {genre}.\n"
            "- Gere estas peças **antes** de cenários e personagens para congelar clima, materiais, contraste figura-fundo e paleta `#HEX`.\n"
            "- Utilize prosa em inglês contínua, especificando plano próximo/médio/fundo, luz principal e códigos HEX.\n\n"
            "## 2. Prompts de Arte Conceitual\n\n"
            + _prompt_block_skeleton(
                "concept_01_world_moodboard",
                "16:9",
                "2K",
                "Cena cheia",
                "Nenhum (peça fundadora do estilo)",
            )
            + "\n"
            + _prompt_block_skeleton(
                "concept_02_scale_and_materials",
                "16:9",
                "2K",
                "Cena cheia / estudo técnico",
                "Ingredient 1 = concept_01_world_moodboard.png",
            )
        )
    elif "prompts-personagens" in fname:
        if dimension in ("3d", "hybrid"):
            body = (
                "\n## 1. Protocolo de Consistência 3D (Corpo Base Limpo vs. Itens Separados)\n\n"
                "- **Regra Estrita para 3D / Humanoit:** na imagem de referência principal (`char_XX_base_clean`), gere **SOMENTE o personagem** — **sem roupas, sem armaduras, sem capas, sem cintos, sem mochilas, sem armas e sem acessórios** (turnaround ortográfico: Frente, Perfil Direito, Costas e 3/4 em A-pose/T-pose neutra, fundo sólido `#7F8590`).\n"
                "- **Itens separados (`item_XX_*`):** toda roupa, armadura, capa, bota, luva, capacete, acessório e arma **deve ter seu próprio prompt isolado** (sem o corpo do personagem), descrevendo materiais PBR e códigos `#HEX`.\n"
                "- *(Opcional)* Após aprovar base + itens, pode-se gerar `char_XX_dressed_ref` apenas como guia visual de montagem.\n\n"
                "## 2. Prompts — Corpo Base Limpo (Sem Roupas / Sem Armadura)\n\n"
                + _prompt_block_skeleton(
                    "char_01_protagonista_base_clean",
                    "16:9",
                    "2K",
                    "Neutro sólido #7F8590",
                    "Ingredient 1 = concept_01_world_moodboard.png",
                )
                + "\n## 3. Prompts — Itens, Roupas, Armaduras & Armas (Isolados)\n\n"
                + _prompt_block_skeleton(
                    "item_01_protagonista_traje_base",
                    "16:9",
                    "2K",
                    "Neutro sólido #7F8590 (ou Transparente RGBA PNG)",
                    "Ingredient 1 = concept_01_world_moodboard.png",
                )
                + "\n"
                + _prompt_block_skeleton(
                    "item_02_protagonista_armadura_ou_arma",
                    "16:9",
                    "2K",
                    "Neutro sólido #7F8590 (ou Transparente RGBA PNG)",
                    "Ingredient 1 = concept_01_world_moodboard.png",
                )
            )
        else:
            body = (
                "\n## 1. Protocolo de Consistência no Nano Banana 3 (Flow)\n\n"
                "- **Formato Obrigatório (2d):** gerar a Ficha Mestre contendo **perspectiva exata de gameplay 2D (side-profile +X ou 3/4 top-down cardinal) + 3 expressões faciais** em fundo neutro sólido (`#7F8590`) ou RGBA transparente.\n"
                "- Ancorar todos os detalhes físicos, camadas de vestuário e códigos `#HEX` pelo nome próprio do personagem para travar identidade via **Ingredients**.\n\n"
                "## 2. Prompts de Fichas Mestre de Personagens\n\n"
                + _prompt_block_skeleton(
                    "char_01_protagonista_sheet",
                    "16:9",
                    "2K",
                    "Neutro sólido #7F8590",
                    "Ingredient 1 = concept_01_world_moodboard.png",
                )
            )
    elif "props-equipamentos-3d-trellis2" in fname:
        mood_ref = "concept_01_world_moodboard.png" if fname.startswith("17b-") else "concept_01_moodboard.png"
        body = (
            "\n## 1. Pipeline Oficial — Props & Equipamentos 3D (`TRELLIS.2` Q8 → `.glb` PBR)\n\n"
            f"- **Gênero & Estilo:** {genre} — **{style}**.\n"
            "- **Escopo:** **100% dos props, armas, escudos, armaduras rígidas, móveis, itens e equipamentos estáticos**, criados **separadamente do corpo base** do personagem (`char_XX_*_base_clean` no Humanoit). Sem *rig* e sem animações.\n"
            "- **Guia Completo & Template do Plugin:** `godot-project-bibles/references/trellis2-3d-props-guide.md` (`templates/trellis2_q8_kaggle_props.ipynb`).\n"
            "- **Licenças Comerciais Limpas:** `TRELLIS.2-4B` (**MIT**) + `BiRefNet` (**MIT** — **proibido usar `RMBG` CC BY-NC 4.0!**) + `DINOv3` (`timm` ungated, Meta DINOv3 License).\n"
            "- **Hardware Real:** **Kaggle `GPU T4 x2`** (grátis, 2 props em paralelo no lote) ou **Colab `T4` padrão** (12,7 GB RAM / 15 GB VRAM, ~1,7 GiB pico VRAM por estágio, ~240 s em `res=1024`).\n"
            "- **Estratégia:** testar silhueta/seed em **`res=512` (`steps=8`)** → gerar versão final em **`res=1024` (`steps=12`)** (`1536` só para peça hero).\n\n"
            "## 2. Organização Obrigatória de Pastas na Godot 4.8\n\n"
            "- Itens/armas/equipamentos **exclusivos de um personagem:** `res://assets/characters/<personagem_id>/items/<item_name>.glb`\n"
            "- Props interativos reutilizáveis (baús, poções, chaves): `res://assets/props/<prop_name>.glb`\n"
            "- Props estáticos de cenário/bioma (móveis, altares, estátuas): `res://assets/environment/props/<prop_name>.glb`\n\n"
            "## 3. Arquitetura Obrigatória de Cada Prompt (7 Blocos — Máximo Detalhe)\n\n"
            "Escrever cada prompt em **prosa contínua em inglês (90–160 palavras)** otimizada para **Nano Banana 3 → `TRELLIS.2` Q8**:\n"
            "1. **Objeto único isolado & margem:** 1 objeto completo centralizado com **15–20% de margem vazia** em volta de pontas/cabo.\n"
            "2. **Ângulo 3/4 frontal leve:** revela silhueta + espessura lateral (evita perfil 100% chapado).\n"
            "3. **Solidez & anti-buraco:** lâminas/rebites/alças *chunky*, couro enrolado apertado — **proibido** correntes ultrafinas, panos soltos, vidro transparente ou peças flutuando.\n"
            "4. **Anatomia parte-a-parte:** detalhar sub-peças reais (ex.: `blade, fuller groove, bevel edge, riveted socket collar, shaft, grip wrap, pommel`).\n"
            "5. **Materiais PBR & `#HEX`:** códigos `#HEX`, *roughness* (fosco/acetinado/brilhante), oxidação, pátina, riscos, veios de madeira e costuras.\n"
            "6. **Luz de estúdio neutra & fundo sólido:** luz difusa uniforme em **`#D9D9D9`** (ou `#7F8590` / RGBA PNG), **sem sombra no chão**, **sem mãos/manequim/suporte**.\n"
            "7. **Restrições semânticas anti-ruído 3D:** zero fumaça, zero chamas/partículas mágicas, zero *bloom* forte, zero texto/marca-d'água.\n\n"
            "## 4. Matriz de Props & Equipamentos 3D\n\n"
            "| ID (`snake_case`) | Categoria | Pasta Godot | Aspect (Flow) | `res` Teste → Final | `atlas` | Textura | Prioridade | Seed Aprovada |\n"
            "| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |\n"
            "| `item_01_arma_principal` | Arma | `characters/player/items` | `9:16` | `512` → `1024` | `2048` | `WebP` | `P0` | `-` |\n"
            "| `item_02_escudo_ou_elmo` | Equipamento | `characters/player/items` | `1:1` | `512` → `1024` | `2048` | `WebP` | `P1` | `-` |\n"
            "| `prop_01_interativo_base` | Prop | `props` | `4:3` | `512` → `1024` | `1024` | `WebP` | `P0` | `-` |\n\n"
            "## 5. Prompts Individuais de Props & Equipamentos (Nano Banana 3 → `TRELLIS.2` Q8)\n\n"
            + _prompt_block_skeleton(
                "item_01_arma_principal",
                "9:16",
                "2K",
                "Neutro sólido #D9D9D9 (sem sombra)",
                f"Ingredient 1 = {mood_ref}",
            )
            + "\n"
            + _prompt_block_skeleton(
                "prop_01_interativo_base",
                "4:3",
                "2K",
                "Neutro sólido #D9D9D9 (sem sombra)",
                f"Ingredient 1 = {mood_ref}",
            )
            + "\n## 6. Checklist de Aprovação Visual (`gr.Model3D`) & Integração Godot 4.8\n\n"
            "- [ ] Recorte `BiRefNet` (`*_cutout.png`) íntegro sem comer áreas metálicas ou brilhantes.\n"
            "- [ ] Espessura sólida em 360° (sem lâmina papel, bolhas flutuantes ou buracos).\n"
            "- [ ] Textura PBR coerente com `#HEX`, sem esticamento lateral nem ruído de fundo solidificado.\n"
            "- [ ] Equipamentos anexados via `BoneAttachment3D` no `%GeneralSkeleton` (escala calibrada pelo `bbox_m` do `manifest.json`).\n"
            "- [ ] Colisão Jolt 5.6+ com formas simples (`BoxShape3D`/`CapsuleShape3D`/`ConvexPolygonShape3D`).\n"
        )
    elif "animacoes-3d-kimodo" in fname:
        body = (
            "\n## 1. Pipeline 3D — NVIDIA Kimodo (Colab → `.glb` Exclusivo → Godot 4.8)\n\n"
            f"- **Gênero & Estilo:** {genre} — **{style}**.\n"
            "- **Formato Oficial:** **apenas `.glb`** (nativo Godot 4.8 — `Skeleton3D` + `AnimationPlayer`). Não gerar nem guardar `.bvh`/`.npz`.\n"
            "- **Referência Completa & Templates do Plugin:** `godot-project-bibles/references/kimodo-3d-animations-guide.md` (`kimodo_godot_animations.ipynb`, `kimodo_soma_bonemap.tres`, `mixamo_bonemap.tres`).\n"
            "- **Hardware Colab:** **L4** (22,5 GB VRAM, encoder na GPU — recomendado) ou **T4 High-RAM** (51 GB RAM / 15 GB VRAM, encoder na CPU/RAM). **T4 grátis** não tem RAM suficiente.\n"
            "- **Diffusion Steps:** `120` padrão para animações principais (`140–160` para chefes/golpes pesados).\n\n"
            "## 2. Organização Obrigatória por Personagem (Mesh + Animações Juntos)\n\n"
            "Sempre retargetar **mesh e animações juntos** e guardar tudo em uma pasta individual por personagem:\n"
            "- `res://assets/characters/player/` (`player.glb`, `player_bonemap.tres`, `player_animation_library.res`, `animations/*.glb`)\n"
            "- `res://assets/characters/enemy_<nome>/` (mesma estrutura para cada inimigo)\n"
            "- `res://assets/characters/boss_<nome>/` (mesma estrutura para cada chefe)\n\n"
            "## 3. Padrão de Excelência para Prompts (5 Partes em Frase Única)\n\n"
            "Todo prompt abaixo deve estar em **1 única frase em inglês (sem ponto final interno)** seguindo:\n"
            "1. **Base / Âncora de Postura** *(repetir a mesma frase-âncora em todo clipe do personagem para blends suaves!)*\n"
            "2. **Antecipação** *(preparo do tronco, peso e arma antes do impacto)*\n"
            "3. **Ação Principal & Arco** *(trajetória legível, pés e velocidade)*\n"
            "4. **Momentum / Follow-through** *(rotação natural de quadris e ombros)*\n"
            "5. **Recuperação** *(retorno suave à postura-âncora inicial)*\n\n"
            "- **Proibido no prompt:** estilo visual (`pixel art`, `PSX`), luz, câmera, roupas, nomes próprios, cores `#HEX` ou adjetivos vagos (`cool`, `epic`).\n"
            "- **Personalidade física:** refletir porte, idade e temperamento definidos em `02-personagens*` na postura e ritmo do movimento.\n\n"
            "## 4. Matriz de Animações por Personagem\n\n"
            "| Personagem (`pasta`) | Clipe (`snake_case`) | Duração (s) | Steps | Loop | Root Motion | Prioridade | Seed Aprovada |\n"
            "| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |\n"
            "| `player` | `idle_combat` | `4.0` | `120` | Sim | Não | `P0` | `-` |\n"
            "| `player` | `walk_combat` | `3.2` | `120` | Sim | Avaliar | `P0` | `-` |\n"
            "| `player` | `run_forward` | `2.4` | `120` | Sim | Avaliar | `P0` | `-` |\n"
            "| `player` | `dodge_roll` | `2.0` | `120` | Não | Avaliar | `P1` | `-` |\n"
            "| `player` | `attack_1` | `1.8` | `120` | Não | Avaliar | `P0` | `-` |\n"
            "| `player` | `hit_react_front` | `1.2` | `120` | Não | Não | `P1` | `-` |\n"
            "| `player` | `death_fall` | `3.0` | `120` | Não | Não | `P1` | `-` |\n\n"
            "## 5. Lote Pronto — `player` (`CHARACTER_ID = \"player\"` no Gradio Studio)\n\n"
            "> Formato: `nome | prompt completo (5 partes, 1 frase sem ponto interno) | duração`\n\n"
            "```text\n"
            "idle_combat | A person stands in place in a balanced combat ready stance with knees slightly bent and feet shoulder-width apart, keeping the arms poised and shoulders relaxed, breathing calmly with subtle natural weight shifts while both feet stay firmly planted. | 4.0\n"
            "walk_combat | Starting from a balanced combat ready stance, a person walks forward with steady deliberate steps keeping the torso slightly leaned forward, knees softly bent, arms poised naturally at the ready, and head held level looking ahead. | 3.2\n"
            "run_forward | Starting from a balanced combat ready stance, a person leans forward into a strong athletic sprint with crisp alternating foot strikes, rhythmic balanced arm swings, stable upright head, and smooth forward momentum. | 2.4\n"
            "```\n\n"
            "## 6. Checklist de Aprovação Visual & Retargeting Godot 4.8\n\n"
            "- [ ] No Gradio Studio (`Vista 3/4` + `Vista Lateral`): pés firmes sem deslizar, articulações naturais sem torção invertida, arco legível, pose inicial/final compatível com a âncora.\n"
            "- [ ] `Hips` rest pose na altura real em pé (`~0.9886 m` na SOMA-77 — nunca `0.0`).\n"
            "- [ ] Mesh e `.glb` de animações do personagem retargetados para `SkeletonProfileHumanoid` (`%GeneralSkeleton`) e salvos juntos em `res://assets/characters/<personagem_id>/`.\n"
            "- [ ] `mixamorig:` → `mixamorig_` (Mixamo) e `LeftLeg`/`LeftShin` + dedos `2/3/4` (SOMA-77) mapeados via `BoneMap`.\n"
            "- [ ] `<personagem_id>_animation_library.res` gerada com trilhas `%GeneralSkeleton:<Bone>` (removendo `LeftEye`/`RightEye`/`Jaw` se ausentes no rig alvo).\n"
            "- [ ] Pés (`toes_y`), cabeça (`min_head_y`) e amplitude das mãos validados na Godot 4.8.\n"
        )
    elif "animacoes-2d" in fname:
        body = (
            "\n## 1. Matriz de Ciclos de Animação 2D (`SpriteFrames` / Godot 4.8+)\n\n"
            f"- **Gênero & Estilo:** {genre} — **{style}**.\n"
            "- **Trava de Consistência:** carregar sempre `Ingredient 1 = char_XX_sheet.png` (Ficha Mestre aprovada) e opcionalmente `Ingredient 2 = anim_XX_idle_strip.png`.\n"
            "- **Regra de Grade & Fundo:** células idênticas alinhadas pela linha base dos pés (*bottom-center pivot*), fundo transparente RGBA PNG ou chroma `#00FF00` fosco, **zero** linhas de grade visíveis, sombras no chão ou rótulos.\n\n"
            "| Ciclo | Quadros | Layout Flow | Uso na Godot (`AnimatedSprite2D`) |\n"
            "| :--- | :--- | :--- | :--- |\n"
            "| `idle` | 4 frames | `4x1` horizontal | Loop base (`8 FPS`) |\n"
            "| `walk` / `run` | 6–8 frames | `6x1` ou `8x1` | Deslocamento (`10–14 FPS`) |\n"
            "| `jump` / `fall` / `land` | 2–3 frames cada | `4x2` ou tiras | Estados aéreos (`One-Shot`) |\n"
            "| `dash` / `dodge` | 4 frames | `4x1` | Esquiva / impulso + rastro |\n"
            "| `attack_1` / `attack_2` / `skill` | 4–8 frames cada | `6x1` ou `8x1` | Combos, habilidades e conjuração |\n"
            "| `hit` / `death` | 2–3 / 5–6 frames | `4x1` / `6x1` | Feedback de dano e derrota |\n"
            "| `prop_*` (baú, tocha, porta, pickup) | 4–6 frames | `4x1` / `6x1` | Props interativos e colecionáveis |\n"
            "| `amb_*` (árvore ao vento, grama, água) | 4–6 frames | `4x1` / `6x1` | Loop ambiental com base fixa |\n\n"
            "## 2. Prompts de Animação Frame a Frame (Nano Banana 3)\n\n"
            + _prompt_block_skeleton(
                "anim_01_protagonista_idle_walk",
                "16:9",
                "2K",
                "Transparente RGBA PNG (ou Chroma #00FF00)",
                "Ingredient 1 = personagem_principal_sheet.png",
            )
        )
    elif "catalogo-prompts-google-flow" in fname:
        if dimension == "2d":
            anim_rows = (
                "- **Movimentação & Combate do Protagonista:** `personagem_principal_idle`, `personagem_principal_andando`, `personagem_principal_correndo`, `personagem_principal_pulo`, `personagem_principal_agachado`, `personagem_principal_ataque_1`, `personagem_principal_ataque_2`, `personagem_principal_skill_1`, `personagem_principal_dash`, `personagem_principal_dano`, `personagem_principal_morte`.\n"
                "- **Inimigos & Chefes:** `inimigo_XX_sheet`, `inimigo_XX_idle`, `inimigo_XX_patrulha`, `inimigo_XX_ataque`, `inimigo_XX_dano`, `inimigo_XX_morte`, `chefe_XX_sheet` + fases de ataque.\n"
            )
        elif dimension == "hybrid":
            anim_rows = (
                "- **Regra 3D (Humanoit):** referência do personagem **somente corpo base limpo** (`*_base_clean`), sem roupas/armaduras/acessórios; cada item/roupa/armadura/arma tem **prompt próprio separado** (`item_*`).\n"
                "- **Movimentação & Combate (2D/Sprite):** detalhar em `18-prompts-animacoes-2d.md`.\n"
                "- **Animações 3D Humanoides (Kimodo/Colab → `.glb`):** detalhar em `18b-prompts-animacoes-3d-kimodo.md`.\n"
            )
        else:
            anim_rows = (
                "- **Personagens, Inimigos & Chefes (3D — Corpo Base Limpo):** turnaround ortográfico **somente do personagem**, **sem roupas, armaduras, capas, armas ou acessórios** (`*_base_clean`).\n"
                "- **Itens de Personagem (Prompts Separados):** cada roupa, armadura, bota, luva, capa, acessório e arma possui seu próprio prompt isolado (`item_*`).\n"
                "- **Animações 3D Humanoides (Kimodo/Colab → `.glb`):** gerar via `18-prompts-animacoes-3d-kimodo.md` (`kimodo_godot_animations.ipynb`).\n"
            )
        body = (
            "\n## 1. Como Usar Este Arquivo Separado no Google Flow (Nano Banana 3)\n\n"
            f"- **Projeto:** `{dimension}` | **Gênero:** {genre} | **Estilo Canônico:** {style}.\n"
            "- Este arquivo reúne **100% dos assets visuais necessários** em ordem exata de geração para copiar e colar no Google Flow mantendo consistência via **Ingredients**.\n"
            "- **Regra de Formato:** cada entrada traz **`Nome Exato do Item/Ação` + `Ingredients` + `Prompt Completo em Prosa`**.\n\n"
            "## 2. Bloco A — Arte Conceitual & Paleta Mestre\n\n"
            + _prompt_block_skeleton("concept_01_moodboard_global", "16:9", "2K", "Cena cheia", "Nenhum (âncora de estilo e HEX)")
            + "\n## 3. Bloco B — Personagens, Inimigos & Ações (Idle, Andando, Ataques, Skills, Dash)\n\n"
            + anim_rows
            + "\n"
            + _prompt_block_skeleton("personagem_principal_sheet", "16:9", "2K", "Neutro sólido #7F8590", "Ingredient 1 = concept_01_moodboard_global.png")
            + "\n"
            + _prompt_block_skeleton("personagem_principal_idle", "16:9", "2K", "Transparente RGBA PNG (ou Chroma #00FF00)", "Ingredient 1 = personagem_principal_sheet.png")
            + "\n"
            + _prompt_block_skeleton("personagem_principal_andando", "16:9", "2K", "Transparente RGBA PNG (ou Chroma #00FF00)", "Ingredient 1 = personagem_principal_sheet.png, Ingredient 2 = personagem_principal_idle.png")
            + "\n"
            + _prompt_block_skeleton("personagem_principal_ataque_skill_dash", "16:9", "2K", "Transparente RGBA PNG (ou Chroma #00FF00)", "Ingredient 1 = personagem_principal_sheet.png")
            + "\n## 4. Bloco C — Backgrounds & Cenários Limpos\n\n"
            + _prompt_block_skeleton("background_camada_01_ceu_horizonte", "16:9", "2K", "Cena cheia / Transparente RGBA (Parallax)", "Ingredient 1 = concept_01_moodboard_global.png")
            + "\n## 5. Bloco D — Props, Itens & Animações de Props\n\n"
            + _prompt_block_skeleton("prop_01_interativo_e_animacao", "16:9", "2K", "Transparente RGBA PNG (ou Neutro #7F8590)", "Ingredient 1 = concept_01_moodboard_global.png")
            + "\n## 6. Bloco E — Ambientação (Árvores, Folhagem, Água) & Animações Ambientais\n\n"
            + _prompt_block_skeleton("ambientacao_arvore_01_balanco_vento_anim", "16:9", "2K", "Transparente RGBA PNG (ou Chroma #00FF00)", "Ingredient 1 = concept_01_moodboard_global.png")
            + "\n## 7. Bloco F — VFX (Cortes, Skills, Dashes) & Mockups UI/UX\n\n"
            + _prompt_block_skeleton("vfx_01_dash_skill_impacto", "16:9", "2K", "Transparente RGBA PNG (ou Preto #000000 para aditivo)", "Ingredient 1 = concept_01_moodboard_global.png")
        )
    elif "prompts-cenarios" in fname:
        scene_mode = (
            "Camadas de Parallax (tileable horizontal), Composite Gameplay Beat e Folha Ortogonal de Kit TileMapLayer (ZERO personagens/HUD)"
            if dimension == "2d"
            else "Arquitetura 3D em escala real (m), lente 24–35mm, luz fiel à Bíblia e ZERO personagens/inimigos/HUD"
        )
        body = (
            "\n## 1. Regras de Redação — Cenários Limpos (Nano Banana 3)\n\n"
            f"- **Padrão `{dimension}`:** {scene_mode}.\n"
            "- Usar **Ingredients** do frame anterior aprovado ao estender áreas conectadas para garantir continuidade espacial e de cor.\n\n"
            "## 2. Prompts de Cenário\n\n"
            + _prompt_block_skeleton(
                "env_01_area_inicial",
                "16:9",
                "2K",
                "Cena cheia",
                "Ingredient 1 = concept_01_world_moodboard.png",
            )
        )
    elif "prompts-ui-ux" in fname:
        body = (
            "\n## 1. Regras de Mockup UI/UX no Nano Banana 3\n\n"
            "- Fidelidade absoluta à paleta semântica, tipografia (`TYPE-DISPLAY-HUD-SPLIT`), `1px` dividers e anti-slop de `20-ui-ux-direcao.md`.\n"
            "- Todo rótulo legível vai **entre aspas duplas exatas** e usa resolução **`2K`** no Flow.\n\n"
            "## 2. Prompts de Telas P0\n\n"
            + _prompt_block_skeleton(
                "ui_01_title_screen",
                "16:9",
                "2K",
                "Cena + Overlay UI",
                "Ingredient 1 = concept_01_world_moodboard.png",
            )
        )
    elif "prompts" in fname:
        # Compact profile consolidated prompts guide (Concept + Characters + Scenarios + UI/UX)
        anim_note = (
            "- **Animações 2D:** detalhadas em `06-prompts-animacoes-2d.md` usando a Ficha Mestre como `Ingredient 1`.\n"
            if dimension in ("2d", "hybrid")
            else ""
        )
        char_rule_3d = (
            "- **Regra 3D (Humanoit):** na referência principal do personagem, **somente o corpo base limpo** (sem roupas, armaduras, capas, armas ou acessórios); cada item/peça ganha **prompt próprio isolado** (`item_*`).\n"
            if dimension in ("3d", "hybrid")
            else ""
        )
        body = (
            "\n## 1. Regras Nano Banana 3 no Google Flow (Compact)\n\n"
            f"- **Projeto:** `{dimension}` | **Gênero:** {genre} | **Estilo:** {style}.\n"
            "- Ordem obrigatória de geração: **Arte Conceitual → Corpo Base do Personagem → Itens/Roupas/Armaduras (em 3D) → Cenários Limpos → UI/UX Mockups** (encadeando via **Ingredients**).\n"
            "- Prosa natural em inglês, códigos `#HEX` explícitos, aspect ratio + resolução (`2K` recomendado) e negações semânticas positivas.\n"
            f"{char_rule_3d}{anim_note}\n"
            "## 2. Arte Conceitual & Moodboard\n\n"
            + _prompt_block_skeleton("concept_01_moodboard", "16:9", "2K", "Cena cheia", "Nenhum (peça fundadora)")
            + "\n## 3. Personagens (3D: Corpo Base Limpo) & Itens Separados\n\n"
            + _prompt_block_skeleton("personagem_principal_sheet", "16:9", "2K", "Neutro sólido #7F8590", "Ingredient 1 = concept_01_moodboard.png")
            + (
                "\n"
                + _prompt_block_skeleton("item_01_personagem_roupa_armadura", "16:9", "2K", "Neutro sólido #7F8590 (ou Transparente RGBA PNG)", "Ingredient 1 = concept_01_moodboard.png")
                + "\n"
                + _prompt_block_skeleton("item_02_personagem_arma_acessorio", "16:9", "2K", "Neutro sólido #7F8590 (ou Transparente RGBA PNG)", "Ingredient 1 = concept_01_moodboard.png")
                if dimension in ("3d", "hybrid")
                else ""
            )
            + "\n## 4. Backgrounds & Cenários Limpos\n\n"
            + _prompt_block_skeleton("background_area_inicial", "16:9", "2K", "Cena cheia", "Ingredient 1 = concept_01_moodboard.png")
            + "\n## 5. Props, Itens & Animações de Props\n\n"
            + _prompt_block_skeleton("prop_01_interativo_e_animacao", "16:9", "2K", "Transparente RGBA PNG", "Ingredient 1 = concept_01_moodboard.png")
            + "\n## 6. Ambientação (Árvores, Folhagem, Água) & Animações Ambientais\n\n"
            + _prompt_block_skeleton("ambientacao_arvore_01_balanco_vento_anim", "16:9", "2K", "Transparente RGBA PNG", "Ingredient 1 = concept_01_moodboard.png")
            + "\n## 7. VFX (Skills/Dash) & Mockups UI/UX\n\n"
            + _prompt_block_skeleton("ui_01_hud_menu", "16:9", "2K", "Cena + Overlay UI", "Ingredient 1 = concept_01_moodboard.png")
        )
    elif "assets" in fname:
        body = (
            "\n## 1. Orçamentos, Reuso & Política\n\n"
            "- **Origem:** exclusivamente pacotes gratuitos (`CC0`/`CC-BY`/`MIT`) baixados em `.assets-downloads/` e atribuídos em `res://assets/CREDITS.md`.\n"
            "- **Regra de reuso:** sempre mapear ativos existentes e variar materiais antes de buscar malhas/sprites novos.\n"
            "- **Prioridades:** classificar lacunas reais como `P0` (bloqueador), `P1` (vertical slice) e `P2` (polimento).\n"
        )
    else:
        body = "\n- Preencher conforme a estrutura da Bíblia na Fase 1.\n"

    return f"# {title} — {desc}\n\n> Arquivo integrante de `.bibles/` (Fase 1 — concluir antes de baixar assets ou programar cenas).\n{body}"


def build_brain_memory(title: str, dimension: str) -> str:
    return (
        f"# Memória do Projeto — {title}\n\n"
        f"> **Instrução para o Agente:** Leia este arquivo e `CHANGELOG_BUGFIXES.md` no início de qualquer sessão.\n\n"
        f"## 1. Pipeline Oficial do Projeto (`{dimension}`)\n"
        f"- [ ] **Fase 1:** Bíblias completas (história, personagens, cenários, UI/UX e guias de prompts Nano Banana 3) auditadas em `.bibles/`.\n"
        f"- [ ] **Fase 2 (Opcional):** Referências visuais externas organizadas em `.references/` (com `.gdignore`).\n"
        f"- [ ] **Fase 3:** Caixa de entrada universal `.assets-downloads/` (Humanoit, TRELLIS.2, Kimodo, Google Flow ou pacotes gratuitos) com `.gdignore` e promoção **sob demanda** para `res://assets/` (+ `CREDITS.md`).\n"
        f"- [ ] **Fase 4:** Construção e validação **por partes (um foco por vez)** na Godot 4.8+.\n\n"
        f"## 2. Fila de Construção Por Partes (`Feature-Slice Lock` — Fase 4)\n"
        f"> **Regra Estrita:** Trabalhe **somente um bloco em foco** até finalizar 100%, rodar isolado (`--headless --check-only` / `F6` + prints `godot-agent-vision`), zerar erros e marcar `[VALIDADO]` antes de iniciar o próximo.\n\n"
        f"| Ordem | Bloco / Parte | Escopo de Conclusão & Teste Isolado (`F6`) | Status |\n"
        f"| :--- | :--- | :--- | :--- |\n"
        f"| 1 | `Player` | Cena, movimento, câmera, animações, colisão, áudio, input | `Pendente` |\n"
        f"| 2 | `Inimigo Base` | IA, estados, hitbox/hurtbox, dano/morte sem órfãos | `Pendente` |\n"
        f"| 3 | `Chefe / Boss` | Padrões de ataque, telegráficos, fases, derrota | `Pendente` |\n"
        f"| 4 | `Cenário Principal` | Arquitetura/tiles, colisões, iluminação, navmesh, triggers | `Pendente` |\n"
        f"| 5 | `UI / HUD & Fluxos` | HUD reativo por sinais, menus, foco teclado/gamepad, pausa | `Pendente` |\n"
        f"| 6 | `Integração & QA` | Loop completo, save/load, auditor 2D/3D e `godot-agent-vision` | `Pendente` |\n"
    )


def detect_dimension(bibles_dir: Path, md_files: list[Path], override: str | None) -> str:
    if override:
        return override
    idx_file = bibles_dir / "00-indice.md"
    if idx_file.is_file():
        idx_text = idx_file.read_text(encoding="utf-8", errors="replace")
        m = re.search(r"\*\*Dimens[aã]o:\*\*\s*`?(3d|2d|hybrid)`?", idx_text, re.IGNORECASE)
        if m:
            return m.group(1).lower()
    has_2d_file = any("animacoes-2d" in f.name.lower() for f in md_files)
    has_3d_file = any(
        "kimodo" in f.name.lower() or "animacoes-3d" in f.name.lower() or "trellis2" in f.name.lower()
        for f in md_files
    )
    if has_2d_file and has_3d_file:
        return "hybrid"
    if has_2d_file:
        return "2d"
    if has_3d_file:
        return "3d"
    return "3d"


def cmd_init(args: argparse.Namespace) -> int:
    proj = Path(args.project).resolve()
    if not proj.is_dir():
        print(f"[ERROR] Project directory not found: {proj}", file=sys.stderr)
        return 1

    bibles_dir = proj / ".bibles"
    brain_dir = proj / ".project_brain"
    bibles_dir.mkdir(parents=True, exist_ok=True)
    brain_dir.mkdir(parents=True, exist_ok=True)

    results: dict[str, str] = {}
    results[".bibles/.gdignore"] = ensure_file(bibles_dir / ".gdignore", "")

    files = resolve_profile_files(args.profile, args.dimension)
    for fname, desc in files:
        if fname == "00-indice.md":
            content = build_index_template(args.title, args.profile, args.dimension, args.genre, args.style, files)
        else:
            content = build_stub(args.title, fname, desc, args.dimension, args.genre, args.style)
        results[f".bibles/{fname}"] = ensure_file(bibles_dir / fname, content)

    results[".project_brain/MEMORY.md"] = ensure_file(
        brain_dir / "MEMORY.md", build_brain_memory(args.title, args.dimension)
    )
    results[".project_brain/SYSTEM_MAP.md"] = ensure_file(
        brain_dir / "SYSTEM_MAP.md", f"# Mapa de Sistemas — {args.title}\n\n- A preencher na Fase 4.\n"
    )
    results[".project_brain/CHANGELOG_BUGFIXES.md"] = ensure_file(
        brain_dir / "CHANGELOG_BUGFIXES.md",
        (
            f"# Diário Técnico & Registro de Bugs — {args.title}\n\n"
            f"## [{today_iso()}] Inicialização das Bíblias ({args.profile} | {args.dimension})\n"
            f"- Estrutura `.bibles/` criada com guias de prompts Nano Banana 3 (Flow).\n"
        ),
    )

    for rel, state in results.items():
        print(f"[{state.upper()}] {rel}")
    return 0


def cmd_audit(args: argparse.Namespace) -> int:
    proj = Path(args.project).resolve()
    bibles_dir = proj / ".bibles"
    if not bibles_dir.is_dir():
        print(f"[FAIL] Missing .bibles/ at {proj}")
        return 1

    has_gdignore = (bibles_dir / ".gdignore").is_file()
    md_files = sorted(bibles_dir.glob("*.md"))
    has_index = (bibles_dir / "00-indice.md").is_file()
    has_ui_ux = any("ui" in f.name.lower() for f in md_files)
    has_prompts = any("prompt" in f.name.lower() for f in md_files)
    has_assets = any("asset" in f.name.lower() for f in md_files)

    detected_dim = detect_dimension(bibles_dir, md_files, args.dimension)

    prompt_corpus = "\n".join(
        f.read_text(encoding="utf-8", errors="replace")
        for f in md_files
        if "prompt" in f.name.lower()
    )
    has_concept_prompts = any("conceit" in f.name.lower() for f in md_files) or bool(
        re.search(r"arte\s+conceitual|concept\s+art|moodboard", prompt_corpus, re.IGNORECASE)
    )
    has_character_prompts = any("personag" in f.name.lower() and "prompt" in f.name.lower() for f in md_files) or bool(
        re.search(r"ficha\s+mestre\s+de\s+personag|character\s+(?:reference\s+)?sheet|turnaround", prompt_corpus, re.IGNORECASE)
    )
    has_anim_2d_prompts = any(
        "animacoes-2d" in f.name.lower() or ("animac" in f.name.lower() and "3d" not in f.name.lower() and "kimodo" not in f.name.lower())
        for f in md_files
    ) or bool(re.search(r"sprite\s*sheet|anima[cç][õo]es?\s*2d|animation\s+strip", prompt_corpus, re.IGNORECASE))
    has_anim_3d_prompts = any(
        "kimodo" in f.name.lower() or "animacoes-3d" in f.name.lower()
        for f in md_files
    ) or bool(re.search(r"kimodo|soma-?77|skeletonprofilehumanoid", prompt_corpus, re.IGNORECASE))
    has_props_3d_prompts = any(
        "trellis2" in f.name.lower() or "props-equipamentos-3d" in f.name.lower()
        for f in md_files
    ) or bool(re.search(r"trellis\.?2|trellis\.cpp|birefnet", prompt_corpus, re.IGNORECASE))
    has_flow_catalog = any("catalogo" in f.name.lower() for f in md_files) or bool(
        re.search(r"(?:props?|ambienta[cç][aã]o|background)", prompt_corpus, re.IGNORECASE)
    )

    unresolved: list[str] = []
    for f in md_files:
        text = f.read_text(encoding="utf-8", errors="replace")
        for idx, line in enumerate(text.splitlines(), start=1):
            if UNRESOLVED_RE.search(line):
                unresolved.append(f"{f.name}:{idx}: {line.strip()[:90]}")

    defined_pngs: set[str] = set()
    referenced_ingredients: dict[str, list[str]] = {}
    for f in md_files:
        text = f.read_text(encoding="utf-8", errors="replace")
        lines = text.splitlines()
        for idx, line in enumerate(lines, start=1):
            if "Arquivo Alvo" in line or "Arquivos Alvo" in line:
                for png in re.findall(r"\b([a-z0-9_]+\.png)\b", line):
                    defined_pngs.add(png)
            elif "Ingredient" in line:
                for png in re.findall(r"\b([a-z0-9_]+\.png)\b", line):
                    referenced_ingredients.setdefault(png, []).append(f"{f.name}:{idx}")
        for m in re.finditer(r"^###\s+`([a-z0-9_]+)`", text, re.MULTILINE):
            defined_pngs.add(f"{m.group(1)}.png")
        for m in re.finditer(r"\*\*`([a-z0-9_]+)`\*\*", text):
            defined_pngs.add(f"{m.group(1)}.png")

    missing_ingredients = {k: v for k, v in referenced_ingredients.items() if k not in defined_pngs}

    require_anim_2d = detected_dim in ("2d", "hybrid")
    require_anim_3d = detected_dim in ("3d", "hybrid")
    require_props_3d = detected_dim in ("3d", "hybrid")

    print(f"Projeto: {proj}")
    print(f"- Dimensão detectada/informada: {detected_dim}")
    print(f"- .bibles/.gdignore: {'OK' if has_gdignore else 'AUSENTE'}")
    print(f"- 00-indice.md: {'OK' if has_index else 'AUSENTE'}")
    print(f"- Total arquivos .md: {len(md_files)}")
    print(f"- Cobertura UI/UX: {'OK' if has_ui_ux else 'AUSENTE'}")
    print(f"- Cobertura Assets/Inventário: {'OK' if has_assets else 'AUSENTE'}")
    print(f"- Guias de Prompts Visuais: {'OK' if has_prompts else 'AUSENTE'}")
    print(f"- Prompts Arte Conceitual: {'OK' if has_concept_prompts else 'INFO (ausente ou legado)'}")
    print(f"- Prompts Personagens: {'OK' if has_character_prompts else 'INFO (ausente ou legado)'}")
    print(f"- Catálogo Google Flow (Props/Ambientação/Backgrounds): {'OK' if has_flow_catalog else 'INFO (ausente ou legado)'}")
    if require_anim_2d:
        print(f"- Prompts Animações 2D (Obrigatório em {detected_dim}): {'OK' if has_anim_2d_prompts else 'AUSENTE'}")
    if require_anim_3d:
        print(f"- Prompts Animações 3D Kimodo (Obrigatório em {detected_dim}): {'OK' if has_anim_3d_prompts else 'AUSENTE'}")
    if require_props_3d:
        print(f"- Prompts Props/Equipamentos 3D TRELLIS.2 Q8 (Obrigatório em {detected_dim}): {'OK' if has_props_3d_prompts else 'AUSENTE'}")
    print(f"- Ingredients cruzados: {len(referenced_ingredients)} referenciados | {len(missing_ingredients)} órfãos")
    for png, locs in sorted(missing_ingredients.items())[:15]:
        print(f"  [WARN] Ingredient sem definição correspondente: {png} ({', '.join(locs[:3])})")
    print(f"- Marcadores em aberto (TODO/TBD/FIXME/???): {len(unresolved)}")
    for item in unresolved[:20]:
        print(f"  * {item}")

    ok = (
        has_gdignore
        and has_index
        and has_ui_ux
        and has_prompts
        and has_assets
        and (not require_anim_2d or has_anim_2d_prompts)
        and (not require_anim_3d or has_anim_3d_prompts)
        and (not require_props_3d or has_props_3d_prompts)
        and len(unresolved) == 0
        and len(missing_ingredients) == 0
    )
    return 0 if ok else 2


def main() -> int:
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            try:
                stream.reconfigure(encoding="utf-8", errors="replace")
            except Exception:
                pass
    parser = argparse.ArgumentParser(description="Initialize and audit Godot project .bibles/")
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_init = sub.add_parser("init", help="Initialize .bibles/ and .project_brain/")
    p_init.add_argument("--project", required=True)
    p_init.add_argument("--title", default="Novo Projeto Godot")
    p_init.add_argument("--profile", choices=["campaign", "compact"], default="campaign")
    p_init.add_argument("--dimension", choices=["3d", "2d", "hybrid"], default="3d")
    p_init.add_argument("--genre", default="Ex.: Terror / Metroidvania / RPG")
    p_init.add_argument("--style", default="Estilo artístico canônico (ex.: PSX / Stylized PBR / Pixel Art / Hand-Drawn)")

    p_audit = sub.add_parser("audit", help="Audit .bibles/ completeness and unresolved markers")
    p_audit.add_argument("--project", required=True)
    p_audit.add_argument("--dimension", choices=["3d", "2d", "hybrid"], default=None)

    args = parser.parse_args()
    if args.cmd == "init":
        return cmd_init(args)
    return cmd_audit(args)


if __name__ == "__main__":
    raise SystemExit(main())
