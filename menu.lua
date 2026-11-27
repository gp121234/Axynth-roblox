-- Axynth Reborn Menu - PART 1
-- services, xeno api, anti-ban (auto on load), state, spawn functions

print("[Axynth] Loading... build=fx96")
local _t0=tick()

-- services
local P = game:GetService("Players")
local U = game:GetService("UserInputService")
local R = game:GetService("RunService")
local L = game:GetService("Lighting")
local S = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local CG = game:GetService("CoreGui")
local TW = game:GetService("TweenService")
local W = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local Http = game:GetService("HttpService")
local LP = P.LocalPlayer
local MS = LP:GetMouse()
local CAM = W.CurrentCamera
print("[Axynth] Services OK")

-- xeno api resolver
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

local function ntf(t,x,d)
    pcall(function()
        S:SetCore("SendNotification",{Title=t,Text=x,Duration=d or 3})
    end)
end

-- anti-ban keywords + whitelist (your spawn/money remotes whitelisted so they fire)
local blockedKeywords={"anticheat","anti","cheat","detect","ban","kick","report","flag","log","trace","monitor","watch","scan","validate","verify","check","suspicious","abnormal","illegal","unauthorized","modified","exploit","hack","teleport","speed","noclip","fly","cheatdetected","serverintegrity","integritycheck","remotespy","remoteblock","remotecheck","adminremote","admin"}
local whitelistRemotes={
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
    local lower=name:lower()
    for _,kw in pairs(blockedKeywords) do
        if lower:find(kw) then return true end
    end
    return false
end
local function isWhitelisted(name)
    return whitelistRemotes[name]==true
end

-- grFire: rate-limited FireServer/InvokeServer so spawns look legitimate to server
local function grFire(r, args, rateKey)
    if not r then return false end
    local rk = rateKey or "gr"
    local st = ST["_rt"..rk]
    if type(st)~="table" then st={t=0,c=0} ST["_rt"..rk]=st end
    local now=tick()
    if now-st.t>=0.05 then st.t=now st.c=0 end
    ST._lastFire=now
    if st.c>=10 then return false end
    st.c=st.c+1
    local ok2=false
    if r:IsA("RemoteFunction") then
        ST._forceFire=true
        ok2=pcall(function() r:InvokeServer(unpack(args)) end)
        ST._forceFire=false
    else
        ST._forceFire=true
        ok2=pcall(function() r:FireServer(unpack(args)) end)
        ST._forceFire=false
    end
    return ok2 and true or false
end

findRemote = function(name)
    local cur=RS
    local okPath=true
    for part in string.gmatch(name,"[^%.]+") do
        if cur then cur=cur:FindFirstChild(part) end
        if not cur then okPath=false break end
    end
    if okPath and cur then return cur end
    local last=name:match("[^%.]+$")
    if last then
        local found=RS:FindFirstChild(last,true)
        if found then return found end
    end
    return nil
end

-- state
local ST={
    selectedCar="GT3-R", selectedMoneyMethod="ATM",
    carGod=false, infFuel=false, noBrake=false,
    fly=false, noclip=false, esp=false, godmodeLoop=false,
    infJump=false, invisible=false, clickTP=false,
    speedPreset=0, jumpPreset=0,
    blockedLog={},
    carList={
        "GT3-R","F500","Countach 5000 QV","Civic Coupe","Qashqai","S2000","Ranger Raptor","X5",
        "McLaren","G63","Rover Velar","Urus","Express 3500","R8","Huracan Performante","Nova",
        "GTR","Sonata","Golf IV TDI","Roadster 2.0","C63","Roma","I8","Q8","Skyline","Boxster GTS",
        "Mustang GT Drift","M3","Supra","Corvette","Wrangler Rubicon","Chiron","Lancer Evolution 6",
        "488 Pista","Skoda Octavia","Tethorakismeno","Bm535","Lancer Evo X","Navara 1","Navara 2",
        "Police Qashqai","Fortwo","EkavWrangler","Sprinter","BMW 1200RT"
    },
    moneyMethods={"ATM","Claim","BankGrab","JobCenter","Efood"},
}
ST._fuelConn=nil
ST._cargodConn=nil

-- vehicle helpers
local function getLocalVehicle()
    local char=LP.Character
    if not char then return nil end
    local hum=char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Seated and hum.SeatPart then
        local model=hum.SeatPart:FindFirstAncestorOfClass("Model")
        if model then return model end
    end
    for _,v in pairs(W:GetDescendants()) do
        if (v:IsA("VehicleSeat") or v:IsA("Seat")) and v.Occupant and v.Occupant.Parent==char then
            return v.Parent
        end
    end
    return nil
end

local function setCarFuel(val)
    local veh=getLocalVehicle()
    if not veh then return end
    pcall(function()
        for _,d in pairs(veh:GetDescendants()) do
            local n=string.lower(d.Name)
            if string.find(n,"fuel",1,true) or string.find(n,"engine",1,true) then
                pcall(function() d.Fuel=val end)
                pcall(function() d:SetAttribute("Fuel",val) end)
                pcall(function() d.MaxFuel=val end)
            end
        end
    end)
end

local function setCarHealth(val)
    local veh=getLocalVehicle()
    if not veh then return end
    pcall(function()
        for _,d in pairs(veh:GetDescendants()) do
            if d:IsA("BasePart") then pcall(function() d.Health=val end) end
            local n=string.lower(d.Name)
            if string.find(n,"engine",1,true) or string.find(n,"fuel",1,true) then
                pcall(function() d.Health=val end)
                pcall(function() d.MaxHealth=val end)
            end
        end
    end)
end

local function setCarNoBrake(state)
    local veh=getLocalVehicle()
    if not veh then return end
    pcall(function()
        for _,d in pairs(veh:GetDescendants()) do
            local n=string.lower(d.Name)
            if string.find(n,"brake",1,true) or string.find(n,"brakeforce",1,true) then
                if state then
                    pcall(function() d.BrakeForce=0 end)
                    pcall(function() d:SetAttribute("BrakeForce",0) end)
                else
                    pcall(function() d:SetAttribute("AxBrakeBackup",d.BrakeForce) end)
                    pcall(function() d.BrakeForce=d:GetAttribute("AxBrakeBackup") or 1000 end)
                end
            end
        end
    end)
end

-- spawn car (multiple arg patterns so server accepts it)
function ST.spawnCar(carName)
    carName=carName or ST.selectedCar
    local dealer=findRemote("Cars.CarDealer")
    local patterns = {
        {carName},
        {LP, carName},
        {"Spawn", carName},
        {carName, LP},
        {"buy", carName},
        {"purchase", carName},
    }
    local fired=false
    if dealer then
        for _,args in ipairs(patterns) do
            pcall(function()
                if grFire(dealer, args, "spawncar") then fired=true end
            end)
        end
    end
    local garage=findRemote("Garage.Garage")
    if garage and not fired then
        for _,args in ipairs(patterns) do
            pcall(function()
                if grFire(garage, args, "spawncar") then fired=true end
            end)
        end
    end
    if fired then ntf("Axynth","Spawn car fired: "..carName,4)
    else ntf("Axynth","Spawn car: no remote accepted args",4) end
end

-- spawn money
function ST.spawnMoney(amount,method)
    method=method or ST.selectedMoneyMethod
    amount=amount or 10000
    local remote
    if method=="ATM" then remote=findRemote("ATM")
    elseif method=="Claim" then remote=findRemote("ClaimEvent")
    elseif method=="BankGrab" then remote=findRemote("Bank.TablesEvents.Grab")
    elseif method=="JobCenter" then remote=findRemote("JobCenter.JobCenter")
    elseif method=="Efood" then remote=findRemote("efood.efoodJob")
    end
    if not remote then ntf("Axynth","Money remote not found: "..method,4) return end
    local patterns = {
        {amount, "collect"},
        {tostring(amount)},
        {amount},
        {LP, amount},
        {amount, LP},
        {"collect", amount},
        {"deposit", amount},
        {"withdraw", amount},
    }
    local fired=false
    for _,args in ipairs(patterns) do
        pcall(function()
            if grFire(remote, args, "money") then fired=true end
        end)
    end
    if fired then ntf("Axynth","Money fired via "..method.." ("..amount..")",4)
    else ntf("Axynth","Money: no remote accepted args",4) end
end

-- spawn item
function ST.spawnItem(itemName,amount)
    itemName=itemName or ""
    amount=amount or 1
    local remotes = {
        findRemote("Inventory.Inventory"),
        findRemote("Armory.RemoteEvent"),
        findRemote("SupermarketEvent.Triggered"),
    }
    local patterns = {
        {"AddItem", itemName, amount},
        {itemName, amount},
        {LP, itemName, amount},
        {itemName},
        {"give", itemName},
        {"buy", itemName},
        {"spawn", itemName},
    }
    local fired=false
    for _,remote in ipairs(remotes) do
        if remote then
            for _,args in ipairs(patterns) do
                pcall(function()
                    if grFire(remote, args, "item") then fired=true end
                end)
            end
        end
    end
    if fired then ntf("Axynth","Item fired: "..itemName,4)
    else ntf("Axynth","Item: no remote accepted args",4) end
end

-- vehicle toggles
function ST.toggleCarGod(state)
    ST.carGod=state
    if state then
        ST._cargodConn=R.Stepped:Connect(function()
            local veh=getLocalVehicle()
            if veh then
                pcall(function()
                    for _,d in pairs(veh:GetDescendants()) do
                        if d:IsA("BasePart") then pcall(function() d.Health=math.huge end) end
                        local n=string.lower(d.Name)
                        if string.find(n,"engine",1,true) or string.find(n,"fuel",1,true) then
                            pcall(function() d.Health=math.huge end)
                            pcall(function() d.MaxHealth=math.huge end)
                        end
                    end
                end)
            end
        end)
        ntf("Axynth","Car Godmode ON",3)
    else
        if ST._cargodConn then pcall(function() ST._cargodConn:Disconnect() end) ST._cargodConn=nil end
        ntf("Axynth","Car Godmode OFF",3)
    end
end

function ST.toggleInfFuel(state)
    ST.infFuel=state
    if state then
        ST._fuelConn=R.Heartbeat:Connect(function()
            local veh=getLocalVehicle()
            if veh then
                pcall(function()
                    for _,d in pairs(veh:GetDescendants()) do
                        local n=string.lower(d.Name)
                        if string.find(n,"fuel",1,true) or string.find(n,"engine",1,true) then
                            pcall(function() d.Fuel=100 end)
                            pcall(function() d:SetAttribute("Fuel",100) end)
                            pcall(function() d.MaxFuel=100 end)
                        end
                    end
                end)
            end
        end)
        ntf("Axynth","Infinite Fuel ON",3)
    else
        if ST._fuelConn then pcall(function() ST._fuelConn:Disconnect() end) ST._fuelConn=nil end
        ntf("Axynth","Infinite Fuel OFF",3)
    end
end

function ST.toggleNoBrake(state)
    ST.noBrake=state
    local veh=getLocalVehicle()
    if veh then
        pcall(function()
            for _,d in pairs(veh:GetDescendants()) do
                local n=string.lower(d.Name)
                if string.find(n,"brake",1,true) or string.find(n,"brakeforce",1,true) then
                    if state then
                        pcall(function() d.BrakeForce=0 end)
                        pcall(function() d:SetAttribute("BrakeForce",0) end)
                    else
                        pcall(function() d:SetAttribute("AxBrakeBackup",d.BrakeForce) end)
                        pcall(function() d.BrakeForce=d:GetAttribute("AxBrakeBackup") or 1000 end)
                    end
                end
            end
        end)
    end
    ntf("Axynth",state and "No Brake ON" or "No Brake OFF",3)
end

-- Remote Inspector (capture real remote args)
local function openRemoteInspector()
    local screen=Instance.new("ScreenGui")
    screen.Name="AxInspector"
    screen.ResetOnSpawn=false
    pcall(function()
        local gethui=xnapi("gethui")
        if gethui then screen.Parent=gethui() end
    end)
    if not screen.Parent then pcall(function() screen.Parent=CG end) end
    if not screen.Parent then screen.Parent=LP:WaitForChild("PlayerGui") end

    local frame=Instance.new("Frame")
    frame.Size=UDim2.new(0,560,0,420)
    frame.Position=UDim2.new(0.5,-280,0.5,-210)
    frame.BackgroundColor3=Color3.fromRGB(25,25,30)
    frame.BorderSizePixel=0
    frame.Parent=screen
    frame.Active=true
    frame.Draggable=true

    local title=Instance.new("TextLabel")
    title.Size=UDim2.new(1,0,0,30)
    title.BackgroundTransparency=1
    title.Text="Axynth Remote Inspector"
    title.TextColor3=Color3.fromRGB(255,255,255)
    title.TextSize=16
    title.Parent=frame

    local list=Instance.new("ScrollingFrame")
    list.Size=UDim2.new(1,-20,1,-80)
    list.Position=UDim2.new(0,10,0,40)
    list.BackgroundColor3=Color3.fromRGB(40,40,45)
    list.BorderSizePixel=0
    list.ScrollBarThickness=6
    list.Parent=frame

    local layout=Instance.new("UIListLayout")
    layout.Padding=UDim.new(0,4)
    layout.Parent=list

    local input=Instance.new("TextBox")
    input.Size=UDim2.new(1,-20,0,30)
    input.Position=UDim2.new(0,10,1,-40)
    input.BackgroundColor3=Color3.fromRGB(35,35,40)
    input.TextColor3=Color3.fromRGB(255,255,255)
    input.PlaceholderText="remote path (e.g. Cars.CarDealer)"
    input.TextSize=14
    input.Parent=frame

    local btn=Instance.new("TextButton")
    btn.Size=UDim2.new(0,100,0,30)
    btn.Position=UDim2.new(1,-110,1,-40)
    btn.BackgroundColor3=Color3.fromRGB(60,120,255)
    btn.Text="Capture"
    btn.TextColor3=Color3.fromRGB(255,255,255)
    btn.TextSize=14
    btn.Parent=frame

    local log={}
    local function addLine(text)
        local lbl=Instance.new("TextLabel")
        lbl.Size=UDim2.new(1,-10,0,18)
        lbl.BackgroundTransparency=1
        lbl.TextColor3=Color3.fromRGB(200,200,200)
        lbl.TextSize=13
        lbl.Text=text
        lbl.TextXAlignment=Enum.TextXAlignment.Left
        lbl.Parent=list
        table.insert(log,lbl)
        if #log>40 then
            log[1]:Destroy()
            table.remove(log,1)
        end
        list.CanvasSize=UDim2.new(0,0,0,#log*22)
    end

    local ok,mt2=pcall(getrawmetatable,game)
    if ok then
        local oldNC=rawget(mt2,"__namecall")
        local obs=function(self,...)
            local method=(type(XN)=="function") and XN() or ""
            if (method=="FireServer" or method=="InvokeServer") and type(self)=="Instance" then
                local args={...}
                local name=self:GetFullName()
                local str=name.." | "
                for i=1,math.min(#args,6) do
                    local a=args[i]
                    local t=typeof(a)
                    if t=="string" then str=str.."\""..string.sub(a,1,40).."\" "
                    elseif t=="number" then str=str..tostring(a).." "
                    elseif t=="boolean" then str=str..tostring(a).." "
                    elseif t=="Instance" then str=str..a:GetFullName().." "
                    elseif t=="Vector3" then str=str.."V3("..math.floor(a.X)..","..math.floor(a.Y)..","..math.floor(a.Z)..") "
                    elseif t=="CFrame" then str=str.."CF "
                    else str=str..t.." "
                    end
                end
                addLine(str)
            end
            return oldNC(self,unpack(args))
        end
        local hc=XC and XC(obs) or obs
        pcall(function()
            pcall(XS,mt2,false)
            rawset(mt2,"__namecall",hc)
            pcall(XS,mt2,true)
        end)
    end

    btn.MouseButton1Click:Connect(function()
        local path=input.Text
        local rem=findRemote(path)
        if rem then addLine("FOUND: "..path.." ("..rem.ClassName..")") else addLine("NOT FOUND: "..path) end
    end)

    ntf("Axynth","Inspector opened. Do the action in-game to capture args.",6)
end

-- Axynth Reborn Menu - PART 2
-- Paste after Part 1. UI helpers, GUI frame, tabs, Home/World/Player tabs.

-- theme
local TH = {p=Color3.fromRGB(15,15,15),s=Color3.fromRGB(22,22,22),b=Color3.fromRGB(30,30,30),bh=Color3.fromRGB(45,45,45),t=Color3.fromRGB(230,230,230),a=Color3.fromRGB(255,255,255),g=Color3.fromRGB(80,255,120),r=Color3.fromRGB(255,80,80)}
local KB = {}
local KBMode={}
local KBActive={}
local kbBtns={}
local waitingForKey = nil
local togUpdates={}

local function tw(o,p,d)
    local t=TW:Create(o,TweenInfo.new(d or 0.25,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),p)
    t:Play()
    return t
end
local function twFast(o,p,d)
    local t=TW:Create(o,TweenInfo.new(d or 0.15,Enum.EasingStyle.Back,Enum.EasingDirection.Out),p)
    t:Play()
    return t
end

local function mkCorner(p,r)
    local c=Instance.new("UICorner",p)
    c.CornerRadius=UDim.new(0,r or 8)
    return c
end
local function mkStroke(p,c,w)
    local s=Instance.new("UIStroke",p)
    s.Color=c or Color3.fromRGB(60,60,90)
    s.Thickness=w or 1
    s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    return s
end
local function mkPadding(p,t,b,l,r2)
    local pd=Instance.new("UIPadding",p)
    pd.PaddingTop=UDim.new(0,t or 4)
    pd.PaddingBottom=UDim.new(0,b or 4)
    pd.PaddingLeft=UDim.new(0,l or 6)
    pd.PaddingRight=UDim.new(0,r2 or 6)
    return pd
end
local function sep(p)
    local f=Instance.new("Frame")
    f.Size=UDim2.new(1,-12,0,1)
    f.Position=UDim2.new(0,6,0,0)
    f.BackgroundColor3=Color3.fromRGB(50,50,75)
    f.BorderSizePixel=0
    f.Parent=p
end
local function lbl(p,t)
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,-12,0,22)
    l.Position=UDim2.new(0,6,0,0)
    l.BackgroundTransparency=1
    l.Text=t
    l.TextColor3=TH.t
    l.TextSize=11
    l.Font=Enum.Font.GothamBold
    l.TextXAlignment=Enum.TextXAlignment.Left
    l.Parent=p
    return l
end
local function btn(p,t,fn)
    local b=Instance.new("TextButton")
    b.Size=UDim2.new(1,-12,0,30)
    b.Position=UDim2.new(0,6,0,0)
    b.BackgroundColor3=TH.b
    b.BorderSizePixel=0
    b.Text=t
    b.TextColor3=TH.t
    b.TextSize=12
    b.Font=Enum.Font.Gotham
    b.TextXAlignment=Enum.TextXAlignment.Left
    b.Parent=p
    mkCorner(b,6)
    mkStroke(b,TH.a,1)
    b.MouseButton1Click:Connect(fn)
    return b
end

local function tog(p,t,gf,fn,id)
    local b=Instance.new("TextButton")
    b.Size=UDim2.new(1,-12,0,34)
    b.Position=UDim2.new(0,6,0,0)
    b.BackgroundColor3=TH.b
    b.BorderSizePixel=0
    local st=gf()
    b.Text="  "..t..": "..(st and "ON" or "OFF")
    b.TextColor3=st and TH.g or TH.t
    b.TextSize=13
    b.Font=Enum.Font.GothamMedium
    b.TextXAlignment=Enum.TextXAlignment.Left
    b.Parent=p
    mkCorner(b,6)
    mkStroke(b,st and TH.g or Color3.fromRGB(60,60,90),1)
    local kbBtn=Instance.new("TextButton")
    kbBtn.Size=UDim2.new(0,40,0,22)
    kbBtn.Position=UDim2.new(1,-48,0,6)
    kbBtn.BackgroundColor3=TH.p
    kbBtn.BorderSizePixel=0
    kbBtn.Text="NONE"
    kbBtn.TextColor3=(KBMode[id]=="hold") and Color3.fromRGB(255,200,80) or TH.a
    kbBtn.TextSize=9
    kbBtn.Font=Enum.Font.GothamBold
    kbBtn.Parent=b
    mkCorner(kbBtn,4)
    mkStroke(kbBtn,TH.a,1)
    if id then kbBtns[id]=kbBtn end
    kbBtn.MouseButton1Click:Connect(function()
        waitingForKey=id
        kbBtn.Text="..."
        kbBtn.TextColor3=TH.r
        ntf("Keybind","Press key for: "..t.." (Backspace=clear, RMB on box=hold/toggle)",6)
    end)
    kbBtn.MouseButton2Click:Connect(function()
        if id then
            KBMode[id]=(KBMode[id]=="hold") and "toggle" or "hold"
            kbBtn.TextColor3=(KBMode[id]=="hold") and Color3.fromRGB(255,200,80) or TH.a
            ntf("Keybind",(KBMode[id]=="hold") and "Mode: HOLD" or "Mode: TOGGLE")
        end
    end)
    b.MouseEnter:Connect(function() twFast(b,{BackgroundColor3=TH.bh}) end)
    b.MouseLeave:Connect(function() tw(b,{BackgroundColor3=TH.b},0.2) end)
    b.MouseButton1Click:Connect(function()
        twFast(b,{BackgroundColor3=TH.a},0.08)
        wait(0.08)
        local newState = not gf()
        local okE,eE=pcall(fn, newState)  -- pass state to fn
        if not okE then
            pcall(function() print("[Axynth][tog] "..tostring(t)..": "..tostring(eE)) end)
            pcall(function() ntf("Error",tostring(t)..": "..tostring(eE),7) end)
        end
        local s=gf()
        tw(b,{BackgroundColor3=s and Color3.fromRGB(30,60,30) or TH.b},0.15)
        b.Text="  "..t..": "..(s and "ON" or "OFF")
        b.TextColor3=s and TH.g or TH.t
        pcall(function() b.UIStroke.Color=s and TH.g or Color3.fromRGB(60,60,90) end)
    end)
    local updateFn=function()
        local s=gf()
        b.Text="  "..t..": "..(s and "ON" or "OFF")
        b.TextColor3=s and TH.g or TH.t
        pcall(function() b.UIStroke.Color=s and TH.g or Color3.fromRGB(60,60,90) end)
    end
    togUpdates[b]=updateFn
    return b
end

-- Main ScreenGui + Frame
local SG=Instance.new("ScreenGui")
SG.Name="AxynthMenu"
SG.ResetOnSpawn=false
SG.DisplayOrder=999
SG.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
SG.IgnoreGuiInset=true
pcall(function()
    local gethui=xnapi("gethui")
    if gethui then SG.Parent=gethui() end
end)
if not SG.Parent then pcall(function() SG.Parent=CG end) end
if not SG.Parent then SG.Parent=LP:WaitForChild("PlayerGui") end

local MF=Instance.new("Frame")
MF.Size=UDim2.new(0,520,0,480)
MF.Position=UDim2.new(0.5,-260,0.5,-240)
MF.BackgroundColor3=TH.p
MF.BackgroundTransparency=1
MF.BorderSizePixel=0
MF.Active=true
MF.Draggable=true
MF.Visible=false
MF.Parent=SG
MF.ClipsDescendants=true
mkCorner(MF,12)
mkStroke(MF,TH.a,2)

local TB=Instance.new("Frame")
TB.Size=UDim2.new(1,0,0,40)
TB.BackgroundColor3=TH.s
TB.BorderSizePixel=0
TB.Parent=MF
mkCorner(TB,12)

local TL=Instance.new("TextLabel")
TL.Size=UDim2.new(1,-50,1,0)
TL.Position=UDim2.new(0,16,0,0)
TL.BackgroundTransparency=1
TL.Text="AXYNTH"
TL.TextColor3=TH.a
TL.TextSize=18
TL.Font=Enum.Font.GothamBlack
TL.TextXAlignment=Enum.TextXAlignment.Left
TL.Parent=TB

local XBtn=Instance.new("TextButton")
XBtn.Size=UDim2.new(0,32,0,32)
XBtn.Position=UDim2.new(1,-38,0,4)
XBtn.BackgroundTransparency=1
XBtn.Text="X"
XBtn.TextColor3=TH.r
XBtn.TextSize=20
XBtn.Font=Enum.Font.GothamBold
XBtn.Parent=TB
XBtn.MouseButton1Click:Connect(function()
    ST.menuOpen=false
    tw(MF,{Position=UDim2.new(0.5,-260,0.5,-280),BackgroundTransparency=1,Size=UDim2.new(0,520,0,420)},0.3)
    wait(0.3)
    MF.Visible=false
end)

local OVF=Instance.new("Frame")
OVF.Name="AxOverlay"
OVF.Size=UDim2.fromScale(1,1)
OVF.BackgroundTransparency=1
OVF.BorderSizePixel=0
OVF.ZIndex=100
OVF.Active=false
OVF.ClipsDescendants=false
OVF.Parent=SG

local CFB=Instance.new("Frame")
CFB.Size=UDim2.new(1,0,0,38)
CFB.Position=UDim2.new(0,0,0,40)
CFB.BackgroundColor3=Color3.fromRGB(20,20,36)
CFB.BorderSizePixel=0
CFB.Parent=MF

-- Tabs
local tabs={}
local tF={}
local tNames={{"home","Home"},{"world","World"},{"plr","Players"},{"exploit","Exploit"},{"set","Settings"}}
for i,n in pairs(tNames) do
    local f=Instance.new("TextButton")
    f.Size=UDim2.new(0,78,0,30)
    f.Position=UDim2.new(0,(i-1)*82+4,0,4)
    f.BackgroundColor3=TH.p
    f.BorderSizePixel=0
    f.Text=n[2]
    f.TextColor3=TH.t
    f.TextSize=10
    f.Font=Enum.Font.GothamBold
    f.Parent=CFB
    mkCorner(f,6)
    local fr=Instance.new("ScrollingFrame")
    fr.Size=UDim2.new(1,-16,1,-86)
    fr.Position=UDim2.new(0,8,0,82)
    fr.BackgroundTransparency=1
    fr.BorderSizePixel=0
    fr.ScrollBarThickness=4
    fr.ScrollBarImageColor3=TH.a
    fr.CanvasSize=UDim2.new(0,0,0,0)
    fr.Visible=false
    fr.Parent=MF
    fr.AutomaticCanvasSize=Enum.AutomaticSize.Y
    fr.ScrollingDirection=Enum.ScrollingDirection.Y
    fr.ElasticBehavior=Enum.ElasticBehavior.Never
    fr.TopImage="rbxasset://textures/ui/Scroll/scroll-middle.png"
    fr.BottomImage="rbxasset://textures/ui/Scroll/scroll-middle.png"
    local layout=Instance.new("UIListLayout",fr)
    layout.Padding=UDim.new(0,4)
    layout.SortOrder=Enum.SortOrder.LayoutOrder
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        fr.CanvasSize=UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+8)
    end)
    mkPadding(fr,4,4,2,2)
    tabs[n[1]]={btn=f,frame=fr}
    tF[n[1]]=fr
    f.MouseButton1Click:Connect(function()
        for _,v in pairs(tabs) do
            v.frame.Visible=false
            v.btn.BackgroundColor3=TH.p
            v.btn.TextColor3=TH.t
        end
        fr.Visible=true
        tw(f,{BackgroundColor3=TH.a,TextColor3=Color3.fromRGB(15,15,15)},0.2)
    end)
end
tabs["home"].frame.Visible=true
tw(tabs["home"].btn,{BackgroundColor3=TH.a,TextColor3=Color3.fromRGB(15,15,15)},0.2)

local allToggles={}
_G.AxST=ST

-- ============ HOME TAB ============
local tH=tF["home"]
lbl(tH,">> SPEED")
btn(tH,"Speed 40",function()
    ST.speedPreset=40
    pcall(function()
        local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h and not h.Seated and h.Health>0 then h.WalkSpeed=40 end
    end)
    ntf("Speed","40 - applied")
end,"sp100")
btn(tH,"Speed 55",function()
    ST.speedPreset=55
    pcall(function()
        local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h and not h.Seated and h.Health>0 then h.WalkSpeed=55 end
    end)
    ntf("Speed","55 - applied")
end,"sp250")
btn(tH,"Speed 70",function()
    ST.speedPreset=70
    pcall(function()
        local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h and not h.Seated and h.Health>0 then h.WalkSpeed=70 end
    end)
    ntf("Speed","70 - applied")
end,"sp500")
btn(tH,"Reset Speed",function()
    ST.speedPreset=0
    pcall(function()
        local ch=LP.Character
        if ch then
            local h=ch:FindFirstChildOfClass("Humanoid")
            if h then h.WalkSpeed=16 end
        end
    end)
    ntf("Speed","Reset 16")
end,"sprst")
sep(tH)
lbl(tH,">> JUMP")
btn(tH,"Jump 75",function()
    ST.jumpPreset=75
    pcall(function()
        local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h and not h.Seated and h.Health>0 then
            if h.UseJumpPower then h.JumpPower=75 else h.JumpHeight=math.max(5,math.floor(75*0.14+0.5)) end
        end
    end)
    ntf("Jump","75 - applied")
end,"jp100")
btn(tH,"Jump 100",function()
    ST.jumpPreset=100
    pcall(function()
        local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h and not h.Seated and h.Health>0 then
            if h.UseJumpPower then h.JumpPower=100 else h.JumpHeight=math.max(5,math.floor(100*0.14+0.5)) end
        end
    end)
    ntf("Jump","100 - applied")
end,"jp300")
sep(tH)
lbl(tH,">> VEHICLE SPAWN")
local carDropBtn=Instance.new("TextButton")
carDropBtn.Size=UDim2.new(1,-12,0,34)
carDropBtn.Position=UDim2.new(0,6,0,0)
carDropBtn.BackgroundColor3=TH.b
carDropBtn.BorderSizePixel=0
carDropBtn.Text="  Car: "..ST.selectedCar
carDropBtn.TextColor3=TH.t
carDropBtn.TextSize=12
carDropBtn.Font=Enum.Font.GothamMedium
carDropBtn.TextXAlignment=Enum.TextXAlignment.Left
carDropBtn.Parent=tH
mkCorner(carDropBtn,6)
mkStroke(carDropBtn,TH.a,1)
local carDropOpen=false
local carDropList=nil
carDropBtn.MouseButton1Click:Connect(function()
    carDropOpen=not carDropOpen
    if carDropOpen then
        if carDropList then carDropList:Destroy() end
        carDropList=Instance.new("ScrollingFrame")
        local bw=carDropBtn.AbsoluteSize.X
        if bw<40 then bw=300 end
        carDropList.Size=UDim2.fromOffset(bw,200)
        carDropList.BackgroundColor3=TH.s
        carDropList.BorderSizePixel=0
        carDropList.ScrollBarThickness=3
        carDropList.ScrollBarImageColor3=TH.a
        carDropList.ZIndex=110
        carDropList.Active=true
        carDropList.Parent=OVF
        carDropList.CanvasSize=UDim2.new(0,0,0,0)
        carDropList.AutomaticCanvasSize=Enum.AutomaticSize.Y
        carDropList.ScrollingDirection=Enum.ScrollingDirection.Y
        mkCorner(carDropList,6)
        mkStroke(carDropList,TH.a,1)
        mkPadding(carDropList,2,2,4,4)
        local abp=carDropBtn.AbsolutePosition
        local aop=OVF.AbsolutePosition
        carDropList.Position=UDim2.fromOffset(abp.X-aop.X,abp.Y-aop.Y+carDropBtn.AbsoluteSize.Y)
        local y=4
        for _,cn in ipairs(ST.carList) do
            local o=Instance.new("TextButton")
            o.Size=UDim2.new(1,-8,0,26)
            o.Position=UDim2.new(0,4,0,y)
            o.BackgroundColor3=TH.b
            o.BorderSizePixel=0
            o.Text="  "..cn
            o.TextColor3=TH.t
            o.TextXAlignment=Enum.TextXAlignment.Left
            o.TextSize=12
            o.Font=Enum.Font.Gotham
            o.ZIndex=111
            o.Parent=carDropList
            mkCorner(o,4)
            y=y+28
            o.MouseEnter:Connect(function() o.BackgroundColor3=TH.bh end)
            o.MouseLeave:Connect(function() o.BackgroundColor3=TH.b end)
            o.MouseButton1Click:Connect(function()
                ST.selectedCar=cn
                carDropBtn.Text="  Car: "..cn
                carDropOpen=false
                if carDropList then carDropList:Destroy() carDropList=nil end
                ntf("Axynth","Selected: "..cn)
            end)
        end
        carDropList.CanvasSize=UDim2.new(0,0,0,y+4)
    else
        if carDropList then carDropList:Destroy() carDropList=nil end
    end
end)
btn(tH,"Spawn Selected Car",function()
    ST.spawnCar(ST.selectedCar)
end,"spawncar")
sep(tH)
table.insert(allToggles,tog(tH,"Car Godmode",function() return ST.carGod end, ST.toggleCarGod, "cargod"))
table.insert(allToggles,tog(tH,"Infinite Fuel",function() return ST.infFuel end, ST.toggleInfFuel, "inffuel"))
table.insert(allToggles,tog(tH,"No Brake",function() return ST.noBrake end, ST.toggleNoBrake, "nobrake"))

-- ============ WORLD TAB ============
local tW=tF["world"]
lbl(tW,">> MONEY / ITEMS")
local moneyBtn=Instance.new("TextButton")
moneyBtn.Size=UDim2.new(1,-12,0,34)
moneyBtn.Position=UDim2.new(0,6,0,0)
moneyBtn.BackgroundColor3=TH.b
moneyBtn.BorderSizePixel=0
moneyBtn.Text="  Method: "..ST.selectedMoneyMethod
moneyBtn.TextColor3=TH.t
moneyBtn.TextSize=12
moneyBtn.Font=Enum.Font.GothamMedium
moneyBtn.TextXAlignment=Enum.TextXAlignment.Left
moneyBtn.Parent=tW
mkCorner(moneyBtn,6)
mkStroke(moneyBtn,TH.a,1)
local moneyOpen=false
local moneyList=nil
moneyBtn.MouseButton1Click:Connect(function()
    moneyOpen=not moneyOpen
    if moneyOpen then
        if moneyList then moneyList:Destroy() end
        moneyList=Instance.new("ScrollingFrame")
        local bw=moneyBtn.AbsoluteSize.X
        if bw<40 then bw=300 end
        moneyList.Size=UDim2.fromOffset(bw,140)
        moneyList.BackgroundColor3=TH.s
        moneyList.BorderSizePixel=0
        moneyList.ScrollBarThickness=3
        moneyList.ScrollBarImageColor3=TH.a
        moneyList.ZIndex=110
        moneyList.Active=true
        moneyList.Parent=OVF
        moneyList.CanvasSize=UDim2.new(0,0,0,0)
        moneyList.AutomaticCanvasSize=Enum.AutomaticSize.Y
        moneyList.ScrollingDirection=Enum.ScrollingDirection.Y
        mkCorner(moneyList,6)
        mkStroke(moneyList,TH.a,1)
        mkPadding(moneyList,2,2,4,4)
        local abp=moneyBtn.AbsolutePosition
        local aop=OVF.AbsolutePosition
        moneyList.Position=UDim2.fromOffset(abp.X-aop.X,abp.Y-aop.Y+moneyBtn.AbsoluteSize.Y)
        local y=4
        for _,mn in ipairs(ST.moneyMethods) do
            local o=Instance.new("TextButton")
            o.Size=UDim2.new(1,-8,0,26)
            o.Position=UDim2.new(0,4,0,y)
            o.BackgroundColor3=TH.b
            o.BorderSizePixel=0
            o.Text="  "..mn
            o.TextColor3=TH.t
            o.TextXAlignment=Enum.TextXAlignment.Left
            o.TextSize=12
            o.Font=Enum.Font.Gotham
            o.ZIndex=111
            o.Parent=moneyList
            mkCorner(o,4)
            y=y+28
            o.MouseEnter:Connect(function() o.BackgroundColor3=TH.bh end)
            o.MouseLeave:Connect(function() o.BackgroundColor3=TH.b end)
            o.MouseButton1Click:Connect(function()
                ST.selectedMoneyMethod=mn
                moneyBtn.Text="  Method: "..mn
                moneyOpen=false
                if moneyList then moneyList:Destroy() moneyList=nil end
                ntf("Axynth","Method: "..mn)
            end)
        end
        moneyList.CanvasSize=UDim2.new(0,0,0,y+4)
    else
        if moneyList then moneyList:Destroy() moneyList=nil end
    end
end)
local moneyAmt=Instance.new("TextBox")
moneyAmt.Size=UDim2.new(1,-12,0,30)
moneyAmt.Position=UDim2.new(0,6,0,0)
moneyAmt.BackgroundColor3=TH.b
moneyAmt.BorderSizePixel=0
moneyAmt.PlaceholderText="amount (e.g. 10000)"
moneyAmt.PlaceholderColor3=Color3.fromRGB(100,100,120)
moneyAmt.Text=""
moneyAmt.TextColor3=TH.t
moneyAmt.TextSize=12
moneyAmt.Font=Enum.Font.Gotham
moneyAmt.ClearTextOnFocus=false
moneyAmt.Parent=tW
mkCorner(moneyAmt,6)
mkStroke(moneyAmt,Color3.fromRGB(60,60,90),1)
btn(tW,"Spawn Money",function()
    local amt=tonumber(moneyAmt.Text) or 10000
    ST.spawnMoney(amt, ST.selectedMoneyMethod)
end,"spawnmoney")
sep(tW)
lbl(tW,">> ITEM SPAWN")
local itemBox=Instance.new("TextBox")
itemBox.Size=UDim2.new(1,-12,0,30)
itemBox.Position=UDim2.new(0,6,0,0)
itemBox.BackgroundColor3=TH.b
itemBox.BorderSizePixel=0
itemBox.PlaceholderText="item name (e.g. Medkit, Gold)"
itemBox.PlaceholderColor3=Color3.fromRGB(100,100,120)
itemBox.Text=""
itemBox.TextColor3=TH.t
itemBox.TextSize=12
itemBox.Font=Enum.Font.Gotham
itemBox.ClearTextOnFocus=false
itemBox.Parent=tW
mkCorner(itemBox,6)
mkStroke(itemBox,Color3.fromRGB(60,60,90),1)
local itemAmt=Instance.new("TextBox")
itemAmt.Size=UDim2.new(0,70,0,30)
itemAmt.Position=UDim2.new(1,-80,0,0)
itemAmt.BackgroundColor3=TH.b
itemAmt.BorderSizePixel=0
itemAmt.Text="1"
itemAmt.TextColor3=TH.t
itemAmt.TextSize=12
itemAmt.Font=Enum.Font.Gotham
itemAmt.Parent=tW
mkCorner(itemAmt,6)
mkStroke(itemAmt,Color3.fromRGB(60,60,90),1)
btn(tW,"Spawn Item",function()
    ST.spawnItem(itemBox.Text, tonumber(itemAmt.Text) or 1)
end,"spawnitem")
sep(tW)
btn(tW,"Open Remote Inspector", openRemoteInspector, "inspect")
btn(tW,"Dump All Remotes", function()
    local lines={}
    pcall(function()
        for _,parent in ipairs({RS,W}) do
            for _,d in pairs(parent:GetDescendants()) do
                if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
                    table.insert(lines,(d:IsA("RemoteFunction") and "RF " or "RE ")..d:GetFullName())
                end
            end
        end
    end)
    table.sort(lines)
    local msg=table.concat(lines,"\n")
    ntf("Remotes","#"..#lines.." remotes dumped -> clipboard",6)
    print("[Axynth REMOTES]\n"..msg)
    pcall(function() setclipboard(msg) end)
end,"dumprems")

-- ============ PLAYER TAB ============
local tPl=tF["plr"]
table.insert(allToggles,tog(tPl,"Godmode",function() return ST.godmodeLoop end,function(state)
    ST.godmodeLoop=state
    if state then
        pcall(function()
            local ch=LP.Character
            if ch then
                local hum=ch:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.MaxHealth=10000000
                    hum.Health=10000000
                end
            end
        end)
        ntf("Godmode","ON")
    else
        ntf("Godmode","OFF")
    end
end,"godloop"))
table.insert(allToggles,tog(tPl,"Noclip",function() return ST.noclip end,function(state)
    ST.noclip=state
    pcall(function()
        local r=findRemote("NoclipEvent")
        if r then
            grFire(r,{ST.noclip},"noclip")
            grFire(r,{LP,ST.noclip},"noclip")
        end
    end)
    ntf("Noclip",ST.noclip and "ON" or "OFF")
end,"noclip"))
table.insert(allToggles,tog(tPl,"Inf Jump",function() return ST.infJump end,function(state)
    ST.infJump=state
    ntf("InfJump",ST.infJump and "ON" or "OFF")
end,"infjump"))
table.insert(allToggles,tog(tPl,"Fly",function() return ST.fly end,function(state)
    ST.fly=state
    ntf("Fly",ST.fly and "ON" or "OFF")
end,"fly"))
table.insert(allToggles,tog(tPl,"ESP",function() return ST.esp end,function(state)
    ST.esp=state
    ntf("ESP",ST.esp and "ON" or "OFF")
end,"esp"))
table.insert(allToggles,tog(tPl,"Invisible",function() return ST.invisible end,function(state)
    ST.invisible=state
    ntf("Invisible",ST.invisible and "ON" or "OFF")
end,"invisible"))

-- Axynth Reborn Menu - PART 3 (final)
-- Paste after Part 2. Exploit tab, Settings tab, keybinds, init bypass (auto-on-load).

-- Keybind display helper
local function getKeyDisplay(key)
    if not key then return "NONE" end
    local s=tostring(key)
    s=s:gsub("Enum.KeyCode%.","")
    s=s:gsub("Enum.UserInputType%.MouseButton2","RMB")
    s=s:gsub("Enum.UserInputType%.MouseButton1","LMB")
    s=s:gsub("Enum.UserInputType%.MouseButton3","MMB")
    s=s:gsub("Enum.UserInputType%.","")
    return s
end
local function refreshKBBtns()
    for id,kb in pairs(kbBtns) do
        if kb and kb.Parent then
            kb.Text=getKeyDisplay(KB[id])
            kb.TextColor3=(KBMode[id]=="hold") and Color3.fromRGB(255,200,80) or TH.a
        end
    end
end

ntf=function(t,x,d)
    pcall(function()
        S:SetCore("SendNotification",{Title=t,Text=x,Duration=d or 3})
    end)
end

-- ============ EXPLOIT TAB ============
local tEx=tF["exploit"]
lbl(tEx,">> ANTI-BAN (AUTO ON LOAD)")
local bypassBtn=btn(tEx,"Reinstall Anticheat Bypass", function()
    pcall(function()
        local ok, mt = pcall(getrawmetatable, game)
        if ok then
            pcall(XS, mt, false)
            local oldNC = rawget(mt, "__namecall")
            local h = function(self, ...)
                local method = (type(XN)=="function") and XN() or ""
                local args = {...}
                if method == "FireServer" or method == "InvokeServer" then
                    if type(self) == "Instance" and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction") or self:IsA("UnreliableRemoteEvent")) then
                        local name = self.Name
                        if isBlocked(name) and not isWhitelisted(name) then
                            return nil
                        end
                    end
                end
                return oldNC(self, unpack(args))
            end
            if XC then h = XC(h) end
            pcall(function() rawset(mt, "__namecall", h) end)
            ntf("Axynth","Anticheat bypass reinstalled",4)
        end
    end)
end,"bypass")
lbl(tEx,"Bypass runs instantly on load. Blocks detection remotes from firing.")
sep(tEx)
lbl(tEx,">> REMOTE TOOLS")
btn(tEx,"Spy Test", function()
    local b1=ST._ncAny or 0
    local b2=ST._ncAll or 0
    pcall(function()
        local r=Instance.new("RemoteEvent")
        r.Name="AxProbe"
        r:FireServer("axprobe",math.floor(tick()))
    end)
    ntf("Spy","Probe: any "..b1.."->"..(ST._ncAny or 0).." | nc "..b2.."->"..(ST._ncAll or 0),8)
end,"spytest")
btn(tEx,"Open Remote Inspector", openRemoteInspector, "inspect")

-- ============ SETTINGS TAB ============
local tSe=tF["set"]
lbl(tSe,">> THEME")
btn(tSe,"Dark Purple",function()
    TH.p=Color3.fromRGB(18,18,32)
    TH.s=Color3.fromRGB(24,24,44)
    TH.b=Color3.fromRGB(35,35,60)
    TH.bh=Color3.fromRGB(55,55,85)
    TH.a=Color3.fromRGB(120,120,255)
    MF.BackgroundColor3=TH.p
end,"thpurple")
btn(tSe,"Dark Red",function()
    TH.p=Color3.fromRGB(28,12,12)
    TH.s=Color3.fromRGB(38,16,16)
    TH.b=Color3.fromRGB(55,25,25)
    TH.bh=Color3.fromRGB(75,35,35)
    TH.a=Color3.fromRGB(255,80,80)
    MF.BackgroundColor3=TH.p
end,"thred")
sep(tSe)
lbl(tSe,">> CONFIG")
btn(tSe,"Save Config",function()
    pcall(function()
        local cfg={kb={},kbm={}}
        for id,key in pairs(KB) do cfg.kb[id]=tostring(key) end
        for id,m in pairs(KBMode) do cfg.kbm[id]=m end
        writefile("AxynthConfig.json",game:GetService("HttpService"):JSONEncode(cfg))
        ntf("Config","Saved to AxynthConfig.json!")
    end)
end,"savecfg")
btn(tSe,"Load Config",function()
    pcall(function()
        if readfile then
            local raw=readfile("AxynthConfig.json")
            if raw then
                local cfg=game:GetService("HttpService"):JSONDecode(raw)
                if cfg.kb then
                    for id,str in pairs(cfg.kb) do
                        local kcn=str:match("Enum%.KeyCode%.(.+)")
                        if kcn and Enum.KeyCode[kcn] then KB[id]=Enum.KeyCode[kcn] end
                    end
                end
                if cfg.kbm then
                    for id,m in pairs(cfg.kbm) do KBMode[id]=m end
                end
                ntf("Config","Loaded!")
            end
        end
    end)
end,"loadcfg")

-- Input handling (keybinds + RightShift menu toggle)
U.InputBegan:Connect(function(inp,gpe)
    if gpe then return end
    if waitingForKey then
        local wid=waitingForKey
        if inp.KeyCode==Enum.KeyCode.Backspace or inp.KeyCode==Enum.KeyCode.Delete then
            KB[wid]=nil
            waitingForKey=nil
            ntf("Keybind","Keybind cleared!")
        else
            local key=inp.KeyCode~=Enum.KeyCode.Unknown and inp.KeyCode or inp.UserInputType
            KB[wid]=key
            waitingForKey=nil
            ntf("Keybind","Key assigned!")
        end
        refreshKBBtns()
        for _,t in pairs(allToggles) do if togUpdates[t] then togUpdates[t]() end end
        return
    end
    for id,key in pairs(KB) do
        if key and (inp.KeyCode==key or inp.UserInputType==key) then
            if KBMode[id]=="hold" then
                if not KBActive[id] then
                    KBActive[id]=true
                    if id=="fly" then ST.fly=true end
                    if id=="noclip" then ST.noclip=true end
                    if id=="esp" then ST.esp=true end
                    if id=="infjump" then ST.infJump=true end
                    if id=="godloop" then ST.godmodeLoop=true end
                    if id=="invisible" then ST.invisible=true end
                    if id=="clicktp" then ST.clickTP=true end
                    for _,t in pairs(allToggles) do if togUpdates[t] then togUpdates[t]() end end
                end
            else
                if id=="fly" then ST.fly=not ST.fly end
                if id=="noclip" then ST.noclip=not ST.noclip end
                if id=="esp" then ST.esp=not ST.esp end
                if id=="infjump" then ST.infJump=not ST.infJump end
                if id=="godloop" then ST.godmodeLoop=not ST.godmodeLoop end
                if id=="invisible" then ST.invisible=not ST.invisible end
                if id=="clicktp" then ST.clickTP=not ST.clickTP end
                for _,t in pairs(allToggles) do if togUpdates[t] then togUpdates[t]() end end
            end
        end
    end
    if inp.KeyCode==Enum.KeyCode.RightShift then
        ST.menuOpen=not ST.menuOpen
        if ST.menuOpen then
            MF.Visible=true
            MF.BackgroundTransparency=1
            MF.Size=UDim2.new(0,520,0,420)
            tw(MF,{BackgroundTransparency=0.02,Size=UDim2.new(0,520,0,480),Position=UDim2.new(0.5,-260,0.5,-240)},0.35)
        else
            tw(MF,{Position=UDim2.new(0.5,-260,0.5,-280),BackgroundTransparency=1,Size=UDim2.new(0,520,0,420)},0.25)
            wait(0.25)
            MF.Visible=false
        end
    end
end)

U.InputEnded:Connect(function(inp)
    for id,act in pairs(KBActive) do
        if act then
            local key=KB[id]
            if key and (inp.KeyCode==key or inp.UserInputType==key) then
                KBActive[id]=nil
                if id=="fly" then ST.fly=false end
                if id=="noclip" then ST.noclip=false end
                if id=="esp" then ST.esp=false end
                if id=="infjump" then ST.infJump=false end
                if id=="godloop" then ST.godmodeLoop=false end
                if id=="invisible" then ST.invisible=false end
                if id=="clicktp" then ST.clickTP=false end
                for _,t in pairs(allToggles) do if togUpdates[t] then togUpdates[t]() end end
            end
        end
    end
end)

-- ============ INIT: Anticheat bypass runs INSTANTLY on load (no keybind) ============
task.spawn(function()
    pcall(function()
        local ok, mt = pcall(getrawmetatable, game)
        if ok then
            pcall(XS, mt, false)
            local oldNC = rawget(mt, "__namecall")
            local h = function(self, ...)
                local method = (type(XN)=="function") and XN() or ""
                local args = {...}
                if method == "FireServer" or method == "InvokeServer" then
                    if type(self) == "Instance" and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction") or self:IsA("UnreliableRemoteEvent")) then
                        local name = self.Name
                        if isBlocked(name) and not isWhitelisted(name) then
                            return nil
                        end
                    end
                end
                return oldNC(self, unpack(args))
            end
            if XC then h = XC(h) end
            pcall(function() rawset(mt, "__namecall", h) end)
            ntf("Axynth","Anticheat bypass active",4)
        end
    end)
end)

task.delay(1,function()
    ntf("Axynth Reborn","Loaded! Press RightShift to open menu.",5)
    print("[Axynth][Reborn] Loaded in "..string.format("%.2f",tick()-_t0).."s")
end)
