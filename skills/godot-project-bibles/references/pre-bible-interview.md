# Entrevista Guiada de Concepção da Ideia (Pré-Bíblias)

Execute esta entrevista **antes** de rodar `init_bibles.py` e redigir os documentos finais em `.bibles/`.
O objetivo é alinhar visão, mecânicas, direção estética e **conceber completamente o(s) personagem(ns)** com o usuário em etapas curtas, sem suposições silenciosas e sem despejar dezenas de perguntas de uma única vez.

> **Como conduzir a entrevista:**
> - Faça **1 bloco/etapa por turno** (ou 2 blocos curtos se o usuário já deu parte das respostas).
> - Use `ask_question` apenas para decisões fechadas (dimensão, perfil, estilo artístico, faixa etária/arquétipo se útil) e faça perguntas abertas diretas em português para aparência, história e habilidades — aceitando "surpreenda-me / sugira opções" caso o usuário queira cocriar com propostas do agente.

---

## Etapa 1 — Visão do Jogo, Dimensão, Gênero & Estilo Visual

Confirme primeiro a base estrutural (pois ela define câmera, escalas e tipo de animações necessárias):
1. **Ideia Central (Logline):** Qual é a premissa do jogo, o conflito principal e o objetivo do jogador?
2. **Dimensão & Câmera:** `2D` (Side-Scroller / Platformer / Top-Down / Isométrico), `3D` (FPS / 3ª Pessoa / Isométrico) ou `Híbrido (HD-2D)`?
3. **Gênero & Loop Principal:** Ex.: Metroidvania, Action RPG, Survival Horror, Roguelike, Beat-'em-up, Puzzle, Turn-Based etc.
4. **Estilo Artístico & Tom:** Pixel Art, Hand-Drawn/Cel-Shaded, PSX Low-Poly, Stylized PBR, Dark Realistic etc. (e paleta/clima desejado).
5. **Escopo das Bíblias:** Campanha multi-ato (`campaign`) ou projeto enxuto/protótipo (`compact`)? Limites explícitos de conteúdo?

---

## Etapa 2 — Concepção Completa do(s) Personagem(ns) (Obrigatória)

Antes de escrever `02-personagens*.md` ou gerar prompts de Ficha Mestre e Animações para o Google Flow, conduza perguntas direcionadas para fechar **todos os pilares de um personagem forte e consistente**:

### 2A. Identidade, Sexo, Idade & Raça / Origem
- **Nome / Título / Papel:** Qual o nome (ou apelido) e função narrativa (herói novato, caçador, sobrevivente, androide desertor etc.)?
- **Sexo / Gênero:** Masculino, feminino, não-binário ou indiferente/andrógeno? Como isso reflete na postura e design visual?
- **Idade (ou Faixa Etária):** Ex.: criança (`10–12`), adolescente (`15–18`), jovem adulto (`20–29`), veterano (`40–55`), entidade ancestral? *(Travar idade coerente com a cronologia da história).*
- **Raça / Espécie / Linhagem:** Humano, híbrido, elfo, criatura/besta antropomórfica, ciborgue, constructo mecânico, espírito etc.? Há traços anatômicos específicos (orelhas, chifres, cauda, próteses, asas, pele não-humana)?

### 2B. Aparência Física, Rosto & Silhueta
- **Porte Físico & Proporção:** Atlético esguio, robusto/pesado, frágil/ágil, alto/baixo? (Em 2D, proporção realista em cabeças ou estilizado/chibi?).
- **Rosto, Pele & Cabelo:** Tom de pele/pelagem, cor e formato dos olhos, penteado/comprimento/cor do cabelo, barba/sardas/olheiras.
- **Marcas Únicas & Acessório-Assinatura:** Cicatrizes, tatuagens rúnicas, tapa-olho, prótese, cachecol longo, chapéu marcante, lanterna pendurada, mochila — **o que torna a silhueta reconhecível mesmo toda preta?**

### 2C. Vestuário, Paleta de Cores & Equipamento Visível
- **Roupas em Camadas:** Peça interna, casaco/armadura/capa, luvas, cinto, calça e calçado; estilo de tecido/material (couro gasto, linho, placas metálicas, tecido tático).
- **Cores Principais (para travar `#HEX`):** 1 cor dominante, 1 secundária e 1 cor de acento/destaque.
- **Itens Visíveis no Corpo & Evolução:** Armas embainhadas, grimório, mochila, aljava? O visual muda quando ganha upgrades ou armaduras novas?

### 2D. Personalidade, Motivação & Voz
- **Temperamento & Traços:** Como reage sob pressão (frio, impulsivo, irônico, protetor, paranoico)?
- **Motivação & Falha/Vulnerabilidade:** O que busca acima de tudo e qual sua fraqueza psicológica ou moral?
- **Expressões & Tom de Fala:** Precisa de retratos de expressão (`neutro`, `determinado`, `ferido`, `sorriso/raiva`) para diálogos ou HUD?

### 2E. Habilidades, Movimentação & Combate (Conectado ao Estilo do Jogo)
Adapte as perguntas ao gênero/dimensão definido na Etapa 1:
- **Mobilidade Básica:** Precisa de `idle`, `andar`, `correr`, `pular/pulo duplo`, `agachar/rastejar`, `escalar/nadar`, `dash / esquiva / rolamento`?
- **Arma / Ataque Principal:** Luta corpo a corpo (espada, adaga, punhos, lança), à distância (arco, pistola, rifle, cajado) ou sem combate (puzzle/stealth/lanterna)? Quais combos existem (`ataque_1`, `ataque_2`, `ataque_pesado/carregado`)?
- **Skills, Magias & Habilidades Especiais:** Quais poderes ativos ou gadgets tem (ex.: golpe giratório, projétil elemental, gancho, escudo, cura, invisibilidade, parry)? Qual recurso consomem (stamina, mana, bateria, munição, cooldown)?
- **Estados Especiais & Feedback Visual:** Há estado de `dano (hit)`, `invencibilidade`, `cura`, `transformação/fúria`, `interagindo/pegando item` e `morte`?

### 2F. Antagonistas, Inimigos & NPCs Principais (Enxuto)
Para cada inimigo recorrente, chefe ou NPC central previsto:
- **Quem são e qual sua silhueta/espécie/raça distinta** do protagonista?
- **Qual habilidade ou padrão visual define cada um** (ex.: escudo frontal, investida, ataque em área de chefe, fase 2 transformada)?

---

## Etapa 3 — Cenários, Biomas, Props & Ambientação

1. **Cenários / Áreas / Fases:** Quais ambientes existem do início ao fim, como se conectam e qual o clima/iluminação de cada um?
2. **Backgrounds (especialmente em 2D):** Quantas camadas de profundidade (`céu`, `fundo distante`, `plano médio`, `plano jogável`)?
3. **Props & Objetos Interativos (+ Animações):** Quais itens precisam de prompt/asset (baús fechados/abrindo, portas, tochas acesas, alavancas, fogueiras/checkpoints, armadilhas, colecionáveis, documentos)?
4. **Ambientação & Natureza (+ Animações):** Quais árvores, arbustos, gramas, rochas, ruínas, postes ou água precisam existir — e quais devem balançar ao vento ou animar em loop?

---

## Etapa 4 — UI/UX, Acessibilidade & Saída das Bíblias

1. **Estilo de HUD & Menus:** Minimalista moderno, diegético, retrô/PSX, Dark Fantasy ornado limpo, RPG clássico? Quais vitais e abas aparecem na tela?
2. **Fonte de Assets & Método de Animação (Flow / Kimodo / Free):**
   - **2D:** **100% Google Flow** (`Nano Banana 3` + `Flow Video → Extrator` para `.assets-downloads/animações/` & `.assets-downloads/SFX/` + `Flow Music`) com `itch.io` apenas como fallback, **ou** pacotes gratuitos (`CC0`/`CC-BY` em `.assets-downloads/`). Lembrar que **Side-View (`+X` + `flip_h`)** reduz em até 5× o volume de animações comparado a `Top-Down 4/8-dir`.
   - **3D / Híbrido:** confirmar uso de **`criar-personagem` (Humanoit MCP)** para o corpo base limpo, **NVIDIA Kimodo no Google Colab** (`kimodo_godot_animations.ipynb` → `.glb` + retarget `SkeletonProfileHumanoid`) para animações humanoides, e **`TRELLIS.2` Q8 (`trellis2_q8_kaggle_props.ipynb` no Kaggle `T4 x2` / Colab `T4` → `.glb` PBR `MIT`)** para props, armas, escudos e equipamentos estáticos separados do personagem (ou pacotes gratuitos CC0/CC-BY).
3. **Escopo Comercial Steam (se aplicável):** Precisa de lista de Conquistas Steam, suporte Steam Deck (`16:10` + glifos dinâmicos), múltiplos Save Slots, Boss Rush / NG+ e prompts de Cápsulas da Loja Steam?
4. **Áudio & Idiomas:** Idioma padrão (ex.: `pt-BR` + `en-US`), necessidade de legendas/diálogos dublados ou bips de diálogo?
5. **Fechamento:** Resuma todas as respostas coletadas em um **Resumo de Concepção** para o usuário aprovar — e só então execute `init_bibles.py init` com `--dimension`, `--genre` e `--style` preenchidos e construa `.bibles/` completo (incluindo o Catálogo Mestre para Google Flow e `22-steam-lancamento-e-conquistas.md` quando Steam).
