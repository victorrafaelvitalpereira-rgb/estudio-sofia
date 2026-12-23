# Estúdio Sofia

Painel em português brasileiro para administrar e testar uma experiência própria no Roblox Studio. Feito para Sofia Távora. As preferências de interface duram uma sessão.

## O que está incluído

| Aba | Controles |
|---|---|
| Visão geral | Contexto da sessão e acesso rápido |
| Personagem | Velocidade, salto, rotação e restauração dos valores anteriores |
| Mapa | Destinos definidos pelo criador e posição temporária do seu personagem |
| Câmera | Campo de visão, primeira pessoa e restauração |
| Iluminação | Cinco filtros, desfoque e brilho locais |
| Áudio e gestos | Seleção de recursos instalados pelo criador, volume, repetição e opções de parada |
| Configurações | Quatro temas, medidor de FPS, notificações e atalho Shift direito |

A pesquisa localiza controles na aba aberta. Em uma tela estreita, a navegação desliza na horizontal. Use **Minimizar** ou **Shift direito** para recolher o menu.

## Abrir no Studio

O lugar **Estudio_Sofia.rbxlx** contém o painel, uma base de teste e três destinos de demonstração. Abra pelo menu Arquivo do Roblox Studio e inicie uma sessão com jogador pelo botão de teste ou F5.

Para instalar no seu lugar, importe **Estudio_Sofia.rbxmx** para `ServerScriptService`. O arquivo contém o Script do servidor e os módulos do projeto. O servidor instala a interface no PlayerGui de quem tem acesso.

Em Studio, o arquivo `src/Configuracao.luau` permite que os testadores vejam o painel. Em uma experiência publicada, por padrão, só o proprietário individual e os IDs numéricos listados em **Administradores** podem abrir e usar o painel. Para uma experiência de grupo, liste os IDs explicitamente na configuração. As ações de servidor validam permissão, limites e frequência. A movimentação modifica apenas o personagem do solicitante. Cada pulo usa a propriedade selecionada pelo modo de salto da experiência.

## Configurar o mapa e a biblioteca

- Em `Workspace`, crie uma pasta **SofiaDestinos**. Insira Parts ancoradas diretamente nela e dê nomes distintos. A aba Mapa lista até 24 marcadores.
- Em `ReplicatedStorage`, crie **SofiaBiblioteca**. Dentro dela, adicione as pastas **Sons** e **Gestos**. Coloque objetos **Sound** e **Animation** nas respectivas pastas com IDs de conteúdo que a experiência possa usar. A demonstração traz as duas pastas vazias.
- Altere **Nome** e **Credito** em `src/Configuracao.luau` para trocar o cabeçalho.
- Ao restaurar movimento ou câmera, o painel preserva valores que outra rotina mudou depois da última alteração do painel.

## Editar e empacotar

A configuração **default.project.json** monta o lugar de teste. **modelo.project.json** monta o instalador do painel. Execute na raiz do repositório com Rojo e Luau instalados.

```powershell
New-Item -ItemType Directory -Force dist
rojo build default.project.json -o dist/Estudio_Sofia.rbxlx
rojo build modelo.project.json -o dist/Estudio_Sofia.rbxmx
luau testes/regras.luau
luau-analyze src testes
```

Publique o conteúdo da pasta do projeto no GitHub, incluindo `src`, `testes`, os dois arquivos de projeto e os arquivos iniciados com ponto. O diretório **dist** contém builds locais. As fontes podem ser editadas e examinadas diretamente no GitHub. [Documentação do Rojo](https://rojo.space/docs/v7/getting-started/new-game/)

O núcleo e as regras foram testados com Luau 0.751. Os pacotes são gerados com Rojo 7.8.1. A validação visual no Roblox Studio está pendente.
