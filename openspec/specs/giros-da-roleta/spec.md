# giros-da-roleta Specification

## Purpose

Define como o jogador usa a Roleta 1, conhece seu custo e suas chances e recebe um resultado determinado com segurança pelo servidor.

## Requirements

### Requirement: Custo do giro
A Roleta 1 SHALL conceder um primeiro giro gratuito uma única vez por jogador e SHALL cobrar $75 por cada giro posterior aceito.

#### Scenario: Primeiro giro
- **WHEN** um jogador que ainda não usou o benefício solicita um giro
- **THEN** o giro é aceito sem desconto e o benefício é marcado como usado

#### Scenario: Giro pago
- **WHEN** um jogador que já usou o benefício solicita um giro com saldo de pelo menos $75
- **THEN** o giro é aceito e exatamente $75 são descontados

#### Scenario: Saldo insuficiente
- **WHEN** um jogador que já usou o benefício solicita um giro com saldo inferior a $75
- **THEN** a solicitação é rejeitada sem cobrança ou entrega

### Requirement: Resultado da Roleta 1
Cada giro aceito SHALL entregar exatamente uma cópia de um dos seis personagens Comuns ou Raros definidos no TDD, sorteada pelo servidor com pesos respectivos de 300, 150, 100, 90, 75 e 60.

#### Scenario: Giro aceito
- **WHEN** o servidor aceita um giro
- **THEN** ele determina um resultado entre os seis personagens e entrega uma única cópia ao jogador

### Requirement: Proteção contra repetição
O sistema SHALL evitar cobrança ou entrega acidentalmente duplicada em solicitações repetidas ou simultâneas do mesmo jogador.

#### Scenario: Solicitação repetida
- **WHEN** a mesma solicitação de giro é recebida novamente
- **THEN** ela não causa uma segunda cobrança ou entrega

#### Scenario: Solicitações simultâneas
- **WHEN** duas solicitações de giro do mesmo jogador chegam simultaneamente
- **THEN** cada solicitação aceita é processada de forma isolada, sem duplicar o efeito de outra

### Requirement: Informações e resposta do giro
A interface SHALL mostrar custo e chances por personagem antes da confirmação e SHALL mostrar o resultado e sua raridade após um giro aceito.

#### Scenario: Consulta antes do giro
- **WHEN** o jogador abre a Roleta 1
- **THEN** ele vê se o próximo giro é gratuito ou custa $75 e as chances correspondentes aos pesos usados no sorteio

#### Scenario: Resultado recebido
- **WHEN** um giro é aceito
- **THEN** o jogador vê o personagem recebido e sua raridade

#### Scenario: Giro indisponível
- **WHEN** o giro é rejeitado por saldo insuficiente ou falha temporária
- **THEN** a interface apresenta uma mensagem clara ao jogador
