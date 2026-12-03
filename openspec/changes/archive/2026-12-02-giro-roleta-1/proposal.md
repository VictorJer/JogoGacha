# Proposal

## Why

O projeto ainda não oferece o primeiro giro jogável descrito no PRD e detalhado no TDD. Esta mudança permite que o jogador receba e conserve personagens da Roleta 1, estabelecendo a primeira parte do ciclo de coleção.

## What Changes

- Disponibilizar o primeiro giro gratuito uma única vez por jogador e cobrar $75 por giro posterior.
- Sortear no servidor um dos seis personagens Comuns ou Raros da Roleta 1, usando os pesos definidos no TDD.
- Entregar cada resultado como uma cópia distinta, exibi-la em um inventário mínimo e persistir saldo, cópias e uso do giro gratuito.
- Mostrar custo, chances e resultado na interface, com tratamento de saldo insuficiente e falhas temporárias.
- Impedir que solicitações repetidas ou simultâneas causem cobranças ou entregas acidentais em duplicidade.

## Capabilities

### New Capabilities

- `giros-da-roleta`: regras de custo, sorteio, entrega e apresentação da Roleta 1.
- `inventario-de-personagens`: conservação e consulta das cópias recebidas.
- `progresso-do-jogador`: persistência e isolamento dos dados necessários aos giros e ao inventário.

### Modified Capabilities

Nenhuma.

## Impact

Afeta os scripts Luau em `src/server`, `src/client` e `src/shared`, além do armazenamento persistente do Roblox. Colocação na base, geração de renda e expansão ficam fora desta mudança.
