--!strict

type GameEntry = {Name: string, Places: {number}, Loadstring: string}
local Games: {[number]: GameEntry} = {
    [4777817887] = {
        Name = "Blade Ball",
        Places = {
            13772394625
        },
        Loadstring = "none"
    },

    [994732206] = {
        Name = "Blox Fruits",
        Places = {
            2753915549,
            4442272183,
            7449423635
        },
        Loadstring = "none"
    },

    [1686885941] = {
        Name = "Brookhaven",
        Places = {
            4924922222
        },
        Loadstring = "none"
    },

    [66654135] = {
        Name = "Murder Mystery 2",
        Places = {
            142823291
        },
        Loadstring = "none"
    }
}

return Games
