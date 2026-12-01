
--[[
    BALDYREX HUB
    RED EDITION
    Version 1.0
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer

local Theme = {
    Background = Color3.fromRGB(13, 10, 12),
    Panel = Color3.fromRGB(25, 16, 19),
    Red = Color3.fromRGB(235, 35, 50),
    DarkRed = Color3.fromRGB(115, 15, 25),
    Text = Color3.fromRGB(245, 235, 235),
    Muted = Color3.fromRGB(155, 135, 140)
}

local Settings = {
    WindowVisible = true,
    Notifications = true
}

local Screen = Instance.new("ScreenGui")
Screen.Name = "BaldyrexHub"
Screen.ResetOnSpawn = false

pcall(function()
    Screen.Parent = CoreGui
end)

if not Screen.Parent then
    Screen.Parent = Player:WaitForChild("PlayerGui")
end

local function Create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local Main = Create("Frame", {
    Size = UDim2.fromOffset(570, 390),
    Position = UDim2.new(0.5, -285, 0.5, -195),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0
}, Screen)

Create("UICorner", {CornerRadius = UDim.new(0, 12)}, Main)

Create("UIStroke", {
    Color = Theme.Red,
    Thickness = 1.5,
    Transparency = 0.2
}, Main)

local Header = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)

Create("UICorner", {CornerRadius = UDim.new(0, 12)}, Header)

Create("TextLabel", {
    Size = UDim2.new(1, -70, 1, 0),
    Position = UDim2.fromOffset(18, 0),
    BackgroundTransparency = 1,
    Text = "BALDYREX HUB",
    TextColor3 = Theme.Red,
    Font = Enum.Font.GothamBlack,
    TextSize = 22,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Close = Create("TextButton", {
    Size = UDim2.fromOffset(36, 36),
    Position = UDim2.new(1, -45, 0, 11),
    BackgroundColor3 = Theme.DarkRed,
    Text = "X",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 16
}, Header)

Create("UICorner", {CornerRadius = UDim.new(0, 8)}, Close)

Close.MouseButton1Click:Connect(function()
    Screen:Destroy()
end)

local Sidebar = Create("Frame", {
    Size = UDim2.new(0, 145, 1, -75),
    Position = UDim2.fromOffset(10, 65),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)

Create("UICorner", {CornerRadius = UDim.new(0, 8)}, Sidebar)

local TabList = Create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 12),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8)
}, Sidebar)

local Content = Create("Frame", {
    Size = UDim2.new(1, -170, 1, -75),
    Position = UDim2.fromOffset(160, 65),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)

Create("UICorner", {CornerRadius = UDim.new(0, 8)}, Content)

local function ClearContent()
    for _, child in ipairs(Content:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
end

local function Notify(message)
    if not Settings.Notifications then return end
    print("[BALDYREX] " .. message)
end

local function AddButton(name, callback)
    local button = Create("TextButton", {
        Size = UDim2.new(1, -20, 0, 40),
        BackgroundColor3 = Theme.Background,
        Text = name,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false
    }, Content)

    Create("UICorner", {
        CornerRadius = UDim.new(0, 7)
    }, button)

    Create("UIStroke", {
        Color = Theme.DarkRed,
        Transparency = 0.2
    }, button)

    button.MouseButton1Click:Connect(callback)

    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.15), {
            BackgroundColor3 = Theme.DarkRed
        }):Play()
    end)

    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.15), {
            BackgroundColor3 = Theme.Background
        }):Play()
    end)

    return button
end

local function AddToggle(name, default, callback)
    local enabled = default

    local button = AddButton(name .. ": " .. (enabled and "ON" or "OFF"), function()
        enabled = not enabled
        button.Text = name .. ": " .. (enabled and "ON" or "OFF")
        callback(enabled)
    end)

    return button
end

local function ShowTab(tab)
    ClearContent()

    Create("UIPadding", {
        PaddingTop = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10)
    }, Content)

    local layout = Create("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, Content)

    if tab == "Farm" then
        AddButton("Player information", function()
            Notify("Player: " .. Player.Name)
        end)

        AddButton("Character information", function()
            local character = Player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            Notify(humanoid and ("Health: " .. humanoid.Health) or "Character unavailable")
        end)

    elseif tab == "Fruits" then
        AddButton("Show fruit information", function()
            Notify("Fruit catalog selected")
        end)

    elseif tab == "Stats" then
        AddButton("Show player level", function()
            local data = Player:FindFirstChild("Data")
            local level = data and data:FindFirstChild("Level")
            Notify("Level: " .. (level and tostring(level.Value) or "Unknown"))
        end)

    elseif tab == "Raid" then
        AddButton("Raid information", function()
            Notify("Raid information selected")
        end)

    elseif tab == "Teleport" then
        AddButton("Show current position", function()
            local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
            Notify(root and tostring(root.Position) or "Character unavailable")
        end)

    elseif tab == "Shop" then
        AddButton("Shop information", function()
            Notify("Shop selected")
        end)

    elseif tab == "Settings" then
        AddToggle("Notifications", Settings.Notifications, function(value)
            Settings.Notifications = value
        end)

        AddButton("Save local settings", function()
            if writefile then
                writefile(
                    "BaldyrexSettings.json",
                    HttpService:JSONEncode(Settings)
                )
                Notify("Settings saved")
            else
                Notify("File API unavailable")
            end
        end)

        AddButton("Reset settings", function()
            Settings.Notifications = true
            Notify("Settings reset")
            ShowTab("Settings")
        end)
    end
end

local tabs = {
    "Farm",
    "Fruits",
    "Stats",
    "Raid",
    "Teleport",
    "Shop",
    "Settings"
}

for _, tab in ipairs(tabs) do
    local button = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Theme.Background,
        Text = tab,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false
    }, Sidebar)

    Create("UICorner", {
        CornerRadius = UDim.new(0, 6)
    }, button)

    button.MouseButton1Click:Connect(function()
        ShowTab(tab)
    end)
end

-- Draggable window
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

Header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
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

ShowTab("Farm")

print("BALDYREX HUB RED EDITION loaded.")
