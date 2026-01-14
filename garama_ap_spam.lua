-- SERVICES
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- COMMANDS
local Commands = {
    ";rocket ",
    ";ragdoll ",
    ";balloon ",
    ";inverse ",
    ";tiny ",
    ";jumpscare ",
    ";morph "
}

local SelectedPlayer = nil

-- CHAT
local function SendChat(msg)
    if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
        TextChatService.TextChannels.RBXGeneral:SendAsync(msg)
    else
        LocalPlayer:Chat(msg)
    end
end

local function RunAll(playerName)
    if not playerName then return end
    for _, cmd in ipairs(Commands) do
        SendChat(cmd .. playerName)
        task.wait(0.01)
    end
end

-- ================= GUI =================

local gui = Instance.new("ScreenGui")
gui.Name = "AdminGui"
gui.ResetOnSpawn = false
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 280, 0, 340)
frame.Position = UDim2.new(0, 20, 0.5, -170)
frame.BackgroundColor3 = Color3.fromRGB(18,18,22)
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)

-- DARK BLUE OUTLINE
local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 2
stroke.Color = Color3.fromRGB(20,40,70) -- Dark-ish blue

-- TOP BAR
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1,0,0,44)
topBar.BackgroundColor3 = Color3.fromRGB(22,22,28)
topBar.Parent = frame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0,14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-40,1,0)
title.Position = UDim2.new(0,10,0,0)
title.BackgroundTransparency = 1
title.Text = "GARAM AP SPAM"
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(0,180,255)
title.Parent = topBar

-- MINIMIZE BUTTON
local minimize = Instance.new("TextButton")
minimize.Size = UDim2.new(0,28,0,28)
minimize.Position = UDim2.new(1,-36,0,8)
minimize.Text = "–"
minimize.Font = Enum.Font.GothamBold
minimize.TextSize = 18
minimize.TextColor3 = Color3.fromRGB(0,180,255)
minimize.BackgroundColor3 = Color3.fromRGB(30,30,36)
minimize.AutoButtonColor = false
minimize.Parent = topBar
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0,6)

-- PLAYER LIST
local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.new(0,0,0,46)
scroll.Size = UDim2.new(1,0,1,-46)
scroll.CanvasSize = UDim2.new(0,0,0,0)
scroll.ScrollBarImageTransparency = 0.6
scroll.BackgroundTransparency = 1
scroll.Parent = frame

local padding = Instance.new("UIPadding", scroll)
padding.PaddingTop = UDim.new(0,8)
padding.PaddingLeft = UDim.new(0,8)
padding.PaddingRight = UDim.new(0,8)

local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0,6)

-- REFRESH PLAYERS
local function RefreshPlayers()
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1,0,0,36)
            btn.Text = plr.Name
            btn.Font = Enum.Font.Gotham
            btn.TextSize = 14
            btn.TextColor3 = Color3.fromRGB(180,220,255)
            btn.BackgroundColor3 = Color3.fromRGB(26,26,34)
            btn.AutoButtonColor = false
            btn.Parent = scroll
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)

            btn.MouseEnter:Connect(function()
                btn.BackgroundColor3 = Color3.fromRGB(40,40,55)
            end)

            btn.MouseLeave:Connect(function()
                btn.BackgroundColor3 = Color3.fromRGB(26,26,34)
            end)

            btn.MouseButton1Click:Connect(function()
                SelectedPlayer = plr.Name
                RunAll(SelectedPlayer)
            end)
        end
    end

    task.wait()
    scroll.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y + 10)
end

-- UPDATE EVERY 0.5s
task.spawn(function()
    while true do
        RefreshPlayers()
        task.wait(0.5)
    end
end)

-- HOTKEY
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.N then
        RunAll(SelectedPlayer)
    end
end)

-- DRAGGING
local dragging = false
local dragStart, startPos

topBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)

topBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- MINIMIZE
local minimized = false
local fullSize = frame.Size

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        scroll.Visible = false
        frame.Size = UDim2.new(fullSize.X.Scale, fullSize.X.Offset, 0, 44)
        minimize.Text = "+"
    else
        scroll.Visible = true
        frame.Size = fullSize
        minimize.Text = "–"
    end
end)
