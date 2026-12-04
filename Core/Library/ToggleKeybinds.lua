--!strict

-- Runtime keybind data belongs to the toggle, not to interface settings.
local Storage, Keybinds = ...
local PATH = "Core/Library/Toggle/keybinds.json"
local LEGACY_PATH = "Library/Toggle/keybinds.json"

local values: {[string]: string} = {}
local function normalize(key: string): string?
    if key:lower() == "none" then return "None" end
    local spec = Keybinds.Parse(key, true)
    return spec and spec.Name or nil
end

local function read(path: string): {[string]: any}?
    return Storage.Read(path)
end

local function import(data: {[string]: any}): ()
    for id, key in pairs(data) do
        if type(id) == "string" and id ~= "" and type(key) == "string" and values[id] == nil then
            local normalized = normalize(key)
            if normalized then values[id] = normalized end
        end
    end
end

local function save(): boolean
    return Storage.Write(PATH, values)
end

local existing = read(PATH)
if not existing then existing = read(LEGACY_PATH) end
if existing then
    import(existing)
else
    task.defer(save)
end

local Store = {}

function Store:Get(id: string): string?
    return values[id]
end

function Store:Set(id: string, key: string): boolean
    if id == "" or type(key) ~= "string" then return false end
    local normalized = normalize(key)
    if not normalized then return false end
    values[id] = normalized
    return save()
end

function Store:ImportLegacy(data: {[string]: any}): boolean
    import(data)
    return save()
end

return Store
