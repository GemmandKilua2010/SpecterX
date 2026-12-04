--!strict

-- Loads source once per hub session, but executes each request with its own arguments.
-- This preserves the existing LoadRequire contract for stateful modules.
local HttpService = game:GetService("HttpService")

type Loader = {
    Load: (Loader, string, string?, number?, ...any) -> any,
    Clear: (Loader) -> (),
}

local function normalizeRetries(value: any, fallback: number): number
    local count = tonumber(value)
    if not count or count ~= count or math.abs(count) == math.huge then return fallback end
    return math.clamp(math.floor(count), 1, 5)
end

return function(baseUrl: string, options: {[string]: any}?): Loader
    local chunks: {[string]: (...any) -> any} = {}
    local loader = {} :: Loader
    local defaultRetries = normalizeRetries(if options then options.ModuleRetries else nil, 3)

    function loader:Load(path: string, base: string?, retries: number?, ...: any): any
        local attempts = normalizeRetries(retries, defaultRetries)
        local args = table.pack(...)
        local address = if path:match("^https?://") then path else (base or baseUrl) .. path
        local lastError: any

        for attempt = 1, attempts do
            local ok, result = pcall(function()
                local chunk = chunks[address]
                if not chunk then
                    local url = address
                    if url:match("^https?://raw%.githubusercontent%.com/") then
                        url ..= (url:find("?", 1, true) and "&" or "?") .. "sx=" .. HttpService:GenerateGUID(false)
                    end
                    local source = (game :: any):HttpGet(url)
                    chunk = assert(loadstring(source)) :: (...any) -> any
                    chunks[address] = chunk
                end
                return chunk(table.unpack(args, 1, args.n))
            end)
            if ok then return result end
            lastError = result
            -- A failed compile or execution should be retried from fresh source.
            chunks[address] = nil
            if attempt < attempts then task.wait(0.5 * attempt) end
        end

        warn(("[SpecterX] Failed to load %s: %s"):format(path, tostring(lastError)))
        return nil
    end

    function loader:Clear()
        table.clear(chunks)
    end

    return loader
end
