local Visuais = {}
local jogadores = game:GetService("Players")
local jogador = jogadores.LocalPlayer

local paletas = {
    Natural = {0, 0, 0, Color3.new(1, 1, 1)},
    Cinema = {-0.05, 0.15, -0.20, Color3.fromRGB(220, 232, 255)},
    Quente = {0.04, 0.07, 0.12, Color3.fromRGB(255, 230, 197)},
    Fria = {0, 0.10, -0.10, Color3.fromRGB(200, 229, 255)},
    ["Preto e branco"] = {0, 0.13, -1, Color3.new(1, 1, 1)},
}
Visuais.paletas = table.freeze({"Natural", "Cinema", "Quente", "Fria", "Preto e branco"})

function Visuais.novo()
    local estado = {campo = nil, perfil = "Natural", desfoque = 0, brilho = false}
    local modoOriginal, modoAplicado = jogador.CameraMode, nil
    local camera, campoOriginal, aplicado, cor, blur, bloom

    local function limparCamera()
        if camera and aplicado and camera.FieldOfView == aplicado then
            camera.FieldOfView = campoOriginal
        end
        if cor then cor:Destroy() end
        if blur then blur:Destroy() end
        if bloom then bloom:Destroy() end
        camera, campoOriginal, aplicado, cor, blur, bloom = nil, nil, nil, nil, nil, nil
    end

    function estado.atualizar()
        if camera ~= workspace.CurrentCamera then limparCamera() end
        camera = workspace.CurrentCamera
        if not camera then return end
        if estado.campo then
            if not aplicado then campoOriginal = camera.FieldOfView end
            camera.FieldOfView = estado.campo
            aplicado = estado.campo
        elseif aplicado then
            if camera.FieldOfView == aplicado then camera.FieldOfView = campoOriginal end
            campoOriginal, aplicado = nil, nil
        end
        if not cor then
            cor = Instance.new("ColorCorrectionEffect")
            cor.Name = "SofiaCor"
            cor.Parent = camera
            blur = Instance.new("BlurEffect")
            blur.Name = "SofiaDesfoque"
            blur.Parent = camera
            bloom = Instance.new("BloomEffect")
            bloom.Name = "SofiaBrilho"
            bloom.Intensity = 0.35
            bloom.Threshold = 1.2
            bloom.Parent = camera
        end
        local dados = paletas[estado.perfil]
        cor.Brightness, cor.Contrast, cor.Saturation, cor.TintColor = table.unpack(dados)
        cor.Enabled = estado.perfil ~= "Natural"
        blur.Size, blur.Enabled = estado.desfoque, estado.desfoque > 0
        bloom.Enabled = estado.brilho
    end

    function estado.campoAtual()
        return estado.campo or (workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView) or 70
    end

    function estado.primeiraPessoa(ligado)
        if ligado then
            if not modoAplicado then modoOriginal = jogador.CameraMode end
            modoAplicado = Enum.CameraMode.LockFirstPerson
            jogador.CameraMode = modoAplicado
        elseif modoAplicado then
            if jogador.CameraMode == modoAplicado then jogador.CameraMode = modoOriginal end
            modoAplicado = nil
        end
    end

    function estado.restaurarCamera()
        estado.campo = nil
        estado.primeiraPessoa(false)
        estado.atualizar()
    end

    local conexao = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(estado.atualizar)

    function estado.encerrar()
        conexao:Disconnect()
        estado.primeiraPessoa(false)
        limparCamera()
    end

    return estado
end

return Visuais
