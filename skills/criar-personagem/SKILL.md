---
name: criar-personagem
description: Gatilho oficial para criar personagens 3D humanoides no Humanoit (local via MCP `humanoit`) a partir de imagem(ns) de referência e da Bíblia `02-personagens*.md`, exportando em `.glb` para `res://assets/characters/<personagem_id>/` pronto para retarget `SkeletonProfileHumanoid` e animações 3D do Kimodo (Colab). Ao ser acionado, sempre verifica se o Humanoit está rodando/conectado e pergunta ao usuário se deve iniciá-lo. Keywords: criar-personagem, /criar-personagem, humanoit, personagem 3D, MCP humanoit, imagem de referência, glb, retarget, SkeletonProfileHumanoid.
---

# `criar-personagem` — Criação de Personagens 3D no Humanoit (MCP → Godot 4.8)

Ative esta skill sempre que o usuário digitar **`criar-personagem`**, **`/criar-personagem`**, ou pedir para criar/ajustar um personagem humanoide 3D no **[Humanoit](https://github.com/azakhary/humanoit)** (open-source, licença MIT) a partir de imagem(ns) de referência.

---

## 1. Fluxo Obrigatório de Abertura (Verificar → Perguntar!)

1. **Verificar o ambiente antes de qualquer edição:**
   - Testar se o servidor MCP **`humanoit`** está respondendo (`humanoit_inspect`).
   - Verificar se o editor local está ativo na porta **`5848`** (`http://localhost:5848/editor`) e localizar a pasta local do Humanoit configurada (`<HUMANOIT_DIR>`, ex.: via `mcp_config.json` ou variável de ambiente `HUMANOIT_DIR`).
2. **Se o Humanoit NÃO estiver rodando, PERGUNTE sempre via `ask_question`:**
   - Pergunta: *"O Humanoit local não está rodando na porta 5848. Deseja que eu inicie o Humanoit agora?"*
   - Opções:
     1. **`(Recommended) Sim — iniciar o Humanoit local agora e abrir no navegador`**
     2. **`Não — vou abrir o Humanoit manualmente e te aviso`**
     3. **`Usar outra fonte (ex.: personagem gratuito CC0/Mixamo)`**
3. **Se o usuário confirmar "Sim":**
   - Iniciar `npm run dev` em `<HUMANOIT_DIR>` como processo **daemon** (`IsDaemon: true`, `WaitMsBeforeAsync: 5000`), aguardar a porta `5848` responder e delegar ao `browser` (ou informar o endereço `http://localhost:5848/editor`) para abrir o editor.
   - *Nunca* encerrar processos abertos pelo usuário sem autorização.

---

## 2. Pareamento & Permissões do MCP `humanoit`

Configuração global esperada em `~/.gemini/config/mcp_config.json`:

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

- Na **primeira conexão**, peça ao usuário para abrir no Humanoit:
  - **Settings → Integrations → AI assistant (MCP)** → marcar **Allow editor control** (e **Viewport captures** / **Project file access** se desejar que o agente compare imagens e salve/exporte) → **Enable MCP** → **Copy instructions**; **ou**
  - **Open wizard → Copy LLM instructions** (já ativa as 3 permissões e entrega o `wizardId`).
- Quando o usuário fornecer o código temporário, chame **`humanoit_pair`** (passando `port` se informado). Nunca salve o código em arquivos ou comandos de shell.
- Chame **`humanoit_inspect`** logo após parear para confirmar `busy` e permissões ativas.

---

## 3. Criação a Partir da(s) Imagem(ns) de Referência

1. **Coletar referências e cânone (separadas em 3D!):**
   - Ler a(s) imagem(ns) enviada(s) pelo usuário (ou em `.references/`) via `read_file`.
   - **Padrão obrigatório das Bíblias 3D:** trabalhar primeiro com a referência do **corpo base limpo (`*_base_clean.png` — somente o personagem, sem roupas/armaduras/armas/acessórios)** para esculpir corpo, proporções, rosto e cabelo com precisão, e depois usar os **prompts/imagens individuais de cada item (`item_*.png`)** para vestir/equipar roupas no Humanoit — ou gerar **armas, escudos, capacetes e equipamentos rígidos** em **`.glb` PBR** via **`TRELLIS.2` Q8** (`godot-project-bibles/references/trellis2-3d-props-guide.md`) e anexá-los via `BoneAttachment3D`!
   - Se o projeto tiver `.bibles/02-personagens*.md`, alinhar nome, sexo/gênero, idade, raça/origem, silhueta, proporções e paleta `#HEX`.
2. **Consultar os guias internos do Humanoit (via resources MCP ou `<HUMANOIT_DIR>/skills/`):**
   - `humanoit://guide` (`<HUMANOIT_DIR>/mcp/SKILL.md`) — regras de execução e segurança;
   - `humanoit://wizard`, `humanoit://fitting`, `humanoit://face`, `humanoit://hair`, `humanoit://clothing`, `humanoit://stylization` / `humanoit://anime` conforme o estilo do jogo.
3. **Iteração segura via MCP (1 operação por vez, sempre verificando!):**
   - **Corpo / Proporções:** `humanoit_list_controls` → `humanoit_set_controls` (sempre com `expected`!) e `humanoit_measurements`.
   - **Rosto / Expressões / Pele:** `humanoit_fit_head` / `humanoit_head_overview` / `humanoit_smooth_face`.
   - **Cabelo:** `humanoit_list_hairstyles` / `humanoit_design_hair` / `humanoit_apply_hair_design` / `humanoit_set_hair_color`.
   - **Roupas / Materiais:** `humanoit_list_outfit` / `humanoit_wear_garment` / `humanoit_adjust_garment` / `humanoit_set_garment_color` / `humanoit_read_pattern` / `humanoit_set_pattern` / `humanoit_bake_garment`.
   - **Conferência visual:** após cada bloco relevante, chamar **`humanoit_capture`** (`triptych` para rosto, `front`/`side` para corpo e roupa) e comparar diretamente com a referência!
   - **Aprovações do usuário:** pedir confirmação em marcos claros (Corpo, Rosto, Cabelo, Roupa, Resultado final).
4. **Respeitar permissões e erros:**
   - Nunca burlar permissões do editor nem editar código-fonte do Humanoit para vestir um personagem.
   - Se uma chamada falhar ou o editor estiver ocupado (`busy`/diálogo aberto), inspecionar de novo antes de repetir.

---

## 4. Exportação em Staging (`.assets-downloads/`) & Promoção Sob Demanda (Godot 4.8)

1. **Staging obrigatório (nunca exportar direto em `res://`):** salvar o projeto editável (`.humanoit`) via **`humanoit_save_project`** e exportar o personagem rigado em **`.glb`** (apenas `.glb`, sem `.bvh`/`.npz`!) via **`humanoit_export`** diretamente na caixa de entrada do projeto:
   ```text
   <projeto>/.assets-downloads/characters/<personagem_id>/
   ├── <personagem_id>.humanoit
   └── <personagem_id>.glb
   ```
   *(Garanta `.assets-downloads/.gdignore` e `.assets-downloads/` no `.gitignore`.)*
2. **Promoção sob demanda (quando formos trabalhar neste personagem):** pegar de `.assets-downloads/characters/<personagem_id>/` (junto com as animações `.glb` do Kimodo e itens `.glb` do TRELLIS.2 daquele personagem), aplicar retarget para `SkeletonProfileHumanoid` (`%GeneralSkeleton`) e promover **apenas o que será usado agora** para a pasta real do projeto:
   ```text
   res://assets/characters/<personagem_id>/
   ├── <personagem_id>.glb
   ├── <personagem_id>_bonemap.tres          # Retarget -> SkeletonProfileHumanoid (%GeneralSkeleton)
   ├── <personagem_id>_animation_library.res # Clipes Kimodo limpos
   ├── items/
   │   └── *.glb                             # Equipamentos/armas deste personagem (TRELLIS.2)
   └── animations/
       └── *.glb                             # Animações geradas no Kimodo (Colab)
   ```
