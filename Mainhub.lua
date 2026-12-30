
--==================================
--          MAIN HUB v1.0
--          CYBER NEON
--==================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer

local Main = {
    ESP = false,
    FixLag = false,
    Visible = true
}

-- GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = "MAIN HUB"
Gui.ResetOnSpawn = false
Gui.Parent = Player:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.fromOffset(310, 270)
Frame.Position = UDim2.new(0.5, -155, 0.5, -135)
Frame.BackgroundColor3 = Color3.fromRGB(15, 15, 23)
Frame.Parent = Gui

Instance.new("UICorner", Frame).CornerRadius =
    UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", Frame)
Stroke.Color = Color3.fromRGB(160, 65, 255)
Stroke.Thickness = 2

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 45)
Title.BackgroundTransparency = 1
Title.Text = "MAIN HUB"
Title.TextColor3 = Color3.fromRGB(190, 120, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 24
Title.Parent = Frame

-- Status
local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -20, 0, 25)
Status.Position = UDim2.fromOffset(10, 45)
Status.BackgroundTransparency = 1
Status.TextColor3 = Color3.fromRGB(200, 200, 200)
Status.Font = Enum.Font.Gotham
Status.TextSize = 13
Status.Text = "MAIN HUB | LOADED"
Status.Parent = Frame

local function Button(text, y)
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(0.86, 0, 0, 38)
    B.Position = UDim2.new(0.07, 0, 0, y)
    B.BackgroundColor3 = Color3.fromRGB(65, 35, 105)
    B.TextColor3 = Color3.new(1, 1, 1)
    B.Text = text
    B.Font = Enum.Font.GothamBold
    B.TextSize = 14
    B.Parent = Frame

    Instance.new("UICorner", B).CornerRadius =
        UDim.new(0, 8)

    return B
end

local Lag = Button("FIX LAG : OFF", 80)
local ESP = Button("ADMIN ESP : OFF", 125)
local Hide = Button("HIDE HUB", 170)

local Info = Instance.new("TextLabel")
Info.Size = UDim2.new(1, -20, 0, 35)
Info.Position = UDim2.fromOffset(10, 220)
Info.BackgroundTransparency = 1
Info.TextColor3 = Color3.fromRGB(180, 150, 220)
Info.TextSize = 12
Info.Font = Enum.Font.Gotham
Info.Text = "FPS: -- | PING: --"
Info.Parent = Frame

-- FIX LAG
Lag.MouseButton1Click:Connect(function()
    Main.FixLag = not Main.FixLag

    for _, Effect in ipairs(Lighting:GetChildren()) do
        if Effect:IsA("PostEffect") then
            Effect.Enabled = not Main.FixLag
        end
    end

    Lag.Text = Main.FixLag
        and "FIX LAG : ON"
        or "FIX LAG : OFF"
end)

-- ADMIN ESP (private game)
local function AddESP(Target)
    if Target == Player then return end

    local Character = Target.Character
    if not Character then return end

    local Old = Character:FindFirstChild("AdminHighlight")
    if Old then Old:Destroy() end

    if not Main.ESP then return end

    local H = Instance.new("Highlight")
    H.Name = "AdminHighlight"
    H.FillColor = Color3.fromRGB(150, 50, 255)
    H.OutlineColor = Color3.new(1, 1, 1)
    H.Adornee = Character
    H.Parent = Character
end

ESP.MouseButton1Click:Connect(function()
    Main.ESP = not Main.ESP

    for _, Target in ipairs(Players:GetPlayers()) do
        AddESP(Target)
    end

    ESP.Text = Main.ESP
        and "ADMIN ESP : ON"
        or "ADMIN ESP : OFF"
end)

Players.PlayerAdded:Connect(function(Target)
    Target.CharacterAdded:Connect(function()
        task.wait(1)
        AddESP(Target)
    end)
end)

-- FPS / PING
local Frames = 0
local Last = os.clock()

RunService.RenderStepped:Connect(function()
    Frames += 1

    if os.clock() - Last >= 1 then
        local FPS = Frames
        Frames = 0
        Last = os.clock()

        local Ping = "N/A"
        pcall(function()
            Ping = math.floor(
                Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            ) .. " ms"
        end)

        Info.Text = "FPS: " .. FPS .. " | PING: " .. Ping
    end
end)

-- HIDE / SHOW
Hide.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
    Frame.Visible = Main.Visible
end)

-- DRAG
local Dragging = false
local DragStart, StartPos

Title.InputBegan:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseButton1
    or Input.UserInputType == Enum.UserInputType.Touch then
        Dragging = true
        DragStart = Input.Position
        StartPos = Frame.Position
    end
end)

UserInputService.InputChanged:Connect(function(Input)
    if Dragging then
        local Delta = Input.Position - DragStart
        Frame.Position = UDim2.new(
            StartPos.X.Scale,
            StartPos.X.Offset + Delta.X,
            StartPos.Y.Scale,
            StartPos.Y.Offset + Delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseButton1
    or Input.UserInputType == Enum.UserInputType.Touch then
        Dragging = false
    end
end)

print("[MAIN HUB] Loaded successfully")
