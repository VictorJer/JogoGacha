# Instruções para agentes

## Contexto do projeto

- Este repositório contém um jogo Roblox de coleção gacha. Leia `docs/PRD.md` antes de alterar regras de jogo ou fluxo do jogador.
- O PRD ainda é um rascunho. As decisões listadas em **Decisões em aberto** não são requisitos definidos; confirme-as antes de fixar valores ou comportamentos.
- Escreva documentação, propostas e respostas sobre o projeto em português do Brasil. Em artefatos OpenSpec, preserve os títulos estruturais e as palavras-chave `SHALL`/`MUST` em inglês, conforme `openspec/config.yaml`.

## Informações e dúvidas

- Não invente requisitos, decisões de produto, valores de balanceamento, funcionalidades, resultados de testes ou fatos sobre o estado do projeto. Baseie afirmações nos arquivos do repositório, no Studio ou em informações fornecidas pelo usuário.
- Se uma informação necessária estiver ausente, ambígua ou contraditória, consulte as fontes disponíveis e pergunte ao usuário pelo mecanismo de perguntas do harness antes de tomar a decisão. Explique brevemente a dúvida e apresente as opções relevantes quando possível.
- Não trate suposições como fatos. Quando uma suposição provisória for suficiente para continuar uma tarefa reversível, identifique-a claramente e peça confirmação pelo harness se ela afetar o resultado esperado.

## Estrutura e edição

- O código é Luau. O Rojo mapeia `src/server` para `ServerScriptService`, `src/client` para `StarterPlayerScripts` e `src/shared` para `ReplicatedStorage`; consulte `default.project.json` ao mudar a estrutura.
- Edite scripts gerenciados pelo Rojo nos arquivos locais. Alterações feitas diretamente nesses scripts no Studio podem ser substituídas na próxima sincronização.
- O mapeamento preserva instâncias desconhecidas no Studio. Evite mudanças que removam cenário, modelos ou outros recursos visuais que não estão em `src`.
- Mantenha regras de negócio no servidor: resultado e cobrança de giros, dinheiro, renda, inventário, colocação na base e salvamento. O cliente apresenta a interface e envia solicitações; valide no servidor dados recebidos do cliente.
- Evite cobranças ou entregas duplicadas em solicitações simultâneas de giro e mantenha o estado de cada jogador isolado.

## Planejamento e validação

- Consulte `openspec/specs/` para requisitos consolidados e `openspec/changes/` para propostas em andamento, quando existirem. Mantenha artefatos OpenSpec coerentes com o PRD e com a implementação.
- Para verificar o mapeamento local, execute `.\.tools\rojo.exe build default.project.json -o JogoGacha.rbxlx` se o executável estiver disponível. O arquivo gerado é ignorado pelo Git.
- Para validar comportamento de jogo, teste no Roblox Studio os fluxos afetados, inclusive entrada e saída do jogador, repetição rápida de ações e interface em telas pequenas quando aplicável. Informe claramente o que não pôde ser testado.
