# aparencia-do-chao Specification

## Purpose

Define a aparência visível do chão principal do mundo para que o jogador reconheça a superfície como um gramado verde durante a partida.

## Requirements

### Requirement: Chão principal com aparência de grama
O chão principal do mundo SHALL aparecer verde e apresentar uma textura visível de grama ao jogador.

#### Scenario: Jogador observa o chão
- **WHEN** o jogador entra no mundo e observa o chão principal
- **THEN** a superfície visível do chão é verde e tem aparência de grama

### Requirement: Chão principal permanece utilizável
O chão principal do mundo SHALL permanecer sólido e percorrível após a mudança visual.

#### Scenario: Jogador caminha sobre o chão
- **WHEN** o personagem do jogador caminha sobre o chão principal
- **THEN** ele permanece apoiado na superfície e consegue atravessá-la normalmente
