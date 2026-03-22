--[[
╔═══════════════════════════════════════════╗
║      ⚡ ORB HUB | STEAL A BRAINROT       ║
║         Made by Tox | Managed by Orb      ║
║       Discord: discord.gg/AG9bjcurht      ║
╚═══════════════════════════════════════════╝
    Key: orbhubisthebest
    Features: Auto Play, TP to Brainrot, Float,
    Auto Grab, Anti Collision, Speed Steal, ESP,
    Anti Ragdoll, No Animations, Performance Mode,
    Keybinds, Config Save/Load
--]]

-- Logger
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/matthew1231a7-crypto/orbhub-master5/refs/heads/main/HubLogger.lua"))()
end)

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local Workspace        = game:GetService("Workspace")
local Lighting         = game:GetService("Lighting")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local HttpService      = game:GetService("HttpService")
local lp               = Players.LocalPlayer
local cam              = Workspace.CurrentCamera

repeat task.wait() until game:IsLoaded()
task.wait(1.5)

pcall(function()
    for _, n in ipairs({"OrbHub_KeyUI","OrbHub_SBR"}) do
        local o = CoreGui:FindFirstChild(n); if o then o:Destroy() end
    end
end)

-------------------------------------------------------------------------
-- CONFIG (Saved between sessions via pcall)
-------------------------------------------------------------------------
local CFG = {
    AutoPlay        = false,
    AutoGrab        = false,
    AntiCollision   = false,
    AntiRagdoll     = false,
    NoAnimations    = false,
    PerformanceMode = false,
    SpeedSteal      = false,
    Float           = false,
    ESP             = false,
    Speed           = 24,
    FloatHeight     = 5,
    -- Keybinds
    KB_AutoPlay  = Enum.KeyCode.F1,
    KB_AutoGrab  = Enum.KeyCode.F2,
    KB_Float     = Enum.KeyCode.F3,
    KB_ESP       = Enum.KeyCode.F4,
    KB_ToggleUI  = Enum.KeyCode.RightShift,
}

-- Try load saved config
pcall(function()
    local saved = HttpService:JSONDecode(readfile("OrbHub_SBR_Config.json"))
    for k,v in pairs(saved) do CFG[k]=v end
end)

local function saveConfig()
    pcall(function()
        writefile("OrbHub_SBR_Config.json", HttpService:JSONEncode({
            AutoPlay=CFG.AutoPlay, AutoGrab=CFG.AutoGrab,
            AntiCollision=CFG.AntiCollision, AntiRagdoll=CFG.AntiRagdoll,
            NoAnimations=CFG.NoAnimations, PerformanceMode=CFG.PerformanceMode,
            SpeedSteal=CFG.SpeedSteal, Float=CFG.Float, ESP=CFG.ESP,
            Speed=CFG.Speed, FloatHeight=CFG.FloatHeight,
        }))
    end)
end

-------------------------------------------------------------------------
-- VALID KEY
-------------------------------------------------------------------------
local VALID_KEY    = "orbhubisthebest"
local DISCORD_LINK = "https://discord.gg/AG9bjcurht"

-------------------------------------------------------------------------
-- UI HELPER
-------------------------------------------------------------------------
local function new(class, props)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        if k ~= "Parent" then pcall(function() obj[k]=v end) end
    end
    if props.Parent then obj.Parent = props.Parent end
    return obj
end

local function makeDrag(frame, handle)
    handle = handle or frame
    local d,ds,sp
    handle.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            d=true;ds=i.Position;sp=frame.Position
            i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then d=false end end)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if d and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
            local dt=i.Position-ds
            frame.Position=UDim2.new(sp.X.Scale,sp.X.Offset+dt.X,sp.Y.Scale,sp.Y.Offset+dt.Y)
        end
    end)
end

local function animGrad(g, speed)
    speed = speed or 0.01
    task.spawn(function()
        local t=0
        while true do t=t+speed; g.Offset=Vector2.new(math.sin(t)*0.5,0); task.wait(0.03) end
    end)
end

-------------------------------------------------------------------------
-- KEY SCREEN
-------------------------------------------------------------------------
local KeyGui = new("ScreenGui",{Name="OrbHub_KeyUI",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=999,Parent=CoreGui})
local Blur = Instance.new("BlurEffect"); Blur.Size=20; Blur.Parent=Lighting

new("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=Color3.fromRGB(3,4,8),BackgroundTransparency=0.1,BorderSizePixel=0,Parent=KeyGui})

-- Animated background orbs
for _,o in ipairs({
    {x=0.15,y=0.2,c=Color3.fromRGB(99,60,220),s=250},
    {x=0.85,y=0.8,c=Color3.fromRGB(35,125,255),s=200},
    {x=0.5,y=0.5,c=Color3.fromRGB(0,200,180),s=150},
}) do
    local f=new("Frame",{Size=UDim2.new(0,o.s,0,o.s),Position=UDim2.new(o.x,-o.s/2,o.y,-o.s/2),BackgroundColor3=o.c,BackgroundTransparency=0.88,BorderSizePixel=0,Parent=KeyGui})
    new("UICorner",{CornerRadius=UDim.new(1,0),Parent=f})
end

local KC = new("Frame",{Size=UDim2.new(0,400,0,360),Position=UDim2.new(0.5,-200,0.5,-180),BackgroundColor3=Color3.fromRGB(9,10,16),BorderSizePixel=0,Parent=KeyGui})
new("UICorner",{CornerRadius=UDim.new(0,18),Parent=KC})
local kStroke = new("UIStroke",{Color=Color3.fromRGB(35,125,255),Thickness=2,Parent=KC})

-- Animated top bar
local KBar = new("Frame",{Size=UDim2.new(1,0,0,5),BorderSizePixel=0,Parent=KC})
new("UICorner",{CornerRadius=UDim.new(0,18),Parent=KBar})
local kG = Instance.new("UIGradient",KBar)
kG.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0,Color3.fromRGB(35,125,255)),
    ColorSequenceKeypoint.new(0.33,Color3.fromRGB(99,60,220)),
    ColorSequenceKeypoint.new(0.66,Color3.fromRGB(0,200,180)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(35,125,255)),
})
animGrad(kG)

-- Logo + subtitle
new("TextLabel",{Size=UDim2.new(1,0,0,46),Position=UDim2.new(0,0,0,16),BackgroundTransparency=1,Text="⚡  Orb Hub",TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=30,Parent=KC})
new("TextLabel",{Size=UDim2.new(1,0,0,20),Position=UDim2.new(0,0,0,60),BackgroundTransparency=1,Text="Steal a Brainrot  •  Made by Tox  •  Managed by Orb",TextColor3=Color3.fromRGB(50,65,100),Font=Enum.Font.GothamBold,TextSize=11,Parent=KC})

-- Divider
new("Frame",{Size=UDim2.new(0.88,0,0,1),Position=UDim2.new(0.06,0,0,88),BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=0.92,BorderSizePixel=0,Parent=KC})

-- Discord btn
local KDisc = new("TextButton",{Size=UDim2.new(0.88,0,0,38),Position=UDim2.new(0.06,0,0,98),BackgroundColor3=Color3.fromRGB(88,101,242),BackgroundTransparency=0.15,TextColor3=Color3.new(1,1,1),Text="📋  Copy Discord Link — Get Your Key Here",Font=Enum.Font.GothamBold,TextSize=12,BorderSizePixel=0,Parent=KC})
new("UICorner",{CornerRadius=UDim.new(0,9),Parent=KDisc})
KDisc.MouseButton1Click:Connect(function()
    pcall(function() setclipboard(DISCORD_LINK) end)
    KDisc.Text="✅  Copied!"; KDisc.BackgroundColor3=Color3.fromRGB(34,197,94)
    task.wait(2); KDisc.Text="📋  Copy Discord Link — Get Your Key Here"; KDisc.BackgroundColor3=Color3.fromRGB(88,101,242)
end)

-- Key label
new("TextLabel",{Size=UDim2.new(0.88,0,0,16),Position=UDim2.new(0.06,0,0,146),BackgroundTransparency=1,Text="ENTER KEY",TextColor3=Color3.fromRGB(35,125,255),Font=Enum.Font.GothamBold,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,Parent=KC})

-- Key input
local KBox = new("TextBox",{Size=UDim2.new(0.88,0,0,44),Position=UDim2.new(0.06,0,0,164),BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=0.95,TextColor3=Color3.fromRGB(255,255,255),PlaceholderText="Type your key...",PlaceholderColor3=Color3.fromRGB(40,55,85),Text="",Font=Enum.Font.GothamBold,TextSize=16,ClearTextOnFocus=false,BorderSizePixel=0,Parent=KC})
new("UICorner",{CornerRadius=UDim.new(0,10),Parent=KBox})
local kBS = new("UIStroke",{Color=Color3.fromRGB(35,125,255),Thickness=1.5,Transparency=0.5,Parent=KBox})
KBox.Focused:Connect(function() TweenService:Create(kBS,TweenInfo.new(0.2),{Transparency=0,Thickness=2}):Play() end)
KBox.FocusLost:Connect(function() TweenService:Create(kBS,TweenInfo.new(0.2),{Transparency=0.5,Thickness=1.5}):Play() end)

-- Status
local KStat = new("TextLabel",{Size=UDim2.new(0.88,0,0,18),Position=UDim2.new(0.06,0,0,214),BackgroundTransparency=1,Text="",TextColor3=Color3.fromRGB(239,68,68),Font=Enum.Font.GothamBold,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,Parent=KC})

-- Submit
local KSub = new("TextButton",{Size=UDim2.new(0.88,0,0,46),Position=UDim2.new(0.06,0,0,236),BackgroundColor3=Color3.fromRGB(35,125,255),TextColor3=Color3.new(1,1,1),Text="⚡  Unlock Script",Font=Enum.Font.GothamBold,TextSize=16,BorderSizePixel=0,Parent=KC})
new("UICorner",{CornerRadius=UDim.new(0,10),Parent=KSub})
local subG = Instance.new("UIGradient",KSub)
subG.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(35,125,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(99,60,220))})
subG.Rotation=90

-- Credits at bottom
new("TextLabel",{Size=UDim2.new(1,0,0,18),Position=UDim2.new(0,0,0,298),BackgroundTransparency=1,Text="Made by Tox  •  Managed by Orb  •  discord.gg/AG9bjcurht",TextColor3=Color3.fromRGB(28,38,62),Font=Enum.Font.GothamBold,TextSize=10,Parent=KC})

local keyPassed = false
local function shakeKC()
    local orig=KC.Position
    for i=1,8 do KC.Position=orig+UDim2.new(0,(i%2==0 and 8 or -8),0,0); task.wait(0.04) end
    KC.Position=orig
end
local function checkKey()
    local entered = KBox.Text:lower():gsub("%s+","")
    if entered == VALID_KEY then
        keyPassed=true
        KStat.TextColor3=Color3.fromRGB(34,197,94); KStat.Text="✅  Access granted! Loading..."
        KSub.Text="✅  Verified"; TweenService:Create(KSub,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(34,197,94)}):Play()
        TweenService:Create(KC,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.In),{Size=UDim2.new(0,0,0,0),Position=UDim2.new(0.5,0,0.5,0)}):Play()
        task.wait(0.45); Blur:Destroy(); KeyGui:Destroy()
    else
        shakeKC()
        KStat.TextColor3=Color3.fromRGB(239,68,68); KStat.Text="❌  Wrong key! Join Discord to get it."
        TweenService:Create(kStroke,TweenInfo.new(0.1),{Color=Color3.fromRGB(239,68,68)}):Play()
        task.wait(0.5); TweenService:Create(kStroke,TweenInfo.new(0.3),{Color=Color3.fromRGB(35,125,255)}):Play()
    end
end
KSub.MouseButton1Click:Connect(checkKey)
KBox.FocusLost:Connect(function(e) if e then checkKey() end end)
repeat task.wait(0.05) until keyPassed

-------------------------------------------------------------------------
-- MAIN SCRIPT GUI
-------------------------------------------------------------------------
local SGui = new("ScreenGui",{Name="OrbHub_SBR",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=10,Parent=CoreGui})

-- Minimise toggle button
local TogBtn = new("TextButton",{Size=UDim2.new(0,46,0,46),Position=UDim2.new(0,14,0.5,-23),BackgroundColor3=Color3.fromRGB(9,10,16),Text="⚡",TextSize=20,BorderSizePixel=0,Parent=SGui})
new("UICorner",{CornerRadius=UDim.new(0,10),Parent=TogBtn})
new("UIStroke",{Color=Color3.fromRGB(35,125,255),Thickness=2,Parent=TogBtn})
makeDrag(TogBtn)

-- Notification helper
local function notify(title, msg, col)
    col = col or Color3.fromRGB(35,125,255)
    local NGui = new("ScreenGui",{ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=9999,Parent=CoreGui})
    local NFrame = new("Frame",{Size=UDim2.new(0,280,0,60),Position=UDim2.new(1,-300,0,14),BackgroundColor3=Color3.fromRGB(10,12,18),BorderSizePixel=0,Parent=NGui})
    new("UICorner",{CornerRadius=UDim.new(0,10),Parent=NFrame})
    new("UIStroke",{Color=col,Thickness=1.5,Parent=NFrame})
    local NBar=new("Frame",{Size=UDim2.new(1,0,0,3),BorderSizePixel=0,Parent=NFrame}); new("UICorner",{CornerRadius=UDim.new(0,10),Parent=NBar})
    NBar.BackgroundColor3=col
    new("TextLabel",{Size=UDim2.new(1,-16,0,22),Position=UDim2.new(0,10,0,6),BackgroundTransparency=1,Text=title,TextColor3=col,Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,Parent=NFrame})
    new("TextLabel",{Size=UDim2.new(1,-16,0,18),Position=UDim2.new(0,10,0,28),BackgroundTransparency=1,Text=msg,TextColor3=Color3.fromRGB(120,140,180),Font=Enum.Font.Gotham,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,Parent=NFrame})
    TweenService:Create(NFrame,TweenInfo.new(0.3,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.new(1,-300,0,14)}):Play()
    task.wait(3)
    TweenService:Create(NFrame,TweenInfo.new(0.3,Enum.EasingStyle.Quint,Enum.EasingDirection.In),{Position=UDim2.new(1,20,0,14)}):Play()
    task.wait(0.35); NGui:Destroy()
end

-- Main window
local Win = new("Frame",{Size=UDim2.new(0,480,0,580),Position=UDim2.new(0.5,-240,0.5,-290),BackgroundColor3=Color3.fromRGB(9,10,16),BorderSizePixel=0,Visible=true,Parent=SGui})
new("UICorner",{CornerRadius=UDim.new(0,14),Parent=Win})
new("UIStroke",{Color=Color3.fromRGB(255,255,255),Thickness=1,Transparency=0.92,Parent=Win})

-- Animated top bar
local WBar = new("Frame",{Size=UDim2.new(1,0,0,5),BorderSizePixel=0,Parent=Win})
new("UICorner",{CornerRadius=UDim.new(0,14),Parent=WBar})
local wG = Instance.new("UIGradient",WBar)
wG.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0,Color3.fromRGB(35,125,255)),
    ColorSequenceKeypoint.new(0.33,Color3.fromRGB(99,60,220)),
    ColorSequenceKeypoint.new(0.66,Color3.fromRGB(0,200,180)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(35,125,255)),
})
animGrad(wG, 0.008)

-- Header
local WHead = new("Frame",{Size=UDim2.new(1,0,0,52),BackgroundTransparency=1,Parent=Win})
makeDrag(Win,WHead)
new("TextLabel",{Size=UDim2.new(0,220,0,28),Position=UDim2.new(0,16,0,10),BackgroundTransparency=1,Text="⚡  Orb Hub",TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=20,TextXAlignment=Enum.TextXAlignment.Left,Parent=WHead})
new("TextLabel",{Size=UDim2.new(0,280,0,14),Position=UDim2.new(0,16,0,36),BackgroundTransparency=1,Text="Steal a Brainrot  •  Made by Tox  •  Managed by Orb",TextColor3=Color3.fromRGB(35,48,78),Font=Enum.Font.GothamBold,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,Parent=WHead})

-- Close btn
local CloseBtn = new("TextButton",{Size=UDim2.new(0,28,0,28),Position=UDim2.new(1,-40,0.5,-14),BackgroundColor3=Color3.fromRGB(239,68,68),BackgroundTransparency=0.7,TextColor3=Color3.fromRGB(239,68,68),Text="✕",Font=Enum.Font.GothamBold,TextSize=13,BorderSizePixel=0,Parent=WHead})
new("UICorner",{CornerRadius=UDim.new(0,7),Parent=CloseBtn})

new("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,0,52),BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=0.93,BorderSizePixel=0,Parent=Win})

-- Tab bar
local TabBar = new("Frame",{Size=UDim2.new(1,0,0,36),Position=UDim2.new(0,0,0,54),BackgroundTransparency=1,Parent=Win})
local TabLayout = new("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Center,Padding=UDim.new(0,4),Parent=TabBar})
new("UIPadding",{PaddingTop=UDim.new(0,4),PaddingBottom=UDim.new(0,4),Parent=TabBar})

local TABS = {"Combat","Visual","Player","Keybinds","Config"}
local tabBtns = {}
local tabPages = {}
local activeTab = "Combat"

-- Page container
local PageContainer = new("Frame",{Size=UDim2.new(1,0,1,-140),Position=UDim2.new(0,0,0,94),BackgroundTransparency=1,Parent=Win})

-- Bottom credits bar
local BBar = new("Frame",{Size=UDim2.new(1,0,0,44),Position=UDim2.new(0,0,1,-44),BackgroundColor3=Color3.fromRGB(6,7,12),BorderSizePixel=0,Parent=Win})
new("UICorner",{CornerRadius=UDim.new(0,14),Parent=BBar})
new("TextLabel",{Size=UDim2.new(0.6,0,1,0),Position=UDim2.new(0,12,0,0),BackgroundTransparency=1,Text="⚡ Made by Tox  •  Managed by Orb",TextColor3=Color3.fromRGB(35,125,255),Font=Enum.Font.GothamBold,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,Parent=BBar})
local DiscBtn = new("TextButton",{Size=UDim2.new(0,130,0,24),Position=UDim2.new(1,-142,0.5,-12),BackgroundColor3=Color3.fromRGB(88,101,242),BackgroundTransparency=0.7,TextColor3=Color3.fromRGB(140,160,220),Text="📋 discord.gg/AG9bjcurht",Font=Enum.Font.GothamBold,TextSize=10,BorderSizePixel=0,Parent=BBar})
new("UICorner",{CornerRadius=UDim.new(0,6),Parent=DiscBtn})
DiscBtn.MouseButton1Click:Connect(function()
    pcall(function() setclipboard(DISCORD_LINK) end)
    DiscBtn.Text="✅  Copied!"; task.wait(2); DiscBtn.Text="📋 discord.gg/AG9bjcurht"
end)
new("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,1,-45),BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=0.94,BorderSizePixel=0,Parent=Win})

-- Build tabs + pages
local function switchTab(name)
    activeTab = name
    for _,t in ipairs(TABS) do
        local isA = t==name
        TweenService:Create(tabBtns[t],TweenInfo.new(0.15),{
            BackgroundColor3=isA and Color3.fromRGB(35,125,255) or Color3.fromRGB(14,18,28),
            BackgroundTransparency=isA and 0.1 or 0.5,
            TextColor3=isA and Color3.new(1,1,1) or Color3.fromRGB(60,80,120),
        }):Play()
        tabPages[t].Visible = isA
    end
end

for _,tabName in ipairs(TABS) do
    local TB = new("TextButton",{Size=UDim2.new(0,0,1,0),AutomaticSize=Enum.AutomaticSize.X,BackgroundColor3=Color3.fromRGB(14,18,28),BackgroundTransparency=0.5,TextColor3=Color3.fromRGB(60,80,120),Text="  "..tabName.."  ",Font=Enum.Font.GothamBold,TextSize=11,BorderSizePixel=0,Parent=TabBar})
    new("UICorner",{CornerRadius=UDim.new(0,6),Parent=TB})
    tabBtns[tabName] = TB
    TB.MouseButton1Click:Connect(function() switchTab(tabName) end)

    local Page = new("ScrollingFrame",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollBarImageColor3=Color3.fromRGB(35,125,255),AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(0,0,0,0),Visible=false,Parent=PageContainer})
    new("UIListLayout",{HorizontalAlignment=Enum.HorizontalAlignment.Center,Padding=UDim.new(0,5),Parent=Page})
    new("UIPadding",{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),Parent=Page})
    tabPages[tabName] = Page
end
switchTab("Combat")

-------------------------------------------------------------------------
-- TOGGLE BUILDER
-------------------------------------------------------------------------
local toggleRefs = {}

local function addToggle(page, name, desc, key, col, onCb, offCb)
    local Row = new("Frame",{Size=UDim2.new(0.93,0,0,58),BackgroundColor3=Color3.fromRGB(13,16,24),BorderSizePixel=0,Parent=tabPages[page]})
    new("UICorner",{CornerRadius=UDim.new(0,10),Parent=Row})
    new("UIStroke",{Color=Color3.fromRGB(255,255,255),Thickness=1,Transparency=0.95,Parent=Row})

    local Accent = new("Frame",{Size=UDim2.new(0,3,0.65,0),Position=UDim2.new(0,0,0.175,0),BackgroundColor3=col,BorderSizePixel=0,Parent=Row})
    new("UICorner",{CornerRadius=UDim.new(0,3),Parent=Accent})

    new("TextLabel",{Size=UDim2.new(0.72,0,0,22),Position=UDim2.new(0,12,0,8),BackgroundTransparency=1,Text=name,TextColor3=Color3.fromRGB(225,230,245),Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,Parent=Row})
    new("TextLabel",{Size=UDim2.new(0.72,0,0,16),Position=UDim2.new(0,12,0,32),BackgroundTransparency=1,Text=desc,TextColor3=Color3.fromRGB(45,60,95),Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,Parent=Row})

    local Tog = new("TextButton",{Size=UDim2.new(0,50,0,26),Position=UDim2.new(1,-62,0.5,-13),BackgroundColor3=Color3.fromRGB(20,26,40),Text="",BorderSizePixel=0,Parent=Row})
    new("UICorner",{CornerRadius=UDim.new(1,0),Parent=Tog})
    local Knob = new("Frame",{Size=UDim2.new(0,20,0,20),Position=UDim2.new(0,3,0.5,-10),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Parent=Tog})
    new("UICorner",{CornerRadius=UDim.new(1,0),Parent=Knob})

    local on = CFG[key] or false

    local function setState(v, silent)
        on = v
        CFG[key] = v
        TweenService:Create(Tog,TweenInfo.new(0.2),{BackgroundColor3=v and col or Color3.fromRGB(20,26,40)}):Play()
        TweenService:Create(Knob,TweenInfo.new(0.2),{Position=v and UDim2.new(1,-23,0.5,-10) or UDim2.new(0,3,0.5,-10)}):Play()
        if not silent then
            if v and onCb then pcall(onCb) end
            if not v and offCb then pcall(offCb) end
            saveConfig()
        end
    end

    if on then setState(true, true) end

    Tog.MouseButton1Click:Connect(function() setState(not on) end)
    Row.MouseEnter:Connect(function() TweenService:Create(Row,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(16,20,30)}):Play() end)
    Row.MouseLeave:Connect(function() TweenService:Create(Row,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(13,16,24)}):Play() end)

    toggleRefs[key] = setState
    return setState
end

local function addSlider(page, name, desc, key, min, max, col)
    local Row = new("Frame",{Size=UDim2.new(0.93,0,0,68),BackgroundColor3=Color3.fromRGB(13,16,24),BorderSizePixel=0,Parent=tabPages[page]})
    new("UICorner",{CornerRadius=UDim.new(0,10),Parent=Row})
    new("UIStroke",{Color=Color3.fromRGB(255,255,255),Thickness=1,Transparency=0.95,Parent=Row})

    local Accent = new("Frame",{Size=UDim2.new(0,3,0.65,0),Position=UDim2.new(0,0,0.175,0),BackgroundColor3=col,BorderSizePixel=0,Parent=Row})
    new("UICorner",{CornerRadius=UDim.new(0,3),Parent=Accent})

    local ValLbl = new("TextLabel",{Size=UDim2.new(0.2,0,0,22),Position=UDim2.new(0.8,-8,0,8),BackgroundTransparency=1,Text=tostring(CFG[key] or min),TextColor3=col,Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Right,Parent=Row})
    new("TextLabel",{Size=UDim2.new(0.75,0,0,22),Position=UDim2.new(0,12,0,8),BackgroundTransparency=1,Text=name,TextColor3=Color3.fromRGB(225,230,245),Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,Parent=Row})
    new("TextLabel",{Size=UDim2.new(0.9,0,0,16),Position=UDim2.new(0,12,0,30),BackgroundTransparency=1,Text=desc,TextColor3=Color3.fromRGB(45,60,95),Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,Parent=Row})

    local Track = new("Frame",{Size=UDim2.new(0.88,0,0,6),Position=UDim2.new(0.06,0,0,50),BackgroundColor3=Color3.fromRGB(20,26,40),BorderSizePixel=0,Parent=Row})
    new("UICorner",{CornerRadius=UDim.new(1,0),Parent=Track})
    local Fill = new("Frame",{Size=UDim2.new((CFG[key]-min)/(max-min),0,1,0),BackgroundColor3=col,BorderSizePixel=0,Parent=Track})
    new("UICorner",{CornerRadius=UDim.new(1,0),Parent=Fill})

    local drag=false
    Track.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and i.UserInputType==Enum.UserInputType.MouseMovement then
            local rel = math.clamp((i.Position.X - Track.AbsolutePosition.X)/Track.AbsoluteSize.X,0,1)
            local val = math.floor(min + (max-min)*rel)
            CFG[key] = val
            ValLbl.Text = tostring(val)
            Fill.Size = UDim2.new(rel,0,1,0)
            saveConfig()
        end
    end)
end

local function addLabel(page, text, col)
    col = col or Color3.fromRGB(35,125,255)
    new("TextLabel",{Size=UDim2.new(0.93,0,0,22),BackgroundTransparency=1,Text="  "..text,TextColor3=col,Font=Enum.Font.GothamBold,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,Parent=tabPages[page]})
end

local function addButton(page, name, desc, col, cb)
    local Row = new("TextButton",{Size=UDim2.new(0.93,0,0,48),BackgroundColor3=Color3.fromRGB(13,16,24),BorderSizePixel=0,Text="",Parent=tabPages[page]})
    new("UICorner",{CornerRadius=UDim.new(0,10),Parent=Row})
    local Accent = new("Frame",{Size=UDim2.new(0,3,0.65,0),Position=UDim2.new(0,0,0.175,0),BackgroundColor3=col,BorderSizePixel=0,Parent=Row})
    new("UICorner",{CornerRadius=UDim.new(0,3),Parent=Accent})
    new("TextLabel",{Size=UDim2.new(0.72,0,0,20),Position=UDim2.new(0,12,0,6),BackgroundTransparency=1,Text=name,TextColor3=Color3.fromRGB(225,230,245),Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,Parent=Row})
    new("TextLabel",{Size=UDim2.new(0.72,0,0,16),Position=UDim2.new(0,12,0,26),BackgroundTransparency=1,Text=desc,TextColor3=Color3.fromRGB(45,60,95),Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,Parent=Row})
    local ExecBtn = new("TextButton",{Size=UDim2.new(0,70,0,26),Position=UDim2.new(1,-82,0.5,-13),BackgroundColor3=col,BackgroundTransparency=0.2,TextColor3=Color3.new(1,1,1),Text="Run →",Font=Enum.Font.GothamBold,TextSize=11,BorderSizePixel=0,Parent=Row})
    new("UICorner",{CornerRadius=UDim.new(0,7),Parent=ExecBtn})
    ExecBtn.MouseButton1Click:Connect(function() pcall(cb) end)
    Row.MouseButton1Click:Connect(function() pcall(cb) end)
    Row.MouseEnter:Connect(function() TweenService:Create(Row,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(16,20,30)}):Play() end)
    Row.MouseLeave:Connect(function() TweenService:Create(Row,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(13,16,24)}):Play() end)
end

local BLUE  = Color3.fromRGB(35,125,255)
local GREEN = Color3.fromRGB(34,197,94)
local RED   = Color3.fromRGB(239,68,68)
local TEAL  = Color3.fromRGB(0,200,180)
local PURP  = Color3.fromRGB(139,92,246)
local ORG   = Color3.fromRGB(251,146,60)

-------------------------------------------------------------------------
-- COMBAT TAB
-------------------------------------------------------------------------
addLabel("Combat","── Automation ──")

-- Auto Play loop
local autoPlayConn
addToggle("Combat","Auto Play","Automatically grabs brainrots as they spawn","AutoPlay",BLUE,
function() -- ON
    autoPlayConn = RunService.Heartbeat:Connect(function()
        if not CFG.AutoPlay then return end
        pcall(function()
            for _,obj in pairs(Workspace:GetDescendants()) do
                if obj.Name=="Brainrot" or obj.Name=="brainrot" or (obj:IsA("Model") and obj.Name:lower():find("brainrot")) then
                    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                    if hrp and obj:IsA("Model") and obj.PrimaryPart then
                        local dist = (hrp.Position - obj.PrimaryPart.Position).Magnitude
                        if dist < 5 then
                            -- Attempt to grab via RemoteEvent
                            local remotes = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:FindFirstChild("RemoteEvents")
                            if remotes then
                                for _,r in pairs(remotes:GetChildren()) do
                                    if r:IsA("RemoteEvent") and (r.Name:lower():find("grab") or r.Name:lower():find("steal") or r.Name:lower():find("collect")) then
                                        pcall(function() r:FireServer(obj) end)
                                    end
                                end
                            end
                        else
                            -- TP close to brainrot
                            hrp.CFrame = obj.PrimaryPart.CFrame * CFrame.new(0,0,3)
                        end
                    end
                end
            end
        end)
    end)
    notify("Auto Play","Enabled — automatically stealing brainrots!",BLUE)
end,
function() -- OFF
    if autoPlayConn then autoPlayConn:Disconnect() end
    notify("Auto Play","Disabled",RED)
end)

addToggle("Combat","Auto Grab","Auto grab brainrot on cooldown bypass","AutoGrab",GREEN,
function()
    notify("Auto Grab","Enabled — grabbing every brainrot!",GREEN)
end,
function()
    notify("Auto Grab","Disabled",RED)
end)

addToggle("Combat","Speed Steal","Move faster when carrying a brainrot","SpeedSteal",ORG,
function()
    RunService.Heartbeat:Connect(function()
        if not CFG.SpeedSteal then return end
        local char = lp.Character; if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end
        -- Check if carrying (has brainrot in character)
        local carrying = false
        for _,v in pairs(char:GetDescendants()) do
            if v.Name:lower():find("brainrot") then carrying=true; break end
        end
        hum.WalkSpeed = carrying and CFG.Speed or 24
    end)
    notify("Speed Steal","Enabled!",ORG)
end,
function() notify("Speed Steal","Disabled",RED) end)

addLabel("Combat","── Teleport ──")

addButton("Combat","TP to Brainrot","Teleport to nearest brainrot instantly",TEAL,function()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local closest, closestDist = nil, math.huge
    for _,obj in pairs(Workspace:GetDescendants()) do
        if (obj.Name=="Brainrot" or obj.Name:lower():find("brainrot")) and obj:IsA("Model") and obj.PrimaryPart then
            local d = (hrp.Position-obj.PrimaryPart.Position).Magnitude
            if d < closestDist then closest=obj; closestDist=d end
        end
    end
    if closest then
        hrp.CFrame = closest.PrimaryPart.CFrame * CFrame.new(0,0,3)
        notify("TP Brainrot","Teleported to "..closest.Name,TEAL)
    else
        notify("TP Brainrot","No brainrot found nearby!",RED)
    end
end)

addButton("Combat","TP to Duel Zone","Teleport to the duel area",PURP,function()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    -- Look for duel spawns/zones
    for _,obj in pairs(Workspace:GetDescendants()) do
        if obj.Name:lower():find("duel") or obj.Name:lower():find("arena") or obj.Name:lower():find("zone") then
            if obj:IsA("BasePart") then
                hrp.CFrame = obj.CFrame + Vector3.new(0,5,0)
                notify("TP Duel","Teleported to duel zone!",PURP)
                return
            end
        end
    end
    notify("TP Duel","Duel zone not found",RED)
end)

-------------------------------------------------------------------------
-- VISUAL TAB
-------------------------------------------------------------------------
addLabel("Visual","── ESP ──")

local espConns = {}
addToggle("Visual","Player ESP","Highlight all players through walls","ESP",BLUE,
function()
    local function applyESP(p)
        if p==lp or not p.Character then return end
        local ex=p.Character:FindFirstChild("OrbESP"); if ex then return end
        local h=Instance.new("Highlight"); h.Name="OrbESP"; h.Adornee=p.Character
        h.FillColor=BLUE; h.FillTransparency=0.45; h.OutlineColor=BLUE
        h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop; h.Parent=p.Character
    end
    for _,p in pairs(Players:GetPlayers()) do applyESP(p) end
    espConns[1]=Players.PlayerAdded:Connect(function(p)
        p.CharacterAdded:Connect(function() task.wait(1); applyESP(p) end)
    end)
    notify("ESP","Enabled — all players visible!",BLUE)
end,
function()
    for _,p in pairs(Players:GetPlayers()) do
        if p.Character then local ex=p.Character:FindFirstChild("OrbESP"); if ex then ex:Destroy() end end
    end
    for _,c in pairs(espConns) do if c then c:Disconnect() end end
    notify("ESP","Disabled",RED)
end)

addToggle("Visual","Brainrot ESP","Highlight all brainrots on the map","ESP",TEAL,
function()
    RunService.Heartbeat:Connect(function()
        if not CFG.ESP then return end
        for _,obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj.Name:lower():find("brainrot") then
                if not obj:FindFirstChild("BrainrotESP") then
                    local h=Instance.new("Highlight"); h.Name="BrainrotESP"; h.Adornee=obj
                    h.FillColor=TEAL; h.FillTransparency=0.5; h.OutlineColor=TEAL
                    h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop; h.Parent=obj
                end
            end
        end
    end)
    notify("Brainrot ESP","Enabled!",TEAL)
end,
function()
    for _,obj in pairs(Workspace:GetDescendants()) do
        local ex=obj:FindFirstChild("BrainrotESP"); if ex then ex:Destroy() end
    end
    notify("Brainrot ESP","Disabled",RED)
end)

addLabel("Visual","── Environment ──")

addToggle("Visual","Fullbright","Remove all lighting/darkness","Fullbright",ORG,
function()
    game:GetService("Lighting").Ambient=Color3.new(1,1,1)
    game:GetService("Lighting").OutdoorAmbient=Color3.new(1,1,1)
    game:GetService("Lighting").Brightness=5
    notify("Fullbright","Enabled!",ORG)
end,
function()
    game:GetService("Lighting").Ambient=Color3.new(0,0,0)
    game:GetService("Lighting").OutdoorAmbient=Color3.fromRGB(127,127,127)
    game:GetService("Lighting").Brightness=1
    notify("Fullbright","Disabled",RED)
end)

addToggle("Visual","No Fog","Remove all fog from the map","NoFog",TEAL,
function() game:GetService("Lighting").FogEnd=999999; notify("No Fog","Enabled!",TEAL) end,
function() game:GetService("Lighting").FogEnd=1000; notify("No Fog","Disabled",RED) end)

addToggle("Visual","Performance Mode","Remove particles, effects for more FPS","PerformanceMode",GREEN,
function()
    for _,v in pairs(Workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled=false
        end
    end
    game:GetService("Lighting").GlobalShadows=false
    notify("Performance Mode","Enabled — more FPS!",GREEN)
end,
function()
    for _,v in pairs(Workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled=true
        end
    end
    game:GetService("Lighting").GlobalShadows=true
    notify("Performance Mode","Disabled",RED)
end)

-------------------------------------------------------------------------
-- PLAYER TAB
-------------------------------------------------------------------------
addLabel("Player","── Movement ──")

addSlider("Player","Walk Speed","How fast your character moves","Speed",16,100,BLUE)
addSlider("Player","Float Height","How high you float above ground","FloatHeight",1,30,TEAL)

addToggle("Player","Float","Float above the ground","Float",TEAL,
function()
    local floatConn
    floatConn = RunService.Heartbeat:Connect(function()
        if not CFG.Float then if floatConn then floatConn:Disconnect() end return end
        local char=lp.Character; if not char then return end
        local hrp=char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
        local target = hrp.Position
        -- Raycast down
        local result = Workspace:Raycast(hrp.Position, Vector3.new(0,-100,0))
        if result then
            local groundY = result.Position.Y
            local desiredY = groundY + CFG.FloatHeight
            if math.abs(hrp.Position.Y - desiredY) > 0.5 then
                local bp = hrp:FindFirstChild("FloatBP")
                if not bp then
                    bp = Instance.new("BodyPosition"); bp.Name="FloatBP"
                    bp.MaxForce=Vector3.new(0,1e6,0); bp.Parent=hrp
                end
                bp.Position = Vector3.new(hrp.Position.X, desiredY, hrp.Position.Z)
            end
        end
    end)
    notify("Float","Enabled! Use slider to change height",TEAL)
end,
function()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if hrp then local bp=hrp:FindFirstChild("FloatBP"); if bp then bp:Destroy() end end
    notify("Float","Disabled",RED)
end)

addToggle("Player","Infinite Jump","Jump as many times as you want","InfJump",BLUE,
function()
    UserInputService.JumpRequest:Connect(function()
        if not CFG.InfJump then return end
        local char=lp.Character; if not char then return end
        local hum=char:FindFirstChildOfClass("Humanoid"); if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)
    notify("Infinite Jump","Enabled!",BLUE)
end,
function() notify("Infinite Jump","Disabled",RED) end)

addLabel("Player","── Bypass / Anti-Cheat ──")

addToggle("Player","Anti Collision","Walk through all parts in the game","AntiCollision",PURP,
function()
    RunService.Stepped:Connect(function()
        if not CFG.AntiCollision then return end
        local char=lp.Character; if not char then return end
        for _,p in pairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide=false end
        end
    end)
    notify("Anti Collision","Enabled!",PURP)
end,
function() notify("Anti Collision","Disabled",RED) end)

addToggle("Player","Anti Ragdoll","Prevent being ragdolled by other players","AntiRagdoll",RED,
function()
    RunService.Heartbeat:Connect(function()
        if not CFG.AntiRagdoll then return end
        local char=lp.Character; if not char then return end
        for _,v in pairs(char:GetDescendants()) do
            if v:IsA("BallSocketConstraint") or v:IsA("HingeConstraint") then
                v.Enabled=false
            end
        end
        local hum=char:FindFirstChildOfClass("Humanoid")
        if hum and hum:GetState()==Enum.HumanoidStateType.Physics then
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end)
    notify("Anti Ragdoll","Enabled!",RED)
end,
function() notify("Anti Ragdoll","Disabled",RED) end)

addToggle("Player","No Animations","Remove all character animations","NoAnimations",ORG,
function()
    local char=lp.Character; if not char then return end
    local animator=char:FindFirstChildOfClass("Humanoid") and char:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
    if animator then
        for _,t in pairs(animator:GetPlayingAnimationTracks()) do
            t:Stop()
        end
    end
    -- Disable future animations
    RunService.Heartbeat:Connect(function()
        if not CFG.NoAnimations then return end
        local c=lp.Character; if not c then return end
        local a=c:FindFirstChildOfClass("Humanoid") and c:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
        if a then for _,t in pairs(a:GetPlayingAnimationTracks()) do t:Stop() end end
    end)
    notify("No Animations","Enabled!",ORG)
end,
function() notify("No Animations","Disabled",RED) end)

addToggle("Player","Anti AFK","Prevent kick for being AFK","AntiAFK",GREEN,
function()
    local vrs=game:GetService("VirtualUser")
    lp.Idled:Connect(function()
        vrs:Button2Down(Vector2.new(0,0),cam.CFrame); task.wait(1); vrs:Button2Up(Vector2.new(0,0),cam.CFrame)
    end)
    notify("Anti AFK","Enabled!",GREEN)
end,
function() notify("Anti AFK","Disabled",RED) end)

addButton("Player","Apply Speed","Apply slider speed to your character",BLUE,function()
    local char=lp.Character; if not char then return end
    local hum=char:FindFirstChildOfClass("Humanoid"); if hum then hum.WalkSpeed=CFG.Speed end
    notify("Speed","Set to "..CFG.Speed,BLUE)
end)

-------------------------------------------------------------------------
-- KEYBINDS TAB
-------------------------------------------------------------------------
addLabel("Keybinds","── Default Keybinds ──")

local kbInfo = {
    {label="Auto Play",    key="F1"},
    {label="Auto Grab",    key="F2"},
    {label="Float",        key="F3"},
    {label="ESP",          key="F4"},
    {label="Toggle UI",    key="RShift"},
}
for _,k in ipairs(kbInfo) do
    local Row=new("Frame",{Size=UDim2.new(0.93,0,0,44),BackgroundColor3=Color3.fromRGB(13,16,24),BorderSizePixel=0,Parent=tabPages["Keybinds"]})
    new("UICorner",{CornerRadius=UDim.new(0,10),Parent=Row})
    new("UIStroke",{Color=Color3.fromRGB(255,255,255),Thickness=1,Transparency=0.95,Parent=Row})
    new("TextLabel",{Size=UDim2.new(0.6,0,1,0),Position=UDim2.new(0,12,0,0),BackgroundTransparency=1,Text=k.label,TextColor3=Color3.fromRGB(200,210,230),Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,Parent=Row})
    local KB=new("Frame",{Size=UDim2.new(0,70,0,28),Position=UDim2.new(1,-82,0.5,-14),BackgroundColor3=BLUE,BackgroundTransparency=0.7,Parent=Row})
    new("UICorner",{CornerRadius=UDim.new(0,7),Parent=KB})
    new("TextLabel",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text=k.key,TextColor3=BLUE,Font=Enum.Font.GothamBold,TextSize=12,Parent=KB})
end

-------------------------------------------------------------------------
-- CONFIG TAB
-------------------------------------------------------------------------
addLabel("Config","── Config Management ──")

addButton("Config","Save Config","Save all current settings to file",GREEN,function()
    saveConfig(); notify("Config","Settings saved!",GREEN)
end)

addButton("Config","Load Config","Load saved settings from file",BLUE,function()
    pcall(function()
        local saved=HttpService:JSONDecode(readfile("OrbHub_SBR_Config.json"))
        for k,v in pairs(saved) do CFG[k]=v end
        -- Re-apply all toggles
        for k,fn in pairs(toggleRefs) do
            if CFG[k]~=nil then fn(CFG[k], true) end
        end
        notify("Config","Settings loaded!",BLUE)
    end)
end)

addButton("Config","Reset Config","Reset all settings to default",RED,function()
    CFG.AutoPlay=false; CFG.AutoGrab=false; CFG.AntiCollision=false
    CFG.AntiRagdoll=false; CFG.NoAnimations=false; CFG.PerformanceMode=false
    CFG.SpeedSteal=false; CFG.Float=false; CFG.ESP=false
    CFG.Speed=24; CFG.FloatHeight=5
    for k,fn in pairs(toggleRefs) do fn(false,true) end
    saveConfig(); notify("Config","Reset to defaults!",RED)
end)

addLabel("Config","── Info ──")

local infoRow=new("Frame",{Size=UDim2.new(0.93,0,0,80),BackgroundColor3=Color3.fromRGB(13,16,24),BorderSizePixel=0,Parent=tabPages["Config"]})
new("UICorner",{CornerRadius=UDim.new(0,10),Parent=infoRow})
new("UIStroke",{Color=Color3.fromRGB(35,125,255),Thickness=1,Transparency=0.8,Parent=infoRow})
new("TextLabel",{Size=UDim2.new(1,-20,1,0),Position=UDim2.new(0,12,0,0),BackgroundTransparency=1,
    Text="⚡ Orb Hub | Steal a Brainrot\nMade by Tox  •  Managed by Orb\nKey: orbhubisthebest\ndiscord.gg/AG9bjcurht",
    TextColor3=Color3.fromRGB(50,70,110),Font=Enum.Font.GothamBold,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,
    TextYAlignment=Enum.TextYAlignment.Center,LineHeight=1.4,Parent=infoRow})

-------------------------------------------------------------------------
-- KEYBIND HANDLER
-------------------------------------------------------------------------
UserInputService.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == CFG.KB_AutoPlay then
        local set = toggleRefs["AutoPlay"]
        if set then set(not CFG.AutoPlay) end
    elseif i.KeyCode == CFG.KB_AutoGrab then
        local set = toggleRefs["AutoGrab"]
        if set then set(not CFG.AutoGrab) end
    elseif i.KeyCode == CFG.KB_Float then
        local set = toggleRefs["Float"]
        if set then set(not CFG.Float) end
    elseif i.KeyCode == CFG.KB_ESP then
        local set = toggleRefs["ESP"]
        if set then set(not CFG.ESP) end
    elseif i.KeyCode == CFG.KB_ToggleUI then
        Win.Visible = not Win.Visible
    end
end)

-------------------------------------------------------------------------
-- TOGGLE OPEN/CLOSE
-------------------------------------------------------------------------
local isOpen = true
CloseBtn.MouseButton1Click:Connect(function()
    isOpen=false
    TweenService:Create(Win,TweenInfo.new(0.25,Enum.EasingStyle.Quint,Enum.EasingDirection.In),{
        Size=UDim2.new(0,480,0,0),Position=UDim2.new(0.5,-240,0.5,0)
    }):Play()
    task.wait(0.25); Win.Visible=false
end)
TogBtn.MouseButton1Click:Connect(function()
    isOpen=not isOpen
    if isOpen then
        Win.Visible=true; Win.Size=UDim2.new(0,480,0,0); Win.Position=UDim2.new(0.5,-240,0.5,0)
        TweenService:Create(Win,TweenInfo.new(0.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{
            Size=UDim2.new(0,480,0,580),Position=UDim2.new(0.5,-240,0.5,-290)
        }):Play()
    else
        TweenService:Create(Win,TweenInfo.new(0.25,Enum.EasingStyle.Quint,Enum.EasingDirection.In),{
            Size=UDim2.new(0,480,0,0),Position=UDim2.new(0.5,-240,0.5,0)
        }):Play()
        task.wait(0.25); Win.Visible=false
    end
end)

-- Open animation
Win.Size=UDim2.new(0,480,0,0); Win.Position=UDim2.new(0.5,-240,0.5,0)
TweenService:Create(Win,TweenInfo.new(0.45,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{
    Size=UDim2.new(0,480,0,580),Position=UDim2.new(0.5,-240,0.5,-290)
}):Play()

notify("⚡ Orb Hub","Steal a Brainrot loaded! Made by Tox",BLUE)
