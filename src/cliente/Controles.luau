local Controles = {}

function Controles.criar(classe, pai, props)
    local obj = Instance.new(classe)
    for chave, valor in pairs(props) do obj[chave] = valor end
    obj.Parent = pai
    return obj
end

local criar = Controles.criar

function Controles.cantos(obj, raio)
    criar("UICorner", obj, {CornerRadius = UDim.new(0, raio or 9)})
end

function Controles.borda(obj, cor, transparencia)
    criar("UIStroke", obj, {Color = cor, Transparency = transparencia or 0})
end

function Controles.texto(pai, texto, tamanho, cor, negrito, alinhamento)
    return criar("TextLabel", pai, {
        Text = texto, TextSize = tamanho, TextColor3 = cor, BackgroundTransparency = 1,
        Font = if negrito then Enum.Font.GothamBold else Enum.Font.Gotham,
        TextXAlignment = alinhamento or Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.fromScale(1, 1),
    })
end

function Controles.botao(pai, texto, fundo, cor, acao)
    local botao = criar("TextButton", pai, {
        Text = texto, TextSize = 14, TextColor3 = cor, BackgroundColor3 = fundo,
        AutoButtonColor = true, Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    Controles.cantos(botao)
    botao.Activated:Connect(acao)
    return botao
end

function Controles.campo(pai, nome, valor, cores)
    local campo = criar("TextBox", pai, {
        Text = valor, PlaceholderText = nome, PlaceholderColor3 = cores.fraco, TextColor3 = cores.texto,
        TextSize = 14, Font = Enum.Font.Gotham, BackgroundColor3 = cores.interno,
        ClearTextOnFocus = false, ClipsDescendants = true,
    })
    Controles.cantos(campo)
    Controles.borda(campo, cores.linha)
    criar("UIPadding", campo, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})
    return campo
end

local equivalencias = {
    ["á"]="a", ["à"]="a", ["ã"]="a", ["â"]="a", ["Á"]="a", ["À"]="a", ["Ã"]="a", ["Â"]="a",
    ["é"]="e", ["ê"]="e", ["É"]="e", ["Ê"]="e", ["í"]="i", ["Í"]="i",
    ["ó"]="o", ["ô"]="o", ["õ"]="o", ["Ó"]="o", ["Ô"]="o", ["Õ"]="o",
    ["ú"]="u", ["ü"]="u", ["Ú"]="u", ["Ü"]="u", ["ç"]="c", ["Ç"]="c",
}
function Controles.normalizar(texto: string): string
    texto = texto:lower()
    for letra, normal in pairs(equivalencias) do texto = texto:gsub(letra, normal) end
    return (texto:match("^%s*(.-)%s*$") or "")
end

function Controles.pagina(pai, cores, registrar, avisar)
    local pagina, ordem = {}, 0

    local function linha(nome, altura)
        ordem += 1
        local obj = criar("Frame", pai, {
            LayoutOrder = ordem, BackgroundColor3 = cores.cartao, Size = UDim2.new(1, -8, 0, altura),
        })
        Controles.cantos(obj, 11)
        registrar(obj, Controles.normalizar(nome))
        return obj
    end

    function pagina.grupo(titulo)
        local faixa = linha("", 32)
        faixa.BackgroundTransparency = 1
        Controles.texto(faixa, titulo, 13, cores.destaque, true)
    end

    function pagina.info(texto)
        local faixa = linha(texto, 53)
        local label = Controles.texto(faixa, texto, 14, cores.fraco, false)
        label.Position = UDim2.fromOffset(12, 0)
        label.Size = UDim2.new(1, -24, 1, 0)
        label.TextWrapped = true
        label.TextTruncate = Enum.TextTruncate.None
    end

    function pagina.acao(nome, detalhe, legenda, acao)
        local faixa = linha(nome .. " " .. detalhe, 64)
        local label = Controles.texto(faixa, nome, 15, cores.texto, true)
        label.Position, label.Size = UDim2.fromOffset(13, 8), UDim2.new(1, -126, 0, 24)
        local sub = Controles.texto(faixa, detalhe, 12, cores.fraco, false)
        sub.Position, sub.Size = UDim2.fromOffset(13, 33), UDim2.new(1, -126, 0, 21)
        local botao = Controles.botao(faixa, legenda, cores.interno, cores.texto, acao)
        botao.Position, botao.Size = UDim2.new(1, -100, 0, 14), UDim2.fromOffset(87, 36)
    end

    function pagina.alternar(nome, detalhe, inicial, acao)
        local ligado = inicial
        local faixa = linha(nome .. " " .. detalhe, 64)
        local label = Controles.texto(faixa, nome, 15, cores.texto, true)
        label.Position, label.Size = UDim2.fromOffset(13, 8), UDim2.new(1, -110, 0, 24)
        local sub = Controles.texto(faixa, detalhe, 12, cores.fraco, false)
        sub.Position, sub.Size = UDim2.fromOffset(13, 33), UDim2.new(1, -110, 0, 21)
        local botao
        local function atualizar()
            botao.Text = if ligado then "Ligado" else "Desligado"
            botao.BackgroundColor3 = if ligado then cores.destaque else cores.interno
            botao.TextColor3 = if ligado then cores.contraste else cores.fraco
        end
        botao = Controles.botao(faixa, "", cores.interno, cores.texto, function()
            if acao(not ligado) ~= false then ligado = not ligado end
            atualizar()
        end)
        botao.Position, botao.Size = UDim2.new(1, -96, 0, 14), UDim2.fromOffset(83, 36)
        atualizar()
    end

    function pagina.numero(nome, detalhe, inicial, minimo, maximo, passo, acao)
        local faixa = linha(nome .. " " .. detalhe, 85)
        local label = Controles.texto(faixa, nome, 15, cores.texto, true)
        label.Position, label.Size = UDim2.fromOffset(13, 6), UDim2.new(1, -26, 0, 25)
        local sub = Controles.texto(faixa, detalhe, 12, cores.fraco, false)
        sub.Position, sub.Size = UDim2.new(0, 149, 0, 40), UDim2.new(1, -162, 0, 34)
        local valor = math.round(inicial)
        local campo = Controles.campo(faixa, "", tostring(valor), cores)
        campo.Position, campo.Size = UDim2.fromOffset(51, 40), UDim2.fromOffset(50, 34)
        local function mudar(proximo)
            if not proximo or proximo < minimo or proximo > maximo or proximo % 1 ~= 0 then
                avisar("Informe um inteiro de " .. minimo .. " a " .. maximo .. ".", true)
            elseif proximo ~= valor and acao(proximo) ~= false then
                valor = proximo
            end
            campo.Text = tostring(valor)
        end
        campo.FocusLost:Connect(function() mudar(tonumber(campo.Text)) end)
        local menos = Controles.botao(faixa, "−", cores.interno, cores.texto,
            function() mudar(math.clamp(valor - passo, minimo, maximo)) end)
        local mais = Controles.botao(faixa, "+", cores.interno, cores.texto,
            function() mudar(math.clamp(valor + passo, minimo, maximo)) end)
        menos.Position, menos.Size = UDim2.fromOffset(13, 40), UDim2.fromOffset(32, 34)
        mais.Position, mais.Size = UDim2.fromOffset(107, 40), UDim2.fromOffset(32, 34)
    end

    return pagina
end

return Controles
