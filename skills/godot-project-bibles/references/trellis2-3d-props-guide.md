# Guia Oficial: Props & Equipamentos 3D com `TRELLIS.2` Q8 (`trellis.cpp` → `.glb` PBR → Godot 4.8)

Use este guia em projetos **`3d`** e **`hybrid`** para planejar nas **Bíblias (`.bibles/`)** **100% dos props, armas, escudos, armaduras rígidas, móveis, itens e equipamentos estáticos** — criados **separadamente do corpo base do personagem** (`char_XX_*_base_clean` no Humanoit) com o **máximo nível de detalhes**, reconstruídos em **`.glb` PBR** usando **`TRELLIS.2` Q8 (`pwilkin/trellis.cpp`)** no **Kaggle grátis (`GPU T4 x2`)** ou **Google Colab (`T4` padrão)**.

> **Artefato pronto incluído neste plugin (`../templates/`):**
> - [`trellis2_q8_kaggle_props.ipynb`](../templates/trellis2_q8_kaggle_props.ipynb) — Notebook **1-clique** com **Gradio Studio Pro Dark** (aba *Single / Multi-View 360°* + aba *Lote paralelo `T4 x2`*), preview 3D interativo (`gr.Model3D`), preview do recorte `BiRefNet` (`*_cutout.png`), auto-descoberta de `.glb` no disco (`🔄`), detecção dinâmica de flags (`--help`) compatível com `v0.8.1` e releases novas, exportação exclusiva em `.glb` + `manifest.json` de licenças.

---

## 1. Escopo Oficial & Licenças Comerciais

- **O que usar no `TRELLIS.2` Q8:** props e equipamentos **estáticos rígidos** — armas brancas/de fogo, escudos, capacetes/elmos, ombreiras/peitorais rígidos, amuletos, frascos/poções, chaves, baús, mesas, cadeiras, altares, estátuas, lanternas, caixas, ferramentas, pickups e peças arquitetônicas hero.
- **O que NÃO fazer aqui:** personagens humanoides animados (use **`criar-personagem` / Humanoit MCP** para corpo base + **NVIDIA Kimodo** para animações `.glb`). O `TRELLIS.2` não gera *rig* nem animações.

| Componente | Licença | Status Comercial |
| :--- | :--- | :--- |
| **`microsoft/TRELLIS.2-4B`** | **MIT** | ✅ Uso comercial livre |
| **`BiRefNet`** (recorte de fundo) | **MIT** | ✅ Uso comercial livre (**nunca usar `RMBG` — CC BY-NC 4.0!**) |
| **`DINOv3` (`timm` ungated)** | Meta DINOv3 License | ✅ Permite jogos comerciais (restringe uso militar/nuclear/ITAR) |
| **`trellis.cpp`** (GGML/CUDA) | Código aberto | ✅ Sem conflitos de PyTorch/`flash_attn` |

- **Sem token do Hugging Face:** todos os **10 pesos `Q8`** de `ilintar/trellis2-gguf/q8` (~`9,31 GiB`) são públicos.

---

## 2. Organização Obrigatória na Godot 4.8 (Separado do Corpo Base)

Como **todos os equipamentos e itens são criados separadamente do personagem**, siga exatamente a mesma disciplina de pastas do Kimodo/Humanoit:

```text
res://assets/
├── characters/
│   ├── player/
│   │   ├── player.glb                        # Corpo base / personagem (Humanoit)
│   │   ├── player_bonemap.tres
│   │   ├── player_animation_library.res
│   │   ├── animations/*.glb                  # Animações Kimodo
│   │   └── items/                            # Equipamentos/armas/armaduras EXCLUSIVOS deste personagem
│   │       ├── item_espada_principal.glb
│   │       ├── item_escudo_torre.glb
│   │       └── item_elmo_ferro.glb
│   └── boss_<nome>/
│       └── items/
│           └── item_foice_chefe.glb
├── props/                                    # Props interativos/gerais reutilizáveis (baús, poções, chaves)
│   ├── prop_bau_ferro.glb
│   └── prop_pocao_cura.glb
└── environment/
    └── props/                                # Props estáticos de cenário/bioma (móveis, altares, estátuas)
        ├── prop_mesa_madeira.glb
        └── prop_tocha_parede.glb
```

- **Caixa de entrada obrigatória (Staging `.assets-downloads/`):** disponibilizar todos os `.zip`s / `.glb`s gerados no Kaggle/Colab (e imagens-fonte) em `<projeto>/.assets-downloads/props_trellis2/` (sempre com `.gdignore` e `.gitignore`). **Promoção sob demanda:** o agente **não** importa tudo de uma vez — ao construir cada personagem ou cenário, ele puxa de `.assets-downloads/` **apenas os props/itens necessários naquele momento** e promove em `snake_case` para a pasta real (`res://assets/characters/<personagem_id>/items/`, `res://assets/props/` ou `res://assets/environment/props/`).
- **Apenas `.glb`** (sem `.obj`/`.ply`/arquivos temporários na pasta final do jogo).

---

## 3. Hardware Real & Comportamento Validado (`T4`)

| Ambiente | RAM / VRAM | Desempenho Validado (`Q8`, `res=1024`) | Observações |
| :--- | :--- | :--- | :--- |
| **Kaggle `GPU T4 x2`** (grátis) | ~30 GB RAM / 2×16 GB VRAM | **2 props em paralelo** na aba *Lote* | 30 h/semana grátis (exige SMS + fim de carência anti-abuso em conta nova). Pesos vão para `/tmp/trellis_studio/` para não lotar os ~20 GB do *Output*. |
| **Colab `T4` padrão** | 12,7 GB RAM / 15 GB VRAM | **~240 s (4 min)** | ✅ **Não precisa de High-RAM!** Medido via `nvidia-smi`: **`100% GPU-Util`**, **`70W / 70W` TDP**, pico **`~1,7 GiB` VRAM** por estágio (`per-stage load/free`). |
| **Colab `L4` / `A100`** | 53–83 GB RAM / 22,5–40 GB VRAM | Mais rápido por prop | Opcional se quiser acelerar muito gerações `1024`/`1536` individuais. |

- **Aviso falso-positivo no Colab:** como o `trellis-cli` fecha o processo ao concluir (liberando a VRAM para `0,3 GB`), o Colab pode mostrar *"não está usando a GPU"*. **Não troque para ambiente padrão** (apenas feche o aviso).
- **Por que manter em VRAM não acelera:** o próprio `trellis-server` faz `per-stage load/free` para caber em 15 GB; o tempo está quase todo nos *flows* com a T4 a 100%.
- **Estratégia rápida de produção:** valide forma e `seed` em **`res=512` (`steps=8`)** → depois gere **somente a seed vencedora** em **`res=1024` (`steps=12`)** (`1536` apenas para peças hero).
- **Compatibilidade `v0.8.1`:** o notebook inspeciona `trellis-cli --help` automaticamente. No binário pré-compilado `v0.8.1`, `--faces`, `--normal-map` e `--view` (multi-view) ainda não existem e são omitidos sem erro (usa simplificação QEM automática: ~300K @1024 / ~150K @512). Quando sair release nova (`v0.9+`), ativam automaticamente.

---

## 4. Padrão de Excelência para Prompts (`item_XX_*` / `prop_XX_*`) — 7 Blocos Obrigatórios

Uma reconstrução 3D só fica impecável se a **imagem de referência** (gerada no **Nano Banana 3 / Google Flow**) for pensada **para um reconstrutor 3D**, e não apenas como ilustração bonita. Todo prompt em `*-prompts-props-equipamentos-3d-trellis2.md` deve ser **prosa contínua em inglês (90–160 palavras)** contendo todos os **7 blocos**:

1. **Objeto Único Isolado & Enquadramento Limpo:** declarar exatamente 1 objeto, centralizado inteiro no quadro, com **15–20% de margem vazia** em volta de pontas, lâmina, base ou cabo (nunca cortar nenhuma extremidade!).
2. **Ângulo Ótimo para Reconstrução 3D:** vista **três-quartos frontal leve** (*slightly angled front three-quarter view*) para revelar **espessura + silhueta** ao mesmo tempo (evitar perfil 100% chapado que esconde profundidade).
3. **Solidez, Espessura & Anti-Buraco:** forçar geometria robusta — espessura real em lâminas, colarinhos e rebites *chunky*, alças sólidas e couro/corda **enrolados apertados**. **Proibido:** correntes ultrafinas, panos/fios soltos balançando, pontas agulha invisíveis, vidro totalmente transparente ou peças flutuando no ar (viram buracos ou blocos no *dual contouring*).
4. **Anatomia Estrutural Parte-a-Parte:** detalhar cada sub-peça com vocabulário real de engenharia/ofício (ex.: arma → `blade, fuller groove, bevel edge, guard/crossguard, riveted socket collar, shaft/grip, wrap bands, pommel`; baú → `arched timber lid, iron corner brackets, strap hinges, keyhole escutcheon plate, clasp latch, side carrying handles, plank base`).
5. **Materiais PBR & Paleta `#HEX` Travada:** especificar **exatamente** códigos `#HEX`, acabamento de *roughness* (fosco, acetinado, polido), oxidação/ferrugem nos cantos, marcas de batalha, desgaste nas quinas, veios da madeira e costuras do couro (coerentes com `00-indice.md` e `Ingredient 1 = concept_01_world_moodboard.png`).
6. **Iluminação de Estúdio Neutra & Fundo Sólido:** luz suave e difusa sem estouro especular (*even soft neutral studio lighting*), fundo **cinza sólido chapado `#D9D9D9`** (ou `#7F8590` para peças muito claras/metálicas, ou RGBA transparente PNG) para o **`BiRefNet` (MIT)** recortar sem comer brilhos metálicos; **zero sombra projetada no chão**, **zero mãos/manequim/suporte**.
7. **Restrições Semânticas Positivas (Anti-Ruído 3D):** zero fumaça, zero chamas, zero partículas mágicas, zero *bloom/glow* excessivo, zero *motion blur*, zero texto/marca-d'água, zero colagem/múltiplos objetos.

### Aspect Ratio Recomendado por Tipo de Prop (Google Flow)

| Categoria | Aspect Ratio (Flow) | `res` Teste → Final | `atlas` | Pasta Godot |
| :--- | :--- | :--- | :--- | :--- |
| **Armas longas (espada, lança, foice, cajado)** | **`9:16` ou `2:3`** (vertical) | `512` → `1024` (`1536` hero) | `2048` | `res://assets/characters/<id>/items/` |
| **Escudo, capacete/elmo, amuleto, poção, chave** | **`1:1`** (quadrado) | `512` → `1024` | `1024–2048` | `.../items/` ou `res://assets/props/` |
| **Peitoral, ombreira, bota, manopla (rígidos)** | **`1:1` ou `3:4`** | `512` → `1024` | `2048` | `res://assets/characters/<id>/items/` |
| **Baú, altar, poltrona, barril, lanterna** | **`1:1` ou `4:3`** | `512` → `1024` | `1024–2048` | `res://assets/props/` ou `environment/props/` |
| **Mesa larga, banco, estante, portão** | **`16:9` ou `4:3`** | `512` → `1024` | `2048` | `res://assets/environment/props/` |

> **Textura no GLB:** **`WebP`** (`--webp on`, padrão) é nativamente suportado pelo Godot 4.8 (`EXT_texture_webp`) e deixa os `.glb` muito mais leves. Use **`PNG`** (`--webp off`) apenas se for editar o `.glb` em outra ferramenta antiga sem WebP.

---

## 5. Exemplos de Referência de Alta Qualidade (Prontos para Adaptar)

### `item_01_foice_sombria` — Foice de Guerra Souls-like
- **Aspect:** `9:16` | **Resolução Flow:** `2K` | **Fundo:** `#D9D9D9` | **Pasta Godot:** `res://assets/characters/player/items/item_01_foice_sombria.glb`
```text
Single dark fantasy Souls-like war scythe weapon, completely isolated product render for 3D modeling reference, full length centered vertically with generous 20 percent empty margin around the entire blade tip and pommel. Slightly angled front three-quarter view showing both thickness and silhouette clearly. Heavy curved blackened forged steel crescent blade (#2A2D32) with weathered battle nicks, subtle hammered fuller groove, faint aged bronze engraved runes (#8C6B3F) near the spine, and oxidized matte iron edges. Reinforced gothic iron socket collar with chunky riveted flanges attaching the blade securely to a long stout dark ash wood shaft (#3E3128), subtly carved with worn ridges and tightly wrapped with weathered dark burgundy leather grip bands (#5A2226) and tarnished brass rings (#9B7B42). Solid spiked iron pommel at the base. Grounded realistic PBR materials: matte rough wood, oxidized hammered dark iron, brushed worn steel bevels, aged leather. Even soft neutral studio lighting, crisp silhouette, zero motion blur, zero glowing magic effects, zero smoke, zero particles, zero floating chains, zero loose dangling cloth, zero hands, zero cast shadow on a flat solid light gray background (#D9D9D9). Photorealistic game asset concept, ultra-detailed surface wear, no text, no watermark.
```

### `item_02_escudo_torre_ferro` — Escudo Pesado de Guardião
- **Aspect:** `1:1` | **Resolução Flow:** `2K` | **Fundo:** `#D9D9D9` | **Pasta Godot:** `res://assets/characters/player/items/item_02_escudo_torre_ferro.glb`
```text
Single heavy medieval iron kite tower shield, completely isolated 3D modeling reference asset centered with generous 18 percent empty margin on all sides. Slightly angled front three-quarter view revealing the thick curved rim depth, beveled reinforcement frame, and embossed front face. Weathered dark forged iron face plate (#34383F) scarred with deep sword gouges and surface pitting, framed by a chunky riveted hammered steel border (#59606B) with oxidized rust buildup inside recessed seams (#6B3F2B). Raised tarnished brass central crest emblem (#9E7D44) riveted solidly to the center boss, backed by thick dark oak structural planking subtly visible along the thick rim edge. Realistic physically accurate PBR roughness variation between matte oxidized recesses, worn brushed steel bevels, and satin aged brass. Even soft diffused neutral studio lighting, crisp unbroken silhouette, zero glow, zero particles, zero dangling banners or thin straps, zero hands or stands, zero ground cast shadow on a flat solid light gray background (#D9D9D9). Ultra-detailed game prop concept, no text, no watermark.
```

### `prop_01_bau_ferro_antigo` — Baú Interativo Fechado
- **Aspect:** `4:3` | **Resolução Flow:** `2K` | **Fundo:** `#D9D9D9` | **Pasta Godot:** `res://assets/props/prop_01_bau_ferro_antigo.glb`
```text
Single weathered dark fantasy wooden treasure chest with arched lid closed, completely isolated 3D game prop reference centered with generous 18 percent empty margin around the entire silhouette. Slightly angled elevated front three-quarter view displaying the top arch, front iron lock plate, and side thickness clearly. Built from thick aged dark oak planks (#423226) with pronounced wood grain, deep joints, and subtle edge splinter wear. Reinforced with heavy blackened forged iron strap bands (#2B2E33), chunky domed rivets, stout rounded corner brackets, a recessed heavy iron lock escutcheon plate with bold keyhole, and thick forged iron clasp latch and drop handles seated tight against the sides. Grounded realistic PBR materials: dry matte weathered timber, pitted oxidized dark iron, slight tarnished brass trim accents (#8A6F3E) on the lock rim. Even soft neutral studio lighting, crisp grounded base plane, zero floating dust, zero glowing treasure light, zero chains dragging away, zero floor shadow on a flat solid light gray background (#D9D9D9). Photorealistic game prop reference, no text, no watermark.
```

---

## 6. Checklist de Aprovação Visual (`gr.Model3D`) & Integração na Godot 4.8

Antes de clicar em **`✅ Aprovar`** no Studio:
- [ ] **Recorte `BiRefNet` (`*_cutout.png`):** silhueta inteira preservada, sem buracos comidos em áreas metálicas ou brilhantes.
- [ ] **Espessura e costas:** lâmina, alça, pomo ou tampa com volume sólido ao girar 360° (sem "lâmina papel" nem bolhas/resíduos flutuantes).
- [ ] **Textura PBR limpa:** cores `#HEX`, desgaste e nitidez coerentes sem esticamento excessivo nas laterais.
- [ ] **Sem artefatos de ruído:** zero fumaça solidificada, zero pedaço de fundo grudado.
- [ ] **Seed & metadados registrados:** `manifest.json` salvo com `seed`, `res`, `bbox_m` e licenças (`MIT` + `BiRefNet MIT` + `DINOv3`).

### Integração na Godot 4.8+
1. **Equipamentos em personagem rigado:** anexar o `.glb` via **`BoneAttachment3D`** no `%GeneralSkeleton` (ex.: `bone_name = "RightHand"` / `"LeftHand"` / `"Head"`), ajustando escala real com base no `bbox_m` do `manifest.json` e conferindo nas animações do Kimodo.
2. **Colisão em Jolt Physics 5.6+:** para props estáticos/físicos, preferir formas primitivas (`BoxShape3D`, `CapsuleShape3D`, `CylinderShape3D`) ou `ConvexPolygonShape3D` limpo — evitar `ConcavePolygonShape3D` denso em props móveis.
3. **Otimização / LOD & Batching:** o `v0.8.1` exporta malhas simplificadas (~150K–300K faces). Para props repetidos de cenário ou armas hero que exigem menos polígonos, decimar no Blender (`Decimate` + `Bake` de *normal map*) ou aguardar release do `trellis.cpp` com `--faces` e `--normal-map`.
4. **Conferência visual:** validar escala, encaixe na mão e iluminação na Godot via prints (`godot-agent-vision`) e `--headless --check-only` (sem fechar o editor aberto do usuário!).
