local P=game:GetService("Players")
local U=game:GetService("UserInputService")
local T=game:GetService("TweenService")
local R=game:GetService("RunService")
local pl=P.LocalPlayer
local pg=pl:WaitForChild("PlayerGui")

local A=Color3.fromRGB(170,90,255)
local B=Color3.fromRGB(12,8,22)
local Pn=Color3.fromRGB(22,16,38)
local Tx=Color3.fromRGB(235,230,250)
local Dm=Color3.fromRGB(140,130,170)

local S={
    v=false,fl=false,fm="velocity",fs=60,
    nc=false,nm="all",
    ai=false,am="camera",ak=Enum.KeyCode.E,fv=150,sm=0.25,at=true,aw=false,
    es=false,eb=true,en=true,eh=true,ed=true,etr=false,eg=false,ef=false,et=true,em=500,
    sc=false,pu=false,ra=false,sl=false,oc=false,ch={}
}
local fC,aC,eC,eG

local function rt()
    local c=pl.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

-- FLY
local function setFly(on)
    S.fl=on
    local r=rt()
    if r then
        for _,n in ipairs({"AstroFly","AstroGyro","AstroAlign","AstroAlignPos","AstroAtt"}) do
            local i=r:FindFirstChild(n)
            if i then i:Destroy() end
        end
    end
    if fC then fC:Disconnect() fC=nil end
    if not on or not r then return end

    if S.fm=="velocity" or S.fm=="bodygyro" then
        local bv=Instance.new("BodyVelocity",r)
        bv.Name="AstroFly"
        bv.MaxForce=Vector3.new(1e6,1e6,1e6)
        if S.fm=="bodygyro" then
            local bg=Instance.new("BodyGyro",r)
            bg.Name="AstroGyro"
            bg.MaxTorque=Vector3.new(1e6,1e6,1e6)
            bg.P=1e4
            bg.D=500
        end
        fC=R.Heartbeat:Connect(function()
            if not S.fl then return end
            local rr=rt()
            local b=rr and rr:FindFirstChild("AstroFly")
            if not b then return end
            local cam=workspace.CurrentCamera
            local d=Vector3.zero
            if U:IsKeyDown(Enum.KeyCode.W) then d+=cam.CFrame.LookVector end
            if U:IsKeyDown(Enum.KeyCode.S) then d-=cam.CFrame.LookVector end
            if U:IsKeyDown(Enum.KeyCode.A) then d-=cam.CFrame.RightVector end
            if U:IsKeyDown(Enum.KeyCode.D) then d+=cam.CFrame.RightVector end
            if U:IsKeyDown(Enum.KeyCode.Space) then d+=Vector3.new(0,1,0) end
            if U:IsKeyDown(Enum.KeyCode.LeftControl) then d-=Vector3.new(0,1,0) end
            b.Velocity=d.Magnitude>0 and d.Unit*S.fs or Vector3.zero
            local g=rr:FindFirstChild("AstroGyro")
            if g then g.CFrame=CFrame.new(rr.Position,rr.Position+cam.CFrame.LookVector) end
        end)
    elseif S.fm=="cframe" then
        fC=R.Heartbeat:Connect(function(dt)
            if not S.fl then return end
            local rr=rt()
            if not rr then return end
            local cam=workspace.CurrentCamera
            local d=Vector3.zero
            if U:IsKeyDown(Enum.KeyCode.W) then d+=cam.CFrame.LookVector end
            if U:IsKeyDown(Enum.KeyCode.S) then d-=cam.CFrame.LookVector end
            if U:IsKeyDown(Enum.KeyCode.A) then d-=cam.CFrame.RightVector end
            if U:IsKeyDown(Enum.KeyCode.D) then d+=cam.CFrame.RightVector end
            if U:IsKeyDown(Enum.KeyCode.Space) then d+=Vector3.new(0,1,0) end
            if U:IsKeyDown(Enum.KeyCode.LeftControl) then d-=Vector3.new(0,1,0) end
            if d.Magnitude>0 then rr.CFrame=rr.CFrame+d.Unit*S.fs*dt end
        end)
    elseif S.fm=="align" then
        local ap=Instance.new("AlignPosition",r)
        ap.Name="AstroAlignPos"
        ap.MaxForce=1e6
        ap.MaxVelocity=S.fs
        ap.Responsiveness=200
        local ao=Instance.new("AlignOrientation",r)
        ao.Name="AstroAlign"
        ao.MaxTorque=1e6
        ao.MaxAngularVelocity=1e6
        ao.Responsiveness=200
        local att=r:FindFirstChild("AstroAtt") or Instance.new("Attachment",r)
        att.Name="AstroAtt"
        ap.Attachment0=att
        ao.Attachment0=att
        fC=R.Heartbeat:Connect(function()
            if not S.fl then return end
            local rr=rt()
            if not rr then return end
            local cam=workspace.CurrentCamera
            local d=Vector3.zero
            if U:IsKeyDown(Enum.KeyCode.W) then d+=cam.CFrame.LookVector end
            if U:IsKeyDown(Enum.KeyCode.S) then d-=cam.CFrame.LookVector end
            if U:IsKeyDown(Enum.KeyCode.A) then d-=cam.CFrame.RightVector end
            if U:IsKeyDown(Enum.KeyCode.D) then d+=cam.CFrame.RightVector end
            if U:IsKeyDown(Enum.KeyCode.Space) then d+=Vector3.new(0,1,0) end
            if U:IsKeyDown(Enum.KeyCode.LeftControl) then d-=Vector3.new(0,1,0) end
            ap.Position=rr.Position+(d.Magnitude>0 and d.Unit*S.fs*0.05 or Vector3.zero)
        end)
    end
end

-- NOCLIP
local function applyNc()
    local c=pl.Character
    if not c then return end
    if S.nm=="all" or S.nm=="desc" then
        for _,p in pairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                p.CanCollide=not S.nc
                if S.nm=="desc" then p.CanTouch=false p.CanQuery=false end
            end
        end
    elseif S.nm=="humanoid" then
        local h=c:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Physics) h.PlatformStand=true end
    elseif S.nm=="root" then
        local r=rt()
        if r then r.CanCollide=not S.nc end
    end
end

local function resetNc()
    local c=pl.Character
    if not c then return end
    for _,p in pairs(c:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide=true p.CanTouch=true p.CanQuery=true end
    end
    local h=c:FindFirstChildOfClass("Humanoid")
    if h then h.PlatformStand=false end
end

-- AIM
local function vis(p)
    if not S.aw then return true end
    local cam=workspace.CurrentCamera
    local rp=RaycastParams.new()
    rp.FilterType=Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances={pl.Character,p.Parent}
    return workspace:Raycast(cam.CFrame.Position,p.Position-cam.CFrame.Position,rp)==nil
end

local function findT()
    local cam=workspace.CurrentCamera
    local cen=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
    local best,bs=nil,math.huge
    for _,o in pairs(P:GetPlayers()) do
        if o==pl then continue end
        local c=o.Character
        if not c then continue end
        local h=c:FindFirstChildOfClass("Humanoid")
        if not h or h.Health<=0 then continue end
        if S.at and o.Team==pl.Team and pl.Team~=nil then continue end
        local p=c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart")
        if not p then continue end
        local sp,on=cam:WorldToViewportPoint(p.Position)
        if not on or sp.Z<=0 then continue end
        local dist=(Vector2.new(sp.X,sp.Y)-cen).Magnitude
        if dist>S.fv then continue end
        if not vis(p) then continue end
        if dist<bs then bs=dist best=o end
    end
    return best
end

local function setAim(on)
    S.ai=on
    if aC then aC:Disconnect() aC=nil end
    if not on then return end
    aC=R.RenderStepped:Connect(function()
        if not S.ai or not U:IsKeyDown(S.ak) then return end
        local t=findT()
        if not t then return end
        local c=t.Character
        local p=c and (c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart"))
        if not p then return end
        local cam=workspace.CurrentCamera
        local tp=p.Position
        if S.am=="camera" then
            cam.CFrame=cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position,tp),S.sm)
        elseif S.am=="cframe" then
            local r=rt()
            if r then r.CFrame=r.CFrame:Lerp(CFrame.lookAt(r.CFrame.Position,tp),S.sm) end
        elseif S.am=="bodygyro" then
            local r=rt()
            if r then
                local g=r:FindFirstChild("AstroAimGyro") or Instance.new("BodyGyro",r)
                g.Name="AstroAimGyro"
                g.MaxTorque=Vector3.new(1e5,1e5,1e5)
                g.P=5000
                g.D=500
                g.CFrame=CFrame.new(r.Position,r.Position+(tp-r.Position).Unit)
            end
        elseif S.am=="mouse" then
            local sp=cam:WorldToViewportPoint(tp)
            mousemoverel(sp.X-cam.ViewportSize.X/2,sp.Y-cam.ViewportSize.Y/2)
        end
    end)
end

-- ESP
local function setEsp(on)
    S.es=on
    if not eG then
        eG=Instance.new("ScreenGui",pg)
        eG.Name="AstroESP"
        eG.ResetOnSpawn=false
        eG.DisplayOrder=998
        eG.IgnoreGuiInset=true
    end
    if eC then eC:Disconnect() eC=nil end
    if not on then
        for _,e in pairs(S.ch) do
            e.b.Visible=false e.t.Visible=false e.g.Enabled=false e.pu.Visible=false
        end
        return
    end
    for _,o in pairs(P:GetPlayers()) do
        if o==pl or S.ch[o] then continue end
        local c=o.Character
        if not c then continue end
        local bx=Instance.new("Frame",eG)
        bx.BackgroundTransparency=1 bx.BorderSizePixel=0 bx.Visible=false
        local fl=Instance.new("Frame",bx)
        fl.Size=UDim2.new(1,0,1,0) fl.BackgroundTransparency=0.75 fl.BorderSizePixel=0 fl.Visible=false
        local ol=Instance.new("Frame",bx)
        ol.Size=UDim2.new(1,0,1,0) ol.BackgroundTransparency=1 ol.BorderSizePixel=0
        local st=Instance.new("UIStroke",ol)
        st.Thickness=1.5
        local nm=Instance.new("TextLabel",bx)
        nm.BackgroundTransparency=1 nm.Text=o.Name nm.TextColor3=Color3.new(1,1,1)
        nm.TextSize=12 nm.Font=Enum.Font.GothamBold nm.TextStrokeTransparency=0.4
        local hb=Instance.new("Frame",bx)
        hb.BackgroundColor3=Color3.fromRGB(30,30,40) hb.BorderSizePixel=0
        local hf=Instance.new("Frame",hb)
        hf.Size=UDim2.new(1,0,1,0) hf.BackgroundColor3=Color3.fromRGB(80,220,100) hf.BorderSizePixel=0
        local dl=Instance.new("TextLabel",bx)
        dl.BackgroundTransparency=1 dl.TextColor3=Color3.fromRGB(230,230,240)
        dl.TextSize=11 dl.Font=Enum.Font.Gotham dl.TextStrokeTransparency=0.4
        local tr=Instance.new("Frame",eG)
        tr.BorderSizePixel=0 tr.Visible=false
        local gl=Instance.new("Highlight",eG)
        gl.FillTransparency=0.6 gl.OutlineTransparency=0.2 gl.Enabled=false gl.Adornee=c
        local pu=Instance.new("Frame",eG)
        pu.AnchorPoint=Vector2.new(0.5,0.5) pu.BackgroundTransparency=1 pu.BorderSizePixel=0 pu.Visible=false
        local pst=Instance.new("UIStroke",pu)
        pst.Thickness=2
        S.ch[o]={b=bx,f=fl,s=st,n=nm,hb=hb,hf=hf,d=dl,t=tr,g=gl,pu=pu,pst=pst}
    end
    eC=R.RenderStepped:Connect(function()
        if not S.es then return end
        local cam=workspace.CurrentCamera
        local tk=tick()
        for o,e in pairs(S.ch) do
            local c=o.Character
            if not c then
                e.b.Visible=false e.t.Visible=false e.g.Enabled=false e.pu.Visible=false
                continue
            end
            e.g.Adornee=c
            local h=c:FindFirstChildOfClass("Humanoid")
            local r=c:FindFirstChild("HumanoidRootPart")
            local hd=c:FindFirstChild("Head")
            if not h or h.Health<=0 or not r or not hd then
                e.b.Visible=false e.t.Visible=false e.g.Enabled=false e.pu.Visible=false
                continue
            end
            local dist=(r.Position-cam.CFrame.Position).Magnitude
            if dist>S.em then
                e.b.Visible=false e.t.Visible=false e.g.Enabled=false e.pu.Visible=false
                continue
            end
            local tp,to=cam:WorldToViewportPoint(hd.Position+Vector3.new(0,0.5,0))
            local bp,bo=cam:WorldToViewportPoint(r.Position-Vector3.new(0,3,0))
            if not to or not bo or tp.Z<=0 or bp.Z<=0 then
                e.b.Visible=false e.t.Visible=false e.g.Enabled=false e.pu.Visible=false
                continue
            end
            local hgt=math.abs(bp.Y-tp.Y)
            local w=hgt*0.5
            local en=not(S.et and o.Team==pl.Team and pl.Team~=nil)
            local col=en and Color3.fromRGB(255,90,90) or Color3.fromRGB(80,200,120)
            if S.ra then col=Color3.fromHSV((tk*0.3)%1,1,1) end
            e.s.Color=col e.t.BackgroundColor3=col e.f.BackgroundColor3=col
            e.g.FillColor=col e.g.OutlineColor=col e.pst.Color=col
            e.b.Visible=S.eb
            e.b.Position=UDim2.new(0,tp.X-w/2,0,tp.Y)
            e.b.Size=UDim2.new(0,w,0,hgt)
            e.f.Visible=S.ef or S.sl or S.sc
            if S.sl then
                local ph=(tk*0.8)%1
                e.f.BackgroundTransparency=0.7
                e.f.Size=UDim2.new(1,0,ph,0)
                e.f.Position=UDim2.new(0,0,1-ph,0)
            elseif S.sc then
                local ph=(tk*0.9)%1
                e.f.BackgroundColor3=Color3.new(1,1,1)
                e.f.BackgroundTransparency=0.5
                e.f.Size=UDim2.new(1,0,0,2)
                e.f.Position=UDim2.new(0,0,ph,0)
            end
            e.pu.Visible=S.pu
            if S.pu then
                local sc=1+math.sin(tk*4)*0.15
                e.pu.Size=UDim2.new(0,w*sc,0,hgt*sc)
                e.pu.Position=UDim2.new(0,tp.X-w*sc/2,0,tp.Y-(hgt*sc-hgt)/2)
                e.pst.Transparency=0.5+math.sin(tk*4)*0.3
            end
            if S.oc then
                e.s.Thickness=2
                e.s.Transparency=0.5+math.sin(tk*6)*0.4
            else
                e.s.Thickness=1.5
                e.s.Transparency=0
            end
            e.n.Visible=S.en
            e.n.Position=UDim2.new(0,-50,0,-20)
            e.n.Size=UDim2.new(1,100,0,16)
            e.hb.Visible=S.eh
            e.hb.Position=UDim2.new(-1,-6,0,0)
            e.hb.Size=UDim2.new(0,4,1,0)
            local hp=math.clamp(h.Health/h.MaxHealth,0,1)
            e.hf.Size=UDim2.new(1,0,hp,0)
            e.hf.Position=UDim2.new(0,0,1-hp,0)
            e.d.Visible=S.ed
            e.d.Position=UDim2.new(0,-50,1,2)
            e.d.Size=UDim2.new(1,100,0,14)
            e.d.Text=string.format("%d studs",math.floor(dist))
            e.t.Visible=S.etr
            if S.etr then
                local cen=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y)
                local tg=Vector2.new(tp.X,tp.Y+hgt/2)
                local d=tg-cen
                e.t.Size=UDim2.new(0,d.Magnitude,0,1)
                e.t.Position=UDim2.new(0,cen.X,0,cen.Y)
                e.t.AnchorPoint=Vector2.new(0,0.5)
                e.t.Rotation=math.deg(math.atan2(d.Y,d.X))
            end
            e.g.Enabled=S.eg
        end
    end)
end

-- UI
local old=pg:FindFirstChild("AstroUI")
if old then old:Destroy() end
local gui=Instance.new("ScreenGui",pg)
gui.Name="AstroUI"
gui.ResetOnSpawn=false
gui.DisplayOrder=999
gui.IgnoreGuiInset=true

local pan=Instance.new("Frame",gui)
pan.Size=UDim2.new(0,520,0,640)
pan.Position=UDim2.new(0.5,-260,0.5,-320)
pan.BackgroundColor3=B
pan.BackgroundTransparency=0.03
pan.BorderSizePixel=0
pan.Visible=false
Instance.new("UICorner",pan).CornerRadius=UDim.new(0,22)
local ps=Instance.new("UIStroke",pan)
ps.Color=A
ps.Thickness=2.5
ps.Transparency=0.2

local hdr=Instance.new("Frame",pan)
hdr.Size=UDim2.new(1,0,0,76)
hdr.BackgroundColor3=Pn
hdr.BackgroundTransparency=0.5
hdr.BorderSizePixel=0

local ttl=Instance.new("TextLabel",hdr)
ttl.Size=UDim2.new(1,-140,0,30)
ttl.Position=UDim2.new(0,24,0,18)
ttl.BackgroundTransparency=1
ttl.Text="ASTRO v7"
ttl.TextColor3=Color3.new(1,1,1)
ttl.TextSize=22
ttl.Font=Enum.Font.GothamBlack
ttl.TextXAlignment=Enum.TextXAlignment.Left

local un=Instance.new("TextButton",hdr)
un.Size=UDim2.new(0,80,0,30)
un.Position=UDim2.new(1,-100,0,22)
un.BackgroundColor3=Color3.fromRGB(200,60,80)
un.Text="UNLOAD"
un.TextColor3=Color3.new(1,1,1)
un.TextSize=12
un.Font=Enum.Font.GothamBold
Instance.new("UICorner",un).CornerRadius=UDim.new(0,10)

local tb=Instance.new("Frame",pan)
tb.Size=UDim2.new(1,-40,0,38)
tb.Position=UDim2.new(0,20,0,86)
tb.BackgroundTransparency=1
local tl=Instance.new("UIListLayout",tb)
tl.FillDirection=Enum.FillDirection.Horizontal
tl.Padding=UDim.new(0,8)

local ct=Instance.new("Frame",pan)
ct.Size=UDim2.new(1,-40,1,-150)
ct.Position=UDim2.new(0,20,0,134)
ct.BackgroundTransparency=1

local tabs={}
local function tab(n)
    local b=Instance.new("TextButton",tb)
    b.Size=UDim2.new(0,92,0,34)
    b.BackgroundColor3=Pn
    b.BackgroundTransparency=0.4
    b.Text=n
    b.TextColor3=Dm
    b.TextSize=13
    b.Font=Enum.Font.GothamBold
    b.BorderSizePixel=0
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,10)
    local p=Instance.new("Frame",ct)
    p.Size=UDim2.new(1,0,1,0)
    p.BackgroundTransparency=1
    p.Visible=false
    local l=Instance.new("UIListLayout",p)
    l.Padding=UDim.new(0,8)
    tabs[n]={b=b,p=p}
    b.MouseButton1Click:Connect(function()
        for _,t in pairs(tabs) do
            t.p.Visible=false
            t.b.BackgroundColor3=Pn
            t.b.TextColor3=Dm
        end
        p.Visible=true
        b.BackgroundColor3=A
        b.TextColor3=Color3.new(1,1,1)
    end)
    return p
end

local function toggle(p,t,d,cb)
    local f=Instance.new("Frame",p)
    f.Size=UDim2.new(1,0,0,40)
    f.BackgroundColor3=Color3.fromRGB(28,20,48)
    f.BackgroundTransparency=0.3
    f.BorderSizePixel=0
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,10)
    local l=Instance.new("TextLabel",f)
    l.Size=UDim2.new(1,-110,1,0)
    l.Position=UDim2.new(0,14,0,0)
    l.BackgroundTransparency=1
    l.Text=t
    l.TextColor3=Tx
    l.TextSize=13
    l.Font=Enum.Font.GothamMedium
    l.TextXAlignment=Enum.TextXAlignment.Left
    local bg=Instance.new("Frame",f)
    bg.Size=UDim2.new(0,46,0,22)
    bg.Position=UDim2.new(1,-62,0.5,-11)
    bg.BackgroundColor3=d and A or Color3.fromRGB(45,40,65)
    bg.BorderSizePixel=0
    Instance.new("UICorner",bg).CornerRadius=UDim.new(1,0)
    local k=Instance.new("Frame",bg)
    k.Size=UDim2.new(0,16,0,16)
    k.Position=d and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
    k.BackgroundColor3=Color3.new(1,1,1)
    k.BorderSizePixel=0
    Instance.new("UICorner",k).CornerRadius=UDim.new(1,0)
    local on=d
    local b=Instance.new("TextButton",f)
    b.Size=UDim2.new(1,0,1,0)
    b.BackgroundTransparency=1
    b.Text=""
    b.MouseButton1Click:Connect(function()
        on=not on
        T:Create(bg,TweenInfo.new(0.15),{BackgroundColor3=on and A or Color3.fromRGB(45,40,65)}):Play()
        T:Create(k,TweenInfo.new(0.15),{Position=on and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)}):Play()
        cb(on)
    end)
end

local function slider(p,t,mn,mx,d,cb)
    local f=Instance.new("Frame",p)
    f.Size=UDim2.new(1,0,0,54)
    f.BackgroundColor3=Color3.fromRGB(28,20,48)
    f.BackgroundTransparency=0.3
    f.BorderSizePixel=0
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,10)
    local l=Instance.new("TextLabel",f)
    l.Size=UDim2.new(0.6,0,0,18)
    l.Position=UDim2.new(0,14,0,6)
    l.BackgroundTransparency=1
    l.Text=t
    l.TextColor3=Tx
    l.TextSize=13
    l.Font=Enum.Font.GothamMedium
    l.TextXAlignment=Enum.TextXAlignment.Left
    local v=Instance.new("TextLabel",f)
    v.Size=UDim2.new(0.35,0,0,18)
    v.Position=UDim2.new(0.6,0,0,6)
    v.BackgroundTransparency=1
    v.Text=tostring(d)
    v.TextColor3=A
    v.TextSize=13
    v.Font=Enum.Font.GothamBold
    v.TextXAlignment=Enum.TextXAlignment.Right
    local bar=Instance.new("Frame",f)
    bar.Size=UDim2.new(1,-28,0,6)
    bar.Position=UDim2.new(0,14,0,34)
    bar.BackgroundColor3=Color3.fromRGB(45,40,65)
    bar.BorderSizePixel=0
    Instance.new("UICorner",bar).CornerRadius=UDim.new(1,0)
    local fl=Instance.new("Frame",bar)
    fl.Size=UDim2.new((d-mn)/(mx-mn),0,1,0)
    fl.BackgroundColor3=A
    fl.BorderSizePixel=0
    Instance.new("UICorner",fl).CornerRadius=UDim.new(1,0)
    local dr=false
    local function upd(x)
        local ax=bar.AbsolutePosition.X
        local aw=bar.AbsoluteSize.X
        if aw<=0 then return end
        local pc=math.clamp((x-ax)/aw,0,1)
        local val=math.floor(mn+(mx-mn)*pc+0.5)
        fl.Size=UDim2.new(pc,0,1,0)
        v.Text=tostring(val)
        cb(val)
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            dr=true
            upd(i.Position.X)
        end
    end)
    U.InputChanged:Connect(function(i)
        if dr and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
            upd(i.Position.X)
        end
    end)
    U.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            dr=false
        end
    end)
end

local function cycle(p,t,opts,d,cb)
    local f=Instance.new("Frame",p)
    f.Size=UDim2.new(1,0,0,42)
    f.BackgroundColor3=Color3.fromRGB(28,20,48)
    f.BackgroundTransparency=0.3
    f.BorderSizePixel=0
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,10)
    local l=Instance.new("TextLabel",f)
    l.Size=UDim2.new(0.5,0,1,0)
    l.Position=UDim2.new(0,14,0,0)
    l.BackgroundTransparency=1
    l.Text=t
    l.TextColor3=Tx
    l.TextSize=13
    l.Font=Enum.Font.GothamMedium
    l.TextXAlignment=Enum.TextXAlignment.Left
    local v=Instance.new("TextLabel",f)
    v.Size=UDim2.new(0.4,0,1,0)
    v.Position=UDim2.new(0.55,0,0,0)
    v.BackgroundTransparency=1
    v.Text=tostring(d)
    v.TextColor3=A
    v.TextSize=13
    v.Font=Enum.Font.GothamBold
    v.TextXAlignment=Enum.TextXAlignment.Right
    local b=Instance.new("TextButton",f)
    b.Size=UDim2.new(1,0,1,0)
    b.BackgroundTransparency=1
    b.Text=""
    local idx=1
    for i,o in ipairs(opts) do if o==d then idx=i break end end
    b.MouseButton1Click:Connect(function()
        idx=idx%#opts+1
        v.Text=opts[idx]
        cb(opts[idx])
    end)
end

local fly=tab("Полёт")
toggle(fly,"Полёт",false,function(v) setFly(v) end)
cycle(fly,"Режим",{"velocity","bodygyro","cframe","align"},"velocity",function(o)
    S.fm=o
    if S.fl then setFly(true) end
end)
slider(fly,"Скорость",10,300,60,function(v) S.fs=v end)

local nc=tab("NoClip")
toggle(nc,"NoClip",false,function(v)
    S.nc=v
    if v then applyNc() else resetNc() end
end)
cycle(nc,"Обход",{"all","humanoid","root","desc"},"all",function(o)
    S.nm=o
    if S.nc then applyNc() end
end)

local aim=tab("Aimbot")
toggle(aim,"Aimbot (E)",false,function(v) setAim(v) end)
cycle(aim,"Метод",{"camera","mouse","cframe","bodygyro"},"camera",function(o) S.am=o end)
slider(aim,"FOV",50,400,150,function(v) S.fv=v end)
slider(aim,"Плавность",5,100,25,function(v) S.sm=v/100 end)
toggle(aim,"Игнор команды",true,function(v) S.at=v end)
toggle(aim,"Проверка стен",false,function(v) S.aw=v end)

local esp=tab("ESP")
toggle(esp,"ESP",false,function(v) setEsp(v) end)
toggle(esp,"Боксы",true,function(v) S.eb=v end)
toggle(esp,"Имена",true,function(v) S.en=v end)
toggle(esp,"HP",true,function(v) S.eh=v end)
toggle(esp,"Дистанция",true,function(v) S.ed=v end)
toggle(esp,"Трейсеры",false,function(v) S.etr=v end)
toggle(esp,"Свечение",false,function(v) S.eg=v end)
toggle(esp,"Заполнение",false,function(v) S.ef=v end)
toggle(esp,"Игнор команды",true,function(v) S.et=v end)
slider(esp,"Макс. дистанция",50,1000,500,function(v) S.em=v end)

local fx=tab("Эффекты")
toggle(fx,"Сканер",false,function(v) S.sc=v end)
toggle(fx,"Пульс",false,function(v) S.pu=v end)
toggle(fx,"Радуга",false,function(v) S.ra=v end)
toggle(fx,"Слайм",false,function(v) S.sl=v end)
toggle(fx,"Пульс обводки",false,function(v) S.oc=v end)

local function open()
    pan.Visible=true
    pan.Size=UDim2.new(0,0,0,0)
    pan.Position=UDim2.new(0.5,0,0.5,0)
    T:Create(pan,TweenInfo.new(0.3,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{
        Size=UDim2.new(0,520,0,640),
        Position=UDim2.new(0.5,-260,0.5,-320)
    }):Play()
end

local function close()
    local t=T:Create(pan,TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{
        Size=UDim2.new(0,0,0,0),
        Position=UDim2.new(0.5,0,0.5,0)
    })
    t:Play()
    t.Com
    local function open()
    pan.Visible = true
    pan.Size = UDim2.new(0, 520, 0, 640)
    pan.Position = UDim2.new(0.5, -260, 0.5, -320)
end
local function close()
    pan.Visible = false
end
un.MouseButton1Click:Connect(function()
    setFly(false)
    S.nc = false
    resetNc()
    if aC then aC:Disconnect() end
    if eC then eC:Disconnect() end
    if eG then eG:Destroy() end
    gui:Destroy()
end)
local last = 0
U.InputBegan:Connect(function(i, gp)
    if i.KeyCode == Enum.KeyCode.RightShift then
        local n = tick()
        if n - last < 0.15 then return end
        last = n
        if S.v then
            S.v = false
            close()
        else
            S.v = true
            open()
        end
        return
    end
    if gp then return end
    if i.KeyCode == Enum.KeyCode.F then
        setFly(not S.fl)
    end
    if i.KeyCode == Enum.KeyCode.N then
        S.nc = not S.nc
        if S.nc then applyNc() else resetNc() end
    end
end)
