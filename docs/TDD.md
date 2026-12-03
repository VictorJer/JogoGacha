# TDD — Roleta 1, inventário e base

**Versão:** 0.1
**Status:** Rascunho técnico para revisão
**Referência:** [PRD.md](PRD.md)

## 1. Objetivo e escopo

Descrever a primeira entrega jogável do JogoGacha: o jogador faz um giro gratuito, ganha um personagem Comum ou Raro, guarda cópias no inventário, coloca até três personagens na base e recebe dinheiro por segundo enquanto está no jogo. Giros seguintes na Roleta 1 custam $75.

Este documento registra decisões tomadas após o PRD v0.1. O PRD ainda contém hipóteses mais amplas, como outras raridades, expansão da base e outras roletas. Essas partes ficam para entregas posteriores e não devem ser tratadas como prontas ou aprovadas aqui.

## 2. Regras de produto confirmadas

- O primeiro giro da Roleta 1 é gratuito **uma única vez por jogador**.
- Cada giro seguinte da Roleta 1 custa **$75**.
- A Roleta 1 entrega exatamente um dos três personagens Comuns ou três Raros.
- Um personagem ganho entra no inventário; o jogador escolhe em qual dos três espaços iniciais da base colocá-lo.
- Um espaço ocupado pode receber outro personagem. O anterior volta a ficar disponível no inventário.
- Cópias repetidas são itens separados e podem ocupar espaços diferentes.
- Somente personagens colocados na base geram dinheiro, e somente enquanto o jogador está no jogo.
- Dinheiro, inventário, ocupação da base e uso do giro gratuito persistem entre sessões.

### 2.1 Probabilidades da Roleta 1

O sorteio usa **775 unidades de peso**. Uma unidade representa um resultado possível; um único número sorteado corresponde a um único personagem.

| Personagem | Peso | Chance por giro | Renda |
| --- | ---: | ---: | ---: |
| Comum 1 | 300 | 38,7097% | $3/s |
| Comum 2 | 150 | 19,3548% | $5/s |
| Comum 3 | 100 | 12,9032% | $7/s |
| Raro 1 | 90 | 11,6129% | $10/s |
| Raro 2 | 75 | 9,6774% | $15/s |
| Raro 3 | 60 | 7,7419% | $20/s |
| **Total** | **775** | **100%** | — |

As chances foram redistribuídas proporcionalmente após limitar a Roleta 1 aos Comuns e Raros. A soma é **550/775 (70,9677%)** para Comuns e **225/775 (29,0323%)** para Raros. A interface deve exibir valores arredondados, enquanto o servidor usa os pesos inteiros da tabela.

## 3. Componentes e responsabilidades

| Local | Responsabilidade |
| --- | --- |
| `src/shared` → `ReplicatedStorage` | Catálogo de personagens, identificação da Roleta 1 e dados públicos exibidos ao jogador. |
| `src/server` → `ServerScriptService` | Carregar e salvar perfis; validar solicitações; cobrar giros; sortear; criar itens; controlar espaços e calcular renda. |
| `src/client` → `StarterPlayerScripts` | Mostrar saldo, chances, resultado, inventário e base; enviar intenções do jogador; apresentar respostas e animações. |
| `Workspace` | Exibir a base de cada jogador e os personagens colocados. A representação visual final ainda será definida. |

O servidor é a fonte de verdade para todo valor que afeta progressão. A animação da roleta no cliente apenas revela o resultado decidido pelo servidor.

## 4. Modelo de dados

Cada jogador tem um registro persistente identificado por seu `UserId`:

```text
version: 1
money: número inteiro não negativo
freeRollUsed: booleano
nextItemId: próximo identificador de cópia
inventory: lista de { itemId, characterId }
slots: lista de 3 itemId ou string vazia
```

- `characterId` identifica o tipo de personagem; `itemId` identifica uma cópia específica.
- Cada `itemId` presente em `slots` deve existir em `inventory` e aparecer em no máximo um espaço.
- Trocar ou retirar da base altera apenas `slots`, sem apagar itens do inventário.
- A renda por segundo é **derivada** dos personagens em `slots`; não é salva como valor independente.
- A quantia inicial de dinheiro ainda não foi definida. O giro gratuito permite começar mesmo com saldo zero.

## 5. Fluxos técnicos

### 5.1 Entrar no jogo

1. O servidor carrega o registro persistente do jogador e valida sua estrutura.
2. Se não houver registro, cria um perfil novo com inventário vazio, três espaços vazios e `freeRollUsed = false`.
3. O servidor prepara a base e envia ao cliente um retrato do estado: saldo, inventário, espaços, renda e disponibilidade do giro gratuito.
4. Se o carregamento falhar, o servidor bloqueia giros e outras alterações de progresso até resolver a falha, evitando substituir um perfil existente por um perfil novo.

### 5.2 Girar a Roleta 1

1. O cliente envia ao servidor a intenção de girar a Roleta 1, com um identificador da solicitação.
2. O servidor processa uma solicitação de cada vez por jogador e rejeita repetições da mesma solicitação.
3. Se `freeRollUsed = false`, o giro custa zero e marca o benefício como usado. Caso contrário, o servidor verifica se o saldo cobre $75 e desconta esse valor.
4. O servidor sorteia um número inteiro de 1 a 775 e seleciona o personagem pelo intervalo de pesos da tabela.
5. O servidor cria um novo `itemId`, adiciona a cópia ao inventário e devolve resultado e estado atualizado.
6. O cliente anima e mostra o personagem recebido. A animação não escolhe nem altera o resultado.

A cobrança, a marcação do giro gratuito e a entrega devem ser tratadas como uma única operação lógica no perfil do jogador. Se a solicitação for rejeitada, nada disso muda.

### 5.3 Colocar, trocar ou retirar

1. O cliente envia `itemId` e número do espaço (1 a 3), ou solicita a retirada de um espaço.
2. O servidor verifica que o item pertence ao jogador e que o espaço é válido.
3. Se o item já estiver em outro espaço, o servidor limpa a posição anterior.
4. O servidor atualiza a ocupação e informa o novo estado ao cliente; nenhum personagem é destruído numa troca.

### 5.4 Gerar dinheiro

- O servidor soma a renda dos personagens nos três espaços e credita dinheiro enquanto o jogador estiver conectado.
- Inventário não colocado não gera renda.
- O cliente recebe atualizações de saldo e renda para exibição; valores enviados pelo cliente nunca são usados para calcular dinheiro.
- Ao sair, o jogador não recebe renda pelo tempo ausente.

## 6. Salvamento e integridade

- Usar o armazenamento persistente do Roblox (`DataStoreService`) para o perfil por `UserId`.
- Manter o perfil em memória durante a sessão; salvar periodicamente, ao sair e durante o encerramento do servidor.
- Tratar falhas de leitura e escrita e evitar duas sessões alterando o mesmo perfil sem coordenação.
- Validar os dados carregados antes de usá-los: tipos, valores não negativos, itens conhecidos, IDs únicos e espaços que apontam para itens possuídos.
- Testar salvamento em uma experiência ou armazenamento de desenvolvimento separado antes de ativar acesso do Studio a dados de produção.

## 7. Interface da primeira entrega

- **Tela principal:** saldo, renda total por segundo, acesso à Roleta 1, inventário e três espaços da base.
- **Roleta 1:** indica se o giro é gratuito ou custa $75; mostra as seis chances antes do giro; anima e exibe resultado e raridade.
- **Inventário:** mostra cada cópia, inclusive repetidas, com raridade, renda e indicação de colocação.
- **Base:** permite selecionar um item, colocá-lo, trocá-lo ou retirá-lo; mostra ocupação e renda dos espaços.
- **Erros:** mostrar mensagens claras para saldo insuficiente, dados ainda carregando ou falha temporária.
- A interface deve ser legível em computador, telefone e tablet, conforme o PRD.

## 8. Verificação e critérios de aceitação

1. Um jogador novo consegue usar o giro gratuito exatamente uma vez, inclusive após sair e voltar.
2. O giro seguinte só ocorre com pelo menos $75 e desconta exatamente $75.
3. Cada giro entrega exatamente um personagem do conjunto da Roleta 1; os pesos somam 775.
4. Solicitações repetidas ou simultâneas não criam cobrança ou entrega acidentalmente duplicada.
5. Um item que não pertence ao jogador não pode ser colocado na base dele.
6. Colocar, trocar e retirar preserva todos os itens do inventário.
7. A renda corresponde à soma dos personagens colocados e para quando o jogador sai.
8. Dinheiro, inventário, espaços e uso do giro gratuito são recuperados ao reentrar.
9. A interface mostra custo e chances corretos em computador, telefone e tablet.

## 9. Decisões ainda abertas

- Nomes, aparência e tema dos seis personagens da Roleta 1.
- Quantia inicial de dinheiro, além do giro gratuito.
- Representação visual da base e dos personagens.
- Momento, custo e limite de expansão da base.
- Regras, custos e chances das próximas roletas e renda de personagens Épicos, Lendários e Míticos.
- Frequência de salvamento e estratégia concreta de coordenação entre sessões, a definir na implementação.
