# Colaboração

| Quem | Responsabilidade |
|---|---|
| Diretor | Decide, testa nos aparelhos, aprova, leva mensagens ao ChatGPT |
| Claude (coordenador) | Arquitetura, `project.godot`, export, CI, player, combate, integração, revisão, docs |
| ChatGPT | Módulos isolados com testes (save, dados, telas), revisão de código, listas de teste |

## Regras
1. `main` só recebe PR revisado. Branches: `claude/<tema>` e `gpt/<tema>`.
2. Cada tarefa lista os arquivos permitidos; ninguém edita arquivo de tarefa alheia.
3. `project.godot`, `export_presets.cfg` e `.github/` são só do Claude.
4. Fluxo: ChatGPT entrega arquivos completos → diretor envia ao Claude → Claude grava na branch `gpt/<tema>`, testa, revisa e abre PR.

Exceção: o diretor autorizou o envio inicial da fundação direto na `main` (23/12/2026).
