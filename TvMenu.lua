-- TvMenu | Monkey Tag [Roblox]
-- Executor: Synapse X / KRNL / Solara / Wave / Fluxus (any UNC-compatible)
-- UI: Rayfield
-- Author: TvMenu by Tvmanlol

-- ============================================================
--  RAYFIELD LOAD
-- ============================================================
local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

-- ============================================================
--  SERVICES + REFS
-- ============================================================
local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService   = game:GetService("TweenService")
local Workspace      = game:GetService("Workspace")

local lp            = Players.LocalPlayer
local cam           = Workspace.CurrentCamera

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

local speedMult   = 3      -- default speed multiplier
local armReach    = 50     -- default long-arms stud reach
local autoTagDelay = 0.5   -- seconds between auto-tag tps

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
--  SPEED
-- ============================================================
local origWalkSpeed = 16
RunService.Heartbeat:Connect(function()
    local hum = getHum()
    if not hum then return end

    if flags.speed then
        hum.WalkSpeed = origWalkSpeed * speedMult
    else
        if hum.WalkSpeed ~= origWalkSpeed then
            hum.WalkSpeed = origWalkSpeed
        end
    end
end)

-- ============================================================
--  FLY
-- ============================================================
local flyConn
local flyBV

local function startFly()
    local hrp = getHRP()
    if not hrp then return end

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(0, 0, 0)
    bg.Parent = hrp
    bg.Name = "__tvFlyGyro"

    flyBV = Instance.new("BodyVelocity")
    flyBV.Velocity = Vector3.zero
    flyBV.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    flyBV.Parent = hrp
    flyBV.Name = "__tvFlyBV"

    local flySpeed = 60

    flyConn = RunService.RenderStepped:Connect(function()
        if not flags.fly then return end
        local hrp2 = getHRP()
        if not hrp2 then return end

        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0,1,0) end

        flyBV.Velocity = dir.Magnitude > 0
            and dir.Unit * flySpeed
            or Vector3.zero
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

-- ============================================================
--  NOCLIP
-- ============================================================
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

-- ============================================================
--  ESP
-- ============================================================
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

    -- box highlight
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
    -- keep labels updated with distance
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local myHrp = getHRP()
            local bb = espFolder:FindFirstChild("__tvESP_" .. p.Name)
            if hrp and myHrp and bb then
                local dist = math.floor((hrp.Position - myHrp.Position).Magnitude)
                local lbl = bb:FindFirstChildOfClass("TextLabel")
                if lbl then
                    lbl.Text = p.Name .. "\n[" .. dist .. " studs]"
                end
            end
        end
    end
end)

-- ============================================================
--  AUTO-TAG (teleport to nearest player)
-- ============================================================
local autoTagThread

local function getClosestPlayer()
    local myHrp = getHRP()
    if not myHrp then return nil end
    local closest, closestDist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local d = (hrp.Position - myHrp.Position).Magnitude
                if d < closestDist then
                    closest = p
                    closestDist = d
                end
            end
        end
    end
    return closest
end

local function startAutoTag()
    autoTagThread = task.spawn(function()
        while flags.autotag do
            local target = getClosestPlayer()
            if target and target.Character then
                local hrp = target.Character:FindFirstChild("HumanoidRootPart")
                local myHrp = getHRP()
                if hrp and myHrp then
                    myHrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -2)
                end
            end
            task.wait(autoTagDelay)
        end
    end)
end

-- ============================================================
--  INFINITE JUMP
-- ============================================================
UserInputService.JumpRequest:Connect(function()
    if not flags.infjump then return end
    local hum = getHum()
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

-- ============================================================
--  ANTI-TAG (CFrame flicker when touched by another player)
-- ============================================================
-- Strategy: on touch by another player's character part → instantly
-- teleport self slightly up+forward to break contact
local antiTagConn

local function setupAntiTag()
    local char = getChar()
    if not char then return end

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

lp.CharacterAdded:Connect(function()
    task.wait(1)
    if flags.antitag then setupAntiTag() end
end)

-- ============================================================
--  LONG ARMS
-- ============================================================
-- Gorilla Tag / Monkey Tag style: arms reach via animation/HRP CFrame
-- On Roblox we do this by scaling the arm parts or via motor6d offset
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
                -- stretch arms along their primary axis
                local orig = origArmScales[name]
                part.Size = Vector3.new(orig.X, orig.Y * (armReach / 10), orig.Z)
            else
                if origArmScales[name] then
                    part.Size = origArmScales[name]
                end
            end
        end
    end

    -- Also adjust Motor6D C0/C1 offsets for LeftShoulder / RightShoulder
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if torso then
        for _, motor in ipairs(torso:GetChildren()) do
            if motor:IsA("Motor6D") then
                if motor.Name == "LeftShoulder" or motor.Name == "RightShoulder" then
                    if enabled then
                        motor.C1 = CFrame.new(0, armReach * 0.08, 0) * motor.C1
                    else
                        -- reset handled by part size restore above
                    end
                end
            end
        end
    end
end

lp.CharacterAdded:Connect(function()
    origArmScales = {}
    task.wait(1)
    if flags.longarms then applyLongArms(true) end
end)

-- ============================================================
--  RAYFIELD WINDOW
-- ============================================================
local Window = Rayfield:CreateWindow({
    Name            = "TvMenu | Monkey Tag",
    Icon            = 0,
    LoadingTitle    = "TvMenu",
    LoadingSubtitle = "by Tvmanlol",
    Theme           = "Default",
    DisableRayfieldPrompts = false,
    DisableBuildWarnings   = false,
    ConfigurationSaving = {
        Enabled  = true,
        FileName = "TvMenuMonkeyTag"
    },
    KeySystem = false,
})

-- ============================================================
--  TAB: MOVEMENT
-- ============================================================
local MovTab = Window:CreateTab("Movement", 4483362458)

MovTab:CreateToggle({
    Name         = "Speed Hack",
    CurrentValue = false,
    Flag         = "SpeedToggle",
    Callback     = function(val)
        flags.speed = val
    end,
})

MovTab:CreateSlider({
    Name         = "Speed Multiplier",
    Range        = {1, 20},
    Increment    = 0.5,
    Suffix       = "x",
    CurrentValue = 3,
    Flag         = "SpeedMult",
    Callback     = function(val)
        speedMult = val
    end,
})

MovTab:CreateToggle({
    Name         = "Fly",
    CurrentValue = false,
    Flag         = "FlyToggle",
    Callback     = function(val)
        flags.fly = val
        if val then startFly() else stopFly() end
    end,
})

MovTab:CreateToggle({
    Name         = "Noclip",
    CurrentValue = false,
    Flag         = "NoclipToggle",
    Callback     = function(val)
        flags.noclip = val
    end,
})

MovTab:CreateToggle({
    Name         = "Infinite Jump",
    CurrentValue = false,
    Flag         = "InfJumpToggle",
    Callback     = function(val)
        flags.infjump = val
    end,
})

-- ============================================================
--  TAB: COMBAT
-- ============================================================
local CombatTab = Window:CreateTab("Combat", 4483362458)

CombatTab:CreateToggle({
    Name         = "Auto Tag (TP to nearest)",
    CurrentValue = false,
    Flag         = "AutoTagToggle",
    Callback     = function(val)
        flags.autotag = val
        if val then startAutoTag() end
    end,
})

CombatTab:CreateSlider({
    Name         = "Auto Tag Delay",
    Range        = {0.1, 3},
    Increment    = 0.1,
    Suffix       = "s",
    CurrentValue = 0.5,
    Flag         = "AutoTagDelay",
    Callback     = function(val)
        autoTagDelay = val
    end,
})

CombatTab:CreateToggle({
    Name         = "Anti-Tag",
    CurrentValue = false,
    Flag         = "AntiTagToggle",
    Callback     = function(val)
        flags.antitag = val
        if val then
            setupAntiTag()
        else
            if antiTagConn then
                antiTagConn:Disconnect()
                antiTagConn = nil
            end
        end
    end,
})

CombatTab:CreateToggle({
    Name         = "Long Arms",
    CurrentValue = false,
    Flag         = "LongArmsToggle",
    Callback     = function(val)
        flags.longarms = val
        applyLongArms(val)
    end,
})

CombatTab:CreateSlider({
    Name         = "Arm Reach",
    Range        = {10, 100},
    Increment    = 5,
    Suffix       = " studs",
    CurrentValue = 50,
    Flag         = "ArmReach",
    Callback     = function(val)
        armReach = val
        if flags.longarms then applyLongArms(true) end
    end,
})

-- ============================================================
--  TAB: VISUALS
-- ============================================================
local VisTab = Window:CreateTab("Visuals", 4483362458)

VisTab:CreateToggle({
    Name         = "ESP (Name + Box + Distance)",
    CurrentValue = false,
    Flag         = "ESPToggle",
    Callback     = function(val)
        flags.esp = val
        refreshESP()
    end,
})

-- ============================================================
--  TAB: MISC
-- ============================================================
local MiscTab = Window:CreateTab("Misc", 4483362458)

MiscTab:CreateButton({
    Name     = "Teleport to Spawn",
    Callback = function()
        local hrp = getHRP()
        if not hrp then return end
        local spawn = Workspace:FindFirstChild("SpawnLocation")
            or Workspace:FindFirstChildOfClass("SpawnLocation")
        if spawn then
            hrp.CFrame = spawn.CFrame + Vector3.new(0, 5, 0)
        else
            hrp.CFrame = CFrame.new(0, 10, 0)
        end
    end,
})

MiscTab:CreateButton({
    Name     = "Reset Character",
    Callback = function()
        local hum = getHum()
        if hum then hum.Health = 0 end
    end,
})

MiscTab:CreateButton({
    Name     = "Rejoin Server",
    Callback = function()
        local TS = game:GetService("TeleportService")
        TS:Teleport(game.PlaceId, lp)
    end,
})

-- ============================================================
--  NOTIFICATION ON LOAD
-- ============================================================
Rayfield:Notify({
    Title    = "TvMenu Loaded",
    Content  = "Monkey Tag menu ready. Toggle features in the tabs.",
    Duration = 5,
    Image    = 4483362458,
})

-- ============================================================
--  CLEANUP ON CHAR RELOAD
-- ============================================================
lp.CharacterAdded:Connect(function()
    origArmScales = {}
    task.wait(1)
    if flags.fly then startFly() end
    if flags.antitag then setupAntiTag() end
    if flags.longarms then applyLongArms(true) end
end)
