# PRD — Jogo Gacha de Personagens

**Versão:** 0.1  
**Status:** Rascunho para validação  
**Plataforma:** Roblox

## 1. Visão geral

O jogador gira uma roleta para obter personagens de diferentes raridades. Ele coloca os personagens em espaços da própria base, onde geram dinheiro automaticamente enquanto está no jogo. O dinheiro financia novos giros e a expansão da base.

**Ciclo principal:** girar → obter personagem → colocar ou trocar na base → receber dinheiro → comprar giros ou espaços → repetir.

## 2. Objetivo do produto

Criar uma experiência simples de entender, com descobertas frequentes e decisões de montagem da base. O jogador deve sentir progresso tanto ao conseguir um personagem raro quanto ao aumentar sua renda e coleção.

## 3. Público e plataforma

- Jogadores de Roblox que gostam de coleção, roletas e progressão incremental.
- Sessões curtas ou longas, com progresso salvo entre visitas.
- Suporte inicial a computador e dispositivos móveis.

## 4. Experiência principal

### 4.1 Primeiro acesso

1. O jogador entra em uma base com três espaços disponíveis.
2. Recebe recursos para fazer o primeiro giro.
3. A roleta mostra as raridades e suas probabilidades.
4. O jogador recebe um personagem e é orientado a colocá-lo na base.
5. A interface mostra o dinheiro aumentando e o custo do próximo giro.

### 4.2 Giros

- Cada giro consome dinheiro do jogo e entrega um personagem.
- A animação apresenta o resultado, sua raridade e a opção de vê-lo no inventário.
- As probabilidades devem ficar visíveis antes da confirmação.
- O resultado é definido pelo servidor; a animação apenas o revela.
- Giros simultâneos ou repetidos rapidamente não podem cobrar ou entregar duas vezes por acidente.

### 4.3 Personagens

- Cada personagem tem nome, aparência, raridade e renda por segundo.
- Raridades iniciais: **Comum, Raro, Épico, Lendário e Mítico**.
- Proposta inicial: três personagens por raridade, totalizando 15.
- Cópias repetidas permanecem no inventário e podem ser colocadas separadamente.
- A raridade influencia a renda, mas valores exatos serão definidos no balanceamento.

### 4.4 Base

- A base começa com três espaços.
- Cada espaço comporta um personagem.
- O jogador pode colocar, retirar e trocar personagens sem perder o item.
- Espaços adicionais são comprados com dinheiro do jogo.
- A base exibe claramente a renda total por segundo.

### 4.5 Dinheiro e progressão

- Apenas personagens colocados na base produzem dinheiro.
- A renda é calculada no servidor.
- O jogador gasta dinheiro em giros e novos espaços.
- O preço dos giros e dos espaços, assim como a renda de cada personagem, serão ajustados para manter novos objetivos alcançáveis.
- **Renda offline fica fora da primeira versão.**

## 5. Telas e interface

- **Tela principal:** base, saldo, renda por segundo, botão de giro e acesso ao inventário.
- **Roleta:** custo, chances por raridade, animação e resultado.
- **Inventário:** personagens possuídos, raridade, renda e indicação dos que estão colocados.
- **Base:** espaços ocupados e livres, troca de personagem e custo para expandir.

A interface deve funcionar em telas pequenas, com botões legíveis e feedback claro quando faltar dinheiro ou espaço.

## 6. Escopo da primeira versão jogável

### Incluído

- Uma base por jogador.
- 15 personagens distribuídos em cinco raridades.
- Uma roleta comprada com dinheiro do jogo.
- Inventário e gerenciamento de personagens na base.
- Geração automática de dinheiro durante a sessão.
- Compra de espaços adicionais.
- Salvamento de saldo, inventário, espaços desbloqueados e personagens colocados.
- Interface para computador e dispositivos móveis.

### Fora do escopo inicial

- Renda offline.
- Fusão ou evolução de personagens repetidos.
- Troca de personagens entre jogadores.
- Várias roletas ou mundos.
- Eventos temporários.
- Compras com Robux.

## 7. Requisitos de qualidade

- O progresso deve ser salvo e recuperado ao voltar ao jogo.
- Uma falha de conexão não deve duplicar giros, personagens ou cobranças.
- O jogador deve conseguir identificar rapidamente o custo de um giro, suas chances e a renda da base.
- A base de um jogador não deve alterar o inventário ou o dinheiro de outro.
- A experiência inicial deve explicar o ciclo principal sem exigir instruções externas.

## 8. Critérios de aceitação da primeira versão

1. Um jogador novo consegue fazer um giro, receber um personagem e colocá-lo na base.
2. O personagem colocado gera dinheiro e atualiza o saldo e a renda exibidos.
3. O jogador consegue comprar outro giro e um espaço adicional quando possui dinheiro suficiente.
4. O jogador consegue trocar personagens e manter todos os itens no inventário.
5. Ao sair e voltar, saldo, inventário, espaços e disposição da base são restaurados corretamente.
6. As probabilidades exibidas correspondem às usadas pelo servidor.

## 9. Decisões em aberto

- Tema visual e identidade dos personagens.
- Probabilidades de cada raridade.
- Custo inicial dos giros e progressão de preços.
- Renda de cada personagem e custo dos espaços.
- Limite total de espaços na base.
- Visita às bases de outros jogadores.
- Formas futuras de usar personagens repetidos.
- Metas de sessão e indicadores de sucesso após testes com jogadores.
