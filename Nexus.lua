--[[
    Nexus Reanimator v2.0
    Advanced character reanimation system with enhanced compatibility
    Built for modern Roblox executors
]]

local UI = (gethui and gethui()) or (cloneref and cloneref(game:GetService("CoreGui"))) or 
          (pcall(function() return game:GetService("CoreGui").Parent end) and game:GetService("CoreGui")) or 
          game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")

-- Enhanced UI with better visuals and responsive design
local function LoadUi(seconds)
    local ScreenGui = Instance.new("ScreenGui")
    local Frame = Instance.new("Frame")
    local UICorner = Instance.new("UICorner")
    local UIGradient = Instance.new("UIGradient")
    local UIStroke = Instance.new("UIStroke")
    local TextLabel = Instance.new("TextLabel")
    local TextLabel_2 = Instance.new("TextLabel")
    local ProgressBar = Instance.new("Frame")
    local ProgressFill = Instance.new("Frame")
    
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.Parent = UI
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Main Frame
    Frame.Parent = ScreenGui
    Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    Frame.BorderSizePixel = 0
    Frame.Size = UDim2.new(0, 450, 0, 100)
    Frame.Position = UDim2.new(0.5, -225, 0.02, 0)
    
    UICorner.Parent = Frame
    UICorner.CornerRadius = UDim.new(0, 12)
    
    UIGradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(100, 150, 255)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(70, 100, 200))
    }
    UIGradient.Rotation = 45
    UIGradient.Parent = Frame
    
    UIStroke.Parent = Frame
    UIStroke.Color = Color3.fromRGB(150, 150, 200)
    UIStroke.Thickness = 1.5
    
    -- Title Text
    TextLabel.Parent = Frame
    TextLabel.BackgroundTransparency = 1
    TextLabel.Position = UDim2.new(0, 0, 0, 10)
    TextLabel.Size = UDim2.new(1, 0, 0, 40)
    TextLabel.Font = Enum.Font.GothamBold
    TextLabel.Text = "Nexus Reanimator v2.0"
    TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel.TextSize = 24
    
    -- Status Text
    TextLabel_2.Parent = Frame
    TextLabel_2.BackgroundTransparency = 1
    TextLabel_2.Position = UDim2.new(0, 0, 0, 55)
    TextLabel_2.Size = UDim2.new(1, 0, 0, 30)
    TextLabel_2.Font = Enum.Font.Gotham
    TextLabel_2.Text = string.format("Initializing in %.1f seconds...", seconds)
    TextLabel_2.TextColor3 = Color3.fromRGB(200, 200, 255)
    TextLabel_2.TextSize = 16
    
    -- Progress Bar
    ProgressBar.Parent = Frame
    ProgressBar.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    ProgressBar.BorderSizePixel = 0
    ProgressBar.Size = UDim2.new(0.9, 0, 0, 4)
    ProgressBar.Position = UDim2.new(0.05, 0, 0, 88)
    
    local BarCorner = Instance.new("UICorner")
    BarCorner.Parent = ProgressBar
    BarCorner.CornerRadius = UDim.new(0, 2)
    
    ProgressFill.Parent = ProgressBar
    ProgressFill.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
    ProgressFill.BorderSizePixel = 0
    ProgressFill.Size = UDim2.new(0, 0, 1, 0)
    
    local FillCorner = Instance.new("UICorner")
    FillCorner.Parent = ProgressFill
    FillCorner.CornerRadius = UDim.new(0, 2)
    
    -- Animate progress bar
    local startTime = tick()
    local updateConnection
    
    updateConnection = game:GetService("RunService").RenderStepped:Connect(function()
        local elapsed = tick() - startTime
        local progress = math.min(1, elapsed / seconds)
        ProgressFill.Size = UDim2.new(progress, 0, 1, 0)
        TextLabel_2.Text = string.format("Loading in %.1f seconds...", seconds - elapsed)
        
        if progress >= 1 then
            updateConnection:Disconnect()
            task.delay(1.5, function()
                ScreenGui:Destroy()
            end)
        end
    end)
end

-- Safe simulation radius handler
local setsimulationradius = setsimulationradius or (function(Radius, maxRadius)
    local LocalPlayer = game:GetService("Players").LocalPlayer
    local success, err = pcall(function()
        LocalPlayer.SimulationRadius = Radius
        if maxRadius then
            LocalPlayer.MaximumSimulationRadius = maxRadius
        end
    end)
    if not success then
        warn("Failed to set simulation radius:", err)
    end
end)

-- Enhanced metatable handling with fallbacks
local gameIndex, gameNewIndex, CFrameIndex, CFrameMul, CFrameAdd, Vector3Mul
local emptyCFrame = CFrame.new()
local vector3zero = Vector3.zero
local getrawmetatableWorks = false

-- Safe metatable extraction
local function safeGetRawMetatable(obj)
    if getrawmetatable then
        local success, result = pcall(getrawmetatable, obj)
        if success and result then
            return result
        end
    end
    return nil
end

local gameMeta = safeGetRawMetatable(game)
if gameMeta then
    gameIndex = gameMeta.__index
    gameNewIndex = gameMeta.__newindex
    getrawmetatableWorks = true
end

local cframeMeta = safeGetRawMetatable(emptyCFrame)
if cframeMeta then
    CFrameIndex = cframeMeta.__index
    CFrameMul = cframeMeta.__mul
    CFrameAdd = cframeMeta.__add
end

local vectorMeta = safeGetRawMetatable(vector3zero)
if vectorMeta then
    Vector3Mul = vectorMeta.__mul
end

-- Fallback methods
if not getrawmetatableWorks then
    local debug_info = debug.info
    
    pcall(function()
        return game[{}]
    end, function()
        gameIndex = debug_info(2, "f")
    end)
    
    pcall(function()
        game[{}] = {}
    end, function()
        gameNewIndex = debug_info(2, "f")
    end)
    
    pcall(function()
        return emptyCFrame[{}]
    end, function()
        CFrameIndex = debug_info(2, "f")
    end)
end

-- Default fallbacks
gameIndex = gameIndex or function(self, key) return self[key] end
gameNewIndex = gameNewIndex or function(self, key, new) self[key] = new end
CFrameIndex = CFrameIndex or function(self, key) return self[key] end
CFrameMul = CFrameMul or function(a, b) return a * b end
CFrameAdd = CFrameAdd or function(a, b) return a + b end
Vector3Mul = Vector3Mul or function(a, b) return a * b end

-- Enhanced configuration system
local NexusConfig = {
    UseDefaultAnimations = getgenv().Nexus_DefaultAnims or false,
    TransparencyLevel = getgenv().Nexus_Transparency or 1,
    DisableCharacterScripts = getgenv().Nexus_DisableScripts ~= false,
    FakeCharacterCollisions = getgenv().Nexus_FakeCollisions or false,
    ParentRealToFake = getgenv().Nexus_ParentRealToFake or false,
    RespawnCharacter = getgenv().Nexus_Respawn ~= false,
    InstantRespawn = getgenv().Nexus_InstantRespawn or false,
    HideRootPart = getgenv().Nexus_HideRoot or false,
    PermaDeathFake = getgenv().Nexus_PermaDeath ~= false,
    R15Mode = getgenv().Nexus_R15 or false,
    ClickFling = getgenv().Nexus_ClickFling or false,
    DisplayMode = getgenv().Nexus_DisplayMode or 1,
    RespawnMode = getgenv().Nexus_RespawnMode or "BreakJoints",
    ExcludeFromTransparency = getgenv().Nexus_ExcludeNames or {},
    CustomAnimations = getgenv().Nexus_CustomAnims or nil
}

-- Initialize
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

if not LocalPlayer.Character then
    LocalPlayer.CharacterAdded:Wait()
end

-- Load UI
LoadUi(Players.RespawnTime)

-- Helper functions
local function safeCall(func, ...)
    local success, result = pcall(func, ...)
    if not success then
        warn("Error in reanimator:", result)
        return nil
    end
    return result
end

local function cleanCharacter(character)
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        local animator = humanoid:FindFirstChildWhichIsA("Animator")
        if animator then
            animator:Destroy()
        end
    end
    
    local animate = character:FindFirstChild("Animate")
    if animate then
        animate:Destroy()
    end
end

-- Create fake character
local originalChar = LocalPlayer.Character
originalChar.Archivable = true

local fakeChar = originalChar:Clone()
fakeChar.Name = LocalPlayer.Name .. "_Nexus_Fake"
fakeChar.Parent = workspace

-- Configure humanoid
local fakeHumanoid = fakeChar:WaitForChild("Humanoid")
fakeHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
fakeHumanoid.PlatformStand = true
fakeHumanoid.AutoRotate = false

-- Handle character respawning
local function respawnCharacter(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    local respawnMode = NexusConfig.RespawnMode
    if respawnMode == "BreakJoints" then
        character:BreakJoints()
    elseif respawnMode == "Health" then
        humanoid.Health = 0
    elseif respawnMode == "ServerBreakJoints" and replicatesignal then
        replicatesignal(humanoid.ServerBreakJoints)
    elseif respawnMode == "Kill" and replicatesignal then
        replicatesignal(LocalPlayer.Kill)
    else
        character:BreakJoints()
    end
end

-- Respawn logic
if NexusConfig.RespawnCharacter then
    respawnCharacter(originalChar)
    LocalPlayer.CharacterAdded:Wait()
end

local newChar = LocalPlayer.Character
newChar.Archivable = true

-- Disable scripts on fake character
if NexusConfig.DisableCharacterScripts then
    task.spawn(function()
        for _, obj in ipairs(fakeChar:GetDescendants()) do
            if obj:IsA("LocalScript") or obj:IsA("Script") then
                obj.Disabled = true
            end
        end
    end)
end

task.wait(0.4)
LocalPlayer.Character = fakeChar

if NexusConfig.ParentRealToFake then
    newChar.Parent = fakeChar
end

-- Enhanced limb mapping with better structure
local function setupLimbMapping(char, isR15)
    local mapping = {}
    
    if not isR15 then
        mapping = {
            Neck = char:FindFirstChild("Head"),
            RootJoint = char:FindFirstChild("Torso"),
            LeftShoulder = char:FindFirstChild("Left Arm"),
            RightShoulder = char:FindFirstChild("Right Arm"),
            LeftHip = char:FindFirstChild("Left Leg"),
            RightHip = char:FindFirstChild("Right Leg")
        }
    else
        mapping = {
            Neck = char:FindFirstChild("Head"),
            RootJoint = char:FindFirstChild("UpperTorso"),
            LeftShoulder = char:FindFirstChild("LeftLowerArm"),
            RightShoulder = char:FindFirstChild("RightLowerArm"),
            LeftHip = char:FindFirstChild("LeftLowerLeg"),
            RightHip = char:FindFirstChild("RightLowerLeg")
        }
    end
    
    return mapping
end

local fakeLimbMap = setupLimbMapping(fakeChar, NexusConfig.R15Mode)
local realLimbMap = setupLimbMapping(newChar, NexusConfig.R15Mode)

-- Enhanced animation replication with better stability
local Inverse = emptyCFrame.Inverse
local ToAxisAngle = emptyCFrame.ToAxisAngle
local ToObjectSpace = emptyCFrame.ToObjectSpace
local ToEulerAnglesXYZ = emptyCFrame.ToEulerAnglesXYZ

local function replicateMotor6D(motor, targetCF, referenceCF)
    local rel = CFrameMul(Inverse(referenceCF), targetCF)
    local delta = CFrameMul(CFrameMul(Inverse(gameIndex(motor, "C0")), rel), gameIndex(motor, "C1"))
    local axis, angle = ToAxisAngle(delta)
    local newAngle = Vector3Mul(axis, angle)
    
    safeCall(sethiddenproperty, motor, 'ReplicateCurrentOffset6D', CFrameIndex(delta, "Position"))
    safeCall(sethiddenproperty, motor, 'ReplicateCurrentAngle6D', newAngle)
end

-- Optimized animation step
local fakeTorso = NexusConfig.R15Mode and fakeChar:FindFirstChild("UpperTorso") or fakeChar:FindFirstChild("Torso")
local newTorso = NexusConfig.R15Mode and newChar:FindFirstChild("UpperTorso") or newChar:FindFirstChild("Torso")
local newLowerTorso = NexusConfig.R15Mode and newChar:FindFirstChild("LowerTorso")
local newRoot = newChar:FindFirstChild("HumanoidRootPart")
local fakeRoot = fakeChar:FindFirstChild("HumanoidRootPart")

local function stepAnimation()
    if flinging then return end
    
    -- Update root position
    if NexusConfig.HideRootPart then
        gameNewIndex(newRoot, "CFrame", CFrameAdd(CFrame.new(255, 255, 0), Vector3_new(0, math.random(1, 2) / 100.19, 0)))
    else
        gameNewIndex(newRoot, "CFrame", CFrameAdd(gameIndex(fakeRoot, "CFrame"), Vector3_new(0, math.random(1, 2) / 100.19, 0)))
    end
    
    gameNewIndex(newRoot, "Velocity", vector3zero)
    gameNewIndex(newRoot, "RotVelocity", vector3zero)
    
    -- Replicate each limb
    for jointName, fakePart in pairs(fakeLimbMap) do
        local realPart = realLimbMap[jointName]
        if fakePart and realPart then
            local relativeCF = ToObjectSpace(gameIndex(fakePart, "CFrame"), gameIndex(fakeTorso, "CFrame"))
            local pitch, yaw = ToEulerAnglesXYZ(relativeCF)
            
            local angle = 0
            if jointName == "Neck" or jointName == "RootJoint" then
                angle = -yaw
            elseif jointName == "LeftShoulder" or jointName == "LeftHip" then
                angle = pitch
            elseif jointName == "RightShoulder" or jointName == "RightHip" then
                angle = -pitch
            end
            
            if jointName ~= "RootJoint" then
                safeCall(function()
                    gameNewIndex(realPart, "DesiredAngle", angle)
                end)
            end
            
            -- Replicate motor6D for R15
            if NexusConfig.R15Mode then
                local motor = jointName == "Neck" and newTorso:FindFirstChild("Neck") or
                             jointName == "LeftShoulder" and newChar:FindFirstChild("LeftUpperArm"):FindFirstChild("LeftShoulder") or
                             jointName == "RightShoulder" and newChar:FindFirstChild("RightUpperArm"):FindFirstChild("RightShoulder") or
                             jointName == "LeftHip" and newChar:FindFirstChild("LeftUpperLeg"):FindFirstChild("LeftHip") or
                             jointName == "RightHip" and newChar:FindFirstChild("RightUpperLeg"):FindFirstChild("RightHip")
                
                if motor then
                    local targetCF = gameIndex(fakePart, "CFrame")
                    local referenceCF = jointName == "LeftHip" or jointName == "RightHip" and newLowerTorso.CFrame or newTorso.CFrame
                    replicateMotor6D(motor, targetCF, referenceCF)
                end
            else
                local motor = newTorso:FindFirstChild(jointName == "Neck" and "Neck" or
                                                      jointName == "LeftShoulder" and "Left Shoulder" or
                                                      jointName == "RightShoulder" and "Right Shoulder" or
                                                      jointName == "LeftHip" and "Left Hip" or
                                                      jointName == "RightHip" and "Right Hip")
                if motor then
                    replicateMotor6D(motor, gameIndex(fakePart, "CFrame"), newTorso.CFrame)
                end
            end
        end
    end
end

-- Enhanced fling system
local flinging = false

local function flingInternal(character, duration)
    if character == newChar then return end
    
    flinging = true
    local startTime = tick()
    local originalHeight = workspace.FallenPartsDestroyHeight
    
    local connection
    connection = RunService.Heartbeat:Connect(function()
        if tick() - startTime >= duration then
            workspace.FallenPartsDestroyHeight = originalHeight
            flinging = false
            connection:Disconnect()
            return
        end
        
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if rootPart then
            local velocity = rootPart.Velocity
            local direction = velocity.Magnitude > 1 and velocity.Unit or Vector3.zero
            local predictedPos = (character.PrimaryPart and character.PrimaryPart.CFrame or rootPart.CFrame).Position + direction * math.random(5, 12)
            
            newRoot.Velocity = Vector3.new(100, 500000, 100)
            newRoot.CFrame = CFrame.new(predictedPos) - Vector3.new(0, 1, 0)
        else
            flinging = false
            connection:Disconnect()
        end
    end)
end

local function flingCharacter(character, duration, waitForCompletion)
    duration = duration or 2
    if waitForCompletion then
        flingInternal(character, duration)
    else
        task.spawn(flingInternal, character, duration)
    end
end

getgenv().fling = flingCharacter

-- Collision management
local function manageCollisions()
    for _, char in ipairs({newChar}) do
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
                part.Massless = true
            end
        end
    end
    
    if not NexusConfig.FakeCharacterCollisions then
        for _, part in ipairs(fakeChar:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
                part.Massless = true
            end
        end
    end
end

-- Setup connections
local animationConnection = RunService.PostSimulation:Connect(stepAnimation)
local collisionConnection = RunService.PreSimulation:Connect(manageCollisions)

-- Handle fake character death
if not NexusConfig.PermaDeathFake then
    fakeHumanoid.Died:Connect(function()
        animationConnection:Disconnect()
        collisionConnection:Disconnect()
        fakeChar:Destroy()
        LocalPlayer.Character = newChar
        newChar:BreakJoints()
    end)
end

-- Setup camera
workspace.CurrentCamera.CameraSubject = fakeHumanoid

-- Click fling feature
if NexusConfig.ClickFling then
    Mouse.Button1Down:Connect(function()
        local target = Mouse.Target
        if not target then return end
        
        local character = target:FindFirstAncestorOfClass("Model")
        if not character then return end
        
        local player = Players:GetPlayerFromCharacter(character)
        if player and player ~= LocalPlayer then
            flingCharacter(character, 2.3, true)
        end
    end)
end

-- Apply transparency
local function applyTransparency(character, transparency)
    for _, obj in ipairs(character:GetDescendants()) do
        if (obj:IsA("BasePart") or obj:IsA("Decal")) then
            local objName = tostring(obj)
            local excluded = false
            for _, name in ipairs(NexusConfig.ExcludeFromTransparency) do
                if objName:find(name) then
                    excluded = true
                    break
                end
            end
            if not excluded then
                obj.Transparency = transparency
            end
        end
    end
end

if NexusConfig.DisplayMode == 1 then
    applyTransparency(fakeChar, NexusConfig.TransparencyLevel)
elseif NexusConfig.DisplayMode == 2 then
    applyTransparency(newChar, NexusConfig.TransparencyLevel)
end

-- Load animations if configured
if NexusConfig.UseDefaultAnimations then
    local animUrl = NexusConfig.R15Mode and 
                    "https://raw.githubusercontent.com/somethingsimade/CurrentAngleV2/refs/heads/main/r15anim" or
                    "https://raw.githubusercontent.com/somethingsimade/CurrentAngleV2/refs/heads/main/anims"
    
    local success = safeCall(loadstring, game:HttpGet(animUrl))
    if success then
        success()
    end
end

-- Custom animation loader
if NexusConfig.CustomAnimations then
    local animModule = NexusConfig.CustomAnimations
    if type(animModule) == "string" then
        safeCall(loadstring, animModule)()
    elseif type(animModule) == "function" then
        safeCall(animModule, fakeChar)
    end
end

print("Nexus Reanimator v2.0 loaded successfully!")
print("Configuration: R" .. (NexusConfig.R15Mode and "15" or "6") .. " mode, Transparency: " .. NexusConfig.TransparencyLevel)

-- Return API for external use
return {
    FakeCharacter = fakeChar,
    RealCharacter = newChar,
    Fling = flingCharacter,
    Config = NexusConfig,
    ReloadAnimations = function()
        stepAnimation()
    end
}
