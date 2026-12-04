--!strict

type Member = {Name: string, Groups: {[string]: boolean}}
local Whitelist: {[number]: Member} = {
    [11611395829] = {
        Name = "Specter",
        Groups = {
            ["Owner"] = true,
            ["Member"] = true
        }
    }
}

return Whitelist
