-- WhaleHub Booster — undetected speed (LinearVelocity, no BodyVelocity)
-- Jump boost removed per user request.
-- Floating fix: boost only applies when FloorMaterial ~= Air (grounded check).

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local player           = Players.LocalPlayer
local playerGui        = player:WaitForChild("PlayerGui")

local DEFAULT_SPEED   = 25

local ACCESSORIES_TO_REMOVE = {
    "Black Shield",
    "MechHorseHelmet_AccAccessory",
    "Glasses",
    "MeshPartAccessory",
    "LeftShoeAccessory",
    "RightShoeAccessory",
}

-- ───────────────────────────── UI ─────────────────────────────

local gui = Instance.new("ScreenGui")
gui.Name = "WhaleHubSpeedUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "MainFrame"
frame.Size = UDim2.new(0, 144, 0, 88)
frame.Position = UDim2.new(1, -340, 0, 50)
frame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
frame.BackgroundTransparency = 0.1
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 10)
uiCorner.Parent = frame

-- Título y botón de minimizar en la misma fila
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 22)
titleBar.Position = UDim2.new(0, 0, 0, 2)
titleBar.BackgroundTransparency = 1
titleBar.Parent = frame

local title = Instance.new("TextLabel")
title.Text = "SPEED"
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.fromRGB(240, 240, 240)
title.TextSize = 12
title.BackgroundTransparency = 1
title.Size = UDim2.new(1, -30, 1, 0)
title.Position = UDim2.new(0, 16, 0, 0)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

-- Botón de minimizar
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Name = "MinimizeBtn"
minimizeBtn.Size = UDim2.new(0, 16, 1, 0)
minimizeBtn.Position = UDim2.new(1, -20, 0, 0)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
minimizeBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 12
minimizeBtn.Text = "−"
minimizeBtn.AutoButtonColor = false
minimizeBtn.Parent = titleBar

local minimizeCorner = Instance.new("UICorner")
minimizeCorner.CornerRadius = UDim.new(0, 4)
minimizeCorner.Parent = minimizeBtn

local content = Instance.new("Frame")
content.Name = "ContentFrame"
content.Position = UDim2.new(0, 0, 0, 24)
content.Size = UDim2.new(1, 0, 1, -24)
content.BackgroundTransparency = 1
content.Parent = frame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.Parent = content

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 6)
padding.PaddingBottom = UDim.new(0, 6)
padding.Parent = content

-- Speed row
local speedRow = Instance.new("Frame")
speedRow.Size = UDim2.new(1, -16, 0, 22)
speedRow.BackgroundTransparency = 1
speedRow.Parent = content

local speedLabel = Instance.new("TextLabel")
speedLabel.Text = "Speed"
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextSize = 10
speedLabel.Size = UDim2.new(0.4, 0, 1, 0)
speedLabel.BackgroundTransparency = 1
speedLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
speedLabel.Parent = speedRow

local speedInput = Instance.new("TextBox")
speedInput.Size = UDim2.new(0.6, -4, 0, 17)
speedInput.Position = UDim2.new(0.4, 0, 0, 2)
speedInput.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
speedInput.TextColor3 = Color3.fromRGB(240, 240, 240)
speedInput.Font = Enum.Font.GothamBold
speedInput.TextSize = 10.4
speedInput.ClearTextOnFocus = false
speedInput.Text = tostring(DEFAULT_SPEED)
speedInput.Parent = speedRow

local speedCorner = Instance.new("UICorner")
speedCorner.CornerRadius = UDim.new(0, 4)
speedCorner.Parent = speedInput

-- Activate button
local activateBtn = Instance.new("TextButton")
activateBtn.Size = UDim2.new(1, -16, 0, 25)
activateBtn.Font = Enum.Font.GothamBold
activateBtn.TextSize = 11
activateBtn.Text = "ACTIVATE"
activateBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
activateBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
activateBtn.AutoButtonColor = false
activateBtn.Parent = content

local activateCorner = Instance.new("UICorner")
activateCorner.CornerRadius = UDim.new(0, 6)
activateCorner.Parent = activateBtn

-- ──────────────────── Minimizar ───────────────────────────────

local minimized = false
local originalHeight = 88
local minimizedHeight = 28  -- Solo para mostrar la barra de título

local function toggleMinimize()
    minimized = not minimized
    if minimized then
        frame.Size = UDim2.new(0, 144, 0, minimizedHeight)
        content.Visible = false
        minimizeBtn.Text = "+"
        minimizeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        minimizeBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    else
        frame.Size = UDim2.new(0, 144, 0, originalHeight)
        content.Visible = true
        minimizeBtn.Text = "−"
        minimizeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        minimizeBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    end
end

minimizeBtn.MouseButton1Click:Connect(toggleMinimize)

-- ──────────────────── Physics state ───────────────────────────

local boostEnabled   = false
local boostConn      = nil
local currentSpeed   = DEFAULT_SPEED

local lvAttachment   = nil
local linearVelocity = nil

-- ──────────────────── LinearVelocity helpers ──────────────────

local function destroyLV()
    if linearVelocity and linearVelocity.Parent then
        linearVelocity:Destroy()
    end
    if lvAttachment and lvAttachment.Parent then
        lvAttachment:Destroy()
    end
    linearVelocity = nil
    lvAttachment   = nil
end

local function setupLV(hrp)
    destroyLV()

    lvAttachment = Instance.new("Attachment")
    lvAttachment.Name = "WhaleBoostAtt"
    lvAttachment.Parent = hrp

    linearVelocity = Instance.new("LinearVelocity")
    linearVelocity.Name = "WhaleBoostLV"
    linearVelocity.Attachment0 = lvAttachment
    -- Plane mode is locked to the XZ plane — it is physically impossible
    -- for it to apply any Y-axis force, so jump/gravity are 100% untouched.
    linearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
    linearVelocity.PrimaryTangentAxis   = Vector3.new(1, 0, 0)  -- X
    linearVelocity.SecondaryTangentAxis = Vector3.new(0, 0, 1)  -- Z
    linearVelocity.MaxForce             = math.huge
    linearVelocity.PlaneVelocity        = Vector2.zero
    linearVelocity.RelativeTo           = Enum.ActuatorRelativeTo.World
    linearVelocity.Parent = hrp
end

-- ──────────────────── Boost logic ─────────────────────────────

local function updateButtonVisual()
    if boostEnabled then
        activateBtn.Text = "ACTIVATED"
        activateBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 0)  -- Verde
        activateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    else
        activateBtn.Text = "ACTIVATE"
        activateBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        activateBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
    end
end

local function applyBoost()
    if not player.Character then return end
    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if not linearVelocity or linearVelocity.Parent ~= hrp then
        setupLV(hrp)
    end
end

local function removeBoost()
    if linearVelocity and linearVelocity.Parent then
        linearVelocity.VectorVelocity = Vector3.zero
    end
    destroyLV()
end

local function toggleBoost()
    boostEnabled = not boostEnabled
    updateButtonVisual()

    if boostEnabled then
        applyBoost()

        if boostConn then boostConn:Disconnect() end
        boostConn = RunService.Heartbeat:Connect(function()
            if not player.Character then return end
            local hrp      = player.Character:FindFirstChild("HumanoidRootPart")
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            if not hrp or not humanoid then return end

            if not linearVelocity or linearVelocity.Parent ~= hrp then
                setupLV(hrp)
            end

            -- No grounded check needed — Plane mode is locked to XZ and
            -- cannot produce any Y force, so jump/gravity are always untouched.
            local moveDir = humanoid.MoveDirection
            if moveDir.Magnitude > 0.1 then
                local flat = Vector3.new(moveDir.X, 0, moveDir.Z).Unit
                linearVelocity.PlaneVelocity = Vector2.new(flat.X * currentSpeed, flat.Z * currentSpeed)
            else
                linearVelocity.PlaneVelocity = Vector2.zero
            end
        end)
    else
        if boostConn then
            boostConn:Disconnect()
            boostConn = nil
        end
        removeBoost()
    end
end

-- ──────────────────── UI connections ──────────────────────────

activateBtn.MouseButton1Click:Connect(toggleBoost)

speedInput.FocusLost:Connect(function(enter)
    if enter then
        local num = tonumber(speedInput.Text)
        currentSpeed = num and math.max(1, num) or DEFAULT_SPEED
        speedInput.Text = tostring(currentSpeed)
    end
end)

-- Re-apply on respawn and strip accessories
local function onCharacterAdded(char)
    for _, name in ipairs(ACCESSORIES_TO_REMOVE) do
        local part = char:FindFirstChild(name)
        if part then part:Destroy() end
    end
    if boostEnabled then
        task.wait(0.3)
        applyBoost()
    end
end

if player.Character then
    onCharacterAdded(player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)

-- ──────────────────── Drag ────────────────────────────────────

local dragging, dragInput, dragStart, startPos

frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging  = true
        dragStart = input.Position
        startPos  = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

RunService.RenderStepped:Connect(function()
    if dragging and dragInput then
        local delta = dragInput.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)
