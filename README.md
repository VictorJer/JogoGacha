# JogoGacha

Projeto Roblox do jogo descrito em [docs/PRD.md](docs/PRD.md).

## Como o projeto está organizado

- src/server: scripts executados no servidor (ServerScriptService).
- src/client: scripts executados para cada jogador (StarterPlayerScripts).
- src/shared: módulos compartilhados (ReplicatedStorage).
- docs: documentação do produto.
- default.project.json: mapeamento entre arquivos locais e Roblox Studio.

O Rojo gerencia apenas essas pastas de código. Cenário, personagens, modelos e outros elementos visuais podem continuar sendo editados no Studio. As instâncias desconhecidas são preservadas pelo mapeamento do projeto.

## Abrir no Roblox Studio

1. Instale o Roblox Studio e faça login.
2. Neste diretório, instale o plugin do Rojo:
   `\.tools\rojo.exe plugin install`
3. Abra ou crie um lugar no Studio.
4. Em um terminal neste diretório, rode:
   `\.tools\rojo.exe serve`
5. No Studio, abra o plugin **Rojo** e clique em **Connect**.

Enquanto o servidor do Rojo estiver ativo, alterações nos arquivos de src aparecem no Studio. Edite os scripts gerenciados nos arquivos locais: uma nova sincronização substitui alterações feitas neles diretamente no Studio.

Para validar o mapeamento sem abrir o Studio:

`\.tools\rojo.exe build default.project.json -o JogoGacha.rbxlx`

O arquivo .rbxlx gerado é ignorado pelo Git.

## Git e GitHub

O Git registra versões dos arquivos locais. Para publicar no GitHub, crie um repositório vazio e, neste diretório, execute:

`git remote add origin https://github.com/SEU_USUARIO/SEU_REPOSITORIO.git`
`git push -u origin main`

Os arquivos não são enviados ao GitHub automaticamente pelo Rojo. Depois de cada alteração, use Git para revisar, registrar e enviar:

`git status`
`git add .`
`git commit -m "Descreve a alteração"`
`git push`

Para trazer mudanças feitas por outras pessoas: `git pull`.
