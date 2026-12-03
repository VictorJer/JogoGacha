# inventario-de-personagens Specification

## Purpose

Define a coleção de cópias recebidas nos giros para que o jogador possa consultar cada personagem ganho, inclusive resultados repetidos.

## Requirements

### Requirement: Cópias individuais
Cada personagem recebido em um giro aceito SHALL ser conservado como um item distinto no inventário do jogador, inclusive quando seu tipo já estiver presente.

#### Scenario: Personagem repetido
- **WHEN** o jogador recebe novamente um tipo de personagem que já possui
- **THEN** o inventário contém as duas cópias separadamente

### Requirement: Consulta do inventário
O jogador SHALL poder consultar suas cópias recebidas, com personagem, raridade e renda por segundo definidos no catálogo da Roleta 1.

#### Scenario: Abrir inventário
- **WHEN** o jogador abre o inventário após receber um personagem
- **THEN** ele vê a cópia recebida e seus dados de catálogo
