
--// PLAYER ESP + NEON UI
--// LocalScript: StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- SETTINGS
local ESPEnabled = true
local UIVisible = true
local ESPColor = Color3.fromRGB(0, 255, 170)
local MaxDistance = 1000
local UpdateInterval = 0.3
local LastUpdate = 0

local Colors = {
    {"Mint", Color3.fromRGB(0, 255, 170)},
    {"Blue", Color3.fromRGB(0, 170, 255)},
    {"Purple", Color3.fromRGB(170, 85, 255)},
    {"Red", Color3.fromRGB(255, 70, 90)},
    {"Yellow", Color3.fromRGB(255, 220, 60)},
    {"White", Color3.fromRGB(255, 255, 255)},
    {"Pink", Color3.fromRGB(255, 100, 190)},
    {"Orange", Color3.fromRGB(255, 145, 50)}
}

local function removeESP(player)
    local character = player.Character
    if not character then return end

    local highlight = character:FindFirstChild("PlayerESP_Highlight")
    if highlight then
        highlight:Destroy()
    end

    local head = character:FindFirstChild("Head")
    if head then
        local tag = head:FindFirstChild("PlayerESP_Tag")
        if tag then
            tag:Destroy()
        end
    end
end

local function updatePlayer(player)
    if player == LocalPlayer then return end

    local character = player.Character
    if not character then return end

    local head = character:FindFirstChild("Head")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local myCharacter = LocalPlayer.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
    local targetRoot = character:FindFirstChild("HumanoidRootPart")

    if not head or not humanoid or not myRoot or not targetRoot then
        return
    end

    local distance = (myRoot.Position - targetRoot.Position).Magnitude

    if not ESPEnabled or distance > MaxDistance or humanoid.Health <= 0 then
        removeESP(player)
        return
    end

    -- HIGHLIGHT
    local highlight = character:FindFirstChild("PlayerESP_Highlight")

    if not highlight then
        highlight = Instance.new("Highlight")
        highlight.Name = "PlayerESP_Highlight"
        highlight.Adornee = character
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = character
    end

    highlight.FillColor = ESPColor
    highlight.OutlineColor = ESPColor
    highlight.FillTransparency = 0.75
    highlight.OutlineTransparency = 0.1

    -- NAME TAG
    local billboard = head:FindFirstChild("PlayerESP_Tag")

    if not billboard then
        billboard = Instance.new("BillboardGui")
        billboard.Name = "PlayerESP_Tag"
        billboard.Size = UDim2.fromOffset(180, 45)
        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
        billboard.AlwaysOnTop = true
        billboard.MaxDistance = MaxDistance
        billboard.Parent = head

        local label = Instance.new("TextLabel")
        label.Name = "PlayerName"
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.GothamMedium
        label.TextScaled = true
        label.TextStrokeTransparency = 0.65
        label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        label.Parent = billboard
    end

    local label = billboard:FindFirstChild("PlayerName")

    if label then
        label.Text = player.DisplayName
        label.TextColor3 = ESPColor
        label.Font = Enum.Font.GothamMedium
    end
end

local function updateAll()
    for _, player in ipairs(Players:GetPlayers()) do
        updatePlayer(player)
    end
end

local function clearAll()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            removeESP(player)
        end
    end
end

--// UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PlayerESP_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(330, 390)
Main.Position = UDim2.new(0.5, -165, 0.5, -195)
Main.BackgroundColor3 = Color3.fromRGB(18, 20, 27)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = ESPColor
MainStroke.Thickness = 1.5
MainStroke.Transparency = 0.2
MainStroke.Parent = Main

-- HEADER
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 55)
Header.BackgroundColor3 = Color3.fromRGB(25, 28, 37)
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -60, 1, 0)
Title.Position = UDim2.fromOffset(17, 0)
Title.BackgroundTransparency = 1
Title.Text = "PLAYER ESP"
Title.TextColor3 = ESPColor
Title.Font = Enum.Font.GothamBold
Title.TextSize = 19
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.fromOffset(35, 35)
CloseButton.Position = UDim2.new(1, -45, 0, 10)
CloseButton.BackgroundColor3 = Color3.fromRGB(45, 48, 60)
CloseButton.Text = "×"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextSize = 24
CloseButton.Font = Enum.Font.GothamMedium
CloseButton.Parent = Header

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 8)
CloseCorner.Parent = CloseButton

-- CONTENT
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -30, 1, -70)
Content.Position = UDim2.fromOffset(15, 62)
Content.BackgroundTransparency = 1
Content.Parent = Main

local function createLabel(text, position, size)
    local label = Instance.new("TextLabel")
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 225, 235)
    label.TextSize = 14
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = Content
    return label
end

local function createButton(text, position, size)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(35, 39, 50)
    button.Text = text
    button.TextColor3 = Color3.fromRGB(235, 240, 245)
    button.TextSize = 14
    button.Font = Enum.Font.GothamMedium
    button.AutoButtonColor = true
    button.Parent = Content

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = button

    return button
end

-- ESP TOGGLE
createLabel("ESP STATUS", UDim2.fromOffset(0, 5), UDim2.fromOffset(150, 25))

local ToggleButton = createButton(
    "ON",
    UDim2.new(1, -85, 0, 0),
    UDim2.fromOffset(85, 32)
)

ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 145, 100)

local function setESP(state)
    ESPEnabled = state
    ToggleButton.Text = state and "ON" or "OFF"
    ToggleButton.BackgroundColor3 = state
        and Color3.fromRGB(0, 145, 100)
        or Color3.fromRGB(145, 55, 65)

    if not state then
        clearAll()
    else
        updateAll()
    end
end

ToggleButton.MouseButton1Click:Connect(function()
    setESP(not ESPEnabled)
end)

-- DISTANCE LIMIT
createLabel("MAX DISTANCE", UDim2.fromOffset(0, 55), UDim2.fromOffset(150, 25))

local DistanceBox = Instance.new("TextBox")
DistanceBox.Size = UDim2.fromOffset(85, 32)
DistanceBox.Position = UDim2.new(1, -85, 0, 50)
DistanceBox.BackgroundColor3 = Color3.fromRGB(35, 39, 50)
DistanceBox.TextColor3 = Color3.fromRGB(255, 255, 255)
DistanceBox.Text = tostring(MaxDistance)
DistanceBox.PlaceholderText = "Distance"
DistanceBox.Font = Enum.Font.GothamMedium
DistanceBox.TextSize = 13
DistanceBox.ClearTextOnFocus = false
DistanceBox.Parent = Content

local DistanceCorner = Instance.new("UICorner")
DistanceCorner.CornerRadius = UDim.new(0, 7)
DistanceCorner.Parent = DistanceBox

DistanceBox.FocusLost:Connect(function()
    local value = tonumber(DistanceBox.Text)

    if value then
        MaxDistance = math.clamp(math.floor(value), 50, 10000)
        DistanceBox.Text = tostring(MaxDistance)
        updateAll()
    else
        DistanceBox.Text = tostring(MaxDistance)
    end
end)

-- COLOR PALETTE
createLabel("ESP COLOR", UDim2.fromOffset(0, 110), UDim2.fromOffset(150, 25))

local Palette = Instance.new("Frame")
Palette.Size = UDim2.new(1, 0, 0, 90)
Palette.Position = UDim2.fromOffset(0, 140)
Palette.BackgroundTransparency = 1
Palette.Parent = Content

local Grid = Instance.new("UIGridLayout")
Grid.CellSize = UDim2.fromOffset(65, 34)
Grid.CellPadding = UDim2.fromOffset(7, 7)
Grid.SortOrder = Enum.SortOrder.LayoutOrder
Grid.Parent = Palette

for index, colorData in ipairs(Colors) do
    local name = colorData[1]
    local color = colorData[2]

    local button = Instance.new("TextButton")
    button.Name = name
    button.Text = name
    button.TextSize = 11
    button.Font = Enum.Font.GothamMedium
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.BackgroundColor3 = color
    button.LayoutOrder = index
    button.Parent = Palette

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button

    button.MouseButton1Click:Connect(function()
        ESPColor = color
        Title.TextColor3 = color
        MainStroke.Color = color
        updateAll()
    end)
end

-- INFO
local Info = createLabel(
    "Press DELETE to hide / show menu",
    UDim2.fromOffset(0, 245),
    UDim2.new(1, 0, 0, 25)
)
Info.TextColor3 = Color3.fromRGB(135, 145, 160)
Info.TextSize = 11

local Footer = createLabel(
    "PLAYER ESP  •  TEST PROJECT",
    UDim2.fromOffset(0, 275),
    UDim2.new(1, 0, 0, 25)
)
Footer.TextColor3 = Color3.fromRGB(100, 110, 125)
Footer.TextSize = 10

--// DRAG UI
local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- CLOSE / OPEN
local function toggleUI()
    UIVisible = not UIVisible
    Main.Visible = UIVisible
end

CloseButton.MouseButton1Click:Connect(toggleUI)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.Delete then
        toggleUI()
    end
end)

--// PLAYER EVENTS
local function setupPlayer(player)
    if player == LocalPlayer then return end

    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        if ESPEnabled then
            updatePlayer(player)
        end
    end)

    player.CharacterRemoving:Connect(function()
        removeESP(player)
    end)
end

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

Players.PlayerAdded:Connect(setupPlayer)

Players.PlayerRemoving:Connect(function(player)
    removeESP(player)
end)

--// UPDATE LOOP
RunService.Heartbeat:Connect(function()
    if not ESPEnabled then return end

    if os.clock() - LastUpdate >= UpdateInterval then
        LastUpdate = os.clock()
        updateAll()
    end
end)

setESP(true)