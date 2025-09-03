local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- Ayarlar
local speedBoost = 40
local defaultSpeed = 16
local jumpPowerBase = 50
local jumpPowerIncrement = 10
local currentJumpPower = jumpPowerBase

-- Durumlar
local speedEnabled = false
local infinityJumpEnabled = false
local espEnabled = false
local petStealEnabled = false

-- ESP objelerini saklama
local espObjects = {}

-- Menü GUI oluşturma fonksiyonu
local function createMenu()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "NoxPetMenu"
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    ScreenGui.Enabled = false

    local MainFrame = Instance.new("Frame", ScreenGui)
    MainFrame.Size = UDim2.new(0, 250, 0, 250)
    MainFrame.Position = UDim2.new(0.5, -125, 0.5, -125)
    MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    MainFrame.Active = true
    MainFrame.Draggable = true

    local Title = Instance.new("TextLabel", MainFrame)
    Title.Size = UDim2.new(1, 0, 0, 40)
    Title.BackgroundTransparency = 1
    Title.Text = "NoxPet"
    Title.TextColor3 = Color3.new(1,1,1)
    Title.Font = Enum.Font.GothamBold
    Title.TextScaled = true

    local CloseBtn = Instance.new("TextButton", MainFrame)
    CloseBtn.Size = UDim2.new(0, 25, 0, 25)
    CloseBtn.Position = UDim2.new(1, -35, 0, 7)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
    CloseBtn.TextColor3 = Color3.new(1,1,1)
    CloseBtn.Font = Enum.Font.SourceSansBold
    CloseBtn.TextScaled = true
    CloseBtn.Text = "X"
    CloseBtn.MouseButton1Click:Connect(function()
        ScreenGui.Enabled = false
    end)

    local function createToggle(text, posY, callback)
        local frame = Instance.new("Frame", MainFrame)
        frame.Size = UDim2.new(1, -20, 0, 35)
        frame.Position = UDim2.new(0, 10, 0, posY)
        frame.BackgroundTransparency = 1

        local label = Instance.new("TextLabel", frame)
        label.Size = UDim2.new(0.7, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.new(1,1,1)
        label.Font = Enum.Font.Gotham
        label.TextScaled = true
        label.TextXAlignment = Enum.TextXAlignment.Left

        local toggle = Instance.new("TextButton", frame)
        toggle.Size = UDim2.new(0.25, 0, 0.7, 0)
        toggle.Position = UDim2.new(0.75, 0, 0.15, 0)
        toggle.Text = "Kapalı"
        toggle.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
        toggle.TextColor3 = Color3.new(1,1,1)
        toggle.Font = Enum.Font.SourceSansBold
        toggle.TextScaled = true

        local enabled = false
        toggle.MouseButton1Click:Connect(function()
            enabled = not enabled
            if enabled then
                toggle.Text = "Açık"
                toggle.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
            else
                toggle.Text = "Kapalı"
                toggle.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
            end
            callback(enabled)
        end)
    end

    -- Player ESP toggle
    createToggle("Player ESP", 50, function(state)
        espEnabled = state
        if espEnabled then
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer then
                    createESP(player)
                end
            end
            Players.PlayerAdded:Connect(function(plr)
                if espEnabled and plr ~= LocalPlayer then
                    createESP(plr)
                end
            end)
        else
            clearESP()
        end
    end)

    -- Infinity Jump toggle
    createToggle("Infinity Jump", 95, function(state)
        infinityJumpEnabled = state
        if not state then
            currentJumpPower = jumpPowerBase
        end
    end)

    -- Speed Boost toggle
    createToggle("Speed Boost", 140, function(state)
        speedEnabled = state
        if speedEnabled then
            setSpeed(speedBoost)
        else
            setSpeed(defaultSpeed)
        end
    end)

    -- Pet Steal toggle
    createToggle("Pet Steal", 185, function(state)
        petStealEnabled = state
    end)

    return ScreenGui
end

-- Speed ayarlama fonksiyonu
function setSpeed(speed)
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = speed
    end
end

-- ESP fonksiyonları
function clearESP()
    for _, obj in pairs(espObjects) do
        if obj and obj.Parent then
            obj:Destroy()
        end
    end
    espObjects = {}
end

function clearESPForPlayer(player)
    for i = #espObjects, 1, -1 do
        local obj = espObjects[i]
        if obj and obj.Parent then
            local adornee = nil
            if obj:IsA("BillboardGui") then
                adornee = obj.Adornee
                if adornee and adornee.Parent then
                    local plr = Players:GetPlayerFromCharacter(adornee.Parent)
                    if plr == player then
                        obj:Destroy()
                        table.remove(espObjects, i)
                    end
                end
            elseif obj:IsA("BoxHandleAdornment") then
                adornee = obj.Adornee
                if adornee and adornee.Parent then
                    local plr = Players:GetPlayerFromCharacter(adornee.Parent)
                    if plr == player then
                        obj:Destroy()
                        table.remove(espObjects, i)
                    end
                end
            end
        end
    end
end

function createESP(player)
    if player == LocalPlayer then return end
    local function onCharacterAdded(character)
        wait(1)
        clearESPForPlayer(player)
        local head = character:FindFirstChild("Head")
        if not head then return end

        -- İsim için BillboardGui
        local billboard = Instance.new("BillboardGui")
        billboard.Adornee = head
        billboard.Size = UDim2.new(0, 120, 0, 50)
        billboard.StudsOffset = Vector3.new(0, 2, 0)
        billboard.AlwaysOnTop = true
        billboard.Name = "NoxPetNameESP"
        billboard.Parent = head

        local nameLabel = Instance.new("TextLabel")
        nameLabel.BackgroundTransparency = 1
        nameLabel.Size = UDim2.new(1, 0, 1, 0)
        nameLabel.Text = player.Name
        nameLabel.TextColor3 = Color3.new(1,1,1) -- Beyaz
        nameLabel.TextStrokeTransparency = 0.5
        nameLabel.Font = Enum.Font.SourceSansBold
        nameLabel.TextScaled = true
        nameLabel.Parent = billboard

        table.insert(espObjects, billboard)

        -- Hitbox için BoxHandleAdornment
        for _, part in pairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                local box = Instance.new("BoxHandleAdornment")
                box.Adornee = part
                box.AlwaysOnTop = true
                box.ZIndex = 10
                box.Size = part.Size + Vector3.new(0.2, 0.2, 0.2)
                box.Transparency = 0.7
                box.Color3 = Color3.fromRGB(0, 255, 0)
                box.DepthMode = Enum.DepthMode.AlwaysOnTop
                box.Name = "NoxPetHitboxESP"
                box.Parent = part
                table.insert(espObjects, box)
            end
        end
    end
    player.CharacterAdded:Connect(onCharacterAdded)
    if player.Character then
        onCharacterAdded(player.Character)
    end
end

-- Infinity Jump işlevi
UserInputService.JumpRequest:Connect(function()
    if infinityJumpEnabled then
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid:GetState() ~= Enum.HumanoidStateType.Dead then
            humanoid.JumpPower = currentJumpPower
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            currentJumpPower = currentJumpPower + jumpPowerIncrement
        end
    else
        currentJumpPower = jumpPowerBase
    end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    local humanoid = char:WaitForChild("Humanoid")
    humanoid.StateChanged:Connect(function(oldState, newState)
        if newState == Enum.HumanoidStateType.Landed or newState == Enum.HumanoidStateType.Running then
            currentJumpPower = jumpPowerBase
        end
    end)
end)

-- Pet Steal fonksiyonu (Brainrot benzeri)
local function findBasePosition()
    local base = workspace:FindFirstChild("Base")
    if base and base:IsA("BasePart") then
        return base.Position
    else
        local char = LocalPlayer.Character
        if char and char:FindFirstChild