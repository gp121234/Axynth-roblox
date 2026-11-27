-- Axynth Reborn Menu - PART 1
-- Based on message1.txt, significantly improved
-- Paste Part 1, then Part 2... into ONE file: menu.lua
-- Upload to gp121234/Axynth-roblox main branch, run main.lua in Xeno, press RightShift

print("[Axynth] Loading... build=fx98")
local _t0=tick()

-- Services (original style)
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

-- Xeno API resolver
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
    pcall(function() S:SetCore("SendNotification",{Title=t,Text=x,Duration=d or 3}) end)
end

-- Anti-ban keywords + whitelist (your spawn/money remotes whitelisted)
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

-- grFire: rate-limited FireServer/InvokeServer so spawns look legitimate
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

-- State table (all features)
local ST={
    menuOpen=false,
    fly=false, noclip=false, clickTP=false, esp=false, spectating=nil, selectedPlayer=nil,
    flySpeed=50, night=false, bright=false, noFog=false, invisible=false, espList={},
    spinner=false, autoClicker=false, infJump=false, savedCollide={}, flyBypass=true,
    godmodeLoop=false, spheresOn=false, speedHard=false, vehicleSpeedOn=false, maceTP=false,
    infStamina=false, magicBullet=false, weaponDmgOn=false, weaponDmg=30, weaponDmgMult=1,
    cursorTPPreview=nil, waypoints={}, botRecord=false, botPlay=false, botLoop=false,
    botFrames={}, botStart=0, arrayList=false, markerObj=nil, savedLighting=nil,
    savedGravity=196.2, spinnerSpeed=25, remoteSpyOn=false, remoteSpyPaused=false,
    remoteSpyLog={}, spySG=nil, aimEnabled=false, aimFOV=250, aimMaxDist=350,
    aimMode="silent", aimTargetPart="Head", aimTeamCheck=false, aimHoldKey=false,
    aimKeyHeld=false, aimFOVGui=nil, aimTarget=nil, showFOV=false, aimWallCheck=false,
    vehBoost=80, vehApplyT=0, spectateOverhead=false, ovhOff=Vector3.new(0,25,0),
    ovhYaw=0, ovhPitch=-1.4, ovhInit=false, speedPreset=0, jumpPreset=0,
    shotTracer=false, dmgPop=true, carGod=false, infFuel=false, noBrake=false,
    selectedCar="GT3-R", selectedMoneyMethod="ATM",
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
ST._ncAny=0 ST._ncAll=0 ST._ncBlk=0 ST._ncLog=0 ST._ncErr=0 ST._ncFF=0 ST._ncExp=0

-- Vehicle helpers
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

-- Spawn car (multiple patterns for server acceptance)
function ST.spawnCar(carName)
    carName=carName or ST.selectedCar
    local dealer=findRemote("Cars.CarDealer")
    local patterns = {
        {carName}, {LP, carName}, {"Spawn", carName}, {carName, LP}, {"buy", carName}, {"purchase", carName},
    }
    local fired=false
    if dealer then
        for _,args in ipairs(patterns) do
            pcall(function() if grFire(dealer, args, "spawncar") then fired=true end end)
        end
    end
    local garage=findRemote("Garage.Garage")
    if garage and not fired then
        for _,args in ipairs(patterns) do
            pcall(function() if grFire(garage, args, "spawncar") then fired=true end end)
        end
    end
    if fired then ntf("Axynth","Spawn car fired: "..carName,4)
    else ntf("Axynth","Spawn car: no remote accepted args",4) end
end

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
        {amount, "collect"}, {tostring(amount)}, {amount}, {LP, amount}, {amount, LP}, {"collect", amount},
    }
    local fired=false
    for _,args in ipairs(patterns) do
        pcall(function() if grFire(remote, args, "money") then fired=true end end)
    end
    if fired then ntf("Axynth","Money fired via "..method.." ("..amount..")",4)
    else ntf("Axynth","Money: no remote accepted args",4) end
end

function ST.spawnItem(itemName,amount)
    itemName=itemName or ""
    amount=amount or 1
    local remotes = {findRemote("Inventory.Inventory"), findRemote("Armory.RemoteEvent"), findRemote("SupermarketEvent.Triggered")}
    local patterns = {
        {"AddItem", itemName, amount}, {itemName, amount}, {LP, itemName, amount}, {itemName}, {"give", itemName},
    }
    local fired=false
    for _,remote in ipairs(remotes) do
        if remote then
            for _,args in ipairs(patterns) do
                pcall(function() if grFire(remote, args, "item") then fired=true end end)
            end
        end
    end
    if fired then ntf("Axynth","Item fired: "..itemName,4)
    else ntf("Axynth","Item: no remote accepted args",4) end
end

function ST.toggleCarGod(state)
    ST.carGod=state
    if state then
        ST._cargodConn=R.Stepped:Connect(function()
            local veh=getLocalVehicle()
            if veh then pcall(function()
                for _,d in pairs(veh:GetDescendants()) do
                    if d:IsA("BasePart") then pcall(function() d.Health=math.huge end) end
                    local n=string.lower(d.Name)
                    if string.find(n,"engine",1,true) or string.find(n,"fuel",1,true) then
                        pcall(function() d.Health=math.huge end) pcall(function() d.MaxHealth=math.huge end)
                    end
                end
            end) end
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
            if veh then pcall(function()
                for _,d in pairs(veh:GetDescendants()) do
                    local n=string.lower(d.Name)
                    if string.find(n,"fuel",1,true) or string.find(n,"engine",1,true) then
                        pcall(function() d.Fuel=100 end) pcall(function() d:SetAttribute("Fuel",100) end)
                        pcall(function() d.MaxFuel=100 end)
                    end
                end
            end) end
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
    if veh then pcall(function()
        for _,d in pairs(veh:GetDescendants()) do
            local n=string.lower(d.Name)
            if string.find(n,"brake",1,true) or string.find(n,"brakeforce",1,true) then
                if state then pcall(function() d.BrakeForce=0 end) pcall(function() d:SetAttribute("BrakeForce",0) end)
                else pcall(function() d:SetAttribute("AxBrakeBackup",d.BrakeForce) end) pcall(function() d.BrakeForce=d:GetAttribute("AxBrakeBackup") or 1000 end) end
            end
        end
    end) end
    ntf("Axynth",state and "No Brake ON" or "No Brake OFF",3)
end

-- Remote Inspector (capture real remote args)
local function openRemoteInspector()
    local screen=Instance.new("ScreenGui")
    screen.Name="AxInspector"
    screen.ResetOnSpawn=false
    pcall(function() local g=xnapi("gethui") if g then screen.Parent=g() end end)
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
        if #log>40 then log[1]:Destroy() table.remove(log,1) end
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
                    else str=str..t.." " end
                end
                addLine(str)
            end
            return oldNC(self,unpack(args))
        end
        local hc=XC and XC(obs) or obs
        pcall(function() pcall(XS,mt2,false) rawset(mt2,"__namecall",hc) pcall(XS,mt2,true) end)
    end

    btn.MouseButton1Click:Connect(function()
        local path=input.Text
        local rem=findRemote(path)
        if rem then addLine("FOUND: "..path.." ("..rem.ClassName..")") else addLine("NOT FOUND: "..path) end
    end)

    ntf("Axynth","Inspector opened. Do the action in-game to capture args.",6)
end

-- Axynth Reborn Menu - PART 2
-- Anti-ban hook system (from message1.txt, improved)
-- Paste after Part 1.

-- // ANTI-BAN SYSTEM v9 SAFE - single guarded namecall only
local hookLog={}
local _frameCount=0

local function axSpyHUD()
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

-- // Raycast magic bullet + remote blocking hook body
local hookBody=function(method,orig,self,...)
    local args = {...}
    ST._ncAny=(ST._ncAny or 0)+1
    if axSpyHUD then pcall(axSpyHUD) end
    if method=="" and typeof(self)=="Instance" then
        if self:IsA("Workspace") or self:IsA("BasePart") then method="Raycast"
        elseif self:IsA("RemoteEvent") or self:IsA("UnreliableRemoteEvent") then method="FireServer"
        elseif self:IsA("RemoteFunction") then method="InvokeServer" end
    end
    local ok, res = pcall(function()
        if method=="Raycast" and ST.magicBullet and not (type(XCHK)=="function" and XCHK() or false) then
            local rcp,dir,params=args[1],args[2],args[3]
            if typeof(rcp)=="Vector3" and typeof(dir)=="Vector3" and params~=nil then
                if not _G._mbParts or tick()-(_G._mbPartsT or 0)>0.5 then
                    _G._mbPartsT=tick()
                    local cp={}
                    for _,ch in pairs(P:GetPlayers()) do
                        if ch~=LP and ch.Character then
                            for _,p2 in pairs(ch.Character:GetDescendants()) do
                                if p2:IsA("BasePart") then table.insert(cp,p2) end
                            end
                        end
                    end
                    _G._mbParts=cp
                end
                local charParts=_G._mbParts
                if charParts and #charParts>0 then
                    local mbw=tick()
                    if (ST._mbHWin or 0)<mbw then ST._mbHWin=mbw+1 ST._mbHits=0 end
                    if (ST._mbHits or 0)>=8 then return orig(self,rcp,dir,params) end
                    ST._mbHits=(ST._mbHits or 0)+1
                    local newParams=params:Clone()
                    newParams.FilterType=Enum.RaycastFilterType.Include
                    newParams.FilterDescendantsInstances=charParts
                    return orig(self,rcp,dir,newParams)
                end
            end
        end
        if (method=="FireServer" or method=="InvokeServer") and typeof(self)=="Instance" and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction") or self:IsA("UnreliableRemoteEvent")) then
            ST._ncAll=(ST._ncAll or 0)+1
            if ST._forceFire then
                ST._ncFF=(ST._ncFF or 0)+1
                if axSpyHUD then pcall(axSpyHUD) end
                return "PASS"
            end
            pcall(function()
                local fn=self:GetFullName()
                local fl=string.lower(fn)
                if string.find(fl,"inventory",1,true) or string.find(fl,"armory",1,true) or string.find(fl,"supermarket",1,true) or string.find(fl,"jobcenter",1,true) or string.find(fl,"changejob",1,true) or string.find(fl,"changeteam",1,true) or string.find(fl,"weaponhit",1,true) or string.find(fl,"weaponfired",1,true) or string.find(fl,"damage",1,true) or string.find(fl,"hurt",1,true) or string.find(fl,"cardealer",1,true) or string.find(fl,"vehicle",1,true) or string.find(fl,"spawncar",1,true) or string.find(fl,"shop",1,true) or string.find(fl,"store",1,true) or string.find(fl,"garage",1,true) or string.find(fl,"dealership",1,true) or string.find(fl,"cars",1,true) or string.find(fl,"job",1,true) or string.find(fl,"career",1,true) then
                    local verb=""
                    for i=1,#args do
                        local a=args[i]
                        if typeof(a)=="string" and #a<=14 and not string.find(a," ",1,true) then verb=string.lower(a) break end
                    end
                    local arr=ST._learnLog and ST._learnLog[fn]
                    if not arr then
                        ST._learnLog=ST._learnLog or {}
                        arr={} ST._learnLog[fn]=arr
                    end
                    local copyargs={}
                    for i=1,#args do
                        local a=args[i]
                        if typeof(a)=="table" then
                            local c={} for k,v in pairs(a) do c[k]=v end copyargs[i]=c
                        else copyargs[i]=a end
                    end
                    if axSerStr and tick()-(ST._capSerT or 0)>0.3 then
                        ST._capSerT=tick()
                        local line=fn.." | "..axSerStr(copyargs)
                        if not ST._capLast or ST._capLast~=line then
                            ST._capLast=line
                            ST._capLines=ST._capLines or {}
                            table.insert(ST._capLines,1,string.sub(line,1,2000))
                            while #ST._capLines>40 do table.remove(ST._capLines) end
                        end
                    end
                    local fresh=true
                    for _,rec in ipairs(arr) do
                        if rec.sig==verb then
                            rec.t=tick()
                            rec.inst=self
                            rec.args=copyargs
                            rec.path=fn
                            fresh=false
                            break
                        end
                    end
                    if fresh then
                        table.insert(arr,1,{sig=verb,t=tick(),inst=self,args=copyargs,path=fn})
                        while #arr>6 do table.remove(arr) end
                        ST._lsForce=true
                    end
                    if axSaveLearn then pcall(axSaveLearn) end
                    if not ST._vehReplaying and (string.find(fl,"garage",1,true) or string.find(fl,"spawncar",1,true) or (string.find(fl,"cars.",1,true) and not string.find(fl,"cardealer",1,true))) then
                        local gtw=tick()
                        if (ST._glogW or 0)<gtw then
                            ST._glogW=gtw+4
                            pcall(function() ntf("GARAGE<-",string.sub(fn.." | "..axSerStr(copyargs),1,170),10) end)
                        end
                    end
                    if not ST._learnNtf and (string.find(fl,"inventory",1,true) or string.find(fl,"shop",1,true)) then
                        ST._learnNtf=true
                        ST._learnPending=true
                    end
                    if not ST._learnCT and (string.find(fl,"weaponhit",1,true) or string.find(fl,"weaponfired",1,true) or string.find(fl,"damage",1,true) or string.find(fl,"hurt",1,true)) then
                        ST._learnCT=true
                        ST._learnCPend=true
                    end
                    if not ST._learnVT and (string.find(fl,"cardealer",1,true) or string.find(fl,"spawncar",1,true)) then
                        ST._learnVT=true
                        ST._learnVPend=true
                    end
                end
            end)
            if ST.remoteSpyOn and not ST.remoteSpyPaused then
                local argsStr=""
                for i=1,math.min(#args,4) do
                    local v=args[i]
                    if typeof(v)=="Instance" then argsStr=argsStr..v.Name.." "
                    elseif typeof(v)=="Vector3" then argsStr=argsStr.."V3 "
                    elseif typeof(v)=="CFrame" then argsStr=argsStr.."CF "
                    elseif typeof(v)=="string" then argsStr=argsStr..string.sub(v,1,20).." "
                    else argsStr=argsStr..tostring(v).." "
                    end
                end
                if _G._spyAdd then _G._spyAdd(self.Name,argsStr,"F") ST._ncLog=(ST._ncLog or 0)+1 end
                if axSpyHUD then pcall(axSpyHUD) end
            end
            if isBlocked(self.Name) and not isWhitelisted(self.Name) then
                ST._ncBlk=(ST._ncBlk or 0)+1
                if axSpyHUD then pcall(axSpyHUD) end
                table.insert(hookLog,{time=tick(),remote=self.Name,blocked=true})
                return "BLOCK"
            end
            if ST.isUsingExploit and not isWhitelisted(self.Name) then
                ST._ncExp=(ST._ncExp or 0)+1
                if axSpyHUD then pcall(axSpyHUD) end
                task.delay(randomDelay(),function()
                    pcall(function() orig(self,unpack(args)) end)
                end)
                return "BLOCK"
            end
        end
        return "PASS"
    end)
    if not ok then ST._ncErr=(ST._ncErr or 0)+1 if not ST._ncErrP then ST._ncErrP=true pcall(function() print("[Axynth][NC] hook error: "..tostring(res)) end) end if axSpyHUD then pcall(axSpyHUD) end return orig(self,unpack(args)) end
    if res=="BLOCK" then return nil end
    if res=="PASS" then return orig(self,unpack(args)) end
    return res
end

local hookFn=function(self,...)
    if (ST._n1c or 0)<4 then
        ST._n1c=(ST._n1c or 0)+1
        local a1=select(1,...)
        local t1=typeof(a1)
        local v1=(t1=="string") and (":"..string.sub(a1,1,20)) or ""
        ST._probe1=(ST._probe1 or "")..(((ST._n1c>1) and "," or "")..t1..v1)
    end
    return hookBody((type(XN)=="function") and XN() or "", oldNC, self, ...)
end

-- // Hook installation with fallback paths (from message1.txt)
local path4FS=false
local hkOk,hkErr=pcall(function()
    local oldNC
    task.defer(function()
    pcall(function()
        local extra={}
        for _,n in ipairs({"getscripts","getrunningscripts","getloadedmodules","getscriptbytecode","getscriptclosure","getscriptfunction","getscripthash","setscriptbytecode","saveinstance","require","getinstances","getconnections","getrawmetatable","setreadonly","hookmetamethod","getnamecallmethod","hookfunction","writefile","readfile","makefolder","listfiles","getcustomasset","decompile","islclosure","iscclosure","checkcaller","getgc","getreg","getsenv","getcallbackvalue","gethiddenproperty","sethiddenproperty","queue_on_teleport","request","gethui","setclipboard","identifyexecutor","firesignal"}) do
            extra[#extra+1]=n.."="..type(xnapi(n))
        end
        ST._probe="T2["..string.sub(table.concat(extra,","),1,1000).."]"
        local fgs=xnapi("getscripts")
        local okL,L=pcall(fgs)
        if not (okL and type(L)=="table") then
            ST._probe=ST._probe.."|L="..((okL and type(L)) or string.sub(tostring(L),1,40))
            return
        end
        ST._probe=ST._probe.."|n="..#L
        local nkw={"inventory","shop","market","store","buy","sell","spawn","give","item","weapon","drug","atm","bank","car","vehicle","job","crate","drop","tool","box"}
        local tC=tick()
        local score={}
        local pool={}
        local phits={}
        local clis={}
        local paths={}
        local skipped=0
        for i=1,#L do
            if i%80==0 then task.wait() end
            local sc=L[i]
            local okp,fnm=pcall(function() return sc:GetFullName() end)
            fnm=okp and fnm or "?"
            paths[i]=fnm
            if string.sub(fnm,1,16)=="MaterialService." then
                skipped=skipped+1
            else
                local fl=tostring(sc.Name):lower()
                local pl=tostring(sc.Parent and sc.Parent.Name):lower()
                local sc2=0
                local nameHit=false
                for _,k in ipairs(nkw) do
                    if fl:find(k,1,true) then
                        sc2=sc2+3
                        nameHit=true
                        break
                    end
                end
                local pHit=false
                for _,k in ipairs(nkw) do
                    if pl:find(k,1,true) then
                        sc2=sc2+2
                        pHit=true
                        break
                    end
                end
                if fl:find("shop",1,true) or fl:find("invent",1,true) or fl:find("spawn",1,true) or fl:find("give",1,true) then
                    sc2=sc2+2
                end
                local okA,anc=pcall(function()
                    local a2=sc:FindFirstAncestorOfClass("PlayerScripts")
                    if not a2 then a2=sc:FindFirstAncestorOfClass("PlayerGui") end
                    return a2
                end)
                if okA and anc then
                    sc2=sc2+2
                    clis[#clis+1]=i
                end
                score[i]=sc2
                if pHit then phits[#phits+1]=i end
                if nameHit or pHit or sc2>=2 then pool[#pool+1]=i end
            end
        end
        ST._probe=ST._probe..string.format("|tp=%.1f pool=%d ms=%d cli=%d",tick()-tC,#pool,skipped,#clis)
        local tR=tick()
        local gi=xnapi("getinstances")
        if type(gi)=="function" then
            local okR,insts=pcall(gi)
            if okR and type(insts)=="table" then
                local rems={}
                local plN=0
                local msN=0
                local cjN=0
                local hdN=0
                local ii2=0
                for _,inst in pairs(insts) do
                    ii2=ii2+1
                    if ii2%250==0 then task.wait() end
                    local cn=inst.ClassName
                    if cn=="RemoteEvent" or cn=="RemoteFunction" or cn=="UnreliableRemoteEvent" then
                        local ok2r,fnm=pcall(function() return inst:GetFullName() end)
                        fnm=ok2r and fnm or "?"
                        if string.sub(fnm,1,16)=="MaterialService." then
                            msN=msN+1
                        elseif string.sub(fnm,1,8)=="Players." then
                            plN=plN+1
                        elseif fnm:find(".Cars.Cars.",1,true) then
                            cjN=cjN+1
                        elseif fnm:find("HDAdminHDClient.Signals.",1,true) then
                            hdN=hdN+1
                        else
                            if string.sub(fnm,1,18)=="ReplicatedStorage." then
                                fnm=string.sub(fnm,19)
                            end
                            rems[#rems+1]=string.sub(fnm,1,74)
                        end
                    end
                end
                table.sort(rems)
                local rkw={"shop","invent","spawn","super","weapon","team","job","sell","buy","market","store","drug","food","give","drop","crate","item","garage","mafia","armory","claim","fuel","vehicle","atm","bank"}
                local kwr={}
                for _,e in ipairs(rems) do
                    local le=e:lower()
                    local hit=false
                    for _,k in ipairs(rkw) do
                        if le:find(k,1,true) then
                            hit=true
                            break
                        end
                    end
                    if hit then
                        kwr[#kwr+1]=e
                    end
                end
                ST._probe=ST._probe..string.format("|tr=%.1f rems=%d(ms%d,pl%d,cj%d,hd%d):",tick()-tR,#rems+msN+plN+cjN+hdN,msN,plN,cjN,hdN).."K:"..string.sub(table.concat(kwr,";"),1,750)
            else
                ST._probe=ST._probe.."|rems="..((okR and type(insts)) or "e")
            end
        end
        -- ... (hook installation continues in Part 3 with p0/p1/pHI fallbacks)
        ST._probe=ST._probe.."|hook-phase1-done"
    end)
    end)
    
    -- p0: debug.getrawmetatable/rawset __namecall
    local p0ok,p0err=pcall(function()
        ST._probe=(ST._probe or "").."|dbg=nogm"
        local cands={}
        local function addc(nm,v) if type(v)=="function" then cands[#cands+1]={nm,v} end end
        if type(debug)=="table" then
            addc("dgm",debug.getmetatable)
            addc("dgrm",debug.getrawmetatable)
        end
        local okg,g=pcall(getgenv)
        if okg and type(g)=="table" then
            addc("g.grm",g.getrawmetatable)
            if type(g.debug)=="table" then addc("g.dbg.gm",g.debug.getmetatable) end
            local ksg={}
            for k in pairs(g) do if type(k)=="string" then ksg[#ksg+1]=k end end
            table.sort(ksg)
            ST._probe=ST._probe.."|genv=full"
        end
        local XT=xnapi("Xeno") or xnapi("xeno")
        if type(XT)=="table" then
            if type(XT.debug)=="table" then addc("X.dbg.gm",XT.debug.getmetatable) end
            addc("X.grm",XT.getrawmetatable)
            local ksk={}
            for k in pairs(XT) do ksk[#ksk+1]=tostring(k) end
            table.sort(ksk)
            ST._probe=ST._probe.."|X=full"
        end
        addc("xn.grm",xnapi("getrawmetatable"))
        ST._probe=ST._probe.."|cand="..#cands
        local mt=nil
        local usedC="none"
        for _,cd in ipairs(cands) do
            local okM,mT=pcall(cd[2],game)
            ST._probe=ST._probe..","..cd[1].."="..((okM and type(mT)) or "err")
            if okM and type(mT)=="table" and type(rawget(mT,"__namecall"))=="function" then
                mt=mT
                usedC=cd[1]
                break
            end
        end
        if not mt then
            local okr,reg=pcall(getreg)
            local rdesc=(not okr) and "err" or type(reg)
            if okr and type(reg)=="table" then
                local found=nil
                local cnt=0
                for _,v in pairs(reg) do
                    cnt=cnt+1
                    if type(v)=="table" and type(rawget(v,"__namecall"))=="function" then
                        found=v
                        break
                    end
                    if cnt>=40000 then break end
                end
                if found then
                    mt=found
                    usedC="reg"
                end
                rdesc=rdesc.."/"..cnt..(mt and "+NC" or "")
            end
            ST._probe=ST._probe.."|reg="..rdesc
        end
        if not mt then error("no-mt",0) end
        ST._probe=ST._probe.."|USE:"..usedC
        if type(XS)=="function" then pcall(XS,mt,false) end
        local old=rawget(mt,"__namecall")
        local h=hookFn
        if type(XC)=="function" then h=XC(hookFn) end
        local okW,errW=pcall(function() rawset(mt,"__namecall",h) end)
        if not okW then error("write:"..string.sub(tostring(errW),1,70),0) end
        oldNC=old
        local v0=ST._ncAny or 0
        local ferr=nil
        local okF=pcall(function()
            local r=Instance.new("RemoteEvent") r.Name="AxMtProbe"
            r:FireServer("mtprobe")
        end)
        if not okF then ferr="fire-error" end
        if (ST._ncAny or 0)>v0 and ferr==nil then
            ST._probe=ST._probe.."|HIT"
            return
        end
        pcall(function() rawset(mt,"__namecall",old) end)
        if type(XS)=="function" then pcall(XS,mt,true) end
        error("no-hit nc="..tostring(ST._ncAny or 0).."/"..v0.." ferr="..tostring(ferr),0)
    end)
    if not p0ok then
        ST._probe=(ST._probe or "?").."|P0ERR:"..string.sub(tostring(p0err),1,110)
    end
    local p1ok,p1err=false,"skipped"
    if not p0ok then
    p1ok,p1err=pcall(function()
        if type(XM)~="function" then error("hookmetamethod is "..type(XM),0) end
        local h=hookFn
        if type(XC)=="function" then h=XC(hookFn) end
        local r=XM(game,"__namecall",h)
        if type(r)~="function" then error("hookmetamethod returned "..type(r),0) end
        oldNC=r
    end)
    end
    if not p0ok and not p1ok then
        p1err="p0["..string.sub(tostring(p0err),1,44).."] p1["..string.sub(tostring(p1err),1,54).."]"
    end
    if p0ok then
        HOOK_PATH="debug-mt rawset __namecall"
    elseif p1ok then
        HOOK_PATH=(type(XC)=="function") and "hookmetamethod+cclosure" or "hookmetamethod+lclosure"
    else
        -- pHI: hookinstance fallback (from message1.txt)
        local pHIok,pHIerr=false,"dead(inst-swap,no-cb)"
        local pHIdone=true
        local _skipHI=true
        if not _skipHI then
        task.spawn(function()
            pHIok,pHIerr=pcall(function()
                local HI=xnapi("hookinstance") or xnapi("hook_instance")
                if type(HI)~="function" then error("hookinstance is "..type(HI),0) end
                ST._hiShape=nil
                local dA=Instance.new("RemoteEvent")
                local origA=dA.FireServer
                if type(origA)~="function" then error("FireServer is "..type(origA),0) end
                local function mkCb(method,orig)
                    local w=function(self,...)
                        if ST._hiShape==nil then
                            local a2=select(1,...)
                            ST._hiShape=typeof(self).."/"..typeof(a2)
                        end
                        return hookBody(method,orig,self,...)
                    end
                    if type(XC)=="function" then
                        local o,r=pcall(XC,w)
                        if o and type(r)=="function" then return r end
                    end
                    return w
                end
                local cbA=mkCb("FireServer",origA)
                local tries={}
                local hookedF={}
                local function run(tag,...)
                    local okR,ret=pcall(HI,...)
                    if not okR then
                        tries[#tries+1]=tag.."!:"..string.sub(tostring(ret),1,220)
                        return false
                    end
                    ST._hiShape=nil
                    local ferr=nil
                    local okF,errF=pcall(function() dA:FireServer("axprobe") end)
                    if not okF then ferr=tostring(errF) end
                    if ST._hiShape~=nil then
                        if ferr==nil then
                            tries[#tries+1]=tag.." OK shape="..tostring(ST._hiShape)
                            return true
                        end
                        tries[#tries+1]=tag.." hit+ERR shape="..tostring(ST._hiShape).." e="..string.sub(ferr,1,40)
                        return false
                    end
                    tries[#tries+1]=tag..": ret="..type(ret)..",no-hit"
                    return false
                end
                local winForm=nil
                if run("A2",dA,cbA) then winForm="A2" end
                if not winForm and run("B3",dA,"FireServer",cbA) then winForm="B3" end
                if not winForm and run("Cfn",origA,cbA) then
                    winForm="Cfn"
                    hookedF[origA]=true
                end
                if not winForm and run("Dtb",dA,{cbA}) then winForm="Dtb" end
                if not winForm then
                    local addrT=nil
                    local gi=xnapi("getinstanceaddress")
                    if type(gi)=="function" then
                        local oT,rT=pcall(gi,dA)
                        if oT then addrT=rT end
                    end
                    tries[#tries+1]="addr="..type(addrT)
                    if addrT~=nil and run("Ead",dA,addrT) then winForm="Ead" end
                    if not winForm and run("E0",dA,0) then winForm="E0" end
                    if not winForm and run("Enl",dA,nil) then winForm="Enl" end
                    if not winForm then
                        local giF=xnapi("getinstancefunctions")
                        if type(giF)=="function" then
                            local oF,rF=pcall(giF,dA)
                            if not oF then
                                tries[#tries+1]="iFnE="..string.sub(tostring(rF),1,90)
                            elseif type(rF)=="table" then
                                local ks,n2={},0
                                for k,v in pairs(rF) do
                                    n2=n2+1 ks[#ks+1]=tostring(k)..":"..type(v)
                                    if n2>=8 then break end
                                end
                                tries[#tries+1]="iFn="..string.sub(table.concat(ks,","),1,160)
                            else
                                tries[#tries+1]="iFn="..type(rF)
                            end
                        end
                        if run("Fin",dA,Instance.new("RemoteEvent")) then winForm="Fin" end
                        if not winForm then
                            local oL,rL=pcall(function() return HI(dA,cbA) end)
                            if oL then
                                ST._hiShape=nil
                                pcall(function() dA:FireServer("axprobe") end)
                                tries[#tries+1]="LitA2:ret="..type(rL)..((ST._hiShape~=nil) and ",HIT" or ",no-hit")
                            else
                                tries[#tries+1]="LitA2!:"..string.sub(tostring(rL),1,220)
                            end
                        end
                    end
                end
                if not winForm then error("f2:"..table.concat(tries," | "),0) end
                if string.sub(tostring(ST._hiShape),1,8)~="Instance" then
                    error("f2:shape="..tostring(ST._hiShape).." "..table.concat(tries," | "),0)
                end
                local function apply(tag,target,method,fn,cb)
                    local okH=false
                    if tag=="A2" then okH=pcall(HI,target,cb)
                    elseif tag=="B3" then okH=pcall(HI,target,method,cb)
                    elseif tag=="Cfn" then
                        if hookedF[fn] then return true end
                        hookedF[fn]=true
                        okH=pcall(HI,fn,cb)
                    elseif tag=="Dtb" then okH=pcall(HI,target,{cb})
                    elseif tag=="F3" then okH=pcall(HI,target,Instance.new("RemoteEvent"),cb)
                    elseif tag=="Fs2" then okH=pcall(HI,target,target,cb)
                    elseif tag=="Fg" then okH=pcall(HI,target,game,cb)
                    elseif tag=="Fp" then okH=pcall(HI,target,LP,cb)
                    elseif tag=="Fsw" then okH=pcall(HI,game,target,cb)
                    end
                    return okH
                end
                local dB=Instance.new("RemoteEvent")
                local origB=dB.FireServer
                local cbB=mkCb("FireServer",origB)
                apply(winForm,dB,"FireServer",origB,cbB)
                local v1=ST._ncAny or 0
                pcall(function() dB:FireServer("axprobe") end)
                if (ST._ncAny or 0)>v1 then
                    local parts={winForm..":FireServer"}
                    local dF=Instance.new("RemoteFunction")
                    local origF=dF.InvokeServer
                    if type(origF)=="function" then
                        local cbF=mkCb("InvokeServer",origF)
                        if apply(winForm,dF,"InvokeServer",origF,cbF) then parts[#parts+1]="InvokeServer" end
                    end
                    local dU=Instance.new("UnreliableRemoteEvent")
                    local origU=dU.FireServer
                    if type(origU)=="function" then
                        local cbU=mkCb("FireServer",origU)
                        if apply(winForm,dU,"FireServer",origU,cbU) then parts[#parts+1]="UnreliableRE" end
                    end
                    HOOK_PATH="hookinstance["..table.concat(parts,",").."]"
                    return
                end
                local got=xnapi("getinstances")
                local n=0
                if type(got)=="function" then
                    local okL,insts=pcall(got)
                    if okL and type(insts)=="table" then
                        for _,inst in ipairs(insts) do
                            if n>=600 then break end
                            if typeof(inst)=="Instance" then
                                local cn=inst.ClassName
                                if cn=="RemoteEvent" or cn=="UnreliableRemoteEvent" or cn=="RemoteFunction" then
                                    local m=(cn=="RemoteFunction") and "InvokeServer" or "FireServer"
                                    local fn=inst[m]
                                    if type(fn)=="function" then
                                        local cb=mkCb(m,fn)
                                        if apply(winForm,inst,m,fn,cb) then n=n+1 end
                                    end
                                end
                            end
                        end
                    end
                end
                if n>0 then
                    HOOK_PATH="hookinstance[instance x"..n.."]"
                    return
                end
                error("f2:"..table.concat(tries," | ").."; class=no inst=0",0)
            end)
            pHIdone=true
        end)
        end
        for i=1,30 do
            if pHIdone then break end
            task.wait(0.1)
        end
        if pHIok then
            if type(HOOK_PATH)~="string" then HOOK_PATH="hookinstance" end
        else
        if _skipHI then error("pHI["..pHIerr.."] path4:dead(hookfunction-noop)",0) end
        local p2ok,p2err=pcall(function()
            if type(XG)~="function" then error("getrawmetatable is "..type(XG),0) end
            local mt=XG(game)
            if type(mt)~="table" then error("getrawmetatable(game) is "..type(mt),0) end
            if type(XS)=="function" then pcall(XS,mt,false) end
            oldNC=mt.__namecall
            if type(oldNC)~="function" then error("__namecall is "..type(oldNC),0) end
            local h=hookFn
            if type(XC)=="function" then h=XC(hookFn) end
            mt.__namecall=h
            if type(XS)=="function" then pcall(XS,mt,true) end
        end)
        if p2ok then
            HOOK_PATH="rawmetatable (after p1: "..string.sub(tostring(p1err),1,48)..")"
        else
            local p3ok,p3err=pcall(function()
                local mt=getmetatable(game)
                if type(mt)~="table" then error("getmetatable(game) is "..type(mt),0) end
                local ro=type(XS)=="function"
                if ro then local o=pcall(XS,mt,false) if not o then ro=false end end
                oldNC=mt.__namecall
                if type(oldNC)~="function" then error("__namecall is "..type(oldNC),0) end
                local h=hookFn
                if type(XC)=="function" then h=XC(hookFn) end
                mt.__namecall=h
                if ro then pcall(XS,mt,true) end
            end)
            if p3ok then
                HOOK_PATH="getmetatable (after p2: "..string.sub(tostring(p2err),1,48)..")"
            else
                if type(XHF)~="function" then error("path3 failed ("..string.sub(tostring(p3err),1,48).."); hookfunction is "..type(XHF),0) end
                local done,errs={},{}
                local function tryM(mname,cls)
                    local fn
                    if cls=="Workspace" then fn=workspace.Raycast
                    else
                        local inst0=Instance.new(cls)
                        fn=inst0[mname]
                    end
                    if type(fn)~="function" then error(mname.." is "..type(fn),0) end
                    local box={orig=fn,probing=false,hit=false}
                    local wrapper=function(self,...)
                        if box.probing then box.hit=true end
                        return hookBody(mname,box.orig,self,...)
                    end
                    local cands={}
                    if type(XC)=="function" then
                        local okc,rc=pcall(XC,wrapper)
                        if okc and type(rc)=="function" then cands[#cands+1]={rc,"cc"} end
                    end
                    cands[#cands+1]={wrapper,"lc"}
                    local hooked=false
                    local herrs={}
                    for _,cd in ipairs(cands) do
                        local hw,hwtag=cd[1],cd[2]
                        local okh,ret=pcall(XHF,fn,hw)
                        if not okh then
                            herrs[#herrs+1]=hwtag..":"..string.sub(tostring(ret),1,45)
                        else
                            if type(ret)=="function" and ret~=hw and ret~=wrapper then box.orig=ret end
                            if box.orig==hw or box.orig==wrapper then
                                herrs[#herrs+1]=hwtag..":recursive"
                            else
                                box.probing=true
                                box.hit=false
                                local probeDone=false
                                task.spawn(function()
                                    pcall(function()
                                        local pr=(cls=="Workspace") and workspace or Instance.new(cls)
                                        pr[mname](pr,"selftest")
                                    end)
                                    probeDone=true
                                end)
                                for i=1,7 do
                                    if box.hit or probeDone then break end
                                    task.wait(0.1)
                                end
                                box.probing=false
                                if box.hit then
                                    hooked=true
                                    break
                                end
                                herrs[#herrs+1]=hwtag..":no-hit"
                            end
                        end
                    end
                    if not hooked then
                        error(mname..": closure did not run ("..table.concat(herrs,",")..")",0)
                    end
                    done[#done+1]=cls..":"..mname
                    if cls=="RemoteEvent" and mname=="FireServer" then path4FS=true end
                end
                local tgt={{"FireServer","RemoteEvent"},{"FireServer","UnreliableRemoteEvent"},{"Raycast","Workspace"},{"InvokeServer","RemoteFunction"}}
                for _,t in ipairs(tgt) do
                    local ok,e,done=false,"timeout",false
                    task.spawn(function()
                        ok,e=pcall(tryM,t[1],t[2])
                        done=true
                    end)
                    for i=1,25 do
                        if done then break end
                        task.wait(0.1)
                    end
                    if not ok then errs[#errs+1]=t[2]..":"..string.sub(tostring(e),1,60) end
                end
                if #done==0 then error("pHI["..string.sub(tostring(pHIerr),1,700).."] path4: "..table.concat(errs,"; "),0) end
                HOOK_PATH="hookfunction["..table.concat(done,",").."]"..((#errs>0) and (" partial: "..table.concat(errs,"; ")) or "")
            end
        end
        end
    end
end)

if hkOk then
    HOOK_OK=true
    local pth=tostring(HOOK_PATH)
    local skipFS=(string.find(pth,"hookfunction",1,true) and not path4FS) or string.find(pth,"[instance",1,true)
    if skipFS then
        pcall(function() print("[Axynth][Hook] OK via "..pth.." (install probes passed)") end)
    else
        local vB=ST._ncAny or 0
        task.spawn(function()
            pcall(function()
                local r=Instance.new("RemoteEvent") r.Name="AxSelfTest"
                r:FireServer("selftest")
            end)
        end)
        for i=1,10 do
            if (ST._ncAny or 0)>vB then break end
            task.wait(0.1)
        end
        if (ST._ncAny or 0)>vB then
            pcall(function() print("[Axynth][Hook] namecall OK via "..pth.." (self-test passed)") end)
        else
            HOOK_OK=false HOOK_ERR="installed via "..pth.." but closure never runs (no-op hook)"
            pcall(function() print("[Axynth][Hook] "..HOOK_ERR) end)
        end
    end
else
    HOOK_OK=false HOOK_ERR=tostring(hkErr)
    pcall(function() print("[Axynth][Hook] namecall FAILED: "..HOOK_ERR) end)
end

print("[Axynth] Anti-Ban v9 SAFE | Whitelist: "..(function() local c=0 for _ in pairs(whitelistRemotes) do c=c+1 end return c end)().." | Keywords: "..#blockedKeywords.." | Hooks: "..(HOOK_OK and 1 or 0)..(HOOK_PATH and (" via "..HOOK_PATH) or ""))

-- Axynth Reborn Menu - PART 3 (final)
-- Paste after Part 2. UI, tabs, features, keybinds, init bypass (auto-on-load).

-- Utility functions referenced by hook system
local function randomDelay()
    return math.random(100,400)/1000
end
ST.isUsingExploit = false

local function axSerStr(a)
    local ok2,r=pcall(function()
        return Http:JSONEncode(axEnc(a))
    end)
    if ok2 and type(r)=="string" then return r end
    return ""
end

local function axEnc(v,d)
    d=d or 0
    if d>7 then return nil end
    local t=typeof(v)
    if t=="string" then return v end
    if t=="boolean" then return v end
    if t=="number" then
        if v~=v or v==math.huge or v==-math.huge then return 0 end
        return v
    end
    if t=="Instance" then return {__t="i",p=v:GetFullName()} end
    if t=="Vector3" then return {__t="v",x=v.X,y=v.Y,z=v.Z} end
    if t=="CFrame" then return {__t="c",c={v:GetComponents()}} end
    if t=="EnumItem" then return {__t="e",s=tostring(v)} end
    if t=="table" then
        local n=#v
        local seq=false
        if n>0 then
            seq=true
            local cnt=0
            for k in pairs(v) do
                cnt=cnt+1
                if type(k)~="number" or k<1 or k%1~=0 then seq=false break end
            end
            if cnt~=n then seq=false end
        end
        if seq then
            local o={}
            for i=1,n do o[i]=axEnc(v[i],d+1) end
            return o
        end
        local o={}
        for k,val in pairs(v) do
            local e=axEnc(val,d+1)
            if e~=nil then o[tostring(k)]=e end
        end
        return o
    end
    return nil
end

local function axResolvePath(p)
    if type(p)~="string" then return nil end
    local cur=game
    for part in string.gmatch(p,"[^%.]+") do
        if not cur then return nil end
        cur=cur:FindFirstChild(part)
    end
    return cur
end

local function axSaveLearn()
    pcall(function()
        if not ST._lsForce and tick()-(ST._lsT or 0)<5 then return end
        ST._lsForce=false
        ST._lsT=tick()
        local out={}
        local lg=ST._learnLog
        if lg then
            for path,arr in pairs(lg) do
                if #out>=25 then break end
                local rec=arr and arr[1]
                if rec and rec.args then
                    table.insert(out,{p=path,s=rec.sig or "",a=axEnc(rec.args)})
                end
            end
        end
        writefile("axynth_learn.json",Http:JSONEncode(out))
        if ST._capLines and #ST._capLines>0 then
            pcall(function() writefile("axynth_capture.txt",table.concat(ST._capLines,"\n")) end)
        end
    end)
end

local function axLoadLearn()
    pcall(function()
        if not isfile("axynth_learn.json") then return end
        local raw=readfile("axynth_learn.json")
        if type(raw)~="string" or raw=="" then return end
        local data=Http:JSONDecode(raw)
        if type(data)~="table" then return end
        local function dec(v,d)
            d=d or 0
            if d>7 then return v end
            if type(v)~="table" then return v end
            local tg=v.__t
            if tg=="i" then return axResolvePath(v.p) or v.p end
            if tg=="v" then return Vector3.new(v.x or 0,v.y or 0,v.z or 0) end
            if tg=="c" then
                local ok2,cf=pcall(function() return CFrame.new(unpack(v.c)) end)
                if ok2 then return cf end
                return v
            end
            if tg=="e" then
                local cls,it=tostring(v.s or ""):match("^Enum%.([^.]+)%.(.+)$")
                if cls and Enum[cls] and Enum[cls][it] then return Enum[cls][it] end
                return v.s
            end
            local o={}
            for k,val in pairs(v) do o[k]=dec(val,d+1) end
            return o
        end
        ST._learnLog=ST._learnLog or {}
        for _,e in ipairs(data) do
            if type(e)=="table" and type(e.p)=="string" and type(e.a)=="table" then
                local args=dec(e.a)
                if type(args)=="table" then
                    local arr=ST._learnLog[e.p] or {}
                    table.insert(arr,1,{sig=e.s or "",t=tick(),inst=axResolvePath(e.p),path=e.p,args=args})
                    while #arr>6 do table.remove(arr) end
                    ST._learnLog[e.p]=arr
                end
            end
        end
    end)
end
pcall(axLoadLearn)

-- // UI helpers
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
        local okE,eE=pcall(fn, newState)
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

-- // Main ScreenGui + Frame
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

-- // ESP Config
local CFG = {ESPColor=Color3.fromRGB(255,0,0),ESPOutlineColor=Color3.new(1,1,1),ESPFillAlpha=0.5,ESPOutlineEnabled=true,ESPFillEnabled=true,ESPShowName=true,ESPShowHealth=true,ESPShowDistance=true,ESPShowTracer=false,ESPTracerColor=Color3.fromRGB(255,0,0),ESPTextColor=Color3.new(1,1,1),ESPThickness=2,ESP2D=false,ESPMaxDist=5000}

-- // HOME TAB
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

-- // WORLD TAB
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

-- // PLAYER TAB
local tPl=tF["plr"]
table.insert(allToggles,tog(tPl,"Godmode",function() return ST.godmodeLoop end,function(state)
    ST.godmodeLoop=state
    if state then
        pcall(function()
            local ch=LP.Character
            if ch then
                local hum=ch:FindFirstChildOfClass("Humanoid")
                if hum then hum.MaxHealth=10000000 hum.Health=10000000 end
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
        if r then grFire(r,{ST.noclip},"noclip") grFire(r,{LP,ST.noclip},"noclip") end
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

-- // EXPLOIT TAB
local tEx=tF["exploit"]
lbl(tEx,">> ANTI-BAN (AUTO ON LOAD)")
btn(tEx,"Reinstall Anticheat Bypass", function()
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

-- // SETTINGS TAB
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
        writefile("AxynthConfig.json",Http:JSONEncode(cfg))
        ntf("Config","Saved to AxynthConfig.json!")
    end)
end,"savecfg")
btn(tSe,"Load Config",function()
    pcall(function()
        if readfile then
            local raw=readfile("AxynthConfig.json")
            if raw then
                local cfg=Http:JSONDecode(raw)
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

-- Keybind helpers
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

-- Input handling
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

-- Init: Anticheat bypass runs INSTANTLY on load (no keybind)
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
