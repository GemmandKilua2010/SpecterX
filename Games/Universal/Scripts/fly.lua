local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Keys = Enum.KeyCode

local Flight = {
    Method = "Normal",
    Speed = 50
}

local Storage

local function Stop()
    if not Storage then
        return
    end

    local Cleanup = Storage.FlightSystem
    Storage.FlightSystem = nil

    if Cleanup then
        Cleanup()
    end
end

function Flight.start(Environment: { [string]: any })
    assert(type(Environment) == "table", "Invalid environment")

    Stop()
    Storage = Environment
    Stop()

    return Flight
end

function Flight.Enabled(Value: boolean)
    assert(Storage, "Flight has not been initialized")

    if not Value then
        Stop()
        return
    end

    if Storage.FlightSystem then
        return
    end

    assert(Flight.Method == "Normal", "Unsupported flight method")

    local Character = Player.Character

    if not Character then
        return
    end

    local Humanoid = Character:FindFirstChildOfClass("Humanoid")
    local Root = Character:FindFirstChild("HumanoidRootPart")

    if not Humanoid or not Root or not Root:IsA("BasePart") then
        return
    end

    if Humanoid.Health <= 0 then
        return
    end

    local AutoRotate = Humanoid.AutoRotate
    local PlatformStand = Humanoid.PlatformStand

    local CurrentVelocity = Vector3.zero
    local CurrentRotation = Root.CFrame.Rotation
    local Heading = CurrentRotation

    local Attachment = Instance.new("Attachment")
    Attachment.Name = "FlightAttachment"
    Attachment.Parent = Root

    local Velocity = Instance.new("LinearVelocity")
    Velocity.Attachment0 = Attachment
    Velocity.RelativeTo = Enum.ActuatorRelativeTo.World
    Velocity.ForceLimitsEnabled = false
    Velocity.VectorVelocity = Vector3.zero
    Velocity.Parent = Attachment

    local Orientation = Instance.new("AlignOrientation")
    Orientation.Attachment0 = Attachment
    Orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
    Orientation.MaxTorque = math.huge
    Orientation.Responsiveness = 15
    Orientation.CFrame = CurrentRotation
    Orientation.Parent = Attachment

    Humanoid.AutoRotate = false
    Humanoid.PlatformStand = true

    local Connections: { RBXScriptConnection } = {}

    Storage.FlightSystem = function()
        for _, Connection in Connections do
            Connection:Disconnect()
        end

        table.clear(Connections)

        Attachment:Destroy()

        if Root.Parent then
            Root.AssemblyLinearVelocity = Vector3.zero
            Root.AssemblyAngularVelocity = Vector3.zero
        end

        if Humanoid.Parent then
            Humanoid.AutoRotate = AutoRotate
            Humanoid.PlatformStand = PlatformStand

            if Humanoid.Health > 0 and not PlatformStand then
                Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end
    end

    Connections[1] = RunService.PreSimulation:Connect(function(DeltaTime)
        local Camera = workspace.CurrentCamera

        if not Camera then
            CurrentVelocity = Vector3.zero
            Velocity.VectorVelocity = Vector3.zero
            return
        end

        local X, Y, Z = 0, 0, 0

        if not Input:GetFocusedTextBox() then
            X = (Input:IsKeyDown(Keys.D) and 1 or 0)
                - (Input:IsKeyDown(Keys.A) and 1 or 0)

            Y = (Input:IsKeyDown(Keys.Space) and 1 or 0)
                - (Input:IsKeyDown(Keys.LeftControl) and 1 or 0)

            Z = (Input:IsKeyDown(Keys.W) and 1 or 0)
                - (Input:IsKeyDown(Keys.S) and 1 or 0)
        end

        local Frame = Camera.CFrame

        local Direction = Frame.RightVector * X
            + Frame.LookVector * Z
            + Vector3.yAxis * Y

        local Magnitude = Direction.Magnitude

        local TargetVelocity = Direction
            / math.max(Magnitude, 1)
            * math.max(Flight.Speed, 0)

        CurrentVelocity = CurrentVelocity:Lerp(
            TargetVelocity,
            1 - math.exp(-(Magnitude > 0 and 8 or 6) * DeltaTime)
        )

        if Magnitude == 0 and CurrentVelocity.Magnitude < 0.05 then
            CurrentVelocity = Vector3.zero
        end

        Velocity.VectorVelocity = CurrentVelocity

        local Look = Frame.LookVector
        local Horizontal = Vector3.new(Look.X, 0, Look.Z)

        if Horizontal.Magnitude > 0.001 then
            Heading = CFrame.lookAt(Vector3.zero, Horizontal)
        end

        CurrentRotation = CurrentRotation:Lerp(
            Heading * CFrame.Angles(
                math.rad(-25 * Z),
                0,
                math.rad(-20 * X)
            ),
            1 - math.exp(-10 * DeltaTime)
        )

        Orientation.CFrame = CurrentRotation
    end)

    Connections[2] = Humanoid.Died:Connect(Stop)
    Connections[3] = Player.CharacterRemoving:Connect(function(Removing)
        if Removing == Character then
            Stop()
        end
    end)
end

return Flight
