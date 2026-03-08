-- ===============================
-- HITBOX ORIGINAL (SIN CAMBIAR GUI)
-- OPTIMIZADO PARA LOADSTRING
-- ===============================

if _G.HitboxLoaded then return end
_G.HitboxLoaded = true

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

repeat task.wait() until Players.LocalPlayer
local LocalPlayer = Players.LocalPlayer

local HitboxEnabled = false
local HitboxSize = 10
local HitboxTransparency = 0.8
local IsMinimized = false

local OriginalData = {}

-- GUI (NO MODIFICADO)
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local MainFrameCorner = Instance.new("UICorner")
local SizeInput = Instance.new("TextBox")
local SizeInputCorner = Instance.new("UICorner")
local TransparencyInput = Instance.new("TextBox")
local TransparencyInputCorner = Instance.new("UICorner")
local EnableButton = Instance.new("TextButton")
local EnableButtonCorner = Instance.new("UICorner")
local MinimizeButton = Instance.new("TextButton")
local MinimizeButtonCorner = Instance.new("UICorner")

ScreenGui.Parent = game.CoreGui

MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 160, 0, 150)
MainFrame.Position = UDim2.new(0.5, -80, 0.5, -75)
MainFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true
MainFrame.BackgroundTransparency = 0.2

MainFrameCorner.Parent = MainFrame
MainFrameCorner.CornerRadius = UDim.new(0, 10)

MinimizeButton.Parent = MainFrame
MinimizeButton.Size = UDim2.new(0, 160, 0, 20)
MinimizeButton.Position = UDim2.new(0, 0, 0, 0)
MinimizeButton.Text = "▼"
MinimizeButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
MinimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)

MinimizeButtonCorner.Parent = MinimizeButton
MinimizeButtonCorner.CornerRadius = UDim.new(0, 10)

SizeInput.Parent = MainFrame
SizeInput.Size = UDim2.new(0, 140, 0, 25)
SizeInput.Position = UDim2.new(0, 10, 0, 30)
SizeInput.Text = "10"
SizeInput.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
SizeInput.TextColor3 = Color3.fromRGB(255, 255, 255)

SizeInputCorner.Parent = SizeInput
SizeInputCorner.CornerRadius = UDim.new(0, 10)

TransparencyInput.Parent = MainFrame
TransparencyInput.Size = UDim2.new(0, 140, 0, 25)
TransparencyInput.Position = UDim2.new(0, 10, 0, 60)
TransparencyInput.Text = "0.8"
TransparencyInput.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
TransparencyInput.TextColor3 = Color3.fromRGB(255, 255, 255)

TransparencyInputCorner.Parent = TransparencyInput
TransparencyInputCorner.CornerRadius = UDim.new(0, 10)

EnableButton.Parent = MainFrame
EnableButton.Size = UDim2.new(0, 140, 0, 25)
EnableButton.Position = UDim2.new(0, 10, 0, 95)
EnableButton.Text = "Enable Hitbox"
EnableButton.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
EnableButton.TextColor3 = Color3.fromRGB(255, 255, 255)

EnableButtonCorner.Parent = EnableButton
EnableButtonCorner.CornerRadius = UDim.new(0, 10)

-- INPUTS
SizeInput.FocusLost:Connect(function()
	local val = tonumber(SizeInput.Text)
	if val and val > 0 then
		HitboxSize = val
	else
		SizeInput.Text = tostring(HitboxSize)
	end
end)

TransparencyInput.FocusLost:Connect(function()
	local val = tonumber(TransparencyInput.Text)
	if val and val >= 0 and val <= 1 then
		HitboxTransparency = val
	else
		TransparencyInput.Text = tostring(HitboxTransparency)
	end
end)

EnableButton.MouseButton1Click:Connect(function()
	HitboxEnabled = not HitboxEnabled
	EnableButton.Text = HitboxEnabled and "Disable Hitbox" or "Enable Hitbox"
	EnableButton.BackgroundColor3 = HitboxEnabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(90, 90, 90)
end)

MinimizeButton.MouseButton1Click:Connect(function()
	IsMinimized = not IsMinimized
	
	local TargetSize = IsMinimized and UDim2.new(0, 160, 0, 20) or UDim2.new(0, 160, 0, 150)
	local CollapseTween = TweenService:Create(MainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = TargetSize
	})
	
	CollapseTween:Play()
	MinimizeButton.Text = IsMinimized and "▲" or "▼"
end)

local function getRealModel(player)

	for _,model in pairs(workspace:GetDescendants()) do
		if model:IsA("Model") and model.Name == player.Name then

			if model:FindFirstChildWhichIsA("AudioEmitter", true)
			or model:FindFirstChild("GunSource", true) then
				return model
			end

		end
	end

end

-- funcion de Team etc
local function aplicarHitbox(player)

    if player == LocalPlayer then return end

    local function actualizar()

        local model = getRealModel(player)
        if not model then return end

        local root = model:FindFirstChild("HumanoidRootPart")
        local hum = model:FindFirstChildOfClass("Humanoid")

        if not root or not hum then return end

        local myTeam = LocalPlayer.Team and LocalPlayer.Team.Name
        local targetTeam = player.Team and player.Team.Name

        local expand = false

        if myTeam == "Sheriffs" and targetTeam == "Criminals" then
            expand = true
        elseif myTeam == "Criminals" and targetTeam == "Sheriffs" then
            expand = true
        end

        if expand and HitboxEnabled then

	root.Size = Vector3.new(HitboxSize,HitboxSize,HitboxSize)
	root.Transparency = HitboxTransparency
	root.CanCollide = false

end

    end

    while player.Parent do
        actualizar()
        task.wait(1)
    end

end

for _,player in pairs(Players:GetPlayers()) do
	task.spawn(function()
		aplicarHitbox(player)
	end)
end

Players.PlayerAdded:Connect(function(player)
	task.spawn(function()
		aplicarHitbox(player)
	end)
end)
