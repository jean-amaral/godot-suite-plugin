# Guia Oficial: Animações 3D com NVIDIA Kimodo (Colab → `.glb` → Godot 4.8)

Use este guia em projetos **`3d`** e **`hybrid`** para planejar nas **Bíblias (`.bibles/`)** animações 3D humanoides **consistentes, bonitas, bem definidas e compatíveis com o gênero e rig do jogo** — geradas com o **NVIDIA Kimodo** no Google Colab exclusivamente em **`.glb`** (nativo na Godot 4.8), retargetadas e organizadas **em uma única pasta por personagem**.

> **Artefatos prontos incluídos neste plugin (`../templates/`):**
> - [`kimodo_godot_animations.ipynb`](../templates/kimodo_godot_animations.ipynb) — Notebook Colab com **Gradio Studio** (campo `CHARACTER_ID`, exportação **exclusiva em `.glb`**, preview MP4 3/4 + lateral + visualizador 3D `.glb`, aprovação seletiva, `diffusion_steps` padrão `120` e correção automática da altura de `Hips` na rest pose).
> - [`kimodo_soma_bonemap.tres`](../templates/kimodo_soma_bonemap.tres) — `BoneMap` validado do esqueleto **Kimodo SOMA-77** para `SkeletonProfileHumanoid`.
> - [`mixamo_bonemap.tres`](../templates/mixamo_bonemap.tres) — `BoneMap` validado de rigs **Mixamo 52 ossos** (`mixamorig_*`) para `SkeletonProfileHumanoid`.

---

## 1. Formato Oficial Exclusivo: `.glb` (glTF 2.0)

- **Usar exclusivamente `.glb`** (nativo na Godot 4.8: importa direto com `Skeleton3D`, `AnimationPlayer` e malha guia rígida para retarget imediato).
- **Não exportar nem armazenar `.bvh` ou `.npz`** no pipeline padrão — mantêm peso/conversão desnecessária fora do escopo da Godot.
- Cada lote baixado vem acompanhado apenas de `manifest.json` (registrando `character_id`, `prompt`, `duration`, `steps` e `seed` para reprodutibilidade).

---

## 2. Organização Obrigatória por Personagem (Mesh + Animações Juntos)

Sempre que o mesh de um personagem e suas animações estiverem prontos, **ambos** devem passar pelo retarget para `SkeletonProfileHumanoid` (`%GeneralSkeleton`) e ser guardados em **uma única pasta individual do personagem** — nunca misturar animações de personagens diferentes em uma pasta genérica:

```text
res://assets/characters/
├── player/
│   ├── player.glb                        # Mesh retargetado (GeneralSkeleton, root_type=Node3D)
│   ├── player.glb.import                 # BoneMap + retarget configurado
│   ├── player_bonemap.tres               # BoneMap do rig do player (ex.: Mixamo)
│   ├── player_animation_library.res      # AnimationLibrary limpa (%GeneralSkeleton:<Bone>)
│   └── animations/
│       ├── idle_combat.glb
│       ├── walk_forward.glb
│       ├── run_forward.glb
│       ├── dodge_roll.glb
│       ├── sword_attack_1.glb
│       ├── sword_attack_2.glb
│       ├── sword_attack_3.glb
│       └── sword_attack_4_heavy.glb
├── enemy_<nome>/
│   ├── enemy_<nome>.glb
│   ├── enemy_<nome>.glb.import
│   ├── enemy_<nome>_bonemap.tres
│   ├── enemy_<nome>_animation_library.res
│   └── animations/
│       ├── idle.glb
│       ├── patrol_walk.glb
│       ├── attack_1.glb
│       ├── hit_react.glb
│       └── death.glb
├── boss_<nome>/
│   └── ... (mesma estrutura)
└── shared_retarget/
    └── kimodo_soma_bonemap.tres          # BoneMap único compartilhado pelos clipes Kimodo
```

- **Caixa de entrada obrigatória (Staging `.assets-downloads/`):** disponibilizar todos os `.zip`s / `.glb`s gerados no Colab em `<projeto>/.assets-downloads/characters/<personagem_id>/` (ou `.assets-downloads/<personagem_id>/`, sempre com `.gdignore` e `.gitignore`). **Promoção sob demanda:** o agente puxa de `.assets-downloads/` **apenas as animações do personagem que estiver em foco no momento**, faz o retarget e promove para `res://assets/characters/<personagem_id>/`.

---

## 3. Padrão de Excelência para Prompts nas Bíblias (Qualidade & Consistência)

Animações bonitas e naturais no Kimodo dependem de **prompts fisicamente precisos**. Nunca escreva prompts vagos como `"a person attacks with a sword"` ou `"a person runs"`.

### Anatomia Obrigatória de Cada Prompt (5 Partes em Frase Única)
Todo clipe em `*-prompts-animacoes-3d-kimodo.md` deve ser escrito em **1 única frase em inglês (sem ponto final interno)** seguindo esta sequência exata:

1. **Base / Âncora de Postura Inicial:** repetir a **mesma frase-âncora** em todos os clipes daquele conjunto/personagem (ex.: `Starting from a balanced two-handed sword combat stance with feet shoulder-width apart and knees slightly bent,`) — isso garante *blends* suaves sem "pulos" entre `idle`, `attack`, `dodge` e `hit_react`!
2. **Antecipação (*Anticipation*):** preparar o corpo antes do impacto (`coils the torso right and pulls the sword back over the right shoulder`, `drops weight onto the back leg`).
3. **Ação Principal & Arco Legível (*Action & Arc*):** trajeto claro no espaço, pé de apoio/avanço e velocidade (`steps forward with the left foot and unleashes a crisp horizontal slash from right to left at chest height`).
4. **Momentum / *Follow-Through*:** continuidade natural de quadris, ombros e braços (`letting the hips and shoulders rotate smoothly through the full arc`).
5. **Recuperação (*Recovery*):** retorno controlado à postura-âncora (`stabilizes the weight and settles smoothly back into the balanced two-handed sword combat stance`).

### Regras de Consistência e Qualidade
- **1 frase = 1 clipe individual** (nunca colocar ponto final `.` no meio da frase; o parser do Kimodo divide o prompt em segmentos a cada `.`).
- **Qualidade de geração:** usar `diffusion_steps = 120` para locomoção/ataques principais (`140–160` para chefes/finishers).
- **Registrar `seed`** aprovada no `manifest.json` e na Bíblia se precisar reproduzir ou ajustar o clipe depois.
- **Durações realistas:**
  - `idle`: `3.5 – 4.5s` | `walk`: `2.5 – 4.0s` | `run`: `2.0 – 3.0s`
  - `attack_light`: `1.5 – 1.9s` | `attack_spin/combo`: `1.9 – 2.2s` | `attack_heavy`: `2.3 – 2.8s`
  - `dodge_roll`: `1.8 – 2.2s` | `hit_react`: `1.0 – 1.4s` | `death_fall`: `2.8 – 3.5s`
- **Proibido no prompt:** estilo gráfico (`pixel art`, `PSX`, `anime`), luz, câmera, roupas, nomes próprios, cores `#HEX` ou adjetivos abstratos (`epic`, `cool`, `badass`).
- **Identidade de personalidade/silhueta:** traduzir a ficha de `02-personagens*` em **linguagem corporal física** (ex.: personagem veterano pesado = postura firme, ombros largos, passos pesados e golpes amplos; assassina ágil = centro de gravidade baixo, deslocamentos rápidos e recuperação elástica).

### Critério de Aprovação Visual no Gradio Studio (Antes de Baixar)
Só clique em **`✅ Aprovar`** se passar nos **5 pontos** nas duas vistas (`Vista 3/4` e `Vista Lateral`):
- [ ] Pés firmes nos apoios (sem afundar no chão ou deslizar excessivamente).
- [ ] Articulação natural de joelhos, quadris, ombros e cotovelos (sem torção invertida).
- [ ] Arco da ação claramente legível na silhueta (antecipação + impacto + follow-through).
- [ ] Pose inicial e final compatíveis com a âncora do personagem (bom *blend* no jogo).
- [ ] Deslocamento coerente com o gameplay (se for `idle` ou `in-place`, permanece no lugar).

### Exemplos de Alta Qualidade Prontos (`nome | prompt | duração`)

**Protagonista — Espada de Duas Mãos (Âncora: `balanced two-handed sword combat stance`):**
```text
idle_combat | A person stands in place in a balanced two-handed sword combat stance with knees slightly bent and feet shoulder-width apart, holding the blade diagonally at chest height, breathing calmly with subtle relaxed weight shifts while keeping both feet firmly planted. | 4.0
walk_combat | Starting from a balanced two-handed sword combat stance, a person walks forward with steady deliberate steps keeping the torso slightly leaned forward, knees softly bent, shoulders composed, and both hands gripping the sword steady across the front of the body. | 3.2
run_forward | A person leans forward into a strong athletic sprint with crisp alternating foot strikes, balanced rhythmic arm swings keeping the sword tucked safely to the right side, stable upright head, and powerful forward momentum. | 2.4
sword_attack_1 | Starting from a balanced two-handed sword combat stance with feet shoulder-width apart, a person coils the torso right, pulls the sword back over the right shoulder, steps forward with the left foot into a crisp horizontal slash from right to left across chest height, follows through cleanly with the hips, and settles smoothly back into the balanced two-handed sword combat stance. | 1.8
sword_attack_2 | Starting from a balanced two-handed sword combat stance with feet shoulder-width apart, a person drops weight slightly onto the back leg with the sword low on the left side, pivots the hips explosively upward into a sharp diagonal rising slash from left to right, follows through above the right shoulder, and settles smoothly back into the balanced two-handed sword combat stance. | 1.8
sword_attack_3 | Starting from a balanced two-handed sword combat stance, a person loads the rear leg and drives into a fluid 360-degree clockwise spinning horizontal slash with the blade extended wide at torso height, plants both feet solidly to absorb rotational momentum, and settles cleanly back into the balanced two-handed sword combat stance. | 2.1
sword_attack_4_heavy | Starting from a balanced two-handed sword combat stance, a person raises the sword high overhead with both hands while coiling the back, leaps slightly forward with both legs, slams the blade straight down in a heavy vertical strike bending deep into the knees, pauses briefly at impact, and recovers smoothly back into the balanced two-handed sword combat stance. | 2.5
dodge_roll | Starting from a balanced two-handed sword combat stance, a person drops low and tucks the chin into a crisp athletic forward dodge roll across the ground, lands cleanly on the feet with knees absorbing momentum, and rises smoothly back into the balanced two-handed sword combat stance. | 2.0
hit_react_front | Starting from a balanced two-handed sword combat stance, a person snaps the upper torso backward from a firm chest impact while taking a short stabilizing step back with the rear foot, tightens the guard, and recovers smoothly into the balanced two-handed sword combat stance. | 1.2
death_fall | Starting from a balanced two-handed sword combat stance, a person staggers backward two short steps losing balance, drops heavily onto both knees with torso slumping forward, and collapses softly sideways onto the ground motionless. | 3.0
```

> **Limitações honestas do Kimodo:** excelente para **humanoides** (locomoção, combate corpo a corpo, esquivas, gestos, reações). Para monstros quadrúpedes, asas, tentáculos ou *lip-sync*, usar animações manuais/procedurais ou pacotes gratuitos especializados (`godot-free-assets`).

---

## 4. Requisitos Reais de Hardware no Google Colab

| Ambiente Colab | RAM | VRAM | Como roda |
| :--- | :--- | :--- | :--- |
| T4 grátis | ~12,7 GB | 15 GB | ❌ Insuficiente (estoura RAM ao carregar o encoder) |
| **T4 High-RAM** (Pro) | ~51 GB | 15 GB | ✅ Funciona (`TEXT_ENCODER_DEVICE=cpu` → ~18 GB RAM, ~2,5 GB VRAM, ~2,17 UC/h) |
| **L4** (Pro) | ~53 GB | 22,5 GB | ✅ **Recomendado** (tudo na VRAM, mais rápido) |
| **A100** (Pro) | ~83 GB | 40 GB | ✅ Mais rápido, custo maior por hora |

**Hugging Face (gratuito):** aceitar licença de `meta-llama/Meta-Llama-3-8B-Instruct`, verificar acesso a `nvidia/Kimodo-SOMA-RP-v1.2`, criar token **Read** e salvar no Colab Secrets como `HF_TOKEN`.

---

## 5. Pipeline Oficial de Retargeting no Godot 4.8 (`SkeletonProfileHumanoid`)

1. **Colocar mesh e animações na mesma pasta do personagem:** `res://assets/characters/<personagem_id>/` (mesh + `animations/*.glb` + `BoneMap`s).
2. **Altura de `Hips` e direção frontal:**
   - Tanto **Kimodo SOMA-77** quanto **Mixamo** encaram **`+Z`** e são **Y-up**.
   - `Hips` rest pose **nunca** pode ficar em `Y = 0.0` (senão `motion_scale` zera). O notebook template já corrige automaticamente para `~0.9886 m`.
3. **Mapeamentos de ossos (já prontos em `../templates/`):**
   - **Mixamo importado no Godot 4.8:** `:` vira `_` (`mixamorig:Hips` → **`mixamorig_Hips`**).
   - **Kimodo SOMA-77 → `SkeletonProfileHumanoid`:**
     - Coluna: `Spine1 → Spine`, `Spine2 → Chest`, `Chest → UpperChest`, `Neck1 → Neck`, `Head → Head`.
     - Pernas: `LeftLeg → LeftUpperLeg`, `LeftShin → LeftLowerLeg`, `LeftFoot → LeftFoot`, `LeftToeBase → LeftToes` (e `Right*`).
     - Dedos (4 segmentos na SOMA): mapear **`2 → Proximal`, `3 → Intermediate`, `4 → Distal`**.
4. **Configuração `.glb.import` (`_subresources`):**
   - **Mesh do personagem** (`nodes/root_type="Node3D"`): aplicar `<personagem_id>_bonemap.tres` com `rename_bones = true`, `make_unique = true`, `skeleton_name = "GeneralSkeleton"`, `apply_node_transforms = true`, `fix_silhouette/enable = true`, `normalize_position_tracks = true`, `overwrite_axis = true`, `reset_all_bone_poses_after_import = true` e `remove_unmapped_bones = false`.
   - **Clipes `.glb` do Kimodo:** aplicar `kimodo_soma_bonemap.tres` no `PATH:Skeleton3D` com as mesmas flags e `remove_unmapped_bones = true`.
5. **Empacotar `<personagem_id>_animation_library.res`:**
   - Salvar todos os clipes retargetados dentro de `res://assets/characters/<personagem_id>/<personagem_id>_animation_library.res` com trilhas `%GeneralSkeleton:<Bone>`.
   - Remover trilhas faciais ausentes no rig alvo (ex.: `LeftEye`, `RightEye`, `Jaw` em rigs Mixamo-52) para zero avisos no `AnimationMixer`.
6. **Validação obrigatória:**
   - **Não** rodar `--headless --import` enquanto o editor do usuário estiver aberto (validar em sandbox separado ou aguardar reimport em foco).
   - Conferir `toes_y` (pés no chão), `min_head_y` (orientação correta) e amplitude de `RightHand`/`LeftHand`.
   - Em arenas 3D com **Jolt Physics 5.6+**, usar `BoxShape3D` para pisos planos (evitar `ConcavePolygonShape3D` incompleto).
   - Validar todos os scripts `.gd` com `--headless --check-only`.
