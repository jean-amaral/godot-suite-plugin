---
name: godot-project-bibles
description: Fase 1 obrigatória do pipeline Godot 4.8+: criação e auditoria das Bíblias do Projeto em .bibles/ (história, personagens, cenários/escalas, direção UI/UX moderna, colecionáveis, documentos, diálogos, puzzles/flags, inventário P0/P1/P2 de assets, guias de prompts Nano Banana 3 no Google Flow, guia TRELLIS.2 Q8 no Kaggle/Colab para props e equipamentos 3D PBR .glb e guia NVIDIA Kimodo 3D no Colab para animações .glb + retarget SkeletonProfileHumanoid) + .project_brain/. Keywords: bíblias, .bibles, .project_brain, GDD, história, personagens, props 3D, equipamentos 3D, trellis, trellis2, trellis.cpp, birefnet, animações 2D, animações 3D, kimodo, colab, kaggle, glb, retarget, BoneMap, SkeletonProfileHumanoid, sprite sheet, cenários, diálogos, puzzles, flags, UI/UX, arte conceitual, prompts, Nano Banana 3, Google Flow, planejamento.
---

# Godot Project Bibles — Fase 1 Obrigatória (`.bibles/` + `.project_brain/`)

Execute esta skill **antes** de pesquisar ou baixar assets (`godot-free-assets`), gerar referências externas no Google Flow ou construir cenas na Godot.

> **Regra de OURO (Ordem da Pipeline):**
> `1. Bíblias Completas (.bibles/ + .project_brain/)` → `2. Referências Visuais Externas Opcionais (.references/ via Nano Banana 3 no Flow)` → `3. Caixa de Entrada Universal (.assets-downloads/ — Humanoit, TRELLIS.2, Kimodo, Flow e Assets Free)` → `4. Construção & Promoção Sob Demanda (Um Bloco por Vez no Godot 4.8+)` → `5. Auditoria Integrada`.

---

## 1. Etapa 0 Obrigatória: Entrevista de Concepção (Antes de Criar as Bíblias)

Sempre que iniciar um projeto novo a partir de uma ideia do usuário (ou via `/grill-me godot-interview` usando [godot-interview](../godot-interview/SKILL.md)), **antes** de rodar `init_bibles.py` ou redigir os arquivos finais de `.bibles/`, conduza a entrevista guiada seguindo [pre-bible-interview.md](references/pre-bible-interview.md) e as skills `2D`/`3D`/Gênero escolhidas:
1. **Visão, Dimensão, Gênero & Estilo Visual** (ideia central, `2D`/`3D`/`hybrid`, câmera, estilo artístico, escopo);
2. **Concepção Completa do(s) Personagem(ns) (etapa dedicada obrigatória):** perguntas direcionadas sobre **nome/papel**, **sexo/gênero**, **idade**, **raça/espécie/origem**, **aparência física & silhueta marcante**, **vestuário/paleta `#HEX`**, **personalidade/motivação/voz**, e **habilidades/combate/mobilidade** (`idle`, `andar`, `pular`, `dash`, `ataques`, `skills`, `fraquezas`) — mais resumo de inimigos/chefes/NPCs-chave;
3. **Cenários, Backgrounds, Props & Ambientação** (incluindo props animados e árvores/natureza animadas);
4. **Direção UI/UX & Limites**.

Só avance para o inicializador abaixo após confirmar com o usuário as respostas principais (ou cocriá-las caso ele peça sugestões).

## 2. Como Inicializar `.bibles/` e `.project_brain/`

Sempre que iniciar um projeto novo (ou expandir um existente sem `.bibles/`):

1. Escolha **perfil**, **dimensão**, **gênero** e **estilo visual** compatíveis com o escopo:
   - `--profile campaign`: jogos narrativos, terror, RPG, survival ou projetos multi-ato (`00` a `21`, incluindo prompts separados para Cenários, Arte Conceitual, Personagens, UI/UX e **Animações 2D** se `2d`/`hybrid`).
   - `--profile compact`: protótipos, arcades, puzzlers, hypercasual, ferramentas/apps (`00` a `05`, mais `06-prompts-animacoes-2d.md` se `2d`/`hybrid`).
   - `--dimension {3d,2d,hybrid}`: controla escalas técnicas (`m` vs `px`/tiles), ativa obrigatoriamente o guia de **Animações 2D** em `2d`/`hybrid` e o guia de **Animações 3D (Kimodo/Colab → `.glb`)** em `3d`/`hybrid`.
2. Execute o inicializador incluído:
```powershell
python "<PLUGIN_DIR>/skills/godot-project-bibles/scripts/init_bibles.py" init `
  --project "<CAMINHO_DO_PROJETO>" `
  --title "<Nome do Jogo>" `
  --profile campaign `
  --dimension 2d `
  --genre "Metroidvania Dark Fantasy" `
  --style "Pixel Art 32-bit detalhada com iluminação atmosférica"
```
3. O script cria automaticamente:
   - `.bibles/.gdignore` (impede importação na Godot), `.bibles/00-indice.md` e os documentos estruturais do perfil;
   - `.project_brain/MEMORY.md` (já com a **Fila de Construção Por Partes — Um Foco por Vez** para a Fase 4), `SYSTEM_MAP.md` e `CHANGELOG_BUGFIXES.md`.

---

## 3. Guias Modulares de Prompting (Leitura Obrigatória Antes de Redigir Prompts)

Ao preencher os arquivos `*-prompts-*.md` na Fase 1, carregue primeiro os guias de referência da skill:
1. [nano-banana-3-flow-guide.md](references/nano-banana-3-flow-guide.md) — sintaxe de prosa descritiva do **Nano Banana 3** no **Google Flow**, fluxo de **Ingredients** (até 14 referências), códigos `#HEX`, Aspect Ratio (`16:9`/`21:9`/`1:1`), Resolução (`2K` padrão de produção), fundo RGBA Transparente / Chroma `#00FF00` / Neutro `#7F8590`, negação semântica positiva e uso da **Mask Tool**.
2. [prompt-blueprints-2d-3d.md](references/prompt-blueprints-2d-3d.md) — templates extremamente detalhados por **dimensão (`2D` / `2.5D` / `3D`)**, **estilo artístico** e **gênero**, cobrindo:
   - **Arte Conceitual** (key art, moodboards, estudo de escala e materiais);
   - **Cenários** (arquitetura 3D em escala real limpa **ou** composite gameplay + camadas `Parallax2D` + folha modular `TileMapLayer` em 2D);
   - **Personagens** (turnaround 3D ortográfico **ou** ficha mestre 2D na perspectiva exata do jogo);
   - **Animações de Personagens 2D** (obrigatório em `2d` e `hybrid`): folhas `SpriteFrames` no Nano Banana 3 **ou** fluxo **Etapa A (`img_*`, folga 25–30% `#00FF00`) → Etapa B (`vid_*` no Google Flow Video com trava anti-deformação) → Extrator** para `.assets-downloads/animações/` + `.assets-downloads/SFX/`;
   - **UI/UX Mockups & Loja Steam** (telas P0 sem *AI slop*, glifos dinâmicos e cápsulas Steam quando comercial).
3. [kimodo-3d-animations-guide.md](references/kimodo-3d-animations-guide.md) — (**obrigatório em `3d` e `hybrid`**) pipeline validado de animações 3D humanoides via **NVIDIA Kimodo no Google Colab** (`templates/kimodo_godot_animations.ipynb` com Gradio Studio, **`.glb` exclusivo**), padrão de prompts de **5 partes** (Base/Âncora → Antecipação → Ação/Arco → Momentum → Recuperação), aprovação visual obrigatória, retarget `SkeletonProfileHumanoid` (`templates/kimodo_soma_bonemap.tres` e `templates/mixamo_bonemap.tres`) e **organização em pasta individual por personagem** (`res://assets/characters/<personagem_id>/`).
4. [trellis2-3d-props-guide.md](references/trellis2-3d-props-guide.md) — (**obrigatório em `3d` e `hybrid`**) pipeline validado de **props, armas, escudos, armaduras rígidas, móveis e equipamentos estáticos 3D** via **`TRELLIS.2` Q8 (`trellis.cpp`)** no **Kaggle grátis (`GPU T4 x2`)** ou **Colab (`T4` padrão)** (`templates/trellis2_q8_kaggle_props.ipynb` — `MIT` + `BiRefNet MIT`, sem RMBG!), arquitetura de prompts de **7 blocos** de máximo detalhe, aprovação visual 3D (`gr.Model3D`) e organização separada (`res://assets/characters/<personagem_id>/items/`, `res://assets/props/` e `res://assets/environment/props/`).

---

## 4. Conteúdo Obrigatório das Bíblias

### Núcleo Técnico, Narrativo e UI/UX
1. **`00-indice.md` (Índice & Cânone em 1 Página):** visão geral, dimensão (`2d`/`3d`/`hybrid`), gênero, estilo artístico canônico, paleta HEX mestre, tabela de documentos e lista fechada de finais.
2. **`01-historia.md` / `01-visao-regras-e-progressao.md`:** premissa, cronologia com idades/datas sem contradições, limites de conteúdo explícitos e matriz de progressão/finais.
3. **`02-personagens*.md`:** ficha de design completa — **sexo/gênero**, **idade**, **raça/espécie/origem**, **aparência física & silhueta única**, vestuário por camadas com `#HEX`, acessórios-assinatura, evolução visual, personalidade/voz e **kit de habilidades/ataques/skills/dashes**.
4. **`03-cenarios*.md` (e atos/biomas `04`–`07`):** planta ASCII, medidas exatas (`m` e pé-direito em 3D; resolução/grid `px` + layers `Parallax2D` em 2D), materiais `#HEX`, lista fechada de props por ponto, luz, áudio e pontos de gameplay/puzzles.
5. **`08` a `11` + `13`/`14` (em `campaign`):** colecionáveis numerados, textos legíveis completos, falas com trigger/local, **regras anti-softlock** e tabela `flag` → impacto.
6. **`20-ui-ux-direcao.md` (e `22-steam-lancamento-e-conquistas.md` quando Steam):**
   - **Identidade visual anti-slop:** superfícies limpas, `1px` dividers, hierarquia tipográfica (`TYPE-DISPLAY-HUD-SPLIT`), sem caixotes/gradientes genéricos;
   - **Mapa de telas & fluxo (`TitleScreen`, `GameHUD`, `PauseSettingsMenu`, `Inventory/Codex`, `EndGameScreen`)** + suporte `16:10` Steam Deck e glifos dinâmicos;
   - **Estados (`normal`, `hover`, `focus` com barra/cantoneira, `disabled`, `alert`)** + `focus_neighbor_*` + `MOUSE_FILTER_IGNORE` nos decorativos;
   - **Pacote Steam (quando aplicável):** Conquistas, 3 Save Slots + Cloud, guarda `Engine.has_singleton("Steam")`, remapeamento `physical_keycode`.
7. **`12-assets*.md` / `04-assets-inventario.md`:** lacunas classificadas em **`P0`**, **`P1`** e **`P2`**, reuso por variação de material e política 100% gratuita.

### Guias Separados de Prompts + Catálogo Mestre Único para Google Flow (Nano Banana 3)
Nunca misture engenharia de cena/código com o texto do prompt — mantenha arquivos separados em prosa inglesa hiperdetalhada e entregue **sempre um Catálogo Mestre pronto para uso no Google Flow** (`19-catalogo-prompts-google-flow.md` em `campaign` ou `05-prompts-referencias.md` em `compact`) no formato direto **`<id_unico> — <Nome exato do Asset / Ação> + Descrição & Prompt + Ingredients`**:
- **Arte Conceitual (`16-prompts-arte-conceitual.md` ou `05-*`):** peças fundadoras geradas primeiro para congelar estilo e paleta `#HEX`.
- **Personagens, Inimigos & Chefes (`17-prompts-personagens.md` ou `05-*`):** em **`2d`**, Ficha Mestre neutra na perspectiva do jogo; em **`3d`/`hybrid` (Humanoit / modular)**, **separação obrigatória**:
  - **Corpo base limpo (`char_XX_*_base_clean`):** **somente o personagem**, **sem roupas, armaduras, capas, cintos, mochilas, armas ou acessórios** (turnaround ortográfico frente/lado/costas/3/4 em A-pose ou T-pose neutra).
  - **Itens em prompts próprios (`item_XX_*`):** cada roupa, armadura, bota, luva, capa, acessório e arma em seu próprio prompt isolado (sem o corpo), seguindo o padrão de **7 blocos** de [trellis2-3d-props-guide.md](references/trellis2-3d-props-guide.md) para reconstrução limpa em `.glb` PBR.
- **Props & Equipamentos 3D Estáticos (`17b-prompts-props-equipamentos-3d-trellis2.md` / `05b-*` — obrigatório em `3d` e `hybrid`):** 100% dos equipamentos, armas, escudos, armaduras rígidas, móveis e props interativos com prompts de **7 blocos** (margem 15–20%, ângulo 3/4, espessura sólida anti-buraco, anatomia parte-a-parte, PBR `#HEX`, luz neutra `#D9D9D9` sem sombra, sem fumaça/glow), prontos para **`templates/trellis2_q8_kaggle_props.ipynb`** (`MIT` + `BiRefNet MIT`) e salvos em `res://assets/characters/<personagem_id>/items/`, `res://assets/props/` ou `res://assets/environment/props/`.
- **Animações de Personagens, Inimigos, Props & Ambientação 2D (`18-prompts-animacoes-2d.md` / `06-prompts-animacoes-2d.md` — obrigatório em `2d` e `hybrid`):** prompts frame-a-frame adaptados ao estilo e gênero do jogo cobrindo **todos** os movimentos e ações (`idle`, `andando`, `correndo`, `pulo`, `agachar`, `ataque_1/combos`, `skills`, `dash`, `dano`, `morte`, além de `props animados` e `ambientação animada`), com grade uniforme (`4x1`, `6x1`, `8x1`, `4x2`), pivô nos pés, fundo RGBA transparente ou chroma `#00FF00` e trava por `Ingredient 1 = Ficha Mestre`.
- **Animações 3D Humanoides (`18-prompts-animacoes-3d-kimodo.md` / `18b-*` / `06-*` / `07-*` — obrigatório em `3d` e `hybrid`):** formato **`.glb` exclusivo** (sem `.bvh`/`.npz`), matriz por personagem + lote pronto (`nome | prompt | duração`) para o **Gradio Studio no Colab** (`templates/kimodo_godot_animations.ipynb`), prompts de **5 partes em frase única** com âncora de postura repetida para consistência/blends, retarget `SkeletonProfileHumanoid` e **pasta individual obrigatória por personagem** (`res://assets/characters/<personagem_id>/` reunindo mesh + `bonemap` + `animations/*.glb` + `<personagem_id>_animation_library.res`).
- **Cenários & Backgrounds (`15-prompts-cenarios-*.md` ou `05-*`):** enquadramentos **100% limpos (ZERO personagens/HUD)** — em 3D com escala métrica e lente; em 2D separados por *Composite*, camadas `Parallax2D` (*tileable*) e folhas modulares `TileMapLayer`.
- **Props, Itens, Ambientação & VFX (`19-catalogo-prompts-google-flow.md` / `05-*`):** **cobertura 100% exaustiva** de todo prop + suas animações (baús abrindo, tochas, portas, pickups, armadilhas), ambientação + suas animações (árvores + balanço no vento, grama, água/cachoeira, cristais, postes) e VFX de ataques/skills/dashes.
- **UI/UX (`21-prompts-ui-ux.md` ou `05-*`):** mockups com textos exatos entre aspas duplas em `2K`, fiéis à paleta semântica e regras de `20-ui-ux-direcao.md`.

---

## 5. Gate de Auditoria Cruzada (Antes da Fase 2 / Fase 3)

Antes de gerar imagens em `.references/` ou baixar assets, execute a auditoria e revise contradições:

```powershell
python "<PLUGIN_DIR>/skills/godot-project-bibles/scripts/init_bibles.py" audit --project "<CAMINHO_DO_PROJETO>"
```

Além do exit code `0`, confirme manualmente:
1. Nenhuma contradição de datas, idades, medidas ou paleta `#HEX` entre História, Personagens, Cenários e UI/UX.
2. Todo prompt de Cenário, Personagem, Arte Conceitual, Animação 2D e UI/UX possui:
   - Arquivo alvo em `.references/`, Aspect Ratio, Resolução (`2K`/`4K`), Fundo e **Ingredients**;
   - Checklist de cânone + prosa inglesa contínua (mín. ~70 palavras, zero `--ar`/`--no`/tag soup);
   - Em projetos `2d`/`hybrid`: todos os ciclos essenciais ao gênero presentes no guia de Animações 2D.
   - Em projetos `3d`/`hybrid`: guia **`trellis2`** de props/equipamentos presente com prompts de **7 blocos** em `#D9D9D9` (zero `RMBG`), formato `.glb` exclusivo (zero `.bvh`/`.npz`), prompts de animação Kimodo de 5 partes em frase única com âncora de postura consistente por personagem, `diffusion_steps >= 120`, checklist de aprovação visual e pasta individual planejada (`res://assets/characters/<personagem_id>/` + `items/`).
3. Zero placeholders em aberto (`TODO`, `TBD`, `FIXME`, `???`).
4. **Encaixe perfeito de `Ingredients`:** todo `.png` citado como `Ingredient` nos guias (`15` a `21`) deve corresponder a um ID definido no próprio catálogo (zero referências órfãs).

---

## 6. Pasta Opcional `.references/` (Fase 2)

Quando o usuário gerar imagens no **Google Flow (Nano Banana 3)** usando os prompts das Bíblias e salvar em `<projeto>/.references/`:
- Garanta `.references/.gdignore` vazio e `.references/` no `.gitignore`.
- Consulte os frames aprovados via `read_file` para respeitar arquitetura, silhueta, cores `#HEX` e estilo durante a curadoria de assets gratuitos (Fase 3) e montagem na Godot (Fase 4).
- **Regra comercial / IA:** referências em `.references/` servem como **guia visual**; nunca promova arquivos brutos não autorizados para `res://assets/` se o projeto exigir build livre de IA.
