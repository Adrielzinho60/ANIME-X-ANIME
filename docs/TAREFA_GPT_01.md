# Tarefa GPT-01: SaveManager (enviar após a etapa 0 ser aprovada)
Você é o segundo desenvolvedor do jogo Android "Anime x Anime" (Godot 4.7.2, GDScript). Claude coordena.

Entregue APENAS estes arquivos, completos:
- `src/save/save_data.gd` (class_name SaveData)
- `src/save/save_manager.gd` (autoload SaveManager; não use class_name igual)
- `tests/test_save.gd` (`extends SceneTree`, roda com `godot --headless -s`, sai com código 1 se falhar)

Dados: version, level, xp, starter_id (StringName, vazio = não sorteado), owned_characters, unlocked_worlds (começa [1]), completed_missions, inventory {id: qtd}, resources {id: qtd}, claimed_rewards, stats.
Ids de personagem válidos são recebidos por parâmetro (não fixe nomes).

API: load_game(), save_game() -> Error, draw_starter(ids: Array) -> StringName (só sorteia uma vez e salva na hora), reset_all() -> Error, sinal data_changed.

Requisitos:
- JSON versionado + checksum em user://.
- Grave em .tmp, releia e valide, preserve o anterior como .bak, renomeie.
- Arquivo corrompido: recuperar do .bak; nunca sobrescrever silenciosamente um save ilegível.
- reset_all não pode deixar estado parcial, e o .bak antigo não pode ressuscitar o progresso.
- Caminho do save configurável, para os testes não tocarem no save real.
- Testes: ida e volta, corrupção, interrupção (.tmp sobrando), sorteio único, reset.
Resposta curta: os arquivos e no máximo 5 linhas de observações.
