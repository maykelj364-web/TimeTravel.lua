
-- TIME TRAVEL V5
-- R15 | Roblox Studio LocalScript

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local busy = false

local COUNTDOWN = 10
local INTERVAL = 0.5

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "TimeTravelGUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.fromOffset(130, 48)
button.Position = UDim2.new(0.5, -65, 0.72, 0)
button.BackgroundColor3 = Color3.fromRGB(130, 0, 0)
button.TextColor3 = Color3.new(1, 1, 1)
button.Text = "PASANG"
button.TextScaled = true
button.Font = Enum.Font.GothamBold
button.Parent = gui

Instance.new("UICorner", button).CornerRadius =
    UDim.new(0, 10)

-- SILHOUETTE
local function createSilhouette(character)

    local oldArchivable = character.Archivable
    character.Archivable = true
    local clone = character:Clone()
    character.Archivable = oldArchivable

    clone.Name = "TimeTravelSilhouette"

    -- Remove unwanted objects
    for _, obj in ipairs(clone:GetDescendants()) do

        if obj:IsA("Script")
        or obj:IsA("LocalScript")
        or obj:IsA("Tool") then

            obj:Destroy()

        elseif obj:IsA("BasePart") then

            obj.Anchored = true
            obj.CanCollide = false
            obj.CanTouch = false
            obj.CanQuery = false
            obj.Massless = true

        end
    end

    -- Disable cloned humanoid movement
    local humanoid = clone:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.DisplayDistanceType =
            Enum.HumanoidDisplayDistanceType.None
        humanoid.EvaluateStateMachine = false
    end

    -- Red appearance
    local highlight = Instance.new("Highlight")
    highlight.FillColor = Color3.fromRGB(255, 0, 0)
    highlight.OutlineColor = Color3.fromRGB(255, 20, 20)
    highlight.FillTransparency = 0.3
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = clone

    -- Exact same position as original body
    clone.Parent = workspace
    clone:PivotTo(character:GetPivot())

    return clone
end

-- RED EXPLOSION
local function explosion(position)

    local sphere = Instance.new("Part")
    sphere.Shape = Enum.PartType.Ball
    sphere.Size = Vector3.new(1, 1, 1)
    sphere.CFrame = position
    sphere.Anchored = true
    sphere.CanCollide = false
    sphere.CanTouch = false
    sphere.CanQuery = false
    sphere.Material = Enum.Material.Neon
    sphere.Color = Color3.fromRGB(255, 0, 0)
    sphere.Transparency = 0.15
    sphere.Parent = workspace

    local tween = TweenService:Create(
        sphere,
        TweenInfo.new(
            0.6,
            Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out
        ),
        {
            Size = Vector3.new(14, 14, 14),
            Transparency = 1
        }
    )

    tween:Play()
    tween.Completed:Connect(function()
        sphere:Destroy()
    end)
end

-- ACTIVATION
button.Activated:Connect(function()

    if busy then return end

    local character = player.Character
    local root = character and
        character:FindFirstChild("HumanoidRootPart")

    if not root then return end

    busy = true

    local savedPosition = root.CFrame

    -- Spawn silhouette over original character
    local marker = createSilhouette(character)

    -- Countdown
    for i = COUNTDOWN, 1, -1 do

        button.Text = "TIME: " .. i
        task.wait(INTERVAL)

    end

    -- Return
    character = player.Character
    root = character and
        character:FindFirstChild("HumanoidRootPart")

    if root then
        root.CFrame = savedPosition + Vector3.new(0, 3, 0)
        explosion(root.CFrame)
    end

    -- Remove marker
    if marker then
        marker:Destroy()
    end

    button.Text = "PASANG"
    busy = false

end)

print("TIME TRAVEL V5 READY")
