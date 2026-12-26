# Guia Oficial de Prompts — Nano Banana 3 no Google Flow

Este guia padroniza como redigir prompts **extremamente detalhados** nas Bíblias (`.bibles/`) para execução direta pelo usuário no **Google Flow** usando o modelo **Nano Banana 3**.

---

## 1. Princípios Fundamentais do Nano Banana 3

1. **Prosa Natural Descritiva (zero "tag soup"):**
   - O Nano Banana 3 interpreta **inglês natural contínuo** estruturado como um briefing profissional de direção de arte e fotografia, e **não** listas caóticas de tags separadas por vírgula.
   - **Proibido incluir sintaxe de outros geradores:** nunca adicione `--ar`, `--v`, `--no`, `(peso:1.3)`, `masterpiece, best quality, 8k uhd, absurdres`.
2. **Ordem de Composição Passo a Passo (Contexto → Sujeito → Ambiente → Estilo/Material → Luz → Câmera/Enquadramento → Restrições Semânticas):**
   - Comece declarando o **propósito da peça** (ex.: *"Concept art keyframe for a 2D atmospheric metroidvania..."*, *"Technical 2D game sprite sheet..."*, *"Clean architectural level-design reference frame..."*).
   - Descreva silhuetas, materiais, desgastes, escala e disposição espacial em frases completas.
3. **Ancoragem Cromática com Códigos HEX:**
   - Sempre embuta os códigos `#HEX` exatos da Bíblia de Arte nos materiais críticos (roupa, cabelo, luz-chave, scrim da UI, cor de destaque) para evitar *color drift* quando a iluminação mudar entre cenários ou poses.
4. **Negações Semânticas Positivas (*Semantic Negative Prompts*):**
   - Em vez de depender de `"no people, no HUD, no cars"`, descreva positivamente o estado limpo desejado:
     - Cenário limpo: *"An empty, completely unoccupied corridor with clean open sightlines, bare surfaces unobstructed by characters, HUD overlays, watermarks, or typography."*
     - Sprite/Folha limpa: *"Evenly spaced isolated sprites floating cleanly over a flat unshaded uniform background with zero overlapping limbs, zero ground cast shadows, and zero grid lines or frame labels."*
5. **Renderização de Texto (UI/UX, Placas e Documentos):**
   - Coloque todo texto visível **entre aspas duplas exatas** (`"CONTINUE"`, `"WARD 02 — QUARENTENA"`) e especifique a hierarquia tipográfica, peso, alinhamento e cor `#HEX`. Para interfaces densas ou textos nítidos, configure **2K** no Flow.

---

## 2. Parâmetros de Saída no Google Flow

Sempre inclua no cabeçalho ou metadados do prompt qual configuração selecionar na interface do Flow:

| Uso na Produção | Aspect Ratio | Resolução Recomendada | Fundo / Modo |
| :--- | :--- | :--- | :--- |
| **Arte Conceitual / Key Art / Cenário 16:9** | `16:9` (ou `21:9` panorama) | `2K` (ou `4K` final) | Cena cheia |
| **Mockup UI/UX (HUD, Menu, Inventário, Diálogo)** | `16:9` | `2K` (nitidez tipográfica) | Cena + overlay |
| **Ficha Mestre de Personagem (Turnaround / Design)** | `16:9` ou `4:3` | `2K` | Neutro sólido (`#7F8590` ou `#D8DCE2`) |
| **Retrato / Ícone / Avatar / Emblema** | `1:1` (ou `3:4` busto) | `1K` ou `2K` | Transparente RGBA PNG ou neutro |
| **Sprite Sheet / Animation Strip 2D** | `16:9` (strip 4×1 ou 4×2) / `1:1` (4×4) | `2K` (evita sangramento de pixels) | Transparente RGBA PNG ou chroma `#00FF00` / neutro uniforme |
| **Layers de Parallax 2D / Tileset Modular** | `16:9` ou `21:9` | `2K` | Transparente RGBA PNG (camadas isoladas) ou flat key |

---

## 3. Fluxo de Consistência ("Ingredients" / Multi-Referência)

O Nano Banana 3 suporta até **14 imagens de referência ("Ingredients")** simultâneas no Google Flow. Use sempre cadeia hierárquica para eliminar deriva visual:

1. **Passo A — Arte Conceitual & Paleta (`concept_*`):** gera o clima visual, renderização, regras de luz e direção artística global do projeto.
2. **Passo B — Ficha Mestre do Personagem (`char_*_sheet`):** gerada usando `concept_*` como **Ingredient 1** para herdar estilo, proporção e traço/renderização, mas isolada em fundo neutro para virar a âncora absoluta de identidade.
3. **Passo C — Animações 2D / Variações de Pose (`anim_*` ou `img_*` → `vid_*`):**
   - **Modo Folha Estática (Nano Banana 3):** carregue **Ingredient 1 = Ficha Mestre** e **Ingredient 2 = Arte Conceitual** para gerar a tira/grade diretamente.
   - **Modo Vídeo → Extrator (Google Flow Video + SFX):** primeiro gere **Etapa A (`img_*`, `1:1`, `2K`, `#00FF00`)** isolando **1 único personagem** da Ficha Mestre ocupando `55–65%` da altura central com `25–30%` de margem vazia verde ao redor; depois use essa `img_*` no **Flow Video (`vid_*`)** em clipes curtos (`2–3s`) com câmera tripé imóvel, trava rígida de arma/silhueta e áudio foley seco isolado (zero música), extraindo para `.assets-downloads/animações/` e `.assets-downloads/SFX/`.
   - **Regra de ouro:** cite o **nome próprio** do personagem e o papel exato da referência logo na abertura do prompt:
     > *"Using Ingredient 1 as the strict character identity, proportions, outfit, and palette reference for [Character Name], keep identical face, hair silhouette, coat color (#1E2A38), and scarf (#D96B27) across every frame..."*
4. **Passo D — Cenários & Sequências (`env_*`):** em locais conectados (ex.: corredor → sala → pátio), anexe o frame anterior aprovado como **Ingredient** indicando o eixo de continuidade (*"continuing directly from the archway seen on the far right of Ingredient 1..."*) para manter paredes, piso, luminárias e escala 100% coerentes.
5. **Passo E — Correção Cirúrgica com Mask Tool (sem regenerar do zero):** se um rosto, mão ou texto UI sair ligeiramente errado em um frame quase perfeito, instrua o usuário a usar a **Mask Tool** do Flow apenas sobre a região e aplicar edição localizada mantendo todo o resto intacto.

---

## 4. Checklist Obrigatório por Bloco de Prompt nas Bíblias

Todo prompt detalhado gerado nas Bíblias (`.bibles/`) deve conter:

- **ID e Nome do Arquivo Alvo** em `.references/` (ex.: `char_01_elena_sheet.png`, `anim_01_elena_run_strip.png`).
- **Configuração Flow / Nano Banana 3:** Aspect Ratio, Resolução (`1K`/`2K`/`4K`), Fundo (`Scene` / `RGBA Transparent` / `Solid #7F8590` / `Chroma #00FF00`) e **Ingredients obrigatórios** (quais arquivos de `.references/` anexar).
- **Checklist de Cânone (anti-alucinação):** 4–6 pontos críticos que o prompt precisa respeitar da Bíblia (escala métrica ou altura em cabeças, códigos HEX exatos, ausência de HUD/personagens em cenários limpos, número exato de colunas×linhas em spritesheets).
- **Prompt Final (Inglês — Copy/Paste direto no Flow):** bloco em prosa rica, com no mínimo 70–130 palavras de especificação visual precisa, pronto para colar sem edição manual.
- **Critério de Aprovação Visual:** o que validar antes de salvar em `.references/` (e quando usar Mask Tool).
