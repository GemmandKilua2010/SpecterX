--!strict

-- Runtime keybind data belongs to the toggle, not to interface settings.
local HttpService = game:GetService("HttpService")
local Hub = ... :: any
local PATH = "Core/Library/Toggle/keybinds.json"
local LEGACY_PATH = "Library/Toggle/keybinds.json"

local values: {[string]: string} = {}
local validKeys: {[string]: string} = {none = "None"}
for _, key in ipairs(Enum.KeyCode:GetEnumItems()) do
    if key ~= Enum.KeyCode.Unknown then validKeys[key.Name:lower()] = key.Name end
end

local function read(path: string): {[string]: any}?
    if not Hub:FileExists(path) then return nil end
    local source = Hub:ReadFile(path)
    if type(source) ~= "string" then return nil end
    local ok, decoded = pcall(HttpService.JSONDecode, HttpService, source)
    return if ok and type(decoded) == "table" then decoded else nil
end

local function import(data: {[string]: any}): ()
    for id, key in pairs(data) do
        if type(id) == "string" and id ~= "" and type(key) == "string" and values[id] == nil then
            values[id] = validKeys[key:lower()]
        end
    end
end

local function save(): boolean
    local ok, encoded = pcall(HttpService.JSONEncode, HttpService, values)
    return ok and Hub:CreateFile(PATH, encoded) == true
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
    local normalized = validKeys[key:lower()]
    if not normalized then return false end
    values[id] = normalized
    return save()
end

function Store:ImportLegacy(data: {[string]: any}): boolean
    import(data)
    return save()
end

return Store
