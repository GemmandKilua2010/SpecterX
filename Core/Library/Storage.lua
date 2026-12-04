--!strict

local HttpService = game:GetService("HttpService")
local Hub = ... :: any

local Storage = {}

function Storage.Read(path: string): {[string]: any}?
    -- Some executors expose readfile without isfile; ReadFile handles missing files.
    local source = Hub:ReadFile(path)
    if type(source) ~= "string" then return nil end
    local ok, data = pcall(HttpService.JSONDecode, HttpService, source)
    return if ok and type(data) == "table" then data else nil
end

function Storage.Write(path: string, data: {[any]: any}): (boolean, string?)
    local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
    if not ok then return false, nil end
    return Hub:CreateFile(path, encoded) == true, encoded
end

return Storage
