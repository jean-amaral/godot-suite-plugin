---
name: godot-interview
description: Gatilho e roteiro oficial para `/grill-me godot-interview` (entrevista interativa de concepção de jogos Godot 4.8+). Inicia sempre direcionando Dimensão (2D/3D/Híbrido), Gênero (27 guias), Estilo Visual e Escopo, bifurca dinamicamente carregando as skills certas (2D ou 3D + Gênero + Pesquisa), conduz a etapa obrigatória de Concepção Completa do Personagem (aparência, sexo, idade, raça, personalidade, habilidades, ataques, skills, dashes), cenários, props/ambientação animados e UI/UX antes de inicializar `.bibles/` e o Catálogo Mestre do Google Flow. Keywords: godot-interview, grill-me, entrevista, concepção de jogo, brainstorming Godot, 2D ou 3D, personagem, skills.
---

# Godot Interview — Gatilho `/grill-me godot-interview`

Esta skill conecta o modo de entrevista rigorosa (`/grill-me`) diretamente à arquitetura de **65 skills** e ao pipeline oficial **Godot 4.8+**.

> **Gatilho de Ativação:** sempre que o usuário digitar `/grill-me godot-interview`, mencionar `godot-interview` ou pedir uma entrevista guiada para planejar um novo jogo Godot, siga estritamente esta árvore de decisão — fazendo perguntas em blocos curtos (estilo `/grill-me`, nunca um paredão gigante de 30 perguntas de uma vez).

---

## Turno 1 — Ancoragem Inicial Obrigatória (As Primeiras Perguntas)

Comece imediatamente travando os **4 eixos estruturais** (pois eles determinam quais skills do plugin serão carregadas na etapa seguinte):

1. **Pergunte via `ask_question` (rápido e clicável):**
   - **Dimensão & Projeção:** `2D Side-View (Side-Scroller / Platformer / Metroidvania — +X com flip_h, 5× mais rápido para animações)`, `2D (Top-Down / Isométrico — 4 ou 8 direções)`, `3D (FPS / 3ª Pessoa / Exploração)`, ou `Híbrido (HD-2D / 2.5D)`.
   - **Estilo Artístico Canônico:** `Pixel Art (16/32-bit)`, `Hand-Drawn / Cel-Shaded`, `PSX / Retro Low-Poly 3D`, `Stylized PBR`, `Dark Realistic PBR`, ou `Outro / Cocriar comigo`.
   - **Escopo & Alvo Comercial:** `Jogo Completo Steam (campaign + Conquistas, Steam Deck, Boss Rush/NG+, Cápsulas)`, `Campanha Indie / Itch (campaign)`, ou `Vertical Slice / Protótipo / Arcade (compact)`.
   - **Plataforma Alvo & Fonte de Assets:** `PC Desktop / Steam (Windows/Linux/Steam Deck)`, `Web (HTML5)`, `Mobile (Android/iOS)`, ou `VR / OpenXR` *(e confirme já se a produção de assets/animações será **Google Flow [2D]**, **NVIDIA Kimodo no Colab [3D `.glb`]** e/ou **Assets Gratuitos CC0/CC-BY**)*.
2. **Na mesma mensagem (pergunta aberta curta):**
   - Qual é a **ideia central / fantasia do jogador** e o **gênero principal** (ou combinação de gêneros, ex.: *Metroidvania Dark Fantasy*, *Survival Horror*, *Action RPG Roguelike*, *Plataforma Puzzle*, *Visual Novel*, etc.)? *(Se o usuário quiser sugestões, apresente 3 propostas enxutas já alinhadas aos 27 guias de `godot-genres`).*

---

## Turno 2 — Bifurcação Guiada pelas Skills + Pesquisa (Antes das Próximas Perguntas!)

Assim que o usuário responder ao **Turno 1**, **antes de fazer o próximo bloco de perguntas**, leia seletivamente apenas as skills do plugin correspondentes à escolha feita:

1. **Skill do Gênero (`godot-genres`):**
   - Abra o guia exato em `../godot-genres/references/genres/<genero>/guide.md` para extrair decisões críticas de loop, controles, câmera, combate e progressão daquele gênero.
2. **Ramo `2D` ou `Híbrido` (`2d` / `hybrid`):**
   - Carregue apenas os guias pertinentes de:
     - [godot-characterbody-2d](../godot-characterbody-2d/SKILL.md) (coyote time, jump buffer, top-down vs side-view);
     - [godot-tilemap-mastery](../godot-tilemap-mastery/SKILL.md) (`TileMapLayer` + custom data + autotiling);
     - [godot-2d-physics](../godot-2d-physics/SKILL.md) & [godot-2d-animation](../godot-2d-animation/SKILL.md) (`SpriteFrames`, `AnimatedSprite2D`, rig cutout);
     - [godot-camera-systems](../godot-camera-systems/SKILL.md) (deadzones, look-ahead, trauma shake);
     - [godot-ai-navigation](../godot-ai-navigation/SKILL.md) / [godot-particles](../godot-particles/SKILL.md) se houver inimigos e VFX intensos.
3. **Ramo `3D` (`3d`):**
   - Carregue apenas os guias pertinentes de:
     - [godot-physics-3d](../godot-physics-3d/SKILL.md) (Jolt Physics 5.6+, `CharacterBody3D`, `PhysicalBoneSimulator3D`, `*_into` zero-alloc);
     - [godot-3d-lighting](../godot-3d-lighting/SKILL.md) & [godot-3d-materials](../godot-3d-materials/SKILL.md) (`AreaLight3D`, Contact Shadows, Multi-Bounce AO, ORM PBR, `TextureStreaming`);
     - [godot-3d-world-building](../godot-3d-world-building/SKILL.md) (`GridMap`/`MeshLibrary`, bake de `CSG`);
     - [godot-camera-systems](../godot-camera-systems/SKILL.md) (`SpringArm3D` / FPS rig) & [godot-particles](../godot-particles/SKILL.md) (`Trail3D` nativo 4.8+);
     - [godot-animation-tree-mastery](../godot-animation-tree-mastery/SKILL.md) (`SkeletonModifier3D` / `IKModifier3D`).
4. **Ramo Plataforma & Pesquisa Complementar:**
   - Se for Mobile, Web ou VR, consulte [godot-platforms](../godot-platforms/SKILL.md).
   - Se o usuário citar referências visuais específicas, mecânicas incomuns ou precisar validar recursos recentes da engine, faça uma pesquisa rápida (`search_web` ou `gemini_search_docs`) para enriquecer as perguntas e decisões com fatos concretos.

---

## Turnos 3 a 5 — Entrevista Progressiva (Estilo `/grill-me`, 1 Foco por Turno)

Agora conduza os próximos turnos resolvendo cada ramo da árvore de decisão com base nas skills lidas:

### Turno 3 — Gameplay, Feel, Câmera & Sistemas Críticos (Baseado nas Skills 2D/3D + Gênero)
Faça 3–5 perguntas cirúrgicas derivadas das skills carregadas:
- Ex. em **2D Platformer**: sensibilidade de pulo (coyote time / variável), estrutura de fases (fases lineares vs mapa conectado estilo Metroidvania), combate corpo a corpo vs projétil, necessidade de `Parallax2D` e iluminação `PointLight2D`.
- Ex. em **3D Horror / Action**: câmera (1ª pessoa, sobre-o-ombro `SpringArm3D`, fixa PSX ou orbit), escala de cenários em metros, uso de física/ragdoll Jolt, inventário (grade/slots/peso) e nível de obscuridade/iluminação.

### Turno 4 — Etapa Dedicada à Concepção do(s) Personagem(ns) (Obrigatória)
Siga integralmente a **Etapa 2** de [pre-bible-interview.md](../godot-project-bibles/references/pre-bible-interview.md) para fechar protagonista(s), inimigos principais e chefe(s):
- **Identidade:** nome, **sexo / gênero**, **idade**, **raça / espécie / origem**;
- **Aparência Física & Silhueta:** porte, rosto/olhos, cabelo, cicatrizes/marcas e **acessório-assinatura**;
- **Vestuário & Paleta `#HEX`:** peças em camadas, cores dominantes e evolução visual;
- **Personalidade, Motivação & Voz:** temperamento, objetivo, fraqueza trágica, tom de diálogo;
- **Habilidades & Kit de Ações:** movimentação (`idle`, `andar`, `correr`, `pular`, `agachar`, `dash`), ataques básicos/combos, **skills especiais / magias / gadgets**, dano/morte — já listando tudo o que precisará de animação/prompt no Google Flow.

### Turno 5 — Cenários, Backgrounds, Props + Animações, Método Flow & UI/UX
Siga as **Etapas 3 e 4** de [pre-bible-interview.md](../godot-project-bibles/references/pre-bible-interview.md):
- Quais biomas/áreas/atos compõem o jogo e quantas camadas de `Parallax2D` existem;
- Lista de **props interativos + suas animações** (baús, portas, tochas, pickups, armadilhas) e **ambientação + animações** (árvores ao vento, grama, água, cristais);
- **Método de Produção das Animações & Áudio:**
  - **2D:** confirmar se serão **Folhas Estáticas no Nano Banana 3** ou **Imagem-Base `img_*` → Google Flow Video Anti-Deformação `vid_*` → Extrator de Sprite Sheets + SFX** (entregues em `.assets-downloads/animações/` e `.assets-downloads/SFX/`) + **Google Flow Music**;
  - **3D / Híbrido:** confirmar uso de **Humanoit MCP (`criar-personagem`)** para corpo base limpo, **NVIDIA Kimodo no Google Colab** (`kimodo_godot_animations.ipynb` → **`.glb` exclusivo**, prompts de 5 partes com âncora de postura consistente) para animações humanoides, e **`TRELLIS.2` Q8 (`trellis2_q8_kaggle_props.ipynb` no Kaggle `T4 x2` / Colab `T4` → `.glb` PBR, `MIT` + `BiRefNet MIT`)** para **props, armas, escudos e equipamentos estáticos** criados separadamente (prompts de **7 blocos**). Confirmar a organização em pastas (`res://assets/characters/<personagem_id>/` + `items/`, `res://assets/props/`, `res://assets/environment/props/`).
- Direção de **UI/UX** (HUD, menus, acessibilidade, glifos dinâmicos PC/Steam Deck, `Control` UI SFX 4.8) e requisitos Steam (`22-steam-lancamento-e-conquistas.md` se comercial).

---

## Encerramento da Entrevista → Criação das Bíblias (Fase 1)

Quando todas as decisões estiverem fechadas sem contradições:
1. Apresente um **Blueprint Resumo da Entrevista** listando:
   - Decisões de design + ficha resumida dos personagens;
   - **Stack exata de Skills do Plugin** que serão usadas na produção (ex.: `godot-characterbody-2d`, `godot-tilemap-mastery`, `godot-2d-animation`, `godot-genres/metroidvania`, `godot-combat-system`, etc.);
   - Lista prevista dos prompts que irão para o Catálogo Mestre Google Flow (**Nano Banana 3**).
2. Peça o **OK final do usuário** e, confirmado, acione [godot-project-bibles](../godot-project-bibles/SKILL.md) rodando `init_bibles.py init --project ... --profile ... --dimension ... --genre ... --style ...`, preenchendo `.bibles/` completo (com `19-catalogo-prompts-google-flow.md` / `05-prompts-referencias.md`) e preparando a `.project_brain/MEMORY.md` com a **Fila de Construção Por Partes** para a Fase 4!
