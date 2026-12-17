--!strict

local Translation: {[string]: {[string]: string}} = {
    BR = {
        ["Main"] = "Principal",
        ["Information"] = "Informações",
        ["Environment"] = "Ambiente",
        ["Hello, <b>{Name}</b>!"] = "Olá, <b>{Name}</b>!",
        ["All updates are available on Discord."] = "Todas as atualizações estão disponíveis no Discord.",
        ["Executor: <b>{Executor}</b>"] = "Executor: <b>{Executor}</b>",
        ["Executor: <b>Unknown</b>"] = "Executor: <b>Desconhecido</b>",
        ["Players online: <b>{Count}/{Max}</b>"] = "Jogadores online: <b>{Count}/{Max}</b>",
        ["{Title} initialized"] = "{Title} inicializado",
    },
    US = {
        ["Main"] = "Main",
        ["Information"] = "Information",
        ["Environment"] = "Environment",
        ["Hello, <b>{Name}</b>!"] = "Hello, <b>{Name}</b>!",
        ["All updates are available on Discord."] = "All updates are available on Discord.",
        ["Executor: <b>{Executor}</b>"] = "Executor: <b>{Executor}</b>",
        ["Executor: <b>Unknown</b>"] = "Executor: <b>Unknown</b>",
        ["Players online: <b>{Count}/{Max}</b>"] = "Players online: <b>{Count}/{Max}</b>",
        ["{Title} initialized"] = "{Title} initialized",
    },
    ES = {
        ["Main"] = "Principal",
        ["Information"] = "Información",
        ["Environment"] = "Entorno",
        ["Hello, <b>{Name}</b>!"] = "¡Hola, <b>{Name}</b>!",
        ["All updates are available on Discord."] = "Todas las actualizaciones están disponibles en Discord.",
        ["Executor: <b>{Executor}</b>"] = "Ejecutor: <b>{Executor}</b>",
        ["Executor: <b>Unknown</b>"] = "Ejecutor: <b>Desconocido</b>",
        ["Players online: <b>{Count}/{Max}</b>"] = "Jugadores en línea: <b>{Count}/{Max}</b>",
        ["{Title} initialized"] = "{Title} inicializado",
    },
}

return Translation
