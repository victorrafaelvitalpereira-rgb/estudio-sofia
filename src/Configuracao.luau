-- Configurações do servidor. Use IDs numéricos de contas autorizadas.
return {
    Nome = "Estúdio Sofia",
    Credito = "Sofia Távora",
    LiberarTestadoresDoStudio = true,
    LiberarDonoIndividual = true,
    Administradores = {
        -- [12345678] = true,
    } :: {[number]: boolean},
    PastaDestinos = "SofiaDestinos",
    PastaBiblioteca = "SofiaBiblioteca",
    DistanciaVerticalDoDestino = 4,
}
