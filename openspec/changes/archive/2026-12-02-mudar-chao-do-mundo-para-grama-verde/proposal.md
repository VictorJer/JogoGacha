# Proposal

## Why

O chão principal do mundo aparece cinza no Studio. A mudança solicitada define uma aparência verde de grama para essa superfície, tornando o ambiente reconhecível como gramado.

## What Changes

- Alterar a aparência da `Workspace.Baseplate` para verde com textura de grama.
- Ajustar a textura sobreposta existente para que ela não esconda a aparência de grama.
- Preservar as dimensões, a posição e a colisão do chão.

## Capabilities

### New Capabilities

- `aparencia-do-chao`: aparência visível do chão principal do mundo.

### Modified Capabilities

Nenhuma.

## Impact

- Cena do Roblox Studio: `Workspace.Baseplate` e sua filha `Texture`.
- O chão não é gerenciado pelo mapeamento atual do Rojo em `default.project.json`; a mudança visual deverá ser aplicada e salva no lugar do Studio.
- Sem alteração prevista nas regras de gacha, economia, inventário ou interface.
