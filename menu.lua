-- Axynth Reborn Menu
-- Built on existing ax.lua architecture + Xeno API + vehicle/money/item spawn
local _t0 = tick()
local P = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local L = game:GetService("Lighting")
local SG = game:GetService("StarterGui")
local RSto = game:GetService("ReplicatedStorage")
local CG = game:GetService("CoreGui")
local TW = game:GetService("TweenService")
local W = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local Http = game:GetService("HttpService")
local LP = P.LocalPlayer
local CAM = W.CurrentCamera
local MS = LP:GetMouse()

print("[Axynth][Reborn] Services OK")

-- // Xeno API resolver
local function xn(name)
    local v = _G[name]
    if v ~= nil then return v end
    if type(getgenv) == "function" then
        local ok, g = pcall(getgenv)
        if ok and type(g) == "table" and g[name] ~= nil then return g[name] end
    end
    if type(getfenv) == "function" then
        local ok, e0 = pcall(getfenv, 0)
        if ok and type(e0) == "table" and e0[name] ~= nil then return e0[name] end
    end
    if type(Xeno) == "table" and Xeno[name] ~= nil then return Xeno[name] end
    return nil
end

local X = {}
X.hookmetamethod = xn("hookmetamethod") or xn("hook_metamethod")
X.newcclosure = xn("newcclosure") or xn("new_cclosure")
X.getrawmetatable = xn("getrawmetatable") or xn("get_raw_metatable")
X.setreadonly = xn("setreadonly") or xn("set_readonly")
X.getnamecallmethod = xn("getnamecallmethod") or xn("get_namecall_method")
X.checkcaller = xn("checkcaller")
X.hookfunction = xn("hookfunction") or xn("hook_function")
X.getgenv = xn("getgenv")
X.getgc = xn("getgc")
X.getreg = xn("getreg")
X.getinstances = xn("getinstances")
X.getscriptbytecode = xn("getscriptbytecode")
X.getscriptclosure = xn("getscriptclosure")
X.decompile = xn("decompile")
X.firesignal = xn("firesignal")
X.setclipboard = xn("setclipboard")
X.request = xn("request") or xn("http_request") or xn("syn.request")
X.queueonteleport = xn("queue_on_teleport")
X.protectgui = xn("protectgui") or xn("gui_to_gui") or xn("gethui")
X.identifyexecutor = xn("identifyexecutor")

local function notify(title, text, dur)
    dur = dur or 5
    pcall(function()
        SG:SetCore("SendNotification", {Title = title, Text = text, Duration = dur})
    end)
    if type(Xeno) == "table" and type(Xeno.Notify) == "function" then
        pcall(function() Xeno.Notify(title, text, dur) end)
    end
end

print("[Axynth][Reborn] Xeno hooks resolved: mm="..type(X.hookmetamethod).." ncm="..type(X.getnamecallmethod).." cc="..type(X.newcclosure))

-- // State
local ST = {
    enabled = true,
    esp = false,
    noclip = false,
    fly = false,
    speed = false,
    speedMult = 2.5,
    infJump = false,
    god = false,
    carGod = false,
    infFuel = false,
    noBrake = false,
    remoteSpy = false,
    learnMode = false,
    moneySpam = false,
    espColor = Color3.fromRGB(255, 0, 255),
    learnLog = {},
    blockedLog = {},
    lastFling = 0,
    selectedCar = "GT3-R",
    selectedMoneyMethod = "ATM",
    espList = {},
    carList = {
        "GT3-R", "F500", "Countach 5000 QV", "Civic Coupe", "Qashqai",
        "S2000", "Ranger Raptor", "X5", "McLaren", "G63", "Rover Velar",
        "Urus", "Express 3500", "R8", "Huracan Performante", "Nova",
        "GTR", "Sonata", "Golf IV TDI", "Roadster 2.0", "C63", "Roma",
        "I8", "Q8", "Skyline", "Boxster GTS", "Mustang GT Drift", "M3",
        "Supra", "Corvette", "Wrangler Rubicon", "Chiron", "Lancer Evolution 6",
        "488 Pista", "Skoda Octavia", "Tethorakismeno", "Bm535", "Lancer Evo X",
        "Navara 1", "Navara 2", "Police Qashqai", "Fortwo", "EkavWrangler", "Sprinter"
    }
}

-- // Anti-ban / namecall hook (preserved + hardened)
local blockedKeywords = {
    "anticheat","anti","cheat","detect","ban","kick","report","flag","log","trace",
    "monitor","watch","scan","validate","verify","check","suspicious","abnormal",
    "illegal","unauthorized","modified","exploit","hack","teleport","speed","noclip",
    "fly","cheatdetected","serverintegrity","integritycheck","remotespy","remoteblock",
    "remotecheck","adminremote","admin"
}
local whitelistRemotes = {
    ["HDAdminHDClient.Signals.RequestCommand"]=true,
    ["HDAdminHDClient.Signals.ExecuteClientCommand"]=true,
    ["Teams.ChangeJob"]=true,
    ["efood.efoodJob"]=true,
    ["efood.acceptOrder"]=true,
    ["efood.collectedOrder"]=true,
    ["efood.deliveredOrder"]=true,
    ["Bank.TablesEvents.Prompt"]=true,
    ["Bank.TablesEvents.Leave"]=true,
    ["Bank.TablesEvents.Grab"]=true,
    ["NoclipEvent"]=true,
    ["ToggleSirenEvent"]=true,
    ["Crosshairs.ApplyCrosshair"]=true,
    ["Cars.CarDealer"]=true,
    ["Inventory.Inventory"]=true,
    ["Chat"]=true,
    ["CreateMafia.RemoteEvent"]=true,
    ["ThiefSystem.RemoteEvent"]=true,
    ["Armory.RemoteEvent"]=true,
    ["Hospital.EKAB"]=true,
    ["SupermarketEvent.Triggered"]=true,
    ["ClaimEvent"]=true,
    ["ATM"]=true,
    ["WeatherEvent"]=true,
    ["LoggerEvent"]=true,
    ["Receipt.Receipt"]=true,
    ["JobCenter.JobCenter"]=true,
    ["Garage.Garage"]=true,
    ["Society.MainEvent"]=true,
}

local function isBlocked(name)
    if whitelistRemotes[name] then return false end
    local lower = string.lower(name)
    for _, kw in ipairs(blockedKeywords) do
        if string.find(lower, kw, 1, true) then return true end
    end
    return false
end

local function fireRemoteSafely(remote, ...)
    if not remote then return false end
    local name = remote.Name
    local full = remote:GetFullName()
    if isBlocked(name) and not whitelistRemotes[name] then
        table.insert(ST.blockedLog, {time = tick(), remote = name})
        if #ST.blockedLog > 50 then table.remove(ST.blockedLog, 1) end
        return false
    end
    local ok, err = pcall(function()
        if remote:IsA("RemoteEvent") then
            remote:FireServer(...)
        elseif remote:IsA("RemoteFunction") then
            return remote:InvokeServer(...)
        elseif remote:IsA("UnreliableRemoteEvent") then
            remote:FireServer(...)
        end
    end)
    if not ok then
        table.insert(ST.blockedLog, {time = tick(), remote = name, err = tostring(err)})
        if #ST.blockedLog > 50 then table.remove(ST.blockedLog, 1) end
        return false
    end
    return true
end

-- // Remote finder by path hint
local function findRemote(pathHint)
    local parts = {}
    for part in string.gmatch(pathHint, "[^%.]+") do table.insert(parts, part) end
    local cur = RSto
    for _, part in ipairs(parts) do
        if not cur then return nil end
        cur = cur:FindFirstChild(part, true)
    end
    return cur
end

-- // Vehicle module
local function getLocalVehicle()
    local char = LP.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    for _, v in pairs(W:GetDescendants()) do
        if v:IsA("VehicleSeat") or v:IsA("Seat") then
            local occ = v.Occupant
            if occ and occ.Parent == char then
                return v.Parent
            end
        end
    end
    return nil
end

local function setCarProperty(vehicle, prop, val)
    if not vehicle then return end
    pcall(function()
        for _, d in pairs(vehicle:GetDescendants()) do
            if d:IsA("BasePart") then
                if prop == "Anchored" then d.Anchored = val end
                if prop == "CanCollide" then d.CanCollide = val end
            end
            if d:IsA("VehicleSeat") or d:IsA("Seat") then
                if prop == "MaxSpeed" then d.MaxSpeed = val end
            end
        end
        for _, plugin in pairs(vehicle:GetDescendants()) do
            local n = string.lower(plugin.Name)
            if string.find(n, "fuel", 1, true) or string.find(n, "engine", 1, true) then
                if prop == "Fuel" then
                    pcall(function() plugin.Fuel = val end)
                    pcall(function() plugin:SetAttribute("Fuel", val) end)
                end
                if prop == "Health" then
                    pcall(function() plugin.Health = val end)
                end
            end
        end
    end)
end

function ST.toggleCarGod(state)
    ST.carGod = state
    if state then
        local veh = getLocalVehicle()
        if veh then setCarProperty(veh, "Health", math.huge) end
        RS.Stepped:Connect(function()
            if not ST.carGod then return end
            local veh = getLocalVehicle()
            if veh then setCarProperty(veh, "Health", math.huge) end
        end)
        notify("Axynth", "Car Godmode ON", 3)
    else
        notify("Axynth", "Car Godmode OFF", 3)
    end
end

function ST.toggleInfFuel(state)
    ST.infFuel = state
    if state then
        RS.Heartbeat:Connect(function()
            if not ST.infFuel then return end
            local veh = getLocalVehicle()
            if veh then setCarProperty(veh, "Fuel", 100) end
        end)
        notify("Axynth", "Infinite Fuel ON", 3)
    else
        notify("Axynth", "Infinite Fuel OFF", 3)
    end
end

function ST.toggleNoBrake(state)
    ST.noBrake = state
    notify("Axynth", state and "No Brake ON" or "No Brake OFF", 3)
end

function ST.spawnCar(carName)
    carName = carName or ST.selectedCar
    local dealer = findRemote("Cars.CarDealer")
    if dealer then
        fireRemoteSafely(dealer, carName)
        notify("Axynth", "Spawning "..carName, 3)
        return
    end
    local garage = findRemote("Garage.Garage")
    if garage then
        fireRemoteSafely(garage, "Spawn", carName)
        fireRemoteSafely(garage, carName)
        notify("Axynth", "Garage spawn "..carName, 3)
    end
end

-- // Money / item spawner
function ST.spawnMoney(amount, method)
    method = method or ST.selectedMoneyMethod
    amount = amount or 10000
    local remote
    if method == "ATM" then remote = findRemote("ATM")
    elseif method == "Claim" then remote = findRemote("ClaimEvent")
    elseif method == "BankGrab" then remote = findRemote("Bank.TablesEvents.Grab")
    elseif method == "JobCenter" then remote = findRemote("JobCenter.JobCenter")
    elseif method == "Efood" then remote = findRemote("efood.efoodJob")
    end
    if remote then
        fireRemoteSafely(remote, amount, "collect")
        fireRemoteSafely(remote, tostring(amount))
        fireRemoteSafely(remote, amount)
        notify("Axynth", "Money fired via "..method, 3)
    else
        notify("Axynth", "Remote not found: "..method, 3)
    end
end

function ST.spawnItem(itemName, amount)
    itemName = itemName or ""
    amount = amount or 1
    local inv = findRemote("Inventory.Inventory")
    local armory = findRemote("Armory.RemoteEvent")
    local supermarket = findRemote("SupermarketEvent.Triggered")
    local fired = false
    if inv then
        fireRemoteSafely(inv, "AddItem", itemName, amount)
        fireRemoteSafely(inv, itemName, amount)
        fired = true
    end
    if armory then
        fireRemoteSafely(armory, itemName, amount)
        fired = true
    end
    if supermarket then
        fireRemoteSafely(supermarket, itemName, amount)
        fired = true
    end
    if fired then notify("Axynth", "Item fired: "..itemName, 3)
    else notify("Axynth", "No inventory remote found", 3) end
end

-- // Anticheat bypass
local function installBypass()
    if not X.hookmetamethod or not X.getrawmetatable or not X.setreadonly or not X.getnamecallmethod or not X.newcclosure then
        notify("Axynth", "Executor missing hook APIs", 5)
        return
    end
    local ok, mt = pcall(X.getrawmetatable, game)
    if not ok then return end
    pcall(X.setreadonly, mt, false)
    local oldNC = rawget(mt, "__namecall")
    local h = function(self, ...)
        local method = (type(X.getnamecallmethod) == "function") and X.getnamecallmethod() or ""
        local args = {...}
        if method == "FireServer" or method == "InvokeServer" then
            if type(self) == "Instance" and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction") or self:IsA("UnreliableRemoteEvent")) then
                local name = self.Name
                if isBlocked(name) and not whitelistRemotes[name] then
                    return nil
                end
            end
        end
        return oldNC(self, unpack(args))
    end
    if X.newcclosure then h = X.newcclosure(h) end
    local okw = pcall(function() rawset(mt, "__namecall", h) end)
    if okw then
        ST.bypassInstalled = true
        notify("Axynth", "Anticheat bypass installed", 4)
    else
        notify("Axynth", "Bypass install failed", 5)
    end
end

-- // ESP
function ST.toggleESP(state)
    ST.esp = state
    if state then
        RS.RenderStepped:Connect(function()
            if not ST.esp then return end
            for _, plr in pairs(P:GetPlayers()) do
                if plr ~= LP and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = plr.Character.HumanoidRootPart
                    local gui = hrp:FindFirstChild("AxESP")
                    if not gui then
                        gui = Instance.new("BillboardGui")
                        gui.Name = "AxESP"
                        gui.Size = UDim2.new(0, 100, 0, 40)
                        gui.StudsOffset = Vector3.new(0, 3, 0)
                        gui.AlwaysOnTop = true
                        local tl = Instance.new("TextLabel")
                        tl.Size = UDim2.new(1, 0, 1, 0)
                        tl.BackgroundTransparency = 1
                        tl.TextColor3 = ST.espColor
                        tl.TextStrokeTransparency = 0
                        tl.Text = plr.Name
                        tl.Parent = gui
                        gui.Parent = hrp
                    end
                end
            end
        end)
    else
        for _, plr in pairs(P:GetPlayers()) do
            if plr.Character then
                local e = plr.Character:FindFirstChild("AxESP", true)
                if e then e:Destroy() end
            end
        end
    end
end

-- // Noclip
function ST.toggleNoclip(state)
    ST.noclip = state
    if state then
        RS.Stepped:Connect(function()
            if not ST.noclip then return end
            local char = LP.Character
            if char then
                for _, p in pairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end)
    end
end

-- // Speed
function ST.toggleSpeed(state)
    ST.speed = state
    if state then
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = ST.speedMult * 16 end
    else
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end
end

-- // Godmode
function ST.toggleGod(state)
    ST.god = state
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if state and hum then
        hum.MaxHealth = 1e9
        hum.Health = 1e9
        notify("Axynth", "Godmode ON", 3)
    else
        notify("Axynth", "Godmode OFF", 3)
    end
end

-- // Remote inspector
local function openRemoteInspector()
    local screen = Instance.new("ScreenGui")
    screen.Name = "AxInspector"
    screen.ResetOnSpawn = false
    pcall(function() X.protectgui(screen) end)
    screen.Parent = CG

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 520, 0, 400)
    frame.Position = UDim2.new(0.5, -260, 0.5, -200)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    frame.BorderSizePixel = 0
    frame.Parent = screen

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundTransparency = 1
    title.Text = "Axynth Remote Inspector"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 16
    title.Parent = frame

    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, -20, 1, -80)
    list.Position = UDim2.new(0, 10, 0, 40)
    list.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 6
    list.Parent = frame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 4)
    layout.Parent = list

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -20, 0, 30)
    input.Position = UDim2.new(0, 10, 1, -40)
    input.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    input.TextColor3 = Color3.fromRGB(255, 255, 255)
    input.PlaceholderText = "remote path (e.g. Cars.CarDealer)"
    input.TextSize = 14
    input.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 100, 0, 30)
    btn.Position = UDim2.new(1, -110, 1, -40)
    btn.BackgroundColor3 = Color3.fromRGB(60, 120, 255)
    btn.Text = "Capture"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 14
    btn.Parent = frame

    local log = {}
    local maxLines = 40

    local function addLine(text)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -10, 0, 18)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
        lbl.TextSize = 13
        lbl.Text = text
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = list
        table.insert(log, lbl)
        if #log > maxLines then
            log[1]:Destroy()
            table.remove(log, 1)
        end
        list.CanvasSize = UDim2.new(0, 0, 0, #log * 22)
    end

    local oldNC = rawget(getrawmetatable(game), "__namecall")
    local obs = function(self, ...)
        local method = (type(X.getnamecallmethod) == "function") and X.getnamecallmethod() or ""
        if (method == "FireServer" or method == "InvokeServer") and type(self) == "Instance" then
            local name = self:GetFullName()
            local args = {...}
            local str = name .. " | "
            for i = 1, math.min(#args, 6) do
                local a = args[i]
                local t = typeof(a)
                if t == "string" then str = str .. "\"" .. string.sub(a, 1, 40) .. "\" "
                elseif t == "number" then str = str .. tostring(a) .. " "
                elseif t == "boolean" then str = str .. tostring(a) .. " "
                elseif t == "Instance" then str = str .. a:GetFullName() .. " "
                elseif t == "Vector3" then str = str .. "V3(" .. math.floor(a.X) .. "," .. math.floor(a.Y) .. "," .. math.floor(a.Z) .. ") "
                elseif t == "CFrame" then str = str .. "CF "
                else str = str .. t .. " "
                end
            end
            addLine(str)
        end
        return oldNC(self, unpack(...))
    end
    local mt2 = getrawmetatable(game)
    setreadonly(mt2, false)
    rawset(mt2, "__namecall", newcclosure(obs))
    setreadonly(mt2, true)

    btn.MouseButton1Click:Connect(function()
        local path = input.Text
        local rem = findRemote(path)
        if rem then
            addLine("FOUND: " .. path .. " (" .. rem.ClassName .. ")")
        else
            addLine("NOT FOUND: " .. path)
        end
    end)

    notify("Axynth", "Inspector opened. Fire remotes normally to capture args.", 6)
end

-- // Menu UI
local function buildMenu()
    local screen = Instance.new("ScreenGui")
    screen.Name = "AxynthMenu"
    screen.ResetOnSpawn = false
    pcall(function() X.protectgui(screen) end)
    screen.Parent = CG

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 340, 0, 460)
    frame.Position = UDim2.new(0, 20, 0.5, -230)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
    frame.BorderSizePixel = 0
    frame.Parent = screen
    frame.Active = true

    local draggable = false
    local dragInput, dragStart, startPos
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggable = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then draggable = false end
            end)
        end
    end)
    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.TouchMovement then
            dragInput = input
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if input == dragInput and draggable then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 32)
    title.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    title.Text = "Axynth Reborn"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 18
    title.Font = Enum.Font.GothamBold
    title.Parent = frame

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 24, 0, 24)
    close.Position = UDim2.new(1, -28, 0, 6)
    close.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    close.Text = "X"
    close.TextColor3 = Color3.fromRGB(255, 255, 255)
    close.TextSize = 14
    close.Parent = frame

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -12, 1, -44)
    scroll.Position = UDim2.new(0, 6, 0, 40)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.Parent = frame

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 6)
    listLayout.Parent = scroll

    local function section(text)
        local s = Instance.new("TextLabel")
        s.Size = UDim2.new(1, -10, 0, 20)
        s.BackgroundTransparency = 1
        s.Text = text
        s.TextColor3 = Color3.fromRGB(150, 150, 160)
        s.TextSize = 13
        s.TextXAlignment = Enum.TextXAlignment.Left
        s.Parent = scroll
        return s
    end

    local function toggle(label, stateVar, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -10, 0, 30)
        btn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextSize = 14
        btn.Font = Enum.Font.Gotham
        btn.Text = label .. ": OFF"
        btn.Parent = scroll
        btn.MouseButton1Click:Connect(function()
            stateVar = not stateVar
            callback(stateVar)
            btn.Text = label .. ": " .. (stateVar and "ON" or "OFF")
            btn.BackgroundColor3 = stateVar and Color3.fromRGB(60, 160, 90) or Color3.fromRGB(35, 35, 42)
        end)
        return btn
    end

    section("PLAYER")
    toggle("Godmode", ST.god, ST.toggleGod)
    toggle("Noclip", ST.noclip, ST.toggleNoclip)
    toggle("Speed", ST.speed, ST.toggleSpeed)
    toggle("Inf Jump", ST.infJump, function(s) ST.infJump = s end)
    toggle("ESP", ST.esp, ST.toggleESP)

    section("VEHICLE")
    toggle("Car Godmode", ST.carGod, ST.toggleCarGod)
    toggle("Infinite Fuel", ST.infFuel, ST.toggleInfFuel)
    toggle("No Brake", ST.noBrake, ST.toggleNoBrake)

    local carLabel = Instance.new("TextLabel")
    carLabel.Size = UDim2.new(1, -10, 0, 20)
    carLabel.BackgroundTransparency = 1
    carLabel.Text = "Spawn Car"
    carLabel.TextColor3 = Color3.fromRGB(150, 150, 160)
    carLabel.TextSize = 13
    carLabel.TextXAlignment = Enum.TextXAlignment.Left
    carLabel.Parent = scroll

    local carDropdown = Instance.new("TextButton")
    carDropdown.Size = UDim2.new(1, -10, 0, 30)
    carDropdown.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    carDropdown.TextColor3 = Color3.fromRGB(255, 255, 255)
    carDropdown.TextSize = 13
    carDropdown.Font = Enum.Font.Gotham
    carDropdown.Text = ST.selectedCar
    carDropdown.Parent = scroll

    local spawnCarBtn = Instance.new("TextButton")
    spawnCarBtn.Size = UDim2.new(1, -10, 0, 32)
    spawnCarBtn.BackgroundColor3 = Color3.fromRGB(60, 120, 255)
    spawnCarBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    spawnCarBtn.TextSize = 14
    spawnCarBtn.Font = Enum.Font.GothamBold
    spawnCarBtn.Text = "Spawn Selected Car"
    spawnCarBtn.Parent = scroll

    local carIdx = 1
    carDropdown.MouseButton1Click:Connect(function()
        carIdx = carIdx % #ST.carList + 1
        ST.selectedCar = ST.carList[carIdx]
        carDropdown.Text = ST.selectedCar
    end)
    spawnCarBtn.MouseButton1Click:Connect(function() ST.spawnCar(ST.selectedCar) end)

    section("MONEY / ITEMS")
    local moneyLabel = Instance.new("TextLabel")
    moneyLabel.Size = UDim2.new(1, -10, 0, 20)
    moneyLabel.BackgroundTransparency = 1
    moneyLabel.Text = "Money Method"
    moneyLabel.TextColor3 = Color3.fromRGB(150, 150, 160)
    moneyLabel.TextSize = 13
    moneyLabel.TextXAlignment = Enum.TextXAlignment.Left
    moneyLabel.Parent = scroll

    local moneyMethods = {"ATM", "Claim", "BankGrab", "JobCenter", "Efood"}
    local moneyBtn = Instance.new("TextButton")
    moneyBtn.Size = UDim2.new(1, -10, 0, 30)
    moneyBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    moneyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    moneyBtn.TextSize = 13
    moneyBtn.Font = Enum.Font.Gotham
    moneyBtn.Text = ST.selectedMoneyMethod
    moneyBtn.Parent = scroll

    local midx = 1
    moneyBtn.MouseButton1Click:Connect(function()
        midx = midx % #moneyMethods + 1
        ST.selectedMoneyMethod = moneyMethods[midx]
        moneyBtn.Text = ST.selectedMoneyMethod
    end)

    local moneyAmt = Instance.new("TextBox")
    moneyAmt.Size = UDim2.new(1, -10, 0, 30)
    moneyAmt.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    moneyAmt.TextColor3 = Color3.fromRGB(255, 255, 255)
    moneyAmt.TextSize = 13
    moneyAmt.Font = Enum.Font.Gotham
    moneyAmt.PlaceholderText = "amount"
    moneyAmt.Text = "10000"
    moneyAmt.Parent = scroll

    local spawnMoneyBtn = Instance.new("TextButton")
    spawnMoneyBtn.Size = UDim2.new(1, -10, 0, 32)
    spawnMoneyBtn.BackgroundColor3 = Color3.fromRGB(255, 180, 40)
    spawnMoneyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    spawnMoneyBtn.TextSize = 14
    spawnMoneyBtn.Font = Enum.Font.GothamBold
    spawnMoneyBtn.Text = "Spawn Money"
    spawnMoneyBtn.Parent = scroll
    spawnMoneyBtn.MouseButton1Click:Connect(function()
        local amt = tonumber(moneyAmt.Text) or 10000
        ST.spawnMoney(amt, ST.selectedMoneyMethod)
    end)

    local itemBox = Instance.new("TextBox")
    itemBox.Size = UDim2.new(1, -10, 0, 30)
    itemBox.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    itemBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    itemBox.TextSize = 13
    itemBox.Font = Enum.Font.Gotham
    itemBox.PlaceholderText = "item name"
    itemBox.Parent = scroll

    local itemAmt = Instance.new("TextBox")
    itemAmt.Size = UDim2.new(0, 70, 0, 30)
    itemAmt.Position = UDim2.new(1, -80, 0, 0)
    itemAmt.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    itemAmt.TextColor3 = Color3.fromRGB(255, 255, 255)
    itemAmt.TextSize = 13
    itemAmt.Font = Enum.Font.Gotham
    itemAmt.Text = "1"
    itemAmt.Parent = scroll

    local spawnItemBtn = Instance.new("TextButton")
    spawnItemBtn.Size = UDim2.new(1, -10, 0, 32)
    spawnItemBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
    spawnItemBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    spawnItemBtn.TextSize = 14
    spawnItemBtn.Font = Enum.Font.GothamBold
    spawnItemBtn.Text = "Spawn Item"
    spawnItemBtn.Parent = scroll
    spawnItemBtn.MouseButton1Click:Connect(function()
        ST.spawnItem(itemBox.Text, tonumber(itemAmt.Text) or 1)
    end)

    section("TOOLS")
    local inspectBtn = Instance.new("TextButton")
    inspectBtn.Size = UDim2.new(1, -10, 0, 32)
    inspectBtn.BackgroundColor3 = Color3.fromRGB(90, 60, 180)
    inspectBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    inspectBtn.TextSize = 14
    inspectBtn.Font = Enum.Font.GothamBold
    inspectBtn.Text = "Open Remote Inspector"
    inspectBtn.Parent = scroll
    inspectBtn.MouseButton1Click:Connect(openRemoteInspector)

    local bypassBtn = Instance.new("TextButton")
    bypassBtn.Size = UDim2.new(1, -10, 0, 32)
    bypassBtn.BackgroundColor3 = Color3.fromRGB(120, 50, 50)
    bypassBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    bypassBtn.TextSize = 14
    bypassBtn.Font = Enum.Font.GothamBold
    bypassBtn.Text = "Install Anticheat Bypass"
    bypassBtn.Parent = scroll
    bypassBtn.MouseButton1Click:Connect(installBypass)

    close.MouseButton1Click:Connect(function()
        screen:Destroy()
    end)

    UIS.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.KeyCode == Enum.KeyCode.RightShift then
            frame.Visible = not frame.Visible
        end
    end)

    notify("Axynth Reborn", "Loaded. RightShift to toggle menu.", 5)
end

-- // InfJump
UIS.JumpRequest:Connect(function()
    if ST.infJump and LP.Character then
        local hum = LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- // Init
installBypass()
task.delay(1, buildMenu)

print("[Axynth][Reborn] Loaded in " .. string.format("%.2f", tick() - _t0) .. "s")
