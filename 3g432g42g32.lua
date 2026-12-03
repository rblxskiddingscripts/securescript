-- [[ OBSIDIAN CORE ]] --
-- Created by Jimothy for Wreck User

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local PathfindingService = game:GetService("PathfindingService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- [[ CONFIGURATION ]] --
local USE_EXECUTOR = false
local WORKINK_URL = "https://work.ink/3cMQ/key-system"
local VERIFY_ENDPOINT = "https://roblox-key-system.jasono0394.workers.dev/verify"

local isPremiumUnlocked = not USE_EXECUTOR
local verifying = false

-- [[ UI LIBRARY ]] --
local function Create(instance, props, children)
	local obj = Instance.new(instance)
	for k, v in pairs(props or {}) do
		obj[k] = v
	end
	for _, child in pairs(children or {}) do
		child.Parent = obj
	end
	return obj
end

local function CreateGradient(parent, color1, color2, rotation)
    return Create("UIGradient", {
        Color = ColorSequence.new(color1, color2),
        Rotation = rotation or 90,
        Parent = parent
    })
end

local FontBold = Enum.Font.GothamBold
local FontLight = Enum.Font.Gotham

local ScreenGui = Create("ScreenGui", {
	Name = "ObsidianCore",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = LocalPlayer:WaitForChild("PlayerGui")
})

-- Floating Open Button
local OpenBtn = Create("TextButton", {
    Name = "OpenBtn",
    Size = UDim2.new(0, 50, 0, 50),
    Position = UDim2.new(0, 20, 0, 20),
    BackgroundColor3 = Color3.fromRGB(15, 15, 15),
    Text = "O",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = FontBold,
    TextSize = 22,
    Visible = false,
    Parent = ScreenGui
})
Create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = OpenBtn })
Create("UIStroke", { Color = Color3.fromRGB(0, 122, 255), Thickness = 2, Parent = OpenBtn })
CreateGradient(OpenBtn, Color3.fromRGB(30, 30, 30), Color3.fromRGB(5, 5, 5), 45)

-- Main Frame
local MainFrame = Create("Frame", {
	Name = "MainFrame",
	Size = UDim2.new(0, 640, 0, 460),
	Position = UDim2.new(0.5, -320, 0.5, -230),
	BackgroundColor3 = Color3.fromRGB(10, 10, 10),
	BorderSizePixel = 0,
	Parent = ScreenGui
})
Create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = MainFrame })
CreateGradient(MainFrame, Color3.fromRGB(25, 25, 25), Color3.fromRGB(8, 8, 8), 90)
Create("UIStroke", { Color = Color3.fromRGB(45, 45, 45), Thickness = 1, Parent = MainFrame })

-- Top Bar
local TopBar = Create("Frame", {
	Size = UDim2.new(1, 0, 0, 40),
	BackgroundColor3 = Color3.fromRGB(15, 15, 15),
	BorderSizePixel = 0,
	Parent = MainFrame
})
Create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = TopBar })
Create("Frame", { Size = UDim2.new(1, 0, 0, 15), Position = UDim2.new(0, 0, 1, -15), BackgroundColor3 = Color3.fromRGB(15, 15, 15), BorderSizePixel = 0, Parent = TopBar })

Create("TextLabel", {
	Text = "OBSIDIAN CORE",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	BackgroundTransparency = 1,
	Font = FontBold,
	TextSize = 14,
	Position = UDim2.new(0, 20, 0, 0),
	Size = UDim2.new(0, 150, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = TopBar
})

-- Window Controls
local CloseBtn = Create("TextButton", {
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -40, 0.5, -15),
    BackgroundTransparency = 1,
    Text = "✕",
    TextColor3 = Color3.fromRGB(150, 150, 150),
    Font = FontBold,
    TextSize = 16,
    Parent = TopBar
})
CloseBtn.MouseEnter:Connect(function() CloseBtn.TextColor3 = Color3.fromRGB(255, 65, 65) end)
CloseBtn.MouseLeave:Connect(function() CloseBtn.TextColor3 = Color3.fromRGB(150, 150, 150) end)
CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    OpenBtn.Visible = true
end)

OpenBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    OpenBtn.Visible = false
end)

-- Sidebar
local Sidebar = Create("Frame", {
	Size = UDim2.new(0, 170, 1, -40),
	Position = UDim2.new(0, 0, 0, 40),
	BackgroundColor3 = Color3.fromRGB(15, 15, 15),
	BorderSizePixel = 0,
	Parent = MainFrame
})
CreateGradient(Sidebar, Color3.fromRGB(20, 20, 20), Color3.fromRGB(10, 10, 10), 0)

local ContentArea = Create("Frame", {
	Size = UDim2.new(1, -170, 1, -50),
	Position = UDim2.new(0, 170, 0, 45),
	BackgroundColor3 = Color3.fromRGB(12, 12, 12),
	BorderSizePixel = 0,
	Parent = MainFrame
})

-- Tab Logic
local tabs = {}
local activeTab = nil

local function CreateTab(name, icon)
	local btn = Create("TextButton", {
		Size = UDim2.new(1, -16, 0, 38),
		Position = UDim2.new(0, 8, 0, 8 + (#tabs * 40)),
		BackgroundColor3 = Color3.fromRGB(25, 25, 25),
		BackgroundTransparency = 1,
		Text = "  " .. icon .. "   " .. name,
		TextColor3 = Color3.fromRGB(160, 160, 160),
		Font = FontLight,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Sidebar
	})
	Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = btn })

	local content = Create("ScrollingFrame", {
		Size = UDim2.new(1, -30, 1, -20),
		Position = UDim2.new(0, 15, 0, 10),
		BackgroundTransparency = 1,
		Visible = false,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromRGB(60, 60, 60),
		Parent = ContentArea
	})
	Create("UIListLayout", { Padding = UDim.new(0, 8), Parent = content })
    
    local tabData = {Button = btn, Content = content}
	table.insert(tabs, tabData)

	btn.MouseEnter:Connect(function()
        if activeTab ~= tabData then
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundTransparency = 0.6, TextColor3 = Color3.fromRGB(220, 220, 220)}):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if activeTab ~= tabData then
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(160, 160, 160)}):Play()
        end
    end)

	btn.MouseButton1Click:Connect(function()
		for _, t in pairs(tabs) do
            TweenService:Create(t.Button, TweenInfo.new(0.2), {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(160, 160, 160)}):Play()
			t.Content.Visible = false
		end
		btn.BackgroundTransparency = 0
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		content.Visible = true
        activeTab = tabData
	end)

	return content
end

-- [[ UI COMPONENTS ]] --
local function CreateToggle(parent, text, callback)
	local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(22, 22, 22), Parent = parent })
	Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = frame })
	Create("TextLabel", { Text = text, TextColor3 = Color3.fromRGB(230, 230, 230), BackgroundTransparency = 1, Font = FontLight, TextSize = 13, Position = UDim2.new(0, 15, 0, 0), Size = UDim2.new(1, -70, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })

	local bg = Create("Frame", { Size = UDim2.new(0, 38, 0, 20), Position = UDim2.new(1, -53, 0.5, -10), BackgroundColor3 = Color3.fromRGB(40, 40, 40), Parent = frame })
	Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = bg })
	local knob = Create("Frame", { Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, 2, 0.5, -8), BackgroundColor3 = Color3.fromRGB(255, 255, 255), Parent = bg })
	Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })

	local isToggled = false
	local btn = Create("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", Parent = frame })

	btn.MouseButton1Click:Connect(function()
		isToggled = not isToggled
		local targetColor = isToggled and Color3.fromRGB(0, 122, 255) or Color3.fromRGB(40, 40, 40)
		local targetPos = isToggled and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
		TweenService:Create(bg, TweenInfo.new(0.2), {BackgroundColor3 = targetColor}):Play()
		TweenService:Create(knob, TweenInfo.new(0.2), {Position = targetPos}):Play()
		callback(isToggled)
	end)
end

local function CreateSlider(parent, text, min, max, default, callback)
	local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(22, 22, 22), Parent = parent })
	Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = frame })
	Create("TextLabel", { Text = text, TextColor3 = Color3.fromRGB(230, 230, 230), BackgroundTransparency = 1, Font = FontLight, TextSize = 13, Position = UDim2.new(0, 15, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })

	local valLabel = Create("TextLabel", { Text = tostring(default), TextColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 1, Font = FontBold, TextSize = 13, Position = UDim2.new(0.4, 0, 0, 0), Size = UDim2.new(0.15, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })

	local barBg = Create("Frame", { Size = UDim2.new(0.35, 0, 0, 5), Position = UDim2.new(0.6, 0, 0.5, -2.5), BackgroundColor3 = Color3.fromRGB(40, 40, 40), Parent = frame })
	Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = barBg })

	local fill = Create("Frame", { Size = UDim2.new((default - min) / (max - min), 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 122, 255), Parent = barBg })
	Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = fill })

	local btn = Create("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", Parent = barBg })

	local dragging = false
	btn.MouseButton1Down:Connect(function() dragging = true end)
	UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local mouseX = UserInputService:GetMouseLocation().X
			local barX = barBg.AbsolutePosition.X
			local barW = barBg.AbsoluteSize.X
			if barW == 0 then return end
			local percent = math.clamp((mouseX - barX) / barW, 0, 1)
			fill.Size = UDim2.new(percent, 0, 1, 0)
			local val = math.floor(min + (max - min) * percent)
			valLabel.Text = tostring(val)
			callback(val)
		end
	end)
end

local function CreateButton(parent, text, callback)
    local btn = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Color3.fromRGB(25, 25, 25),
        Text = text,
        TextColor3 = Color3.fromRGB(230, 230, 230),
        Font = FontLight,
        TextSize = 13,
        Parent = parent
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = btn })
    Create("UIStroke", { Color = Color3.fromRGB(45, 45, 45), Thickness = 1, Parent = btn })
    
    btn.MouseEnter:Connect(function() TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(40, 40, 40)}):Play() end)
    btn.MouseLeave:Connect(function() TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(25, 25, 25)}):Play() end)
    
    btn.MouseButton1Click:Connect(function()
        btn.TextColor3 = Color3.fromRGB(0, 122, 255)
        task.wait(0.1)
        btn.TextColor3 = Color3.fromRGB(230, 230, 230)
        callback(btn) -- Pass the button instance to avoid closure nil errors
    end)
    return btn
end

-- [[ TABS SETUP ]] --
local WelcomeTab = CreateTab("Welcome", "👋")
local MainTab = CreateTab("Movement", "🏃")
local VisualsTab = CreateTab("Visuals", "👁️")
local PlayerTab = CreateTab("Players", "👥")
local PremiumTab = CreateTab("NOA Premium", "💎")
local SlapBattlesTab = CreateTab("Slap Battles", "👊")

-- Set default tab
tabs[1].Button.BackgroundTransparency = 0
tabs[1].Button.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
tabs[1].Button.TextColor3 = Color3.fromRGB(255, 255, 255)
tabs[1].Content.Visible = true
activeTab = tabs[1]

-- [[ WELCOME TAB ]] --
local WelcomeContainer = Create("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Parent = WelcomeTab
})

local AvatarFrame = Create("Frame", {
    Size = UDim2.new(0, 80, 0, 80),
    Position = UDim2.new(0.5, -40, 0, 20),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    Parent = WelcomeContainer
})
Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = AvatarFrame })
local AvatarImg = Create("ImageLabel", {
    Size = UDim2.new(1, -4, 1, -4),
    Position = UDim2.new(0, 2, 0, 2),
    BackgroundTransparency = 1,
    Image = "rbxthumb://type=AvatarHeadShot&id="..LocalPlayer.UserId.."&w=150&h=150",
    Parent = AvatarFrame
})
Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = AvatarImg })

local WelcomeText = Create("TextLabel", {
    Text = "Welcome, " .. LocalPlayer.Name,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 1,
    Font = FontBold,
    TextSize = 22,
    Position = UDim2.new(0, 0, 0, 110),
    Size = UDim2.new(1, 0, 0, 30),
    TextXAlignment = Enum.TextXAlignment.Center,
    Parent = WelcomeContainer
})

local StatusText = Create("TextLabel", {
    Text = isPremiumUnlocked and "Status: PREMIUM" or "Status: FREE USER",
    TextColor3 = isPremiumUnlocked and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(231, 76, 60),
    BackgroundTransparency = 1,
    Font = FontLight,
    TextSize = 14,
    Position = UDim2.new(0, 0, 0, 145),
    Size = UDim2.new(1, 0, 0, 20),
    TextXAlignment = Enum.TextXAlignment.Center,
    Parent = WelcomeContainer
})

local SubText = Create("TextLabel", {
    Text = "Obsidian Core is ready. Select a tab on the left to begin.",
    TextColor3 = Color3.fromRGB(150, 150, 150),
    BackgroundTransparency = 1,
    Font = FontLight,
    TextSize = 13,
    Position = UDim2.new(0, 0, 0, 200),
    Size = UDim2.new(1, 0, 0, 20),
    TextXAlignment = Enum.TextXAlignment.Center,
    Parent = WelcomeContainer
})

-- Welcome Animation
AvatarFrame.Position = UDim2.new(0.5, -40, 0, -80)
WelcomeText.TextTransparency = 1
StatusText.TextTransparency = 1
task.spawn(function()
    task.wait(0.1)
    TweenService:Create(AvatarFrame, TweenInfo.new(0.8, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, -40, 0, 20)}):Play()
    task.wait(0.3)
    TweenService:Create(WelcomeText, TweenInfo.new(0.4), {TextTransparency = 0}):Play()
    task.wait(0.2)
    TweenService:Create(StatusText, TweenInfo.new(0.4), {TextTransparency = 0}):Play()
end)

-- [[ MOVEMENT TAB ]] --
CreateToggle(MainTab, "Enable Fly", function(state)
	local char = LocalPlayer.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	if state then
		local bv = Instance.new("BodyVelocity", hrp)
		bv.Name = "ObsidianFlyBV"
		bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bv.Velocity = Vector3.new(0,0,0)
		local bg = Instance.new("BodyGyro", hrp)
		bg.Name = "ObsidianFlyBG"
		bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
		bg.P = 9e4
		bg.CFrame = hrp.CFrame
        
		task.spawn(function()
			while bv.Parent and char.Parent do
				local cam = workspace.CurrentCamera
				local moveDir = Vector3.new(0,0,0)
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0,1,0) end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir = moveDir - Vector3.new(0,1,0) end
				bv.Velocity = moveDir * 50
				bg.CFrame = cam.CFrame
				RunService.RenderStepped:Wait()
			end
		end)
	else
		if hrp:FindFirstChild("ObsidianFlyBV") then hrp.ObsidianFlyBV:Destroy() end
		if hrp:FindFirstChild("ObsidianFlyBG") then hrp.ObsidianFlyBG:Destroy() end
	end
end)

CreateSlider(MainTab, "Walk Speed", 16, 200, 16, function(val)
	local char = LocalPlayer.Character
	if char and char:FindFirstChild("Humanoid") then char.Humanoid.WalkSpeed = val end
end)

CreateSlider(MainTab, "Jump Power", 50, 500, 50, function(val)
	local char = LocalPlayer.Character
	if char and char:FindFirstChild("Humanoid") then 
        char.Humanoid.JumpPower = val 
        char.Humanoid.UseJumpPower = true
    end
end)

CreateToggle(MainTab, "Infinite Jump", function(state)
    RunService:BindToRenderStep("InfJump", 1, function()
        if state and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end)
end)

CreateToggle(MainTab, "Noclip", function(state)
    RunService.Stepped:Connect(function()
        if state and LocalPlayer.Character then
            for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
                if v:IsA("BasePart") and v.CanCollide then v.CanCollide = false end
            end
        end
    end)
end)

-- [[ VISUALS TAB ]] --
CreateToggle(VisualsTab, "Fullbright", function(state)
    if state then
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 2
    else
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        Lighting.Brightness = 1
    end
end)

local espHighlights = {}
CreateToggle(VisualsTab, "Player ESP", function(state)
    if state then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hl = Instance.new("Highlight", plr.Character)
                hl.FillColor = Color3.fromRGB(255, 0, 0)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                espHighlights[plr] = hl
            end
        end
        Players.PlayerAdded:Connect(function(plr)
            plr.CharacterAdded:Connect(function(char)
                if state then
                    local hl = Instance.new("Highlight", char)
                    hl.FillColor = Color3.fromRGB(255, 0, 0)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    espHighlights[plr] = hl
                end
            end)
        end)
    else
        for plr, hl in pairs(espHighlights) do
            if hl then hl:Destroy() end
        end
        espHighlights = {}
    end
end)

-- [[ PLAYERS TAB ]] --
local SelectedPlayer = nil
local playerButtons = {}

local function UpdatePlayerList()
	for _, btn in pairs(playerButtons) do btn:Destroy() end
	playerButtons = {}
	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local btn = Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 45),
				BackgroundColor3 = Color3.fromRGB(22, 22, 22),
				Text = "",
				Parent = PlayerTab
			})
			Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = btn })
			local img = Create("ImageLabel", {
				Size = UDim2.new(0, 32, 0, 32),
				Position = UDim2.new(0, 8, 0.5, -16),
				BackgroundTransparency = 1,
				Image = "rbxthumb://type=AvatarHeadShot&id=" .. plr.UserId .. "&w=48&h=48",
				Parent = btn
			})
			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = img })
			Create("TextLabel", {
				Text = plr.Name,
				TextColor3 = Color3.fromRGB(220, 220, 220),
				BackgroundTransparency = 1,
				Font = FontLight,
				TextSize = 13,
				Position = UDim2.new(0, 50, 0, 0),
				Size = UDim2.new(1, -55, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = btn
			})
			btn.MouseEnter:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40) end)
			btn.MouseLeave:Connect(function() if SelectedPlayer ~= plr then btn.BackgroundColor3 = Color3.fromRGB(22, 22, 22) end end)
			btn.MouseButton1Click:Connect(function()
				SelectedPlayer = plr
				for _, b in pairs(playerButtons) do b.BackgroundColor3 = Color3.fromRGB(22, 22, 22) end
				btn.BackgroundColor3 = Color3.fromRGB(0, 122, 255)
			end)
			table.insert(playerButtons, btn)
		end
	end
end

Players.PlayerAdded:Connect(UpdatePlayerList)
Players.PlayerRemoving:Connect(function(plr)
	if SelectedPlayer == plr then SelectedPlayer = nil end
	UpdatePlayerList()
end)
UpdatePlayerList()

CreateButton(PlayerTab, "Teleport to Selected", function()
    if SelectedPlayer and SelectedPlayer.Character and LocalPlayer.Character then
        local hrp = SelectedPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            LocalPlayer.Character.HumanoidRootPart.CFrame = hrp.CFrame * CFrame.new(0, 0, 3)
        end
    end
end)

-- [[ NOA PREMIUM TAB ]] --
local noaActive = false
local noaMode = "None"
local cachedParts = {}
local heldPart = nil

-- Check if a part belongs to a character to prevent flinging players
local function isCharacterPart(part)
    local model = part:FindFirstAncestorOfClass("Model")
    if model and model:FindFirstChildOfClass("Humanoid") then
        return true
    end
    return false
end

local function UpdateCachedParts()
    cachedParts = {}
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart
    
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and not v.Anchored and not isCharacterPart(v) and (v.Position - hrp.Position).Magnitude < 35 then
            table.insert(cachedParts, v)
        end
    end
end

CreateToggle(PremiumTab, "Enable NOA System", function(state)
    if not isPremiumUnlocked then return end
    noaActive = state
    if noaActive then
        UpdateCachedParts()
    else
        noaMode = "None"
        if heldPart then
            heldPart.Anchored = false
            heldPart.CanCollide = true
            heldPart = nil
        end
        cachedParts = {}
    end
end)

CreateButton(PremiumTab, "Refresh Nearby Objects", function()
    if not isPremiumUnlocked or not noaActive then return end
    UpdateCachedParts()
end)

-- Pick up and Throw (Fixed Flings & Collision & Character Parts)
Mouse.Button1Down:Connect(function()
	if not noaActive or not isPremiumUnlocked or noaMode ~= "None" then return end
	if heldPart then return end
	local target = Mouse.Target
    -- Ensure we aren't grabbing a player's limb
	if target and target:IsA("BasePart") and not target.Anchored and not isCharacterPart(target) then
        heldPart = target
        heldPart.CanCollide = false -- Only disable collision for the grabbed part
        heldPart.Anchored = true -- Anchor it so it doesn't fling the player
        heldPart.AssemblyLinearVelocity = Vector3.zero -- Reset velocity to prevent pulling
        heldPart.AssemblyAngularVelocity = Vector3.zero
        
        local conn
        conn = RunService.RenderStepped:Connect(function()
            if not heldPart then conn:Disconnect() return end
            heldPart.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3, 0))
        end)
	end
end)

Mouse.Button1Up:Connect(function()
	if heldPart then
        heldPart.Anchored = false
        heldPart.CanCollide = true -- Restore collision when dropped
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local dir = (Mouse.Hit.Position - LocalPlayer.Character.HumanoidRootPart.Position).Unit
            heldPart:ApplyImpulse(dir * 500) 
        end
        heldPart = nil
	end
end)

-- NOA Formations Loop
RunService.Heartbeat:Connect(function()
    if not noaActive or not isPremiumUnlocked or noaMode == "None" or #cachedParts == 0 then return end
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart

    if noaMode == "Pull" then
        for i, part in pairs(cachedParts) do
            if part and part.Parent and not isCharacterPart(part) then
                part.CFrame = part.CFrame:Lerp(hrp.CFrame * CFrame.new(math.random(-5, 5), math.random(-5, 5), math.random(-5, 5)), 0.1)
            end
        end
    elseif noaMode == "Push" then
        for i, part in pairs(cachedParts) do
            if part and part.Parent and not isCharacterPart(part) then
                local dir = (part.Position - hrp.Position).Unit
                part.CFrame = part.CFrame + (dir * 1)
            end
        end
    elseif noaMode == "Ring" then
        local radius = 10
        for i, part in pairs(cachedParts) do
            if part and part.Parent and not isCharacterPart(part) then
                local angle = (i / #cachedParts) * math.pi * 2
                local targetPos = hrp.Position + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
                part.CFrame = part.CFrame:Lerp(CFrame.new(targetPos), 0.2)
            end
        end
    end
end)

-- Fixed Closure Error by passing the button instance
CreateButton(PremiumTab, "Pull Nearby Objects", function(btn)
    if not isPremiumUnlocked or not noaActive then return end
    noaMode = (noaMode == "Pull") and "None" or "Pull"
    btn.Text = (noaMode == "Pull") and "Pulling... (Click to Stop)" or "Pull Nearby Objects"
end)

CreateButton(PremiumTab, "Push Nearby Objects", function(btn)
    if not isPremiumUnlocked or not noaActive then return end
    noaMode = (noaMode == "Push") and "None" or "Push"
    btn.Text = (noaMode == "Push") and "Pushing... (Click to Stop)" or "Push Nearby Objects"
end)

CreateButton(PremiumTab, "Ring Formation", function(btn)
    if not isPremiumUnlocked or not noaActive then return end
    noaMode = (noaMode == "Ring") and "None" or "Ring"
    btn.Text = (noaMode == "Ring") and "Ringing... (Click to Stop)" or "Ring Formation"
end)


-- [[ SLAP BATTLES TAB ]] --
-- Variables to track states
local sbAutoSlap = false
local sbHitbox
local sbHitboxSize = 5
local sbAntiFallLobby = nil
local sbAntiFallRace = nil
local sbESP = false
local sbESPName = false
local sbESPDist = false
local sbESPGlove = false
local sbESPSlaps = false
local sbESPColor = Color3.fromRGB(255, 0, 0)
local sbAutoFarmSlap = false
local sbAutoFarmIsland = false

-- ESP Function
local function updateSBESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local head = char:FindFirstChild("Head")
            
            if sbESP then
                if not char:FindFirstChild("SB_ESP_H") then
                    local hl = Instance.new("Highlight")
                    hl.Name = "SB_ESP_H"
                    hl.FillColor = sbESPColor
                    hl.OutlineColor = sbESPColor
                    hl.FillTransparency = 0.5
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = char
                else
                    char.SB_ESP_H.FillColor = sbESPColor
                    char.SB_ESP_H.OutlineColor = sbESPColor
                end
            else
                if char:FindFirstChild("SB_ESP_H") then char.SB_ESP_H:Destroy() end
            end
            
            if (sbESPName or sbESPDist or sbESPGlove or sbESPSlaps) and head then
                local bg = char:FindFirstChild("SB_ESP")
                if not bg then
                    bg = Instance.new("BillboardGui")
                    bg.Name = "SB_ESP"
                    bg.Size = UDim2.new(0, 120, 0, 40)
                    bg.StudsOffset = Vector3.new(0, 2.5, 0)
                    bg.AlwaysOnTop = true
                    bg.Parent = char
                    
                    local tl = Instance.new("TextLabel")
                    tl.Name = "Text"
                    tl.Size = UDim2.new(1, 0, 1, 0)
                    tl.BackgroundTransparency = 1
                    tl.TextSize = 14
                    tl.Font = FontBold
                    tl.TextStrokeTransparency = 0
                    tl.TextColor3 = sbESPColor
                    tl.TextYAlignment = Enum.TextYAlignment.Top
                    tl.Parent = bg
                    bg.Adornee = head
                end
                
                local text = ""
                if sbESPName then text = player.Name end
                if sbESPDist then
                    local myChar = LocalPlayer.Character
                    if myChar and myChar:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("HumanoidRootPart") then
                        local dist = math.floor((myChar.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude)
                        text = text ~= "" and text .. "\n" .. dist .. " studs" or dist .. " studs"
                    end
                end
                if sbESPGlove then
                    local leaderstats = player:FindFirstChild("leaderstats")
                    if leaderstats and leaderstats:FindFirstChild("Glove") then
                        text = text ~= "" and text .. "\n" .. leaderstats.Glove.Value or leaderstats.Glove.Value
                    end
                end
                if sbESPSlaps then
                    local leaderstats = player:FindFirstChild("leaderstats")
                    if leaderstats and leaderstats:FindFirstChild("Slaps") then
                        text = text ~= "" and text .. "\n" .. leaderstats.Slaps.Value .. " Slaps" or leaderstats.Slaps.Value .. " Slaps"
                    end
                end
                bg.Text.Text = text
                bg.Text.TextColor3 = sbESPColor
            else
                if char:FindFirstChild("SB_ESP") then char.SB_ESP:Destroy() end
            end
        end
    end
end

RunService.RenderStepped:Connect(function()
    if sbESP or sbESPName or sbESPDist or sbESPGlove or sbESPSlaps then
        updateSBESP()
    end
end)

-- Auto Slap
CreateToggle(SlapBattlesTab, "Auto Slap", function(state)
    sbAutoSlap = state
    if state then
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:WaitForChild("HumanoidRootPart")
        
        sbHitbox = Instance.new("Part")
        sbHitbox.Size = Vector3.new(sbHitboxSize, sbHitboxSize, sbHitboxSize)
        sbHitbox.Anchored = true
        sbHitbox.CanCollide = false
        sbHitbox.Transparency = 1
        sbHitbox.Parent = workspace
        
        RunService.Heartbeat:Connect(function()
            if not sbAutoSlap or not sbHitbox then return end
            sbHitbox.CFrame = hrp.CFrame
            
            for _, v in pairs(workspace:GetPartsInPart(sbHitbox)) do
                local model = v:FindFirstAncestorOfClass("Model")
                local plr = Players:GetPlayerFromCharacter(model)
                if plr and plr ~= LocalPlayer then
                    local tool = char:FindFirstChildOfClass("Tool")
                    if tool then tool:Activate() end
                    break
                end
            end
        end)
    else
        if sbHitbox then sbHitbox:Destroy() sbHitbox = nil end
    end
end)

CreateSlider(SlapBattlesTab, "Hitbox Size", 1, 15, 5, function(val)
    sbHitboxSize = val
    if sbHitbox then sbHitbox.Size = Vector3.new(val, val, val) end
end)

-- Anti Fall
CreateToggle(SlapBattlesTab, "Anti Fall Lobby", function(state)
    if state then
        sbAntiFallLobby = Instance.new("Part")
        sbAntiFallLobby.Size = Vector3.new(1000, 3, 1000)
        sbAntiFallLobby.Position = Vector3.new(0, -10, 0)
        sbAntiFallLobby.Anchored = true
        sbAntiFallLobby.Transparency = 0.5
        sbAntiFallLobby.Parent = workspace
    else
        if sbAntiFallLobby then sbAntiFallLobby:Destroy() sbAntiFallLobby = nil end
    end
end)

CreateToggle(SlapBattlesTab, "Anti Fall Slap Race", function(state)
    if state then
        sbAntiFallRace = Instance.new("Part")
        sbAntiFallRace.Size = Vector3.new(200, 3, 200)
        sbAntiFallRace.Position = Vector3.new(3415, 235, -15)
        sbAntiFallRace.Anchored = true
        sbAntiFallRace.Transparency = 0.5
        sbAntiFallRace.Parent = workspace
    else
        if sbAntiFallRace then sbAntiFallRace:Destroy() sbAntiFallRace = nil end
    end
end)

-- Auto Farm Slap
CreateToggle(SlapBattlesTab, "Auto Farm Slap (Lobby)", function(state)
    sbAutoFarmSlap = state
    if state then
        task.spawn(function()
            while sbAutoFarmSlap do
                local char = LocalPlayer.Character
                if not char or not char:FindFirstChild("HumanoidRootPart") then task.wait(1) continue end
                local hrp = char.HumanoidRootPart
                
                -- Find nearest player
                local nearest = nil
                local dist = math.huge
                for _, plr in pairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                        local d = (hrp.Position - plr.Character.HumanoidRootPart.Position).Magnitude
                        if d < dist then dist = d nearest = plr end
                    end
                end
                
                if nearest and nearest.Character then
                    hrp.CFrame = nearest.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
                    task.wait(0.1)
                    local tool = char:FindFirstChildOfClass("Tool")
                    if tool then tool:Activate() end
                end
                task.wait(0.1)
            end
        end)
    end
end)

-- Auto Farm Island Slaps
local function getSlapples()
    local arena = workspace:FindFirstChild("Arena")
    if not arena then return {} end
    local island5 = arena:FindFirstChild("island5")
    if not island5 then return {} end
    local slapplesFolder = island5:FindFirstChild("Slapples")
    if not slapplesFolder then return {} end
    
    local res = {}
    for _, child in pairs(slapplesFolder:GetChildren()) do
        if child:IsA("Model") and (child.Name == "Slapple" or child.Name == "GoldenSlapple") then
            local part = child:FindFirstChildWhichIsA("BasePart")
            if part then table.insert(res, part) end
        end
    end
    return res
end

CreateToggle(SlapBattlesTab, "Auto Farm Island Slaps", function(state)
    sbAutoFarmIsland = state
    if state then
        task.spawn(function()
            local char = LocalPlayer.Character
            if not char then return end
            local hrp = char:WaitForChild("HumanoidRootPart")
            local startCFrame = hrp.CFrame
            
            while sbAutoFarmIsland do
                local slapples = getSlapples()
                for _, v in pairs(slapples) do
                    if not sbAutoFarmIsland then break end
                    if v and v.Parent then
                        hrp.CFrame = v.CFrame + Vector3.new(0, 3, 0)
                        task.wait(0.15)
                    end
                end
                hrp.CFrame = startCFrame
                task.wait(0.5)
            end
        end)
    end
end)

-- Air Control
local airControlPower = 0
CreateSlider(SlapBattlesTab, "Air Control", 0, 20, 0, function(val)
    airControlPower = val
end)

RunService.RenderStepped:Connect(function()
    if airControlPower <= 0 then return end
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("Humanoid") or not char:FindFirstChild("HumanoidRootPart") then return end
    local hum = char.Humanoid
    if hum.FloorMaterial == Enum.Material.Air and hum.MoveDirection.Magnitude > 0 then
        local v = airControlPower / 7
        local vel = char.HumanoidRootPart.AssemblyLinearVelocity
        char.HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(vel.X + hum.MoveDirection.X * v, vel.Y, vel.Z + hum.MoveDirection.Z * v)
    end
end)

-- Slap Battles Teleports
CreateButton(SlapBattlesTab, "TP: Main Island", function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(-22, -5, 4)
    end
end)

CreateButton(SlapBattlesTab, "TP: Slapple Island", function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(-357, 51, -14)
    end
end)

CreateButton(SlapBattlesTab, "TP: Brazil Portal", function()
    local lobby = workspace:FindFirstChild("Lobby")
    local portal = lobby and lobby:FindFirstChild("brazil") and lobby.brazil:FindFirstChild("portal")
    if portal and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = portal.CFrame + Vector3.new(0, 5, 0)
    end
end)

-- Evil Brazil ESP
local screwHighlight, stepHighlight
CreateToggle(SlapBattlesTab, "ESP Screwdriver (Evil Brazil)", function(state)
    if state then
        local s = workspace:FindFirstChild("Screwdriver")
        if s then
            screwHighlight = Instance.new("Highlight")
            screwHighlight.FillColor = Color3.fromRGB(255, 0, 0)
            screwHighlight.OutlineColor = Color3.fromRGB(255, 0, 0)
            screwHighlight.FillTransparency = 0.5
            screwHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            screwHighlight.Parent = s
        end
    elseif screwHighlight then
        screwHighlight:Destroy()
        screwHighlight = nil
    end
end)

CreateToggle(SlapBattlesTab, "ESP Stepladder (Evil Brazil)", function(state)
    if state then
        local s = workspace:FindFirstChild("Stepladder")
        if s then
            stepHighlight = Instance.new("Highlight")
            stepHighlight.FillColor = Color3.fromRGB(255, 0, 0)
            stepHighlight.OutlineColor = Color3.fromRGB(255, 0, 0)
            stepHighlight.FillTransparency = 0.5
            stepHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            stepHighlight.Parent = s
        end
    elseif stepHighlight then
        stepHighlight:Destroy()
        stepHighlight = nil
    end
end)

CreateButton(SlapBattlesTab, "TP: Evil Brazil End", function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(1146, 71, -78)
    end
end)
