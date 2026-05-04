-- [[ TH SYSTEM V4.4 - SINTONIA RP EDITION ]] --
-- DEVELOPER: TH SYSTEM PRODUTOR -- TH MODZ PROGRAMADOR
-- CREDITS: TH SYSTEM STORY RJ

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- [[ CONFIGURAÇÃO FIREBASE ]] --
local DB_URL = "https://th-system-database-default-rtdb.firebaseio.com/"

local TargetGui = (RunService:IsStudio() or not pcall(function() return game:GetService("CoreGui") end)) and LocalPlayer:WaitForChild("PlayerGui") or game:GetService("CoreGui")

if TargetGui:FindFirstChild("TH_SYSTEM_V40") then TargetGui.TH_SYSTEM_V40:Destroy() end
local ScreenGui = Instance.new("ScreenGui", TargetGui); ScreenGui.Name = "TH_SYSTEM_V40"; ScreenGui.ResetOnSpawn = false

-- [[ VARIÁVEIS DE SEGURANÇA ]] --
local IsAuthenticated = false
local AntiLeakTriggered = false

-- [[ VARIÁVEIS DE CONTROLE ]] --
local AimActive, AimFOV = false, 150
local SilentAimActive = false
local FlyActive, FlySpeed = false, 50 
local KillAuraActive, KillAuraDist = false, 20
local PuxarItens = false
local GodModeActive = false
local AutoStatusActive = false
local TrollCarActive = false
local SpeedCarActive = false
local SpeedCarValue = 100
local MagnetActive = false
local IpSpoofActive = false
local SuperSilentActive = false
local MagicBulletActive = false 
local IgnoreWallsActive = false 

-- VARIÁVEIS DE ESP
local EspBox, EspLine, EspName, EspHealth, EspDist, EspWeapon = false, false, false, false, false, false

-- [[ FOV CIRCLE ]] --
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1.5; FOVCircle.Color = Color3.fromRGB(130, 0, 255); FOVCircle.Transparency = 0.7; FOVCircle.Visible = false

-- [[ FUNÇÕES DE SUPORTE ]] --
local function GetClosestPlayer()
    local target, dist = nil, AimFOV
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            local pos, vis = Camera:WorldToViewportPoint(p.Character.Head.Position)
            local mag = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
            
            if mag < dist then 
                if IgnoreWallsActive then
                    target = p; dist = mag
                else
                    local ray = Ray.new(Camera.CFrame.Position, (p.Character.Head.Position - Camera.CFrame.Position).Unit * 500)
                    local hit = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, p.Character})
                    if not hit then target = p; dist = mag end
                end
            end
        end
    end
    return target
end

-- [[ MENU SPECTATE (LADO DIREITO) ]] --
local SpecMenu = Instance.new("Frame", ScreenGui); SpecMenu.Size = UDim2.new(0, 180, 0, 300); SpecMenu.Position = UDim2.new(0.5, 120, 0.5, -150); SpecMenu.BackgroundColor3 = Color3.fromRGB(15, 15, 15); SpecMenu.Visible = false; Instance.new("UICorner", SpecMenu); Instance.new("UIStroke", SpecMenu).Color = Color3.fromRGB(130, 0, 255)
local SpecTitle = Instance.new("TextLabel", SpecMenu); SpecTitle.Size = UDim2.new(1, 0, 0, 30); SpecTitle.Text = "JOGADORES ONLINE"; SpecTitle.TextColor3 = Color3.fromRGB(130, 0, 255); SpecTitle.Font = "GothamBold"; SpecTitle.BackgroundTransparency = 1
local SpecScroll = Instance.new("ScrollingFrame", SpecMenu); SpecScroll.Size = UDim2.new(1, -10, 1, -70); SpecScroll.Position = UDim2.new(0, 5, 0, 35); SpecScroll.BackgroundTransparency = 1; SpecScroll.ScrollBarThickness = 2
local SpecListLayout = Instance.new("UIListLayout", SpecScroll); SpecListLayout.Padding = UDim.new(0, 5)
local StopSpec = Instance.new("TextButton", SpecMenu); StopSpec.Size = UDim2.new(1, -10, 0, 25); StopSpec.Position = UDim2.new(0, 5, 1, -30); StopSpec.BackgroundColor3 = Color3.fromRGB(200, 0, 0); StopSpec.Text = "PARAR DE ESPIAR"; StopSpec.TextColor3 = Color3.new(1,1,1); StopSpec.Font = "GothamBold"; Instance.new("UICorner", StopSpec)

StopSpec.MouseButton1Click:Connect(function() Camera.CameraSubject = LocalPlayer.Character.Humanoid end)

local function UpdateSpecList()
    for _, child in pairs(SpecScroll:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local b = Instance.new("TextButton", SpecScroll); b.Size = UDim2.new(1, 0, 0, 25); b.BackgroundColor3 = Color3.fromRGB(30, 30, 30); b.Text = p.Name; b.TextColor3 = Color3.new(1,1,1); b.Font = "Gotham"; b.TextSize = 10; Instance.new("UICorner", b)
            b.MouseButton1Click:Connect(function() if p.Character and p.Character:FindFirstChild("Humanoid") then Camera.CameraSubject = p.Character.Humanoid end end)
        end
    end
end

-- [[ TELA DE LOGIN ]] --
local Login = Instance.new("Frame", ScreenGui); Login.Name = "Login"; Login.Size = UDim2.new(0, 260, 0, 310); Login.Position = UDim2.new(0.5, -130, 0.5, -155); Login.BackgroundColor3 = Color3.fromRGB(10, 10, 10); Instance.new("UICorner", Login); Instance.new("UIStroke", Login).Color = Color3.fromRGB(130, 0, 255)
local L_TH = Instance.new("TextLabel", Login); L_TH.Size = UDim2.new(1,0,0,40); L_TH.Position = UDim2.new(0,0,0,20); L_TH.Text = "TH"; L_TH.TextColor3 = Color3.fromRGB(130, 0, 255); L_TH.Font = "GothamBold"; L_TH.TextSize = 35; L_TH.BackgroundTransparency = 1
local L_SYS = Instance.new("TextLabel", L_TH); L_SYS.Size = UDim2.new(1,0,0,20); L_SYS.Position = UDim2.new(0,0,1,-10); L_SYS.Text = "SYSTEM"; L_SYS.TextColor3 = Color3.new(1,1,1); L_SYS.Font = "GothamBold"; L_SYS.TextSize = 14; L_SYS.BackgroundTransparency = 1
local UserIn = Instance.new("TextBox", Login); UserIn.Size = UDim2.new(0, 200, 0, 45); UserIn.Position = UDim2.new(0.5, -100, 0.4, 10); UserIn.PlaceholderText = "NICK"; UserIn.BackgroundColor3 = Color3.fromRGB(20,20,20); UserIn.TextColor3 = Color3.new(1,1,1); Instance.new("UICorner", UserIn)
local KeyIn = Instance.new("TextBox", Login); KeyIn.Size = UDim2.new(0, 200, 0, 45); KeyIn.Position = UDim2.new(0.5, -100, 0.6, 15); KeyIn.PlaceholderText = "KEY"; KeyIn.BackgroundColor3 = Color3.fromRGB(20,20,20); KeyIn.TextColor3 = Color3.new(1,1,1); Instance.new("UICorner", KeyIn)
local LogBtn = Instance.new("TextButton", Login); LogBtn.Size = UDim2.new(0, 200, 0, 40); LogBtn.Position = UDim2.new(0.5, -100, 0.8, 15); LogBtn.BackgroundColor3 = Color3.fromRGB(130, 0, 255); LogBtn.Text = "ENTRAR NO SISTEMA"; LogBtn.TextColor3 = Color3.new(1,1,1); LogBtn.Font = "GothamBold"; Instance.new("UICorner", LogBtn)

-- [[ TELA DE INFO KEY ]] --
local InfoKey = Instance.new("Frame", ScreenGui); InfoKey.Size = UDim2.new(0, 240, 0, 180); InfoKey.Position = UDim2.new(0.5, -120, 0.5, -90); InfoKey.BackgroundColor3 = Color3.fromRGB(10, 10, 10); InfoKey.Visible = false; Instance.new("UICorner", InfoKey); Instance.new("UIStroke", InfoKey).Color = Color3.fromRGB(130, 0, 255)
local InfoTitle = Instance.new("TextLabel", InfoKey); InfoTitle.Size = UDim2.new(1, 0, 0, 30); InfoTitle.Text = "STATUS DA KEY"; InfoTitle.TextColor3 = Color3.fromRGB(130, 0, 255); InfoTitle.Font = "GothamBold"; InfoTitle.BackgroundTransparency = 1
local InfoUser = Instance.new("TextLabel", InfoKey); InfoUser.Size = UDim2.new(1, 0, 0, 20); InfoUser.Position = UDim2.new(0,0,0,40); InfoUser.Text = "USER: --"; InfoUser.TextColor3 = Color3.new(1,1,1); InfoUser.Font = "Gotham"; InfoUser.BackgroundTransparency = 1
local InfoDays = Instance.new("TextLabel", InfoKey); InfoDays.Size = UDim2.new(1, 0, 0, 20); InfoDays.Position = UDim2.new(0,0,0,65); InfoDays.Text = "DIAS: --"; InfoDays.TextColor3 = Color3.new(1,1,1); InfoDays.Font = "Gotham"; InfoDays.BackgroundTransparency = 1
local InfoPlan = Instance.new("TextLabel", InfoKey); InfoPlan.Size = UDim2.new(1, 0, 0, 20); InfoPlan.Position = UDim2.new(0,0,0,90); InfoPlan.Text = "PLANO: PREMIUM"; InfoPlan.TextColor3 = Color3.fromRGB(0, 255, 0); InfoPlan.Font = "GothamBold"; InfoPlan.BackgroundTransparency = 1
local StartBtn = Instance.new("TextButton", InfoKey); StartBtn.Size = UDim2.new(0, 180, 0, 35); StartBtn.Position = UDim2.new(0.5, -90, 0.75, 5); StartBtn.BackgroundColor3 = Color3.fromRGB(130, 0, 255); StartBtn.Text = "INICIAR SCRIPT"; StartBtn.TextColor3 = Color3.new(1,1,1); StartBtn.Font = "GothamBold"; Instance.new("UICorner", StartBtn)

-- [[ MENU PRINCIPAL ]] --
local Main = Instance.new("Frame", ScreenGui); Main.Name = "Frame"; Main.Size = UDim2.new(0, 220, 0, 420); Main.Position = UDim2.new(0.5, -110, 0.5, -210); Main.BackgroundColor3 = Color3.fromRGB(12, 12, 12); Main.Visible = false; Instance.new("UICorner", Main); Instance.new("UIStroke", Main).Color = Color3.fromRGB(130, 0, 255)
local Title = Instance.new("TextLabel", Main); Title.Size = UDim2.new(1, 0, 0, 40); Title.Position = UDim2.new(0, 0, 0, 10); Title.Text = "TH SYSTEM V4.4"; Title.TextColor3 = Color3.fromRGB(130, 0, 255); Title.Font = "GothamBold"; Title.TextSize = 16; Title.BackgroundTransparency = 1
local CloseBtn = Instance.new("TextButton", Main); CloseBtn.Size = UDim2.new(1, -20, 0, 35); CloseBtn.Position = UDim2.new(0, 10, 1, -45); CloseBtn.BackgroundColor3 = Color3.fromRGB(130, 0, 255); CloseBtn.Text = "FECHAR"; CloseBtn.TextColor3 = Color3.new(1, 1, 1); CloseBtn.Font = "GothamBold"; Instance.new("UICorner", CloseBtn)
local OpenBtn = Instance.new("TextButton", ScreenGui); OpenBtn.Size = UDim2.new(0, 45, 0, 45); OpenBtn.Position = UDim2.new(0, 10, 0.5, -22); OpenBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 12); OpenBtn.Text = "TH"; OpenBtn.TextColor3 = Color3.fromRGB(130, 0, 255); OpenBtn.Font = "GothamBold"; OpenBtn.Visible = false; Instance.new("UICorner", OpenBtn); Instance.new("UIStroke", OpenBtn).Color = Color3.fromRGB(130, 0, 255)
local Container = Instance.new("ScrollingFrame", Main); Container.Size = UDim2.new(1, -20, 1, -100); Container.Position = UDim2.new(0, 10, 0, 50); Container.BackgroundTransparency = 1; Container.ScrollBarThickness = 2; local curY = 0

-- [[ COMPONENTES UI ]] --
local function AddLabel(txt)
    local b = Instance.new("TextLabel", Container); b.Size = UDim2.new(1, 0, 0, 25); b.Position = UDim2.new(0,0,0,curY); b.BackgroundColor3 = Color3.fromRGB(130, 0, 255); b.Text = txt; b.TextColor3 = Color3.new(1,1,1); b.Font = "GothamBold"; b.TextSize = 11; Instance.new("UICorner", b); curY = curY + 30
end
local function AddToggle(name, callback)
    local f = Instance.new("Frame", Container); f.Size = UDim2.new(1, 0, 0, 25); f.Position = UDim2.new(0,0,0,curY); f.BackgroundTransparency = 1
    local t = Instance.new("TextLabel", f); t.Size = UDim2.new(0.7, 0, 1, 0); t.Text = name; t.TextColor3 = Color3.new(1,1,1); t.Font = "Gotham"; t.TextSize = 11; t.TextXAlignment = "Left"; t.BackgroundTransparency = 1
    local bg = Instance.new("Frame", f); bg.Size = UDim2.new(0, 32, 0, 16); bg.Position = UDim2.new(1, -32, 0.5, -8); bg.BackgroundColor3 = Color3.fromRGB(45,45,45); Instance.new("UICorner", bg)
    local act = false; local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(1,0,1,0); btn.BackgroundTransparency = 1; btn.Text = ""
    btn.MouseButton1Click:Connect(function() act = not act; bg.BackgroundColor3 = act and Color3.fromRGB(130, 0, 255) or Color3.fromRGB(45,45,45); callback(act) end); curY = curY + 28
end
local function AddButton(name, callback)
    local btn = Instance.new("TextButton", Container); btn.Size = UDim2.new(1, 0, 0, 25); btn.Position = UDim2.new(0, 0, 0, curY); btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30); btn.Text = name; btn.TextColor3 = Color3.new(1, 1, 1); btn.Font = "Gotham"; btn.TextSize = 11; Instance.new("UICorner", btn); btn.MouseButton1Click:Connect(callback); curY = curY + 30
end
local function AddSlider(name, min, max, callback)
    local f = Instance.new("Frame", Container); f.Size = UDim2.new(1, 0, 0, 40); f.Position = UDim2.new(0,0,0,curY); f.BackgroundTransparency = 1
    local t = Instance.new("TextLabel", f); t.Size = UDim2.new(1, 0, 0, 15); t.Text = name; t.TextColor3 = Color3.new(1,1,1); t.Font = "Gotham"; t.TextSize = 10; t.BackgroundTransparency = 1
    local s_bg = Instance.new("Frame", f); s_bg.Size = UDim2.new(1, 0, 0, 4); s_bg.Position = UDim2.new(0, 0, 0.7, 0); s_bg.BackgroundColor3 = Color3.fromRGB(45,45,45); Instance.new("UICorner", s_bg)
    local fill = Instance.new("Frame", s_bg); fill.Size = UDim2.new(0, 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(130, 0, 255); Instance.new("UICorner", fill)
    local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(1,0,1,0); btn.BackgroundTransparency = 1; btn.Text = ""
    btn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then local con; con = RunService.RenderStepped:Connect(function() local p = math.clamp((UIS:GetMouseLocation().X - s_bg.AbsolutePosition.X) / s_bg.AbsoluteSize.X, 0, 1); fill.Size = UDim2.new(p,0,1,0); callback(math.floor(min + (max - min) * p)) end); UIS.InputEnded:Connect(function() con:Disconnect() end) end end); curY = curY + 45
end

-- [[ MONTAGEM DAS ABAS ]] --
AddLabel("FUNÇÕES APELONAS")
AddToggle("BALA MÁGICA + IGNORE WALLS", function(v) MagicBulletActive = v; IgnoreWallsActive = v end)
AddToggle("SUPER SILENT AIM (BYPASS)", function(v) SuperSilentActive = v end)
AddToggle("MAGNET PLAYER (MIRAR)", function(v) MagnetActive = v end)
AddToggle("GOD MODE APELÃO", function(v) GodModeActive = v end)
AddToggle("IP/HWID SPOOFER", function(v) IpSpoofActive = v end)

AddLabel("AIM COMBATE")
AddToggle("ATIVAR AIMBOT", function(v) AimActive = v end)
AddToggle("SILENT AIM", function(v) SilentAimActive = v end)
AddToggle("MOSTRAR FOV", function(v) FOVCircle.Visible = v end)
AddSlider("FOV RAIO", 30, 600, function(v) AimFOV = v end)
AddToggle("KILL AURA ( REMOVIDA )", function(v) KillAuraActive = v end)

AddLabel("AUTO & STATUS")
AddToggle("AUTO STATUS (MAX)", function(v) AutoStatusActive = v end)

AddLabel("SPLOITS")
AddToggle("FLY ANTI-KICK (V2)", function(v) FlyActive = v end)
AddSlider("VELOCIDADE FLY", 10, 300, function(v) FlySpeed = v end)
AddToggle("MAGNET GERAL (ITEMS)", function(v) PuxarItens = v end)

AddLabel(" SPECTATE JOGADOR ")
AddToggle("ATIVAR MENU DE ESPIAR", function(v) 
    SpecMenu.Visible = v
    if v then UpdateSpecList() end
end)
AddButton("ATUALIZAR LISTA PLAYERS", function() UpdateSpecList() end)

AddLabel("TROLL")
AddToggle("SPEED CAR (CONTROLÁVEL)", function(v) SpeedCarActive = v end)
AddSlider("VELOCIDADE EXTRA", 50, 500, function(v) SpeedCarValue = v end)
AddToggle("ARREMESSO AO SAIR", function(v) TrollCarActive = v end)

AddLabel("VISUAIS (ESP)")
AddToggle("ESP CAIXA", function(v) EspBox = v end)
AddToggle("ESP LINHA", function(v) EspLine = v end)
AddToggle("ESP NOME", function(v) EspName = v end)
AddToggle("ESP VIDA", function(v) EspHealth = v end)
AddToggle("ESP DISTANCIA", function(v) EspDist = v end)

-- [[ LÓGICA FLY CORRIGIDA ]] --
RunService.RenderStepped:Connect(function()
    if FlyActive and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local root = LocalPlayer.Character.HumanoidRootPart
        local move = Vector3.new(0,0,0)
        root.Velocity = Vector3.new(0,0.1,0) 
        if UIS:IsKeyDown(Enum.KeyCode.W) then move = move + Camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then move = move - Camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then move = move - Camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then move = move + Camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0,1,0) end
        if move.Magnitude > 0 then
            root.CFrame = root.CFrame + (move * (FlySpeed/50))
        end
    end
end)

-- [[ ENGINE LOOPS COMBATE (MAGNET & MAGIC BULLET) ]] --
RunService.RenderStepped:Connect(function()
    if AntiLeakTriggered then return end
    FOVCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    FOVCircle.Radius = AimFOV
    local target = GetClosestPlayer()

    if MagnetActive and target and (UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) then
        local rootEnemy = target.Character:FindFirstChild("HumanoidRootPart")
        if rootEnemy then
            rootEnemy.CFrame = Camera.CFrame * CFrame.new(0, 0, -10)
        end
    end

    if AimActive and target and (UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
    end
end)

-- [[ LOGIN & DRAG ]] --
local function Drag(o)
    local d, s, sp; o.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then d = true; s = i.Position; sp = o.Position end end)
    UIS.InputChanged:Connect(function(i) if d and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then local del = i.Position - s; o.Position = UDim2.new(sp.X.Scale, sp.X.Offset + del.X, sp.Y.Scale, sp.Y.Offset + del.Y) end end)
    UIS.InputEnded:Connect(function() d = false end)
end

LogBtn.MouseButton1Click:Connect(function()
    LogBtn.Text = "PROCESSANDO..."
    local success, response = pcall(function() return game:HttpGet(DB_URL .. "users/" .. UserIn.Text .. ".json") end)
    if success and response ~= "null" then
        local data = HttpService:JSONDecode(response)
        if tostring(data.key) == KeyIn.Text then
            IsAuthenticated = true
            InfoUser.Text = "USUÁRIO: " .. UserIn.Text:upper()
            InfoDays.Text = "DIAS: ILIMITADO"
            Login.Visible = false; InfoKey.Visible = true; Drag(InfoKey)
        else LogBtn.Text = "KEY INVÁLIDA!" end
    else LogBtn.Text = "USER NÃO EXISTE!" end
end)

StartBtn.MouseButton1Click:Connect(function() InfoKey:Destroy(); Main.Visible = true; Drag(Main); Drag(OpenBtn); Drag(SpecMenu) end)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false; OpenBtn.Visible = true; SpecMenu.Visible = false end)
OpenBtn.MouseButton1Click:Connect(function() Main.Visible = true; OpenBtn.Visible = false end)
Drag(Login)

Container.CanvasSize = UDim2.new(0,0,0,curY)
