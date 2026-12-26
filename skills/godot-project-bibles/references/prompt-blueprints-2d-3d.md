# Blueprints de Prompts Extremamente Detalhados (2D, 2.5D & 3D) — Nano Banana 3

Este documento define a arquitetura exata dos prompts por **categoria** (`Arte Conceitual`, `Cenários`, `Personagens`, `Animações 2D`, `UI/UX`, `Props/Itens`), adaptada automaticamente para **2D vs 3D**, **estilo artístico** e **gênero de jogo**.

---

## 1. Matriz de Adaptação por Estilo Artístico e Dimensão

Escolha e fixe um único estilo canônico no `00-indice.md` e propague suas palavras-chave técnicas para **todos** os prompts:

| Dimensão | Estilo Visual | Vocabulário Técnico Obrigatório para Nano Banana 3 | Cuidados Específicos Godot 4.8+ |
| :--- | :--- | :--- | :--- |
| **2D** | **Pixel Art (16-bit / 32-bit / Modern Indie)** | *"Crisp hand-pixeled 2D pixel art with deliberate pixel clusters, clean dark-tinted outlines (selective hue-shifted), zero anti-aliasing, zero blur, strictly constrained palette, flat shaded volumetric clusters."* | Pedir resolução limpa sem suavização; usar `TextureFilter = Nearest` na Godot; frames com dimensões uniformes múltiplas de `16`/`32`/`64`. |
| **2D** | **Hand-Drawn / Painterly / Hollow-Style Vector** | *"High-resolution 2D hand-drawn digital illustration with clean variable-weight ink linework, crisp cel-shading with soft painterly texture overlays, expressive silhouette readability."* | Mipmaps + `Linear` na Godot; atenção à espessura constante da linha entre Ficha do Personagem e Sprite Sheets. |
| **2D / 2.5D** | **Isométrico / Top-Down Tático / HD-2D** | *"Crisp orthographic 2:1 isometric projection (or high-angle 3/4 top-down RPG perspective), strict consistent top-left 45-degree directional lighting, clean readable tile footprints."* | Definir ângulo fixo (`3/4 top-down ~45 deg` ou `orthographic 2:1`) para não quebrar `TileMapLayer` nem Y-sorting. |
| **3D** | **PSX / Retro Low-Poly (32-bit)** | *"Authentic late-1990s PS1/PSX low-poly 3D aesthetic, sharp faceted geometry, crisp nearest-neighbor pixelated low-res surface textures, stark baked vertex-style lighting contrast, subtle VHS/CRT atmospheric grit without excessive noise blur."* | Evitar hiper-detalhe fotorealista; manter proporções legíveis para malhas low-poly e texturas 128–512 px. |
| **3D** | **Stylized PBR / AA Indie** | *"Stylized 3D game environment art (Unreal/Godot Forward+ look), slightly exaggerated chunky bevels, hand-sculpted wear on edges, rich stylized PBR materials with subtle micro-roughness variation, clear readable forms."* | Pensar em modularidade (`GridMap` / kits de parede) e paletas com separação figura/fundo. |
| **3D** | **Realistic / Dark Cinematic PBR** | *"Photorealistic dark-toned 3D game environment art with physically accurate weathered PBR materials (concrete roughness, oxidized steel, damp plaster), subtle volumetric bounce lighting, grounded architectural realism."* | Detalhar roughness, umidade, desgaste de junções (rodapé, cantos) para guiar materiais PBR/ORM. |

---

## 2. Categoria A — Prompts de Arte Conceitual (Obrigatória em 2D e 3D)

Gere ao menos **3 a 5 peças fundadoras** antes de personagens ou cenários:
1. **Key Art / Moodboard Atmosférico Global:** estabelece humor, contraste figura-fundo, paleta HEX primária/secundária/acento e linguagem de renderização.
2. **Estudo de Silhuetas & Escala (Lineup / Mundo):** relação de tamanho entre protagonista, inimigos/NPCs e arquitetura.
3. **Estudo de Material, Iluminação e Clima:** como metal, pedra, tecido, água, folhagem e luz emissiva se comportam no universo do jogo.

### Template — Arte Conceitual (`16:9`, `2K`)
```text
[Context & Art Direction]
Master visual development concept art establishing the definitive look, atmosphere, lighting, and color language for a [2D/3D] [Genre] game titled "[Title]". Rendered in [Canonical Style Keywords from Section 1].

[Composition & World Scale]
[Shot type: sweeping wide environmental vista / dramatic three-quarter architectural cross-section / character-to-world scale composition]. In the foreground, [tactile storytelling elements & framing silhouettes]. In the midground, [focal landmark or architectural core]. In the background, [layered depth cues, distant skyline/chasm/horizon with atmospheric perspective].

[Color Palette & Lighting Architecture]
Strictly anchored color palette: dominant structural shadow tone (#HEX), secondary environmental surface (#HEX), atmospheric midtone haze (#HEX), and focal emissive/storytelling accent (#HEX). [Light sources: directional cold moonlight / warm tungsten practicals / bioluminescent spores], casting clean readable value separation between walkable gameplay plane and background layers.

[Texture, Mood & Semantic Boundaries]
Every surface tells environmental history ([specific wear, moss, frost, rust, grime]). Clean unobstructed concept painting with cohesive brushwork/rendering fidelity, free of game HUD overlays, text labels, watermarks, or collage borders.
```

---

## 3. Categoria B — Prompts de Cenários (Adaptado a 2D vs 3D)

### 3A. Cenários 3D (Level Design Limpo — Arquitetura, Escala & Luz)
- **Regra Estrita:** **ZERO personagens**, zero inimigos visíveis, zero HUD/retícula (salvo em mockups de UI), distância focal realista (`24mm–35mm` em espaços fechados/TPS, `35mm–50mm` em pátios).
- Descreva **pé-direito / largura em metros**, layout espacial (esquerda/centro/direita, entrada/saída), **props de gameplay ancorados ao chão/parede** e direção da luz.

```text
Clean unoccupied 3D architectural level-design reference frame for [Area ID — Name], matching the visual style and palette of Ingredient 1. Shot on a 28mm wide-angle virtual camera at 1.65m eye height looking along the central axis of a [width]m wide by [height]m tall [room/corridor/street]. Left side features [structural geometry, doors, props in exact materials and HEX colors]. Center foreground shows [floor material, drainage/cables/markings] leading cleanly toward [focal landmark / locked shutter / stairwell]. Right side houses [interactive landmarks, benches, terminals, signage with exact legible text "TEXT" if applicable]. Lit by [specific light fixtures, color temperature, shadow falloff, bounce fog], maintaining clear walkable paths and visual contrast. Completely empty, uninhabited architectural space with no characters, no weapons, and no UI or HUD elements.
```

### 3B. Cenários 2D (Backgrounds, Camadas de Parallax & Kits de TileMapLayer)
Em projetos **2D**, um único "print bonito" mistura fundo com chão jogável e quebra na Godot! Separe sempre os prompts em **3 tipos de referência 2D**:
1. **Composite Gameplay Beat (Referência Visual Integrada):** mostra como Skybox + Parallax Fundo + Plano Jogável (`TileMapLayer`) se harmonizam em valor e saturação.
2. **Camadas de Parallax Separadas (Tileable Horizontally):** céu/fundo distante, camada média e silhueta próxima, pedindo **continuidade horizontal (*seamlessly tileable horizontally*)** e contraste suave para não competir com o player.
3. **Referência de Kit Modular de Tiles (`TileMapLayer`):** folha ortogonal reta (*flat orthographic 2D side-view / top-down grid*) com blocos de piso, bordas, cantos internos/externos, plataformas semiprofundas, rampas e props repetíveis.

```text
[Para Composite Gameplay Beat / Parallax Layer 2D — 16:9, 2K]
2D [side-scrolling platformer / top-down RPG] environment reference for [Zone Name], matching Ingredient 1's [Pixel Art / Hand-Drawn] style. Clear 3-tier value separation: distant low-contrast background sky and silhouette structures (#HEX, desaturated atmospheric haze), muted midground architecture with subtle warm/cool bounce light (#HEX), and crisp high-contrast walkable foreground terrain platform tiles (#HEX top surface with distinct collision lip). [Environmental storytelling props along the midground plane]. Orthographic 2D game camera view with zero perspective distortion, zero characters or enemies, and zero UI elements.
```

---

## 4. Categoria C — Prompts de Personagens (2D e 3D + Sistema de Animação 2D)

### 4A. Personagem 3D — Separação Obrigatória: Corpo Base Limpo vs. Itens Próprios (Humanoit / Modular)
> **Regra Estrita em Projetos `3D` e `Híbridos`:** **NUNCA** misture corpo base com roupas, armaduras, capas, cintos, mochilas, armas ou acessórios na imagem de referência principal do personagem. Separe tudo em prompts limpos e isolados (ideal para **Humanoit MCP** e vestimentas modulares na Godot 4.8):

1. **Corpo Base Limpo (`char_XX_<nome>_base_clean.png`, `16:9`, `2K`, fundo `#7F8590` neutro liso):**
   - **Somente o personagem** — anatomia, silhueta, proporção em cabeças (`7.5 heads tall` ou `stylized 4.5 heads`), rosto, olhos, cabelo/penteado, tom de pele e cicatrizes/marcas físicas.
   - **Turnaround ortográfico alinhado:** visão frontal, perfil lateral direito, costas completas e pose 3/4 em A-pose ou T-pose neutra, braços e pernas levemente afastados, mãos e pés totalmente visíveis.
   - **Proibido na referência base:** roupas elaboradas, armaduras, capas, coldres, mochilas, armas, joias ou adereços (para manter proporções e topologia 100% legíveis; se o gerador de imagem exigir cobertura mínima, usar apenas base anatômica neutra lisa sem volume nem textura de figurino).
2. **Itens, Roupas, Armaduras, Acessórios & Armas em Prompts Próprios (`item_XX_<personagem>_<peca>.png`, `9:16` / `1:1` / `16:9`, `2K`, fundo `#D9D9D9` ou `#7F8590` / RGBA transparente):**
   - **1 prompt isolado por peça/item** — ex.: `túnica/camisa`, `jaqueta/casaco`, `peitoral`, `ombreiras`, `calça`, `botas`, `luvas/manoplas`, `elmo/chapéu`, `capa`, `cinto/bolsas`, `mochila`, `arma`, `escudo`, `amuleto`.
   - Para peças rígidas geradas em **`.glb` PBR via `TRELLIS.2` Q8 (`trellis.cpp`)**, siga rigorosamente a **arquitetura de 7 blocos** em [trellis2-3d-props-guide.md](trellis2-3d-props-guide.md) (margem vazia 15–20%, ângulo 3/4, espessura *chunky* anti-buraco, anatomia parte-a-parte, PBR `#HEX`, luz neutra sem sombra no chão e zero fumaça/glow/mãos).
3. *(Opcional)* **Conceito Vestido de Montagem (`char_XX_<nome>_dressed_ref.png`):** somente **depois** de aprovar o corpo base e os itens isolados, opcionalmente gere uma arte final vestida como guia visual de encaixe/camadas.

### 4B. Personagem 2D — Ficha Mestre de Design (`16:9`, `2K`)
Antes de pedir **qualquer animação 2D**, gere a **Ficha Mestre do Personagem 2D** no ângulo exato de gameplay (ex.: *strict 2D side-profile / slight 3/4 platformer facing right*, ou *3/4 top-down RPG cardinal views: Front/Down, Side/Right, Back/Up*), com:
- **Altura em cabeças** ou **dimensão alvo de célula em pixels** (ex.: `64x64 px` ou `128x128 px` no estilo).
- **Código HEX exato** de pele, cabelo, roupa base, capa/cachecol, bota e arma/equipamento.
- **3 a 4 expressões faciais** (se o jogo tiver retratos de diálogo/HUD) **OU** poses-chave de combate/movimento em **fundo neutro sólido (`#7F8590`)** ou **RGBA transparente**.

---

## 5. Categoria D — Prompts de Animações de Personagens 2D (Obrigatório em Jogos 2D / 2.5D)

Quando o projeto for **2D** (ou **Híbrido 2D/3D** com sprites 2D), toda Bíblia de Personagem **DEVE** gerar uma guia completa de **Prompts de Animações 2D** coerente com o **gênero** e **perspectiva**, pronta para virar `SpriteFrames` / `AnimatedSprite2D` na Godot 4.8+!

### 5.1 Matriz Obrigatória de Ciclos por Gênero 2D

| Gênero / Perspectiva 2D | Ciclos Mínimos de Animação por Personagem Jogável / Inimigo Principal | Layout Recomendado no Flow (`Sprite Sheet`) |
| :--- | :--- | :--- |
| **Platformer / Metroidvania (Side-View)** | `idle` (4f), `walk` (6f) ou `run` (6–8f), `jump_takeoff` (2–3f), `fall_loop` (2–3f), `land` (2f), `crouch_idle/walk` (4f), `dash/dodge` (4f), `attack_primary` (4–6f com anticipate/active/follow-through), `hit_stun` (2–3f), `death` (5–6f) | Tiras horizontais isoladas (`4x1`, `6x1`, `8x1`) **ou** folha `4x2` / `4x4` de células idênticas, personagem sempre virado para a **direita (+X)** (`flip_h` na Godot). |
| **Top-Down RPG / Action / Roguelike (4-Dir ou 8-Dir)** | `idle` (4f x 3 direções: Down, Side-Right, Up), `walk/run` (4–6f x 3 direções), `attack/cast` (4–5f x 3 direções), `hit` (2f), `death` (4–5f) *(Side-Left gerado via `flip_h` na Godot)* | 1 folha por estado com 3 linhas (`Row 1: Front/Down`, `Row 2: Side/Right`, `Row 3: Back/Up`) x `4` ou `6` colunas; alinhamento estrito pelo ponto pivô dos pés (*bottom-center anchor*). |
| **Fighting / Beat-'em-up / Hack & Slash 2D** | `idle_stance` (6f), `walk_forward/back` (6f), `light_punch/slash` (4f), `heavy_combo` (6–8f com smear frame), `block/parry` (2–3f), `jump_arc` (4f), `knockback_hit` (3f), `knockdown_getup` (6f), `victory/special` (6f) | Tiras `6x1` ou `8x1` por golpe para preservar arcos amplos sem invadir a célula vizinha; fundo chroma `#00FF00` ou RGBA transparente. |
| **Tactical / Turn-Based / Visual Novel Chibi** | `idle_breathe` (4f), `step_move` (4f), `skill_cast` (5f), `hurt` (2f), `ko` (4f) + **Expressões de Retrato** (`neutral`, `happy`, `angry`, `shocked`, `injured`) | Grade `4x1` / `5x1` em `2K` + folha `3x2` separada para bustos de diálogo. |

### 5.2 Regras Técnicas Críticas de Prompt para Sprite Sheets no Nano Banana 3

Todo prompt de animação 2D **precisa** explicitar estas 6 travas para evitar sprites inutilizáveis:

1. **Âncora Multi-Referência (`Ingredient 1`):** conecte **sempre** a Ficha Mestre aprovada do personagem (e, se precisar manter a proporção entre animações, também o sprite `idle` já aprovado como `Ingredient 2`).
2. **Grade Matemática Exata & Espaçamento Uniforme:** declare exatamente quantas linhas × colunas e tamanho relativo da margem (*"Arranged in an exact single horizontal strip of 6 evenly spaced frames (6 columns x 1 row) inside invisible uniform square bounding boxes, strictly aligned along a common baseline floor line at foot level"*).
3. **Semantica de Movimento Frame a Frame:** descreva o que acontece em **cada frame chave** (`Frame 1: contact... Frame 2: down/squash... Frame 3: passing... Frame 4: high-point/stretch... Frame 5: anticipate/strike... Frame 6: follow-through`), pois isso gera interpolação visual muito mais fiel ao ciclo de 12 princípios da animação!
4. **Orientação Única (+X Right) & Consistência de Volume:** peça explicitamente direção fixa (`all frames facing strictly right in consistent 2D side-view`), mesma altura de cabeça-aos-pés em todos os quadros e mesma espessura de contorno/pixel scale.
5. **Separação Limpa de Fundo:** use `"true transparent background (RGBA PNG)"` ou `"flat unshaded solid chroma-key green background (#00FF00)"` (para pixel art/outline escuro use fundo sólido contrastante sem sombras projetadas no chão, facilitando recorte automático por script Python/Godot sem apagar anti-aliasing).
6. **Proibição Semântica de Poluição:** *"Free of visible grid lines, borders, frame numbers, text labels, cast shadows, or motion-blur trails that cross outside each cell's bounds."*

### 5.3 Template — Prompt de Animação 2D (Nano Banana 3 + Flow)
```text
Using Ingredient 1 as the strict master character sheet for [Character Name] (preserving exact facial design, silhouette proportions, hair shape, [Outfit Details + #HEX], and [Style: crisp pixel art / hand-drawn cel-shaded linework]). Generate a technical 2D game animation sprite sheet strip for the "[ANIMATION_NAME]" cycle ([e.g., 6-frame run cycle]).

Layout & Alignment:
Arranged in an exact single horizontal row of [N] evenly spaced frames ([N] columns x 1 row) on a flat unshaded [true transparent RGBA background / solid uniform chroma-key green #00FF00 background]. Every frame shares an identical character scale, identical baseline foot anchor height, and generous uniform padding so limbs and weapons never touch or overlap adjacent frame bounds. All frames face strictly right (+X side-view / cardinal direction as specified).

Frame-by-Frame Motion Breakdown:
- Frame 1 ([Role, e.g. Contact A]): [exact leg, torso, arm, cloak/weapon position].
- Frame 2 ([Role, e.g. Recoil/Down]): [exact squash, weight shift, secondary cloth motion].
- Frame 3 ([Role, e.g. Passing]): [exact mid-stride / wind-up silhouette].
- Frame 4 ([Role, e.g. High Point / Strike Peak]): [exact stretch / smear / weapon arc].
- Frame 5 ([Role, e.g. Contact B / Follow-through]): [exact opposite stride / deceleration].
- Frame 6 ([Role, e.g. Recovery]): [exact loop bridge cleanly back into Frame 1].

Rendering Rules:
Consistent [pixel grid / ink line weight] across every single frame, crisp sharp silhouette edges with zero color bleeding into the background, zero ground drop-shadows, zero drawn grid lines, and zero text annotations or frame numbers.
```

### 5.4 Fluxo Vídeo-para-Sprite + SFX (Google Flow Video Anti-Deformação)
Quando o usuário optar por gerar animações via **Google Flow Video** a partir das Fichas Mestre para depois extrair **Sprite Sheets + SFX** automaticamente (para `.assets-downloads/animações/` e `.assets-downloads/SFX/`), **NUNCA** use prompts de grade (`6x1` / `6x5`) dentro do gerador de vídeo. Aplique o fluxo em **2 etapas anti-deformação**:

1. **Etapa A — Imagem-Base Isolada (`img_*`, Nano Banana 3, `1:1`, `2K`, `#00FF00`):**
   - Suba a Ficha Mestre (`Ingredient 1`) e isole **1 único personagem** em pose neutra inicial, na orientação exata do jogo (`Side-View +X` economiza até 5× em relação a Top-Down 4/8-dir), ocupando **`55–65%` da altura central com `25–30%` de margem vazia verde `#00FF00`** ao redor (impede armas e capas de baterem na borda e deformarem).
2. **Etapa B — Clipes Atômicos Curtos (`vid_*`, Google Flow Video, `2–3s` por ação):**
   - Para o protagonista e chefes, gere **1 ação por vídeo** (ou no máximo **2 clipes curtos** por inimigo/chefe: `_locomotion` e `_combat_death`), nunca 4 transições bruscas num clipe longo;
   - Inclua **todas as 5 travas anti-deformação**:
     1. *Câmera tripé 100% imóvel:* `"Locked motionless 2D orthographic tripod camera, zero zoom, zero pan, zero tilt, zero 3D perspective turn."`
     2. *Fundo limpo:* `"Flat unshaded solid chroma-key green background (#00FF00), zero cast ground shadows, zero floor texture."`
     3. *Trava anatômica e de silhueta:* `"Strict anatomical and silhouette lock: preserve exact head size, pixel density, #0D0E14 outline thickness, #HEX palette, and starting orientation on every frame."`
     4. *Trava rígida de arma (`Weapon Rigidity Lock`):* `"Keep weapon strictly rigid with constant length, thickness, and hilt geometry — never bend, rubberize, warp, stretch, or duplicate the blade/staff/hammer."`
     5. *Energia/VFX contidos + Áudio isolado:* `"Render energy arcs as crisp sharp shapes with zero hazy bloom or screen-filling smoke obscuring face/body. Audio: strictly isolated dry foley sound effect timed to motion, zero background music, zero ambient wind."`

---

## 6. Categoria E — Prompts de UI/UX Mockups (Anti-Slop Moderno)

Todo projeto (2D ou 3D) exige prompts dedicados em `21-prompts-ui-ux.md` cobrindo pelo menos:
- **Menu Principal (`ui_01_title_screen.png`)**
- **HUD In-Game (`ui_02_hud_gameplay.png`)**
- **Inventário / Mapa / Diário / Pause (`ui_03_inventory_pause.png`)**
- **Caixa de Diálogo / Interação + Tela Final (`ui_04_dialogue_endgame.png`)**

Regras obrigatórias no prompt de UI/UX para Nano Banana 3 (`16:9`, `2K`):
- **Sem *AI Slop*:** evitar gradientes roxo/ciano neon genéricos, brilhos de vidro exagerados, fontes borradas ou elementos amontoados no centro.
- **Contraste & Hierarquia:** definir `#HEX` do scrim fosco de fundo (ex.: `#090C11` a 75–85% opacidade), divisórias finas `1px`, barra lateral de foco ativa `#HEX`, margens *safe-area* (`48px`), hierarquia tipográfica clara (`Display`, `Heading`, `Body`, `Monospace/Stats`) e **textos reais entre aspas duplas** (ex.: `"NEW GAME"`, `"CONTINUE"`, `"SETTINGS"`, `"EXIT"`).
- **Adaptado ao Gênero:** HUD minimalista diegético para Horror 3D; corações/energia + contador limpo em canto superior esquerdo para Plataforma 2D; barra de turnos/cartas com leitura instantânea em Tactical/Deckbuilder.

---

## 7. Categoria F — Prompts de Props, Itens & Animações de Props

Todo prop interativo, colecionável ou de cenário previsto na Bíblia precisa de prompt próprio (estático e, quando aplicável, em tira/folha de animação). **Em projetos `3d`/`hybrid`:** para converter props, armas e equipamentos estáticos em **`.glb` PBR** com `TRELLIS.2` Q8 (`trellis.cpp` + `BiRefNet MIT`), utilize o padrão obrigatório de **7 blocos** em [trellis2-3d-props-guide.md](trellis2-3d-props-guide.md) (`templates/trellis2_q8_kaggle_props.ipynb`).

| Grupo de Props | Variantes Estáticas | Ciclos Animados Recomendados (2D / Sprite Sheet) |
| :--- | :--- | :--- |
| **Contêineres & Portas** | Baú fechado/aberto, porta, alavanca, grade, interruptor | `abrir` (`4–6f`), `fechar`, `alavanca_ativando` (`3–4f`) |
| **Luzes & Pontos de Checkpoint** | Tocha, lanterna, fogueira, altar/totem, terminal | `chama_loop` (`4–6f`), `ativacao_checkpoint` (`6f`), `pulso_emissivo` (`4f`) |
| **Pickups & Consumíveis** | Moedas, gemas, chaves, poções, munição, fitas/documentos | `flutuar_brilho_loop` (`4–6f`), `coletado_burst` (`4f`) |
| **Armadilhas & Plataformas** | Espinhos, serra, placa de pressão, plataforma frágil | `estender/retrair` (`4f`), `rachando_quebrando` (`5f`) |

### Template — Prop + Animação (2D ou 3D Reference)
```text
Using Ingredient 1 (concept_01_world_moodboard.png) to lock the exact [Canonical Style] rendering, outline thickness, and palette ([HEX codes]).
Create a clean game asset sheet / animation strip for the prop "[PROP_NAME]" in [exact camera angle: strict 2D side-view / 3/4 top-down / orthographic front-and-side 3D reference].
[For animated 2D prop]: Arranged as a single horizontal row of [N] evenly spaced frames ([N]x1) with identical base pivot alignment on a true transparent RGBA PNG background (or flat solid chroma #00FF00): Frame 1 ([closed/idle state]), Frame 2 ([anticipation/spark]), Frame 3 ([mid-opening/peak motion]), Frame 4 ([fully open/resolved state]).
Crisp readable silhouette, faithful surface wear, zero ground cast shadows, zero grid lines, zero labels.
```

---

## 8. Categoria G — Prompts de Ambientação, Vegetação & Animações Ambientais

Inclua **absolutamente todos** os elementos de bioma e natureza necessários ao jogo: árvores (copa e tronco), arbustos, moitas de flores/fungos, gramíneas, cipós, pedras, ruínas, cachoeiras/superfície d'água e névoas.

- **Consistência:** anexe `Ingredient 1 = concept_01_world_moodboard.png` (e, se o objeto estiver dentro de um cenário já aprovado, `Ingredient 2 = env_XX.png` para igualar matiz e luz).
- **Árvores & Folhagem Animadas ao Vento (2D / 2.5D):** gere a árvore base limpa (ou separada em tronco estático + copa balançante) e, quando o jogo tiver vento/vida ambiental, peça tira `4x1` ou `6x1` em loop perfeito (*seamless wind sway loop*) sem mover a base das raízes!
- **Água / Cachoeira / Fumaça / Bioluminescência:** peça tira vertical ou horizontal em loop contínuo (`4f` ou `6f`), mantendo bordas alinhadas para encaixar em `AnimatedSprite2D` ou `TileSet` animado na Godot.

### Template — Árvore / Vegetação com Animação de Vento (`4x1` ou `6x1`, `2K`)
```text
Using Ingredient 1 (concept_01_world_moodboard.png) as strict art-style, shading, and color palette reference (bark tone #HEX, primary foliage #HEX, highlight foliage #HEX).
Generate a seamless 2D environmental animation sprite strip for "[TREE_OR_FOLIAGE_NAME] swaying gently in the wind", viewed from [strict 2D side-view / 3/4 top-down perspective].
Arranged in 1 horizontal row of 4 evenly spaced identical bounding-box frames (4x1) on a true transparent RGBA PNG background (or flat #00FF00 chroma):
- Frame 1 (Neutral): trunk anchored firmly at bottom-center; upper canopy leaning 1 degree left.
- Frame 2 (Peak Sway Right): upper canopy and hanging vines curving gracefully 6 degrees right while the lower trunk stays stationary.
- Frame 3 (Return Mid): foliage settling back near center with slight trailing leaf separation.
- Frame 4 (Counter Sway Left): gentle 4-degree sway left looping smoothly back into Frame 1.
Zero root displacement, zero cut-off leaves at cell borders, zero ground shadows, zero drawn grid lines or text.
```

---

## 9. Categoria H — Prompts de VFX, Ataques, Skills & Dashes (Por Gênero)

Sempre que o gênero exigir combate, mobilidade ou magia, gere prompts dedicados em tira/folha para os efeitos separados do corpo do personagem (facilitando reutilização e batching na Godot):
- **Ataques & Cortes:** arcos de corte (*slash smear arcs*), estocadas, impactos (*hit sparks*), quebras de escudo.
- **Skills & Magias:** círculos de conjuração, projéteis em voo + explosão ao colidir, ondas de choque, pilares elementais, auras de buff/cura.
- **Dash & Mobilidade:** rastro de poeira no arranque, *dash wind streaks*, anéis de pulo duplo, partículas de pouso pesado.

---

## 10. Entrega Obrigatória: Catálogo Mestre Único para Google Flow (`Nome + Prompt`)

Além dos guias por especialidade, **todo projeto** deve consolidar (em `19-catalogo-prompts-google-flow.md` no perfil `campaign`, ou `05-prompts-referencias.md` no perfil `compact`) um **Catálogo Mestre Completo** pronto para copiar e colar em ordem de dependência, listando **100% dos assets previstos nas Bíblias** no formato direto:

```markdown
### `<id_unico>` — <Nome Legível do Asset / Ação>
- **Categoria:** <Arte Conceitual | Personagem Ficha | Personagem Animação | Inimigo | Chefe | Prop + Animação | Background / Parallax | Ambientação / Árvore + Animação | VFX / Skill | UI/UX>
- **Configuração Flow (Nano Banana 3):** `<Aspect Ratio>` | `<Resolução>` | `<Fundo>`
- **Ingredients (Anexar no Flow):** `<lista exata dos arquivos .png já gerados acima>`
- **Prompt (Copiar e Colar no Flow):**
> <Prosa completa hiperdetalhada em inglês com HEX, escala, ângulo, breakdown frame-a-frame se animado, e restrições semânticas limpas.>
```

**Exemplos de cobertura exaustiva esperada no arquivo separado:**
- `personagem_principal_sheet` + `personagem_principal_idle` + `personagem_principal_andando` + `personagem_principal_correndo` + `personagem_principal_pulo` + `personagem_principal_ataque_1` + `personagem_principal_ataque_2` + `personagem_principal_skill_1` + `personagem_principal_dash` + `personagem_principal_dano` + `personagem_principal_morte`
- `inimigo_01_sheet` + `inimigo_01_idle` + `inimigo_01_patrulha` + `inimigo_01_ataque` + `inimigo_01_dano` + `inimigo_01_morte`
- `chefe_01_sheet` + `chefe_01_idle` + `chefe_01_ataque_pesado` + `chefe_01_skill_fase_2` + `chefe_01_derrota`
- `prop_bau_fechado_abrindo_anim` + `prop_tocha_parede_anim` + `prop_chave_flutuando_anim`
- `background_camada_01_ceu` + `background_camada_02_montanhas_parallax` + `background_camada_03_ruinas_parallax` + `tileset_piso_plataformas`
- `ambientacao_arvore_01_estatica` + `ambientacao_arvore_01_balanco_vento_anim` + `ambientacao_grama_balanco_anim` + `ambientacao_cachoeira_loop_anim`
- `vfx_dash_rastro` + `vfx_skill_1_impacto`
- `ui_title_screen` + `ui_hud_gameplay` + `ui_inventario_pausa`
- **Quando Comercial / Steam + 100% Google Flow:** incluir `steam_store_key_capsules` (`4K`), `ui_steam_achievements_30_icons`, `ui_input_glyphs_sheet` (Teclado/Xbox-Deck/PS), além de tabela completa de **Trilhas + SFX extras no Google Flow Music** (`.ogg` `-14 LUFS` para músicas e `.wav` para SFX).
