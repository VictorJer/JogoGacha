# Tasks

## 1. Catálogo e dados do jogador

- [x] 1.1 Criar o catálogo compartilhado da Roleta 1 com seis personagens, pesos, raridades e rendas do TDD; verificar que os pesos somam 775 e que as chances exibíveis derivam deles.
- [x] 1.2 Implementar criação, validação e carregamento do perfil por `UserId`; verificar com perfis novos, dados inválidos e falha de leitura que giros só são liberados após carregamento seguro.
- [x] 1.3 Implementar gravação protegida e posse exclusiva por token de sessão via `DataStoreService`; verificar aquisição, renovação, liberação condicional, reentrada rápida e que uma sessão antiga não sobrescreve o progresso da nova.

## 2. Giro da Roleta 1

- [x] 2.1 Implementar solicitações de giro com identificador, processamento serial por jogador e rejeição de repetições; verificar solicitações simultâneas e repetidas sem efeitos duplicados.
- [x] 2.2 Implementar giro gratuito único, cobrança de $75, sorteio por pesos e entrega de cópia individual; verificar resultados válidos, saldo insuficiente e consumo único do benefício.
- [x] 2.3 Persistir a transição de cada giro aceito antes da confirmação ao cliente; verificar falha de gravação e reconexão sem perda ou duplicação de cobrança e item.

## 3. Interface e inventário mínimo

- [x] 3.1 Criar interface da Roleta 1 com custo, chances por personagem, confirmação, resultado e erros; verificar que os números correspondem ao catálogo e que a tela funciona em computador e telefone.
- [x] 3.2 Exibir no inventário cada cópia recebida com raridade e renda de catálogo; verificar que resultados repetidos aparecem como itens separados após novo acesso.

## 4. Integração

- [x] 4.1 Executar `rojo build` e testar no Roblox Studio o fluxo completo de giro, retorno ao jogo, repetição rápida e isolamento entre dois jogadores; registrar os resultados e qualquer limitação de teste.

## Registro de validação

- `rojo build default.project.json -o JogoGacha.rbxlx`: concluído com sucesso.
- No Roblox Studio, perfil novo carregado com saldo zero e giro gratuito disponível. O giro gratuito entregou uma cópia; a repetição do mesmo identificador foi rejeitada sem alterar saldo ou inventário.
- Giro pago cobrou exatamente $75. Saldo insuficiente foi rejeitado sem alteração. Duas solicitações distintas concorrentes foram processadas em sequência, descontaram $75 cada e geraram IDs de cópia distintos.
- Após reentrada, saldo, uso do giro gratuito e quatro cópias foram recuperados; repetir um identificador persistido não duplicou item nem cobrança.
- A posse bloqueou outra sessão, renovou após 45 segundos, liberou condicionalmente e impediu que um token antigo sobrescrevesse o perfil. Dois `UserId`s sintéticos mantiveram saldos isolados.
- A falha de persistência simulada por perda da posse não confirmou o giro nem alterou o registro salvo. A falha de acesso ao DataStore, antes da ativação das APIs no Studio, bloqueou o carregamento e os giros.
- A interface e o inventário foram inspecionados em uma janela de Studio de 577 × 650; as quatro cópias apareceram separadamente com raridade e renda. Não havia um dispositivo físico nem uma sessão local de dois clientes disponível para validar esses cenários diretamente.
- Os dados temporários do `JogoGacha_Studio_v1` e os perfis sintéticos usados no teste foram limpos ao final.
