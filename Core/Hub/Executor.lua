--!strict

-- Executor-only globals are isolated here so the hub and UI can keep pure environments.
local environment = getfenv() :: {[string]: any}

local function getExecutorEnvironment(): {[string]: any}?
    local getGlobalEnvironment = environment.getgenv
    if type(getGlobalEnvironment) ~= "function" then return nil end
    local ok, result = pcall(getGlobalEnvironment)
    return if ok and type(result) == "table" then result else nil
end

local globalEnvironment = getExecutorEnvironment()
local Executor = {}
local sharedStates: {[string]: {[string]: any}} = {}

function Executor.Get(name: string): any
    local value = environment[name]
    if value ~= nil then return value end
    return if globalEnvironment then globalEnvironment[name] else nil
end

function Executor.Environments(): {{[string]: any}}
    local result = {environment}
    if globalEnvironment and globalEnvironment ~= environment then
        table.insert(result, globalEnvironment)
    end
    return result
end

function Executor.SharedState(title: string, gameName: string?): {[string]: any}
    local cached = sharedStates[title]
    if cached and (not gameName or type(cached.Shared) == "table" and type(cached.Shared[gameName]) == "table") then
        return cached
    end

    local state = cached or shared[title]
    if type(state) ~= "table" then
        state = _G[title]
        if type(state) ~= "table" then
            state = nil
            for _, scope in ipairs(Executor.Environments()) do
                if type(scope[title]) == "table" then
                    state = scope[title]
                    break
                end
            end
        end
        if type(state) ~= "table" then state = {} end
    end

    local public = state.Shared
    if type(public) ~= "table" then
        public = {}
        state.Shared = public
    end
    if gameName and gameName ~= "" then
        local gameState = public[gameName]
        if type(gameState) ~= "table" then
            gameState = state[gameName]
            if type(gameState) ~= "table" then gameState = {} end
        end
        public[gameName] = gameState
        state[gameName] = gameState
    end

    shared[title] = state
    _G[title] = state
    for _, scope in ipairs(Executor.Environments()) do
        pcall(function() scope[title] = state end)
    end
    sharedStates[title] = state
    return state
end

function Executor.ResetGameState(title: string, gameName: string): ()
    local state = sharedStates[title] or shared[title]
    if type(state) ~= "table" then return end

    local public = state.Shared
    if type(public) ~= "table" then
        public = {}
        state.Shared = public
    end

    local seen: {[any]: boolean} = {[state] = true, [public] = true}
    for _, key in ipairs({"State", "Runtime", "API"}) do
        local protected = state[key]
        if type(protected) == "table" then seen[protected] = true end
    end
    for name, otherGame in pairs(public) do
        if name ~= gameName and type(otherGame) == "table" then seen[otherGame] = true end
    end

    local function disconnect(value: any)
        if typeof(value) == "RBXScriptConnection" then
            pcall(value.Disconnect, value)
        elseif type(value) == "table" and not seen[value] then
            seen[value] = true
            if value ~= state[gameName] and value ~= public[gameName]
                and value.Connected == true and type(value.Disconnect) == "function" then
                pcall(value.Disconnect, value)
            end
            for _, child in pairs(value) do disconnect(child) end
        end
    end

    local direct = state[gameName]
    local nested = public[gameName]
    if type(direct) == "table" and not seen[direct] then disconnect(direct); table.clear(direct) end
    if type(nested) == "table" and not seen[nested] then disconnect(nested); table.clear(nested) end

    local fresh = {}
    state[gameName] = fresh
    public[gameName] = fresh
end

return Executor
