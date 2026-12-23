local Players = game:GetService("Players")
local Replicado = game:GetService("ReplicatedStorage")
local Entrada = game:GetService("UserInputService")
local Motor = game:GetService("RunService")
local C = require(script.Parent.Controles)
local Visuais = require(script.Parent.Visuais)
local Biblioteca = require(script.Parent.Biblioteca)
local criar = C.criar

local jogador = Players.LocalPlayer
local tela = script.Parent.Parent
local remoto = Replicado:WaitForChild("EstudioSofia_Operacoes", 15)
if not remoto or not remoto:IsA("RemoteFunction") then return end
local visual = Visuais.novo()
local midia = Biblioteca.nova(jogador, tela:GetAttribute("Biblioteca"))
local paginas = {
    {"Painel", "Visão geral", "Acesso rápido e informações da sessão"},
    {"Jogador", "Personagem", "Movimento, salto e rotação"},
    {"Mapa", "Mapa", "Destinos da experiência e posição temporária"},
    {"Camera", "Câmera", "Campo de visão e modo de câmera"},
    {"Iluminacao", "Iluminação", "Correção de cor, desfoque e brilho"},
    {"Midia", "Áudio e gestos", "Biblioteca instalada na sua experiência"},
    {"Ajustes", "Configurações", "Cores, atalhos e notificações"},
}
local tons = {
    Menta = {"78E4CC", "132E31"},
    Azul = {"8DBFFF", "19304E"},
    Lavanda = {"C3AFF7", "2C2749"},
    ["Âmbar"] = {"F2C379", "392E21"},
}
local preferencias = {tema = "Menta", aba = "Painel", atalhos = true, notificacoes = true, hud = false, primeira = false}
local conexoes = {}
local interface, janela, escala, abrir, aviso, hud
local atualizar, desenhar
local ocupado = false
local serial = 0
local telaPequena
local tempoTotal, quadros, fps = 0, 0, 0

local function cores()
    local par = tons[preferencias.tema]
    return {
        fundo = Color3.fromHex("0C1825"), nave = Color3.fromHex("0A1420"), cartao = Color3.fromHex("152638"),
        interno = Color3.fromHex("1D3247"), linha = Color3.fromHex("2B4259"), texto = Color3.fromHex("EFF8FF"),
        fraco = Color3.fromHex("B1C4D6"), destaque = Color3.fromHex(par[1]), ativo = Color3.fromHex(par[2]),
        contraste = Color3.fromHex("081725"), falha = Color3.fromHex("FFD1BB"),
    }
end

local function avisar(mensagem, erro)
    if not aviso or not aviso.Parent or (not erro and not preferencias.notificacoes) then return end
    serial += 1
    local chamado = serial
    local atual = aviso
    atual.Text = mensagem
    atual.TextColor3 = if erro then cores().falha else cores().destaque
    atual.Visible = true
    task.delay(3.8, function()
        if chamado == serial and atual.Parent then atual.Visible = false end
    end)
end

local function solicitar(acao, valor, silencioso)
    if ocupado then
        if not silencioso then avisar("Aguarde a operação em andamento.", true) end
        return false, nil
    end
    ocupado = true
    local rede, ok, resposta = pcall(remoto.InvokeServer, remoto, acao, valor)
    ocupado = false
    if not rede then
        if not silencioso then avisar("O servidor não respondeu.", true) end
        return false, nil
    end
    if not silencioso then
        if type(resposta) == "string" then avisar(resposta, not ok)
        elseif ok then avisar("Alteração aplicada.")
        else avisar("A operação foi recusada.", true) end
    end
    return ok, resposta
end

local function alternar()
    if not janela then return end
    janela.Visible = not janela.Visible
    abrir.Visible = not janela.Visible
end

local function navegar(aba)
    preferencias.aba = aba
    atualizar()
end

local function atualizarHud()
    if hud then
        hud.Visible = preferencias.hud
        hud.Text = string.format("%s   •   %d FPS", tela:GetAttribute("Nome"), fps)
    end
end

local function preencher(chave, pagina, refazer)
    if chave == "Painel" then
        pagina.grupo("AMBIENTE")
        pagina.info(if Motor:IsStudio() then "Sessão de teste no Roblox Studio." else "Sessão de administração desta experiência.")
        pagina.info("Conta atual  ·  " .. jogador.DisplayName)
        pagina.grupo("ACESSO RÁPIDO")
        pagina.acao("Personagem", "Velocidade, salto e rotação", "Abrir", function() navegar("Jogador") end)
        pagina.acao("Destinos", "Ir a um marcador do mapa", "Abrir", function() navegar("Mapa") end)
        pagina.acao("Aparência", "Experimentar filtros locais", "Abrir", function() navegar("Iluminacao") end)
    elseif chave == "Jogador" then
        local ok, dados = solicitar("info", nil, true)
        if not refazer() then return end
        local p = ok and dados.personagem
        if not p then
            pagina.info("Personagem indisponível. Abra esta aba novamente após aparecer no mapa.")
            return
        end
        pagina.grupo("MOVIMENTO")
        pagina.numero("Velocidade ao andar", "Studs por segundo", p.velocidade, 8, 32, 2, function(n) return solicitar("velocidade", n) end)
        if p.usarForca then
            pagina.numero("Força do salto", "Modo de salto atual", p.forca, 25, 85, 5, function(n) return solicitar("forca", n) end)
        else
            pagina.numero("Altura do salto", "Studs", p.salto, 3, 14, 1, function(n) return solicitar("salto", n) end)
        end
        pagina.alternar("Rotação automática", "Vira na direção de movimento", p.rotacao, function(ligado)
            return solicitar("rotacao", ligado)
        end)
        pagina.acao("Restaurar movimento", "Recupera os valores anteriores", "Restaurar", function()
            if solicitar("restaurar") and refazer() then atualizar() end
        end)
    elseif chave == "Mapa" then
        local ok, dados = solicitar("info", nil, true)
        if not refazer() then return end
        pagina.grupo("DESTINOS DA EXPERIÊNCIA")
        if ok and #dados.destinos > 0 then
            for _, destino in ipairs(dados.destinos) do
                pagina.acao(destino, "Marcador definido pelo desenvolvedor", "Ir", function() solicitar("marcador", destino) end)
            end
        else
            pagina.info(if ok then "Nenhum destino configurado." else "Não foi possível consultar os destinos.")
        end
        pagina.grupo("POSIÇÃO DE TESTE")
        pagina.acao("Guardar posição", "Válida enquanto seu personagem estiver vivo", "Guardar", function() solicitar("registrar") end)
        pagina.acao("Voltar à posição", "Retorna ao último ponto guardado", "Voltar", function() solicitar("voltar") end)
    elseif chave == "Camera" then
        pagina.grupo("VISÃO DO JOGADOR")
        pagina.numero("Campo de visão", "Graus", visual.campoAtual(), 45, 100, 5, function(n)
            visual.campo = n
            visual.atualizar()
        end)
        pagina.alternar("Primeira pessoa", "Fixar câmera ao personagem", preferencias.primeira, function(ligado)
            preferencias.primeira = ligado
            visual.primeiraPessoa(ligado)
        end)
        pagina.acao("Restaurar câmera", "Volta às opções da experiência", "Restaurar", function()
            visual.restaurarCamera()
            preferencias.primeira = false
            atualizar()
        end)
    elseif chave == "Iluminacao" then
        pagina.grupo("FILTROS VISUAIS")
        for _, perfil in ipairs(Visuais.paletas) do
            pagina.acao(perfil, if visual.perfil == perfil then "Selecionado" else "Aplicar à sua câmera", "Aplicar", function()
                visual.perfil = perfil
                visual.atualizar()
                atualizar()
            end)
        end
        pagina.grupo("AJUSTES FINOS")
        pagina.alternar("Realçar brilho", "Suaviza áreas muito claras", visual.brilho, function(ligado)
            visual.brilho = ligado
            visual.atualizar()
        end)
        pagina.numero("Desfoque", "0 desativa o efeito", visual.desfoque, 0, 24, 2, function(n)
            visual.desfoque = n
            visual.atualizar()
        end)
        pagina.acao("Restaurar aparência", "Remove os efeitos do painel", "Restaurar", function()
            visual.perfil, visual.brilho, visual.desfoque = "Natural", false, 0
            visual.atualizar()
            atualizar()
        end)
    elseif chave == "Midia" then
        pagina.grupo("ÁUDIO LOCAL")
        local sons = midia.sons()
        if #sons == 0 then pagina.info("Adicione objetos Sound à pasta Sons para ativar a biblioteca.") end
        for _, som in ipairs(sons) do
            pagina.acao(som.Name, "Arquivo autorizado na experiência", "Tocar", function()
                if not midia.tocar(som) then avisar("Confira se o áudio tem um ID e está disponível.", true) end
            end)
        end
        pagina.numero("Volume", "0 a 100", midia.volume, 0, 100, 5, function(n) midia.volume = n; midia.ajustarSom() end)
        pagina.alternar("Repetir áudio", "Mantém a faixa em reprodução", midia.repetir, function(ligado)
            midia.repetir = ligado
            midia.ajustarSom()
        end)
        pagina.acao("Parar áudio", "Encerra a faixa atual", "Parar", midia.pararSom)
        pagina.grupo("GESTOS DO PERSONAGEM")
        local gestos = midia.gestos()
        if #gestos == 0 then pagina.info("Adicione objetos Animation à pasta Gestos para disponibilizar suas animações.") end
        for _, gesto in ipairs(gestos) do
            pagina.acao(gesto.Name, "Animação autorizada na experiência", "Executar", function()
                if not midia.animar(gesto) then avisar("Confira o ID, as permissões e o tipo do avatar.", true) end
            end)
        end
        pagina.acao("Parar gesto", "Encerra a animação atual", "Parar", midia.pararGesto)
    else
        pagina.grupo("APARÊNCIA DO PAINEL")
        for _, tema in ipairs({"Menta", "Azul", "Lavanda", "Âmbar"}) do
            pagina.acao(tema, if tema == preferencias.tema then "Tema atual" else "Alterar cor de destaque", "Aplicar", function()
                preferencias.tema = tema
                desenhar()
            end)
        end
        pagina.grupo("ATALHOS E INFORMAÇÕES")
        pagina.alternar("Atalho Shift direito", "Ocultar ou abrir o painel", preferencias.atalhos, function(ligado) preferencias.atalhos = ligado end)
        pagina.alternar("Medidor de FPS", "Mostra a taxa de quadros na tela", preferencias.hud, function(ligado)
            preferencias.hud = ligado
            atualizarHud()
        end)
        pagina.alternar("Notificações", "Exibe confirmações do painel", preferencias.notificacoes, function(ligado) preferencias.notificacoes = ligado end)
        pagina.info("Suas escolhas de interface ficam nesta sessão.")
    end
end

desenhar = function()
    local visivel = not janela or janela.Visible
    if interface then interface:Destroy() end
    local p = cores()
    local largura = tela.AbsoluteSize.X
    telaPequena = largura < 670
    local corpo = if telaPequena then 490 else 880
    local altura = 558
    interface = criar("Frame", tela, {
        Name = "Painel", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = false,
    })
    janela = criar("Frame", interface, {
        Name = "Janela", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(corpo, altura), BackgroundColor3 = p.fundo, Visible = visivel,
        ClipsDescendants = true,
    })
    C.cantos(janela, 19)
    C.borda(janela, p.linha)
    escala = criar("UIScale", janela, {})
    escala.Scale = math.max(0.05, math.min(1, (largura - 16) / corpo, (tela.AbsoluteSize.Y - 18) / altura))
    abrir = C.botao(interface, "SOFIA", p.destaque, p.contraste, alternar)
    abrir.Size, abrir.Position = UDim2.fromOffset(84, 42), UDim2.new(0, 18, 0.5, -21)
    abrir.Visible = not visivel
    hud = C.texto(interface, "", 14, p.destaque, true, Enum.TextXAlignment.Center)
    hud.AnchorPoint, hud.Position = Vector2.new(1, 0), UDim2.new(1, -16, 0, 13)
    hud.Size, hud.BackgroundColor3, hud.BackgroundTransparency = UDim2.fromOffset(212, 31), p.nave, 0.10
    C.cantos(hud)
    atualizarHud()

    local marca = criar("Frame", janela, {
        Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = p.destaque,
    })
    C.cantos(marca, 13)
    C.texto(marca, "S", 25, p.contraste, true, Enum.TextXAlignment.Center)
    local nome = C.texto(janela, tela:GetAttribute("Nome"), 23, p.texto, true)
    nome.Position, nome.Size = UDim2.fromOffset(72, 13), UDim2.fromOffset(240, 28)
    local credito = C.texto(janela, tela:GetAttribute("Credito"), 13, p.fraco, false)
    credito.Position, credito.Size = UDim2.fromOffset(73, 42), UDim2.fromOffset(230, 18)
    local ocultar = C.botao(janela, "Minimizar", p.interno, p.texto, alternar)
    ocultar.Position, ocultar.Size = UDim2.new(1, -104, 0, 18), UDim2.fromOffset(88, 36)
    local regua = criar("Frame", janela, {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 74), BackgroundColor3 = p.linha, BorderSizePixel = 0})
    regua.ZIndex = 2

    local lado = if telaPequena then 0 else 202
    local alto = if telaPequena then 129 else 77
    local nav = criar("ScrollingFrame", janela, {
        Name = "Abas", BackgroundColor3 = p.nave, BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 76),
        Size = if telaPequena then UDim2.new(1, 0, 0, 52) else UDim2.fromOffset(lado, altura - 76),
        CanvasSize = UDim2.fromOffset(0, 0), ScrollBarThickness = if telaPequena then 3 else 0,
        ScrollingDirection = if telaPequena then Enum.ScrollingDirection.X else Enum.ScrollingDirection.Y,
        AutomaticCanvasSize = if telaPequena then Enum.AutomaticSize.X else Enum.AutomaticSize.Y,
        ScrollBarImageColor3 = p.destaque,
    })
    criar("UIPadding", nav, {PaddingTop = UDim.new(0, if telaPequena then 6 else 15), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)})
    criar("UIListLayout", nav, {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = if telaPequena then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical})
    local abinhas = {}
    for i, aba in ipairs(paginas) do
        local botao = C.botao(nav, aba[2], p.nave, p.fraco, function() navegar(aba[1]) end)
        botao.LayoutOrder = i
        botao.Size = UDim2.fromOffset(if telaPequena then 120 else 176, if telaPequena then 35 else 42)
        abinhas[aba[1]] = botao
    end

    local area = criar("Frame", janela, {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(lado + 15, alto + 10),
        Size = UDim2.new(1, -lado - 29, 1, -alto - 24),
    })
    local titulo = C.texto(area, "", 23, p.texto, true)
    titulo.Size = UDim2.new(1, 0, 0, 34)
    local descricao = C.texto(area, "", 13, p.fraco, false)
    descricao.Position, descricao.Size = UDim2.fromOffset(0, 32), UDim2.new(1, 0, 0, 22)
    local pesquisa = C.campo(area, "Buscar controles nesta aba…", "", p)
    pesquisa.Position, pesquisa.Size = UDim2.fromOffset(0, 64), UDim2.new(1, 0, 0, 35)
    pesquisa.TextXAlignment = Enum.TextXAlignment.Left
    local rolagem = criar("ScrollingFrame", area, {
        BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 110),
        Size = UDim2.new(1, 0, 1, -112), ScrollBarThickness = 4, ScrollBarImageColor3 = p.destaque,
        CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    })
    aviso = C.texto(janela, "", 13, p.texto, true, Enum.TextXAlignment.Center)
    aviso.Size = UDim2.new(1, -lado - 27, 0, 32)
    aviso.AnchorPoint, aviso.Position = Vector2.new(1, 1), UDim2.new(1, -13, 1, -10)
    aviso.BackgroundColor3, aviso.BackgroundTransparency = p.nave, 0.02
    aviso.Visible, aviso.ZIndex = false, 4
    C.cantos(aviso)

    local linhas = {}
    local revisao = 0
    local function filtrar()
        local termo = C.normalizar(pesquisa.Text)
        local numero = 0
        local vazio = rolagem:FindFirstChild("SemResultados")
        for faixa, chave in pairs(linhas) do
            faixa.Visible = termo == "" or (chave ~= "" and chave:find(termo, 1, true) ~= nil)
            if faixa.Visible and chave ~= "" then numero += 1 end
        end
        if vazio then vazio.Visible = termo ~= "" and numero == 0 end
    end
    pesquisa:GetPropertyChangedSignal("Text"):Connect(filtrar)

    atualizar = function()
        revisao += 1
        local id = revisao
        local selecionada = preferencias.aba
        for _, aba in ipairs(paginas) do
            local ativa = selecionada == aba[1]
            local botao = abinhas[aba[1]]
            botao.BackgroundColor3 = if ativa then p.ativo else p.nave
            botao.TextColor3 = if ativa then p.destaque else p.fraco
            if ativa then titulo.Text, descricao.Text = aba[2], aba[3] end
        end
        linhas = {}
        rolagem:ClearAllChildren()
        rolagem.CanvasPosition = Vector2.zero
        pesquisa.Text = ""
        criar("UIListLayout", rolagem, {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7)})
        local vazio = C.texto(rolagem, "Nenhum controle encontrado.", 14, p.fraco, false)
        vazio.Name, vazio.Visible, vazio.Size = "SemResultados", false, UDim2.new(1, -8, 0, 40)
        local pagina = C.pagina(rolagem, p, function(faixa, chave) linhas[faixa] = chave end, avisar)
        preencher(selecionada, pagina, function() return revisao == id and rolagem.Parent ~= nil end)
        if revisao == id and rolagem.Parent then filtrar() end
    end
    atualizar()
end

desenhar()
table.insert(conexoes, tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    local viewport = tela.AbsoluteSize
    if (viewport.X < 670) ~= telaPequena then
        desenhar()
    else
        escala.Scale = math.max(0.05, math.min(1, (viewport.X-16) / (if telaPequena then 490 else 880), (viewport.Y-18) / 558))
    end
end))
table.insert(conexoes, Entrada.InputBegan:Connect(function(evento, consumido)
    if preferencias.atalhos and not consumido and evento.KeyCode == Enum.KeyCode.RightShift then alternar() end
end))
table.insert(conexoes, jogador.CharacterAdded:Connect(function(personagem)
    if not personagem:WaitForChild("Humanoid", 8) then return end
    if preferencias.aba == "Jogador" or preferencias.aba == "Mapa" then atualizar() end
end))
table.insert(conexoes, Motor.RenderStepped:Connect(function(delta)
    tempoTotal += delta
    quadros += 1
    if tempoTotal < 1 then return end
    fps = math.round(quadros / tempoTotal)
    tempoTotal, quadros = 0, 0
    if preferencias.hud then atualizarHud() end
end))
tela.Destroying:Connect(function()
    for _, conexao in ipairs(conexoes) do conexao:Disconnect() end
    visual.encerrar()
    midia.encerrar()
end)
