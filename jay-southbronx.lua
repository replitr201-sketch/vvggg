-- =============================================
-- JAY SOUTH BRONX THE TRENCHES SCRIPT
-- Key: JAY01
-- =============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ==================== KEY SYSTEM ====================
local CORRECT_KEY = "JAY01"
local enteredKey = CORRECT_KEY

if enteredKey ~= CORRECT_KEY then
    print("❌ Key incorrecta. La key correcta es: JAY01")
    return
end

print("✅ JAY SCRIPT SOUTH BRONX THE TRENCHES - Cargado correctamente con Key JAY01")

-- ==================== BYPASS BÁSICO ANTI-CHEAT ====================
pcall(function()
    local mt = getrawmetatable(game)
    local oldNamecall = mt.__namecall
    local oldIndex = mt.__index
    
    setreadonly(mt, false)
    
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if method == "FireServer" and (self.Name:find("Anti") or self.Name:find("Ban") or self.Name:find("Kick") or self.Name:find("Detect")) then
            return
        end
        return oldNamecall(self, ...)
    end)
    
    mt.__index = newcclosure(function(self, key)
        if key == "Kick" or key == "Ban" then
            return nil
        end
        return oldIndex(self, key)
    end)
    
    setreadonly(mt, true)
    hookfunction(game:GetService("LogService").MessageOut, function() end)
end)

print("🛡️ Bypass anti-baneo cargado (básico)")

-- ==================== VARIABLES GLOBALES ====================
getgenv().JAY = getgenv().JAY or {}

getgenv().JAY.SilentAim = false
getgenv().JAY.HitboxHead = false
getgenv().JAY.HitboxTorso = false
getgenv().JAY.HitboxSize = 15

getgenv().JAY.ESPEnabled = false
getgenv().JAY.BoxEnabled = true
getgenv().JAY.HealthEnabled = true
getgenv().JAY.HandItemEnabled = true

getgenv().JAY.WalkSpeed = 16
getgenv().JAY.DeltaTool = false
getgenv().JAY.AutoFarm = false

-- ==================== ESP ====================
local ESPDrawings = {}

local function createESP(player)
    if player == LocalPlayer then return end
    
    local box = Drawing.new("Square")
    box.Thickness = 2
    box.Filled = false
    box.Transparency = 0.8
    box.Color = Color3.fromRGB(255, 0, 0)
    
    local healthBar = Drawing.new("Square")
    healthBar.Thickness = 1
    healthBar.Filled = true
    healthBar.Transparency = 0.8
    healthBar.Color = Color3.fromRGB(0, 255, 0)
    
    local nameText = Drawing.new("Text")
    nameText.Size = 14
    nameText.Center = true
    nameText.Outline = true
    nameText.Color = Color3.fromRGB(255, 255, 255)
    
    local toolText = Drawing.new("Text")
    toolText.Size = 13
    toolText.Center = true
    toolText.Outline = true
    toolText.Color = Color3.fromRGB(0, 255, 255)
    
    ESPDrawings[player] = {box = box, health = healthBar, name = nameText, tool = toolText}
end

local function updateESP()
    for player, drawings in pairs(ESPDrawings) do
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
            drawings.box.Visible = false
            drawings.health.Visible = false
            drawings.name.Visible = false
            drawings.tool.Visible = false
            continue
        end
        
        local root = player.Character.HumanoidRootPart
        local humanoid = player.Character:FindFirstChild("Humanoid")
        local tool = player.Character:FindFirstChildOfClass("Tool")
        
        local screenPos, onScreen = Camera:WorldToViewportPoint(root.Position)
        
        if onScreen and getgenv().JAY.ESPEnabled then
            local top = Camera:WorldToViewportPoint(root.Position + Vector3.new(0, 3, 0))
            local bottom = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
            
            local height = math.abs(top.Y - bottom.Y)
            local width = height * 0.6
            
            if getgenv().JAY.BoxEnabled then
                drawings.box.Size = Vector2.new(width, height)
                drawings.box.Position = Vector2.new(screenPos.X - width/2, screenPos.Y - height/2)
                drawings.box.Visible = true
            else
                drawings.box.Visible = false
            end
            
            if getgenv().JAY.HealthEnabled and humanoid then
                local healthPercent = humanoid.Health / humanoid.MaxHealth
                drawings.health.Size = Vector2.new(4, height * healthPercent)
                drawings.health.Position = Vector2.new(screenPos.X - width/2 - 8, screenPos.Y - height/2 + (height * (1 - healthPercent)))
                drawings.health.Visible = true
            else
                drawings.health.Visible = false
            end
            
            drawings.name.Text = player.Name
            drawings.name.Position = Vector2.new(screenPos.X, screenPos.Y - height/2 - 20)
            drawings.name.Visible = true
            
            if getgenv().JAY.HandItemEnabled and tool then
                drawings.tool.Text = tool.Name
                drawings.tool.Position = Vector2.new(screenPos.X, screenPos.Y + height/2 + 5)
                drawings.tool.Visible = true
            else
                drawings.tool.Visible = false
            end
        else
            drawings.box.Visible = false
            drawings.health.Visible = false
            drawings.name.Visible = false
            drawings.tool.Visible = false
        end
    end
end

-- Crear ESP para jugadores
for _, player in ipairs(Players:GetPlayers()) do
    createESP(player)
end
Players.PlayerAdded:Connect(createESP)

RunService.RenderStepped:Connect(function()
    updateESP()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = getgenv().JAY.WalkSpeed
    end
end)

print("🎨 ESP + WalkSpeed cargados")
StarterGui:SetCore("SendNotification", {
    Title = "JAY SCRIPT",
    Text = "South Bronx The Trenches cargado!\nKey: JAY01",
    Duration = 5
})
