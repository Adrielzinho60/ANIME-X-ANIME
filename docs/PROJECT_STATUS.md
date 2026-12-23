# Estado do projeto — Anime x Anime

Atualizado: 2026-12-23

## Trabalho atual
- Etapa: 1 — SaveManager, configurações e redefinição do progresso.
- Branch: `gpt/save-manager-stage-1`.
- PR: #1 (rascunho; não mesclar sem aprovação do diretor).

## Implementado nesta branch
- `SaveData`: estrutura versionada para progresso, personagens, mundos, missões, inventário, recursos, recompensas e estatísticas.
- `SaveManager`: JSON + SHA-256, validação antes da gravação, arquivo temporário, backup, recuperação e bloqueio de sobrescrita de save ilegível.
- Sorteio do personagem inicial apenas uma vez, com persistência imediata.
- Reset integral com remoção do backup antigo.
- Configurações: botão de reset com aviso inicial e confirmação final.
- Exportação Android configurada para um único APK Universal (ARM32 + ARM64).
- CI executa testes de Settings, SaveManager e confirmação dupla da interface antes de exportar.

## Última validação
- Reset dialog helper skips popups in headless test runs.
- Teste automatizado de confirmação dupla: incluído no CI.
- GitHub Actions: **sucesso** no run [#51364333415](https://github.com/Adrielzinho60/ANIME-X-ANIME/actions/runs/51364333415).
- Testes de SaveManager: ida e volta, backup, corrupção, temporário abandonado, sorteio único, reset e bloqueio de gravação em save ilegível — todos passaram.
- APK exportado: `build/anime-x-anime-universal.apk`.
- ABI confirmadas dentro do APK: `arm64-v8a` e `armeabi-v7a`.
- Assinatura Android verificada por `apksigner`.
- Artefato CI: [apks](https://github.com/Adrielzinho60/ANIME-X-ANIME/actions/runs/51364333415/artifacts/17674404399).

## Pendências antes de aprovar a etapa 1
1. Validar a interface de reset no APK em aparelho Android.
2. Confirmar persistência após fechar/reabrir o jogo no aparelho.
3. Aprovação do diretor; manter PR sem merge até autorização.

## Regras de colaboração
- Não trabalhar diretamente na `main`.
- Não mesclar PR sem autorização explícita.
- Não declarar etapa concluída só com compilação; testes no aparelho e aprovação são necessários.


