_G.HeadSize = 12

local Flags = {
    Aimbot = true,
    Fov = true,
    Hitbox = true,
    ESP = true
}

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local FOV_RADIUS = 100

local mainGui = Instance.new("ScreenGui")
mainGui.Name = "CheatMenuContainer"
mainGui.IgnoreGuiInset = true
mainGui.Parent = CoreGui

local fovFrame = Instance.new("Frame")
fovFrame.Name = "FovCircle"
fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovFrame.Size = UDim2.new(0, FOV_RADIUS * 2, 0, FOV_RADIUS * 2)
fovFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
fovFrame.BackgroundTransparency = 1
fovFrame.Parent = mainGui

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Color3.fromRGB(255, 0, 0)
fovStroke.Thickness = 2
fovStroke.Parent = fovFrame

local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fovFrame

RunService.RenderStepped:Connect(function()
    fovFrame.Position = UDim2.new(0, Camera.ViewportSize.X / 2, 0, Camera.ViewportSize.Y / 2)
    fovFrame.Visible = Flags.Fov
end)

local menuFrame = Instance.new("Frame")
menuFrame.Name = "MenuWindow"
menuFrame.Size = UDim2.new(0, 160, 0, 190)
menuFrame.Position = UDim2.new(1, -180, 0, 40)
menuFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
menuFrame.BorderSizePixel = 0
menuFrame.Active = true
menuFrame.Parent = mainGui

local menuCorner = Instance.new("UICorner")
menuCorner.CornerRadius = UDim.new(0, 8)
menuCorner.Parent = menuFrame

local menuStroke = Instance.new("UIStroke")
menuStroke.Color = Color3.fromRGB(50, 50, 50)
menuStroke.Thickness = 1
menuStroke.Parent = menuFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "MINI MENU"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 16
title.Parent = menuFrame

local dragging, dragInput, dragStart, startPos
menuFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = menuFrame.Position
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

menuFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        menuFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local function createToggleButton(name, yPos)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 130, 0, 30)
    btn.Position = UDim2.new(0.5, -65, 0, yPos)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 14
    btn.BorderSizePixel = 0
    btn.Parent = menuFrame

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 4)
    btnCorner.Parent = btn

    local function updateVisuals()
        if Flags[name] then
            btn.BackgroundColor3 = Color3.fromRGB(0, 150, 75)
            btn.Text = name .. ": ON"
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            btn.BackgroundColor3 = Color3.fromRGB(150, 35, 35)
            btn.Text = name .. ": OFF"
            btn.TextColor3 = Color3.fromRGB(200, 200, 200)
        end
    end

    btn.MouseButton1Click:Connect(function()


Flags[name] = not Flags[name]
        updateVisuals()
    end)

    updateVisuals()
end

createToggleButton("Aimbot", 40)
createToggleButton("Fov", 75)
createToggleButton("Hitbox", 110)
createToggleButton("ESP", 145)

local originalSizes = {}
RunService.RenderStepped:Connect(function()
    for _, v in ipairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character then
            pcall(function()
                local hrp = v.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    if Flags.Hitbox then
                        if not originalSizes[v.Name] then
                            originalSizes[v.Name] = hrp.Size
                        end
                        hrp.Size = Vector3.new(_G.HeadSize, _G.HeadSize, _G.HeadSize)
                        hrp.Transparency = 0.4
                        hrp.BrickColor = BrickColor.new("Hot pink")
                        hrp.Material = Enum.Material.Neon
                        hrp.CanCollide = false
                    else
                        if originalSizes[v.Name] then
                            hrp.Size = originalSizes[v.Name]
                            hrp.Transparency = 1
                            hrp.BrickColor = BrickColor.new("Medium stone grey")
                            hrp.Material = Enum.Material.Plastic
                            hrp.CanCollide = true
                        end
                    end
                end
            end)
        end
    end
end)

local function isPartVisible(part, character)
    if not part then return false end
    local origin = Camera.CFrame.Position
    local targetPos = part.Position
    local direction = targetPos - origin
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, character, CoreGui, mainGui, workspace:FindFirstChild("RaycastIgnore")}
    raycastParams.IgnoreWater = true

    local result = workspace:Raycast(origin, direction, raycastParams)
    
    if result == nil then return true end
    
    if result.Instance then
        if result.Instance.CanCollide == false or result.Instance.Transparency > 0.5 or result.Instance.Name == "Glass" then
            return true
        end
    end
    
    return false
end

local function isAnyPartVisible(character)
    local partsToCheck = {
        character:FindFirstChild("Head"),
        character:FindFirstChild("HumanoidRootPart"),
        character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso"),
        character:FindFirstChild("Left Arm") or character:FindFirstChild("LeftUpperArm"),
        character:FindFirstChild("Right Arm") or character:FindFirstChild("RightUpperArm"),
        character:FindFirstChild("Left Leg") or character:FindFirstChild("LeftUpperLeg"),
        character:FindFirstChild("Right Leg") or character:FindFirstChild("RightUpperLeg")
    }

    for _, part in ipairs(partsToCheck) do
        if part and isPartVisible(part, character) then
            return true
        end
    end
    return false
end

local function getClosestPlayer()
    local closestTarget = nil
    local maxDistance = FOV_RADIUS

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local head = player.Character:FindFirstChild("Head")
            local humanoid = player.Character:FindFirstChild("Humanoid")

            if head and humanoid and humanoid.Health > 0 then
                local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local mousePos = Camera.ViewportSize / 2
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude

                    if distance < maxDistance then
                        if isAnyPartVisible(player.Character) then
                            closestTarget = he


ad
                            maxDistance = distance
                        end
                    end
                end
            end
        end
    end
    return closestTarget
end

RunService.RenderStepped:Connect(function()
    if Flags.Aimbot then
        local target = getClosestPlayer()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end
end)

local function createESP(player)
    if player == LocalPlayer then return end

    local function setup(char)
        local head = char:WaitForChild("Head", 10)
        
        local hl = Instance.new("Highlight")
        hl.Name = "ESPHighlight"
        hl.Adornee = char
        hl.FillTransparency = 0.6
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = char

        local bill = Instance.new("BillboardGui", head)
        bill.Name = "NameTag"
        bill.Size = UDim2.new(0, 200, 0, 50)
        bill.StudsOffset = Vector3.new(0, 5, 0)
        bill.AlwaysOnTop = true
        
        local label = Instance.new("TextLabel", bill)
        label.Size = UDim2.new(1, 0, 1, 0)
        label.Text = player.Name
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.TextStrokeTransparency = 0
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.SourceSansBold
        label.TextSize = 14

        local function drawBone(p1, p2)
            if not p1 or not p2 then return end
            local a = Instance.new("ConeHandleAdornment", CoreGui)
            a.Color3 = Color3.fromRGB(0, 255, 0)
            a.AlwaysOnTop = true
            a.Adornee = p1
            task.spawn(function()
                while char:IsDescendantOf(workspace) and p1:IsDescendantOf(char) and p2:IsDescendantOf(char) do
                    if Flags.ESP then
                        a.Visible = true
                        local dist = (p1.Position - p2.Position).Magnitude
                        a.Size = Vector3.new(0.15, dist, 0.15)
                        a.CFrame = CFrame.lookAt(p1.Position, p2.Position) * CFrame.Angles(math.rad(90), 0, 0) * CFrame.new(0, -dist/2, 0)
                    else
                        a.Visible = false
                    end
                    task.wait()
                end
                a:Destroy()
            end)
        end

        task.spawn(function()
            task.wait(0.5)
            local r15 = char:FindFirstChild("UpperTorso")
            if r15 and char:FindFirstChild("Head") then
                drawBone(char.Head, r15)
                drawBone(r15, char:FindFirstChild("LowerTorso"))
            elseif char:FindFirstChild("Torso") and char:FindFirstChild("Head") then
                drawBone(char.Head, char.Torso)
            end
        end)

        RunService.RenderStepped:Connect(function()
            if char:IsDescendantOf(workspace) then
                hl.Enabled = Flags.ESP
                bill.Enabled = Flags.ESP
            end
        end)
    end

    if player.Character then task.spawn(setup, player.Character) end
    player.CharacterAdded:Connect(setup)
end

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
Players.PlayerAdded:Connect(createESP)
