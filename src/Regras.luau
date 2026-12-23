--!strict
local Regras = {}
local limites = {
    velocidade = {8, 32},
    salto = {3, 14},
    forca = {25, 85},
}
local comandos = table.freeze({
    info = true, velocidade = true, salto = true, forca = true, rotacao = true,
    marcador = true, registrar = true, voltar = true, restaurar = true,
})
local permitidos = {
    info = true, registrar = true, voltar = true, restaurar = true,
}

function Regras.autorizado(userId: number, noStudio: boolean, liberarStudio: boolean, dono: number?, ids: {[number]: boolean}): boolean
    return (noStudio and liberarStudio) or (dono == userId and userId > 0) or ids[userId] == true
end

function Regras.numero(valor: any, minimo: number, maximo: number): boolean
    return type(valor) == "number" and valor >= minimo and valor <= maximo and valor % 1 == 0
end

function Regras.nome(valor: any): boolean
    return type(valor) == "string" and #valor <= 80 and string.find(valor, "%S") ~= nil
        and string.find(valor, "%c") == nil and utf8.len(valor) ~= nil
end

function Regras.validar(comando: any, valor: any): boolean
    if type(comando) ~= "string" or #comando > 24 or not (comandos :: any)[comando] then return false end
    local intervalo = (limites :: any)[comando]
    if intervalo then return Regras.numero(valor, intervalo[1], intervalo[2]) end
    if comando == "rotacao" then return type(valor) == "boolean" end
    if comando == "marcador" then return Regras.nome(valor) end
    return (permitidos :: any)[comando] and valor == nil
end

function Regras.limitador(capacidade: number, porSegundo: number)
    local creditos: number = capacidade
    local anterior: number? = nil
    return function(agora: number): boolean
        local marco = anterior or agora
        creditos = math.min(capacidade, creditos + math.max(0, agora - marco) * porSegundo)
        anterior = math.max(agora, marco)
        if creditos < 1 then return false end
        creditos -= 1
        return true
    end
end
return table.freeze(Regras)
