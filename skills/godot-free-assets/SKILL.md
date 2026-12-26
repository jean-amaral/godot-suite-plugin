---
name: godot-free-assets
description: "Workflow padronizado para busca, download, licenciamento, triagem e importação de assets 100% gratuitos (2D, 3D, áudio, UI e fontes) no Godot 4.8+ usando a pasta isolada .assets-downloads/. Prioriza itch.io free (tag-3d, tag-2d), Kenney, Quaternius, Poly Haven, ambientCG, Poly Pizza, OpenGameArt e Freesound, com verificação de licença (CC0/CC-BY), registro em assets/CREDITS.md, otimização glTF/PBR/spritesheet e validação via Godot CLI headless + prints (godot-agent-vision). Keywords: free assets, assets gratuitos, itch.io, tag-3d, tag-2d, .assets-downloads, CC0, CC-BY, Kenney, Quaternius, Poly Haven, ambientCG, OpenGameArt, Poly Pizza, Freesound, CREDITS.md, glb, glTF, spritesheet, tileset."
---

# Godot Free Assets Workflow (`.assets-downloads/`)

Fluxo profissional para sourcing, staging isolado, checagem de licença, otimização e promoção de **assets exclusivamente gratuitos** (2D, 3D, áudio, UI e fontes) para projetos **Godot 4.8+**.

> **Posição no Pipeline Oficial (Fase 3 — Staging Universal):** `.assets-downloads/` é a **caixa de entrada única** de **tudo** que for criado ou baixado para o projeto (Humanoit, TRELLIS.2 Q8, Kimodo, Google Flow e pacotes gratuitos). **Nunca** mova tudo para `res://assets/` de uma vez: **promova sob demanda apenas os arquivos necessários ao bloco em foco** na Fase 4 (e use este fluxo de busca gratuita somente após concluir `.bibles/` e revisar eventuais referências em `.references/`).

---

## 1. Política de Fontes Exclusivamente Gratuitas

Utilize **somente** bibliotecas e pacotes explicitamente gratuitos, respeitando integralmente termos de uso, licenças e limites de plataforma:

### Fontes Prioritárias
| Categoria | Fonte | URL / Filtro Obrigatório | Licença Típica |
| :--- | :--- | :--- | :--- |
| **3D Free (Principal)** | **itch.io Free 3D** | `https://itch.io/game-assets/free/tag-3d` | Variada (conferir página + `LICENSE.txt`) |
| **2D Free (Principal)** | **itch.io Free 2D** | `https://itch.io/game-assets/free/tag-2d` | Variada (conferir página + `LICENSE.txt`) |
| **UI / Tileset / SFX Free** | **itch.io Free Tags** | `https://itch.io/game-assets/free/tag-tileset`, `tag-pixel-art`, `tag-ui`, `tag-sound-effects`, `tag-music` | Variada (conferir página) |
| **2D / 3D / UI / Audio** | **Kenney** | `https://kenney.nl/assets` | **CC0** (domínio público) |
| **3D Low-Poly / Rigs** | **Quaternius** | `https://quaternius.com/packs.html` | **CC0** |
| **HDRIs / PBR / 3D** | **Poly Haven** | `https://polyhaven.com` | **CC0** |
| **Texturas PBR** | **ambientCG** | `https://ambientcg.com` | **CC0** |
| **Modelos 3D (glTF)** | **Poly Pizza** | `https://poly.pizza` (filtrar **CC0** / **CC-BY**) | CC0 / CC-BY |
| **2D / 3D / Áudio** | **OpenGameArt** | `https://opengameart.org` (filtrar **CC0** / **CC-BY 3.0/4.0**) | CC0 / CC-BY *(evitar GPL para jogos proprietários)* |
| **Efeitos Sonoros** | **Freesound** | `https://freesound.org` (filtrar **CC0** / **CC-BY**) | CC0 / CC-BY |

### Regras de Licença e Download Limpo
1. **Somente Free**: nunca baixar pacotes pagos, vazados ou de origem duvidosa.
2. **Respeito a fluxos legítimos**: no itch.io, pacotes *Name your own price / Free* exibem modal opcional de doação — utilize apenas o link legítimo *"No thanks, just take me to the downloads"*. **Nunca** tente burlar paywalls, CAPTCHAs ou desafios anti-bot; se houver verificação humana ou login, peça ao usuário para concluir o download diretamente para `<projeto>/.assets-downloads/archives/`.
3. **Filtro comercial**: antes de promover qualquer pacote com licença **CC-BY-NC** (Non-Commercial) ou **ND** (No-Derivatives), alerte explicitamente o usuário. Prefira **CC0**, **CC-BY 4.0** ou **MIT**.
4. **Atribuição obrigatória**: todo pacote promovido para o projeto **deve** ser registrado em `res://assets/CREDITS.md` com nome do pacote, autor, URL de origem e licença exata.

---

## 2. Convenção Obrigatória: Pasta `.assets-downloads/`

Todo material baixado (`.zip`, `.7z`, `.tar.gz`, previews, arquivos fonte `.blend`, `.fbx`, `.psd`, `.aseprite`, variações extras) **DEVE** ficar isolado em `<projeto>/.assets-downloads/`:

```text
<projeto>/
├── .gitignore                      # inclui ".assets-downloads/"
├── .assets-downloads/
│   ├── .gdignore                   # defesa dupla: Godot 4.8 nunca escaneia/importa esta pasta
│   ├── manifest.json               # registro local dos pacotes baixados e inventário
│   ├── archives/                   # arquivos originais baixados (.zip, .7z, etc.)
│   └── extracted/
│       └── <pack_slug>/            # conteúdo descompactado para triagem
└── assets/
    ├── CREDITS.md                  # atribuições e licenças dos pacotes promovidos
    └── <categoria_ou_feature>/     # somente assets finais, otimizados e em snake_case
```

### Por que `.assets-downloads/` funciona tão bem na Godot 4.8?
- **Zero poluição de importação**: diretórios iniciados por `.` (combinados com `.gdignore`) são completamente ignorados pelo `EditorFileSystem`, evitando reimportação de centenas de arquivos brutos e bloat em `.godot/imported/`.
- **Repositório Git leve**: `.assets-downloads/` fica no `.gitignore` para não commitar arquivos `.zip` de centenas de megabytes — apenas os assets finais curados em `res://assets/` (ou `res://features/<feature>/assets/`) entram no projeto.
- **Rastreabilidade local**: `manifest.json` mantém URL, autor, licença e status (`staged` → `promoted`) de cada pacote baixado.

---

## 3. Script Utilitário Incluído (`scripts/stage_asset_pack.py`)

Use o script bundled [stage_asset_pack.py](scripts/stage_asset_pack.py) (Python stdlib, sem dependências externas) para gerenciar `.assets-downloads/` com segurança (incluindo proteção contra *Zip Slip*):

```powershell
# Substitua <PLUGIN_DIR> pelo caminho onde o plugin foi instalado (ex.: ~/.gemini/config/plugins/godot)
# 1) Inicializar .assets-downloads/ (.gdignore, manifest.json, subpastas e entrada no .gitignore)
python "<PLUGIN_DIR>/skills/godot-free-assets/scripts/stage_asset_pack.py" init --project "<caminho_do_projeto>"

# 2) Descompactar pacote baixado em .assets-downloads/extracted/<slug>/ e inventariar arquivos + licenças
python "<PLUGIN_DIR>/skills/godot-free-assets/scripts/stage_asset_pack.py" unpack `
  --project "<caminho_do_projeto>" `
  --archive "<caminho_do_zip>" `
  --slug "kenney_nature_kit" `
  --source "https://itch.io/..." `
  --author "Autor" `
  --license "CC0" `
  --category "3d"

# 3) Registrar créditos em assets/CREDITS.md após promover os arquivos selecionados para res://
python "<PLUGIN_DIR>/skills/godot-free-assets/scripts/stage_asset_pack.py" credit `
  --project "<caminho_do_projeto>" `
  --slug "kenney_nature_kit" `
  --title "Nature Kit" `
  --author "Kenney" `
  --source "https://kenney.nl/assets/nature-kit" `
  --license "CC0" `
  --promoted-to "res://assets/environment/nature/"

# 4) Consultar status de todos os pacotes baixados/promovidos
python "<PLUGIN_DIR>/skills/godot-free-assets/scripts/stage_asset_pack.py" status --project "<caminho_do_projeto>"
```

---

## 4. Pipeline de Triagem e Promoção para Godot 4.8+

### Assets 3D (`.glb` / `.gltf` preferencial)
1. **Formato preferencial**: priorize sempre **`.glb`** (glTF 2.0 binário) ou **`.gltf`**. Evite `.obj` (sem esqueletos/animações e com PBR incompleto) e só use `.fbx` se não houver `.glb` disponível.
2. **Escala e orientação**: valide `1 unidade = 1 metro` e frente em `-Z` (padrão Godot 3D).
3. **Texturas PBR e Normal Maps**:
   - Confira se o normal map é **OpenGL (Y+)** — muitos packs de Unreal/DirectX vêm com Y- (relevo invertido); ajuste ou inverta o canal verde antes/na importação.
   - Prefira texturas **1K ou 2K** (evite importar 4K/8K desnecessárias de packs brutos) com compressão **VRAM Compressed**; para mundos 3D extensos, combine com **`TextureStreaming`** (`StreamedTexture2D` no Godot 4.8 — lembrando que `Decal` não suporta `StreamedTexture2D`).
   - Quando houver mapas separados de AO/Roughness/Metallic, considere empacotamento **ORM** (`godot-3d-materials`).
4. **Colisão e Modularidade**: para props/cenários modulares, aproveite sufixos de importação do Godot (`-col`, `-convcol`, `-colonly`) ou monte `MeshLibrary` para `GridMap` (`godot-3d-world-building`).

### Assets 2D (Sprites, Tilesets, Pixel Art e UI)
1. **Nomenclatura**: renomeie arquivos promovidos para `snake_case` limpo (sem espaços, acentos ou maiúsculas misturadas).
2. **Pixel Art vs Arte HD**:
   - **Pixel Art**: `CanvasItem` texture filter = `Nearest`, sem mipmaps (`mipmaps/generate = false`), compressão `Lossless`.
   - **Arte HD / UI**: `Linear`, mipmaps quando escalar, compressão `VRAM Compressed` ou `Lossy` (WebP/PNG).
3. **Tilesets e Animações**: configure tilesets em **`TileMapLayer`** (nunca `TileMap` legado) e spritesheets em `SpriteFrames` / `AnimationPlayer` (`godot-tilemap-mastery`, `godot-2d-animation`).
4. **Limpeza**: mantenha `.aseprite`, `.psd`, `.xcf`, mockups e banners promocionais **exclusivamente** em `.assets-downloads/`.

### Áudio e Fontes
- **Música / Ambientes longos**: prefira **`.ogg`** (Vorbis) com loop configurado na aba Import.
- **SFX curtos e frequentes**: prefira **`.wav`** (PCM curto, baixa latência).
- **Fontes**: promova apenas os arquivos finais `.ttf` / `.otf` / `.woff2` necessários.

### Pós-Importação & Validação (CLI Headless + Prints)
Após promover os assets selecionados para `res://`:
1. Se o editor Godot 4.8 já estiver aberto, aguarde a reimportação automática em foco / `EditorFileSystem` (**NUNCA** feche ou mate o editor do usuário com `Stop-Process`/`taskkill` para rodar `--headless --import`). Apenas se o editor estiver **fechado**, rode `Godot_v4.8_console.exe --headless --path <proj> --import`.
2. Quando montar a cena com os assets promovidos, valide visualmente escala, orientação, iluminação e pivôs via prints (`godot-agent-vision`) e confira erros com `Godot_v4.8_console.exe --headless --check-only`.

---

## 5. NEVER List (Anti-Patterns)

- **NUNCA** feche ou mate o processo do editor Godot aberto pelo usuário (`Stop-Process`/`taskkill`) para forçar `--import`.
- **NUNCA** baixe ou descompacte pacotes `.zip` diretamente na raiz do projeto ou dentro de `res://assets/`. Use sempre `.assets-downloads/`.
- **NUNCA** deixe `.assets-downloads/` sem `.gdignore` ou fora do `.gitignore`.
- **NUNCA** copie arquivos fonte pesados (`.blend`, `.psd`, `.aseprite`, renders de divulgação, zips) para `res://`.
- **NUNCA** promova um pacote sem verificar a licença e registrar a atribuição em `res://assets/CREDITS.md`.
- **NUNCA** use assets pagos, sem licença clara ou obtidos burlando paywall/CAPTCHA.

---

## Related Skills
- [godot-project-foundations](../godot-project-foundations/SKILL.md) — Organização de pastas por feature, `snake_case`, `.gitignore` e `.gdignore`.
- [godot-3d-materials](../godot-3d-materials/SKILL.md) — Materiais PBR/ORM, normal maps e `TextureStreaming` (Godot 4.8+).
- [godot-3d-world-building](../godot-3d-world-building/SKILL.md) — `MeshLibrary`, `GridMap` e colisões de cenários 3D.
- [godot-tilemap-mastery](../godot-tilemap-mastery/SKILL.md) — Configuração de tilesets 2D em `TileMapLayer`.
- [godot-2d-animation](../godot-2d-animation/SKILL.md) — Spritesheets, `AnimatedSprite2D` e `SpriteFrames`.
- [godot-audio-systems](../godot-audio-systems/SKILL.md) — Buses de áudio, loops `.ogg` e pooling de SFX `.wav`.
- [godot-agent-vision](../godot-agent-vision/SKILL.md) — Inspeção visual e QA de assets importados.
