# Design

## Context

No Studio conectado, `Workspace.Baseplate` é uma peça ancorada, sólida, cinza e com material `Plastic`. Ela possui uma filha `Texture` na face superior. O `default.project.json` não mapeia `Workspace`, portanto a cena é mantida no lugar do Studio. Consulte `proposal.md` para a motivação e `specs/aparencia-do-chao/spec.md` para o comportamento esperado.

## Goals / Non-Goals

**Goals:**

- Aplicar a aparência na peça que já funciona como chão principal, sem alterar sua geometria ou física.
- Manter a mudança visual persistente no lugar do Studio.

**Non-Goals:**

- Criar terreno novo, substituir a `Baseplate` ou alterar bases de jogadores.

## Decisions

- Usar o material nativo `Grass` da `Baseplate` e uma cor verde. Isso fornece textura de grama sem depender de um novo asset externo. Alternativa considerada: uma imagem de grama aplicada por `Texture`, que exigiria selecionar e manter um asset adicional.
- Tornar invisível a `Texture` atual da face superior, pois ela pode cobrir o material de grama. Mantê-la como filha permite reverter a aparência sem recriar a instância. Alternativa considerada: excluir a instância, o que descartaria sua configuração atual.
- Aplicar e salvar a alteração no lugar do Studio. Um script Rojo alteraria a aparência apenas quando executado e não representaria diretamente o estado editável da cena. Como `Workspace` não está mapeado, a mudança não exige edição de Luau.

## Risks / Trade-offs

- O tom visual do material pode variar com a iluminação da cena → conferir no modo de edição e em uma partida de teste; ajustar a cor verde se necessário, mantendo os critérios da especificação.
- Alterações no lugar do Studio não aparecem no diff de código deste repositório → registrar a execução nas tarefas da mudança e salvar o lugar após a validação.

## Migration Plan

Aplicar `Grass` e verde à `Baseplate`, ocultar a textura superior existente, validar a aparência e a colisão em partida de teste e salvar o lugar. Para reverter, restaurar o material, a cor e a transparência originais observados no Studio.
