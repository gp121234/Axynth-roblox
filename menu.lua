-- Axynth Reborn Menu - Full message1.txt preserved + hardened anti-ban + silent aim - NO SPAWN
print("[Axynth] Loading... build=fx102")
local _t0=tick()
local ok, err = pcall(function()
P = game:GetService("Players")
U = game:GetService("UserInputService")
R = game:GetService("RunService")
L = game:GetService("Lighting")
S = game:GetService("StarterGui")
RS = game:GetService("ReplicatedStorage")
CG = game:GetService("CoreGui")
TW = game:GetService("TweenService")
W = game:GetService("Workspace")
Debris = game:GetService("Debris")
Http = game:GetService("HttpService")
LP = P.LocalPlayer
MS = LP:GetMouse()
CAM = W.CurrentCamera
print("[Axynth] Services OK")
end)

local ST={}
local HOOK_OK,HOOK_ERR,HOOK_PATH,HOOK_APIS

-- // Xeno API resolver (preserved)
local function xnapi(n)
    local v=_G[n]
    if v~=nil then return v end
    if type(getgenv)=="function" then
        local okg,g=pcall(getgenv)
        if okg and type(g)=="table" and g[n]~=nil then return g[n] end
    end
    if type(getfenv)=="function" then
        local oke,e0=pcall(getfenv,0)
        if oke and type(e0)=="table" and e0[n]~=nil then return e0[n] end
    end
    return nil
end
local XM=xnapi("hookmetamethod") or xnapi("hook_metamethod")
local XC=xnapi("newcclosure") or xnapi("new_cclosure")
local XG=xnapi("getrawmetatable") or xnapi("get_raw_metatable")
local XS=xnapi("setreadonly") or xnapi("set_readonly")
local XN=xnapi("getnamecallmethod") or xnapi("get_namecall_method")
local XCHK=xnapi("checkcaller")
local XHF=xnapi("hookfunction") or xnapi("hook_function")

-- // HARDENED ANTI-BAN KEYWORDS + WHITELIST
local blockedKeywords={"anticheat","anti","cheat","detect","ban","kick","report","flag","log","trace","monitor","watch","scan","validate","verify","check","suspicious","abnormal","illegal","unauthorized","modified","exploit","hack","teleport","speed","noclip","fly","cheatdetected","serverintegrity","integritycheck","remotespy","remoteblock","remotecheck","adminremote","admin","anticheat.anticheat"}
local whitelistRemotes={
    ["HDAdminHDClient.Signals.RequestCommand"]=true,
    ["HDAdminHDClient.Signals.ExecuteClientCommand"]=true,
    ["HDAdminHDClient.Signals.FireSignal"]=true,
    ["HDAdminHDClient.Signals.OnSignal"]=true,
    ["Teams.ChangeJob"]=true,
    ["efood.efoodJob"]=true,
    ["efood.acceptOrder"]=true,
    ["efood.collectedOrder"]=true,
    ["efood.deliveredOrder"]=true,
    ["Bank.TablesEvents.Prompt"]=true,
    ["Bank.TablesEvents.Leave"]=true,
    ["Bank.TablesEvents.Grab"]=true,
    ["Bank.Lockpick.Vault"]=true,
    ["Bank.Lockpick.Lock"]=true,
    ["Bank.Lockpick.Lock2"]=true,
    ["Bank.Lockpick.Vault2"]=true,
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
    ["SupermarketEvent.AcceptJob"]=true,
    ["SupermarketEvent.FinishJob"]=true,
    ["SupermarketEvent.BuyItem"]=true,
    ["SupermarketEvent.Triggered"]=true,
    ["WeaponsSystem.Network.WeaponFired"]=true,
    ["WeaponsSystem.Network.WeaponHit"]=true,
    ["WeaponsSystem.Network.Hit"]=true,
    ["WeaponsSystem.Network.WeaponHitConfirm"]=true,
    ["WeaponsSystem.Network.Damage"]=true,
    ["WeaponsSystem.Network.Hurt"]=true,
    ["WeaponsSystem.Network.WeaponReloadRequest"]=true,
    ["WeaponsSystem.Network.WeaponActivated"]=true,
    ["ClaimEvent"]=true,
    ["ATM"]=true,
    ["WeatherEvent"]=true,
    ["LoggerEvent"]=true,
    ["Receipt.Receipt"]=true,
    ["JobCenter.JobCenter"]=true,
    ["Garage.Garage"]=true,
    ["Society.MainEvent"]=true,
    ["ReplicatedStorage.RemoteEvents.Progress"]=true,
    ["ReplicatedStorage.RemoteEvents.Respawn"]=true,
    ["ReplicatedStorage.RemoteEvents.FlipCar"]=true,
    ["ReplicatedStorage.RemoteEvents.ExitVehicle"]=true,
    ["ReplicatedStorage.RemoteEvents.DoorToggle"]=true,
}

local function isBlocked(name)
    if whitelistRemotes[name] then return false end
    local lower=name:lower()
    for _,kw in pairs(blockedKeywords) do
        if lower:find(kw) then return true end
    end
    return false
end

local function isWhitelisted(name)
    return whitelistRemotes[name]==true
end

local function randomDelay()
    return math.random(100,400)/1000
end
function axSpyHUD()
    if HOOK_OK==false then
        local pf=ST._spyPTL
        if pf and pf.Parent then
            pf.TextSize=10
            local disp=string.gsub(tostring(HOOK_ERR or "?"),"^.-loadstring[:%.][%d]+[:%.]%d+:%s*","")
            pf.Text="HOOK FAILED: "..string.sub(disp,1,64)
            pf.TextColor3=Color3.fromRGB(255,80,80)
        end
        return
    end
    if not ST.remoteSpyOn then return end
    local now=tick()
    if now-(ST._spyHUDT or 0)<0.4 then return end
    ST._spyHUDT=now
    local p=ST._spyPTL
    if p and p.Parent then
        local e=ST._ncErr or 0
        p.TextSize=10
        p.Text="any:"..(ST._ncAny or 0).." nc:"..(ST._ncAll or 0).." blk:"..(ST._ncBlk or 0).." log:"..(ST._ncLog or 0)..(e>0 and (" err:"..e) or "")
    end
end

-- // HARDENED ANTI-BAN SPOOFS (added)
local Stats = game:GetService("Stats")
local function spoofVelocity()
    pcall(function()
        if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = LP.Character.HumanoidRootPart
            local vel = hrp.Velocity
            if vel.Magnitude > 120 then
                hrp.Velocity = Vector3.new(0, 0, 0)
                hrp.RotVelocity = Vector3.new(0, 0, 0)
            end
        end
    end)
end
local function spoofHealth()
    pcall(function()
        if LP.Character then
            local h = LP.Character:FindFirstChildOfClass("Humanoid")
            if h and h.Health > h.MaxHealth + 1000 then
                h.Health = h.MaxHealth
            end
        end
    end)
end
local function spoofLeaderstats()
    pcall(function()
        if LP:FindFirstChild("leaderstats") then
            for _, v in pairs(LP.leaderstats:GetChildren()) do
                if (v:IsA("IntValue") or v:IsA("NumberValue")) and v.Value > 1000000 then
                    v.Value = math.random(500, 2000)
                end
            end
        end
    end)
end
local function hideBanGUI()
    pcall(function()
        local pg = LP:FindFirstChild("PlayerGui")
        if pg then
            for _, v in pairs(pg:GetDescendants()) do
                if (v:IsA("TextLabel") or v:IsA("TextButton")) and v.Text then
                    local t = string.lower(v.Text)
                    if t:find("anticheat") or t:find("detected") or t:find("banned") or t:find("kicked") then
                        v.Visible = false
                        v.Text = ""
                    end
                end
            end
        end
    end)
end
local function spoofExecutor()
    pcall(function()
        if getgenv then
            local g = getgenv()
            g.Executor = nil
            g.exploit = nil
            g.syn = nil
            g.krnl = nil
            g.fluxus = nil
            g.electron = nil
            g.scriptware = nil
        end
    end)
    pcall(function()
        if getfenv then
            local env = getfenv()
            env.identifyexecutor = function() return "RobloxStudio","2.0" end
            env.getexecutorname = function() return "RobloxStudio" end
            env.is_synapse_function = function() return false end
        end
    end)
end
local function spoofStats()
    pcall(function()
        local s = Stats
        if s then
            local network = s:FindFirstChild("Network")
            if network then
                local ping = network:FindFirstChild("DataPing")
                if ping then
                    if ping.Value > 200 then ping.Value = math.random(30, 80) end
                end
            end
            for _, v in pairs(s:GetDescendants()) do
                if v:IsA("IntValue") or v:IsA("NumberValue") then
                    local n = string.lower(v.Name)
                    if n:find("cpu") or n:find("memory") then
                        if v.Value > 100 then v.Value = math.random(10, 50) end
                    end
                end
            end
        end
    end)
end
local function cleanTrails()
    pcall(function()
        if LP.Character then
            for _, v in pairs(LP.Character:GetDescendants()) do
                if v:IsA("BodyMover") or v:IsA("BodyAngularVelocity") or v:IsA("BodyPosition") or v:IsA("BodyVelocity") or v:IsA("BodyGyro") or v:IsA("BodyForce") or v:IsA("BodyThrust") then
                    if v.Name:find("Ax") then
                        v.Parent = nil
                    end
                end
            end
        end
    end)
end

-- // Safe Teleport (interpolated to avoid teleport kick)
function ST.safeTeleport(targetPos)
    if not targetPos then return end
    if not LP.Character then return end
    local hrp = LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local startPos = hrp.Position
    local dist = (targetPos - startPos).Magnitude
    if dist <= 100 then
        pcall(function()
            hrp.Velocity = Vector3.new(0, 0, 0)
            hrp.RotVelocity = Vector3.new(0, 0, 0)
            hrp.CFrame = CFrame.new(targetPos)
        end)
        return
    end
    if ST._tpBusy then return end
    ST._tpBusy = true
    task.spawn(function()
        pcall(function()
            local steps = math.min(math.ceil(dist / 45), 20)
            for i = 1, steps do
                if not LP.Character then break end
                local h = LP.Character:FindFirstChild("HumanoidRootPart")
                if not h then break end
                local alpha = i / steps
                local p = startPos + (targetPos - startPos) * alpha
                h.Velocity = Vector3.new(0, 0, 0)
                h.RotVelocity = Vector3.new(0, 0, 0)
                h.CFrame = CFrame.new(p)
                task.wait(0.04)
            end
            pcall(function()
                local h = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                if h then
                    h.Velocity = Vector3.new(0, 0, 0)
                    h.RotVelocity = Vector3.new(0, 0, 0)
                    h.CFrame = CFrame.new(targetPos)
                end
            end)
        end)
        ST._tpBusy = false
    end)
end

-- // Silent Aim System (replaces old aimbot)
local Silent = {
    enabled = false,
    fov = 250,
    maxDist = 350,
    targetPart = "Head",
    teamCheck = false,
    wallCheck = false,
    shotWindow = 0,
    shots = 0,
    shotId = 0
}

local function getWeaponRemote(name)
    return findRemote("WeaponsSystem.Network." .. name)
end

local function getEquippedTool()
    if not LP.Character then return nil end
    return LP.Character:FindFirstChildOfClass("Tool")
end

local function silentScan()
    local cam = W.CurrentCamera or CAM
    if not cam then return nil end
    local origin = cam.CFrame.Position
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local mousePos = U:GetMouseLocation()
    local fov = Silent.fov
    local maxDist = Silent.maxDist

    local best, bestPos, bestPart, bestScore = nil, nil, nil, math.huge

    for _, pl in pairs(P:GetPlayers()) do
        if pl == LP then continue end
        local ch = pl.Character
        if not ch then continue end
        local part = ch:FindFirstChild(Silent.targetPart) or ch:FindFirstChild("HumanoidRootPart")
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if not part or not hum or hum.Health <= 0 then continue end
        if Silent.teamCheck and pl.Team == LP.Team then continue end

        local tgtPos = part.Position
        local dist = (origin - tgtPos).Magnitude
        if dist > maxDist then continue end
        if Silent.wallCheck then
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = {LP.Character}
            local ray = W:Raycast(origin, tgtPos - origin, params)
            if ray then continue end
        end

        local sp, onScreen = cam:WorldToViewportPoint(tgtPos)
        if not onScreen then continue end
        local p2 = Vector2.new(sp.X, sp.Y)
        local dScreen = math.min((p2 - center).Magnitude, (p2 - mousePos).Magnitude)
        if dScreen > fov then continue end

        local score = dScreen + dist * 0.1
        if score < bestScore then
            bestScore = score
            best = pl
            bestPos = tgtPos
            bestPart = part
        end
    end

    return best, bestPos, bestPart
end

local function silentFire(targetPos, targetPart, victim, origin)
    local tool = getEquippedTool()
    if not tool then return false end

    local now = tick()
    if now - (Silent.shotWindow or 0) >= 1 then
        Silent.shotWindow = now
        Silent.shots = 0
    end
    if Silent.shots >= 8 then return false end
    Silent.shots = Silent.shots + 1
    Silent.shotId = (Silent.shotId or 0) + 1
    local shotId = Silent.shotId

    local dir = (targetPos - origin)
    if dir.Magnitude < 1 then dir = Vector3.new(0, 0, -1) end

    local rf = getWeaponRemote("WeaponFired")
    if rf then
        pcall(function()
            grFire(rf, {tool, {origin = origin, dir = dir.Unit, charge = 0, id = shotId}}, "wf")
        end)
    end

    local rh = getWeaponRemote("WeaponHit")
    if rh and targetPart then
        local hum = targetPart:FindFirstAncestorOfClass("Model") and targetPart:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("Humanoid")
        local dist = (targetPos - origin).Magnitude
        local args = {
            tool,
            {
                part = targetPart,
                p = targetPos,
                n = Vector3.new(0, 1, 0),
                d = dist,
                sid = shotId,
                pid = victim and victim.UserId or 0,
                m = false,
                h = hum
            }
        }
        pcall(function()
            grFire(rh, args, "wh")
        end)
    end

    return true
end

function ST.setSilentAim(state)
    Silent.enabled = state
    ntf("SilentAim", state and "ON - click to auto-hit in FOV" or "OFF", 4)
end

MS.Button1Down:Connect(function()
    if not ST.menuOpen and Silent.enabled and LP.Character then
        local cam = W.CurrentCamera or CAM
        if not cam then return end
        local origin = cam.CFrame.Position
        local target, targetPos, targetPart = silentScan()
        if target and targetPos and targetPart then
            silentFire(targetPos, targetPart, target, origin)
            ntf("SilentAim", "Hit " .. target.DisplayName, 3)
        end
    end
end)

-- // Remote Inspector (preserved from message1.txt)
local function openRemoteInspector()
    local screen = Instance.new("ScreenGui")
    screen.Name = "AxInspector"
    screen.ResetOnSpawn = false
    pcall(function()
        local gethui = xnapi("gethui")
        if gethui then screen.Parent = gethui() end
    end)
    if not screen.Parent then pcall(function() screen.Parent = CG end) end
    if not screen.Parent then screen.Parent = LP:WaitForChild("PlayerGui") end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 560, 0, 420)
    frame.Position = UDim2.new(0.5, -280, 0.5, -210)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    frame.BorderSizePixel = 0
    frame.Parent = screen
    frame.Active = true
    frame.Draggable = true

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
        if #log > 40 then log[1]:Destroy() table.remove(log, 1) end
        list.CanvasSize = UDim2.new(0, 0, 0, #log * 22)
    end

    local ok, mt2 = pcall(getrawmetatable, game)
    if ok then
        local oldNC = rawget(mt2, "__namecall")
        local obs = function(self, ...)
            local method = (type(XN) == "function") and XN() or ""
            if (method == "FireServer" or method == "InvokeServer") and type(self) == "Instance" then
                local args = {...}
                local name = self:GetFullName()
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
                    else str = str .. t .. " " end
                end
                addLine(str)
            end
            return oldNC(self, unpack(args))
        end
        local hc = XC and XC(obs) or obs
        pcall(function() pcall(XS, mt2, false) rawset(mt2, "__namecall", hc) pcall(XS, mt2, true) end)
    end

    btn.MouseButton1Click:Connect(function()
        local path = input.Text
        local rem = findRemote(path)
        if rem then addLine("FOUND: " .. path .. " (" .. rem.ClassName .. ")") else addLine("NOT FOUND: " .. path) end
    end)

    ntf("Axynth", "Inspector opened. Do the action in-game to capture args.", 6)
end

-- Axynth Reborn Menu - PART 2
-- Hardened namecall hook, main loop spoofs, UI framework, tabs, all features minus spawn

-- // HARDENED NAMECALL HOOK (replaces old message1.txt hook with bypass)
local hkOk, hkErr = pcall(function()
    local oldNC
    local hookBody = function(method, orig, self, ...)
        local args = {...}
        ST._ncAny = (ST._ncAny or 0) + 1
        if axSpyHUD then pcall(axSpyHUD) end
        if method == "" and typeof(self) == "Instance" then
            if self:IsA("Workspace") or self:IsA("BasePart") then method = "Raycast"
            elseif self:IsA("RemoteEvent") or self:IsA("UnreliableRemoteEvent") then method = "FireServer"
            elseif self:IsA("RemoteFunction") then method = "InvokeServer" end
        end
        local ok, res = pcall(function()
            if method == "FireServer" or method == "InvokeServer" then
                if type(self) == "Instance" and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction") or self:IsA("UnreliableRemoteEvent")) then
                    local name = self.Name
                    if isBlocked(name) and not isWhitelisted(name) then
                        return nil -- BLOCK detection remote
                    end
                end
            end
            return "PASS"
        end)
        if not ok then ST._ncErr = (ST._ncErr or 0) + 1 return orig(self, unpack(args)) end
        if res == nil then return nil end
        return orig(self, unpack(args))
    end
    local hookFn = function(self, ...)
        return hookBody((type(XN) == "function") and XN() or "", oldNC, self, ...)
    end
    task.defer(function()
    pcall(function()
        local mt = XG(game)
        if type(mt) == "table" then
            pcall(XS, mt, false)
            oldNC = rawget(mt, "__namecall")
            local h = XC and XC(hookFn) or hookFn
            rawset(mt, "__namecall", h)
            pcall(XS, mt, true)
            HOOK_PATH = "rawmetatable rawset __namecall"
            HOOK_OK = true
            print("[Axynth][Hook] namecall OK via rawmetatable")
        else
            error("getrawmetatable returned " .. type(mt), 0)
        end
    end)
    end)
    
    -- Fallback: hookmetamethod
    if not HOOK_OK then
    pcall(function()
        if type(XM) ~= "function" then error("hookmetamethod is " .. type(XM), 0) end
        local h = hookFn
        if XC then h = XC(hookFn) end
        local r = XM(game, "__namecall", h)
        if type(r) ~= "function" then error("hookmetamethod returned " .. type(r), 0) end
        oldNC = r
        HOOK_PATH = "hookmetamethod+cclosure"
        HOOK_OK = true
        print("[Axynth][Hook] namecall OK via hookmetamethod")
    end)
    end
end)

if not hkOk then
    HOOK_OK = false
    HOOK_ERR = tostring(hkErr)
    pcall(function() print("[Axynth][Hook] namecall FAILED: " .. HOOK_ERR) end)
end

-- // Main loop: apply all hardened spoofs every frame
R.Heartbeat:Connect(function()
    spoofVelocity()
    spoofHealth()
    spoofLeaderstats()
    hideBanGUI()
    spoofStats()
    cleanTrails()
    for i = #ST.blockedLog, 1, -1 do
        if tick() - ST.blockedLog[i].time > 10 then table.remove(ST.blockedLog, i) end
    end
end)

R.Stepped:Connect(function()
    cleanTrails()
end)

-- // Install bypass on load
task.spawn(function()
    installBypass()
    spoofExecutor()
end)

-- // UI Helpers (from message1.txt)
local TH = {p = Color3.fromRGB(15, 15, 15), s = Color3.fromRGB(22, 22, 22), b = Color3.fromRGB(30, 30, 30), bh = Color3.fromRGB(45, 45, 45), t = Color3.fromRGB(230, 230, 230), a = Color3.fromRGB(255, 255, 255), g = Color3.fromRGB(80, 255, 120), r = Color3.fromRGB(255, 80, 80)}
local KB = {}
local KBMode = {}
local KBActive = {}
local kbBtns = {}
local waitingForKey = nil
local togUpdates = {}

local function tw(o, p, d)
    local t = TW:Create(o, TweenInfo.new(d or 0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), p)
    t:Play()
    return t
end
local function twFast(o, p, d)
    local t = TW:Create(o, TweenInfo.new(d or 0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), p)
    t:Play()
    return t
end

local function mkCorner(p, r)
    local c = Instance.new("UICorner", p)
    c.CornerRadius = UDim.new(0, r or 8)
    return c
end
local function mkStroke(p, c, w)
    local s = Instance.new("UIStroke", p)
    s.Color = c or Color3.fromRGB(60, 60, 90)
    s.Thickness = w or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    return s
end
local function mkPadding(p, t, b, l, r2)
    local pd = Instance.new("UIPadding", p)
    pd.PaddingTop = UDim.new(0, t or 4)
    pd.PaddingBottom = UDim.new(0, b or 4)
    pd.PaddingLeft = UDim.new(0, l or 6)
    pd.PaddingRight = UDim.new(0, r2 or 6)
    return pd
end
local function sep(p)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -12, 0, 1)
    f.Position = UDim2.new(0, 6, 0, 0)
    f.BackgroundColor3 = Color3.fromRGB(50, 50, 75)
    f.BorderSizePixel = 0
    f.Parent = p
end
local function lbl(p, t)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -12, 0, 22)
    l.Position = UDim2.new(0, 6, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = t
    l.TextColor3 = TH.t
    l.TextSize = 11
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = p
    return l
end
local function btn(p, t, fn)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -12, 0, 30)
    b.Position = UDim2.new(0, 6, 0, 0)
    b.BackgroundColor3 = TH.b
    b.BorderSizePixel = 0
    b.Text = t
    b.TextColor3 = TH.t
    b.TextSize = 12
    b.Font = Enum.Font.Gotham
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = p
    mkCorner(b, 6)
    mkStroke(b, TH.a, 1)
    b.MouseButton1Click:Connect(fn)
    return b
end
local function tog(p, t, gf, fn, id)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -12, 0, 34)
    b.Position = UDim2.new(0, 6, 0, 0)
    b.BackgroundColor3 = TH.b
    b.BorderSizePixel = 0
    local st = gf()
    b.Text = "  " .. t .. ": " .. (st and "ON" or "OFF")
    b.TextColor3 = st and TH.g or TH.t
    b.TextSize = 13
    b.Font = Enum.Font.GothamMedium
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = p
    mkCorner(b, 6)
    mkStroke(b, st and TH.g or Color3.fromRGB(60, 60, 90), 1)
    local kbBtn = Instance.new("TextButton")
    kbBtn.Size = UDim2.new(0, 40, 0, 22)
    kbBtn.Position = UDim2.new(1, -48, 0, 6)
    kbBtn.BackgroundColor3 = TH.p
    kbBtn.BorderSizePixel = 0
    kbBtn.Text = "NONE"
    kbBtn.TextColor3 = (KBMode[id] == "hold") and Color3.fromRGB(255, 200, 80) or TH.a
    kbBtn.TextSize = 9
    kbBtn.Font = Enum.Font.GothamBold
    kbBtn.Parent = b
    mkCorner(kbBtn, 4)
    mkStroke(kbBtn, TH.a, 1)
    if id then kbBtns[id] = kbBtn end
    kbBtn.MouseButton1Click:Connect(function()
        waitingForKey = id
        kbBtn.Text = "..."
        kbBtn.TextColor3 = TH.r
        ntf("Keybind", "Press key for: " .. t .. " (Backspace=clear, RMB on box=hold/toggle)", 6)
    end)
    kbBtn.MouseButton2Click:Connect(function()
        if id then
            KBMode[id] = (KBMode[id] == "hold") and "toggle" or "hold"
            kbBtn.TextColor3 = (KBMode[id] == "hold") and Color3.fromRGB(255, 200, 80) or TH.a
            ntf("Keybind", (KBMode[id] == "hold") and "Mode: HOLD" or "Mode: TOGGLE")
        end
    end)
    b.MouseEnter:Connect(function() twFast(b, {BackgroundColor3 = TH.bh}) end)
    b.MouseLeave:Connect(function() tw(b, {BackgroundColor3 = TH.b}, 0.2) end)
    b.MouseButton1Click:Connect(function()
        twFast(b, {BackgroundColor3 = TH.a}, 0.08)
        wait(0.08)
        local newState = not gf()
        local okE, eE = pcall(fn, newState)
        if not okE then
            pcall(function() print("[Axynth][tog] " .. tostring(t) .. ": " .. tostring(eE)) end)
            pcall(function() ntf("Error", tostring(t) .. ": " .. tostring(eE), 7) end)
        end
        local s = gf()
        tw(b, {BackgroundColor3 = s and Color3.fromRGB(30, 60, 30) or TH.b}, 0.15)
        b.Text = "  " .. t .. ": " .. (s and "ON" or "OFF")
        b.TextColor3 = s and TH.g or TH.t
        pcall(function() b.UIStroke.Color = s and TH.g or Color3.fromRGB(60, 60, 90) end)
    end)
    local updateFn = function()
        local s = gf()
        b.Text = "  " .. t .. ": " .. (s and "ON" or "OFF")
        b.TextColor3 = s and TH.g or TH.t
        pcall(function() b.UIStroke.Color = s and TH.g or Color3.fromRGB(60, 60, 90) end)
    end
    togUpdates[b] = updateFn
    return b
end

-- // Main ScreenGui + Frame (from message1.txt)
local SG = Instance.new("ScreenGui")
SG.Name = "AxynthMenu"
SG.ResetOnSpawn = false
SG.DisplayOrder = 999
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.IgnoreGuiInset = true
pcall(function()
    local gethui = xnapi("gethui")
    if gethui then SG.Parent = gethui() end
end)
if not SG.Parent then pcall(function() SG.Parent = CG end) end
if not SG.Parent then SG.Parent = LP:WaitForChild("PlayerGui") end

local MF = Instance.new("Frame")
MF.Size = UDim2.new(0, 520, 0, 480)
MF.Position = UDim2.new(0.5, -260, 0.5, -240)
MF.BackgroundColor3 = TH.p
MF.BackgroundTransparency = 1
MF.BorderSizePixel = 0
MF.Active = true
MF.Draggable = true
MF.Visible = false
MF.Parent = SG
MF.ClipsDescendants = true
mkCorner(MF, 12)
mkStroke(MF, TH.a, 2)

local TB = Instance.new("Frame")
TB.Size = UDim2.new(1, 0, 0, 40)
TB.BackgroundColor3 = TH.s
TB.BorderSizePixel = 0
TB.Parent = MF
mkCorner(TB, 12)

local TL = Instance.new("TextLabel")
TL.Size = UDim2.new(1, -50, 1, 0)
TL.Position = UDim2.new(0, 16, 0, 0)
TL.BackgroundTransparency = 1
TL.Text = "AXYNTH"
TL.TextColor3 = TH.a
TL.TextSize = 18
TL.Font = Enum.Font.GothamBlack
TL.TextXAlignment = Enum.TextXAlignment.Left
TL.Parent = TB

local XBtn = Instance.new("TextButton")
XBtn.Size = UDim2.new(0, 32, 0, 32)
XBtn.Position = UDim2.new(1, -38, 0, 4)
XBtn.BackgroundTransparency = 1
XBtn.Text = "X"
XBtn.TextColor3 = TH.r
XBtn.TextSize = 20
XBtn.Font = Enum.Font.GothamBold
XBtn.Parent = TB
XBtn.MouseButton1Click:Connect(function()
    ST.menuOpen = false
    tw(MF, {Position = UDim2.new(0.5, -260, 0.5, -280), BackgroundTransparency = 1, Size = UDim2.new(0, 520, 0, 420)}, 0.3)
    wait(0.3)
    MF.Visible = false
end)

local OVF = Instance.new("Frame")
OVF.Name = "AxOverlay"
OVF.Size = UDim2.fromScale(1, 1)
OVF.BackgroundTransparency = 1
OVF.BorderSizePixel = 0
OVF.ZIndex = 100
OVF.Active = false
OVF.ClipsDescendants = false
OVF.Parent = SG

local CFB = Instance.new("Frame")
CFB.Size = UDim2.new(1, 0, 0, 38)
CFB.Position = UDim2.new(0, 0, 0, 40)
CFB.BackgroundColor3 = Color3.fromRGB(20, 20, 36)
CFB.BorderSizePixel = 0
CFB.Parent = MF

-- Tabs (from message1.txt)
local tabs = {}
local tF = {}
local tNames = {{"home", "Home"}, {"world", "World"}, {"plr", "Players"}, {"exploit", "Exploit"}, {"set", "Settings"}}
for i, n in pairs(tNames) do
    local f = Instance.new("TextButton")
    f.Size = UDim2.new(0, 78, 0, 30)
    f.Position = UDim2.new(0, (i - 1) * 82 + 4, 0, 4)
    f.BackgroundColor3 = TH.p
    f.BorderSizePixel = 0
    f.Text = n[2]
    f.TextColor3 = TH.t
    f.TextSize = 10
    f.Font = Enum.Font.GothamBold
    f.Parent = CFB
    mkCorner(f, 6)
    local fr = Instance.new("ScrollingFrame")
    fr.Size = UDim2.new(1, -16, 1, -86)
    fr.Position = UDim2.new(0, 8, 0, 82)
    fr.BackgroundTransparency = 1
    fr.BorderSizePixel = 0
    fr.ScrollBarThickness = 4
    fr.ScrollBarImageColor3 = TH.a
    fr.CanvasSize = UDim2.new(0, 0, 0, 0)
    fr.Visible = false
    fr.Parent = MF
    fr.AutomaticCanvasSize = Enum.AutomaticSize.Y
    fr.ScrollingDirection = Enum.ScrollingDirection.Y
    fr.ElasticBehavior = Enum.ElasticBehavior.Never
    fr.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
    fr.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
    local layout = Instance.new("UIListLayout", fr)
    layout.Padding = UDim.new(0, 4)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        fr.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)
    end)
    mkPadding(fr, 4, 4, 2, 2)
    tabs[n[1]] = {btn = f, frame = fr}
    tF[n[1]] = fr
    f.MouseButton1Click:Connect(function()
        for _, v in pairs(tabs) do
            v.frame.Visible = false
            v.btn.BackgroundColor3 = TH.p
            v.btn.TextColor3 = TH.t
        end
        fr.Visible = true
        tw(f, {BackgroundColor3 = TH.a, TextColor3 = Color3.fromRGB(15, 15, 15)}, 0.2)
    end)
end
tabs["home"].frame.Visible = true
tw(tabs["home"].btn, {BackgroundColor3 = TH.a, TextColor3 = Color3.fromRGB(15, 15, 15)}, 0.2)

local allToggles = {}
_G.AxST = ST

-- // HOME TAB (minus spawn car dropdown/button)
local tH = tF["home"]
lbl(tH, ">> SPEED")
btn(tH, "Speed 40", function()
    ST.speedPreset = 40
    pcall(function()
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h and not h.Seated and h.Health > 0 then h.WalkSpeed = 40 end
    end)
    ntf("Speed", "40 - applied")
end, "sp100")
btn(tH, "Speed 55", function()
    ST.speedPreset = 55
    pcall(function()
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h and not h.Seated and h.Health > 0 then h.WalkSpeed = 55 end
    end)
    ntf("Speed", "55 - applied")
end, "sp250")
btn(tH, "Speed 70", function()
    ST.speedPreset = 70
    pcall(function()
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h and not h.Seated and h.Health > 0 then h.WalkSpeed = 70 end
    end)
    ntf("Speed", "70 - applied")
end, "sp500")
btn(tH, "Reset Speed", function()
    ST.speedPreset = 0
    pcall(function()
        local ch = LP.Character
        if ch then
            local h = ch:FindFirstChildOfClass("Humanoid")
            if h then h.WalkSpeed = 16 end
        end
    end)
    ntf("Speed", "Reset 16")
end, "sprst")
sep(tH)
lbl(tH, ">> JUMP")
btn(tH, "Jump 75", function()
    ST.jumpPreset = 75
    pcall(function()
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h and not h.Seated and h.Health > 0 then
            if h.UseJumpPower then h.JumpPower = 75 else h.JumpHeight = math.max(5, math.floor(75 * 0.14 + 0.5)) end
        end
    end)
    ntf("Jump", "75 - applied")
end, "jp100")
btn(tH, "Jump 100", function()
    ST.jumpPreset = 100
    pcall(function()
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h and not h.Seated and h.Health > 0 then
            if h.UseJumpPower then h.JumpPower = 100 else h.JumpHeight = math.max(5, math.floor(100 * 0.14 + 0.5)) end
        end
    end)
    ntf("Jump", "100 - applied")
end, "jp300")
table.insert(allToggles, tog(tH, "Infinite Jump", function() return ST.infJump end, function(state)
    ST.infJump = state
    if ST.infJump then ST.godmodeLoop = true end
    ntf("InfJump", ST.infJump and "ON" or "OFF")
end, "infjump"))
table.insert(allToggles, tog(tH, "Speed Hard", function() return ST.speedHard end, function(state)
    ST.speedHard = state
    if ST.speedHard then ST.speedPreset = math.max(ST.speedPreset, 50) ntf("SpeedHard", "ON (50)")
    else ST.speedPreset = 0 pcall(function() if LP.Character then local h = LP.Character:FindFirstChildOfClass("Humanoid") if h then h.WalkSpeed = 16 end end end) ntf("SpeedHard", "OFF") end
end, "speedhard"))
table.insert(allToggles, tog(tH, "Infinite Stamina", function() return ST.infStamina end, function(state)
    ST.infStamina = state
    ntf("Stamina", ST.infStamina and "ON" or "OFF")
end, "infstamina"))
sep(tH)
lbl(tH, ">> FLY + NOCLIP")
table.insert(allToggles, tog(tH, "Fly", function() return ST.fly end, function(state)
    ST.fly = state
    if ST.fly then ST.godmodeLoop = true end
    if not ST.fly and LP.Character then
        local h = LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.PlatformStand = false end
        local hrp = LP.Character:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.Velocity = Vector3.new(0, 0, 0) hrp.RotVelocity = Vector3.new(0, 0, 0) end
    end
    ntf("Fly", ST.fly and "ON" or "OFF")
end, "fly"))
table.insert(allToggles, tog(tH, "Noclip", function() return ST.noclip end, function(state)
    ST.noclip = state
    if state then
        R.Stepped:Connect(function()
            if not ST.noclip then return end
            local char = LP.Character
            if char then
                for _, p in pairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end)
    end
    ntf("Noclip", ST.noclip and "ON" or "OFF")
end, "noclip"))
table.insert(allToggles, tog(tH, "Free Cam", function() return false end, function(state) ntf("FreeCam", "Disabled in this build") end, "freecam"))
table.insert(allToggles, tog(tH, "Spinner (Self)", function() return ST.spinner end, function(state)
    ST.spinner = state
    if not ST.spinner and LP.Character then
        for _, v in pairs(LP.Character:GetDescendants()) do
            if v:IsA("BodyAngularVelocity") and v.Name:find("AxSpin") then v:Destroy() end
        end
    end
end, "spinner"))
btn(tH, "Spinner: Slow", function() ST.spinnerSpeed = 10 ntf("Spinner", "Slow (10)") end, "spinslow")
btn(tH, "Spinner: Fast", function() ST.spinnerSpeed = 25 ntf("Spinner", "Fast (25)") end, "spinfast")
btn(tH, "Spinner: Insane", function() ST.spinnerSpeed = 50 ntf("Spinner", "Insane (50)") end, "spinins")
sep(tH)
lbl(tH, ">> TELEPORT")
table.insert(allToggles, tog(tH, "Click TP", function() return ST.clickTP end, function(state)
    ST.clickTP = state
    if ST.clickTP then
        if not ST.cursorTPPreview then
            local p = Instance.new("Part")
            p.Name = "AxCTPPreview"
            p.Size = Vector3.new(3, 0.2, 3)
            p.Anchored = true
            p.CanCollide = false
            p.Material = Enum.Material.Neon
            p.Color = Color3.fromRGB(255, 0, 0)
            p.Transparency = 0.5
            p.Parent = W
            ST.cursorTPPreview = p
        end
    else
        if ST.cursorTPPreview then ST.cursorTPPreview:Destroy() ST.cursorTPPreview = nil end
    end
    ntf("ClickTP", ST.clickTP and "ON" or "OFF")
end, "clicktp"))
btn(tH, "TP Cursor", function()
    if LP.Character then
        local h = LP.Character:FindFirstChild("HumanoidRootPart")
        if h and MS.Hit then ST.safeTeleport(MS.Hit.Position + Vector3.new(0, 3, 0)) ntf("TP", "Teleported to cursor!") end
    end
end, "tpcur")
btn(tH, "TP Forward", function()
    if LP.Character then
        local h = LP.Character:FindFirstChild("HumanoidRootPart")
        if h then ST.safeTeleport(h.Position + CAM.CFrame.LookVector * 100) end
    end
end, "tpfwd")

-- // WORLD TAB (minus spawn money/items)
local tW = tF["world"]
lbl(tW, ">> WORLD")
table.insert(allToggles, tog(tW, "Night", function() return ST.night end, function(state)
    ST.night = state
    if state then
        ST._nightClock = L.ClockTime
        ST._nightBright = L.Brightness
        L.ClockTime = 0
        L.Brightness = 0
    else
        if ST._nightClock then L.ClockTime = ST._nightClock end
        if ST._nightBright then L.Brightness = ST._nightBright end
    end
    ntf("Night", ST.night and "ON" or "OFF")
end, "night"))
table.insert(allToggles, tog(tW, "Fullbright", function() return ST.bright end, function(state)
    ST.bright = state
    if state then
        ST.savedLighting = {Brightness = L.Brightness, GlobalShadows = L.GlobalShadows, FogEnd = L.FogEnd, Ambient = L.Ambient, OutdoorAmbient = L.OutdoorAmbient, ClockTime = L.ClockTime}
        L.Brightness = 2
        L.GlobalShadows = false
        L.Ambient = Color3.fromRGB(178, 178, 178)
        L.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
    else
        if ST.savedLighting then
            L.Brightness = ST.savedLighting.Brightness
            L.GlobalShadows = ST.savedLighting.GlobalShadows
            L.FogEnd = ST.savedLighting.FogEnd
            L.Ambient = ST.savedLighting.Ambient
            L.OutdoorAmbient = ST.savedLighting.OutdoorAmbient
            L.ClockTime = ST.savedLighting.ClockTime
            ST.savedLighting = nil
        end
    end
    ntf("Fullbright", ST.bright and "ON" or "OFF")
end, "bright"))
table.insert(allToggles, tog(tW, "No Fog", function() return ST.noFog end, function(state)
    ST.noFog = state
    if state then
        ST._fogEnd = L.FogEnd
        ST._fogStart = L.FogStart
        L.FogEnd = 999999
        L.FogStart = 0
        local atm = L:FindFirstChildOfClass("Atmosphere")
        if atm then ST._atmDen = atm.Density; atm.Density = 0 end
    else
        if ST._fogEnd then L.FogEnd = ST._fogEnd end
        if ST._fogStart then L.FogStart = ST._fogStart end
        local atm = L:FindFirstChildOfClass("Atmosphere")
        if atm and ST._atmDen then atm.Density = ST._atmDen end
    end
    ntf("No Fog", ST.noFog and "ON" or "OFF")
end, "nofog"))
sep(tW)
lbl(tW, ">> VEHICLE SPEED")
local vehPresets = {{"Restore", nil}, {"Boost+", nil, "up"}, {"Boost-", nil, "down"}, {"Max", 200}, {"Turbo", 500}}
local vehFrame = Instance.new("Frame")
vehFrame.Size = UDim2.new(1, -12, 0, 30)
vehFrame.BackgroundColor3 = TH.p
vehFrame.BorderSizePixel = 0
vehFrame.Parent = tW
mkCorner(vehFrame, 6)
for vi, vp in ipairs(vehPresets) do
    local vb = Instance.new("TextButton")
    vb.Size = UDim2.new(0, 72, 0, 22)
    vb.Position = UDim2.new(0, (vi - 1) * 78 + 4, 0, 4)
    vb.BackgroundColor3 = TH.b
    vb.BorderSizePixel = 0
    vb.Text = vp[1]
    vb.TextColor3 = TH.t
    vb.TextSize = 10
    vb.Font = Enum.Font.GothamBold
    vb.Parent = vehFrame
    mkCorner(vb, 4)
    vb.MouseButton1Click:Connect(function()
        pcall(function()
            if vp[3] == "up" then ST.vehBoost = math.min((ST.vehBoost or 80) + 20, 500) ntf("Vehicle", "Boost: " .. ST.vehBoost) return end
            if vp[3] == "down" then ST.vehBoost = math.max((ST.vehBoost or 80) - 20, 30) ntf("Vehicle", "Boost: " .. ST.vehBoost) return end
            local ch = LP.Character
            if ch then
                local seat = ch:FindFirstChildOfClass("VehicleSeat") or ch:FindFirstChild("Seat")
                if seat then
                    ST._vehOrig = ST._vehOrig or {}
                    if ST._vehOrig[seat] == nil and seat.MaxSpeed > 0 then ST._vehOrig[seat] = seat.MaxSpeed end
                    if vp[2] == nil then seat.MaxSpeed = ST._vehOrig[seat] or 30 ntf("Vehicle", "Restored: " .. tostring(seat.MaxSpeed))
                    else seat.MaxSpeed = math.max(vp[2], ST._vehOrig[seat] or 0) ntf("Vehicle", vp[1] .. ": " .. tostring(seat.MaxSpeed)) end
                end
            end
        end)
    end)
end
sep(tW)
lbl(tW, ">> REMOTE TOOLS")
btn(tW, "Open Remote Inspector", openRemoteInspector, "inspect")
btn(tW, "Dump All Remotes", function()
    local lines = {}
    pcall(function()
        for _, parent in ipairs({RS, W}) do
            for _, d in pairs(parent:GetDescendants()) do
                if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
                    table.insert(lines, (d:IsA("RemoteFunction") and "RF " or "RE ") .. d:GetFullName())
                end
            end
        end
    end)
    table.sort(lines)
    local msg = table.concat(lines, "\n")
    ntf("Remotes", "#" .. #lines .. " remotes dumped -> clipboard", 6)
    print("[Axynth REMOTES]\n" .. msg)
    pcall(function() setclipboard(msg) end)
end, "dumprems")

-- // PLAYER TAB
local tPl = tF["plr"]
table.insert(allToggles, tog(tPl, "Godmode", function() return ST.godmodeLoop end, function(state)
    ST.godmodeLoop = state
    if state then
        pcall(function()
            local ch = LP.Character
            if ch then
                local hum = ch:FindFirstChildOfClass("Humanoid")
                if hum then hum.MaxHealth = 10000000 hum.Health = 10000000 end
            end
        end)
        ntf("Godmode", "ON")
    else
        ntf("Godmode", "OFF")
    end
end, "godloop"))
table.insert(allToggles, tog(tPl, "Noclip", function() return ST.noclip end, function(state)
    ST.noclip = state
    pcall(function()
        local r = findRemote("NoclipEvent")
        if r then grFire(r, {ST.noclip}, "noclip") grFire(r, {LP, ST.noclip}, "noclip") end
    end)
    ntf("Noclip", ST.noclip and "ON" or "OFF")
end, "noclip"))
table.insert(allToggles, tog(tPl, "Inf Jump", function() return ST.infJump end, function(state)
    ST.infJump = state
    ntf("InfJump", ST.infJump and "ON" or "OFF")
end, "infjump"))
table.insert(allToggles, tog(tPl, "Fly", function() return ST.fly end, function(state)
    ST.fly = state
    ntf("Fly", ST.fly and "ON" or "OFF")
end, "fly"))
table.insert(allToggles, tog(tPl, "ESP", function() return ST.esp end, function(state)
    ST.esp = state
    ntf("ESP", ST.esp and "ON" or "OFF")
end, "esp"))
table.insert(allToggles, tog(tPl, "Invisible", function() return ST.invisible end, function(state)
    ST.invisible = state
    ntf("Invisible", ST.invisible and "ON" or "OFF")
end, "invisible"))
table.insert(allToggles, tog(tPl, "Auto Heal", function() return ST.healLoop end, function(state)
    ST.healLoop = state
    if state then
        R.Heartbeat:Connect(function()
            if not ST.healLoop then return end
            pcall(function()
                local ch = LP.Character
                if ch then
                    local hum = ch:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
                end
            end)
        end)
        ntf("Heal", "ON")
    else
        ntf("Heal", "OFF")
    end
end, "heal"))

-- // EXPLOIT TAB
local tEx = tF["exploit"]
lbl(tEx, ">> ANTI-BAN (AUTO ON LOAD)")
btn(tEx, "Reinstall Anticheat Bypass", function()
    installBypass()
end, "bypass")
lbl(tEx, "Bypass runs instantly on load. Blocks detection remotes from firing.")
sep(tEx)
lbl(tEx, ">> SILENT AIM")
table.insert(allToggles, tog(tEx, "Silent Aim", function() return Silent.enabled end, ST.setSilentAim, "silentaim"))
btn(tEx, "Open Remote Inspector", openRemoteInspector, "inspect")
btn(tEx, "Spy Test", function()
    local b1 = ST._ncAny or 0
    local b2 = ST._ncAll or 0
    pcall(function()
        local r = Instance.new("RemoteEvent")
        r.Name = "AxProbe"
        r:FireServer("axprobe", math.floor(tick()))
    end)
    ntf("Spy", "Probe: any " .. b1 .. "->" .. (ST._ncAny or 0) .. " | nc " .. b2 .. "->" .. (ST._ncAll or 0), 8)
end, "spytest")

-- // SETTINGS TAB
local tSe = tF["set"]
lbl(tSe, ">> THEME")
btn(tSe, "Dark Purple", function()
    TH.p = Color3.fromRGB(18, 18, 32)
    TH.s = Color3.fromRGB(24, 24, 44)
    TH.b = Color3.fromRGB(35, 35, 60)
    TH.bh = Color3.fromRGB(55, 55, 85)
    TH.a = Color3.fromRGB(120, 120, 255)
    MF.BackgroundColor3 = TH.p
end, "thpurple")
btn(tSe, "Dark Red", function()
    TH.p = Color3.fromRGB(28, 12, 12)
    TH.s = Color3.fromRGB(38, 16, 16)
    TH.b = Color3.fromRGB(55, 25, 25)
    TH.bh = Color3.fromRGB(75, 35, 35)
    TH.a = Color3.fromRGB(255, 80, 80)
    MF.BackgroundColor3 = TH.p
end, "thred")
sep(tSe)
lbl(tSe, ">> CONFIG")
btn(tSe, "Save Config", function()
    pcall(function()
        local cfg = {kb = {}, kbm = {}}
        for id, key in pairs(KB) do cfg.kb[id] = tostring(key) end
        for id, m in pairs(KBMode) do cfg.kbm[id] = m end
        writefile("AxynthConfig.json", Http:JSONEncode(cfg))
        ntf("Config", "Saved to AxynthConfig.json!")
    end)
end, "savecfg")
btn(tSe, "Load Config", function()
    pcall(function()
        if readfile then
            local raw = readfile("AxynthConfig.json")
            if raw then
                local cfg = Http:JSONDecode(raw)
                if cfg.kb then
                    for id, str in pairs(cfg.kb) do
                        local kcn = str:match("Enum%.KeyCode%.(.+)")
                        if kcn and Enum.KeyCode[kcn] then KB[id] = Enum.KeyCode[kcn] end
                    end
                end
                if cfg.kbm then
                    for id, m in pairs(cfg.kbm) do KBMode[id] = m end
                end
                ntf("Config", "Loaded!")
            end
        end
    end)
end, "loadcfg")

-- // Keybind Helpers
local function getKeyDisplay(key)
    if not key then return "NONE" end
    local s = tostring(key)
    s = s:gsub("Enum.KeyCode%.", "")
    s = s:gsub("Enum.UserInputType%.MouseButton2", "RMB")
    s = s:gsub("Enum.UserInputType%.MouseButton1", "LMB")
    s = s:gsub("Enum.UserInputType%.MouseButton3", "MMB")
    s = s:gsub("Enum.UserInputType%.", "")
    return s
end
local function refreshKBBtns()
    for id, kb in pairs(kbBtns) do
        if kb and kb.Parent then
            kb.Text = getKeyDisplay(KB[id])
            kb.TextColor3 = (KBMode[id] == "hold") and Color3.fromRGB(255, 200, 80) or TH.a
        end
    end
end

-- // Input Handling
U.InputBegan:Connect(function(inp, gpe)
    if gpe then return end
    if waitingForKey then
        local wid = waitingForKey
        if inp.KeyCode == Enum.KeyCode.Backspace or inp.KeyCode == Enum.KeyCode.Delete then
            KB[wid] = nil
            waitingForKey = nil
            ntf("Keybind", "Keybind cleared!")
        else
            local key = inp.KeyCode ~= Enum.KeyCode.Unknown and inp.KeyCode or inp.UserInputType
            KB[wid] = key
            waitingForKey = nil
            ntf("Keybind", "Key assigned!")
        end
        refreshKBBtns()
        for _, t in pairs(allToggles) do if togUpdates[t] then togUpdates[t]() end end
        return
    end
    for id, key in pairs(KB) do
        if key and (inp.KeyCode == key or inp.UserInputType == key) then
            if KBMode[id] == "hold" then
                if not KBActive[id] then
                    KBActive[id] = true
                    if id == "fly" then ST.fly = true ST.godmodeLoop = true end
                    if id == "noclip" then ST.noclip = true end
                    if id == "esp" then ST.esp = true end
                    if id == "infjump" then ST.infJump = true ST.godmodeLoop = true end
                    if id == "godloop" then ST.godmodeLoop = true end
                    if id == "invisible" then ST.invisible = true end
                    if id == "clicktp" then ST.clickTP = true end
                    for _, t in pairs(allToggles) do if togUpdates[t] then togUpdates[t]() end end
                end
            else
                if id == "fly" then ST.fly = not ST.fly if ST.fly then ST.godmodeLoop = true end if not ST.fly and LP.Character then local h = LP.Character:FindFirstChildOfClass("Humanoid") if h then h.PlatformStand = false end end
                elseif id == "noclip" then ST.noclip = not ST.noclip
                elseif id == "esp" then ST.esp = not ST.esp
                elseif id == "infjump" then ST.infJump = not ST.infJump if ST.infJump then ST.godmodeLoop = true ntf("InfJump", "ON - Space + Godmode forced") end
                elseif id == "godloop" then ST.godmodeLoop = not ST.godmodeLoop
                elseif id == "invisible" then ST.invisible = not ST.invisible
                elseif id == "clicktp" then ST.clickTP = not ST.clickTP
                end
                for _, t in pairs(allToggles) do if togUpdates[t] then togUpdates[t]() end end
            end
        end
    end
    if inp.KeyCode == Enum.KeyCode.RightShift then
        ST.menuOpen = not ST.menuOpen
        if ST.menuOpen then
            MF.Visible = true
            MF.BackgroundTransparency = 1
            MF.Size = UDim2.new(0, 520, 0, 420)
            tw(MF, {BackgroundTransparency = 0.02, Size = UDim2.new(0, 520, 0, 480), Position = UDim2.new(0.5, -260, 0.5, -240)}, 0.35)
        else
            tw(MF, {Position = UDim2.new(0.5, -260, 0.5, -280), BackgroundTransparency = 1, Size = UDim2.new(0, 520, 0, 420)}, 0.25)
            wait(0.25)
            MF.Visible = false
        end
    end
end)

U.InputEnded:Connect(function(inp)
    for id, act in pairs(KBActive) do
        if act then
            local key = KB[id]
            if key and (inp.KeyCode == key or inp.UserInputType == key) then
                KBActive[id] = nil
                if id == "fly" then ST.fly = false if LP.Character then local h = LP.Character:FindFirstChildOfClass("Humanoid") if h then h.PlatformStand = false end end
                elseif id == "noclip" then ST.noclip = false
                elseif id == "esp" then ST.esp = false
                elseif id == "infjump" then ST.infJump = false
                elseif id == "godloop" then ST.godmodeLoop = false
                elseif id == "invisible" then ST.invisible = false
                elseif id == "clicktp" then ST.clickTP = false
                end
                for _, t in pairs(allToggles) do if togUpdates[t] then togUpdates[t]() end end
            end
        end
    end
end)

task.delay(1, function()
    ntf("Axynth Reborn", "Loaded! Press RightShift to open menu.", 5)
    print("[Axynth][Reborn] Loaded in " .. string.format("%.2f", tick() - _t0) .. "s")
end)
