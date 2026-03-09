-- // Suckafree Hub
-- // Made for Keystone (VC Game)
-- // Purple & Dark Theme

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local VoiceChatService = game:GetService("VoiceChatService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local camera = Workspace.CurrentCamera

-- // State
local State = {
    Fly = false,
    Noclip = false,
    FlySpeed = 50,
    BodyVelocity = nil,
    BodyGyro = nil,
}

-- // Anti VC Ban (filter bypass for voice)
local bannedWords = {"fuck", "shit", "bitch", "ass", "nigga", "nigger", "cunt", "dick", "pussy", "retard"}
local function filterText(text)
    local result = text
    for _, word in ipairs(bannedWords) do
        local replacement = word:sub(1,1) .. string.rep("*", #word - 1)
        result = result:gsub(word, replacement)
        result = result:gsub(word:upper(), replacement:upper())
    end
    return result
end

-- // Fly
local function enableFly()
    character = player.Character
    rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.D = 100
    bg.Parent = rootPart
    State.BodyGyro = bg

    local bv = Instance.new("BodyVelocity")
    bv.Velocity = Vector3.zero
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Parent = rootPart
    State.BodyVelocity = bv

    humanoid.PlatformStand = true

    RunService:BindToRenderStep("SuckafreeeFly", 200, function()
        if not State.Fly then return end
        local cf = camera.CFrame
        local dir = Vector3.zero

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0,1,0) end

        bv.Velocity = dir * State.FlySpeed
        bg.CFrame = cf
    end)
end

local function disableFly()
    RunService:UnbindFromRenderStep("SuckafreeeFly")
    if State.BodyVelocity then State.BodyVelocity:Destroy() end
    if State.BodyGyro then State.BodyGyro:Destroy() end
    if humanoid then humanoid.PlatformStand = false end
end

-- // Noclip
RunService.Stepped:Connect(function()
    if State.Noclip then
        if player.Character then
            for _, part in ipairs(player.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- // Emotes
local Emotes = {
    ["Wave"] = "rbxassetid://507770239",
    ["Dance"] = "rbxassetid://507771019",
    ["Dance2"] = "rbxassetid://507776043",
    ["Dance3"] = "rbxassetid://507777268",
    ["Laugh"] = "rbxassetid://507770818",
    ["Cheer"] = "rbxassetid://507770677",
    ["Point"] = "rbxassetid://507770453",
    ["Sit"] = "rbxassetid://2506281703",
    ["Sleep"] = "rbxassetid://2506281703",
    ["Tilt"] = "rbxassetid://3360692915",
    ["Shrug"] = "rbxassetid://3360686498",
    ["Stadium"] = "rbxassetid://3360686480",
    ["Salute"] = "rbxassetid://3360690312",
    ["Headbang"] = "rbxassetid://3360692915",
    ["Floss"] = "rbxassetid://2841488703",
}

local function playEmote(id)
    local anim = Instance.new("Animation")
    anim.AnimationId = id
    local track = humanoid:LoadAnimation(anim)
    track:Play()
end

-- // Name Changer
local function changeName(newName)
    local overhead = character:FindFirstChild("Head") and character.Head:FindFirstChildOfClass("BillboardGui")
    if overhead then
        local label = overhead:FindFirstChildOfClass("TextLabel")
        if label then label.Text = newName end
    end
    -- Try display name via player
    pcall(function()
        player.DisplayName = newName
    end)
end

-- // Level Changer (visual)
local function changeLevel(level)
    -- Attempt to find and modify level UI elements in game
    for _, gui in ipairs(player.PlayerGui:GetDescendants()) do
        if gui:IsA("TextLabel") and (gui.Text:find("Level") or gui.Text:find("Lvl")) then
            gui.Text = "Level " .. tostring(level)
        end
    end
end

-- // Teleport to Player
local function teleportToPlayer(targetName)
    local target = Players:FindFirstChild(targetName)
    if target and target.Character then
        local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
        if targetRoot then
            rootPart.CFrame = targetRoot.CFrame + Vector3.new(3, 0, 0)
        end
    end
end

-- // Loop Teleport
local loopTeleportTarget = nil
local loopTeleportActive = false
RunService.Heartbeat:Connect(function()
    if loopTeleportActive and loopTeleportTarget then
        teleportToPlayer(loopTeleportTarget)
    end
end)

-- // ESP
local espEnabled = false
local espObjects = {}

local function clearESP()
    for _, obj in ipairs(espObjects) do
        pcall(function() obj:Destroy() end)
    end
    espObjects = {}
end

local function enableESP()
    clearESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local bb = Instance.new("BillboardGui")
                bb.Size = UDim2.new(0, 100, 0, 40)
                bb.StudsOffset = Vector3.new(0, 3, 0)
                bb.AlwaysOnTop = true
                bb.Parent = root

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1,0,1,0)
                lbl.BackgroundTransparency = 1
                lbl.TextColor3 = Color3.fromRGB(180, 100, 255)
                lbl.TextStrokeTransparency = 0
                lbl.Font = Enum.Font.GothamBold
                lbl.TextSize = 14
                lbl.Text = p.DisplayName
                lbl.Parent = bb

                table.insert(espObjects, bb)
            end
        end
    end
end

-- // UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SuckafreeHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = player.PlayerGui

-- Main window
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 580, 0, 420)
Main.Position = UDim2.new(0.5, -290, 0.5, -210)
Main.BackgroundColor3 = Color3.fromRGB(14, 12, 20)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local stroke = Instance.new("UIStroke", Main)
stroke.Color = Color3.fromRGB(120, 60, 220)
stroke.Thickness = 1.5

-- Title bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(20, 15, 32)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = Main
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 10)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -20, 1, 0)
TitleLabel.Position = UDim2.new(0, 15, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "✦ Suckafree Hub  |  Keystone"
TitleLabel.TextColor3 = Color3.fromRGB(200, 150, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

-- Close button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -38, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

-- Minimize button
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -72, 0, 5)
MinBtn.BackgroundColor3 = Color3.fromRGB(80, 60, 120)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.new(1,1,1)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 13
MinBtn.Parent = TitleBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local minimized = false
local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, 0, 1, -40)
ContentArea.Position = UDim2.new(0, 0, 0, 40)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = Main

MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    ContentArea.Visible = not minimized
    Main.Size = minimized and UDim2.new(0, 580, 0, 40) or UDim2.new(0, 580, 0, 420)
end)

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 150, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(18, 14, 28)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = ContentArea
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 8)

local SideLayout = Instance.new("UIListLayout", Sidebar)
SideLayout.Padding = UDim.new(0, 4)
SideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

Instance.new("UIPadding", Sidebar).PaddingTop = UDim.new(0, 10)

-- Page container
local PageContainer = Instance.new("Frame")
PageContainer.Size = UDim2.new(1, -160, 1, -10)
PageContainer.Position = UDim2.new(0, 155, 0, 5)
PageContainer.BackgroundTransparency = 1
PageContainer.Parent = ContentArea

-- Pages table
local Pages = {}
local ActiveTab = nil

local function createPage(name)
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(120, 60, 220)
    page.Visible = false
    page.Parent = PageContainer

    local layout = Instance.new("UIListLayout", page)
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    Instance.new("UIPadding", page).PaddingTop = UDim.new(0, 6)

    layout.Changed:Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
    end)

    Pages[name] = page
    return page
end

local tabColors = {
    active = Color3.fromRGB(100, 50, 180),
    inactive = Color3.fromRGB(28, 22, 42),
}

local function createTab(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 135, 0, 36)
    btn.BackgroundColor3 = tabColors.inactive
    btn.Text = icon .. "  " .. name
    btn.TextColor3 = Color3.fromRGB(180, 160, 220)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = Sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

    local pad = Instance.new("UIPadding", btn)
    pad.PaddingLeft = UDim.new(0, 12)

    btn.MouseButton1Click:Connect(function()
        if ActiveTab then
            ActiveTab.btn.BackgroundColor3 = tabColors.inactive
            ActiveTab.page.Visible = false
        end
        btn.BackgroundColor3 = tabColors.active
        Pages[name].Visible = true
        ActiveTab = {btn = btn, page = Pages[name]}
    end)

    return btn
end

-- Helper: Toggle button
local function createToggle(parent, labelText, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 40)
    frame.BackgroundColor3 = Color3.fromRGB(24, 18, 38)
    frame.BorderSizePixel = 0
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -60, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(210, 190, 240)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 44, 0, 24)
    toggle.Position = UDim2.new(1, -54, 0.5, -12)
    toggle.BackgroundColor3 = Color3.fromRGB(60, 50, 80)
    toggle.Text = ""
    toggle.Parent = frame
    Instance.new("UICorner", toggle).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = UDim2.new(0, 3, 0.5, -9)
    knob.BackgroundColor3 = Color3.fromRGB(160, 140, 200)
    knob.BorderSizePixel = 0
    knob.Parent = toggle
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local on = false
    toggle.MouseButton1Click:Connect(function()
        on = not on
        TweenService:Create(toggle, TweenInfo.new(0.2), {
            BackgroundColor3 = on and Color3.fromRGB(120, 60, 220) or Color3.fromRGB(60, 50, 80)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.2), {
            Position = on and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
        }):Play()
        callback(on)
    end)

    return frame
end

-- Helper: Button
local function createButton(parent, labelText, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 38)
    btn.BackgroundColor3 = Color3.fromRGB(80, 45, 140)
    btn.Text = labelText
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- Helper: Text input
local function createInput(parent, placeholder, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 40)
    frame.BackgroundColor3 = Color3.fromRGB(24, 18, 38)
    frame.BorderSizePixel = 0
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.72, 0, 1, -10)
    box.Position = UDim2.new(0, 10, 0, 5)
    box.BackgroundColor3 = Color3.fromRGB(35, 25, 55)
    box.PlaceholderText = placeholder
    box.PlaceholderColor3 = Color3.fromRGB(120, 100, 160)
    box.Text = ""
    box.TextColor3 = Color3.new(1,1,1)
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.ClearTextOnFocus = false
    box.Parent = frame
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

    local submit = Instance.new("TextButton")
    submit.Size = UDim2.new(0.24, 0, 1, -10)
    submit.Position = UDim2.new(0.75, 0, 0, 5)
    submit.BackgroundColor3 = Color3.fromRGB(100, 50, 180)
    submit.Text = "Set"
    submit.TextColor3 = Color3.new(1,1,1)
    submit.Font = Enum.Font.GothamBold
    submit.TextSize = 12
    submit.Parent = frame
    Instance.new("UICorner", submit).CornerRadius = UDim.new(0, 6)

    submit.MouseButton1Click:Connect(function()
        callback(box.Text)
    end)

    return frame
end

-- Helper: Section label
local function createSection(parent, text)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -10, 0, 28)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(180, 140, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = parent

    local pad = Instance.new("UIPadding", lbl)
    pad.PaddingLeft = UDim.new(0, 10)
    return lbl
end

-- // ==================== BUILD PAGES ====================

-- MAIN PAGE
local mainPage = createPage("Main")
createTab("Main", "⌂")
createSection(mainPage, "Player")
createToggle(mainPage, "Fly", function(v)
    State.Fly = v
    if v then enableFly() else disableFly() end
end)
createToggle(mainPage, "Noclip", function(v)
    State.Noclip = v
end)
createToggle(mainPage, "ESP", function(v)
    espEnabled = v
    if v then enableESP() else clearESP() end
end)
createSection(mainPage, "Speed")
createInput(mainPage, "Fly Speed (default 50)", function(val)
    local n = tonumber(val)
    if n then State.FlySpeed = n end
end)

-- TARGET PAGE
local targetPage = createPage("Target")
createTab("Target", "◎")
createSection(targetPage, "Teleport")
createInput(targetPage, "Player name to teleport to", function(val)
    teleportToPlayer(val)
end)
createToggle(targetPage, "Loop Teleport", function(v)
    loopTeleportActive = v
end)
createInput(targetPage, "Loop teleport target name", function(val)
    loopTeleportTarget = val
end)
createSection(targetPage, "View")
createToggle(targetPage, "Third Person Lock", function(v)
    player.CameraMode = v and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic
end)

-- ANIMATIONS / EMOTES PAGE
local animPage = createPage("Emotes")
createTab("Emotes", "♪")
createSection(animPage, "All Emotes")
for emoteName, emoteId in pairs(Emotes) do
    createButton(animPage, emoteName, function()
        playEmote(emoteId)
    end)
end
createButton(animPage, "Stop Animation", function()
    for _, track in ipairs(humanoid:GetPlayingAnimationTracks()) do
        track:Stop()
    end
end)

-- MISC PAGE
local miscPage = createPage("Misc")
createTab("Misc", "⚙")
createSection(miscPage, "Name Changer")
createInput(miscPage, "Enter new display name", function(val)
    changeName(val)
end)
createSection(miscPage, "Level Changer (Visual)")
createInput(miscPage, "Enter level number", function(val)
    changeLevel(val)
end)
createSection(miscPage, "Chat")
createToggle(miscPage, "Anti VC Ban (filter cuss words)", function(v)
    if v then
        -- Hook chat to filter bad words before sending
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            local args = {...}
            if method == "Chat" and self == player then
                args[1] = filterText(tostring(args[1]))
            end
            return oldNamecall(self, table.unpack(args))
        end)
    end
end)

-- SETTINGS PAGE
local settingsPage = createPage("Settings")
createTab("Settings", "✦")
createSection(settingsPage, "UI")
createToggle(settingsPage, "Show/Hide Hub (also RightAlt)", function(v)
    ContentArea.Visible = v
end)
createButton(settingsPage, "Reset Character", function()
    humanoid.Health = 0
end)
createButton(settingsPage, "Rejoin Server", function()
    local TeleportService = game:GetService("TeleportService")
    TeleportService:Teleport(game.PlaceId, player)
end)

-- // Activate first tab (Main)
do
    local firstBtn = Sidebar:FindFirstChildOfClass("TextButton")
    if firstBtn then firstBtn:MouseButton1Click() end
end

-- // Keybind: RightAlt to toggle UI
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightAlt then
        Main.Visible = not Main.Visible
    end
end)

-- // Character respawn support
player.CharacterAdded:Connect(function(char)
    character = char
    humanoid = char:WaitForChild("Humanoid")
    rootPart = char:WaitForChild("HumanoidRootPart")
    State.Fly = false
    State.Noclip = false
end)

print("✦ Suckafree Hub loaded | Press RightAlt to toggle UI")
