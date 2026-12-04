--!strict

export type Spec = {
    Key: EnumItem,
    Ctrl: boolean,
    Shift: boolean,
    Alt: boolean,
    Name: string,
}

local keys: {[string]: EnumItem} = {}
for _, key in ipairs(Enum.KeyCode:GetEnumItems()) do
    if key.Name ~= "Unknown" then keys[key.Name:lower()] = key end
end

local function modifierOf(key: EnumItem): string?
    if key == Enum.KeyCode.LeftControl or key == Enum.KeyCode.RightControl then return "Ctrl" end
    if key == Enum.KeyCode.LeftShift or key == Enum.KeyCode.RightShift then return "Shift" end
    if key == Enum.KeyCode.LeftAlt or key == Enum.KeyCode.RightAlt then return "Alt" end
    return nil
end

local function parse(value: any, allowCombinations: boolean?): Spec?
    local key: EnumItem?
    local ctrl: boolean, shift: boolean, alt: boolean = false, false, false
    if typeof(value) == "EnumItem" then
        if value.EnumType ~= Enum.KeyCode then return nil end
        key = value
    elseif type(value) == "string" then
        local parts = string.split(value, "+")
        if #parts == 0 or #parts > 4 then return nil end
        for index, raw in ipairs(parts) do
            local token = raw:match("^%s*(.-)%s*$") or ""
            if token == "" then return nil end
            if index == #parts then
                key = keys[token:lower()]
            elseif allowCombinations then
                local lower = token:lower()
                if (lower == "ctrl" or lower == "control") and not ctrl then
                    ctrl = true
                elseif lower == "shift" and not shift then
                    shift = true
                elseif lower == "alt" and not alt then
                    alt = true
                else
                    return nil
                end
            else
                return nil
            end
        end
    else
        return nil
    end
    if not key or key.Name == "Unknown" then return nil end
    if (ctrl or shift or alt) and modifierOf(key) then return nil end
    local name = (ctrl and "Ctrl+" or "") .. (shift and "Shift+" or "")
        .. (alt and "Alt+" or "") .. key.Name
    return ({Key = key, Ctrl = ctrl, Shift = shift, Alt = alt, Name = name} :: any) :: Spec
end

local function isDown(service: any, left: EnumItem, right: EnumItem): boolean
    return service:IsKeyDown(left) or service:IsKeyDown(right)
end

local Keybinds = {}

Keybinds.Parse = parse
Keybinds.ModifierOf = modifierOf

function Keybinds.FromInput(key: EnumItem, service: any, allowCombinations: boolean): Spec?
    if not allowCombinations or modifierOf(key) then return parse(key, false) end
    local name = (isDown(service, Enum.KeyCode.LeftControl, Enum.KeyCode.RightControl) and "Ctrl+" or "")
        .. (isDown(service, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift) and "Shift+" or "")
        .. (isDown(service, Enum.KeyCode.LeftAlt, Enum.KeyCode.RightAlt) and "Alt+" or "")
        .. key.Name
    return parse(name, true)
end

function Keybinds.Matches(spec: Spec?, key: EnumItem, service: any, allowCombinations: boolean): boolean
    if not spec or spec.Key ~= key then return false end
    if not allowCombinations then return true end
    local primaryModifier = modifierOf(key)
    return (primaryModifier == "Ctrl" or spec.Ctrl == isDown(service, Enum.KeyCode.LeftControl, Enum.KeyCode.RightControl))
        and (primaryModifier == "Shift" or spec.Shift == isDown(service, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift))
        and (primaryModifier == "Alt" or spec.Alt == isDown(service, Enum.KeyCode.LeftAlt, Enum.KeyCode.RightAlt))
end

function Keybinds.Public(spec: Spec?): (EnumItem | string)?
    if not spec then return nil end
    if spec.Ctrl or spec.Shift or spec.Alt then return spec.Name end
    return spec.Key
end

function Keybinds.ConflictsWithHub(spec: Spec?, hub: Spec?): boolean
    return spec ~= nil and hub ~= nil and spec.Key == hub.Key
end

return Keybinds
