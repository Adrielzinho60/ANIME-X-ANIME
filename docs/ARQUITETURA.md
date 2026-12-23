# Arquitetura

## Decisões
| Item | Escolha | Motivo |
|---|---|---|
| Motor | Godot 4.7.2 | Gratuito, exporta armeabi-v7a e arm64-v8a, leve, compila em CI sem licença. Unity 6 ainda exige conta/licença no CI e tem requisitos mínimos maiores. 4.8 saiu em 10/12/2026: esperar correções. |
| Linguagem | GDScript | Sem compilação nativa por arquitetura. |
| Renderizador | Compatibility (OpenGL ES 3) | Aparelhos 32 bits costumam ter Vulkan fraco. |
| Visual | Toon shader + contorno + rampa de luz | Aparência anime com baixo custo. |
| Pacote | com.animexanime.game | |
| Meta de desempenho | 30 FPS no aparelho 32 bits, 60 nos melhores | A validar na etapa 2. |

## Camadas
- `data/`: Resources (.tres) de personagens, missões, mundos, inimigos. Conteúdo sem código.
- `src/`: lógica. `scenes/`: composição visual. `assets/`: modelos, animações, áudio.
- Autoloads: `Settings` e `SaveManager` implementados; `GameState`, `SceneRouter`, `AudioManager` e `EventBus` serão criados quando necessários.
- Sistemas se comunicam por sinais; UI nunca altera o save diretamente.

## Salvamento (etapa 1)
JSON versionado em `user://`, com checksum SHA-256 sobre o payload serializado. Grava em `.tmp`, relê e valida o conteúdo, mantém `.bak` e renomeia. Save corrompido é recuperado do backup; sem backup válido, a gravação é bloqueada e o arquivo é preservado.
Reset grava um estado novo pelo mesmo caminho atômico e remove o `.bak`; a interface exige duas confirmações antes de executar.
O sorteio inicial só ocorre se não houver personagem inicial salvo.

## Personagens
5 modelos próprios (proposta: VRoid Studio, exportando VRM/glTF) + animações (Mixamo ou próprias).
Licença de todo asset externo registrada em `assets/LICENCAS.md`.
