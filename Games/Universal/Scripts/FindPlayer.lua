--!strict

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local Module = {}

function Module.FindPlayerByName(Query: string): Player?
	if Query == "" then return nil end
	Query = Query:lower()

	local Match: Player?
	for _, Target in Players:GetPlayers() do
		if Target == player then continue end
		local Name, Display = Target.Name:lower(), Target.DisplayName:lower()

		if Name == Query or Display == Query then return Target end
		if not Match and (Name:find(Query, 1, true) or Display:find(Query, 1, true)) then
			Match = Target
		end
	end
	return Match
end

return Module
