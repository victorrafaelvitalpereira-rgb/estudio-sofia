-- Instale este Script com seus filhos em ServerScriptService.
local Players = game:GetService("Players")
local Replicado = game:GetService("ReplicatedStorage")
local Execucao = game:GetService("RunService")
local Regras = require(script.Regras)
local Config = require(script.Configuracao)

local function autorizado(jogador)
    local dono
    if Config.LiberarDonoIndividual and game.CreatorType == Enum.CreatorType.User then
        dono = game.CreatorId
    end
    return Regras.autorizado(jogador.UserId, Execucao:IsStudio(), Config.LiberarTestadoresDoStudio, dono, Config.Administradores)
end

local nomeRemoto = "EstudioSofia_Operacoes"
if Replicado:FindFirstChild(nomeRemoto) then
    warn("Estúdio Sofia já está instalado. Confira se há duas cópias no servidor.")
    return
end
local remoto = Instance.new("RemoteFunction")
remoto.Name = nomeRemoto
local sessoes = {}
local campos = {velocidade = "WalkSpeed", salto = "JumpHeight", forca = "JumpPower", rotacao = "AutoRotate"}

local function personagem(jogador)
    local modelo = jogador.Character
    local humanoide = modelo and modelo:FindFirstChildOfClass("Humanoid")
    if not humanoide or humanoide.Health <= 0 or not modelo:IsDescendantOf(workspace) then return nil, nil end
    return modelo, humanoide
end

local function obterSessao(jogador)
    local sessao = sessoes[jogador]
    if not sessao then
        sessao = {usarCredito = Regras.limitador(8, 4), originais = {}, definidos = {}}
        sessoes[jogador] = sessao
    end
    return sessao
end

local function destinos()
    local porNome, nomes = {}, {}
    local pasta = workspace:FindFirstChild(Config.PastaDestinos)
    if not pasta or not pasta:IsA("Folder") then return porNome, nomes end
    for _, parte in ipairs(pasta:GetChildren()) do
        if parte:IsA("BasePart") and parte.Anchored and not porNome[parte.Name] and Regras.nome(parte.Name) then
            porNome[parte.Name] = parte
            table.insert(nomes, parte.Name)
        end
    end
    table.sort(nomes)
    for i = #nomes, 25, -1 do
        porNome[nomes[i]] = nil
        table.remove(nomes, i)
    end
    return porNome, nomes
end

local function estadoDoPersonagem(humanoide)
    if not humanoide then return nil end
    return {
        velocidade = humanoide.WalkSpeed, salto = humanoide.JumpHeight, forca = humanoide.JumpPower,
        rotacao = humanoide.AutoRotate, usarForca = humanoide.UseJumpPower,
    }
end

remoto.OnServerInvoke = function(jogador, comando, valor)
    if not autorizado(jogador) then return false, "Seu usuário não tem acesso ao painel." end
    local sessao = obterSessao(jogador)
    if not sessao.usarCredito(os.clock()) then return false, "Aguarde um momento e tente novamente." end
    if not Regras.validar(comando, valor) then return false, "Opção ou valor inválido." end
    local modelo, humanoide = personagem(jogador)
    if comando == "info" then
        local _, nomes = destinos()
        return true, {destinos = nomes, personagem = estadoDoPersonagem(humanoide), ponto = sessao.modelo == modelo and sessao.ponto ~= nil}
    end
    if not modelo or not humanoide then return false, "Aguarde seu personagem aparecer." end
    if sessao.modelo ~= modelo or sessao.humanoide ~= humanoide then
        sessao.modelo, sessao.humanoide = modelo, humanoide
        sessao.originais, sessao.definidos, sessao.ponto = {}, {}, nil
    end
    if comando == "marcador" then
        local pontos = destinos()
        local parte = pontos[valor]
        if not parte then return false, "Esse destino não está mais disponível." end
        modelo:PivotTo(parte.CFrame + Vector3.new(0, Config.DistanciaVerticalDoDestino, 0))
        return true, "Você foi para " .. parte.Name .. "."
    end
    if comando == "registrar" then
        sessao.ponto = modelo:GetPivot()
        return true, "Posição guardada para esta vida."
    end
    if comando == "voltar" then
        if not sessao.ponto then return false, "Guarde uma posição primeiro." end
        modelo:PivotTo(sessao.ponto)
        return true, "Você voltou à posição guardada."
    end
    if comando == "restaurar" then
        for propriedade, original in pairs(sessao.originais) do
            if humanoide[propriedade] == sessao.definidos[propriedade] then
                humanoide[propriedade] = original
            end
        end
        sessao.originais, sessao.definidos = {}, {}
        return true, estadoDoPersonagem(humanoide)
    end
    if (comando == "salto" and humanoide.UseJumpPower) or (comando == "forca" and not humanoide.UseJumpPower) then
        return false, "O personagem usa outro modo de salto. Reabra a aba para atualizar."
    end
    local propriedade = campos[comando]
    if sessao.originais[propriedade] == nil then sessao.originais[propriedade] = humanoide[propriedade] end
    humanoide[propriedade] = valor
    sessao.definidos[propriedade] = valor
    return true, estadoDoPersonagem(humanoide)
end

remoto.Parent = Replicado

local function instalar(jogador)
    if not autorizado(jogador) then return end
    local playerGui = jogador:WaitForChild("PlayerGui", 15)
    if not playerGui or jogador.Parent ~= Players or playerGui:FindFirstChild("EstudioSofia") then return end
    local tela = Instance.new("ScreenGui")
    tela.Name = "EstudioSofia"
    tela.ResetOnSpawn = false
    tela.DisplayOrder = 30
    tela.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    tela:SetAttribute("Nome", Config.Nome)
    tela:SetAttribute("Credito", Config.Credito)
    tela:SetAttribute("Biblioteca", Config.PastaBiblioteca)
    script.cliente:Clone().Parent = tela
    tela.Parent = playerGui
end

Players.PlayerAdded:Connect(instalar)
Players.PlayerRemoving:Connect(function(jogador) sessoes[jogador] = nil end)
for _, jogador in ipairs(Players:GetPlayers()) do task.spawn(instalar, jogador) end
