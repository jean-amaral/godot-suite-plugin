# Third-Party Notices & Optional Workflow Licenses

Este repositório (`godot-suite-plugin`) é distribuído sob a **[Apache License 2.0](LICENSE)** (`Copyright 2026 Jean Amaral`).

Os fluxos opcionais, ferramentas externas, referências e modelos mencionados ou integrados por meio de documentação/notebooks permanecem regidos exclusivamente por suas **licenças originais**, detalhadas abaixo. Este plugin **não redistribui pesos de modelos de IA nem binários proprietários**.

## Ferramentas e Projetos Referenciados

| Componente | Origem / Repositório | Licença Upstream | Observação para Uso Comercial |
| :--- | :--- | :--- | :--- |
| **Godot Engine 4.8** | https://godotengine.org | **MIT** | Uso comercial livre (incluir aviso MIT da Godot no crédito do jogo). |
| **Humanoit** *(opcional)* | https://github.com/azakhary/humanoit | **MIT** | Editor 3D open-source de personagens com suporte MCP local. |
| **`trellis.cpp`** *(opcional)* | https://github.com/pwilkin/trellis.cpp | Código aberto (ver repo) | Runtime C++/GGML para `TRELLIS.2`; baixado em tempo de execução no notebook. |
| **`microsoft/TRELLIS.2-4B`** *(opcional)* | https://huggingface.co/microsoft/TRELLIS.2-4B | **MIT** | Uso comercial livre. Pesos `Q8` baixados de `ilintar/trellis2-gguf`. |
| **`BiRefNet`** *(opcional)* | https://huggingface.co/ZhengPeng7/BiRefNet | **MIT** | Remoção de fundo comercialmente limpa utilizada no notebook `TRELLIS.2`. |
| **`DINOv3` (`timm` ungated)** *(opcional)* | `timm/vit_large_patch16_dinov3.lvd1689m` | **Meta DINOv3 License** | Permite jogos comerciais; restringe usos militares/nucleares/ITAR (consulte os termos oficiais). |
| **NVIDIA Kimodo** *(opcional)* | `nvidia/Kimodo-SOMA-RP-v1.2` | Termos NVIDIA (ver Hugging Face) | Requer aceitação de licença no Hugging Face antes do uso. |
| **Meta Llama 3 8B** *(opcional, encoder Kimodo)* | `meta-llama/Meta-Llama-3-8B-Instruct` | **Meta Llama 3 Community License** | Requer aceitação de licença no Hugging Face antes do uso. |
| **Game-Dev-Agentic-Skills (referências `gdas-reader` / `godot-rea`)** | https://github.com/thedivergentai/Game-Dev-Agentic-Skills | Ver repositório original | Referenciado em links das skills de reconstrução (`gdas-reader`/`godot-rea`). |

## Restrição Importante (NÃO Utilizado Neste Plugin)

- **`RMBG` (BRIA 1.4 / 2.0 / 3.0):** licença **`CC BY-NC 4.0`** (não comercial). Por isso, este plugin e o notebook `trellis2_q8_kaggle_props.ipynb` **excluem explicitamente `RMBG`** e utilizam **`BiRefNet` (`MIT`)**.

## Assets Gratuitos Baixados pelos Usuários

Qualquer asset baixado durante o uso da skill `godot-free-assets` (itch.io Free, Kenney, Quaternius, Poly Haven, ambientCG, Poly Pizza, OpenGameArt, Freesound) mantém sua própria licença (`CC0`, `CC-BY`, `MIT`, etc.) e deve ser registrado em `res://assets/CREDITS.md` no projeto do usuário.
