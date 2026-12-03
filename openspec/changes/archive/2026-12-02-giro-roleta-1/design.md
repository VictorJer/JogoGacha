# Design

## Context

Os três scripts em `src` ainda são pontos de entrada. O Rojo mapeia código compartilhado, servidor e cliente conforme `default.project.json`. O TDD define pesos, custos e formato inicial do perfil; a proposta delimita esta entrega ao giro e ao inventário mínimo.

## Goals / Non-Goals

**Goals:** manter sorteio, cobrança e entrega sob autoridade do servidor; permitir que o cliente apresente informações públicas e consulte o próprio progresso; recuperar o resultado de giros entre sessões.

**Non-Goals:** colocação na base, produção de dinheiro, compra de espaços e personagens de outras raridades.

## Decisions

### Catálogo único para a Roleta 1

Os seis personagens, pesos, raridades e rendas ficam em um módulo compartilhado. O servidor usa os pesos inteiros para o sorteio; o cliente usa os mesmos dados públicos para mostrar chances. A alternativa de manter tabelas separadas facilitaria divergências. Nomes e aparência continuam decisões abertas; identificadores provisórios do TDD bastam para esta entrega, sem fixar identidade visual.

### Perfil por jogador e processamento serial

O servidor carrega um perfil por `UserId` e mantém nele saldo, `freeRollUsed`, `nextItemId` e inventário, como no TDD. Cada solicitação de giro carrega um identificador e é processada em sequência por jogador. Identificadores já processados não reaplicam efeitos. Cobrança, sorteio e inserção da cópia são uma única transição do perfil em memória. A alternativa de confiar em bloqueio apenas no botão do cliente não protege contra solicitações repetidas.

### Persistência protegida

O servidor valida dados carregados antes de liberar alterações. A posse do perfil é coordenada no mesmo registro do `DataStore` por `UpdateAsync`: cada sessão cria um token único, adquire a posse somente quando não há outra posse ativa e renova a posse antes de seu prazo expirar. Apenas a sessão cujo token ainda consta no registro pode salvar ou confirmar giros. Se a renovação falhar ou o token deixar de corresponder, a sessão bloqueia novas alterações e giros e não tenta salvar seu estado local. Na saída, libera a posse condicionalmente ao seu token, sem apagar uma posse mais recente. Cada giro aceito grava a transição e o identificador da solicitação antes de responder com sucesso; assim, uma repetição após reconexão pode ser reconhecida. Salvamentos periódicos, na saída e no encerramento cobrem outras alterações do perfil. Falha de leitura ou gravação mantém o giro indisponível até recuperação. A alternativa de confirmar apenas no perfil em memória poderia perder uma entrega ao reentrar. O fluxo será exercitado em armazenamento de desenvolvimento separado, como pede o TDD.

### Interface como apresentação

O cliente solicita o giro e exibe custo, chances, estado e resultado retornados pelo servidor. O inventário mínimo lista cópias individuais e seus dados de catálogo. A animação, se houver, apenas revela o resultado; não participa do sorteio. A alternativa de calcular resultado ou saldo no cliente permitiria divergência com o perfil real.

## Risks / Trade-offs

- Falha de gravação pode impedir temporariamente um giro -> responder com falha sem confirmar resultado ou cobrar quando a gravação não for concluída.
- Sessões sobrepostas podem disputar o mesmo perfil -> testar aquisição, renovação, perda e liberação condicional da posse em reentrada rápida.
- O saldo inicial ainda não foi definido e esta mudança não gera dinheiro -> giros pagos ficam disponíveis quando houver saldo, mas testes devem prover saldo em ambiente de desenvolvimento sem criar uma fonte de dinheiro para o produto.
- Os nomes provisórios não representam a identidade final dos personagens -> manter catálogo e apresentação preparados para troca posterior sem alterar as regras do giro.
