local Replicado = game:GetService("ReplicatedStorage")
local Som = game:GetService("SoundService")
local Biblioteca = {}

function Biblioteca.nova(jogador, pasta)
    local estado = {volume = 45, repetir = false, som = nil, gesto = nil}
    local function listar(nome, classe)
        local raiz = Replicado:FindFirstChild(pasta)
        local colecao = raiz and raiz:FindFirstChild(nome)
        local itens = {}
        if not colecao or not colecao:IsA("Folder") then return itens end
        for _, item in ipairs(colecao:GetChildren()) do
            if item:IsA(classe) then table.insert(itens, item) end
        end
        table.sort(itens, function(a, b) return a.Name < b.Name end)
        return itens
    end
    function estado.sons()
        return listar("Sons", "Sound")
    end

    function estado.gestos()
        return listar("Gestos", "Animation")
    end

    function estado.pararSom()
        if estado.som then estado.som:Destroy() end
        estado.som = nil
    end

    function estado.ajustarSom()
        if not estado.som then return end
        estado.som.Volume = estado.volume / 100
        estado.som.Looped = estado.repetir
    end

    function estado.tocar(item)
        if not table.find(estado.sons(), item) or item.SoundId == "" then return false end
        estado.pararSom()
        local som = item:Clone()
        som.Parent = Som
        estado.som = som
        estado.ajustarSom()
        som.Ended:Once(function()
            if estado.som == som then estado.pararSom() end
        end)
        som:Play()
        return true
    end

    function estado.pararGesto()
        if not estado.gesto then return end
        estado.gesto:Stop(0)
        estado.gesto:Destroy()
        estado.gesto = nil
    end

    function estado.animar(item)
        if not table.find(estado.gestos(), item) or item.AnimationId == "" then return false end
        local personagem = jogador.Character
        local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
        local animador = humanoide and humanoide:FindFirstChildOfClass("Animator")
        if not animador or humanoide.Health <= 0 then return false end
        local ok, gesto = pcall(animador.LoadAnimation, animador, item)
        if not ok then return false end
        estado.pararGesto()
        estado.gesto = gesto
        gesto:Play()
        return true
    end

    local renascer = jogador.CharacterRemoving:Connect(estado.pararGesto)
    function estado.encerrar()
        renascer:Disconnect()
        estado.pararSom()
        estado.pararGesto()
    end
    return estado
end

return Biblioteca
