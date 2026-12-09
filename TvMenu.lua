-- TvMenu | Monkey Tag [Roblox]
-- Executor: Solara / Wave / KRNL / Synapse X (PC or Quest via Link/Air Link)
-- UI: Custom Wrist Menu (VR) + Rayfield fallback (PC)
-- Toggle menu: [Z] on keyboard  |  [X button] on VR controller
-- VR Fly controls: Left thumbstick = move, Right thumbstick Y = up/down
-- Author: TvMenu by Tvmanlol

-- ============================================================
--  SERVICES + REFS
-- ============================================================
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local Workspace        = game:GetService("Workspace")
local VRService        = game:GetService("VRService")
local StarterGui       = game:GetService("StarterGui")

local lp  = Players.LocalPlayer
local cam = Workspace.CurrentCamera

-- ============================================================
--  STATE FLAGS
-- ============================================================
local flags = {
    speed       = false,
    fly         = false,
    noclip      = false,
    esp         = false,
    autotag     = false,
    infjump     = false,
    antitag     = false,
    longarms    = false,
}

local speedMult    = 3
local armReach     = 50
local autoTagDelay = 0.5
local menuVisible  = true

local isVR = VRService.VREnabled

-- ============================================================
--  HELPERS
-- ============================================================
local function getChar()
    return lp.Character
end

local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

-- ============================================================
--  FEATURE IMPLEMENTATIONS (unchanged logic)
-- ============================================================

-- SPEED
local origWalkSpeed = 16
RunService.Heartbeat:Connect(function()
    local hum = getHum()
    if not hum then return end
    if flags.speed then
        hum.WalkSpeed = origWalkSpeed * speedMult
    else
        if hum.WalkSpeed ~= origWalkSpeed then
            -- only reset if we were the ones changing it
        end
        hum.WalkSpeed = origWalkSpeed
    end
end)

-- FLY
local flyConn, flyBV, flyBG
local flySpeed = 50

local function startFly()
    stopFly()
    local hrp = getHRP()
    if not hrp then return end

    flyBG = Instance.new("BodyGyro")
    flyBG.Name = "__tvFlyGyro"
    flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    flyBG.P = 9e4
    flyBG.Parent = hrp

    flyBV = Instance.new("BodyVelocity")
    flyBV.Name = "__tvFlyBV"
    flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = hrp

    flyConn = RunService.RenderStepped:Connect(function()
        if not flags.fly then return end
        local hrp = getHRP()
        if not hrp or not flyBV or not flyBG then return end

        flyBG.CFrame = cam.CFrame

        local dir = Vector3.zero

        if isVR then
            local leftX  = UserInputService:GetAnalogMovement(Enum.KeyCode.Thumbstick1).X
            local leftY  = UserInputService:GetAnalogMovement(Enum.KeyCode.Thumbstick1).Y
            local rightY = UserInputService:GetAnalogMovement(Enum.KeyCode.Thumbstick2).Y

            local look  = cam.CFrame.LookVector
            local right = cam.CFrame.RightVector
            look  = Vector3.new(look.X, 0, look.Z)
            right = Vector3.new(right.X, 0, right.Z)
            if look.Magnitude > 0 then look = look.Unit end
            if right.Magnitude > 0 then right = right.Unit end

            dir += look  * leftY
            dir += right * leftX
            dir += Vector3.new(0, 1, 0) * rightY

            if dir.Magnitude < 0.15 then dir = Vector3.zero end
        else
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0,1,0) end
        end

        flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * flySpeed or Vector3.zero
    end)

    local hum = getHum()
    if hum then hum.PlatformStand = true end
end

local function stopFly()
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    local hrp = getHRP()
    if hrp then
        local bg = hrp:FindFirstChild("__tvFlyGyro")
        local bv = hrp:FindFirstChild("__tvFlyBV")
        if bg then bg:Destroy() end
        if bv then bv:Destroy() end
    end
    local hum = getHum()
    if hum then hum.PlatformStand = false end
end

-- NOCLIP
RunService.Stepped:Connect(function()
    if not flags.noclip then return end
    local char = getChar()
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            v.CanCollide = false
        end
    end
end)

-- ESP
local espFolder = Instance.new("Folder")
espFolder.Name = "__tvESP"
espFolder.Parent = cam

local function makeESPFor(player)
    if player == lp then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local bb = Instance.new("BillboardGui")
    bb.Name = "__tvESP_" .. player.Name
    bb.Adornee = hrp
    bb.AlwaysOnTop = true
    bb.Size = UDim2.new(0, 100, 0, 40)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.Parent = espFolder

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 80, 80)
    label.TextStrokeTransparency = 0
    label.TextStrokeColor3 = Color3.new(0,0,0)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Text = player.Name
    label.Parent = bb

    local hl = Instance.new("SelectionBox")
    hl.Name = "__tvESPBox_" .. player.Name
    hl.Adornee = char
    hl.Color3 = Color3.fromRGB(255, 50, 50)
    hl.LineThickness = 0.05
    hl.SurfaceTransparency = 0.7
    hl.SurfaceColor3 = Color3.fromRGB(255, 50, 50)
    hl.Parent = espFolder
end

local function clearESP()
    espFolder:ClearAllChildren()
end

local function refreshESP()
    clearESP()
    if not flags.esp then return end
    for _, p in ipairs(Players:GetPlayers()) do
        makeESPFor(p)
    end
end

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(1)
        if flags.esp then makeESPFor(p) end
    end)
end)

RunService.Heartbeat:Connect(function()
    if not flags.esp then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local myHrp = getHRP()
            local bb = espFolder:FindFirstChild("__tvESP_" .. p.Name)
            if hrp and myHrp and bb then
                local dist = math.floor((hrp.Position - myHrp.Position).Magnitude)
                local label = bb:FindFirstChildOfClass("TextLabel")
                if label then
                    label.Text = p.Name .. " [" .. dist .. "]"
                end
            end
        end
    end
end)

-- AUTO TAG
local autoTagThread
local function startAutoTag()
    if autoTagThread then task.cancel(autoTagThread) end
    autoTagThread = task.spawn(function()
        while flags.autotag do
            local myHrp = getHRP()
            if myHrp then
                local closest, closestDist = nil, math.huge
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= lp and p.Character then
                        local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local d = (hrp.Position - myHrp.Position).Magnitude
                            if d < closestDist then
                                closestDist = d
                                closest = hrp
                            end
                        end
                    end
                end
                if closest then
                    myHrp.CFrame = closest.CFrame * CFrame.new(0, 0, 2)
                end
            end
            task.wait(autoTagDelay)
        end
    end)
end

-- INFINITE JUMP
UserInputService.JumpRequest:Connect(function()
    if not flags.infjump then return end
    local hum = getHum()
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

-- ANTI-TAG
local antiTagConn
local function setupAntiTag()
    local char = getChar()
    if not char then return end
    if antiTagConn then antiTagConn:Disconnect() end
    antiTagConn = char.Touched:Connect(function(hit)
        if not flags.antitag then return end
        local hitPlayer = Players:GetPlayerFromCharacter(hit.Parent)
        if hitPlayer and hitPlayer ~= lp then
            local hrp = getHRP()
            if hrp then
                hrp.CFrame = hrp.CFrame * CFrame.new(0, 3, -5)
            end
        end
    end)
end

-- LONG ARMS
local origArmScales = {}
local function applyLongArms(enabled)
    local char = getChar()
    if not char then return end

    local armParts = {
        "LeftUpperArm", "LeftLowerArm", "LeftHand",
        "RightUpperArm", "RightLowerArm", "RightHand"
    }

    for _, name in ipairs(armParts) do
        local part = char:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            if enabled then
                if not origArmScales[name] then
                    origArmScales[name] = part.Size
                end
                local orig = origArmScales[name]
                part.Size = Vector3.new(orig.X, orig.Y * (armReach / 10), orig.Z)
            else
                if origArmScales[name] then
                    part.Size = origArmScales[name]
                end
            end
        end
    end
end

-- ============================================================
--  WRIST MENU (VR) - Blood Red style (Seralyth-inspired)
-- ============================================================
local wristMenu = {
    part = nil,
    gui = nil,
    buttons = {},
    visible = true,
    updateConn = nil,
}

-- Blood red palette
local COL = {
    bg          = Color3.fromRGB(18, 4, 6),       -- near-black red
    panel       = Color3.fromRGB(28, 6, 8),
    titleBar    = Color3.fromRGB(90, 8, 12),      -- deep blood
    accent      = Color3.fromRGB(180, 20, 30),    -- blood red
    accentBright= Color3.fromRGB(255, 40, 50),
    button      = Color3.fromRGB(40, 8, 10),
    buttonHover = Color3.fromRGB(70, 12, 16),
    buttonOn    = Color3.fromRGB(140, 15, 25),    -- active = blood
    text        = Color3.fromRGB(255, 230, 230),
    textDim     = Color3.fromRGB(200, 160, 160),
    stroke      = Color3.fromRGB(120, 20, 30),
}

local function createWristButton(parent, text, order, callback)
    local btn = Instance.new("TextButton")
    btn.Name = text
    btn.Size = UDim2.new(1, -10, 0, 30)
    btn.Position = UDim2.new(0, 5, 0, 34 + (order - 1) * 34)
    btn.BackgroundColor3 = COL.button
    btn.BorderSizePixel = 0
    btn.Text = "  " .. text
    btn.TextColor3 = COL.text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = COL.stroke
    stroke.Thickness = 1.2
    stroke.Transparency = 0.35
    stroke.Parent = btn

    -- left accent bar (like Seralyth style)
    local accent = Instance.new("Frame")
    accent.Name = "Accent"
    accent.Size = UDim2.new(0, 4, 1, 0)
    accent.Position = UDim2.new(0, 0, 0, 0)
    accent.BackgroundColor3 = COL.accent
    accent.BorderSizePixel = 0
    accent.Parent = btn

    local accentCorner = Instance.new("UICorner")
    accentCorner.CornerRadius = UDim.new(0, 5)
    accentCorner.Parent = accent

    btn.MouseEnter:Connect(function()
        if not btn:GetAttribute("Active") then
            btn.BackgroundColor3 = COL.buttonHover
        end
    end)
    btn.MouseLeave:Connect(function()
        if not btn:GetAttribute("Active") then
            btn.BackgroundColor3 = COL.button
        end
    end)

    btn.MouseButton1Click:Connect(function()
        callback(btn)
    end)

    return btn
end

local function setButtonState(btn, active)
    btn:SetAttribute("Active", active)
    if active then
        btn.BackgroundColor3 = COL.buttonOn
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        local accent = btn:FindFirstChild("Accent")
        if accent then accent.BackgroundColor3 = COL.accentBright end
    else
        btn.BackgroundColor3 = COL.button
        btn.TextColor3 = COL.text
        local accent = btn:FindFirstChild("Accent")
        if accent then accent.BackgroundColor3 = COL.accent end
    end
end

local function createWristMenu()
    if wristMenu.part then
        wristMenu.part:Destroy()
    end
    if wristMenu.updateConn then
        wristMenu.updateConn:Disconnect()
        wristMenu.updateConn = nil
    end

    -- Physical panel
    local part = Instance.new("Part")
    part.Name = "__TvWristMenu"
    part.Size = Vector3.new(0.72, 1.35, 0.035)
    part.Transparency = 0.05
    part.Color = COL.bg
    part.Material = Enum.Material.SmoothPlastic
    part.CanCollide = false
    part.Anchored = true
    part.CastShadow = false
    part.Parent = Workspace

    local gui = Instance.new("SurfaceGui")
    gui.Name = "WristGui"
    gui.Face = Enum.NormalId.Front
    gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud = 130
    gui.LightInfluence = 0
    gui.AlwaysOnTop = true
    gui.Parent = part

    -- Main background
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = COL.panel
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local frameCorner = Instance.new("UICorner")
    frameCorner.CornerRadius = UDim.new(0, 8)
    frameCorner.Parent = frame

    local frameStroke = Instance.new("UIStroke")
    frameStroke.Color = COL.accent
    frameStroke.Thickness = 2
    frameStroke.Transparency = 0.25
    frameStroke.Parent = frame

    -- Title bar (blood red)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 32)
    title.BackgroundColor3 = COL.titleBar
    title.BorderSizePixel = 0
    title.Text = "  TvMenu  |  Monkey Tag"
    title.TextColor3 = Color3.fromRGB(255, 200, 200)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 8)
    titleCorner.Parent = title

    -- subtle bottom line under title
    local titleLine = Instance.new("Frame")
    titleLine.Size = UDim2.new(1, 0, 0, 2)
    titleLine.Position = UDim2.new(0, 0, 1, -2)
    titleLine.BackgroundColor3 = COL.accentBright
    titleLine.BorderSizePixel = 0
    titleLine.Parent = title

    -- Buttons (clean vertical list like the reference)
    local buttons = {}

    buttons.speed = createWristButton(frame, "Speed  [OFF]", 1, function(btn)
        flags.speed = not flags.speed
        btn.Text = flags.speed and "  Speed  [ON]" or "  Speed  [OFF]"
        setButtonState(btn, flags.speed)
    end)

    buttons.fly = createWristButton(frame, "Fly  [OFF]", 2, function(btn)
        flags.fly = not flags.fly
        btn.Text = flags.fly and "  Fly  [ON]" or "  Fly  [OFF]"
        setButtonState(btn, flags.fly)
        if flags.fly then startFly() else stopFly() end
    end)

    buttons.noclip = createWristButton(frame, "Noclip  [OFF]", 3, function(btn)
        flags.noclip = not flags.noclip
        btn.Text = flags.noclip and "  Noclip  [ON]" or "  Noclip  [OFF]"
        setButtonState(btn, flags.noclip)
    end)

    buttons.infjump = createWristButton(frame, "Inf Jump  [OFF]", 4, function(btn)
        flags.infjump = not flags.infjump
        btn.Text = flags.infjump and "  Inf Jump  [ON]" or "  Inf Jump  [OFF]"
        setButtonState(btn, flags.infjump)
    end)

    buttons.autotag = createWristButton(frame, "Auto Tag  [OFF]", 5, function(btn)
        flags.autotag = not flags.autotag
        btn.Text = flags.autotag and "  Auto Tag  [ON]" or "  Auto Tag  [OFF]"
        setButtonState(btn, flags.autotag)
        if flags.autotag then startAutoTag() end
    end)

    buttons.antitag = createWristButton(frame, "Anti-Tag  [OFF]", 6, function(btn)
        flags.antitag = not flags.antitag
        btn.Text = flags.antitag and "  Anti-Tag  [ON]" or "  Anti-Tag  [OFF]"
        setButtonState(btn, flags.antitag)
        if flags.antitag then setupAntiTag() end
    end)

    buttons.longarms = createWristButton(frame, "Long Arms  [OFF]", 7, function(btn)
        flags.longarms = not flags.longarms
        btn.Text = flags.longarms and "  Long Arms  [ON]" or "  Long Arms  [OFF]"
        setButtonState(btn, flags.longarms)
        applyLongArms(flags.longarms)
    end)

    buttons.esp = createWristButton(frame, "ESP  [OFF]", 8, function(btn)
        flags.esp = not flags.esp
        btn.Text = flags.esp and "  ESP  [ON]" or "  ESP  [OFF]"
        setButtonState(btn, flags.esp)
        refreshESP()
    end)

    buttons.spawn = createWristButton(frame, "Teleport Spawn", 9, function(btn)
        local hrp = getHRP()
        if not hrp then return end
        local spawn = Workspace:FindFirstChild("SpawnLocation") or Workspace:FindFirstChildOfClass("SpawnLocation")
        if spawn then
            hrp.CFrame = spawn.CFrame + Vector3.new(0, 5, 0)
        else
            hrp.CFrame = CFrame.new(0, 10, 0)
        end
    end)

    buttons.reset = createWristButton(frame, "Reset Character", 10, function(btn)
        local hum = getHum()
        if hum then hum.Health = 0 end
    end)

    wristMenu.part = part
    wristMenu.gui = gui
    wristMenu.buttons = buttons
    wristMenu.visible = true

    -- Drive menu to left hand every frame
    wristMenu.updateConn = RunService.RenderStepped:Connect(function()
        if not wristMenu.part or not wristMenu.part.Parent then return end

        if not menuVisible then
            wristMenu.part.Transparency = 1
            wristMenu.gui.Enabled = false
            return
        end

        wristMenu.part.Transparency = 0.05
        wristMenu.gui.Enabled = true

        local cf
        if isVR and VRService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand) then
            local leftHandCF = VRService:GetUserCFrame(Enum.UserCFrame.LeftHand)
            cf = cam.CFrame * leftHandCF
        else
            local char = getChar()
            local leftHand = char and (char:FindFirstChild("LeftHand") or char:FindFirstChild("Left Arm"))
            if leftHand then
                cf = leftHand.CFrame
            else
                cf = cam.CFrame * CFrame.new(-0.55, -0.25, -1.15)
            end
        end

        -- Offset so the panel sits on the inner wrist, face toward player
        local offset = CFrame.new(0.18, 0.08, 0.14) * CFrame.Angles(math.rad(-12), math.rad(95), math.rad(5))
        wristMenu.part.CFrame = cf * offset
    end)
end

local function toggleWristMenu()
    menuVisible = not menuVisible
    if wristMenu.part then
        wristMenu.part.Transparency = menuVisible and 0.05 or 1
        if wristMenu.gui then
            wristMenu.gui.Enabled = menuVisible
        end
    end
end

--  INPUT TOGGLES
-- ============================================================
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Z then
        if isVR then
            toggleWristMenu()
        else
            -- Rayfield toggle handled later
            if _G.TvMenu_ToggleRayfield then
                _G.TvMenu_ToggleRayfield()
            end
        end
    end
    if input.KeyCode == Enum.KeyCode.ButtonX then
        toggleWristMenu()
    end
end)

-- ============================================================
--  INIT UI
-- ============================================================
if isVR then
    -- Pure wrist menu for VR
    createWristMenu()

    -- Recreate on character respawn so it stays attached
    lp.CharacterAdded:Connect(function()
        task.wait(1.5)
        createWristMenu()
        if flags.fly then startFly() end
        if flags.antitag then setupAntiTag() end
        if flags.longarms then applyLongArms(true) end
    end)

    -- Notify
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "TvMenu [VR]",
            Text = "Wrist menu on left hand • X button to toggle",
            Duration = 6
        })
    end)
else
    -- PC fallback → load Rayfield
    local success, Rayfield = pcall(function()
        return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
    end)

    if success and Rayfield then
        local Window = Rayfield:CreateWindow({
            Name            = "TvMenu | Monkey Tag",
            LoadingTitle    = "TvMenu",
            LoadingSubtitle = "by Tvmanlol",
            Theme           = "Default",
            ConfigurationSaving = {
                Enabled  = true,
                FileName = "TvMenuMonkeyTag"
            },
            KeySystem = false,
        })

        local MovTab = Window:CreateTab("Movement", 4483362458)

        MovTab:CreateToggle({
            Name = "Speed Hack",
            CurrentValue = false,
            Callback = function(val) flags.speed = val end,
        })
        MovTab:CreateSlider({
            Name = "Speed Multiplier",
            Range = {1, 20},
            Increment = 0.5,
            Suffix = "x",
            CurrentValue = 3,
            Callback = function(val) speedMult = val end,
        })
        MovTab:CreateToggle({
            Name = "Fly",
            CurrentValue = false,
            Callback = function(val)
                flags.fly = val
                if val then startFly() else stopFly() end
            end,
        })
        MovTab:CreateToggle({
            Name = "Noclip",
            CurrentValue = false,
            Callback = function(val) flags.noclip = val end,
        })
        MovTab:CreateToggle({
            Name = "Infinite Jump",
            CurrentValue = false,
            Callback = function(val) flags.infjump = val end,
        })

        local CombatTab = Window:CreateTab("Combat", 4483362458)
        CombatTab:CreateToggle({
            Name = "Auto Tag",
            CurrentValue = false,
            Callback = function(val)
                flags.autotag = val
                if val then startAutoTag() end
            end,
        })
        CombatTab:CreateSlider({
            Name = "Auto Tag Delay",
            Range = {0.1, 3},
            Increment = 0.1,
            Suffix = "s",
            CurrentValue = 0.5,
            Callback = function(val) autoTagDelay = val end,
        })
        CombatTab:CreateToggle({
            Name = "Anti-Tag",
            CurrentValue = false,
            Callback = function(val)
                flags.antitag = val
                if val then setupAntiTag() end
            end,
        })
        CombatTab:CreateToggle({
            Name = "Long Arms",
            CurrentValue = false,
            Callback = function(val)
                flags.longarms = val
                applyLongArms(val)
            end,
        })
        CombatTab:CreateSlider({
            Name = "Arm Reach",
            Range = {10, 100},
            Increment = 5,
            Suffix = " studs",
            CurrentValue = 50,
            Callback = function(val)
                armReach = val
                if flags.longarms then applyLongArms(true) end
            end,
        })

        local VisualTab = Window:CreateTab("Visuals", 4483362458)
        VisualTab:CreateToggle({
            Name = "ESP",
            CurrentValue = false,
            Callback = function(val)
                flags.esp = val
                refreshESP()
            end,
        })

        local MiscTab = Window:CreateTab("Misc", 4483362458)
        MiscTab:CreateButton({
            Name = "Teleport to Spawn",
            Callback = function()
                local hrp = getHRP()
                if not hrp then return end
                local spawn = Workspace:FindFirstChild("SpawnLocation") or Workspace:FindFirstChildOfClass("SpawnLocation")
                if spawn then
                    hrp.CFrame = spawn.CFrame + Vector3.new(0, 5, 0)
                else
                    hrp.CFrame = CFrame.new(0, 10, 0)
                end
            end,
        })
        MiscTab:CreateButton({
            Name = "Reset Character",
            Callback = function()
                local hum = getHum()
                if hum then hum.Health = 0 end
            end,
        })
        MiscTab:CreateButton({
            Name = "Rejoin Server",
            Callback = function()
                game:GetService("TeleportService"):Teleport(game.PlaceId, lp)
            end,
        })

        _G.TvMenu_ToggleRayfield = function()
            Window:Toggle()
        end

        Rayfield:Notify({
            Title = "TvMenu Loaded [PC]",
            Content = "Z = toggle menu | WASD + Space/Ctrl = fly",
            Duration = 6,
        })
    else
        warn("[TvMenu] Failed to load Rayfield – wrist menu will still work if you enable VR")
    end
end

-- Character cleanup / re-apply
lp.CharacterAdded:Connect(function()
    origArmScales = {}
    task.wait(1)
    if flags.fly then startFly() end
    if flags.antitag then setupAntiTag() end
    if flags.longarms then applyLongArms(true) end
end)

print("[TvMenu] Loaded • VR Wrist Menu:", isVR)
