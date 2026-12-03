# SpecterX

SpecterX é um script hub cliente carregado por `base.lua`. O bootstrap baixa `Core/config.lua`, inicializa o carregador de módulos e cria a biblioteca de interface. Os arquivos remotos são armazenados em cache durante a inicialização; chamadas repetidas a um módulo executam o código novamente com seus próprios argumentos. O cache é liberado ao concluir a inicialização.

## Estrutura

| Caminho | Responsabilidade |
| --- | --- |
| `base.lua` | Bootstrap e API pública retornada ao script do jogo |
| `Core/config.lua` | Configuração declarativa do hub |
| `Core/Modules/init.lua` | Carregamento remoto, tentativas limitadas e cache por sessão |
| `Core/Modules/Hub/script.lua` | Serviços, estado compartilhado e APIs do hub |
| `Core/Modules/Hub/Executor/script.lua` | Acesso isolado a APIs fornecidas pelo executor |
| `Core/Library/lib.lua` | GUI e controles da interface |
| `Core/Library/Storage/script.lua` | Leitura e escrita de JSON no workspace do executor |
| `Core/Library/Toggle/script.lua` | Persistência das keybinds dos toggles |
| `Games/` | Registro e dados usados por jogos suportados |

## Estado e arquivos do executor

O hub mantém sua sessão em `shared.SpecterX`; a API corrente também fica em `shared.SpecterX.API`. O `Base` retornado por `base.lua` continua sendo a interface principal. Funções globais legadas podem ser ativadas por `Runtime.ExposeGlobals` em `Core/config.lua`.
`Hub:GetSharedState()` acessa esse estado; `GetGenv()` permanece como alias para compatibilidade.

`shared` é usado para o estado entre execuções, não como substituto do carregador de módulos. No Roblox ele tem a mesma finalidade de `_G`; o cache local do inicializador evita downloads e compilações repetidos durante o bootstrap.

| Arquivo no workspace do executor | Conteúdo |
| --- | --- |
| `Core/Library/settings.json` | Preferências da interface |
| `Core/Library/Toggle/keybinds.json` | Teclas escolhidas para toggles |
| `Core/Library/Dropdown/favorites.json` | Favoritos dos dropdowns |

Arquivos de preferências dependem das APIs `readfile`, `writefile`, `isfile` e `makefolder` do executor. A biblioteca cria pastas ao salvar. Dados legados de keybinds e favoritos são migrados de `settings.json` na primeira execução compatível.

## Ciclo de vida

`Base:Destroy()` delega a remoção da GUI para `Library:DestroyGui()`. A destruição desconecta as assinaturas de entrada e de tela, limpa o cache de módulos e remove a referência da API em `shared`. Carregar o hub novamente encerra a sessão anterior.

## Desenvolvimento

Módulos novos usam `--!strict` e tipos Luau nas fronteiras públicas. O arquivo legado `Core/Library/lib.lua` permanece grande e deve ser extraído por controle, com validação no Roblox Studio antes de aplicar `--!strict` a ele. Para verificar sintaxe fora do Studio, use `luau-compile` nos arquivos `.lua`; a interação da GUI e APIs do executor exigem teste em cliente.
