# progresso-do-jogador Specification

## Purpose

Define a continuidade e o isolamento dos dados do jogador necessários para usar a Roleta 1 e conservar os personagens recebidos entre sessões.

## Requirements

### Requirement: Persistência do progresso do giro
O sistema SHALL conservar saldo, inventário e uso do giro gratuito entre sessões do jogador.

#### Scenario: Voltar ao jogo
- **WHEN** o jogador sai após um giro aceito e entra novamente
- **THEN** seu saldo, suas cópias e o estado do giro gratuito são recuperados

### Requirement: Isolamento do jogador
Um jogador SHALL acessar e alterar apenas o próprio saldo, inventário e benefício de giro gratuito.

#### Scenario: Solicitação com dados de outro jogador
- **WHEN** um jogador envia uma solicitação com referência ao progresso de outro jogador
- **THEN** o progresso do outro jogador permanece inalterado

### Requirement: Falha ao carregar progresso
O sistema SHALL impedir giros e outras alterações de progresso enquanto não conseguir carregar com segurança os dados persistidos do jogador.

#### Scenario: Carregamento falha
- **WHEN** o armazenamento não permite carregar o progresso do jogador
- **THEN** o giro fica indisponível e nenhum perfil novo substitui os dados existentes

### Requirement: Posse exclusiva de sessão
O sistema SHALL coordenar a posse do perfil persistido para que somente a sessão com posse vigente possa alterar ou salvar o progresso do jogador.

#### Scenario: Sessão concorrente
- **WHEN** uma nova sessão tenta carregar um perfil que já tem uma posse ativa
- **THEN** a nova sessão não altera nem salva o perfil enquanto a posse anterior estiver vigente

#### Scenario: Sessão perde a posse
- **WHEN** a sessão não consegue renovar sua posse ou detecta outro token de posse no perfil
- **THEN** ela bloqueia giros e outras alterações e não grava seu estado local

#### Scenario: Liberar posse ao sair
- **WHEN** a sessão proprietária sai do jogo
- **THEN** ela libera a posse somente se o token persistido ainda corresponder ao seu próprio token
