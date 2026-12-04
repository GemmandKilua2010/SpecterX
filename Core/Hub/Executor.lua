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

return Executor
