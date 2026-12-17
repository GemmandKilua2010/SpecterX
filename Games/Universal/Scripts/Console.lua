local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local Console = {}
local Line = {}

Line.__index = Line

local Pending = {}
local Connection: RBXScriptConnection?
local RootConnection: RBXScriptConnection?

local function Normalize(Args)
    return type(Args) == "table" and Args or { Args }
end

local function Disconnect()
    if next(Pending) then
        return
    end

    if Connection then
        Connection:Disconnect()
        Connection = nil
    end

    if RootConnection then
        RootConnection:Disconnect()
        RootConnection = nil
    end
end

local function Render(Self): ()
    local Label = Self.Label

    if not Label or not Label:IsA("TextLabel") or not Label.Parent then
        return
    end

    local TextLabel = Label :: TextLabel

    if TextLabel.Text ~= Self.Text then
        TextLabel.Text = Self.Text
    end

    if Self.Color and TextLabel.TextColor3 ~= Self.Color then
        TextLabel.TextColor3 = Self.Color
    end
end

local function Resolve(Object: Instance): ()
    if not Object:IsA("TextLabel") then
        return
    end

    local Label = Object :: TextLabel
    local Identifier = string.match(Label.Text, "%[Console:(.-)%]")
    local Self = Identifier and Pending[Identifier]

    if not Self then
        return
    end

    Pending[Identifier] = nil
    Self.Label = Label

    Render(Self)
    Disconnect()
end

local function Stop(Self)
    if Self.Connection then
        Self.Connection:Disconnect()
        Self.Connection = nil
    end

    if Self.Tween then
        Self.Tween:Cancel()
        Self.Tween:Destroy()
        Self.Tween = nil
    end

    if Self.Driver then
        Self.Driver:Destroy()
        Self.Driver = nil
    end
end

local function Create(Args)
    local Text = tostring(Args.Text or Args.Title or Args[1] or "")
    local Finish = Normalize(Args.Finish or {})

    return setmetatable({
        Identifier = HttpService:GenerateGUID(false),
        Title = Text,
        Text = Text,
        Color = Args.Color or Args[2],
        Size = math.clamp(math.floor(Args.Size or 20), 1, 100),
        Value = -1,
        Callback = Args.Callback,
        EndText = Finish.Text or Finish[1],
        EndColor = Finish.Color or Finish[2],
        Completed = false,
        Cancelled = false
    }, Line)
end

local function Scan(Root: Instance): ()
    if not next(Pending) then
        return
    end

    for _, Object in Root:GetDescendants() do
        Resolve(Object)

        if not next(Pending) then
            return
        end
    end
end

local function Attach(Root: Instance): ()
    if Connection then
        Connection:Disconnect()
    end

    Connection = Root.DescendantAdded:Connect(function(Object)
        if Object:IsA("TextLabel") then
            task.defer(Resolve, Object)
        end
    end)

    task.defer(Scan, Root)
end

local function Register(Self, Duration: number?)
    Pending[Self.Identifier] = Self

    local Root = CoreGui:FindFirstChild("DevConsoleMaster")

    if Root then
        if not Connection then
            Attach(Root)
        else
            task.defer(Scan, Root)
        end
    elseif not RootConnection then
        RootConnection = CoreGui.ChildAdded:Connect(function(Object)
            if Object.Name == "DevConsoleMaster" then
                Attach(Object)

                if RootConnection then
                    RootConnection:Disconnect()
                    RootConnection = nil
                end
            end
        end)
    end

    print(Self.Text .. " [Console:" .. Self.Identifier .. "]")

    local Timeout = type(Duration) == "number" and math.max(5, Duration + 5) or 5

    task.delay(Timeout, function()
        if Pending[Self.Identifier] then
            Pending[Self.Identifier] = nil

            if Self.Completed then
                print(Self.Text)
            end
        end

        Disconnect()
    end)

    return Self
end

function Line:SetText(Text: string)
    self.Text = Text
    Render(self)

    return self
end

function Line:SetColor(Color: Color3)
    self.Color = Color
    Render(self)

    return self
end

function Line:GetProgress(): number
    return math.max(self.Value, 0)
end

function Line:SetProgress(Value: number)
    if self.Completed or self.Cancelled then
        return self
    end

    Value = math.floor(math.clamp(Value, 0, 100))

    if self.Value == Value then
        return self
    end

    self.Value = Value

    local Filled = math.floor(Value * self.Size / 100)

    self.Text = string.format(
        "%s [%s%s] %d%%",
        self.Title,
        string.rep("█", Filled),
        string.rep("░", self.Size - Filled),
        Value
    )

    if Value == 100 then
        return self:Finish()
    end

    Render(self)

    return self
end

function Line:Finish(Text: string?, Color: Color3?)
    if self.Completed or self.Cancelled then
        return self
    end

    self.Completed = true
    self.Value = 100
    self.Text = Text or self.EndText or self.Text
    self.Color = Color or self.EndColor or self.Color

    Stop(self)
    Render(self)

    local Callback = self.Callback
    self.Callback = nil

    if type(Callback) == "function" then
        task.defer(Callback, self)
    end

    return self
end

function Line:Cancel()
    if not self.Completed and not self.Cancelled then
        self.Cancelled = true
        self.Callback = nil

        Stop(self)
    end

    return self
end

function Console.Print(Args)
    return Register(Create(Normalize(Args)))
end

function Console.Progress(Args)
    Args = Normalize(Args)

    local Self = Create(Args)
    local Duration = Args.Duration or Args.Time

    Self:SetProgress(0)

    Register(Self, Duration)

    if type(Duration) == "number" and Duration > 0 then
        local Driver = Instance.new("NumberValue")

        Self.Driver = Driver

        Self.Connection = Driver.Changed:Connect(function(Value)
            Self:SetProgress(Value)
        end)

        Self.Tween = TweenService:Create(
            Driver,
            TweenInfo.new(Duration, Enum.EasingStyle.Linear),
            { Value = 100 }
        )

        Self.Tween:Play()
    end

    return Self
end

function Console.Open(): boolean
    local Success = pcall(
        StarterGui.SetCore,
        StarterGui,
        "DevConsoleVisible",
        true
    )

    return Success
end

function Console.Close(): boolean
    local Success = pcall(
        StarterGui.SetCore,
        StarterGui,
        "DevConsoleVisible",
        false
    )

    return Success
end

function Console.IsOpen(): boolean
    local Success, Result = pcall(
        StarterGui.GetCore,
        StarterGui,
        "DevConsoleVisible"
    )

    return Success and Result == true
end

return Console
