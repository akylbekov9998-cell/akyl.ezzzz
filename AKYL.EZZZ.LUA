repeat task.wait() until game:IsLoaded()
Players,RunService,UIS,TS,Lighting,HS = game:GetService("Players"),game:GetService("RunService"),game:GetService("UserInputService"),game:GetService("TweenService"),game:GetService("Lighting"),game:GetService("HttpService")
LP = Players.LocalPlayer
NS,CS = 60,30
LAGGER_SPEED = 40
LAGGER_CARRY_SPEED = 20
speedMode,antiRagdollEnabled,infJumpEnabled = false,false,false
holdInfJumpEnabled = false
setHoldInfJumpVisual = nil
setInfJumpVisualRef = nil
laggerToggled = false
laggerPhase = 0
medusaCounterEnabled = false
medusaAutoResetEnabled = false
batCounterEnabled = false
unwalkEnabled = false
medusaDebounce,medusaLastUsed,dropActive = false,0,false
autoLeftEnabled,autoRightEnabled = false,false
autoLeftSetVisual,autoRightSetVisual = nil,nil
speedLabel = nil
ragdollTimerLabel = nil
autoBatEnabled = false
autoSwingEnabled = true
autoBatSetVisual = nil
autoBatEquippedThisRun = false
_autoBatTarget = nil
_autoBatLastScan = 0
resetAutoBatMotion = nil
AUTO_BAT_SPEED,AUTO_BAT_VERT_SPEED,AUTO_BAT_DIST,AUTO_BAT_HEIGHT,AUTO_BAT_V_OFF,AUTO_BAT_TURN_SPEED,AUTO_BAT_MAX_TURN_RATE = 62,70,3.0,3.7,0.8,42,34
setBatCounterVisual = nil
startBatCounter,stopBatCounter = nil,nil
antiLagEnabled = false
removeAccessoriesEnabled = false
antiLagDescConn = nil
stretchRezEnabled = false
STRETCH_REZ_VALUE = 0.8
STRETCH_BIND_NAME = "MeowlDuels_StretchRez"
skyTheme = "Off"
skyEnabled = false
setSkyThemeVisual,setSkyEnabledVisual = nil,nil
SKY_PRESETS_LIST = nil
applyCustomSky = nil
stretchRezConn = nil
setStretchRezVisual = nil
unwalkSavedAnimate = nil
_anyKeyListening = false
autoTPEnabled = false
autoTPHeight = 20
autoTPConn = nil
setAutoTPVisual = nil
_updateMobileAutoLeft, _updateMobileAutoRight, _updateMobileAutoBat = nil,nil,nil
_updateMobileCarry, _updateMobileLaggerNormal, _updateMobileLaggerCarry = nil,nil,nil
bodyLockEnabled = false
bodyLockRadius = 20
bodyLockConn = nil
bodyLockTarget = nil
batTPMode = "Sure Hit"
sideProfileMode = "PLAYER"
sideProfileImage = nil
sideProfileStroke = nil
autoStealBar = nil
autoCarryEnabled = false
autoLaggerCarryEnabled = false
setAutoLaggerCarryVisual = nil
headlessEnabled,korbloxEnabled = false,false
setHeadlessVisual,setKorbloxVisual = nil,nil
HORN_DEFS = {
	{name="Fiery Horns",id=215718515},
	{name="Poisoned Horns",id=1744060292},
	{name="Frozen Horns",id=74891470},
}
hornEnabled = {false,false,false}
hornSetVisual = {}
function anyHornOn()
	for _,v in ipairs(hornEnabled) do if v then return true end end
	return false
end
ACCENT = Color3.fromRGB(231,219,189)
ACCENT_IDX = 1
THEMED = {}
GRADS = {}
THEME_REFRESHERS = {}
TEXT_SWEEP_GRADS = {}
TOGGLE_VIS = {}
ROW_STROKE = {}
BG_ENABLED = true
BG_LAST = 1
THEME_DEFS = {
	{name="CREAM",img="",c=Color3.fromRGB(231,219,189)},
}
applyThemeIndex = nil
setBackgroundVisual = nil
function themeReg(o,p)
	if not o then return o end
	table.insert(THEMED,{o=o,p=p})
	pcall(function() o[p]=ACCENT end)
	return o
end
function addThemeRefresher(fn)
	if type(fn)~="function" then return fn end
	table.insert(THEME_REFRESHERS,fn)
	pcall(fn)
	return fn
end
function accentSequence()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0,ACCENT),
		ColorSequenceKeypoint.new(0.55,ACCENT:Lerp(Color3.fromRGB(255,255,255),0.45)),
		ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))
	})
end
function gradReg(parent)
	local g=Instance.new("UIGradient",parent)
	g.Rotation=90
	g.Color=accentSequence()
	table.insert(GRADS,g)
	return g
end
function themeTextSweepSequence()
	local soft=ACCENT:Lerp(Color3.fromRGB(255,255,255),0.52)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0,ACCENT),
		ColorSequenceKeypoint.new(0.43,ACCENT),
		ColorSequenceKeypoint.new(0.475,soft),
		ColorSequenceKeypoint.new(0.50,Color3.fromRGB(255,255,255)),
		ColorSequenceKeypoint.new(0.525,soft),
		ColorSequenceKeypoint.new(0.57,ACCENT),
		ColorSequenceKeypoint.new(1,ACCENT)
	})
end
function whiteSweepText(obj,duration,delayOffset)
	if not obj then return nil end
	obj.TextColor3=Color3.fromRGB(255,255,255)
	local g=Instance.new("UIGradient",obj)
	g.Rotation=0
	g.Color=themeTextSweepSequence()
	g.Offset=Vector2.new(-1.35,0)
	table.insert(TEXT_SWEEP_GRADS,g)
	task.spawn(function()
		if delayOffset and delayOffset>0 then task.wait(delayOffset) end
		while g and g.Parent do
			g.Offset=Vector2.new(-1.35,0)
			local tw=TS:Create(g,TweenInfo.new(duration or 12,Enum.EasingStyle.Linear),{Offset=Vector2.new(1.35,0)})
			tw:Play();tw.Completed:Wait()
			task.wait(1.15)
		end
	end)
	return g
end
SHIMMERS = {}
NEON_GRADS = {}
function shimmerSequence()
	local dim=ACCENT:Lerp(Color3.fromRGB(255,255,255),0.18)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0,dim),
		ColorSequenceKeypoint.new(0.3,ACCENT),
		ColorSequenceKeypoint.new(0.5,Color3.fromRGB(255,255,255)),
		ColorSequenceKeypoint.new(0.7,ACCENT),
		ColorSequenceKeypoint.new(1,dim)
	})
end
function neonSequence()
	local soft=ACCENT:Lerp(Color3.fromRGB(255,255,255),0.58)
	local hot=ACCENT:Lerp(Color3.fromRGB(255,255,255),0.88)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0,ACCENT),
		ColorSequenceKeypoint.new(0.38,ACCENT),
		ColorSequenceKeypoint.new(0.455,soft),
		ColorSequenceKeypoint.new(0.485,hot),
		ColorSequenceKeypoint.new(0.50,Color3.fromRGB(255,255,255)),
		ColorSequenceKeypoint.new(0.515,hot),
		ColorSequenceKeypoint.new(0.545,soft),
		ColorSequenceKeypoint.new(0.62,ACCENT),
		ColorSequenceKeypoint.new(1,ACCENT)
	})
end
function shimmerText(obj,speed)
	speed=speed or 0.9
	local g=Instance.new("UIGradient",obj)
	g.Color=shimmerSequence()
	g.Rotation=45
	g.Offset=Vector2.new(0,0)
	table.insert(SHIMMERS,g)
	task.spawn(function()
		local t=0
		while g and g.Parent do
			t=t+0.02
			g.Offset=Vector2.new(math.sin(t*speed)*0.4,0)
			task.wait(0.04)
		end
	end)
	return g
end
THEME_SETTERS = {}
THEME_DIM = {}
THEME_NONE_SETTER = nil
mainBgImg = nil
refreshMainBg = nil
hdrAvatar = nil
hdrDiscord = nil
hdrStroke = nil
THEME_REQUEST_ID = 0
function setThemeBackgroundImage(def)
	THEME_REQUEST_ID=THEME_REQUEST_ID+1
	local requestId=THEME_REQUEST_ID
	if not (mainBgImg and mainBgImg.Parent) then return end
	if not BG_ENABLED or not def or not def.img or tostring(def.img)=="" then
		mainBgImg.Image="";mainBgImg.ImageTransparency=1
		return
	end
	local wanted=tostring(def.img)
	mainBgImg.ImageTransparency=0
	mainBgImg.Image=""
	mainBgImg.Image="rbxassetid://"..wanted
	task.spawn(function()
		pcall(function() game:GetService("ContentProvider"):PreloadAsync({mainBgImg}) end)
		if requestId~=THEME_REQUEST_ID or not BG_ENABLED then return end
		local current=THEME_DEFS[ACCENT_IDX]
		if not current or tostring(current.img)~=wanted then return end
		local ok,loaded=pcall(function() return mainBgImg.IsLoaded end)
		if not ok or not loaded then mainBgImg.Image=thumbUrl(wanted) end
	end)
end
function applyThemeIndex(i)
	local d=THEME_DEFS[i]
	if not d then return end
	ACCENT_IDX=i
	BG_LAST=i
	ACCENT=d.c
	for _,e in ipairs(THEMED) do pcall(function() if e.o and e.o.Parent then e.o[e.p]=ACCENT end end) end
	for _,g in ipairs(GRADS) do pcall(function() if g and g.Parent then g.Color=accentSequence() end end) end
	for _,g in ipairs(TEXT_SWEEP_GRADS) do pcall(function() if g and g.Parent then g.Color=themeTextSweepSequence() end end) end
	for _,g in ipairs(SHIMMERS) do pcall(function() if g and g.Parent then g.Color=shimmerSequence() end end) end
	for _,g in ipairs(NEON_GRADS) do pcall(function() if g and g.Parent then g.Color=neonSequence() end end) end
	for _,e in ipairs(TOGGLE_VIS) do
		pcall(function()
			if e.p and e.p.Parent then
				local on=e.p:GetAttribute("On")
				local blackTheme=(d.name=="BLACK")
				e.p.BackgroundColor3=on and (blackTheme and Color3.fromRGB(255,255,255) or ACCENT) or Color3.fromRGB(40,40,40)
				e.d.BackgroundColor3=on and (blackTheme and Color3.fromRGB(255,255,255) or ACCENT) or Color3.fromRGB(90,90,100)
				if e.k and e.k.Parent then e.k.BackgroundColor3=on and (blackTheme and Color3.fromRGB(0,0,0) or KNOB_ON) or TOGGLE_KNOB end
			end
		end)
	end
	for _,refresh in ipairs(THEME_REFRESHERS) do pcall(refresh) end
	for _,o in ipairs(THEME_DIM) do pcall(function() if o and o.Parent then o.TextColor3=ACCENT:Lerp(Color3.fromRGB(0,0,0),0.42) end end) end
	if d.name=="BLACK" then for _,o in ipairs(THEMED) do pcall(function() if o.o and o.o.Parent and o.o:GetAttribute("MeowlNumberInput") then o.o.TextColor3=Color3.fromRGB(255,255,255) end end) end end
	if ESP then ESP.RED=ACCENT end
	if mainBgImg then setThemeBackgroundImage(BG_ENABLED and d or nil) end
	for j,st in pairs(THEME_SETTERS) do pcall(st,BG_ENABLED and j==i) end
	if THEME_NONE_SETTER then pcall(THEME_NONE_SETTER,not BG_ENABLED) end
	if MB_REFRESH then for _,f in ipairs(MB_REFRESH) do pcall(f) end end
	local themeToken=ACCENT_IDX
	for _,delayTime in ipairs({0,0.05,0.18}) do task.delay(delayTime,function()
		if ACCENT_IDX~=themeToken then return end
		for _,e in ipairs(THEMED) do pcall(function() if e.o and e.o.Parent then e.o[e.p]=ACCENT end end) end
		for _,refresh in ipairs(THEME_REFRESHERS) do pcall(refresh) end
	end) end
end
HEADLESS_ID = 134082579
HEADLESS_THUMB = "rbxthumb://type=BundleThumbnail&id=201&w=420&h=420"
KORBLOX_THUMB = "rbxthumb://type=BundleThumbnail&id=192&w=150&h=150"
KORBLOX_ID = 139607718
function assetNum(id) return tostring(id or ""):match("%d+") end
function thumbUrl(num) return "rbxthumb://type=Asset&id="..tostring(num).."&w=420&h=420" end
function setImageSafe(obj,id,fallback)
	local num=assetNum(id)
	if not obj or not num then return end
	local fast=fallback or thumbUrl(num)
	pcall(function() obj.Image=fast end)
	task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({obj}) end) end)
end
MESH_ITEMS = {
	Korblox = {id="rbxassetid://139607718",part="RightUpperLeg",altPart="Right Leg",hide={"RightUpperLeg","RightLowerLeg","RightFoot","Right Leg"},offset=CFrame.new(0,0,0)},
	Headless = {id="rbxassetid://134082579",part="Head",hide={"Head"},offset=CFrame.new(0,0,0)},
	Horn1 = {id="rbxassetid://215718515",part="Head",hide={},offset=CFrame.new(0,0.55,0),topAlign=true},
	Horn2 = {id="rbxassetid://1744060292",part="Head",hide={},offset=CFrame.new(0,0.55,0),topAlign=true},
	Horn3 = {id="rbxassetid://74891470",part="Head",hide={},offset=CFrame.new(0,0.55,0),topAlign=true},
}
function attachMeshItem(key)
	local cfg=MESH_ITEMS[key];if not cfg then return false end
	local ch=game:GetService("Players").LocalPlayer.Character
	if not ch then return false end
	local target=ch:FindFirstChild(cfg.part) or (cfg.altPart and ch:FindFirstChild(cfg.altPart))
	if not target then return false end
	local old=ch:FindFirstChild("CH_"..key)
	if old then old:Destroy() end
	for _,n in ipairs(cfg.hide) do
		local limb=ch:FindFirstChild(n)
		if limb and limb:IsA("BasePart") then pcall(function() limb.Transparency=1 end) end
	end
	if key=="Headless" then
		local head=ch:FindFirstChild("Head")
		if head then
			for _,d in ipairs(head:GetChildren()) do
				if d:IsA("Decal") or d:IsA("Texture") then pcall(function() d.Transparency=1 end) end
			end
		end
	end
	local objs
	for _=1,3 do
		local ok,res=pcall(function() return game:GetObjects(cfg.id) end)
		if ok and res and #res>0 then objs=res break end
		task.wait(0.35)
	end
	if not objs then return false end
	local model=objs[1]
	model.Name="CH_"..key
	if model:IsA("Accessory") then
		local handle=model:FindFirstChild("Handle")
		if handle then
			for _,d in ipairs(handle:GetChildren()) do
				if d:IsA("Attachment") or d:IsA("Weld") or d:IsA("Motor6D") then d:Destroy() end
			end
		end
	end
	local mesh=model:IsA("BasePart") and model or model:FindFirstChildWhichIsA("BasePart",true)
	if not mesh then model:Destroy() return false end
	mesh.Anchored=false
	mesh.CanCollide=false
	mesh.Massless=true
	local off=cfg.offset
	if cfg.topAlign then
		local headH=(target.Size and target.Size.Y) or 1.2
		local meshH=(mesh.Size and mesh.Size.Y) or 1
		off=CFrame.new(0,headH*0.5+meshH*0.5-0.15,0)
	end
	mesh.CFrame=target.CFrame*off
	local weld=Instance.new("WeldConstraint")
	weld.Part0=target;weld.Part1=mesh;weld.Parent=mesh
	for _,p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") and p~=mesh then
			p.Anchored=false;p.CanCollide=false;p.Massless=true
			local w=Instance.new("WeldConstraint")
			w.Part0=mesh;w.Part1=p;w.Parent=p
		end
	end
	model.Parent=ch
	return true
end
function removeMeshItem(key)
	local cfg=MESH_ITEMS[key];if not cfg then return end
	local ch=game:GetService("Players").LocalPlayer.Character
	if not ch then return end
	local old=ch:FindFirstChild("CH_"..key)
	if old then old:Destroy() end
	for _,n in ipairs(cfg.hide) do
		local limb=ch:FindFirstChild(n)
		if limb and limb:IsA("BasePart") then pcall(function() limb.Transparency=0 end) end
	end
	if key=="Headless" then
		local head=ch:FindFirstChild("Head")
		if head then
			for _,d in ipairs(head:GetChildren()) do
				if d:IsA("Decal") or d:IsA("Texture") then pcall(function() d.Transparency=0 end) end
			end
		end
	end
end
function applyHeadlessLook()
	if headlessEnabled then attachMeshItem("Headless") else removeMeshItem("Headless") end
end
function wearHornAccessories()
	for i=1,3 do
		local key="Horn"..i
		if hornEnabled[i] then attachMeshItem(key) else removeMeshItem(key) end
	end
end
function applyAvatarLooks()
	if korbloxEnabled then attachMeshItem("Korblox") else removeMeshItem("Korblox") end
	applyHeadlessLook()
	wearHornAccessories()
end
task.spawn(function()
	while true do
		task.wait(3)
		local ch=game:GetService("Players").LocalPlayer.Character
		if ch then
			for i=1,3 do
				if hornEnabled[i] and not ch:FindFirstChild("CH_Horn"..i) then pcall(attachMeshItem,"Horn"..i) end
			end
			if korbloxEnabled and not ch:FindFirstChild("CH_Korblox") then pcall(attachMeshItem,"Korblox") end
			if headlessEnabled and not ch:FindFirstChild("CH_Headless") then pcall(attachMeshItem,"Headless") end
		end
	end
end)
BT={enabled=false,target=nil,lastScan=0,setVisual=nil,mobile=nil,range=10,hitCd=0.04,cooling=false,stick=32,offset=1.05,height=0.25,minRange=0.35}
mirrorTPDownEnabled=false
mirrorTPPreviousY={}
mirrorTPLastTeleport=0
MIRROR_TP_DROP_THRESHOLD=3
MIRROR_TP_DOWN_Y=-7.00
setMirrorTPVisual=nil
Stats=game:GetService("Stats")
antiDieEnabled=true
setAntiDieVisual=nil
AD_conns={}
AD_heart=nil
AD_charAdded=nil
setAutoCarryVisual, setLockButtonsVisual = nil,nil
INTRO_ON = false
INTRO_ACTIVE = false
INTRO_SWING_SOUND_ID = "140180249061198"
INTRO_VOICE_SOUND_ID = ""
setIntroVisual = nil
HIDE_MOBILE_BUTTONS = false
setHideMobileButtonsVisual = nil
applyHideMobileButtons = nil
CIRCLE_BUTTONS = false
MB_SHAPE = "ROUNDED"
setCircleButtonsVisual = nil
applyCircleButtons = nil
MB_LOCKED = false
MB_POS = {}
MB_PADS = {}
MB_REFRESH = {}
MB_DEFAULTS = {}
saveButtonPlaces, resetButtonPlaces = nil, nil
MB_SCALE = 60
function getButtonDimensions()
	local w = math.clamp(tonumber(MB_SCALE) or 60, 30, 140)
	if CIRCLE_BUTTONS or MB_SHAPE=="CIRCLE" or MB_SHAPE=="PILL" or MB_SHAPE=="STAR" or MB_SHAPE=="DIAMOND" then return w,w end
	return w, math.floor(w*0.9)
end
function mobileButtonCornerRadius(w,h)
	local shape=tostring(MB_SHAPE or "ROUNDED")
	if CIRCLE_BUTTONS or shape=="CIRCLE" or shape=="PILL" then return UDim.new(1,0) end
	if shape=="SQUARE" then return UDim.new(0,0) end
	if shape=="SQUIRCLE" then return UDim.new(0,math.floor(math.min(w,h)*0.3+0.5)) end
	if shape=="DIAMOND" then return UDim.new(0,math.floor(math.min(w,h)*0.1+0.5)) end
	if shape=="STAR" then return UDim.new(0,math.floor(math.min(w,h)*0.16+0.5)) end
	return UDim.new(0,10)
end
function applyMobileShape(vis,w,h)
	for _,c in ipairs(vis:GetChildren()) do
		if c:IsA("Frame") and c:GetAttribute("ShapePart") then pcall(function() c:Destroy() end) end
	end
	local shape=tostring(MB_SHAPE or "ROUNDED")
	local cor=vis:FindFirstChildOfClass("UICorner")
	if not cor then cor=Instance.new("UICorner") cor.Parent=vis end
	vis.Rotation=0
	vis.AnchorPoint=Vector2.new(0,0)
	vis.Position=UDim2.new(0,0,0,0)
	vis.Size=UDim2.new(1,0,1,0)
	if shape=="STAR" then
		local s=math.floor(math.min(w,h)+0.5)
		cor.CornerRadius=UDim.new(0,math.floor(s*0.16+0.5))
		local blade=Instance.new("Frame")
		blade:SetAttribute("ShapePart",true)
		blade.AnchorPoint=Vector2.new(0.5,0.5)
		blade.Position=UDim2.new(0.5,0,0.5,0)
		blade.Size=UDim2.new(0,s,0,s)
		blade.Rotation=45
		blade.BackgroundColor3=vis.BackgroundColor3
		blade.BorderSizePixel=0
		blade.Parent=vis
		local bc=Instance.new("UICorner",blade)
		bc.CornerRadius=UDim.new(0,math.floor(s*0.16+0.5))
		return
	end
	if shape=="DIAMOND" then
		local s=math.floor(math.min(w,h)+0.5)
		cor.CornerRadius=UDim.new(0,math.floor(s*0.1+0.5))
		vis.Size=UDim2.new(0,s,0,s)
		vis.AnchorPoint=Vector2.new(0.5,0.5)
		vis.Position=UDim2.new(0.5,0,0.5,0)
		vis.Rotation=45
		return
	end
	cor.CornerRadius=mobileButtonCornerRadius(w,h)
end
applyButtonScale = nil
FOV_VALUE = 0
FOV_ON = false
setUserFov = nil
setFovEnabled = nil
fovBox = nil
setFovVisual = nil
CARRY_ANIM_ID = "71186871415348"
ESP,FB = nil,nil
setLineEspVisual,setBoxEspVisual,setSpeedEspVisual,setFullBrightVisual = nil,nil,nil,nil
RS={cooldown=false,token=0,char=nil,camConn=nil,camCF=nil,camFocus=nil}
function lockResetCamera()
	local cam=workspace.CurrentCamera
	if not cam then return end
	RS.camCF=cam.CFrame
	RS.camFocus=cam.Focus
	if RS.camConn then RS.camConn:Disconnect();RS.camConn=nil end
	cam.CameraType=Enum.CameraType.Scriptable
	RS.camConn=RunService.RenderStepped:Connect(function()
		local current=workspace.CurrentCamera
		if RS.cooldown and current and RS.camCF then
			current.CameraType=Enum.CameraType.Scriptable
			current.CFrame=RS.camCF
			if RS.camFocus then current.Focus=RS.camFocus end
		end
	end)
end
function unlockResetCamera(character)
	if RS.camConn then RS.camConn:Disconnect();RS.camConn=nil end
	local cam=workspace.CurrentCamera
	local hum=character and character:FindFirstChildOfClass("Humanoid")
	if not hum then
		local current=LP.Character
		hum=current and current:FindFirstChildOfClass("Humanoid")
	end
	if cam then
		cam.CameraType=Enum.CameraType.Custom
		if hum then cam.CameraSubject=hum end
	end
	RS.camCF=nil;RS.camFocus=nil
end
function finishInstaReset(token,character)
	if token~=RS.token or not RS.cooldown then return end
	unlockResetCamera(character)
	RS.cooldown=false
	RS.char=nil
end
function resetRestore()
	RS.token=RS.token+1
	unlockResetCamera(LP.Character)
	RS.cooldown=false
	RS.char=nil
end
function cursedInstaReset()
	if RS.cooldown then return end
	local character=LP.Character
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	local root=character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso"))
	if not character or not humanoid or not root then return end
	RS.token=RS.token+1
	local token=RS.token
	RS.cooldown=true
	RS.char=character
	lockResetCamera()
	local function applyResetImpulse()
		pcall(function()
			humanoid.BreakJointsOnDeath=true
			humanoid.PlatformStand=true
			humanoid:ChangeState(Enum.HumanoidStateType.Physics)
			root.AssemblyAngularVelocity=Vector3.new(0,0,0)
			root.AssemblyLinearVelocity=Vector3.new(0,1000000,0)
		end)
	end
	applyResetImpulse()
	task.spawn(function()
		for _=1,10 do
			if token~=RS.token or not RS.cooldown or LP.Character~=character or humanoid.Health<=0 then return end
			applyResetImpulse()
			task.wait(0.055)
		end
		if token==RS.token and RS.cooldown and LP.Character==character and humanoid.Health>0 then
			pcall(function() humanoid.Health=0 end)
			pcall(function() character:BreakJoints() end)
		end
	end)
	task.spawn(function()
		local started=tick()
		while token==RS.token and RS.cooldown and tick()-started<8 do
			local newCharacter=LP.Character
			if newCharacter and newCharacter~=character then
				local newHumanoid=newCharacter:FindFirstChildOfClass("Humanoid") or newCharacter:WaitForChild("Humanoid",3)
				local newRoot=newCharacter:FindFirstChild("HumanoidRootPart") or newCharacter:WaitForChild("HumanoidRootPart",3)
				if newHumanoid and newRoot then
					task.wait(0.08)
					finishInstaReset(token,newCharacter)
					return
				end
			end
			task.wait(0.03)
		end
		finishInstaReset(token,LP.Character)
	end)
end
LP.CharacterAdded:Connect(function(character)
	if not RS.cooldown then return end
	local token=RS.token
	task.spawn(function()
		local hum=character:WaitForChild("Humanoid",5)
		local root=character:WaitForChild("HumanoidRootPart",5)
		if hum and root then
			task.wait(0.08)
			finishInstaReset(token,character)
		end
	end)
end)
KB = {
	DropBrainrot={kb=Enum.KeyCode.X,gp=nil},
	AutoLeft    ={kb=Enum.KeyCode.Z,gp=nil},
	AutoRight   ={kb=Enum.KeyCode.C,gp=nil},
	AutoBat     ={kb=Enum.KeyCode.E,gp=nil},
	TPFloor     ={kb=Enum.KeyCode.F,gp=nil},
	InstaReset  ={kb=Enum.KeyCode.T,gp=nil},
	BatTP       ={kb=Enum.KeyCode.G,gp=nil},
	GuiHide     ={kb=Enum.KeyCode.LeftControl,gp=nil},
	NormalSpeed ={kb=nil,gp=nil},
	CarrySpeed  ={kb=Enum.KeyCode.Q,gp=nil},
	LaggerSpeed ={kb=Enum.KeyCode.R,gp=nil},
	LaggerCarrySpeed={kb=nil,gp=nil}
}
AP_L1,AP_L2 = Vector3.new(-476.47,-6.28,92.73),Vector3.new(-483.12,-4.95,94.81)
AP_R1,AP_R2 = Vector3.new(-476.16,-6.52,25.62),Vector3.new(-483.06,-5.03,25.48)
STEAL_MODE = "Normal"
STEAL_RADII = {Normal=80,Semi=9}
Steal = {
	AutoStealEnabled=false,StealRadius=80,StealDuration=1.4,
	Data={}
}
isStealing = false
stealStartTime = nil
StealState = {
	active=false,startTime=0,phase="idle",label="",
	lastResult="",lastResultTime=0,totalSteals=0,failedSteals=0,
}
Conns = {autoSteal=nil,antiRag=nil,batCounter=nil,anchor={},progress=nil}
MEDUSA_COOLDOWN = 25
batCounterDebounce = false
progressRadLbl,progressFill,progressPct,progressStatus = nil,nil,nil,nil
STEAL_BAR_PCT = 100
resizeAutoStealBar = nil
TOGGLE_POS = nil
BAR_POS = nil
uiToggleRef = nil
modeValLbl = nil
lastMoveDir = Vector3.new(0,0,0)
MOVE_KEYS={[Enum.KeyCode.W]=true,[Enum.KeyCode.A]=true,[Enum.KeyCode.S]=true,[Enum.KeyCode.D]=true,
	[Enum.KeyCode.Up]=true,[Enum.KeyCode.Left]=true,[Enum.KeyCode.Down]=true,[Enum.KeyCode.Right]=true}
function isHoldingSomething()
	local char=LP.Character;if not char then return false end
	for _,c in ipairs(char:GetChildren()) do
		if c:IsA("Tool") then return true end
		if c:IsA("Model") and c~=char and not c:FindFirstChildOfClass("Humanoid") then return true end
	end
	return false
end
function isCarryingAnimal()
	local char=LP.Character;if not char then return false end
	local hum=char:FindFirstChildOfClass("Humanoid");if not hum then return false end
	local animator=hum:FindFirstChildOfClass("Animator");if not animator then return false end
	for _,t in pairs(animator:GetPlayingAnimationTracks()) do
		if t.Animation and string.find(t.Animation.AnimationId,CARRY_ANIM_ID) then return true end
	end
	return false
end
function resolveSpeedMode()
	local lagger=laggerToggled
	local carry=laggerToggled and (laggerPhase==2) or (not laggerToggled and speedMode)
	local m=lagger and (carry and "Lagger Carry" or "Lagger") or (carry and "Carry" or "Normal")
	if autoLaggerCarryEnabled and isCarryingAnimal() then return "Lagger Carry" end
	if autoCarryEnabled and (not lagger) and isCarryingAnimal() then
		if m=="Normal" then m="Carry" end
	end
	return m
end
function getActiveMoveSpeed()
	if isWalkSpeedZero() then return 0 end
	local m=resolveSpeedMode()
	local lagger=(m=="Lagger" or m=="Lagger Carry")
	local carry=(m=="Carry" or m=="Lagger Carry")
	if lagger then return carry and LAGGER_CARRY_SPEED or LAGGER_SPEED end
	return carry and CS or NS
end
function getAutoPathSpeed()
	if isWalkSpeedZero() then return 0 end
	return laggerToggled and LAGGER_SPEED or NS
end
function isRagdollState(hum)
	if not hum then return true end
	local st=hum:GetState()
	return hum.PlatformStand or st==Enum.HumanoidStateType.Physics or st==Enum.HumanoidStateType.Ragdoll or st==Enum.HumanoidStateType.FallingDown
end
function isWalkSpeedZero()
	local char=LP.Character;if not char then return false end
	local hum=char:FindFirstChildOfClass("Humanoid");if not hum then return false end
	return hum.WalkSpeed==0
end
function forceDisableOnZeroSpeed()
	if not isWalkSpeedZero() then return end
	if autoBatEnabled then disableAutoBat();if autoBatSetVisual then autoBatSetVisual(false) end end
	if bypassAimbotEnabled then stopVynxBypass();if autoBatSetVisual then autoBatSetVisual(false) end end
	if BT.enabled then BT.toggle(false);if BT.setVisual then BT.setVisual(false) end end
	if autoLeftEnabled then autoLeftEnabled=false;stopAutoLeft();if autoLeftSetVisual then autoLeftSetVisual(false) end end
	if autoRightEnabled then autoRightEnabled=false;stopAutoRight();if autoRightSetVisual then autoRightSetVisual(false) end end
	if dropActive then dropActive=false end
end
function isMyPlotByName(plotName)
	local plots=workspace:FindFirstChild("Plots")
	if not plots then return false end
	local plot=plots:FindFirstChild(plotName)
	if not plot then return false end
	local sign=plot:FindFirstChild("PlotSign")
	if sign then
		local yb=sign:FindFirstChild("YourBase")
		if yb and yb:IsA("BillboardGui") then
			return yb.Enabled==true
		end
	end
	return false
end
function resetProgressBar()
	local idle=(STEAL_MODE=="Semi") and 0.5 or 0
	if progressPct then progressPct.Text=math.floor(idle*100).."%" end
	if progressStatus then progressStatus.Text="UNREADY" end
	if progressFill then
		progressFill.Visible=idle>0.001
		TS:Create(progressFill,TweenInfo.new(0.25,Enum.EasingStyle.Quad),{Size=UDim2.new(idle,0,1,0)}):Play()
	end
end
GRAB={HOLD_MIN=1.3,HOLD_MAX=2.6,ENTRY_DELAY=0.3,COOLDOWN=0.05,STEAL_RANGE=10,PRIME_RANGE=80}
RS_SVC=game:GetService("ReplicatedStorage")
AnimalsData={}
syncRemotes=nil
plotsFolder=workspace:FindFirstChild("Plots")
pcall(function()
	local Packages=RS_SVC:WaitForChild("Packages",10)
	local Datas=RS_SVC:WaitForChild("Datas",10)
	if Datas then AnimalsData=require(Datas:WaitForChild("Animals")) or {} end
	if Packages then
		local folder=Packages:WaitForChild("Synchronizer",10)
		if folder then
			syncRemotes={
				channelFolder=folder:WaitForChild("Channel",10),
				routeRemote=folder:WaitForChild("CommunicationRoute",10),
				requestData=folder:FindFirstChild("RequestData"),
			}
		end
	end
	plotsFolder=workspace:WaitForChild("Plots",10)
end)
plotSync={caches={},connections={}}
function splitSyncPath(path)
	if typeof(path)=="table" then return path end
	local out={}
	for part in string.gmatch(tostring(path),"[^%.]+") do table.insert(out,tonumber(part) or part) end
	return out
end
function resolveSyncPath(path,root)
	local current,parent,key=root,nil,nil
	for _,part in ipairs(splitSyncPath(path)) do
		parent=current;key=part;current=current and current[part] or nil
	end
	return current,parent,key
end
function applySyncDiff(channelName,packet)
	local cache=plotSync.caches[channelName]
	if typeof(cache)~="table" then return end
	local path,action,a,b=packet[1],packet[2],packet[3],packet[4]
	local current,parent,key=resolveSyncPath(path,cache)
	if action=="Changed" then
		if parent~=nil then parent[key]=a end
	elseif action=="ArrayInsert" then
		if current~=nil then table.insert(current,b,a) end
	elseif action=="ArrayRemoved" then
		if current~=nil then table.remove(current,b) end
	elseif action=="DictionaryInsert" then
		if current~=nil then current[b]=a end
	elseif action=="DictionaryRemoved" then
		if current~=nil then current[b]=nil end
	end
end
function attachPlotChannel(remote)
	if plotSync.connections[remote] then return end
	local channelName=tostring(remote.Name)
	if not (plotsFolder and plotsFolder:FindFirstChild(channelName)) then return end
	if syncRemotes.requestData and plotSync.caches[channelName]==nil then
		local ok,data=pcall(function() return syncRemotes.requestData:InvokeServer(channelName) end)
		plotSync.caches[channelName]=(ok and typeof(data)=="table") and data or {}
	elseif plotSync.caches[channelName]==nil then
		plotSync.caches[channelName]={}
	end
	plotSync.connections[remote]=remote.OnClientEvent:Connect(function(queue)
		for _,packet in ipairs(queue) do applySyncDiff(channelName,packet) end
	end)
end
function detachPlotChannel(channelName)
	for remote,conn in pairs(plotSync.connections) do
		if tostring(remote.Name)==tostring(channelName) then
			conn:Disconnect();plotSync.connections[remote]=nil
			plotSync.caches[tostring(channelName)]=nil
			break
		end
	end
end
if syncRemotes and syncRemotes.channelFolder then
	for _,child in ipairs(syncRemotes.channelFolder:GetChildren()) do
		if child:IsA("RemoteEvent") then pcall(attachPlotChannel,child) end
	end
	syncRemotes.channelFolder.ChildAdded:Connect(function(child)
		if child:IsA("RemoteEvent") then pcall(attachPlotChannel,child) end
	end)
	if syncRemotes.routeRemote then
		syncRemotes.routeRemote.OnClientEvent:Connect(function(actions)
			for _,action in ipairs(actions) do
				local kind,channelName=action[1],tostring(action[2])
				if plotsFolder and plotsFolder:FindFirstChild(channelName) then
					if kind=="ListenerAdded" then
						local remote=syncRemotes.channelFolder:FindFirstChild(channelName)
						if remote and remote:IsA("RemoteEvent") then pcall(attachPlotChannel,remote) end
					elseif kind=="ListenerRemoved" then
						detachPlotChannel(channelName)
					end
				end
			end
		end)
	end
end
allAnimalsCache={}
PromptMemoryCache={}
function getPlotOwner(plot)
	local sign=plot:FindFirstChild("PlotSign")
	local frame=sign and sign:FindFirstChild("SurfaceGui") and sign.SurfaceGui:FindFirstChild("Frame")
	local label=frame and frame:FindFirstChild("TextLabel")
	if not label or label.Text=="Empty Base" then return nil end
	return (label.Text:gsub("'s [Bb]ase$",""):gsub("%s+$",""))
end
function isMyBaseAnimal(a)
	if not (a and a.plot and plotsFolder) then return false end
	local plot=plotsFolder:FindFirstChild(a.plot)
	if not plot then return false end
	if isMyPlotByName(a.plot) then return true end
	return getPlotOwner(plot)==LP.DisplayName
end
function findPromptForAnimal(a)
	if not a then return nil end
	local cached=PromptMemoryCache[a.uid]
	if cached and cached.Parent then return cached end
	local plot=plotsFolder and plotsFolder:FindFirstChild(a.plot); if not plot then return nil end
	local podiums=plot:FindFirstChild("AnimalPodiums"); if not podiums then return nil end
	local podium=podiums:FindFirstChild(a.slot); if not podium then return nil end
	local base=podium:FindFirstChild("Base"); if not base then return nil end
	local sp=base:FindFirstChild("Spawn"); if not sp then return nil end
	local attach=sp:FindFirstChild("PromptAttachment"); if not attach then return nil end
	for _,p in ipairs(attach:GetChildren()) do
		if p:IsA("ProximityPrompt") then PromptMemoryCache[a.uid]=p;return p end
	end
	return nil
end
function getAnimalPosition(a)
	local plot=plotsFolder and plotsFolder:FindFirstChild(a.plot); if not plot then return nil end
	local podiums=plot:FindFirstChild("AnimalPodiums"); if not podiums then return nil end
	local podium=podiums:FindFirstChild(a.slot); if not podium then return nil end
	return podium:GetPivot().Position
end
function distToAnimal(a)
	local char=LP.Character; if not char then return math.huge end
	local hrp=char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso")
	if not hrp then return math.huge end
	local pos=getAnimalPosition(a); if not pos then return math.huge end
	return (hrp.Position-pos).Magnitude
end
function pickClosest()
	local char=LP.Character; if not char then return nil end
	local hrp=char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso")
	if not hrp then return nil end
	local best,bestDist=nil,math.huge
	local primeRange=math.clamp(tonumber(Steal.StealRadius) or GRAB.PRIME_RANGE,1,300)
	for _,a in ipairs(allAnimalsCache) do
		if not isMyBaseAnimal(a) then
			local pos=getAnimalPosition(a)
			if pos then
				local d=(hrp.Position-pos).Magnitude
				if d<=primeRange and d<bestDist then best,bestDist=a,d end
			end
		end
	end
	return best
end
function scanAllPlots()
	local newCache={}
	if plotsFolder then
		for _,plot in ipairs(plotsFolder:GetChildren()) do
			local cache=plotSync.caches[plot.Name]
			if typeof(cache)=="table" then
				local animalList=cache.AnimalList
				if typeof(animalList)=="table" then
					for slot,animalData in pairs(animalList) do
						if type(animalData)=="table" then
							local info=AnimalsData[animalData.Index]
							if info then
								table.insert(newCache,{
									name=info.DisplayName or animalData.Index,
									plot=plot.Name,slot=tostring(slot),
									uid=plot.Name.."_"..tostring(slot),
								})
							end
						end
					end
				end
			end
		end
	end
	allAnimalsCache=newCache
	return #allAnimalsCache
end
function buildStealCallbacks(prompt)
	if Steal.Data[prompt] then return end
	local data={hold={},trigger={},ready=true}
	local ok1,c1=pcall(getconnections,prompt.PromptButtonHoldBegan)
	if ok1 and type(c1)=="table" then
		for _,c in ipairs(c1) do if type(c.Function)=="function" then table.insert(data.hold,c.Function) end end
	end
	local ok2,c2=pcall(getconnections,prompt.Triggered)
	if ok2 and type(c2)=="table" then
		for _,c in ipairs(c2) do if type(c.Function)=="function" then table.insert(data.trigger,c.Function) end end
	end
	if #data.hold>0 or #data.trigger>0 then Steal.Data[prompt]=data end
end
function executeSteal(prompt,animalData)
	local data=Steal.Data[prompt]
	if not data or not data.ready then return false end
	data.ready=false
	local label=animalData.name or "Animal"
	isStealing=true;stealStartTime=tick()
	StealState.active=true;StealState.startTime=stealStartTime
	StealState.phase="holding";StealState.label=label
	if Conns.progress then Conns.progress:Disconnect() end
	if STEAL_MODE=="Semi" then
		if progressFill then progressFill.Visible=true;progressFill.Size=UDim2.new(0.5,0,1,0) end
		if progressPct then progressPct.Text="50%" end
		if progressStatus then progressStatus.Text="READY" end
	else
	Conns.progress=RunService.Heartbeat:Connect(function()
		if not isStealing then
			if Conns.progress then Conns.progress:Disconnect();Conns.progress=nil end
			return
		end
		local elapsed=tick()-stealStartTime
		local prog=math.clamp(elapsed/GRAB.HOLD_MAX,0,1)
		if progressFill then
			progressFill.Visible=prog>0.001
			TS:Create(progressFill,TweenInfo.new(0.12,Enum.EasingStyle.Quad),{Size=UDim2.new(prog,0,1,0)}):Play()
		end
		if progressPct then progressPct.Text=math.floor(prog*100).."%" end
		if progressStatus then progressStatus.Text=(elapsed>=GRAB.HOLD_MIN) and "READY" or "UNREADY" end
	end)
	end
	task.spawn(function()
		for _,fn in ipairs(data.hold) do task.spawn(fn) end
		task.wait(GRAB.HOLD_MIN)
		StealState.phase="waitingRange"
		local alreadyInRange=distToAnimal(animalData)<=GRAB.STEAL_RANGE
		local grabbed=false
		while true do
			local elapsed=tick()-stealStartTime
			if elapsed>GRAB.HOLD_MAX then break end
			if not prompt.Parent then break end
			if distToAnimal(animalData)<=GRAB.STEAL_RANGE then
				if not alreadyInRange then task.wait(GRAB.ENTRY_DELAY) end
				for _,fn in ipairs(data.trigger) do task.spawn(fn) end
				if Conns.progress then Conns.progress:Disconnect();Conns.progress=nil end
				if progressFill then
					progressFill.Visible=true
					progressFill.Size=UDim2.new(STEAL_MODE=="Semi" and 0.5 or progressFill.Size.X.Scale,0,1,0)
					TS:Create(progressFill,TweenInfo.new(0.08,Enum.EasingStyle.Quad),{Size=UDim2.new(1,0,1,0)}):Play()
				end
				if progressPct then progressPct.Text="100%" end
				if progressStatus then progressStatus.Text="READY" end
				grabbed=true
				break
			end
			task.wait()
		end
		isStealing=false
		if grabbed then
			StealState.totalSteals=StealState.totalSteals+1
			StealState.lastResult="Stole "..label
		else
			StealState.failedSteals=StealState.failedSteals+1
			StealState.lastResult="Missed window: "..label
		end
		StealState.active=false;StealState.phase="idle";StealState.lastResultTime=tick()
		if Conns.progress then Conns.progress:Disconnect();Conns.progress=nil end
		if grabbed then task.wait(0.4) end
		resetProgressBar()
		task.wait(GRAB.COOLDOWN)
		data.ready=true
	end)
	return true
end
function attemptSteal(prompt,animalData)
	if not prompt or not prompt.Parent then return false end
	buildStealCallbacks(prompt)
	if not Steal.Data[prompt] then return false end
	return executeSteal(prompt,animalData)
end
function startAutoSteal()
	if Conns.autoSteal then return end
	scanAllPlots()
	if not Conns.stealScan then
		Conns.stealScan=task.spawn(function()
			while task.wait(5) do scanAllPlots() end
		end)
	end
	Conns.autoSteal=RunService.Heartbeat:Connect(function()
		if not Steal.AutoStealEnabled or StealState.active then return end
		local target=pickClosest()
		if not target then return end
		local prompt=findPromptForAnimal(target)
		if prompt then attemptSteal(prompt,target) end
	end)
end
task.spawn(function()
	while true do
		task.wait(0.15)
		if not isStealing and progressStatus then
			local inRange=false
			local target=pickClosest()
			if target and distToAnimal(target)<=GRAB.STEAL_RANGE then inRange=true end
			progressStatus.Text=inRange and "READY" or "UNREADY"
			local idle=(STEAL_MODE=="Semi") and 0.5 or 0
			if progressFill then progressFill.Visible=idle>0.001 end
			if progressFill and math.abs(progressFill.Size.X.Scale-idle)>0.01 then
				TS:Create(progressFill,TweenInfo.new(0.3,Enum.EasingStyle.Quad),{Size=UDim2.new(idle,0,1,0)}):Play()
			end
			if progressPct then progressPct.Text=math.floor(idle*100).."%" end
		end
	end
end)
function stopAutoSteal()
	if Conns.autoSteal then Conns.autoSteal:Disconnect();Conns.autoSteal=nil end
	if Conns.progress then Conns.progress:Disconnect();Conns.progress=nil end
	isStealing=false;StealState.active=false;StealState.phase="idle";resetProgressBar()
end
RunService.Stepped:Connect(function()
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and p.Character then
			for _,part in ipairs(p.Character:GetDescendants()) do
				if part:IsA("BasePart") then part.CanCollide=false end
			end
		end
	end
end)
SPD={MAX=250,lastHum=nil,shown=0,att=nil,force=nil}
SPD.clean=function()
	if SPD.force then pcall(function() SPD.force:Destroy() end);SPD.force=nil end
	if SPD.att then pcall(function() SPD.att:Destroy() end);SPD.att=nil end
end
SPD.destroyMover=function()
	SPD.clean()
	local char=LP.Character
	local root=char and char:FindFirstChild("HumanoidRootPart")
	if root then
		for _,n in ipairs({"SpeedLinearVelocity","SpeedAttachment","SpeedBodyVelocity","SH_SpeedLV","SH_SpeedAtt","SH_SpeedForce"}) do
			local o=root:FindFirstChild(n)
			if o then pcall(function() o:Destroy() end) end
		end
	end
end
LP.CharacterAdded:Connect(function()
	SPD.lastHum=nil
	SPD.shown=0
	lastMoveDir=Vector3.new(0,0,0)
	SPD.destroyMover()
end)
function applySpeedMethod(hrp,hum,dir,spd)
	if not hrp or not dir or spd<=0 then return end
	local current=hrp.Velocity
	hrp.Velocity=Vector3.new(dir.X*spd,current.Y,dir.Z*spd)
end
RunService.Heartbeat:Connect(function()
	local char=LP.Character
	if not char then SPD.shown=0;SPD.clean() return end
	local hum=char:FindFirstChildOfClass("Humanoid")
	local hrp=char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp then SPD.shown=0;SPD.clean() return end
	if hum~=SPD.lastHum then SPD.lastHum=hum;SPD.destroyMover() end
	local v=hrp.Velocity
	SPD.shown=Vector3.new(v.X,0,v.Z).Magnitude
	if hum.Health<=0 then return end
	if autoBatEnabled or autoLeftEnabled or autoRightEnabled or BT.enabled or dropActive then return end
	local st=hum:GetState()
	if hum.PlatformStand
		or st==Enum.HumanoidStateType.Physics
		or st==Enum.HumanoidStateType.Ragdoll
		or st==Enum.HumanoidStateType.FallingDown
		or st==Enum.HumanoidStateType.Seated then
		lastMoveDir=Vector3.new(0,0,0)
		return
	end
	local spd=math.clamp(getActiveMoveSpeed() or 0,0,SPD.MAX)
	local md=hum.MoveDirection
	local dir=nil
	if md.Magnitude>0.1 then
		dir=Vector3.new(md.X,0,md.Z).Unit
		lastMoveDir=dir
	elseif antiRagdollEnabled and lastMoveDir.Magnitude>0 then
		local anyHeld=false
		for key in pairs(MOVE_KEYS) do if UIS:IsKeyDown(key) then anyHeld=true;break end end
		if anyHeld then dir=lastMoveDir end
	end
	if not dir or spd<=0 then return end
	applySpeedMethod(hrp,hum,dir,spd)
	SPD.shown=spd
end)
RunService.RenderStepped:Connect(function()
	local char=LP.Character;if not char then return end
	local hrp=char:FindFirstChild("HumanoidRootPart");if not hrp then return end
	if speedLabel then speedLabel.Text=string.format("Speed: %.1f  |  Mode: %s",SPD.shown,resolveSpeedMode()) end
end)
alConn,arConn=nil,nil
alPhase,arPhase=1,1
function stopAutoLeft()
	if alConn then alConn:Disconnect();alConn=nil end;alPhase=1
	local char=LP.Character;if char then local h=char:FindFirstChildOfClass("Humanoid");if h then h:Move(Vector3.zero,false) end end
	if autoLeftSetVisual then autoLeftSetVisual(false) end
	if _updateMobileAutoLeft then _updateMobileAutoLeft(false) end
end
function stopAutoRight()
	if arConn then arConn:Disconnect();arConn=nil end;arPhase=1
	local char=LP.Character;if char then local h=char:FindFirstChildOfClass("Humanoid");if h then h:Move(Vector3.zero,false) end end
	if autoRightSetVisual then autoRightSetVisual(false) end
	if _updateMobileAutoRight then _updateMobileAutoRight(false) end
end
function startAutoLeft()
	if alConn then alConn:Disconnect() end;alPhase=1
	alConn=RunService.Heartbeat:Connect(function()
		if not autoLeftEnabled then return end
		if isWalkSpeedZero() then autoLeftEnabled=false;stopAutoLeft();if autoLeftSetVisual then autoLeftSetVisual(false) end return end
		local char=LP.Character;if not char then return end
		local hrp=char:FindFirstChild("HumanoidRootPart")
		local hum=char:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then return end
		if isRagdollState(hum) then hum:Move(Vector3.zero,false);return end
		local spd=getAutoPathSpeed()
		if alPhase==1 then
			local tgt=Vector3.new(AP_L1.X,hrp.Position.Y,AP_L1.Z)
			if (tgt-hrp.Position).Magnitude<1 then
				alPhase=2
				local d=AP_L2-hrp.Position;local mv=Vector3.new(d.X,0,d.Z).Unit
				hum:Move(mv,false);hrp.Velocity=Vector3.new(mv.X*spd,hrp.Velocity.Y,mv.Z*spd)
				return
			end
			local d=AP_L1-hrp.Position;local mv=Vector3.new(d.X,0,d.Z).Unit
			hum:Move(mv,false);hrp.Velocity=Vector3.new(mv.X*spd,hrp.Velocity.Y,mv.Z*spd)
		elseif alPhase==2 then
			local tgt=Vector3.new(AP_L2.X,hrp.Position.Y,AP_L2.Z)
			if (tgt-hrp.Position).Magnitude<1 then
				hum:Move(Vector3.zero,false);hrp.Velocity=Vector3.zero
				autoLeftEnabled=false;if alConn then alConn:Disconnect();alConn=nil end
				alPhase=1;if autoLeftSetVisual then autoLeftSetVisual(false) end;if _updateMobileAutoLeft then _updateMobileAutoLeft(false) end;return
			end
			local d=AP_L2-hrp.Position;local mv=Vector3.new(d.X,0,d.Z).Unit
			hum:Move(mv,false);hrp.Velocity=Vector3.new(mv.X*spd,hrp.Velocity.Y,mv.Z*spd)
		end
	end)
end
function startAutoRight()
	if arConn then arConn:Disconnect() end;arPhase=1
	arConn=RunService.Heartbeat:Connect(function()
		if not autoRightEnabled then return end
		if isWalkSpeedZero() then autoRightEnabled=false;stopAutoRight();if autoRightSetVisual then autoRightSetVisual(false) end return end
		local char=LP.Character;if not char then return end
		local hrp=char:FindFirstChild("HumanoidRootPart")
		local hum=char:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then return end
		if isRagdollState(hum) then hum:Move(Vector3.zero,false);return end
		local spd=getAutoPathSpeed()
		if arPhase==1 then
			local tgt=Vector3.new(AP_R1.X,hrp.Position.Y,AP_R1.Z)
			if (tgt-hrp.Position).Magnitude<1 then
				arPhase=2
				local d=AP_R2-hrp.Position;local mv=Vector3.new(d.X,0,d.Z).Unit
				hum:Move(mv,false);hrp.Velocity=Vector3.new(mv.X*spd,hrp.Velocity.Y,mv.Z*spd)
				return
			end
			local d=AP_R1-hrp.Position;local mv=Vector3.new(d.X,0,d.Z).Unit
			hum:Move(mv,false);hrp.Velocity=Vector3.new(mv.X*spd,hrp.Velocity.Y,mv.Z*spd)
		elseif arPhase==2 then
			local tgt=Vector3.new(AP_R2.X,hrp.Position.Y,AP_R2.Z)
			if (tgt-hrp.Position).Magnitude<1 then
				hum:Move(Vector3.zero,false);hrp.Velocity=Vector3.zero
				autoRightEnabled=false;if arConn then arConn:Disconnect();arConn=nil end
				arPhase=1;if autoRightSetVisual then autoRightSetVisual(false) end;if _updateMobileAutoRight then _updateMobileAutoRight(false) end;return
			end
			local d=AP_R2-hrp.Position;local mv=Vector3.new(d.X,0,d.Z).Unit
			hum:Move(mv,false);hrp.Velocity=Vector3.new(mv.X*spd,hrp.Velocity.Y,mv.Z*spd)
		end
	end)
end
ragdollTimerThread=nil
ragdollTimerRemaining=0
isRagdollActive=false
function updateRagdollTimer(duration)
	if ragdollTimerThread then pcall(function() task.cancel(ragdollTimerThread) end);ragdollTimerThread=nil end
	if duration<=0 then
		isRagdollActive=false
		if ragdollTimerLabel then ragdollTimerLabel.Text="" end
		return
	end
	isRagdollActive=true
	local startTime=tick()
	ragdollTimerRemaining=duration
	ragdollTimerThread=task.spawn(function()
		while isRagdollActive and ragdollTimerRemaining>0 do
			local remaining=math.max(0,duration-(tick()-startTime))
			ragdollTimerRemaining=remaining
			if ragdollTimerLabel then ragdollTimerLabel.Text=string.format("%.1fs",remaining) end
			if remaining<=0 then
				isRagdollActive=false
				if ragdollTimerLabel then ragdollTimerLabel.Text="" end
				break
			end
			task.wait(0.05)
		end
		ragdollTimerThread=nil
	end)
end
function setupRagdollTriggers(char)
	local hum=char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid",5)
	if not hum then return end
	hum.StateChanged:Connect(function(_,new)
		local isRag=(new==Enum.HumanoidStateType.Physics or new==Enum.HumanoidStateType.Ragdoll or new==Enum.HumanoidStateType.FallingDown)
		if isRag and not hum.PlatformStand then updateRagdollTimer(2.6) end
	end)
	hum:GetPropertyChangedSignal("PlatformStand"):Connect(function()
		if hum.PlatformStand then updateRagdollTimer(4.5) end
	end)
end
function setupSpeedIndicator(char)
	local head=char:WaitForChild("Head",5);if not head then return end
	local bb=Instance.new("BillboardGui",head)
	bb.Size=UDim2.new(0,250,0,82);bb.StudsOffset=Vector3.new(0,3.4,0);bb.AlwaysOnTop=true
	speedLabel=Instance.new("TextLabel",bb)
	speedLabel.Size=UDim2.new(1,0,0,37);speedLabel.Position=UDim2.fromOffset(0,0);speedLabel.BackgroundTransparency=1
	speedLabel.Text="Speed: 0.0  |  Mode: Normal";speedLabel.TextColor3=Color3.fromRGB(238,241,247);speedLabel.Font=Enum.Font.GothamBlack;speedLabel.TextSize=24
	speedLabel.TextXAlignment=Enum.TextXAlignment.Center;speedLabel.TextStrokeColor3=Color3.fromRGB(8,6,5);speedLabel.TextStrokeTransparency=.08
	local speedGrad=Instance.new("UIGradient",speedLabel)
	local function indicatorGradient()
		local d=THEME_DEFS[ACCENT_IDX]
		if d and d.name=="BLACK" then
			return ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(185,188,198)),ColorSequenceKeypoint.new(.5,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(205,208,216))})
		end
		local soft=ACCENT:Lerp(Color3.fromRGB(255,255,255),0.68)
		return ColorSequence.new({ColorSequenceKeypoint.new(0,ACCENT),ColorSequenceKeypoint.new(.5,soft),ColorSequenceKeypoint.new(1,ACCENT)})
	end
	speedGrad.Color=indicatorGradient()
	local discordLabel=Instance.new("TextLabel",bb)
	discordLabel.Size=UDim2.new(1,0,0,22);discordLabel.Position=UDim2.fromOffset(0,36);discordLabel.BackgroundTransparency=1
	discordLabel.Text="discord.gg/meowlduels";discordLabel.TextColor3=Color3.fromRGB(224,216,200);discordLabel.Font=Enum.Font.GothamBold;discordLabel.TextSize=17
	discordLabel.TextXAlignment=Enum.TextXAlignment.Center;discordLabel.TextStrokeColor3=Color3.fromRGB(8,6,5);discordLabel.TextStrokeTransparency=.12
	local discGrad=Instance.new("UIGradient",discordLabel);discGrad.Color=speedGrad.Color
	addThemeRefresher(function()
		if speedGrad and speedGrad.Parent then speedGrad.Color=indicatorGradient() end
		if discGrad and discGrad.Parent then discGrad.Color=indicatorGradient() end
	end)
	ragdollTimerLabel=Instance.new("TextLabel",bb)
	ragdollTimerLabel.Size=UDim2.new(1,0,0,20);ragdollTimerLabel.Position=UDim2.fromOffset(0,-18);ragdollTimerLabel.BackgroundTransparency=1
	ragdollTimerLabel.Text="";ragdollTimerLabel.TextColor3=Color3.fromRGB(255,255,255);ragdollTimerLabel.Font=Enum.Font.GothamBlack;ragdollTimerLabel.TextSize=16
	ragdollTimerLabel.TextStrokeColor3=Color3.fromRGB(8,6,5);ragdollTimerLabel.TextStrokeTransparency=.15
end
ragResetCooldown=0
function forceRagdollReset()
	local char=LP.Character;if not char then return end
	local hum=char:FindFirstChildOfClass("Humanoid")
	local root=char:FindFirstChild("HumanoidRootPart")
	if not hum or not root or hum.Health<=0 then return end
	pcall(function()
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		root.Velocity=Vector3.zero
		root.RotVelocity=Vector3.zero
		root.AssemblyLinearVelocity=Vector3.zero
		root.AssemblyAngularVelocity=Vector3.zero
		for _,obj in ipairs(char:GetDescendants()) do
			if obj:IsA("Motor6D") then obj.Enabled=true end
			if obj:IsA("Constraint") then obj.Enabled=true end
		end
		workspace.CurrentCamera.CameraSubject=hum
		local pm=LP.PlayerScripts:FindFirstChild("PlayerModule")
		if pm then
			local cm=require(pm:FindFirstChild("ControlModule"))
			if cm then cm:Enable() end
		end
		hum.AutoRotate=true
		hum.PlatformStand=false
		hum.Sit=false
	end)
end
function startAntiRagdoll()
	if Conns.antiRag then return end
	Conns.antiRag=RunService.Heartbeat:Connect(function()
		if not antiRagdollEnabled then return end
		local char=LP.Character;if not char then return end
		local hum=char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health<=0 then return end
		local st=hum:GetState()
		if st==Enum.HumanoidStateType.Physics or st==Enum.HumanoidStateType.Ragdoll or st==Enum.HumanoidStateType.FallingDown then
			local now=tick()
			if now-ragResetCooldown>0.15 then
				ragResetCooldown=now
				forceRagdollReset()
			end
		end
	end)
end
function stopAntiRagdoll()
	if Conns.antiRag then Conns.antiRag:Disconnect();Conns.antiRag=nil end
end
holdJumpPressed = false
holdJumpActive = false
function applyInfJumpBoost(boost)
	if not (infJumpEnabled or holdInfJumpEnabled) then return end
	local char=LP.Character;if not char then return end
	local root=char:FindFirstChild("HumanoidRootPart")
	if root then root.Velocity=Vector3.new(root.Velocity.X,boost,root.Velocity.Z) end
end
task.spawn(function()
	local pg=LP:WaitForChild("PlayerGui",10)
	if not pg then return end
	local function hookJumpButton(btn)
		if btn:IsA("GuiButton") and btn.Name=="JumpButton" and not btn:GetAttribute("InfJumpHooked") then
			btn:SetAttribute("InfJumpHooked",true)
			btn.MouseButton1Down:Connect(function()
				if infJumpEnabled or holdInfJumpEnabled then holdJumpPressed=true end
			end)
			btn.MouseButton1Up:Connect(function() holdJumpPressed=false end)
			btn.MouseLeave:Connect(function() holdJumpPressed=false end)
		end
	end
	for _,d in ipairs(pg:GetDescendants()) do pcall(hookJumpButton,d) end
	pg.DescendantAdded:Connect(function(d) pcall(hookJumpButton,d) end)
end)
UIS.JumpRequest:Connect(function()
	if infJumpEnabled then
		holdJumpPressed=true
		applyInfJumpBoost(50)
		task.delay(0.08,function() if not holdInfJumpEnabled then holdJumpPressed=false end end)
	end
end)
UIS.InputBegan:Connect(function(input,gpe)
	if gpe then return end
	if not (infJumpEnabled or holdInfJumpEnabled) then return end
	if input.UserInputType==Enum.UserInputType.Keyboard and input.KeyCode==Enum.KeyCode.Space then
		holdJumpPressed=true
	end
end)
UIS.InputEnded:Connect(function(input)
	if input.UserInputType==Enum.UserInputType.Keyboard and input.KeyCode==Enum.KeyCode.Space then
		holdJumpPressed=false
	elseif input.UserInputType==Enum.UserInputType.Touch then
		holdJumpPressed=false
	end
end)
RunService.Heartbeat:Connect(function()
	if not holdInfJumpEnabled then holdJumpActive=false;return end
	local char=LP.Character;if not char then return end
	local root=char:FindFirstChild("HumanoidRootPart")
	local hum=char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end
	local isJumpHeld=holdJumpPressed or UIS:IsKeyDown(Enum.KeyCode.Space) or hum.Jump==true
	holdJumpActive=isJumpHeld
	local vel=root.Velocity
	if isJumpHeld and vel.Y<35 then
		root.Velocity=Vector3.new(vel.X,55,vel.Z)
	end
	vel=root.Velocity
	if vel.Y<-120 then
		root.Velocity=Vector3.new(vel.X,-120,vel.Z)
	end
end)
function startUnwalk()
	local c=LP.Character;if not c then return end
	local hum=c:FindFirstChildOfClass("Humanoid")
	if hum then for _,t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end end
	local anim=c:FindFirstChild("Animate")
	if anim then unwalkSavedAnimate=anim:Clone();anim:Destroy() end
end
function stopUnwalk()
	local c=LP.Character
	if c and unwalkSavedAnimate then unwalkSavedAnimate:Clone().Parent=c;unwalkSavedAnimate=nil end
end
_wfConns={}
function runDrop()
	if dropActive then return end
	if isWalkSpeedZero() then return end
	local char=LP.Character
	local hrp=char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	dropActive=true
	task.spawn(function()
		pcall(function()
			hrp:ApplyImpulse(Vector3.new(0,250*hrp:GetMass(),0))
		end)
		task.wait(0.25)
		if hrp and hrp.Parent then
			local pos=hrp.Position
			hrp.CFrame=CFrame.new(pos.X,-7,pos.Z)
			hrp.Velocity=Vector3.new(0,0,0)
		end
		dropActive=false
	end)
end
function doAutoTPDown(force)
	local char=LP.Character;if not char then return end
	local hrp=char:FindFirstChild("HumanoidRootPart");if not hrp then return end
	local hum2=char:FindFirstChildOfClass("Humanoid");if not hum2 then return end
	if not force then
		if hum2.FloorMaterial~=Enum.Material.Air then return end
		if hrp.Position.Y<autoTPHeight then return end
	end
	hrp.CFrame=CFrame.new(hrp.Position.X,-7.00,hrp.Position.Z)*CFrame.Angles(0,select(2,hrp.CFrame:ToEulerAnglesYXZ()),0)
	hrp.Velocity=Vector3.zero
end
function startAutoTP()
	if autoTPConn then task.cancel(autoTPConn);autoTPConn=nil end
	autoTPConn=task.spawn(function()
		while autoTPEnabled do
			task.wait(0.1)
			pcall(function() doAutoTPDown(false) end)
		end
	end)
end
function stopAutoTP()
	autoTPEnabled=false
	if autoTPConn then task.cancel(autoTPConn);autoTPConn=nil end
end
function runTPFloor()
	pcall(function() doAutoTPDown(true) end)
end
BT.range=10
BT.hitCd=0.04
function BT.getBat()
	local char=LP.Character
	if not char then return nil end
	local tool=char:FindFirstChild("Bat")
	if tool then return tool end
	local bp=LP:FindFirstChild("Backpack")
	if bp then
		tool=bp:FindFirstChild("Bat")
		if tool then
			local hum=char:FindFirstChildOfClass("Humanoid")
			if hum then pcall(function() hum:EquipTool(tool) end) else tool.Parent=char end
			return tool
		end
	end
	return nil
end
function BT.hit(targetPart)
	if BT.cooling then return end
	BT.cooling=true
	pcall(function()
		local bat=BT.getBat()
		if bat then
			bat:Activate()
			local handle=bat:FindFirstChild("Handle")
			if handle and targetPart and firetouchinterest then
				firetouchinterest(handle,targetPart,0)
				firetouchinterest(handle,targetPart,1)
			end
			local ev=bat:FindFirstChildWhichIsA("RemoteEvent",true)
			if ev then pcall(function() ev:FireServer() end) end
			task.delay(0.018,function() if bat and bat.Parent then pcall(function() bat:Activate() end) end end)
		end
	end)
	task.delay(BT.hitCd,function() BT.cooling=false end)
end
function BT.alive(p)
	local c=p and p.Character
	if not c then return nil end
	local h=c:FindFirstChildOfClass("Humanoid")
	local r=c:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health>0 then return r,h end
	return nil
end
function BT.ping()
	local ok,v=pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()/1000
	end)
	if ok and type(v)=="number" then return math.clamp(v,0,0.4) end
	return 0.08
end
BT.vhist={}
function BT.track(part)
	local now=os.clock()
	local pos=part.Position
	local h=BT.vhist[part]
	local v=part.AssemblyLinearVelocity
	local acc=Vector3.zero
	if h then
		local dt=now-h.t
		if dt>0.004 and dt<0.5 then
			local measured=(pos-h.p)/dt
			if measured.Magnitude<180 then
				local blend=math.clamp(dt*12,0.2,0.85)
				v=(h.v or v):Lerp(measured,blend)
			end
			acc=(v-(h.v or v))/dt
			if acc.Magnitude>220 then acc=acc.Unit*220 end
			acc=(h.a or Vector3.zero):Lerp(acc,0.35)
		else
			v=h.v or v
			acc=h.a or Vector3.zero
		end
	end
	BT.vhist[part]={t=now,p=pos,v=v,a=acc}
	return v,acc
end
function BT.predict(part,t)
	local v,a=BT.track(part)
	local flat=Vector3.new(v.X,0,v.Z)
	if flat.Magnitude>110 then flat=flat.Unit*110 end
	local fa=Vector3.new(a.X,0,a.Z)
	local aScale=math.clamp(1-t*2,0.25,1)
	return part.Position+flat*t+fa*(0.5*t*t*aScale)+Vector3.new(0,v.Y*t*0.4,0)
end
function BT.score(hrp,tr)
	local d=(hrp.Position-tr.Position)
	local flat=Vector3.new(d.X,0,d.Z).Magnitude
	return flat+math.abs(d.Y)*0.65
end
function BT.closest(hrp)
	if BT.target and BT.target.Parent then
		local currentRoot=BT.alive(BT.target)
		if currentRoot and BT.score(hrp,currentRoot)<=BT.stick then return BT.target,BT.score(hrp,currentRoot) end
	end
	local cp,cd=nil,math.huge
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP then
			local tr=BT.alive(p)
			if tr then
				local d=BT.score(hrp,tr)
				if d<cd then cd=d cp=p end
			end
		end
	end
	return cp,cd
end
function BT.setState(on)
	BT.enabled=on==true
	if not BT.enabled then
		BT.target=nil
		BT.side=nil
		BT.cooling=false
		local char=LP.Character
		local hrp=char and char:FindFirstChild("HumanoidRootPart")
		local hum=char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.AutoRotate=true end
		if hrp then hrp.AssemblyLinearVelocity=Vector3.new(0,hrp.AssemblyLinearVelocity.Y,0) end
	end
end
function BT.toggle(force)
	local want=force
	if want==nil then want=not BT.enabled end
	BT.setState(want)
	if BT.setVisual then BT.setVisual(BT.enabled) end
	if BT.mobile then BT.mobile(BT.enabled) end
end
RunService.Heartbeat:Connect(function()
	if not BT.enabled then return end
	local char=LP.Character
	if not char then return end
	local hum=char:FindFirstChildOfClass("Humanoid")
	local hrp=char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health<=0 then return end
	local target=BT.closest(hrp)
	if not target then BT.target=nil return end
	local tr,thum=BT.alive(target)
	if not tr then BT.target=nil return end
	BT.target=target
	local targetPart=tr.Parent and (tr.Parent:FindFirstChild("UpperTorso") or tr.Parent:FindFirstChild("Torso") or tr)
	pcall(function()
		if sethiddenproperty then sethiddenproperty(hrp,"PhysicsRepRootPart",tr) end
	end)
	local ping=BT.ping()
	local lead=math.clamp(ping*0.58+0.025,0.03,0.115)
	local targetVelocity=tr.AssemblyLinearVelocity
	pcall(function() targetVelocity=select(1,BT.track(tr)) end)
	local flatVelocity=Vector3.new(targetVelocity.X,0,targetVelocity.Z)
	if flatVelocity.Magnitude>80 then flatVelocity=flatVelocity.Unit*80 end
	local basePosition=targetPart and targetPart.Position or tr.Position
	local predicted=basePosition+flatVelocity*lead+Vector3.new(0,math.clamp(targetVelocity.Y*lead*0.12,-0.45,0.45),0)
	local head=tr.Parent and tr.Parent:FindFirstChild("Head")
	local vertical=(targetPart and targetPart~=tr) and 0 or BT.height
	if targetPart==tr and head then vertical=math.clamp((head.Position.Y-tr.Position.Y)*0.35,0.2,1.2) end
	local aim=predicted+Vector3.new(0,vertical,0)
	local travelDir
	if flatVelocity.Magnitude>2.2 then
		travelDir=flatVelocity.Unit
	else
		travelDir=Vector3.new(tr.CFrame.LookVector.X,0,tr.CFrame.LookVector.Z)
		if travelDir.Magnitude<0.05 then travelDir=Vector3.new(0,0,-1) else travelDir=travelDir.Unit end
	end
	local standOff=(tonumber(BT.offset) or 1.05)+math.clamp(flatVelocity.Magnitude*0.004,0,0.16)
	local spot=predicted-travelDir*standOff+Vector3.new(0,-0.15,0)
	local lookTarget=aim
	if (lookTarget-spot).Magnitude<0.05 then lookTarget=spot+travelDir end
	hrp.CFrame=CFrame.lookAt(spot,lookTarget)
	hrp.AssemblyLinearVelocity=Vector3.zero
	hrp.AssemblyAngularVelocity=Vector3.zero
	hum.AutoRotate=false
	local toT=(predicted-hrp.Position)
	local dist=toT.Magnitude
	local look=hrp.CFrame.LookVector
	local aligned=dist<0.01 or look:Dot(toT.Unit)>0.82
	if aligned and dist<=BT.range then BT.hit(targetPart) end
end)
function mirrorTPAimbotActive()
	return autoBatEnabled==true or bypassAimbotEnabled==true or (BT and BT.enabled==true)
end
function mirrorTPTeleportDown()
	local char=LP.Character
	local root=char and char:FindFirstChild("HumanoidRootPart")
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health<=0 then return end
	local now=tick()
	if now-(mirrorTPLastTeleport or 0)<0.08 then return end
	mirrorTPLastTeleport=now
	local _,yaw=root.CFrame:ToEulerAnglesYXZ()
	local y=(MIRROR_TP_DOWN_Y or -7)+(math.random()*0.6-0.3)
	root.CFrame=CFrame.new(root.Position.X,y,root.Position.Z)*CFrame.Angles(0,yaw,0)
	root.AssemblyLinearVelocity=Vector3.new((math.random()-0.5)*0.4,0,(math.random()-0.5)*0.4)
end
RunService.Heartbeat:Connect(function()
	if not mirrorTPDownEnabled or not mirrorTPAimbotActive() then
		if next(mirrorTPPreviousY) then table.clear(mirrorTPPreviousY) end
		return
	end
	for _,plr in ipairs(Players:GetPlayers()) do
		if plr~=LP and plr.Character then
			local root=plr.Character:FindFirstChild("HumanoidRootPart")
			if root then
				local currentY=root.Position.Y
				local previousY=mirrorTPPreviousY[plr.UserId]
				if previousY and previousY-currentY>=(MIRROR_TP_DROP_THRESHOLD or 3) then
					pcall(mirrorTPTeleportDown)
					table.clear(mirrorTPPreviousY)
					return
				end
				mirrorTPPreviousY[plr.UserId]=currentY
			end
		end
	end
end)
function setMirrorTPDown(enabled)
	mirrorTPDownEnabled=enabled==true
	if not mirrorTPDownEnabled then table.clear(mirrorTPPreviousY) end
	if setMirrorTPVisual then setMirrorTPVisual(mirrorTPDownEnabled) end
end
function adProtect(char)
	if not char then return end
	local hum=char:WaitForChild("Humanoid",5)
	if not hum then return end
	hum.MaxHealth=math.huge
	hum.Health=math.huge
	table.insert(AD_conns,hum.StateChanged:Connect(function(_,new)
		if not antiDieEnabled then return end
		if new==Enum.HumanoidStateType.Dead then
			hum.Health=math.huge
			hum:SetStateEnabled(Enum.HumanoidStateType.Dead,false)
		end
	end))
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead,false)
	table.insert(AD_conns,hum:GetPropertyChangedSignal("Health"):Connect(function()
		if not antiDieEnabled then return end
		if hum.Health<hum.MaxHealth then hum.Health=math.huge end
	end))
	if AD_heart then AD_heart:Disconnect() end
	AD_heart=RunService.Heartbeat:Connect(function()
		if not antiDieEnabled then return end
		if hum and hum.Parent and hum.Health<hum.MaxHealth then hum.Health=math.huge end
	end)
end
function startAntiDie()
	for _,c in ipairs(AD_conns) do pcall(function() c:Disconnect() end) end
	AD_conns={}
	if AD_heart then AD_heart:Disconnect();AD_heart=nil end
	if AD_charAdded then AD_charAdded:Disconnect();AD_charAdded=nil end
	adProtect(LP.Character)
	AD_charAdded=LP.CharacterAdded:Connect(function(c)
		if not antiDieEnabled then return end
		task.wait(0.1)
		for _,c2 in ipairs(AD_conns) do pcall(function() c2:Disconnect() end) end
		AD_conns={}
		adProtect(c)
	end)
end
function stopAntiDie()
	for _,c in ipairs(AD_conns) do pcall(function() c:Disconnect() end) end
	AD_conns={}
	if AD_heart then AD_heart:Disconnect();AD_heart=nil end
	if AD_charAdded then AD_charAdded:Disconnect();AD_charAdded=nil end
	local char=LP.Character
	if char then
		local hum=char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:SetStateEnabled(Enum.HumanoidStateType.Dead,true)
			hum.MaxHealth=100
			hum.Health=100
		end
	end
end
defLightBrightness,defLightClock,defLightAmbient = nil,nil,nil
function enableStretchRez()
	stretchRezEnabled=true
	pcall(function() RunService:UnbindFromRenderStep(STRETCH_BIND_NAME) end)
	pcall(function()
		RunService:BindToRenderStep(STRETCH_BIND_NAME,Enum.RenderPriority.Last.Value-1,function()
			if not stretchRezEnabled then return end
			local cam=workspace.CurrentCamera
			local amount=math.clamp(tonumber(STRETCH_REZ_VALUE) or 0.8,0.1,3)
			if cam then
				cam.CFrame=cam.CFrame*CFrame.new(0,0,0,1,0,0,0,amount,0,0,0,1)
			end
		end)
	end)
end
function disableStretchRez()
	stretchRezEnabled=false
	pcall(function() RunService:UnbindFromRenderStep(STRETCH_BIND_NAME) end)
	if stretchRezConn then stretchRezConn:Disconnect();stretchRezConn=nil end
	applyFov()
end
fovConn=nil
function applyFov()
	if fovConn then fovConn:Disconnect();fovConn=nil end
	if not (FOV_ON and FOV_VALUE>0) then
		workspace.CurrentCamera.FieldOfView=70
		return
	end
	workspace.CurrentCamera.FieldOfView=FOV_VALUE
	fovConn=RunService.RenderStepped:Connect(function()
		if not (FOV_ON and FOV_VALUE>0) then fovConn:Disconnect();fovConn=nil;return end
		workspace.CurrentCamera.FieldOfView=FOV_VALUE
	end)
end
setUserFov=function(v)
	FOV_VALUE=v
	applyFov()
end
setFovEnabled=function(on)
	FOV_ON=on==true
	applyFov()
end
SKY_PRESETS_LIST={"Off","Night","Aurora","Sunset","Galaxy","Sakura"}
SKY_PRESETS={
	["Off"]={kind="off"},
	["Stars"]={clock=22,brightness=2,ambient={110,100,130},outAmb={120,110,140}},
	["Night"]={clock=22,brightness=2,ambient={110,100,130},outAmb={120,110,140}},
	["Aurora"]={clock=14,brightness=3,ambient={150,120,150},outAmb={160,130,150}},
	["Sunset"]={clock=17.2,brightness=2.5,ambient={170,120,100},outAmb={180,130,110}},
	["Galaxy"]={clock=0,brightness=1.5,ambient={70,60,100},outAmb={80,70,110}},
	["Sakura"]={clock=11,brightness=3.5,ambient={170,150,160},outAmb={180,160,170}}
}
SKY_IDS={["Night"]="108833569408973",["Aurora"]="112634216578072",["Sunset"]="81856562437867",["Galaxy"]="100117256146719",["Sakura"]="123941806746131"}
applyCustomSky=function(mode)
	for _,v in ipairs(Lighting:GetChildren()) do
		if v:GetAttribute("_CursedSky") then pcall(function() v:Destroy() end) end
	end
	local preset=SKY_PRESETS[mode]
	if not preset or preset.kind=="off" then
		pcall(function()
			Lighting.Brightness=defLightBrightness or 2
			Lighting.ClockTime=defLightClock or 14
			if defLightAmbient then Lighting.Ambient=defLightAmbient end
		end)
		return
	end
	if not defLightBrightness then
		defLightBrightness=Lighting.Brightness;defLightClock=Lighting.ClockTime;defLightAmbient=Lighting.Ambient
	end
	pcall(function()
		Lighting.ClockTime=preset.clock or 14
		Lighting.Brightness=preset.brightness or 2
		if preset.ambient then Lighting.Ambient=Color3.fromRGB(preset.ambient[1],preset.ambient[2],preset.ambient[3]) end
		if preset.outAmb then Lighting.OutdoorAmbient=Color3.fromRGB(preset.outAmb[1],preset.outAmb[2],preset.outAmb[3]) end
		local sky=Instance.new("Sky")
		sky:SetAttribute("_CursedSky",true)
		sky.StarCount=(mode=="Galaxy") and 10000 or ((mode=="Stars") and 4000 or 2000)
		local id=SKY_IDS[mode]
		if id and id~="" then
			local url="rbxassetid://"..id
			sky.SkyboxFt=url;sky.SkyboxBk=url;sky.SkyboxLf=url
			sky.SkyboxRt=url;sky.SkyboxUp=url;sky.SkyboxDn=url
		end
		sky.Parent=Lighting
		local atm=Instance.new("Atmosphere")
		atm:SetAttribute("_CursedSky",true)
		atm.Density=0.3;atm.Color=Lighting.Ambient;atm.Decay=Lighting.OutdoorAmbient
		atm.Parent=Lighting
	end)
end
function isCursedWear(obj)
	local n=obj
	while n and n~=workspace do
		if typeof(n)=="Instance" and tostring(n.Name):sub(1,3)=="CH_" then return true end
		n=n.Parent
	end
	return false
end
function applyAntiLagDerender(obj)
	if isCursedWear(obj) then return end
	pcall(function()
		if obj:IsA("Accessory") or obj:IsA("Hat") then obj:Destroy()
		elseif obj:IsA("BasePart") then obj.Material=Enum.Material.Plastic;obj.Reflectance=0;obj.CastShadow=false
		elseif obj:IsA("Decal") or obj:IsA("Texture") then obj.Transparency=1
		elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then obj.Enabled=false
		elseif obj:IsA("AnimationController") or obj:IsA("Animator") then
			for _,t in ipairs(obj:GetPlayingAnimationTracks()) do pcall(function() t:Stop(0) end) end
		end
	end)
end
function enableAntiLag()
	removeAccessoriesEnabled=true
	antiLagEnabled=true
	defLightBrightness=defLightBrightness or Lighting.Brightness
	defLightClock=defLightClock or Lighting.ClockTime
	defLightAmbient=defLightAmbient or Lighting.OutdoorAmbient
	Lighting.GlobalShadows=false;Lighting.FogEnd=1e10;Lighting.Brightness=1
	Lighting.EnvironmentDiffuseScale=0;Lighting.EnvironmentSpecularScale=0
	for _,e in pairs(Lighting:GetChildren()) do
		pcall(function()
			if e:IsA("BlurEffect") or e:IsA("SunRaysEffect") or e:IsA("ColorCorrectionEffect") or e:IsA("BloomEffect") or e:IsA("DepthOfFieldEffect") then e.Enabled=false end
		end)
	end
	for _,obj in ipairs(workspace:GetDescendants()) do applyAntiLagDerender(obj) end
	task.delay(0.2,function() pcall(applyAvatarLooks) end)
	if antiLagDescConn then antiLagDescConn:Disconnect() end
	antiLagDescConn=workspace.DescendantAdded:Connect(function(obj)
		if removeAccessoriesEnabled then applyAntiLagDerender(obj) end
	end)
end
function disableAntiLag()
	removeAccessoriesEnabled=false
	antiLagEnabled=false
	if antiLagDescConn then antiLagDescConn:Disconnect();antiLagDescConn=nil end
	pcall(function()
		if defLightBrightness then Lighting.Brightness=defLightBrightness end
		if defLightClock then Lighting.ClockTime=defLightClock end
		if defLightAmbient then Lighting.OutdoorAmbient=defLightAmbient end
		Lighting.ExposureCompensation=0
	end)
end
function findMedusa()
	local c=LP.Character;if not c then return nil end
	for _,t in ipairs(c:GetChildren()) do if t:IsA("Tool") then local n=t.Name:lower();if n:find("medusa") or n:find("head") or n:find("stone") then return t end end end
	local bp=LP:FindFirstChild("Backpack")
	if bp then for _,t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then local n=t.Name:lower();if n:find("medusa") or n:find("head") or n:find("stone") then return t end end end end
	return nil
end
function useMedusaCounter()
	if medusaDebounce then return end;if tick()-medusaLastUsed<MEDUSA_COOLDOWN then return end
	local c=LP.Character;if not c then return end;medusaDebounce=true
	local med=findMedusa();if not med then medusaDebounce=false;return end
	if med.Parent~=c then local hum2=c:FindFirstChildOfClass("Humanoid");if hum2 then hum2:EquipTool(med) end end
	pcall(function() med:Activate() end);medusaLastUsed=tick();medusaDebounce=false
end
function onAnchorChanged(part)
	return part:GetPropertyChangedSignal("Anchored"):Connect(function()
		if part.Anchored and part.Transparency==1 then
			if medusaAutoResetEnabled then cursedInstaReset()
			elseif medusaCounterEnabled then useMedusaCounter() end
		end
	end)
end
function setupMedusa(char)
	for _,c in pairs(Conns.anchor) do pcall(function() c:Disconnect() end) end;Conns.anchor={}
	if not char then return end
	for _,part in ipairs(char:GetDescendants()) do if part:IsA("BasePart") then table.insert(Conns.anchor,onAnchorChanged(part)) end end
	table.insert(Conns.anchor,char.DescendantAdded:Connect(function(part)
		if part:IsA("BasePart") then table.insert(Conns.anchor,onAnchorChanged(part)) end
	end))
end
function stopMedusaCounter()
	for _,c in pairs(Conns.anchor) do pcall(function() c:Disconnect() end) end;Conns.anchor={}
end
BAT_COUNTER_SLAP_LIST={"Bat","Slap","Iron Slap","Gold Slap","Diamond Slap","Emerald Slap","Ruby Slap","Dark Matter Slap","Flame Slap","Nuclear Slap","Galaxy Slap","Glitched Slap"}
function findBatForCounter()
	local c=LP.Character;if not c then return nil end
	local bp=LP:FindFirstChildOfClass("Backpack")
	for _,name in ipairs(BAT_COUNTER_SLAP_LIST) do
		local t=c:FindFirstChild(name) or (bp and bp:FindFirstChild(name));if t then return t end
	end
	for _,ch in ipairs(c:GetChildren()) do if ch:IsA("Tool") and ch.Name:lower():find("bat") then return ch end end
	if bp then for _,ch in ipairs(bp:GetChildren()) do if ch:IsA("Tool") and ch.Name:lower():find("bat") then return ch end end end
	return nil
end
function swingBatForCounter(bat,char)
	local hum2=char:FindFirstChildOfClass("Humanoid")
	if bat.Parent~=char then if hum2 then pcall(function() hum2:EquipTool(bat) end) end;task.wait(0.05) end
	local remote=bat:FindFirstChildOfClass("RemoteEvent") or bat:FindFirstChildOfClass("RemoteFunction")
	if remote and remote:IsA("RemoteEvent") then
		pcall(function() remote:FireServer() end);task.wait(0.15);pcall(function() remote:FireServer() end)
	else pcall(function() bat:Activate() end);task.wait(0.15);pcall(function() bat:Activate() end) end
end
startBatCounter=function()
	if Conns.batCounter then return end
	Conns.batCounter=RunService.Heartbeat:Connect(function()
		if not batCounterEnabled then return end
		if batCounterDebounce then return end
		local char=LP.Character;if not char then return end
		local hum2=char:FindFirstChildOfClass("Humanoid");if not hum2 then return end
		local st=hum2:GetState()
		if st==Enum.HumanoidStateType.Physics or st==Enum.HumanoidStateType.Ragdoll or st==Enum.HumanoidStateType.FallingDown then
			batCounterDebounce=true
			task.spawn(function()
				local bat=findBatForCounter()
				if bat then swingBatForCounter(bat,char) end
				task.wait(0.5);batCounterDebounce=false
			end)
		end
	end)
end
stopBatCounter=function()
	if Conns.batCounter then Conns.batCounter:Disconnect();Conns.batCounter=nil end
	batCounterDebounce=false
end
function getAutoBatTarget()
	local root=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local now=tick()
	if now-_autoBatLastScan<=0.1 and _autoBatTarget and _autoBatTarget.Parent then
		local hum=_autoBatTarget.Parent:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health>0 then return _autoBatTarget end
	end
	_autoBatLastScan=now
	_autoBatTarget=nil
	local closest,minDist=nil,math.huge
	for _,plr in ipairs(Players:GetPlayers()) do
		if plr~=LP and plr.Character then
			local tRoot=plr.Character:FindFirstChild("HumanoidRootPart")
			local hum=plr.Character:FindFirstChildOfClass("Humanoid")
			if tRoot and hum and hum.Health>0 then
				local dist=(tRoot.Position-root.Position).Magnitude
				if dist<minDist then minDist=dist;closest=tRoot end
			end
		end
	end
	_autoBatTarget=closest
	return _autoBatTarget
end
resetAutoBatMotion=function()
	local char=LP.Character
	local hrp=char and char:FindFirstChild("HumanoidRootPart")
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	if hrp then hrp.AssemblyLinearVelocity=hrp.AssemblyLinearVelocity*0.3;hrp.AssemblyAngularVelocity=Vector3.zero end
	if hum then hum.AutoRotate=true end
end
_autoTPWasEnabled=false
function enableAutoBat()
	if autoLeftEnabled then autoLeftEnabled=false;if autoLeftSetVisual then autoLeftSetVisual(false) end;stopAutoLeft() end
	if autoRightEnabled then autoRightEnabled=false;if autoRightSetVisual then autoRightSetVisual(false) end;stopAutoRight() end
	if autoTPEnabled then _autoTPWasEnabled=true;stopAutoTP();if setAutoTPVisual then setAutoTPVisual(false) end else _autoTPWasEnabled=false end
	autoSwingEnabled=true
	if setAutoSwingVisual then setAutoSwingVisual(true) end
	autoBatEquippedThisRun=false
	autoBatEnabled=true
end
function disableAutoBat()
	autoBatEnabled=false
	autoBatEquippedThisRun=false
	local char=LP.Character
	if char then
		local hum2=char:FindFirstChildOfClass("Humanoid")
		if hum2 then hum2.AutoRotate=true end
	end
	if resetAutoBatMotion then resetAutoBatMotion() end
	if _autoTPWasEnabled then
		_autoTPWasEnabled=false;autoTPEnabled=true
		if setAutoTPVisual then setAutoTPVisual(true) end;startAutoTP()
	end
end
function queueAutoLeftStart()
	if safeModeTryStart and not safeModeTryStart() then autoLeftEnabled=false;if autoLeftSetVisual then autoLeftSetVisual(false) end;return end
	autoLeftEnabled=true
	if autoRightEnabled then autoRightEnabled=false;if autoRightSetVisual then autoRightSetVisual(false) end;stopAutoRight() end
	if autoBatEnabled then disableAutoBat();if autoBatSetVisual then autoBatSetVisual(false) end end
	startAutoLeft()
end
function queueAutoRightStart()
	if safeModeTryStart and not safeModeTryStart() then autoRightEnabled=false;if autoRightSetVisual then autoRightSetVisual(false) end;return end
	autoRightEnabled=true
	if autoLeftEnabled then autoLeftEnabled=false;if autoLeftSetVisual then autoLeftSetVisual(false) end;stopAutoLeft() end
	if autoBatEnabled then disableAutoBat();if autoBatSetVisual then autoBatSetVisual(false) end end
	startAutoRight()
end
safeModeEnabled = false
SAFE_BLOCKED_TOOLS = {bat=true,slap=true,sword=true,gun=true,pistol=true,rifle=true,medusa=true,hammer=true,axe=true,knife=true,katana=true,blade=true,fist=true}
function safeModeCountdownNumber(text)
	local t=tostring(text or ""):upper():gsub("^%s+",""):gsub("%s+$","")
	if t=="GO" or t=="START" or t=="READY" then return true end
	local n=tonumber(t)
	return n~=nil and n>=0 and n<=10
end
function safeModeCountdownLabel()
	local ok,label=pcall(function()
		local pg=LP:FindFirstChild("PlayerGui");if not pg then return nil end
		local top=pg:FindFirstChild("DuelsMachineTopFrame");if not top then return nil end
		local inner=top:FindFirstChild("DuelsMachineTopFrame");if not inner then return nil end
		local timer=inner:FindFirstChild("Timer");if not timer then return nil end
		return timer:FindFirstChild("Label")
	end)
	return (ok and label) or nil
end
function safeModeInDuelCountdown()
	local label=safeModeCountdownLabel()
	return (label and safeModeCountdownNumber(label.Text)) or false
end
function safeModeHoldingBrainrot()
	local ok,val=pcall(function() return LP:GetAttribute("Stealing") end)
	if ok and val==true then return true end
	local ok2,val2=pcall(function() return LP:GetAttribute("AntiKick") end)
	if ok2 and val2==true then return true end
	local char=LP.Character
	if not char then return false end
	local ok3,val3=pcall(function() return char:GetAttribute("Stealing") end)
	if ok3 and val3==true then return true end
	for _,name in ipairs({"Carrying","IsCarrying","Grabbed","Holding","StealHold","HasGrab"}) do
		local v=char:FindFirstChild(name,true)
		if v then
			if v:IsA("BoolValue") and v.Value then return true end
			if v:IsA("ObjectValue") and v.Value then return true end
			if v:IsA("StringValue") and v.Value~="" then return true end
		end
	end
	for _,child in ipairs(char:GetChildren()) do
		if child:IsA("Model") and child:FindFirstChildWhichIsA("BasePart",true) then
			local n=child.Name:lower()
			if n:find("brainrot") or n:find("animal") or n:find("carry") or n:find("grab") or n:find("steal") or n:find("hold") then return true end
		end
	end
	if isCarryingAnimal and isCarryingAnimal() then return true end
	return false
end
function safeModeIsLocked()
	if not safeModeEnabled then return false end
	return safeModeInDuelCountdown() or safeModeHoldingBrainrot()
end
function safeModeForceStop()
	if bypassAimbotEnabled and stopVynxBypass then stopVynxBypass();if autoBatSetVisual then autoBatSetVisual(false) end end
	if autoBatEnabled then disableAutoBat();if autoBatSetVisual then autoBatSetVisual(false) end end
	if autoLeftEnabled then autoLeftEnabled=false;if autoLeftSetVisual then autoLeftSetVisual(false) end;stopAutoLeft() end
	if autoRightEnabled then autoRightEnabled=false;if autoRightSetVisual then autoRightSetVisual(false) end;stopAutoRight() end
	if autoSwingEnabled then autoSwingEnabled=false;if setAutoSwingVisual then setAutoSwingVisual(false) end end
	if BT and BT.enabled then BT.toggle(false);if BT.setVisual then BT.setVisual(false) end end
end
function safeModeTryStart()
	if safeModeIsLocked() then safeModeForceStop();return false end
	return true
end
RunService.Heartbeat:Connect(function()
	if safeModeEnabled and safeModeIsLocked() then safeModeForceStop() end
end)
RunService.Heartbeat:Connect(function()
	forceDisableOnZeroSpeed()
end)
function queueAutoBatStart()
	if autoLeftEnabled then autoLeftEnabled=false;if autoLeftSetVisual then autoLeftSetVisual(false) end;stopAutoLeft() end
	if autoRightEnabled then autoRightEnabled=false;if autoRightSetVisual then autoRightSetVisual(false) end;stopAutoRight() end
	enableAutoBat()
end
RunService.Heartbeat:Connect(function()
	if not autoBatEnabled then return end
	if isWalkSpeedZero() then disableAutoBat();if autoBatSetVisual then autoBatSetVisual(false) end return end
	local char=LP.Character
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	local root=char and char:FindFirstChild("HumanoidRootPart")
	if not root or not hum then return end
	if not autoBatEquippedThisRun then
		autoBatEquippedThisRun=true
		if not char:FindFirstChildOfClass("Tool") then
			local bp=LP:FindFirstChildOfClass("Backpack") or LP:FindFirstChild("Backpack")
			local bpBat=bp and bp:FindFirstChild("Bat")
			if bpBat then pcall(function() hum:EquipTool(bpBat) end) end
		end
	end
	local target=getAutoBatTarget()
	if target then
		local targetVel=target.AssemblyLinearVelocity
		pcall(function() targetVel=select(1,BT.track(target)) end)
		local pingLead=0.06
		pcall(function()
			local v=Stats.Network.ServerStatsItem["Data Ping"]:GetValue()/1000
			if type(v)=="number" then pingLead=math.clamp(v,0.02,0.25) end
		end)
		local gap=(target.Position-root.Position).Magnitude
		local lead=math.clamp(pingLead+gap/(AUTO_BAT_SPEED*5),0.035,0.26)
		local flatTargetVel=Vector3.new(targetVel.X,0,targetVel.Z)
		if flatTargetVel.Magnitude>110 then flatTargetVel=flatTargetVel.Unit*110 end
		local aimTargetPos=target.Position+flatTargetVel*lead+Vector3.new(0,targetVel.Y*lead*0.35+AUTO_BAT_V_OFF,0)
		hum.AutoRotate=false
		local look=aimTargetPos-root.Position
		local flatLook=Vector3.new(look.X,0,look.Z)
		local approachDir=flatLook.Magnitude>0.05 and flatLook.Unit or Vector3.new(target.CFrame.LookVector.X,0,target.CFrame.LookVector.Z)
		if approachDir.Magnitude<0.05 then approachDir=Vector3.new(0,0,-1) else approachDir=approachDir.Unit end
		local standPos=aimTargetPos-approachDir*AUTO_BAT_DIST+Vector3.new(0,AUTO_BAT_HEIGHT,0)
		local moveDir=standPos-root.Position
		local hDir=Vector3.new(moveDir.X,0,moveDir.Z)
		local hVel=flatTargetVel
		if hDir.Magnitude>0.18 then
			local chase=math.clamp(hDir.Magnitude*11,18,AUTO_BAT_SPEED)
			hVel=hDir.Unit*chase+flatTargetVel*0.18
			hum:Move(hDir.Unit,false)
		else hum:Move(Vector3.zero,false) end
		local yVel=math.clamp(moveDir.Y*16+targetVel.Y*0.6,-AUTO_BAT_VERT_SPEED,AUTO_BAT_VERT_SPEED)
		local desiredVel=Vector3.new(hVel.X,yVel,hVel.Z)
		root.Velocity=root.Velocity:Lerp(desiredVel,0.74)
		if look.Magnitude>0.05 then root.CFrame=CFrame.lookAt(root.Position,aimTargetPos) end
		root.AssemblyAngularVelocity=Vector3.zero
	else
		hum.AutoRotate=true
		root.AssemblyAngularVelocity=Vector3.zero
	end
	if autoSwingEnabled then
		local bat=char:FindFirstChild("Bat")
		if bat and bat:IsA("Tool") then
			bat:Activate()
		end
	end
end)
LP.CharacterAdded:Connect(function(char)
	task.wait(0.5)
	setupSpeedIndicator(char)
	setupRagdollTriggers(char)
	if medusaCounterEnabled then setupMedusa(char) end
	if batCounterEnabled then startBatCounter() end
	if unwalkEnabled then task.wait(0.5);startUnwalk() end
end)
if LP.Character then setupSpeedIndicator(LP.Character);setupRagdollTriggers(LP.Character) end
function saveConfig(force)
	if CONFIG_AUTOSAVE==false and not force then return end
	local function ks(e) return {kb=e.kb and e.kb.Name or nil,gp=e.gp and e.gp.Name or nil} end
	local cfg={
		normalSpeed=NS,carrySpeed=CS,
		dropBrainrotKey=ks(KB.DropBrainrot),autoLeftKey=ks(KB.AutoLeft),autoRightKey=ks(KB.AutoRight),
		autoBatKey=ks(KB.AutoBat),tpFloorKey=ks(KB.TPFloor),instaResetKey=ks(KB.InstaReset),batTpKey=ks(KB.BatTP),guiHideKey=ks(KB.GuiHide),
		normalSpeedKey=ks(KB.NormalSpeed),carrySpeedKey=ks(KB.CarrySpeed),laggerSpeedKey=ks(KB.LaggerSpeed),laggerCarrySpeedKey=ks(KB.LaggerCarrySpeed),
		autoGrabLogicVersion=2,grabRadius=Steal.StealRadius,stealDuration=Steal.StealDuration,stealMode=STEAL_MODE,stealBarPct=STEAL_BAR_PCT,stealRadii={Normal=STEAL_RADII.Normal,Semi=STEAL_RADII.Semi},
		antiRagdoll=antiRagdollEnabled,autoStealEnabled=Steal.AutoStealEnabled,
		infiniteJump=infJumpEnabled,holdInfiniteJump=holdInfJumpEnabled,medusaCounter=medusaCounterEnabled,
		skyTheme=skyTheme,skyEnabled=skyEnabled,
		batCounter=batCounterEnabled,
		carryMode=speedMode,laggerMode=laggerToggled,laggerCarryMode=laggerPhase==2,laggerSpeed=LAGGER_SPEED,laggerCarrySpeed=LAGGER_CARRY_SPEED,
		autoBat=(autoBatEnabled or bypassAimbotEnabled),autoSwing=autoSwingEnabled,autoBatSpeed=AUTO_BAT_SPEED,mirrorTPDown=mirrorTPDownEnabled,
		unwalkEnabled=unwalkEnabled,safeMode=safeModeEnabled,
		antiLag=antiLagRequested,stretchRez=stretchRezEnabled,stretchRezValue=STRETCH_REZ_VALUE,
		autoTPEnabled=autoTPEnabled,autoTPHeight=autoTPHeight,
		autoCarry=autoCarryEnabled,batTp=BT.enabled,antiDie=antiDieEnabled,lockButtons=MB_LOCKED,buttonPlaces=MB_POS,togglePos=TOGGLE_POS,stealBarPos=BAR_POS,introEnabled=INTRO_ON,hideMobileButtons=HIDE_MOBILE_BUTTONS,circleButtons=CIRCLE_BUTTONS,buttonShape=tostring(MB_SHAPE or "ROUNDED"),
		lineEsp=ESP.Line,boxEsp=ESP.Box,speedEsp=ESP.Speed,fullBright=FB.enabled,
		fovValue=FOV_VALUE,fovOn=FOV_ON,buttonSize=MB_SCALE,guiSize=GUI_SCALE_PCT,
		accentIndex=ACCENT_IDX,backgroundEnabled=BG_ENABLED,backgroundIndex=BG_LAST,headless=headlessEnabled,korblox=korbloxEnabled,horns={hornEnabled[1],hornEnabled[2],hornEnabled[3]},
		autoLaggerCarry=autoLaggerCarryEnabled,autoSave=CONFIG_AUTOSAVE,
		medusaAutoReset=medusaAutoResetEnabled,autoResetOnRespawn=autoResetOnRespawnEnabled,autoCounter=autoCounterEnabled,
		batAimbotMode=batAimbotMode,batTPMode=batTPMode,bodyLock=bodyLockEnabled,bodyLockRadius=bodyLockRadius,
		sideProfileMode=sideProfileMode,koruKorbloxMode=koruKorbloxMode,potatoGraphics=potatoGraphicsEnabled,
		animPack=selectedAnimPack,animPackEnabled=animationPackEnabled
	}
	if writefile then pcall(function() writefile("meowlduels.json",HS:JSONEncode(cfg)) end) end
end
task.spawn(function() while task.wait(5) do saveConfig() end end)
setInstaGrab,setInfJumpVisual,setAntiRagVisual,setMedusaVisual = nil,nil,nil,nil
setUnwalkVisual,setAntiLagVisual,setAutoSwingVisual = nil,nil,nil
setSafeModeVisual = nil
normalBox,carryBox,laggerBox,laggerCarryBox,radInput,autoTPHeightBox,stretchRezBox = nil,nil,nil,nil,nil,nil,nil
btnSizeBox = nil
guiSizeBox = nil
GUI_SCALE_PCT = 100
CONFIG_AUTOSAVE = true
applyGuiScale = nil
function refreshSpeedModeLabel()
	if modeValLbl then modeValLbl.Text=laggerToggled and (laggerPhase==2 and "Lagger Carry" or "Lagger Normal") or (speedMode and "Carry" or "Normal") end
end
function setSpeedModeExact(mode)
	if mode=="Normal" then
		speedMode=false;laggerToggled=false;laggerPhase=0
	elseif mode=="Carry" then
		speedMode=true;laggerToggled=false;laggerPhase=0
	elseif mode=="Lagger" then
		speedMode=false;laggerToggled=true;laggerPhase=1
	elseif mode=="Lagger Carry" then
		speedMode=false;laggerToggled=true;laggerPhase=2
	else
		return
	end
	refreshSpeedModeLabel()
end
function toggleCarryMode()
	if laggerToggled then
		laggerToggled=false
		laggerPhase=0
		speedMode=true
	else
		speedMode=not speedMode
	end
	refreshSpeedModeLabel()
end
function toggleLaggerMode()
	if laggerToggled then
		laggerToggled=false
		laggerPhase=0
		speedMode=false
	else
		speedMode=false
		laggerToggled=true
		laggerPhase=2
	end
	refreshSpeedModeLabel()
end
mobilePanel = nil
ESP={Line=false,Box=false,Speed=false,RED=Color3.fromRGB(255,45,60),Objects={}}
FB={enabled=false,conn=nil,childConn=nil,saved=nil}
do
	local function activeSky()
		if not skyEnabled or skyTheme=="Off" then return nil end
		return SKY_PRESETS and SKY_PRESETS[skyTheme] or nil
	end
	local function lift(c,amount)
		return Color3.fromRGB(
			math.floor(math.min(255,c.R*255+amount)),
			math.floor(math.min(255,c.G*255+amount)),
			math.floor(math.min(255,c.B*255+amount))
		)
	end
	FB.apply=function()
		local sky=activeSky()
		pcall(function()
			Lighting.GlobalShadows=false
			Lighting.FogEnd=1e6
			Lighting.FogStart=1e6
			if sky then
				Lighting.ClockTime=sky.clock or 14
				Lighting.Brightness=math.max(sky.brightness or 2,2.5)
				if sky.ambient then
					Lighting.Ambient=lift(Color3.fromRGB(sky.ambient[1],sky.ambient[2],sky.ambient[3]),55)
				end
				if sky.outAmb then
					Lighting.OutdoorAmbient=lift(Color3.fromRGB(sky.outAmb[1],sky.outAmb[2],sky.outAmb[3]),55)
				end
				Lighting.ExposureCompensation=0.2
			else
				Lighting.Brightness=3
				Lighting.ClockTime=14
				Lighting.Ambient=Color3.fromRGB(178,178,178)
				Lighting.OutdoorAmbient=Color3.fromRGB(178,178,178)
				Lighting.ExposureCompensation=0.35
			end
		end)
	end
	FB.killDark=function()
		local sky=activeSky()
		for _,child in ipairs(Lighting:GetChildren()) do
			pcall(function()
				local ours=child:GetAttribute("_CursedSky")
				if child:IsA("Atmosphere") then
					if ours and sky then
						child.Density=0.12;child.Haze=0;child.Glare=0
					else
						child.Density=0;child.Haze=0;child.Glare=0
					end
				elseif child:IsA("BlurEffect") or child:IsA("DepthOfFieldEffect") then
					child.Enabled=false
				elseif child:IsA("ColorCorrectionEffect") then
					child.Brightness=math.max(child.Brightness,0)
					child.Contrast=0
				end
			end)
		end
	end
	FB.enable=function()
		if FB.conn then return end
		if not FB.saved then
			FB.saved={Brightness=Lighting.Brightness,ClockTime=Lighting.ClockTime,FogEnd=Lighting.FogEnd,FogStart=Lighting.FogStart,GlobalShadows=Lighting.GlobalShadows,Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,ExposureCompensation=Lighting.ExposureCompensation}
		end
		FB.apply();FB.killDark()
		if FB.childConn then FB.childConn:Disconnect() end
		FB.childConn=Lighting.ChildAdded:Connect(function()
			if FB.enabled then task.defer(FB.killDark) end
		end)
		FB.conn=RunService.Heartbeat:Connect(function()
			if not FB.enabled then return end
			FB.apply();FB.killDark()
		end)
	end
	FB.disable=function()
		if FB.conn then FB.conn:Disconnect();FB.conn=nil end
		if FB.childConn then FB.childConn:Disconnect();FB.childConn=nil end
		if FB.saved then pcall(function() for k,v in pairs(FB.saved) do Lighting[k]=v end end) end
		if skyEnabled and skyTheme~="Off" and applyCustomSky then applyCustomSky(skyTheme) end
	end
end
do
	local DrawingAvailable=false
	pcall(function() DrawingAvailable=Drawing and type(Drawing.new)=="function" end)
	local function espRemove(p)
		local r=ESP.Objects[p];if not r then return end
		for _,o in pairs(r) do pcall(function()
			if typeof(o)=="Instance" then o:Destroy() elseif o.Remove then o:Remove() end
		end) end
		ESP.Objects[p]=nil
	end
	local function espSpeed(root)
		local v
		pcall(function() v=root.AssemblyLinearVelocity end)
		if not v then pcall(function() v=root.Velocity end) end
		if not v then return 0 end
		return Vector3.new(v.X,0,v.Z).Magnitude
	end
	local function espCreate(p)
		if ESP.Objects[p] then return ESP.Objects[p] end
		local r={}
		local hl=Instance.new("Highlight")
		hl.FillTransparency=0.85;hl.OutlineTransparency=0
		hl.FillColor=ESP.RED;hl.OutlineColor=ESP.RED
		hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
		hl.Enabled=false;hl.Parent=workspace
		r.Highlight=hl
		local bb=Instance.new("BillboardGui")
		bb.Size=UDim2.fromOffset(150,32);bb.StudsOffset=Vector3.new(0,3.25,0)
		bb.AlwaysOnTop=true;bb.Enabled=false;bb.ResetOnSpawn=false
		bb.Parent=LP:WaitForChild("PlayerGui")
		local sl=Instance.new("TextLabel",bb)
		sl.Size=UDim2.fromScale(1,1);sl.BackgroundTransparency=1;sl.Text="0.0 speed"
		sl.TextColor3=Color3.fromRGB(255,255,255);sl.TextStrokeColor3=Color3.new(0,0,0);sl.TextStrokeTransparency=0.65
		sl.Font=Enum.Font.GothamBlack;sl.TextSize=18
		gradReg(sl)
		r.Billboard=bb;r.SpeedText=sl
		if DrawingAvailable then
			local ok,ln=pcall(function() return Drawing.new("Line") end)
			if ok and ln then ln.Visible=false;ln.Thickness=2.75;ln.Transparency=1;ln.Color=ESP.RED;r.Line=ln end
			local okBox,box=pcall(function() return Drawing.new("Square") end)
			if okBox and box then
				box.Visible=false;box.Thickness=1.8;box.Transparency=1;box.Filled=false;box.Color=ESP.RED
				r.Box=box
			end
			local okInner,inner=pcall(function() return Drawing.new("Square") end)
			if okInner and inner then
				inner.Visible=false;inner.Thickness=1;inner.Transparency=0.85;inner.Filled=false;inner.Color=ESP.RED
				r.BoxInner=inner
			end
		end
		ESP.Objects[p]=r
		return r
	end
	ESP.clear=function()
		for p,_ in pairs(ESP.Objects) do espRemove(p) end
	end
	Players.PlayerRemoving:Connect(espRemove)
	RunService.RenderStepped:Connect(function()
		if INTRO_ACTIVE or (not ESP.Line and not ESP.Box and not ESP.Speed) then
			for _,r in pairs(ESP.Objects) do
				if r.Line then r.Line.Visible=false end
				if r.Box then r.Box.Visible=false end
				if r.BoxInner then r.BoxInner.Visible=false end
				if r.Highlight then r.Highlight.Enabled=false end
				if r.Billboard then r.Billboard.Enabled=false end
			end
			return
		end
		local cam=workspace.CurrentCamera;if not cam then return end
		local lc=LP.Character
		local lr=lc and lc:FindFirstChild("HumanoidRootPart")
		local lineStart=Vector2.new(cam.ViewportSize.X*0.5,cam.ViewportSize.Y*0.5)
		if lr then
			local rp=cam:WorldToViewportPoint(lr.Position)
			lineStart=Vector2.new(rp.X,rp.Y)
		end
		for _,p in ipairs(Players:GetPlayers()) do
			if p~=LP then
				local r=espCreate(p)
				local ch=p.Character
				local hum=ch and ch:FindFirstChildOfClass("Humanoid")
				local root=ch and ch:FindFirstChild("HumanoidRootPart")
				local head=ch and ch:FindFirstChild("Head")
				if not (ch and hum and root and hum.Health>0) then
					if r.Line then r.Line.Visible=false end
					if r.Box then r.Box.Visible=false end
					if r.BoxInner then r.BoxInner.Visible=false end
					r.Highlight.Enabled=false;r.Billboard.Enabled=false
					r.Highlight.Adornee=nil;r.Billboard.Adornee=nil
				else
					r.Highlight.Adornee=ch;r.Highlight.Enabled=ESP.Line
					r.Highlight.OutlineColor=ESP.RED;r.Highlight.FillColor=ESP.RED;r.Highlight.FillTransparency=0.85
					if r.Line then
						local tp,tv=cam:WorldToViewportPoint(root.Position)
						if ESP.Line and tv and tp.Z>0 then
							r.Line.From=lineStart;r.Line.To=Vector2.new(tp.X,tp.Y)
							r.Line.Color=ESP.RED;r.Line.Thickness=2.75;r.Line.Visible=true
						else r.Line.Visible=false end
					end
					if r.Box then
						local hp,hv=nil,false
						if head then hp,hv=cam:WorldToViewportPoint(head.Position+Vector3.new(0,0.85,0)) end
						local fp,fv=cam:WorldToViewportPoint(root.Position-Vector3.new(0,3.35,0))
						local cp,cv=cam:WorldToViewportPoint(root.Position)
						if ESP.Box and head and hp and hv and fv and cv and hp.Z>0 and fp.Z>0 and cp.Z>0 then
							local height=math.max(12,math.abs(hp.Y-fp.Y)*1.18)
							local width=height*0.56
							local pos=Vector2.new(cp.X-width*0.5,cp.Y-height*0.52)
							r.Box.Position=pos;r.Box.Size=Vector2.new(width,height);r.Box.Color=ESP.RED;r.Box.Visible=true
							if r.BoxInner then
								r.BoxInner.Position=pos+Vector2.new(2,2);r.BoxInner.Size=Vector2.new(math.max(1,width-4),math.max(1,height-4))
								r.BoxInner.Color=ESP.RED:Lerp(Color3.fromRGB(0,0,0),0.38);r.BoxInner.Visible=true
							end
						else
							r.Box.Visible=false
							if r.BoxInner then r.BoxInner.Visible=false end
						end
					end
					if ESP.Speed and head then
						r.Billboard.Adornee=head;r.Billboard.Enabled=true
						r.SpeedText.Text=string.format("%.1f speed",espSpeed(root))
					else r.Billboard.Enabled=false;r.Billboard.Adornee=nil end
				end
			end
		end
	end)
end
local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer      = Players.LocalPlayer
local BG_DARK      = Color3.fromRGB(9,8,6)
local ROW_BG       = Color3.fromRGB(17,14,11)
local CARD_STROKE  = Color3.fromRGB(78,71,57)
local TEXT_WHITE   = Color3.fromRGB(255,255,255)
local TEXT_PRIMARY = Color3.fromRGB(236,229,214)
local TEXT_DIM     = Color3.fromRGB(136,129,116)
local BTN_BG       = Color3.fromRGB(24,20,16)
local TOGGLE_OFF   = Color3.fromRGB(45,39,30)
local TOGGLE_KNOB  = Color3.fromRGB(178,171,156)
local KNOB_ON      = Color3.fromRGB(10,8,6)
local TWEEN_FAST = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_MED  = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local Toggles = {}
local Inputs = {}
local Actions = {}
local Modes = {}
local Selectors = {}
local LogicHandlers = {}
local InputHandlers = {}
local ModeHandlers = {}
local SelectorHandlers = {}
local KeybindHandlers = {}
local UIToggleKey = Enum.KeyCode.LeftControl
local function rich(s)
   return "<b><i>"..tostring(s).."</i></b>"
end
local function blackThemeActive()
   return THEME_DEFS[ACCENT_IDX] and THEME_DEFS[ACCENT_IDX].name=="BLACK"
end
local function onColor()
   return blackThemeActive() and Color3.fromRGB(255,255,255) or ACCENT
end
local function spinGradient(g,step)
   if not g then return end
   task.spawn(function()
      local r = g.Rotation
      while g and g.Parent do
         r = (r + step) % 360
         g.Rotation = r
         task.wait(0.03)
      end
   end)
end
local function cardStyle(f)
   local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,12); c.Parent = f
   local s = Instance.new("UIStroke"); s.Color = CARD_STROKE; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Transparency = 0.35; s.Thickness = 1; s.Parent = f
   local g = Instance.new("UIGradient"); g.Color = ColorSequence.new(Color3.fromRGB(25,21,17),Color3.fromRGB(17,14,11)); g.Rotation = 115; g.Parent = f
   local sheen=Instance.new("Frame"); sheen.Name="CardSheen"; sheen.Position=UDim2.new(0,9,0,1); sheen.Size=UDim2.new(1,-18,0,1)
   sheen.BackgroundColor3=Color3.fromRGB(208,197,172); sheen.BackgroundTransparency=0.84; sheen.BorderSizePixel=0; sheen.ZIndex=1; sheen.Parent=f
   f.BackgroundColor3 = ROW_BG
end
local function hover(row)
   local s=row:FindFirstChildOfClass("UIStroke")
   local sheen=row:FindFirstChild("CardSheen")
   row.MouseEnter:Connect(function()
      if s then TweenService:Create(s,TWEEN_FAST,{Color=Color3.fromRGB(106,99,84),Transparency=0.15}):Play() end
      if sheen then TweenService:Create(sheen,TWEEN_FAST,{BackgroundTransparency=0.5}):Play() end
      TweenService:Create(row,TWEEN_FAST,{BackgroundColor3=Color3.fromRGB(24,20,16)}):Play()
   end)
   row.MouseLeave:Connect(function()
      if s then TweenService:Create(s,TWEEN_FAST,{Color=CARD_STROKE,Transparency=0.35}):Play() end
      if sheen then TweenService:Create(sheen,TWEEN_FAST,{BackgroundTransparency=0.84}):Play() end
      TweenService:Create(row,TWEEN_FAST,{BackgroundColor3=ROW_BG}):Play()
   end)
end
local function smallBtn(p)
   local b = Instance.new("TextButton")
   b.Position = p.Pos or UDim2.new(0,0,0,0); b.Size = p.Size or UDim2.new(0,40,0,23)
   b.BackgroundColor3 = p.Bg or BTN_BG; b.BorderSizePixel = 0
   b.RichText = p.RT == true
   b.Text = p.Text or ""; b.TextColor3 = p.Col or TEXT_PRIMARY; b.TextSize = p.TS or 11
   b.Font = p.RT == true and Enum.Font.GothamBlack or Enum.Font.GothamBold
   b.AutoButtonColor = false; b.ZIndex = p.Z or 1; b.Parent = p.Parent
   local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,p.CR or 6); c.Parent = b
   local s = Instance.new("UIStroke"); s.Color = p.SC or CARD_STROKE; s.Thickness = p.ST or 1
   s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Transparency = p.STr or 0.45; s.Parent = b
   return b
end
local function accentBar(parent, on)
   local b = Instance.new("Frame")
   b.Position = UDim2.new(0,0,0.5,-13); b.Size = UDim2.new(0,3,0,26)
   b.BackgroundColor3 = on and onColor() or TEXT_WHITE
   b.BackgroundTransparency = on and 0 or 1; b.BorderSizePixel = 0; b.Parent = parent
   themeReg(b,"BackgroundColor3")
   addThemeRefresher(function()
      if b.Parent then b.BackgroundColor3 = onColor() end
   end)
   local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,2); c.Parent = b
   return b
end
local function autoCanvas(scroll)
   local lay = scroll:FindFirstChildOfClass("UIListLayout"); if not lay then return end
   local pad = scroll:FindFirstChildOfClass("UIPadding")
   local function upd()
      if not scroll.Parent then return end
      local padBottom = pad and pad.PaddingBottom.Offset or 0
      local padTop = pad and pad.PaddingTop.Offset or 0
      local h = math.ceil(lay.AbsoluteContentSize.Y + padBottom + padTop + 40)
      scroll.CanvasSize = UDim2.new(0,0,0,math.max(h,1))
   end
   lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(upd)
   scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(upd)
   scroll.ChildAdded:Connect(function() task.defer(upd) end)
   scroll.ChildRemoved:Connect(function() task.defer(upd) end)
   task.defer(upd)
   task.delay(0.2, upd)
end
local function sectionHeader(parent, text)
   local r = Instance.new("Frame"); r.Size = UDim2.new(1,0,0,28); r.BackgroundTransparency = 1; r.Parent = parent
   local line = Instance.new("Frame"); line.Position = UDim2.new(0,0,0.5,-8); line.Size = UDim2.new(1,0,0,1)
   line.BackgroundColor3 = Color3.fromRGB(58,53,42); line.BorderSizePixel = 0; line.Parent = r
   local grad = Instance.new("UIGradient",line)
   grad.Color = ColorSequence.new(Color3.fromRGB(90,83,68),Color3.fromRGB(32,27,21))
   local dot = Instance.new("Frame"); dot.Position = UDim2.new(0,0,0.5,-4); dot.Size = UDim2.new(0,8,0,8)
   dot.Rotation=45; dot.BackgroundColor3 = onColor(); dot.BorderSizePixel = 0; dot.Parent = r
   themeReg(dot,"BackgroundColor3")
   addThemeRefresher(function()
      if dot.Parent then dot.BackgroundColor3 = onColor() end
   end)
   Instance.new("UICorner",dot).CornerRadius = UDim.new(0,2)
   local cap = Instance.new("Frame"); cap.AnchorPoint=Vector2.new(1,0.5); cap.Position=UDim2.new(1,0,0.5,-2)
   cap.Size=UDim2.new(0,4,0,4); cap.Rotation=45; cap.BackgroundColor3=onColor(); cap.BackgroundTransparency=0.45
   cap.BorderSizePixel=0; cap.Parent=r
   themeReg(cap,"BackgroundColor3")
   Instance.new("UICorner",cap).CornerRadius=UDim.new(0,1)
   local l = Instance.new("TextLabel"); l.Position = UDim2.new(0,14,0,0); l.Size = UDim2.new(1,-14,1,0)
   l.BackgroundTransparency = 1; l.RichText = true; l.Text = rich(string.upper(text)); l.TextColor3 = TEXT_PRIMARY; l.TextSize = 11
   l.Font = Enum.Font.GothamBlack; l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = r
   return r
end
local GAMEPAD_KEYS={
   [Enum.KeyCode.ButtonA]=true,[Enum.KeyCode.ButtonB]=true,[Enum.KeyCode.ButtonX]=true,[Enum.KeyCode.ButtonY]=true,
   [Enum.KeyCode.ButtonL1]=true,[Enum.KeyCode.ButtonR1]=true,[Enum.KeyCode.ButtonL2]=true,[Enum.KeyCode.ButtonR2]=true,
   [Enum.KeyCode.ButtonL3]=true,[Enum.KeyCode.ButtonR3]=true,[Enum.KeyCode.ButtonStart]=true,[Enum.KeyCode.ButtonSelect]=true,
   [Enum.KeyCode.DPadUp]=true,[Enum.KeyCode.DPadDown]=true,[Enum.KeyCode.DPadLeft]=true,[Enum.KeyCode.DPadRight]=true
}
local function isGamepadInput(inp) return inp and inp.UserInputType and inp.UserInputType.Name:match("^Gamepad")~=nil end
local function isBindableInput(inp)
   if not inp or inp.KeyCode==Enum.KeyCode.Unknown then return false end
   return inp.UserInputType==Enum.UserInputType.Keyboard or (isGamepadInput(inp) and GAMEPAD_KEYS[inp.KeyCode]==true)
end
local function rowIcon(parent, on)
   local glow = Instance.new("Frame")
   glow.Position = UDim2.new(0,7,0.5,-19); glow.Size = UDim2.new(0,38,0,38)
   glow.BackgroundColor3 = onColor(); glow.BackgroundTransparency=0.92; glow.BorderSizePixel = 0; glow.Parent = parent
   themeReg(glow,"BackgroundColor3")
   Instance.new("UICorner",glow).CornerRadius = UDim.new(0,12)
   local box = Instance.new("Frame")
   box.Position = UDim2.new(0,11,0.5,-15); box.Size = UDim2.new(0,30,0,30)
   box.BackgroundColor3 = Color3.fromRGB(24,20,16); box.BorderSizePixel = 0; box.Parent = parent
   Instance.new("UICorner",box).CornerRadius = UDim.new(0,9)
   local bs = Instance.new("UIStroke",box); bs.Thickness = 1; bs.Transparency = on and 0.1 or 0.6
   bs.Color = onColor(); themeReg(bs,"Color")
   local bar1 = Instance.new("Frame")
   bar1.Position = UDim2.new(0.5,-7,0.5,-6); bar1.Size = UDim2.new(0,14,0,3)
   bar1.BackgroundColor3 = on and onColor() or Color3.fromRGB(100,93,80); bar1.BorderSizePixel = 0; bar1.Parent = box
   local bar2 = Instance.new("Frame")
   bar2.Position = UDim2.new(0.5,-7,0.5,1); bar2.Size = UDim2.new(0,9,0,3)
   bar2.BackgroundColor3 = on and onColor() or Color3.fromRGB(100,93,80); bar2.BorderSizePixel = 0; bar2.Parent = box
   Instance.new("UICorner",bar1).CornerRadius = UDim.new(1,0)
   Instance.new("UICorner",bar2).CornerRadius = UDim.new(1,0)
   themeReg(bs,"Color")
   addThemeRefresher(function()
      if box.Parent then
         bs.Color = onColor()
         bar1.BackgroundColor3 = on and onColor() or Color3.fromRGB(100,93,80)
         bar2.BackgroundColor3 = on and onColor() or Color3.fromRGB(100,93,80)
      end
   end)
   return box
end
local function toggleRow(parent, label, keybind, on)
   local r = Instance.new("Frame"); r.ClipsDescendants = true; r.Size = UDim2.new(1,0,0,58)
   r.BackgroundColor3 = ROW_BG; r.BorderSizePixel = 0; r.Parent = parent; cardStyle(r)
   local bar = accentBar(r, on==true)
   local icon = rowIcon(r, on==true)
   local lw = keybind and UDim2.new(1,-186,0,18) or UDim2.new(1,-110,0,18)
   local l = Instance.new("TextLabel")
   l.Position = UDim2.new(0,50,0,10); l.Size = lw; l.BackgroundTransparency = 1
   l.RichText = true; l.Text = rich(string.upper(label)); l.TextColor3 = TEXT_WHITE; l.TextSize = 13
   l.Font = Enum.Font.GothamBlack; l.TextXAlignment = Enum.TextXAlignment.Left
   l.TextTruncate = Enum.TextTruncate.AtEnd; l.Parent = r
   local sub = Instance.new("TextLabel")
   sub.Position = UDim2.new(0,50,0,31); sub.Size = lw; sub.BackgroundTransparency = 1
   sub.RichText = true; sub.Text = on and rich("STATUS: ENABLED") or rich("STATUS: DISABLED")
   sub.TextColor3 = on and Color3.fromRGB(232,225,209) or TEXT_DIM; sub.TextSize = 9
   sub.Font = Enum.Font.GothamBold; sub.TextXAlignment = Enum.TextXAlignment.Left
   sub.TextTruncate = Enum.TextTruncate.AtEnd; sub.Parent = r
   local tb = Instance.new("TextButton"); tb.Position = UDim2.new(1,-62,0.5,-13); tb.Size = UDim2.new(0,50,0,26)
   tb.BackgroundColor3 = on and onColor() or TOGGLE_OFF; tb.BorderSizePixel = 0; tb.Text = ""; tb.AutoButtonColor = false; tb.Parent = r
   Instance.new("UICorner",tb).CornerRadius = UDim.new(0,13)
   local tStroke = Instance.new("UIStroke",tb); tStroke.Thickness = 1; tStroke.Color = Color3.fromRGB(64,59,50); tStroke.Transparency = 0.3
   local tGrad = Instance.new("UIGradient",tb); tGrad.Rotation = 90
   local knob = Instance.new("Frame"); knob.Size = UDim2.new(0,20,0,20); knob.BorderSizePixel = 0
   knob.Position = on and UDim2.new(1,-23,0.5,-10) or UDim2.new(0,3,0.5,-10)
   knob.BackgroundColor3 = on and (blackThemeActive() and Color3.fromRGB(0,0,0) or KNOB_ON) or TOGGLE_KNOB; knob.Parent = tb
   Instance.new("UICorner",knob).CornerRadius = UDim.new(1,0)
   local state = on == true
   tb:SetAttribute("On",state)
   table.insert(TOGGLE_VIS,{p=tb,d=bar,k=knob})
   local function set(v, silent)
      v = v == true
      state = v
      tb:SetAttribute("On",state)
      sub.Text = v and rich("STATUS: ENABLED") or rich("STATUS: DISABLED")
      sub.TextColor3 = v and Color3.fromRGB(232,225,209) or TEXT_DIM
      TweenService:Create(tb, TWEEN_FAST, {BackgroundColor3 = v and onColor() or TOGGLE_OFF}):Play()
      TweenService:Create(knob, TWEEN_FAST, {Position = v and UDim2.new(1,-23,0.5,-10) or UDim2.new(0,3,0.5,-10), BackgroundColor3 = v and (blackThemeActive() and Color3.fromRGB(0,0,0) or KNOB_ON) or TOGGLE_KNOB}):Play()
      TweenService:Create(bar, TWEEN_FAST, {BackgroundTransparency = v and 0 or 1}):Play()
      bar.BackgroundColor3 = onColor()
      icon:SetAttribute("IconOn",state)
      TweenService:Create(icon, TWEEN_FAST, {BackgroundColor3 = v and Color3.fromRGB(30,25,20) or Color3.fromRGB(24,20,16)}):Play()
      if not silent and LogicHandlers[label] then
         pcall(LogicHandlers[label], v)
      end
   end
   addThemeRefresher(function()
      if icon.Parent then
         local isOn = icon:GetAttribute("IconOn")
         for _,d in ipairs(icon:GetChildren()) do
            if d:IsA("Frame") and d.Size.X.Offset == 14 then d.BackgroundColor3 = isOn and onColor() or Color3.fromRGB(100,93,80) end
            if d:IsA("Frame") and d.Size.X.Offset == 9 then d.BackgroundColor3 = isOn and onColor() or Color3.fromRGB(100,93,80) end
         end
      end
   end)
   tb.MouseButton1Click:Connect(function() set(not state) end)
   hover(r)
   if keybind then
      local kbBtn = smallBtn({Parent=r, Pos=UDim2.new(1,-120,0.5,-12), Size=UDim2.new(0,52,0,24), Text=keybind, TS=10, CR=12})
      local curKey = keybind; local listening = false
      kbBtn.MouseButton1Click:Connect(function()
         if listening then return end; listening = true; kbBtn.Text = "..."
         local cn; cn = UserInputService.InputBegan:Connect(function(inp,gpe)
            if gpe then return end
            if isBindableInput(inp) then
               listening = false; cn:Disconnect()
               if inp.KeyCode == Enum.KeyCode.Escape then
                  kbBtn.Text = curKey
                  return
               end
               curKey = inp.KeyCode.Name; kbBtn.Text = curKey
               if KeybindHandlers[label] then pcall(KeybindHandlers[label], inp.KeyCode, isGamepadInput(inp)) end
            end
         end)
      end)
      UserInputService.InputBegan:Connect(function(inp,gpe)
         if gpe or listening then return end
         if UserInputService:GetFocusedTextBox() then return end
         if isBindableInput(inp) and inp.KeyCode.Name == curKey then set(not state) end
      end)
   end
   Toggles[label] = {get=function() return state end, set=set}
   return r, tb
end
local function inputRow(parent, label, def)
   local r = Instance.new("Frame"); r.ClipsDescendants = true; r.Size = UDim2.new(1,0,0,58)
   r.BackgroundColor3 = ROW_BG; r.BorderSizePixel = 0; r.Parent = parent; cardStyle(r)
   local bar = accentBar(r, true)
   local l = Instance.new("TextLabel")
   l.Position = UDim2.new(0,14,0,10); l.Size = UDim2.new(1,-108,0,18); l.BackgroundTransparency = 1
   l.RichText = true; l.Text = rich(string.upper(label)); l.TextColor3 = TEXT_WHITE; l.TextSize = 13
   l.Font = Enum.Font.GothamBlack; l.TextXAlignment = Enum.TextXAlignment.Left
   l.TextTruncate = Enum.TextTruncate.AtEnd; l.Parent = r
   local sub = Instance.new("TextLabel")
   sub.Position = UDim2.new(0,14,0,31); sub.Size = UDim2.new(1,-108,0,16); sub.BackgroundTransparency = 1
   sub.RichText = true; sub.Text = rich("VALUE"); sub.TextColor3 = TEXT_DIM; sub.TextSize = 9
   sub.Font = Enum.Font.GothamBold; sub.TextXAlignment = Enum.TextXAlignment.Left; sub.Parent = r
   local boxBg = Instance.new("Frame")
   boxBg.Position = UDim2.new(1,-92,0.5,-14); boxBg.Size = UDim2.new(0,78,0,28)
   boxBg.BackgroundColor3 = BTN_BG; boxBg.BorderSizePixel = 0; boxBg.Parent = r
   Instance.new("UICorner",boxBg).CornerRadius = UDim.new(0,9)
   local bStroke = Instance.new("UIStroke",boxBg); bStroke.Thickness = 1; bStroke.Color = CARD_STROKE; bStroke.Transparency = 0.3
   local bx = Instance.new("TextBox")
   bx.Size = UDim2.new(1,0,1,0); bx.BackgroundTransparency = 1; bx.Text = tostring(def); bx.TextColor3 = onColor()
   bx:SetAttribute("MeowlNumberInput",true)
   bx.TextSize = 12; bx.Font = Enum.Font.GothamBlack; bx.ClearTextOnFocus = false; bx.Parent = boxBg
   themeReg(bx,"TextColor3")
   if blackThemeActive() then bx.TextColor3 = Color3.fromRGB(255,255,255) end
   Inputs[label] = bx
   hover(r)
   local lastValue = tonumber(def)
   bx.FocusLost:Connect(function()
      local value = tonumber(bx.Text)
      if not value then
         bx.Text = tostring(lastValue or def)
         return
      end
      local handler = InputHandlers[label]
      if handler then
         local ok, accepted = pcall(handler, value, bx)
         if not ok or accepted == false then
            bx.Text = tostring(lastValue or def)
            return
         end
      end
      lastValue = value
   end)
   return r, bx
end
local function modeSelector(parent, lt, rt)
   local r = Instance.new("Frame"); r.ClipsDescendants = true; r.Size = UDim2.new(1,0,0,44)
   r.BackgroundColor3 = ROW_BG; r.BorderSizePixel = 0; r.Parent = parent; cardStyle(r)
   local sl = Instance.new("Frame"); sl.ZIndex = 2; sl.Position = UDim2.new(0,5,0,5); sl.Size = UDim2.new(0.5,-7,1,-10)
   sl.BackgroundColor3 = onColor(); sl.BorderSizePixel = 0; sl.Parent = r
   themeReg(sl,"BackgroundColor3")
   addThemeRefresher(function()
      if sl.Parent then sl.BackgroundColor3 = onColor() end
   end)
   Instance.new("UICorner",sl).CornerRadius = UDim.new(0,10)
   local lb = Instance.new("TextButton"); lb.ZIndex=3; lb.Position=UDim2.new(0,4,0,0); lb.Size=UDim2.new(0.5,-4,1,0)
   lb.BackgroundTransparency=1; lb.BorderSizePixel=0; lb.RichText=true
   lb.Text=rich(string.upper(lt)); lb.TextSize=10; lb.Font=Enum.Font.GothamBlack; lb.AutoButtonColor=false; lb.Parent=r
   local rb = Instance.new("TextButton"); rb.ZIndex=3; rb.Position=UDim2.new(0.5,0,0,0); rb.Size=UDim2.new(0.5,-4,1,0)
   rb.BackgroundTransparency=1; rb.BorderSizePixel=0; rb.RichText=true
   rb.Text=rich(string.upper(rt)); rb.TextSize=10; rb.Font=Enum.Font.GothamBlack; rb.AutoButtonColor=false; rb.Parent=r
   local left = true
   local modeKey = lt.."|"..rt
   local function setM(l, silent)
      left = l == true
      local onTxt = blackThemeActive() and Color3.fromRGB(10,8,6) or Color3.fromRGB(255,255,255)
      if left then
         lb.TextColor3 = onTxt
         rb.TextColor3 = TEXT_DIM
      else
         lb.TextColor3 = TEXT_DIM
         rb.TextColor3 = onTxt
      end
      TweenService:Create(sl, TWEEN_FAST, {Position=left and UDim2.new(0,5,0,5) or UDim2.new(0.5,2,0,5)}):Play()
      if not silent and ModeHandlers[modeKey] then pcall(ModeHandlers[modeKey], left) end
   end
   Modes[modeKey] = {get=function() return left end, set=setM}
   lb.MouseButton1Click:Connect(function() setM(true) end)
   rb.MouseButton1Click:Connect(function() setM(false) end)
   setM(true, true)
   return r, function() return left end, setM
end
local function arrowSelector(parent, label, options, onChange, withPreview)
   if type(options)=="string" then options={options} end
   local idx = 1
   local r = Instance.new("Frame"); r.ClipsDescendants = true; r.Size = UDim2.new(1,0,0,58)
   r.BackgroundColor3 = ROW_BG; r.BorderSizePixel = 0; r.Parent = parent; cardStyle(r)
   accentBar(r, true)
   local l = Instance.new("TextLabel")
   l.Position = UDim2.new(0,14,0,10); l.Size = UDim2.new(1,-216,0,18); l.BackgroundTransparency = 1
   l.RichText = true; l.Text = rich(string.upper(label)); l.TextColor3 = TEXT_WHITE; l.TextSize = 12
   l.Font = Enum.Font.GothamBlack; l.TextXAlignment = Enum.TextXAlignment.Left
   l.TextTruncate = Enum.TextTruncate.AtEnd; l.Parent = r
   local sub = Instance.new("TextLabel")
   sub.Position = UDim2.new(0,14,0,31); sub.Size = UDim2.new(1,-216,0,16); sub.BackgroundTransparency = 1
   sub.RichText = true; sub.Text = rich("OPTION"); sub.TextColor3 = TEXT_DIM; sub.TextSize = 9
   sub.Font = Enum.Font.GothamBold; sub.TextXAlignment = Enum.TextXAlignment.Left; sub.Parent = r
   local la = smallBtn({Parent=r, Pos=UDim2.new(1,-198,0.5,-13), Size=UDim2.new(0,26,0,26), Text="<", TS=13, CR=13})
   local vl = Instance.new("TextLabel"); vl.Position=UDim2.new(1,-166,0.5,-14); vl.Size=UDim2.new(0,116,0,28)
   vl.BackgroundColor3=BTN_BG; vl.BorderSizePixel=0; vl.RichText=true; vl.Text=rich(string.upper(tostring(options[1])))
   vl.TextColor3=TEXT_WHITE; vl.TextSize=10; vl.Font=Enum.Font.GothamBlack; vl.Parent=r
   vl.TextXAlignment=Enum.TextXAlignment.Center
   Instance.new("UICorner",vl).CornerRadius=UDim.new(0,9)
   local vs = Instance.new("UIStroke",vl); vs.Color=CARD_STROKE; vs.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; vs.Transparency=0.3; vs.Parent=vl
   local ra = smallBtn({Parent=r, Pos=UDim2.new(1,-44,0.5,-13), Size=UDim2.new(0,26,0,26), Text=">", TS=13, CR=13})
   local preview
   if withPreview then
      preview = Instance.new("ImageLabel")
      preview.Position=UDim2.new(1,-166,0.5,-14); preview.Size=UDim2.new(0,116,0,28)
      preview.BackgroundColor3=Color3.fromRGB(8,7,5); preview.BorderSizePixel=0
      preview.ScaleType=Enum.ScaleType.Crop; preview.ZIndex=2; preview.Parent=r
      Instance.new("UICorner",preview).CornerRadius=UDim.new(0,9)
      local ps=Instance.new("UIStroke",preview); ps.Color=onColor(); ps.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; ps.Thickness=1.4; ps.Parent=preview
      themeReg(ps,"Color")
      vl.BackgroundTransparency=1; vl.ZIndex=4
      local vs2=vl:FindFirstChildOfClass("UIStroke"); if vs2 then vs2.Transparency=1 end
   end
   local function upd(silent)
      vl.Text = rich(string.upper(tostring(options[idx])))
      if onChange then onChange(idx, options[idx]) end
      if not silent and SelectorHandlers[label] then pcall(SelectorHandlers[label], idx, options[idx]) end
   end
   Selectors[label] = {
      get=function() return idx, options[idx] end,
      set=function(nextIndex, silent)
         idx=math.clamp(tonumber(nextIndex) or 1,1,#options)
         upd(silent)
      end
   }
   la.MouseButton1Click:Connect(function() idx=idx-1; if idx<1 then idx=#options end upd() end)
   ra.MouseButton1Click:Connect(function() idx=idx+1; if idx>#options then idx=1 end upd() end)
   hover(r)
   return r, vl, function() return idx, options[idx] end, preview
end
local function actionRow(parent, label, keybind, btnText)
   local r = Instance.new("Frame"); r.ClipsDescendants = true; r.Size = UDim2.new(1,0,0,58)
   r.BackgroundColor3 = ROW_BG; r.BorderSizePixel = 0; r.Parent = parent; cardStyle(r)
   accentBar(r, false)
   local l = Instance.new("TextLabel")
   l.Position = UDim2.new(0,14,0,10); l.Size = UDim2.new(1,-166,0,18); l.BackgroundTransparency = 1
   l.RichText = true; l.Text = rich(string.upper(label)); l.TextColor3 = TEXT_WHITE; l.TextSize = 13
   l.Font = Enum.Font.GothamBlack; l.TextXAlignment = Enum.TextXAlignment.Left
   l.TextTruncate = Enum.TextTruncate.AtEnd; l.Parent = r
   local sub = Instance.new("TextLabel")
   sub.Position = UDim2.new(0,14,0,31); sub.Size = UDim2.new(1,-166,0,16); sub.BackgroundTransparency = 1
   sub.RichText = true; sub.Text = rich("ACTION"); sub.TextColor3 = TEXT_DIM; sub.TextSize = 9
   sub.Font = Enum.Font.GothamBold; sub.TextXAlignment = Enum.TextXAlignment.Left; sub.Parent = r
   local btn = smallBtn({Parent=r, Pos=UDim2.new(1,-96,0.5,-14), Size=UDim2.new(0,84,0,28), Text=btnText or "RUN", TS=10, CR=9, RT=true})
   if keybind then
      local kbBtn = smallBtn({Parent=r, Pos=UDim2.new(1,-158,0.5,-12), Size=UDim2.new(0,52,0,24), Text=keybind, TS=10, CR=12})
      local curKey = keybind; local listening = false
      kbBtn.MouseButton1Click:Connect(function()
         if listening then return end; listening = true; kbBtn.Text = "..."
         local cn; cn = UserInputService.InputBegan:Connect(function(inp,gpe)
            if gpe then return end
            if isBindableInput(inp) then
               listening = false; cn:Disconnect()
               if inp.KeyCode == Enum.KeyCode.Escape then
                  kbBtn.Text = curKey
                  return
               end
               curKey = inp.KeyCode.Name; kbBtn.Text = curKey
               if KeybindHandlers[label] then pcall(KeybindHandlers[label], inp.KeyCode, isGamepadInput(inp)) end
            end
         end)
      end)
   end
   Actions[label] = btn
   hover(r)
   return r, btn
end
local function fullActionRow(parent, label)
   local r = Instance.new("Frame"); r.ClipsDescendants = true; r.Size = UDim2.new(1,0,0,42)
   r.BackgroundColor3 = ROW_BG; r.BorderSizePixel = 0; r.Parent = parent; cardStyle(r)
   local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1,0,1,0); btn.BackgroundTransparency = 1
   btn.RichText = true; btn.Text = rich(string.upper(label)); btn.TextColor3 = TEXT_WHITE; btn.TextSize = 12
   btn.Font = Enum.Font.GothamBlack; btn.AutoButtonColor = false; btn.Parent = r
   accentBar(r, false)
   hover(r)
   return r, btn
end
local function keybindRow(parent, label, key)
   local r = Instance.new("Frame"); r.ClipsDescendants = true; r.Size = UDim2.new(1,0,0,58)
   r.BackgroundColor3 = ROW_BG; r.BorderSizePixel = 0; r.Parent = parent; cardStyle(r)
   accentBar(r, true)
   local l = Instance.new("TextLabel")
   l.Position = UDim2.new(0,14,0,10); l.Size = UDim2.new(1,-134,0,18); l.BackgroundTransparency = 1
   l.RichText = true; l.Text = rich(string.upper(label)); l.TextColor3 = TEXT_WHITE; l.TextSize = 13
   l.Font = Enum.Font.GothamBlack; l.TextXAlignment = Enum.TextXAlignment.Left
   l.TextTruncate = Enum.TextTruncate.AtEnd; l.Parent = r
   local sub = Instance.new("TextLabel")
   sub.Position = UDim2.new(0,14,0,31); sub.Size = UDim2.new(1,-134,0,16); sub.BackgroundTransparency = 1
   sub.RichText = true; sub.Text = rich("KEYBIND"); sub.TextColor3 = TEXT_DIM; sub.TextSize = 9
   sub.Font = Enum.Font.GothamBold; sub.TextXAlignment = Enum.TextXAlignment.Left; sub.Parent = r
   local kb = smallBtn({Parent=r, Pos=UDim2.new(1,-122,0.5,-14), Size=UDim2.new(0,110,0,28), Text=key, Col=TEXT_WHITE, TS=10, CR=9})
   hover(r)
   return r, kb
end
local function dropdownRow(parent, label, def)
   local r = Instance.new("Frame"); r.ClipsDescendants = true; r.Size = UDim2.new(1,0,0,58)
   r.BackgroundColor3 = ROW_BG; r.BorderSizePixel = 0; r.Parent = parent; cardStyle(r)
   accentBar(r, true)
   local l = Instance.new("TextLabel")
   l.Position = UDim2.new(0,14,0,10); l.Size = UDim2.new(1,-216,0,18); l.BackgroundTransparency = 1
   l.RichText = true; l.Text = rich(string.upper(label)); l.TextColor3 = TEXT_WHITE; l.TextSize = 12
   l.Font = Enum.Font.GothamBlack; l.TextXAlignment = Enum.TextXAlignment.Left
   l.TextTruncate = Enum.TextTruncate.AtEnd; l.Parent = r
   local sub = Instance.new("TextLabel")
   sub.Position = UDim2.new(0,14,0,31); sub.Size = UDim2.new(1,-216,0,16); sub.BackgroundTransparency = 1
   sub.RichText = true; sub.Text = rich("PACK"); sub.TextColor3 = TEXT_DIM; sub.TextSize = 9
   sub.Font = Enum.Font.GothamBold; sub.TextXAlignment = Enum.TextXAlignment.Left; sub.Parent = r
   local dd = smallBtn({Parent=r, Pos=UDim2.new(1,-198,0.5,-14), Size=UDim2.new(0,184,0,28), Text=def, Col=TEXT_WHITE, TS=10, CR=9})
   local ca = Instance.new("Frame"); ca.Position=UDim2.new(0,10,0,56); ca.Size=UDim2.new(1,-20,0,0)
   ca.BackgroundTransparency=1; ca.Parent=r
   local lay = Instance.new("UIListLayout"); lay.Padding=UDim.new(0,4); lay.SortOrder=Enum.SortOrder.LayoutOrder; lay.Parent=ca
   local exp = false
   dd.MouseButton1Click:Connect(function()
      exp = not exp
      TweenService:Create(r, TWEEN_MED, {Size=UDim2.new(1,0,0, exp and (58+lay.AbsoluteContentSize.Y+10) or 58)}):Play()
   end)
   return r, dd, ca
end
local function makePage(parent, name, order, vis)
   local p = Instance.new("ScrollingFrame"); p.Name=name; p.Visible=vis~=false; p.LayoutOrder=order
   p.Size = UDim2.new(1,0,1,0); p.BackgroundTransparency = 1; p.BorderSizePixel = 0
   p.ScrollBarThickness = 3; p.ScrollBarImageColor3 = Color3.fromRGB(255,255,255); p.ScrollBarImageTransparency = 0.35
   p.ScrollingEnabled = true; p.ScrollingDirection = Enum.ScrollingDirection.Y
   p.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
   p.CanvasSize = UDim2.new(0,0,0,0); p.Parent = parent
   local l = Instance.new("UIListLayout"); l.Padding=UDim.new(0,7); l.SortOrder=Enum.SortOrder.LayoutOrder; l.Parent=p
   local pd = Instance.new("UIPadding"); pd.PaddingTop=UDim.new(0,2); pd.PaddingBottom=UDim.new(0,150); pd.PaddingRight=UDim.new(0,6); pd.PaddingLeft=UDim.new(0,2); pd.Parent=p
   autoCanvas(p)
   return p
end
local function makeTab(parent, name, text, active)
   local b = Instance.new("TextButton"); b.Name=name; b.Size=UDim2.new(1,0,0,36)
   b.BackgroundColor3=active and Color3.fromRGB(35,30,23) or Color3.fromRGB(255,255,255)
   b.BackgroundTransparency=active and 0.22 or 1
   b.BorderSizePixel=0; b.RichText=true
   b.Text=rich(string.upper(text))
   b.TextColor3=active and Color3.fromRGB(255,255,255) or Color3.fromRGB(124,118,107)
   b.TextSize=11; b.Font=Enum.Font.GothamBlack; b.AutoButtonColor=false; b.Parent=parent
   b.TextXAlignment=Enum.TextXAlignment.Left
   Instance.new("UICorner",b).CornerRadius=UDim.new(0,10)
   local pad = Instance.new("UIPadding",b); pad.PaddingLeft=UDim.new(0,22)
   local g = Instance.new("UIGradient",b); g.Rotation=90; g.Color=accentSequence(); g.Transparency=NumberSequence.new(0.55,0.95)
   table.insert(GRADS,g)
   local bar = Instance.new("Frame")
   bar.Name="ActiveBar"
   bar.Position=UDim2.new(0,6,0.5,-9); bar.Size=UDim2.new(0,4,0,18)
   bar.BackgroundColor3=onColor()
   bar.BackgroundTransparency=active and 0 or 1
   bar.BorderSizePixel=0; bar.Parent=b
   themeReg(bar,"BackgroundColor3")
   Instance.new("UICorner",bar).CornerRadius=UDim.new(0,2)
   local st = Instance.new("UIStroke",b); st.Thickness=active and 1.4 or 1
   st.Color=active and onColor() or Color3.fromRGB(58,53,42); st.Transparency=active and 0.08 or 0.6
   themeReg(st,"Color")
   b:SetAttribute("Active",active==true)
   addThemeRefresher(function()
      if b.Parent then
         local isActive=b:GetAttribute("Active")
         st.Color=isActive and onColor() or Color3.fromRGB(58,53,42)
         bar.BackgroundColor3=onColor()
      end
   end)
   b.MouseEnter:Connect(function()
      if not b:GetAttribute("Active") then
         TweenService:Create(b,TWEEN_FAST,{TextColor3=Color3.fromRGB(212,205,190)}):Play()
      end
   end)
   b.MouseLeave:Connect(function()
      if not b:GetAttribute("Active") then
         TweenService:Create(b,TWEEN_FAST,{TextColor3=Color3.fromRGB(124,118,107)}):Play()
      end
   end)
   return b
end
local sgParent = nil
pcall(function()
   if gethui then sgParent = gethui() end
end)
if not sgParent then
   pcall(function()
      local probe = Instance.new("ScreenGui")
      if syn and syn.protect_gui then syn.protect_gui(probe) end
      probe.Parent = game:GetService("CoreGui")
      probe:Destroy()
      sgParent = game:GetService("CoreGui")
   end)
end
if not sgParent then sgParent = LocalPlayer:WaitForChild("PlayerGui") end
do
   local cleanParents = {sgParent}
   local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
   if pg and pg ~= sgParent then table.insert(cleanParents, pg) end
   for _,cp in ipairs(cleanParents) do
      pcall(function()
         for _,n in ipairs({"RaVe","CursedHubUI","CursedHubScreenButtons","MeowlDuelsUI","MeowlDuelsScreenButtons"}) do
            local old = cp:FindFirstChild(n)
            if old then old:Destroy() end
         end
         local oldBar = cp:FindFirstChild("AutoStealStatusBar")
         if oldBar then oldBar:Destroy() end
      end)
   end
end
autoStealBar = nil
mobilePanel = nil
MB_PADS = {}
MB_DEFAULTS = {}
MB_REFRESH = {}
local RaVe = Instance.new("ScreenGui"); RaVe.Name="MeowlDuelsUI"; RaVe.ResetOnSpawn=false
RaVe.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; RaVe.DisplayOrder=100; RaVe.Parent=sgParent
local FRAME_W=640
local FRAME_H=472
local phoneViewport=(workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(800,600)
local IS_PHONE=UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local PHONE_FIT_SCALE=math.clamp(math.min((phoneViewport.X-24)/FRAME_W,(phoneViewport.Y-24)/FRAME_H,0.9),0.5,0.9)
local DEFAULT_UI_SCALE=IS_PHONE and PHONE_FIT_SCALE or 1
local Frame = Instance.new("Frame"); Frame.Name="Frame"; Frame.ClipsDescendants=true
Frame.AnchorPoint=Vector2.new(0.5,0.5)
Frame.Position=UDim2.new(0.5,0,0.5,0)
Frame.Size=UDim2.new(0,FRAME_W,0,FRAME_H)
Frame.BackgroundColor3=BG_DARK; Frame.BorderSizePixel=0; Frame.Active=true; Frame.Parent=RaVe
local UIScale = Instance.new("UIScale"); UIScale.Name="MeowlUIScale"; UIScale.Parent=Frame
UIScale.Scale=DEFAULT_UI_SCALE
GUI_SCALE_PCT=math.floor(DEFAULT_UI_SCALE*100+0.5)
local function applyUiScalePercent(value)
   local pct=math.clamp(tonumber(value) or GUI_SCALE_PCT,50,200)
   GUI_SCALE_PCT=pct
   UIScale.Scale=pct/100
   return pct
end
Instance.new("UICorner",Frame).CornerRadius=UDim.new(0,26)
do
   local fg=Instance.new("UIGradient",Frame)
   fg.Rotation=105
   fg.Color=ColorSequence.new({
      ColorSequenceKeypoint.new(0,Color3.fromRGB(22,18,14)),
      ColorSequenceKeypoint.new(0.28,Color3.fromRGB(13,11,8)),
      ColorSequenceKeypoint.new(0.55,Color3.fromRGB(9,8,6)),
      ColorSequenceKeypoint.new(0.8,Color3.fromRGB(12,10,8)),
      ColorSequenceKeypoint.new(1,Color3.fromRGB(17,14,11))
   })
   local edge=Instance.new("UIStroke",Frame)
   edge.Thickness=1.8; edge.Transparency=0.2; edge.Color=onColor()
   themeReg(edge,"Color")
   local eg=Instance.new("UIGradient",edge); eg.Color=accentSequence(); table.insert(GRADS,eg)
   spinGradient(eg,2.2)
end
do
   local scanlines = Instance.new("ImageLabel"); scanlines.Name="Scanlines"; scanlines.ZIndex=1
   scanlines.Size=UDim2.new(1,0,1,0); scanlines.BackgroundTransparency=1
   scanlines.ImageTransparency=0.97; scanlines.ScaleType=Enum.ScaleType.Tile; scanlines.TileSize=UDim2.new(0,4,0,4)
   scanlines.Image="rbxassetid://7140807962"; scanlines.Parent=Frame
end
do
   local layer=Instance.new("Frame"); layer.Name="FallingStars"; layer.ZIndex=2
   layer.Size=UDim2.new(1,0,1,0); layer.BackgroundTransparency=1; layer.ClipsDescendants=true; layer.Parent=Frame
   local function makeStar(sz)
      local s=Instance.new("Frame")
      s.Size=UDim2.new(0,sz,0,sz); s.BackgroundTransparency=1; s.BorderSizePixel=0
      local h1=Instance.new("Frame")
      h1.AnchorPoint=Vector2.new(0.5,0.5); h1.Position=UDim2.new(0.5,0,0.5,0); h1.Size=UDim2.new(0,sz,0,2)
      h1.BackgroundColor3=onColor(); h1.BorderSizePixel=0; h1.Parent=s
      themeReg(h1,"BackgroundColor3"); Instance.new("UICorner",h1).CornerRadius=UDim.new(1,0)
      local h2=Instance.new("Frame")
      h2.AnchorPoint=Vector2.new(0.5,0.5); h2.Position=UDim2.new(0.5,0,0.5,0); h2.Size=UDim2.new(0,2,0,sz)
      h2.BackgroundColor3=onColor(); h2.BorderSizePixel=0; h2.Parent=s
      themeReg(h2,"BackgroundColor3"); Instance.new("UICorner",h2).CornerRadius=UDim.new(1,0)
      local trail=Instance.new("Frame")
      trail.AnchorPoint=Vector2.new(0.5,1); trail.Position=UDim2.new(0.5,0,0,-1); trail.Size=UDim2.new(0,2,0,math.random(16,30))
      trail.BackgroundColor3=onColor(); trail.BackgroundTransparency=0.72; trail.BorderSizePixel=0; trail.Parent=s
      themeReg(trail,"BackgroundColor3"); Instance.new("UICorner",trail).CornerRadius=UDim.new(1,0)
      return s
   end
   local stars={}
   for i=1,10 do
      local st=makeStar(math.random(6,11))
      st.Rotation=math.random(0,45)
      st.Position=UDim2.new(0,math.random(10,620),0,math.random(-60,-10))
      st.Parent=layer
      table.insert(stars,{f=st,x=math.random(10,620),y=math.random(-80,-10),v=math.random(20,55)/100,dr=math.random(-8,8)/100,rs=math.random(15,40)/100})
   end
   task.spawn(function()
      while layer.Parent do
         local lx=layer.AbsoluteSize.X
         local ly=layer.AbsoluteSize.Y
         for _,st in ipairs(stars) do
            if st.f and st.f.Parent then
               st.y=st.y+st.v*3.2
               st.x=st.x+st.dr*3.2
               if st.y>ly+40 then
                  st.y=-40
                  st.x=math.random(10,math.max(lx-10,20))
               end
               if st.x<0 then st.x=st.x+lx elseif st.x>lx then st.x=st.x-lx end
               st.f.Position=UDim2.new(0,math.floor(st.x),0,math.floor(st.y))
               st.f.Rotation=st.f.Rotation+st.rs
            end
         end
         task.wait(0.03)
      end
   end)
end
local Header = Instance.new("Frame"); Header.Name="Header"; Header.Size=UDim2.new(1,0,0,76); Header.BackgroundTransparency=1; Header.Parent=Frame
do
   local orbit=Instance.new("Frame")
   orbit.Position=UDim2.new(0,20,0.5,-24); orbit.Size=UDim2.new(0,48,0,48)
   orbit.BackgroundTransparency=1; orbit.Parent=Header
   local orbitRing=Instance.new("UIStroke")
   local ringF=Instance.new("Frame")
   ringF.Size=UDim2.new(1,0,1,0); ringF.BackgroundTransparency=1; ringF.Parent=orbit
   orbitRing.Parent=ringF
   local diamond=Instance.new("Frame")
   diamond.AnchorPoint=Vector2.new(0.5,0.5); diamond.Position=UDim2.new(0.5,0,0.5,0); diamond.Size=UDim2.new(0,30,0,30)
   diamond.Rotation=45; diamond.BackgroundColor3=onColor(); diamond.BorderSizePixel=0; diamond.Parent=orbit
   themeReg(diamond,"BackgroundColor3")
   local dg=Instance.new("UIGradient",diamond); dg.Rotation=135; dg.Color=accentSequence(); table.insert(GRADS,dg)
   Instance.new("UICorner",diamond).CornerRadius=UDim.new(0,7)
   local mon=Instance.new("TextLabel")
   mon.Size=UDim2.new(1,0,1,0); mon.BackgroundTransparency=1; mon.RichText=true; mon.Text=rich("M")
   mon.TextColor3=blackThemeActive() and Color3.fromRGB(10,8,6) or Color3.fromRGB(30,25,19)
   mon.Font=Enum.Font.GothamBlack; mon.TextSize=19; mon.Parent=diamond
   addThemeRefresher(function()
      if mon.Parent then mon.TextColor3=blackThemeActive() and Color3.fromRGB(10,8,6) or Color3.fromRGB(30,25,19) end
   end)
   task.spawn(function()
      local t=0
      while orbit.Parent do
         t=t+0.03
         orbit.Rotation=math.sin(t)*8
         task.wait(0.03)
      end
   end)
   local t = Instance.new("TextLabel")
   t.ZIndex=3; t.Position=UDim2.new(0,82,0.5,-18); t.Size=UDim2.new(0,240,0,24)
   t.BackgroundTransparency=1; t.RichText=true; t.Text=rich("MEOWL DUELS"); t.TextColor3=Color3.fromRGB(255,255,255)
   t.TextSize=21; t.Font=Enum.Font.GothamBlack; t.TextXAlignment=Enum.TextXAlignment.Left; t.Parent=Header
   shimmerText(t,0.7)
   local s = Instance.new("TextLabel")
   s.ZIndex=3; s.Position=UDim2.new(0,83,0.5,5); s.Size=UDim2.new(0,240,0,12)
   s.BackgroundTransparency=1; s.RichText=true; s.Text=rich("discord.gg/meowlduels"); s.TextColor3=TEXT_DIM
   s.TextSize=9; s.Font=Enum.Font.GothamBold; s.TextXAlignment=Enum.TextXAlignment.Left; s.Parent=Header
end
local av, as2
do
   av=Instance.new("ImageLabel"); av.ZIndex=3; av.Position=UDim2.new(1,-338,0.5,-18); av.Size=UDim2.new(0,36,0,36)
   av.BackgroundColor3=Color3.fromRGB(11,10,8); av.BorderSizePixel=0
   av.Image="rbxthumb://type=AvatarBust&id="..tostring(LocalPlayer.UserId).."&w=150&h=150"
   av.ScaleType=Enum.ScaleType.Crop; av.Parent=Header
   Instance.new("UICorner",av).CornerRadius=UDim.new(1,0)
   as2=Instance.new("UIStroke",av); as2.Color=onColor(); as2.Thickness=2.4; as2.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; as2.Parent=av
   themeReg(as2,"Color")
   local rg=Instance.new("UIGradient",as2); rg.Color=accentSequence(); table.insert(GRADS,rg)
   spinGradient(rg,3)
   sideProfileImage=av
   sideProfileStroke=as2
end
local headerStats
do
   local chip = Instance.new("Frame")
   chip.Position=UDim2.new(1,-294,0.5,-13); chip.Size=UDim2.new(0,152,0,26)
   chip.BackgroundColor3=Color3.fromRGB(16,13,11); chip.BorderSizePixel=0; chip.Parent=Header
   Instance.new("UICorner",chip).CornerRadius=UDim.new(0,13)
   local cs=Instance.new("UIStroke",chip); cs.Thickness=1; cs.Color=CARD_STROKE; cs.Transparency=0.35
   local dot=Instance.new("Frame")
   dot.Position=UDim2.new(0,8,0.5,-2.5); dot.Size=UDim2.new(0,5,0,5)
   dot.BackgroundColor3=onColor(); dot.BorderSizePixel=0; dot.Parent=chip
   themeReg(dot,"BackgroundColor3")
   Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
   headerStats=Instance.new("TextLabel")
   headerStats.Position=UDim2.new(0,18,0,0); headerStats.Size=UDim2.new(1,-24,1,0)
   headerStats.BackgroundTransparency=1; headerStats.RichText=true; headerStats.Text=rich("Speed: 0.0  |  Mode: Normal")
   headerStats.TextColor3=Color3.fromRGB(255,255,255); headerStats.TextSize=8
   headerStats.Font=Enum.Font.GothamBlack; headerStats.TextXAlignment=Enum.TextXAlignment.Left; headerStats.Parent=chip
end
local clockLbl
do
   local chip = Instance.new("Frame")
   chip.Position=UDim2.new(1,-138,0.5,-13); chip.Size=UDim2.new(0,46,0,26)
   chip.BackgroundColor3=Color3.fromRGB(16,13,11); chip.BorderSizePixel=0; chip.Parent=Header
   Instance.new("UICorner",chip).CornerRadius=UDim.new(0,13)
   local cs=Instance.new("UIStroke",chip); cs.Thickness=1; cs.Color=CARD_STROKE; cs.Transparency=0.35
   clockLbl=Instance.new("TextLabel")
   clockLbl.Size=UDim2.new(1,0,1,0); clockLbl.BackgroundTransparency=1; clockLbl.RichText=true
   clockLbl.Text=rich("00:00"); clockLbl.TextColor3=TEXT_PRIMARY; clockLbl.TextSize=9
   clockLbl.Font=Enum.Font.GothamBlack; clockLbl.Parent=chip
end
local lockBtn = Instance.new("TextButton")
lockBtn.Position=UDim2.new(1,-88,0.5,-13); lockBtn.Size=UDim2.new(0,46,0,26)
lockBtn.BackgroundColor3=Color3.fromRGB(16,13,11); lockBtn.BorderSizePixel=0; lockBtn.RichText=true
lockBtn.Text=rich("LOCK"); lockBtn.TextColor3=Color3.fromRGB(255,255,255)
lockBtn.TextSize=9; lockBtn.Font=Enum.Font.GothamBlack; lockBtn.AutoButtonColor=false; lockBtn.Parent=Header
Instance.new("UICorner",lockBtn).CornerRadius=UDim.new(0,13)
local lStroke=Instance.new("UIStroke",lockBtn); lStroke.Thickness=1; lStroke.Color=CARD_STROKE; lStroke.Transparency=0.35
GUI_LOCKED = false
lockBtn.MouseButton1Click:Connect(function()
   GUI_LOCKED = not GUI_LOCKED
   lockBtn.Text = GUI_LOCKED and rich("LOCKED") or rich("LOCK")
   lockBtn.TextColor3 = GUI_LOCKED and onColor() or Color3.fromRGB(255,255,255)
end)
local minBtn = Instance.new("TextButton")
minBtn.Position=UDim2.new(1,-40,0.5,-13); minBtn.Size=UDim2.new(0,34,0,26)
minBtn.BackgroundColor3=Color3.fromRGB(16,13,11); minBtn.BorderSizePixel=0; minBtn.RichText=true
minBtn.Text=rich("-"); minBtn.TextColor3=Color3.fromRGB(255,255,255)
minBtn.TextSize=13; minBtn.Font=Enum.Font.GothamBlack; minBtn.AutoButtonColor=false; minBtn.Parent=Header
Instance.new("UICorner",minBtn).CornerRadius=UDim.new(0,13)
local mStroke=Instance.new("UIStroke",minBtn); mStroke.Thickness=1; mStroke.Color=CARD_STROKE; mStroke.Transparency=0.35
minBtn.MouseButton1Click:Connect(function() Frame.Visible=false end)
local Div = Instance.new("Frame"); Div.Position=UDim2.new(0,18,0,76); Div.Size=UDim2.new(1,-36,0,2)
Div.BackgroundColor3=TEXT_WHITE; Div.BorderSizePixel=0; Div.Parent=Frame
do
   local g=Instance.new("UIGradient",Div)
   g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(70,60,45))
   g.Transparency=NumberSequence.new(0.25,0.85)
   local sweepLine = Instance.new("Frame"); sweepLine.ZIndex=4
   sweepLine.Size=UDim2.new(0,74,0,2); sweepLine.BackgroundColor3=onColor()
   sweepLine.BackgroundTransparency=0.15; sweepLine.BorderSizePixel=0; sweepLine.Parent=Div
   themeReg(sweepLine,"BackgroundColor3")
   Instance.new("UICorner",sweepLine).CornerRadius=UDim.new(1,0)
   task.spawn(function()
      while sweepLine and sweepLine.Parent do
         sweepLine.Position=UDim2.new(0,-74,0,0)
         local tw=TS:Create(sweepLine,TweenInfo.new(2.4,Enum.EasingStyle.Linear),{Position=UDim2.new(1,0,0,0)})
         tw:Play();tw.Completed:Wait()
      end
   end)
end
task.spawn(function()
   while headerStats and headerStats.Parent do
      RunService.RenderStepped:Wait()
      headerStats.Text=string.format("<b><i>Speed: %.1f  |  Mode: %s</i></b>",SPD.shown,resolveSpeedMode())
      clockLbl.Text=rich(os.date("%H:%M"))
   end
end)
local GeneralBG = Instance.new("ImageLabel"); GeneralBG.Name="GeneralBackground"; GeneralBG.ZIndex=0
GeneralBG.Position=UDim2.new(0,12,0,88); GeneralBG.Size=UDim2.new(1,-24,1,-212)
GeneralBG.BackgroundColor3=Color3.fromRGB(6,5,4); GeneralBG.BackgroundTransparency=0.02; GeneralBG.BorderSizePixel=0
GeneralBG.Image="rbxassetid://100782004631885"; GeneralBG.ImageTransparency=0.1; GeneralBG.ScaleType=Enum.ScaleType.Crop
GeneralBG.Parent=Frame
Instance.new("UICorner",GeneralBG).CornerRadius=UDim.new(0,14)
local GenBGStroke=Instance.new("UIStroke",GeneralBG); GenBGStroke.Color=CARD_STROKE; GenBGStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
GenBGStroke.Transparency=0.5; GenBGStroke.Thickness=1.2
task.spawn(function()
   local t=0
   while GeneralBG.Parent and t<3 do
      task.wait(0.2); t=t+0.2
      local ok,loaded=pcall(function() return GeneralBG.IsLoaded end)
      if ok and loaded then return end
   end
   if GeneralBG.Parent and t>=3 then
      pcall(function() GeneralBG.Image="rbxthumb://type=Asset&id=100782004631885&w=420&h=420" end)
   end
end)
local shade=Instance.new("Frame"); shade.Name="BgShade"; shade.ZIndex=1
shade.Size=UDim2.new(1,0,1,0); shade.BackgroundColor3=Color3.fromRGB(9,8,6); shade.BorderSizePixel=0; shade.Parent=GeneralBG
Instance.new("UICorner",shade).CornerRadius=UDim.new(0,14)
local GenBGGrad=Instance.new("UIGradient",shade)
GenBGGrad.Color=ColorSequence.new(Color3.fromRGB(13,11,8),Color3.fromRGB(6,5,4))
GenBGGrad.Rotation=135; GenBGGrad.Transparency=NumberSequence.new(0.3,0.62)
do
   local wm = Instance.new("TextLabel"); wm.Name="Watermark"; wm.ZIndex=2
   wm.Position=UDim2.new(0.5,-110,0.5,-14); wm.Size=UDim2.new(0,220,0,28)
   wm.BackgroundTransparency=1; wm.Text="MEOWL DUELS"; wm.TextColor3=onColor()
   wm.TextTransparency=0.92; wm.TextSize=32
   wm.Font=Enum.Font.GothamBlack; wm.TextXAlignment=Enum.TextXAlignment.Center; wm.Parent=GeneralBG
   themeReg(wm,"TextColor3")
   local wg=Instance.new("UIGradient",wm); wg.Color=accentSequence(); wg.Rotation=25; table.insert(GRADS,wg)
   spinGradient(wg,0.9)
end
local Content = Instance.new("Frame"); Content.Name="Content"; Content.ZIndex=5
Content.Position=UDim2.new(0,16,0,88); Content.Size=UDim2.new(1,-32,1,-204)
Content.BackgroundTransparency=1; Content.Parent=Frame
local PMov = makePage(Content, "MeowlPage_MOVEMENT", 1, true)
sectionHeader(PMov, "SPEED CONFIGURATION")
inputRow(PMov, "Normal Speed", "59.5")
inputRow(PMov, "Carry Speed", "28.8")
toggleRow(PMov, "Carry Mode", "Q", false)
toggleRow(PMov, "Auto Carry Mode", nil, false)
toggleRow(PMov, "Auto Lagger Carry Steal Speed", nil, false)
sectionHeader(PMov, "LAGGER CONFIGURATION")
inputRow(PMov, "Lagger Normal Speed", "40")
inputRow(PMov, "Lagger Carry Speed", "20")
toggleRow(PMov, "Lagger Mode", "R", false)
modeSelector(PMov, "LAGGER NORMAL", "LAGGER CARRY")
sectionHeader(PMov, "DROP BRAINROT")
actionRow(PMov, "Drop", "X", "DROP")
sectionHeader(PMov, "TP DOWN")
actionRow(PMov, "TP Down", "F", "TP DOWN")
toggleRow(PMov, "Auto TP Down", nil, false)
inputRow(PMov, "Auto TP Height", "20")
sectionHeader(PMov, "JUMP")
toggleRow(PMov, "Infinite Jump", nil, false)
toggleRow(PMov, "Hold Infinite Jump", nil, false)
toggleRow(PMov, "Anti Ragdoll", nil, false)
toggleRow(PMov, "Unwalk", nil, false)
toggleRow(PMov, "Try Hard Animation", nil, false)
local animationPackRow, animationPackButton, animationPackContainer = dropdownRow(PMov, "Animation Pack", "Off  v")
arrowSelector(PMov, "Sky", {"Off","Stars","Sunset","Night","Galaxy"})
arrowSelector(PMov, "Korblox", {"Off","Right Leg","Left Leg","Both"})
sectionHeader(PMov, "AUTO PATH")
toggleRow(PMov, "Auto Left", "Z", false)
toggleRow(PMov, "Auto Right", "C", false)
local PSteal = makePage(Content, "MeowlPage_STEAL", 2, false)
sectionHeader(PSteal, "STEAL CONFIGURATION")
toggleRow(PSteal, "Auto Steal", nil, true)
inputRow(PSteal, "Radius", "62")
inputRow(PSteal, "Duration", "1.3")
inputRow(PSteal, "Bar Size", "100")
local PCombat = makePage(Content, "MeowlPage_COMBAT", 3, false)
sectionHeader(PCombat, "BAT AIMBOT")
toggleRow(PCombat, "Bat Aimbot", "E", false)
modeSelector(PCombat, "DEFAULT", "BYPASS")
inputRow(PCombat, "Auto Bat Speed", "48")
toggleRow(PCombat, "Auto Swing", nil, false)
toggleRow(PCombat, "Mirror TP", nil, false)
toggleRow(PCombat, "TP Bat", "V", false)
modeSelector(PCombat, "SURE HIT", "HIGH PING")
sectionHeader(PCombat, "PROTECTION")
toggleRow(PCombat, "Safe Mode", nil, false)
toggleRow(PCombat, "Anti Die", nil, true)
sectionHeader(PCombat, "COUNTERS")
toggleRow(PCombat, "Bat Counter", nil, false)
toggleRow(PCombat, "Medusa Counter", nil, false)
toggleRow(PCombat, "Auto Counter", nil, false)
sectionHeader(PCombat, "BODY LOCK")
toggleRow(PCombat, "Body Lock", nil, false)
inputRow(PCombat, "Lock Radius", "20")
local PMisc = makePage(Content, "MeowlPage_MISC", 4, false)
sectionHeader(PMisc, "RESET")
actionRow(PMisc, "Insta Reset", "T", "RESET")
toggleRow(PMisc, "Medusa Auto Reset", nil, false)
sectionHeader(PMisc, "APPEARANCE")
arrowSelector(PMisc, "Side Profile", {"PLAYER","OUTLINE","SILHOUETTE"})
toggleRow(PMisc, "Headless", nil, false)
toggleRow(PMisc, "Anti-Lag", nil, false)
toggleRow(PMisc, "Potato Graphics", nil, false)
toggleRow(PMisc, "FOV Change", nil, false)
inputRow(PMisc, "FOV Value", "120")
toggleRow(PMisc, "Stretch Res", nil, false)
local _, stretchValueBox=inputRow(PMisc, "Stretch Res Value", "0.8")
stretchRezBox=stretchValueBox
toggleRow(PMisc, "ESP", nil, true)
toggleRow(PMisc, "Full Bright", nil, false)
toggleRow(PMisc, "Show Tracer", nil, true)
toggleRow(PMisc, "Esp Player Speed", nil, false)
local PSett = makePage(Content, "MeowlPage_SETTINGS", 5, false)
sectionHeader(PSett, "SETTINGS")
local _, uiSizeBox = inputRow(PSett, "UI Size", tostring(GUI_SCALE_PCT))
inputRow(PSett, "Screen Button Size", "60")
arrowSelector(PSett, "Screen Button Shape", {"SQUARE","ROUNDED","SQUIRCLE","PILL","CIRCLE","DIAMOND","STAR"}, function(idx,value)
   MB_SHAPE=tostring(value)
   if applyButtonScale then applyButtonScale(MB_SCALE) end
end)
toggleRow(PSett, "Lock Screen Buttons", nil, false)
toggleRow(PSett, "Hide Screen Buttons", nil, false)
toggleRow(PSett, "Circle Screen Buttons", nil, false)
local _, saveScreenButtonsBtn = fullActionRow(PSett, "Save All Positions")
local _, resetScreenButtonsBtn = fullActionRow(PSett, "Reset All Positions")
local _, resetBtn = fullActionRow(PSett, "Reset All Settings")
toggleRow(PSett, "Auto Save", nil, true)
local _, uiToggleBtn = keybindRow(PSett, "UI Toggle Key", "LeftControl")
local _, closeBtn = fullActionRow(PSett, "Close Menu")
uiSizeBox.FocusLost:Connect(function()
   local v = tonumber(uiSizeBox.Text)
   if v then
      v=applyUiScalePercent(v)
      uiSizeBox.Text=tostring(v)
      saveConfig()
   end
end)
do
   local listening = false
   uiToggleBtn.MouseButton1Click:Connect(function()
      if listening then return end; listening=true; uiToggleBtn.Text="..."
      local cn; cn=UserInputService.InputBegan:Connect(function(inp,gpe)
         if gpe then return end
         if inp.UserInputType==Enum.UserInputType.Keyboard then
            UIToggleKey=inp.KeyCode; uiToggleBtn.Text=inp.KeyCode.Name; listening=false; cn:Disconnect()
         end
      end)
   end)
end
local StatusBar = Instance.new("Frame"); StatusBar.Name="StatusBar"; StatusBar.ZIndex=6
StatusBar.Position=UDim2.new(0,12,1,-108); StatusBar.Size=UDim2.new(1,-24,0,20)
StatusBar.BackgroundTransparency=1; StatusBar.Parent=Frame
do
   local function makeChip(pos,w)
      local chip=Instance.new("Frame")
      chip.Position=pos; chip.Size=UDim2.new(0,w,1,0)
      chip.BackgroundColor3=Color3.fromRGB(13,11,9); chip.BorderSizePixel=0; chip.ZIndex=7; chip.Parent=StatusBar
      Instance.new("UICorner",chip).CornerRadius=UDim.new(0,11)
      local s=Instance.new("UIStroke",chip); s.Thickness=1; s.Color=CARD_STROKE; s.Transparency=0.4
      local cg=Instance.new("UIGradient",chip); cg.Rotation=90
      cg.Color=ColorSequence.new(Color3.fromRGB(25,21,17),Color3.fromRGB(10,8,6))
      return chip
   end
   local modeChip=makeChip(UDim2.new(0,0,0,0),128)
   local modeCap=Instance.new("TextLabel")
   modeCap.Position=UDim2.new(0,9,0,0); modeCap.Size=UDim2.new(0,34,1,0)
   modeCap.BackgroundTransparency=1; modeCap.RichText=true; modeCap.Text=rich("MODE")
   modeCap.TextColor3=TEXT_DIM; modeCap.TextSize=8; modeCap.Font=Enum.Font.GothamBlack
   modeCap.TextXAlignment=Enum.TextXAlignment.Left; modeCap.Parent=modeChip
   modeValLbl=Instance.new("TextLabel")
   modeValLbl.Position=UDim2.new(0,46,0,0); modeValLbl.Size=UDim2.new(1,-52,1,0)
   modeValLbl.BackgroundTransparency=1; modeValLbl.RichText=true; modeValLbl.Text=rich("Normal")
   modeValLbl.TextColor3=Color3.fromRGB(255,255,255); modeValLbl.TextSize=9
   modeValLbl.Font=Enum.Font.GothamBlack; modeValLbl.TextXAlignment=Enum.TextXAlignment.Left; modeValLbl.Parent=modeChip
   local fpsChip=makeChip(UDim2.new(0,134,0,0),104)
   local fpsDot=Instance.new("Frame")
   fpsDot.Position=UDim2.new(0,9,0.5,-2.5); fpsDot.Size=UDim2.new(0,5,0,5)
   fpsDot.BackgroundColor3=Color3.fromRGB(120,255,170); fpsDot.BorderSizePixel=0; fpsDot.Parent=fpsChip
   Instance.new("UICorner",fpsDot).CornerRadius=UDim.new(1,0)
   local fpsLabel=Instance.new("TextLabel")
   fpsLabel.Position=UDim2.new(0,19,0,0); fpsLabel.Size=UDim2.new(1,-23,1,0)
   fpsLabel.BackgroundTransparency=1; fpsLabel.RichText=true; fpsLabel.Text=rich("FPS 0")
   fpsLabel.TextColor3=TEXT_PRIMARY; fpsLabel.TextSize=8; fpsLabel.Font=Enum.Font.GothamBlack
   fpsLabel.TextXAlignment=Enum.TextXAlignment.Left; fpsLabel.Parent=fpsChip
   local pingChip=makeChip(UDim2.new(0,244,0,0),104)
   local pingDot=Instance.new("Frame")
   pingDot.Position=UDim2.new(0,9,0.5,-2.5); pingDot.Size=UDim2.new(0,5,0,5)
   pingDot.BackgroundColor3=Color3.fromRGB(120,255,170); pingDot.BorderSizePixel=0; pingDot.Parent=pingChip
   Instance.new("UICorner",pingDot).CornerRadius=UDim.new(1,0)
   local pingLabel=Instance.new("TextLabel")
   pingLabel.Position=UDim2.new(0,19,0,0); pingLabel.Size=UDim2.new(1,-23,1,0)
   pingLabel.BackgroundTransparency=1; pingLabel.RichText=true; pingLabel.Text=rich("PING 0ms")
   pingLabel.TextColor3=TEXT_PRIMARY; pingLabel.TextSize=8; pingLabel.Font=Enum.Font.GothamBlack
   pingLabel.TextXAlignment=Enum.TextXAlignment.Left; pingLabel.Parent=pingChip
   local timeChip=makeChip(UDim2.new(1,-110,0,0),110)
   local timeLabel=Instance.new("TextLabel")
   timeLabel.Size=UDim2.new(1,0,1,0); timeLabel.BackgroundTransparency=1; timeLabel.RichText=true
   timeLabel.Text=rich(""); timeLabel.TextColor3=Color3.fromRGB(255,255,255); timeLabel.TextSize=8
   timeLabel.Font=Enum.Font.GothamBlack; timeLabel.TextXAlignment=Enum.TextXAlignment.Right
   timeLabel.Parent=timeChip
   task.spawn(function()
       local frames,last=0,tick()
       local stats=game:GetService("Stats")
       while StatusBar.Parent do
           RunService.RenderStepped:Wait();frames=frames+1
           local now=tick()
           if now-last>=1 then
               local fps=frames;frames=0;last=now;local ping=0
               pcall(function() ping=math.floor(stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
               fpsLabel.Text=rich(string.format("FPS %d",fps))
               local fc=fps>=50 and Color3.fromRGB(120,255,170) or (fps>=30 and Color3.fromRGB(255,210,90) or Color3.fromRGB(255,90,90))
               fpsLabel.TextColor3=fc; fpsDot.BackgroundColor3=fc
               pingLabel.Text=rich(string.format("PING %dms",ping))
               local pc2=ping<=80 and Color3.fromRGB(120,255,170) or (ping<=150 and Color3.fromRGB(255,210,90) or Color3.fromRGB(255,90,90))
               pingLabel.TextColor3=pc2; pingDot.BackgroundColor3=pc2
               timeLabel.Text=rich(os.date("%H:%M:%S"))
           end
       end
   end)
end
local Dock = Instance.new("Frame"); Dock.Name="Dock"; Dock.ZIndex=8
Dock.Position=UDim2.new(0,10,1,-84); Dock.Size=UDim2.new(1,-20,0,74)
Dock.BackgroundColor3=Color3.fromRGB(11,9,7); Dock.BorderSizePixel=0; Dock.ClipsDescendants=true; Dock.Parent=Frame
Instance.new("UICorner",Dock).CornerRadius=UDim.new(0,18)
do
   local dg=Instance.new("UIGradient",Dock); dg.Rotation=90
   dg.Color=ColorSequence.new(Color3.fromRGB(18,15,12),Color3.fromRGB(9,8,6))
   local ds=Instance.new("UIStroke",Dock); ds.Thickness=1.2; ds.Color=CARD_STROKE; ds.Transparency=0.35
   local rail=Instance.new("Frame")
   rail.Position=UDim2.new(0,14,0,0); rail.Size=UDim2.new(1,-28,0,2)
   rail.BackgroundColor3=onColor(); rail.BackgroundTransparency=0.55; rail.BorderSizePixel=0; rail.ZIndex=9; rail.Parent=Dock
   themeReg(rail,"BackgroundColor3")
   Instance.new("UICorner",rail).CornerRadius=UDim.new(1,0)
   local rgrad=Instance.new("UIGradient",rail); rgrad.Color=accentSequence(); table.insert(GRADS,rgrad)
   task.spawn(function()
      while rail and rail.Parent do
         rail.BackgroundTransparency=0.5+math.sin(tick()*1.1)*0.18
         task.wait(0.04)
      end
   end)
end
local tabList = Instance.new("Frame"); tabList.ZIndex=9
tabList.Position=UDim2.new(0,8,0,13); tabList.Size=UDim2.new(1,-16,0,46)
tabList.BackgroundTransparency=1; tabList.Parent=Dock
local TabHL = Instance.new("Frame"); TabHL.ZIndex=8
TabHL.Position=UDim2.new(0,0,0,13); TabHL.Size=UDim2.new(0,112,0,46)
TabHL.BackgroundColor3=onColor(); TabHL.BackgroundTransparency=0.8; TabHL.BorderSizePixel=0; TabHL.Parent=Dock
themeReg(TabHL,"BackgroundColor3")
Instance.new("UICorner",TabHL).CornerRadius=UDim.new(0,12)
do
   local s=Instance.new("UIStroke",TabHL); s.Color=onColor(); s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; s.Transparency=0.15; s.Thickness=1.8; s.Parent=TabHL
   themeReg(s,"Color")
   local g=Instance.new("UIGradient",TabHL); g.Color=accentSequence(); g.Rotation=0; g.Transparency=NumberSequence.new(0.6,0.9); g.Parent=TabHL
   table.insert(GRADS,g)
   task.spawn(function()
      while TabHL and TabHL.Parent do
         TabHL.BackgroundTransparency=0.74+math.sin(tick()*1.4)*0.08
         task.wait(0.04)
      end
   end)
   local sweep=Instance.new("Frame")
   sweep.Size=UDim2.new(0,26,1,0); sweep.BackgroundColor3=Color3.fromRGB(255,255,255)
   sweep.BackgroundTransparency=0.86; sweep.BorderSizePixel=0; sweep.ZIndex=10; sweep.Parent=Dock
   local swg=Instance.new("UIGradient",sweep); swg.Color=accentSequence(); table.insert(GRADS,swg)
   Instance.new("UICorner",sweep).CornerRadius=UDim.new(1,0)
   task.spawn(function()
      while sweep and sweep.Parent do
         sweep.Position=UDim2.new(0,-30,0,0)
         local tw=TweenService:Create(sweep,TweenInfo.new(2.6,Enum.EasingStyle.Linear),{Position=UDim2.new(1,4,0,0)})
         tw:Play(); tw.Completed:Wait()
      end
   end)
end
local function makeDockTab(parent, name, text, active, x)
   local b = Instance.new("TextButton"); b.Name=name; b.Position=UDim2.new(0,x,0,0); b.Size=UDim2.new(0,112,0,46)
   b.BackgroundColor3=active and Color3.fromRGB(24,20,16) or Color3.fromRGB(255,255,255)
   b.BackgroundTransparency=active and 0.15 or 1
   b.BorderSizePixel=0; b.RichText=true
   b.Text=rich(string.upper(text))
   b.TextColor3=active and Color3.fromRGB(255,255,255) or Color3.fromRGB(134,128,117)
   b.TextSize=10; b.Font=Enum.Font.GothamBlack; b.AutoButtonColor=false; b.Parent=parent
   Instance.new("UICorner",b).CornerRadius=UDim.new(0,12)
   local g = Instance.new("UIGradient",b); g.Rotation=90; g.Color=accentSequence(); g.Transparency=NumberSequence.new(0.5,0.95)
   table.insert(GRADS,g)
   local dm = Instance.new("Frame")
   dm.Position=UDim2.new(0,10,0.5,-4); dm.Size=UDim2.new(0,8,0,8)
   dm.Rotation=45; dm.BackgroundColor3=active and onColor() or Color3.fromRGB(86,80,70)
   dm.BorderSizePixel=0; dm.Parent=b
   themeReg(dm,"BackgroundColor3")
   Instance.new("UICorner",dm).CornerRadius=UDim.new(0,2)
   local st = Instance.new("UIStroke",b); st.Thickness=active and 1.3 or 1
   st.Color=active and onColor() or Color3.fromRGB(46,42,34); st.Transparency=active and 0.1 or 0.6
   themeReg(st,"Color")
   b:SetAttribute("Active",active==true)
   addThemeRefresher(function()
      if b.Parent then
         local isActive=b:GetAttribute("Active")
         st.Color=isActive and onColor() or Color3.fromRGB(46,42,34)
         dm.BackgroundColor3=isActive and onColor() or Color3.fromRGB(86,80,70)
      end
   end)
   b.MouseEnter:Connect(function()
      if not b:GetAttribute("Active") then
         TweenService:Create(b,TWEEN_FAST,{BackgroundColor3=Color3.fromRGB(24,20,16),BackgroundTransparency=0.4}):Play()
      end
   end)
   b.MouseLeave:Connect(function()
      if not b:GetAttribute("Active") then
         TweenService:Create(b,TWEEN_FAST,{BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=1}):Play()
      end
   end)
   return b
end
local TM = makeDockTab(tabList,"Tab_MOVEMENT","MOVEMENT",true,0)
local TSt = makeDockTab(tabList,"Tab_STEAL","STEAL",false,118)
local TC = makeDockTab(tabList,"Tab_COMBAT","COMBAT",false,236)
local TMi = makeDockTab(tabList,"Tab_MISC","MISC",false,354)
local TSe = makeDockTab(tabList,"Tab_SETTINGS","SETTINGS",false,472)
local Pages = {MOVEMENT=PMov, STEAL=PSteal, COMBAT=PCombat, MISC=PMisc, SETTINGS=PSett}
local Tabs  = {MOVEMENT=TM, STEAL=TSt, COMBAT=TC, MISC=TMi, SETTINGS=TSe}
local curTab = "MOVEMENT"
local function switchTab(name)
   if curTab == name then return end; curTab = name
   for k,p in pairs(Pages) do p.Visible = (k==name) end
   for k,b in pairs(Tabs) do
      local act = (k==name)
      b:SetAttribute("Active",act)
      b.BackgroundColor3 = act and Color3.fromRGB(24,20,16) or Color3.fromRGB(255,255,255)
      b.BackgroundTransparency = act and 0.15 or 1
      b.TextColor3 = act and Color3.fromRGB(255,255,255) or Color3.fromRGB(134,128,117)
      local st = b:FindFirstChildOfClass("UIStroke")
      if st then
         st.Color = act and onColor() or Color3.fromRGB(46,42,34)
         st.Transparency = act and 0.1 or 0.6
         st.Thickness = act and 1.3 or 1
      end
   end
   local ab = Tabs[name]
   if ab then
      TweenService:Create(TabHL, TWEEN_MED, {Position=UDim2.new(0,ab.Position.X.Offset,0,13)}):Play()
   end
end
TM.MouseButton1Click:Connect(function() switchTab("MOVEMENT") end)
TSt.MouseButton1Click:Connect(function() switchTab("STEAL") end)
TC.MouseButton1Click:Connect(function() switchTab("COMBAT") end)
TMi.MouseButton1Click:Connect(function() switchTab("MISC") end)
TSe.MouseButton1Click:Connect(function() switchTab("SETTINGS") end)
local NotifFrame = Instance.new("Frame"); NotifFrame.Position=UDim2.new(1,-262,1,-396)
NotifFrame.Size=UDim2.new(0,250,0,380); NotifFrame.BackgroundTransparency=1; NotifFrame.Parent=RaVe
do local l=Instance.new("UIListLayout"); l.Padding=UDim.new(0,8); l.VerticalAlignment=Enum.VerticalAlignment.Bottom; l.SortOrder=Enum.SortOrder.LayoutOrder; l.Parent=NotifFrame end
local function notify(text, dur)
   dur = dur or 3
   local n = Instance.new("Frame"); n.Size=UDim2.new(1,0,0,44); n.BackgroundColor3=Color3.fromRGB(9,7,5)
   n.BackgroundTransparency=0.02; n.BorderSizePixel=0; n.Parent=NotifFrame
   Instance.new("UICorner",n).CornerRadius=UDim.new(0,13)
   local ns=Instance.new("UIStroke",n); ns.Color=onColor(); ns.Transparency=0.2; ns.Thickness=1.6; ns.Parent=n
   themeReg(ns,"Color")
   local ng=Instance.new("UIGradient",n); ng.Rotation=0; ng.Color=accentSequence(); ng.Transparency=NumberSequence.new(0.86,0.97); ng.Parent=n
   table.insert(GRADS,ng)
   local indicator=Instance.new("Frame"); indicator.Size=UDim2.new(0,4,0.62,0); indicator.Position=UDim2.new(0,7,0.19,0)
   indicator.BackgroundColor3=onColor(); indicator.BorderSizePixel=0; indicator.Parent=n
   themeReg(indicator,"BackgroundColor3")
   Instance.new("UICorner",indicator).CornerRadius=UDim.new(0,2)
   local nl=Instance.new("TextLabel"); nl.Size=UDim2.new(1,-26,1,0); nl.Position=UDim2.new(0,18,0,0)
   nl.BackgroundTransparency=1; nl.RichText=true; nl.Text=rich(text); nl.TextColor3=TEXT_PRIMARY; nl.TextSize=11
   nl.Font=Enum.Font.GothamBlack; nl.TextXAlignment=Enum.TextXAlignment.Left
   nl.TextTruncate=Enum.TextTruncate.AtEnd; nl.Parent=n
   task.delay(dur, function()
       TweenService:Create(n,TweenInfo.new(0.4),{BackgroundTransparency=1}):Play()
       TweenService:Create(nl,TweenInfo.new(0.4),{TextTransparency=1}):Play()
       TweenService:Create(ns,TweenInfo.new(0.4),{Transparency=1}):Play()
       task.delay(0.45,function() n:Destroy() end)
   end)
end
local toggleBtn = Instance.new("TextButton")
toggleBtn.Name="MeowlToggle"; toggleBtn.ZIndex=50
toggleBtn.Position=UDim2.new(0,14,0.35,0); toggleBtn.Size=UDim2.new(0,96,0,34)
toggleBtn.BackgroundColor3=Color3.fromRGB(12,10,8); toggleBtn.BackgroundTransparency=0
toggleBtn.RichText=true; toggleBtn.Text=rich("MEOWL")
toggleBtn.TextColor3=Color3.fromRGB(255,255,255); toggleBtn.TextSize=10
toggleBtn.Font=Enum.Font.GothamBlack; toggleBtn.AutoButtonColor=false; toggleBtn.Active=true; toggleBtn.Parent=RaVe
toggleBtn.Visible=true
do
   local pop=Instance.new("UIScale",toggleBtn)
   pop.Scale=0.6
   TweenService:Create(pop,TweenInfo.new(0.28,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
end
Instance.new("UICorner",toggleBtn).CornerRadius=UDim.new(1,0)
local tgStroke=Instance.new("UIStroke",toggleBtn); tgStroke.Thickness=2.2; tgStroke.Color=onColor(); tgStroke.Transparency=0.15
themeReg(tgStroke,"Color")
local tgGrad=Instance.new("UIGradient",tgStroke); tgGrad.Color=accentSequence(); table.insert(GRADS,tgGrad)
spinGradient(tgGrad,3)
local tgHalo=Instance.new("UIStroke",toggleBtn); tgHalo.Thickness=5; tgHalo.Transparency=0.86; tgHalo.Color=onColor()
themeReg(tgHalo,"Color")
local tgHaloGrad=Instance.new("UIGradient",tgHalo); tgHaloGrad.Color=accentSequence(); table.insert(GRADS,tgHaloGrad)
spinGradient(tgHaloGrad,-2)
uiToggleRef=toggleBtn
if TOGGLE_POS and type(TOGGLE_POS.x)=="number" then
   toggleBtn.Position=UDim2.new(0,TOGGLE_POS.x,0,TOGGLE_POS.y)
end
do
   local pillHeld,pillStart,pillOrigin,pillMoved=nil,nil,nil,false
   toggleBtn.InputBegan:Connect(function(inp)
      if GUI_LOCKED then return end
      if pillHeld~=nil then return end
      if inp.UserInputType~=Enum.UserInputType.Touch and inp.UserInputType~=Enum.UserInputType.MouseButton1 then return end
      pillHeld=inp; pillStart=inp.Position; pillOrigin=toggleBtn.Position; pillMoved=false
      inp.Changed:Connect(function()
         if inp.UserInputState==Enum.UserInputState.End then
            pillHeld=nil
            if toggleBtn.Parent then
               TOGGLE_POS={x=toggleBtn.Position.X.Offset,y=toggleBtn.Position.Y.Offset}
            end
         end
      end)
   end)
   UserInputService.InputChanged:Connect(function(inp)
      if not pillHeld or not pillStart or not pillOrigin then return end
      if inp.UserInputType~=Enum.UserInputType.Touch and inp.UserInputType~=Enum.UserInputType.MouseMovement then return end
      local delta=inp.Position-pillStart
      if delta.Magnitude>=8 then pillMoved=true end
      toggleBtn.Position=UDim2.new(pillOrigin.X.Scale,pillOrigin.X.Offset+delta.X,pillOrigin.Y.Scale,pillOrigin.Y.Offset+delta.Y)
   end)
   toggleBtn.MouseButton1Click:Connect(function()
      if pillMoved then pillMoved=false return end
      Frame.Visible=not Frame.Visible
   end)
end
do
   local dragging, dragInput, dragStart, startPosition=false,nil,nil,nil
   local function initDrag(input)
      if GUI_LOCKED then return end
      if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
         dragging=true; dragStart=input.Position; startPosition=Frame.Position
         input.Changed:Connect(function()
            if input.UserInputState==Enum.UserInputState.End then dragging=false end
         end)
      end
   end
   Header.InputBegan:Connect(initDrag)
   Frame.InputBegan:Connect(function(input)
      if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
         if input.Position.Y < Frame.AbsolutePosition.Y + 82 then
            initDrag(input)
         end
      end
   end)
   Frame.InputChanged:Connect(function(input)
      if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then dragInput=input end
   end)
   UserInputService.InputChanged:Connect(function(input)
      if dragging and input==dragInput and not GUI_LOCKED then
         local delta=input.Position-dragStart
         local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800,600)
         local absSize = Frame.AbsoluteSize
         local halfW, halfH = absSize.X*0.5, absSize.Y*0.5
         local nx = math.clamp(startPosition.X.Offset+delta.X, -vp.X/2+halfW, vp.X/2-halfW)
         local ny = math.clamp(startPosition.Y.Offset+delta.Y, -vp.Y/2+halfH, vp.Y/2-halfH)
         Frame.Position=UDim2.new(startPosition.X.Scale,nx,startPosition.Y.Scale,ny)
      end
   end)
end
UserInputService.InputBegan:Connect(function(inp,gpe)
   if gpe then return end
   if inp.UserInputType==Enum.UserInputType.Keyboard and inp.KeyCode==UIToggleKey then
      Frame.Visible=not Frame.Visible
   end
end)
refreshSpeedModeLabel()
local setToggleVisual
local VynxLogic = {}
VynxLogic.PACKS = {
    ["Adidas Sports"] = {
        WalkAnim = 18537392113,
        RunAnim  = 18537384940,
        JumpAnim = 18537380791,
        FallAnim = 18537367238,
        SwimIdle = 18537387180,
        Swim     = 18537389531,
        Animation1 = 18537376492,
        Animation2 = 18537371272,
        ClimbAnim = 18537363391,
    },
    ["Adidas Community"] = {
        WalkAnim = 122150855457006,
        RunAnim  = 82598234841035,
        JumpAnim = 75290611992385,
        FallAnim = 98600215928904,
        SwimIdle = 109346520324160,
        Swim     = 133308483266208,
        Animation1 = 122257458498464,
        Animation2 = 102357151005774,
        ClimbAnim = 88763136693023,
    },
    ["Adidas Aura"] = {
        WalkAnim = 83842218823011,
        RunAnim  = 118320322718866,
        JumpAnim = 109996626521204,
        FallAnim = 95603166884636,
        SwimIdle = 94922130551805,
        Swim     = 134530128383903,
        Animation1 = 110211186840347,
        Animation2 = 114191137265065,
        ClimbAnim = 97824616490448,
    },
    ["Wicked Popular"] = {
        WalkAnim = 92072849924640,
        RunAnim = 72301599441680,
        JumpAnim = 104325245285198,
        FallAnim = 121152442762481,
        Animation1 = 118832222982049,
        ClimbAnim = 131326830509784,
        SwimIdle = 113199415118199,
        Swim = 99384245425157,
        Animation2 = 76049494037641,
    },
    Elder = {
        WalkAnim = 10921111375,
        RunAnim  = 10921104374,
        JumpAnim = 10921107367,
        FallAnim = 10921105765,
        SwimIdle = 10921110146,
        Swim     = 10921108971,
        ClimbAnim = 10921100400,
        Animation1 = 10921101664,
        Animation2 = 10921102574,
    },
    Zombie = {
        WalkAnim = 10921355261,
        RunAnim  = 616163682,
        JumpAnim = 10921351278,
        FallAnim = 10921350320,
        SwimIdle = 10921353442,
        Swim     = 10921352344,
        Animation1 = 10921344533,
        Animation2 = 10921345304,
        ClimbAnim = 10921343576,
    },
    Mage = {
        WalkAnim = 10921152678,
        RunAnim  = 10921148209,
        JumpAnim = 10921149743,
        FallAnim = 10921148939,
        SwimIdle = 10921151661,
        Swim     = 10921150788,
        ClimbAnim = 10921143404,
        Animation1 = 10921144709,
        Animation2 = 10921145797,
    },
    ["Catwalk Glam"] = {
        WalkAnim = 109168724482748,
        RunAnim  = 81024476153754,
        JumpAnim = 116936326516985,
        FallAnim = 92294537340807,
        SwimIdle = 98854111361360,
        Swim     = 134591743181628,
        ClimbAnim = 119377220967554,
        Animation1 = 133806214992291,
        Animation2 = 94970088341563,
    },
    Astronaut = {
        WalkAnim = 10921046031,
        RunAnim  = 10921039308,
        JumpAnim = 10921042494,
        FallAnim = 10921040576,
        SwimIdle = 10921045006,
        Swim     = 10921044000,
        ClimbAnim = 10921032124,
        Animation1 = 10921034824,
        Animation2 = 10921036806,
    },
    ['Wicked "Dancing Through Life"'] = {
        WalkAnim = 73718308412641,
        RunAnim  = 135515454877967,
        JumpAnim = 78508480717326,
        FallAnim = 78147885297412,
        SwimIdle = 129183123083281,
        Swim     = 110657013921774,
        ClimbAnim = 129447497744818,
        Animation1 = 92849173543269,
        Animation2 = 132238900951109,
    },
    Werewolf = {
        WalkAnim = 10921342074,
        RunAnim  = 10921336997,
        JumpAnim = nil,
        FallAnim = 10921337907,
        SwimIdle = 10921341319,
        Swim     = 10921340419,
        ClimbAnim = 10921329322,
        Animation1 = 10921330408,
        Animation2 = 10921333667,
    },
    Superhero = {
        WalkAnim = 10921298616,
        RunAnim  = 10921291831,
        JumpAnim = 10921294559,
        FallAnim = 10921293373,
        SwimIdle = 10921297391,
        Swim     = 10921295495,
        ClimbAnim = 10921286911,
        Animation1 = 10921288909,
        Animation2 = 10921290167,
    },
    Toy = {
        WalkAnim = 10921312010,
        RunAnim  = 10921306285,
        JumpAnim = 10921308158,
        FallAnim = 10921307241,
        SwimIdle = 10921310341,
        Swim     = 10921309319,
        ClimbAnim = 10921300839,
        Animation1 = 10921301576,
        Animation2 = nil,
    },
    ["No Boundaries"] = {
        WalkAnim = 18747074203,
        RunAnim  = 18747070484,
        JumpAnim = 18747069148,
        FallAnim = 18747062535,
        SwimIdle = 18747071682,
        Swim     = 18747073181,
        ClimbAnim = 18747060903,
        Animation1 = 18747067405,
        Animation2 = 18747063918,
    },
    NFL = {
        WalkAnim = 110358958299415,
        RunAnim  = 117333533048078,
        JumpAnim = 119846112151352,
        FallAnim = 129773241321032,
        SwimIdle = 79090109939093,
        Swim     = 132697394189921,
        ClimbAnim = 134630013742019,
        Animation1 = 92080889861410,
        Animation2 = 74451233229259,
    },
    ["Amazon Unboxed"] = {
        WalkAnim = 90478085024465,
        RunAnim  = 134824450619865,
        JumpAnim = 121454505477205,
        FallAnim = 94788218468396,
        SwimIdle = 129126268464847,
        Swim     = 105962919001086,
        ClimbAnim = 121145883950231,
        Animation1 = 98281136301627,
        Animation2 = nil,
    },
    Vampire = {
        WalkAnim = 10921326949,
        RunAnim  = 10921320299,
        JumpAnim = 10921322186,
        FallAnim = 10921321317,
        SwimIdle = 10921325443,
        Swim     = 10921324408,
        ClimbAnim = 10921314188,
        Animation1 = 10921315373,
        Animation2 = nil,
    },
    Ninja = {
        Run=656118852, Walk=656121766, Jump=656117878, Fall=656115606,
        Swim=656119721, SwimIdle=656121397, Climb=656114359,
        Idle={656117400,656118341,886742569}
    },
    Robot = {
        Run=616091570, Walk=616095330, Jump=616090535, Fall=616087089,
        Swim=616092998, SwimIdle=616094091, Climb=616086039,
        Idle={616088211,616089559,885531463}
    },
    Levitation = {
        Run=616010382, Walk=616013216, Jump=616008936, Fall=616005863,
        Swim=616011509, SwimIdle=616012453, Climb=616003713,
        Idle={616006778,616008087,886862142}
    },
    Stylish = {
        Run=616140816, Walk=616146177, Jump=616139451, Fall=616134815,
        Swim=616143378, SwimIdle=616144772, Climb=616133594,
        Idle={616136790,616138447,886888594}
    },
    Bubbly = {
        Run=910025107, Walk=910034870, Jump=910016857, Fall=910001910,
        Swim=910028158, SwimIdle=910030921, Climb=909997997,
        Idle={910004836,910009958,1018536639}
    },
    Cartoon = {
        Run=742638842, Walk=742640026, Jump=742637942, Fall=742637151,
        Swim=742639220, SwimIdle=742639812, Climb=742636889,
        Idle={742637544,742638445,885477856}
    },
}
VynxLogic.animPack = "Adidas Sports"
VynxLogic.animPackEnabled = false
VynxLogic.savedAnimate = nil
function VynxLogic.waitForAnimate(char)
    for _ = 1, 40 do
        local a = char:FindFirstChild("Animate")
        if a and a:FindFirstChild("idle") and a:FindFirstChild("run") and a:FindFirstChild("walk") then
            return a
        end
        task.wait(0.1)
    end
    return nil
end
function VynxLogic.setAnim(animObj, id)
    if animObj and id then
        animObj.AnimationId = "rbxassetid://" .. tostring(id)
    end
end
function VynxLogic.stopAllTracks(hum)
    if not hum then return end
    for _, t in ipairs(hum:GetPlayingAnimationTracks()) do
        pcall(function() t:Stop(0) end)
    end
end
function VynxLogic.ensureAnim(folder, name)
    if not folder then return nil end
    local a = folder:FindFirstChild(name)
    if not a then
        a = Instance.new("Animation")
        a.Name = name
        a.Parent = folder
    end
    return a
end
function VynxLogic.ensureIdleSlots(idleFolder, n)
    if not idleFolder then return end
    n = n or 2
    for i=1,n do
        VynxLogic.ensureAnim(idleFolder, "Animation" .. i)
    end
end
function VynxLogic.pick(pack, ...)
    for i = 1, select("#", ...) do
        local k = select(i, ...)
        local v = pack[k]
        if v ~= nil then return v end
    end
    return nil
end
function VynxLogic.saveOriginalAnimate(char)
    if not char then return end
    if VynxLogic.savedAnimate then return end
    local animate = char:FindFirstChild("Animate")
    if animate then
        VynxLogic.savedAnimate = animate:Clone()
    end
end
function VynxLogic.restoreOriginalAnimate(char)
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        VynxLogic.stopAllTracks(hum)
    end
    local currentAnimate = char:FindFirstChild("Animate")
    if currentAnimate then
        currentAnimate:Destroy()
    end
    if VynxLogic.savedAnimate then
        local newAnimate = VynxLogic.savedAnimate:Clone()
        newAnimate.Parent = char
        newAnimate.Disabled = true
        task.wait(0.06)
        newAnimate.Disabled = false
    end
end
function VynxLogic.resetAnimations(char)
    if not char then return end
    VynxLogic.restoreOriginalAnimate(char)
end
local applyingAnim = false
function VynxLogic.applyAnimPack(packName)
    if not VynxLogic.animPackEnabled then
        local char = LP.Character
        if char then
            VynxLogic.resetAnimations(char)
        end
        return false
    end
    if applyingAnim then return false end
    applyingAnim = true
    local pack = VynxLogic.PACKS[packName]
    if not pack then
        applyingAnim = false
        return false
    end
    local char = LP.Character or LP.CharacterAdded:Wait()
    VynxLogic.saveOriginalAnimate(char)
    local animate = VynxLogic.waitForAnimate(char)
    if not animate then
        applyingAnim = false
        return false
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    VynxLogic.stopAllTracks(hum)
    local runObj   = VynxLogic.ensureAnim(animate:FindFirstChild("run"),   "RunAnim")
    local walkObj  = VynxLogic.ensureAnim(animate:FindFirstChild("walk"),  "WalkAnim")
    local jumpObj  = VynxLogic.ensureAnim(animate:FindFirstChild("jump"),  "JumpAnim")
    local fallObj  = VynxLogic.ensureAnim(animate:FindFirstChild("fall"),  "FallAnim")
    local climbObj = VynxLogic.ensureAnim(animate:FindFirstChild("climb"), "ClimbAnim")
    local swimObj  = VynxLogic.ensureAnim(animate:FindFirstChild("swim"),     "Swim")
    local swimIdleObj = VynxLogic.ensureAnim(animate:FindFirstChild("swimidle"), "SwimIdle")
    local idleFolder = animate:FindFirstChild("idle")
    VynxLogic.setAnim(walkObj,  VynxLogic.pick(pack, "WalkAnim", "Walk"))
    VynxLogic.setAnim(runObj,   VynxLogic.pick(pack, "RunAnim", "Run"))
    VynxLogic.setAnim(jumpObj,  VynxLogic.pick(pack, "JumpAnim", "Jump"))
    VynxLogic.setAnim(fallObj,  VynxLogic.pick(pack, "FallAnim", "Fall"))
    VynxLogic.setAnim(climbObj, VynxLogic.pick(pack, "ClimbAnim", "Climb"))
    VynxLogic.setAnim(swimObj,      VynxLogic.pick(pack, "Swim"))
    VynxLogic.setAnim(swimIdleObj,  VynxLogic.pick(pack, "SwimIdle") or VynxLogic.pick(pack, "Swim"))
    if idleFolder then
        local a1 = VynxLogic.pick(pack, "Animation1")
        local a2 = VynxLogic.pick(pack, "Animation2")
        if a1 or a2 then
            VynxLogic.ensureIdleSlots(idleFolder, 2)
            local id1 = a1 or a2
            local id2 = a2 or a1 or id1
            VynxLogic.setAnim(idleFolder:FindFirstChild("Animation1"), id1)
            VynxLogic.setAnim(idleFolder:FindFirstChild("Animation2"), id2)
        elseif pack.Idle and #pack.Idle > 0 then
            VynxLogic.ensureIdleSlots(idleFolder, math.max(2, #pack.Idle))
            VynxLogic.setAnim(idleFolder:FindFirstChild("Animation1"), pack.Idle[1])
            VynxLogic.setAnim(idleFolder:FindFirstChild("Animation2"), pack.Idle[2] or pack.Idle[1])
            for i = 3, #pack.Idle do
                local a = idleFolder:FindFirstChild("Animation" .. i)
                if a then VynxLogic.setAnim(a, pack.Idle[i]) end
            end
        end
    end
    animate.Disabled = true
    task.wait(0.06)
    animate.Disabled = false
    if hum then
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.Landed)
            task.wait(0.03)
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end)
    end
    VynxLogic.animPack = packName
    applyingAnim = false
    return true
end
selectedAnimPack = selectedAnimPack or "Adidas Sports"
animationPackEnabled = animationPackEnabled or false
medusaAutoResetEnabled = medusaAutoResetEnabled or false
autoResetOnRespawnEnabled = autoResetOnRespawnEnabled or false
batAimbotMode = batAimbotMode or "Default"
batTPMode = batTPMode or "Sure Hit"
bypassAimbotEnabled = bypassAimbotEnabled or false
bypassAimbotConn = bypassAimbotConn or nil
bypassPausedAutoTP = bypassPausedAutoTP or false
koruKorbloxMode = koruKorbloxMode or "Off"
potatoGraphicsEnabled = potatoGraphicsEnabled or false
antiLagRequested = antiLagRequested or false
autoCounterEnabled = autoCounterEnabled or false
local function bodyLockCandidate()
   local char=LP.Character
   local root=char and char:FindFirstChild("HumanoidRootPart")
   if not root then return nil end
   local best,bestDistance=nil,math.huge
   for _,player in ipairs(Players:GetPlayers()) do
       if player~=LP and player.Character then
           local hum=player.Character:FindFirstChildOfClass("Humanoid")
           local target=player.Character:FindFirstChild("UpperTorso") or player.Character:FindFirstChild("Torso") or player.Character:FindFirstChild("HumanoidRootPart")
           if hum and hum.Health>0 and target then
               local distance=(target.Position-root.Position).Magnitude
               if distance<=bodyLockRadius and distance<bestDistance then
                   best,bestDistance=target,distance
               end
           end
       end
   end
   return best
end
function stopBodyLock()
   bodyLockEnabled=false
   bodyLockTarget=nil
   if bodyLockConn then bodyLockConn:Disconnect();bodyLockConn=nil end
   local char=LP.Character
   local hum=char and char:FindFirstChildOfClass("Humanoid")
   if hum and not bypassAimbotEnabled and not BT.enabled then hum.AutoRotate=true end
end
function startBodyLock()
   if bodyLockConn then bodyLockConn:Disconnect();bodyLockConn=nil end
   bodyLockEnabled=true
   bodyLockConn=RunService.RenderStepped:Connect(function()
       if not bodyLockEnabled then return end
       if bypassAimbotEnabled or BT.enabled then return end
       local char=LP.Character
       local root=char and char:FindFirstChild("HumanoidRootPart")
       local hum=char and char:FindFirstChildOfClass("Humanoid")
       if not root or not hum or hum.Health<=0 then bodyLockTarget=nil;return end
       if bodyLockTarget and (not bodyLockTarget.Parent or (bodyLockTarget.Position-root.Position).Magnitude>bodyLockRadius*1.2) then
           bodyLockTarget=nil
       end
       bodyLockTarget=bodyLockTarget or bodyLockCandidate()
       if not bodyLockTarget then hum.AutoRotate=true;return end
       local lookAt=Vector3.new(bodyLockTarget.Position.X,root.Position.Y,bodyLockTarget.Position.Z)
       if (lookAt-root.Position).Magnitude>0.05 then
           hum.AutoRotate=false
           root.CFrame=root.CFrame:Lerp(CFrame.lookAt(root.Position,lookAt),0.3)
           root.AssemblyAngularVelocity=Vector3.zero
       end
   end)
end
local function applySideProfile(mode)
   sideProfileMode=mode or "PLAYER"
   local image=sideProfileImage
   local stroke=sideProfileStroke
   if not image then return end
   image.ImageColor3=Color3.fromRGB(255,255,255)
   image.ImageTransparency=0
   image.BackgroundColor3=Color3.fromRGB(9,8,6)
   image.BackgroundTransparency=0
   if stroke then stroke.Color=ACCENT;stroke.Transparency=0;stroke.Thickness=2 end
   if sideProfileMode=="OUTLINE" then
       image.ImageTransparency=0.18
       image.BackgroundTransparency=0.35
       if stroke then stroke.Thickness=4 end
   elseif sideProfileMode=="SILHOUETTE" then
       image.ImageColor3=Color3.fromRGB(0,0,0)
       image.BackgroundColor3=ACCENT
       image.BackgroundTransparency=0.35
       if stroke then stroke.Thickness=2.5 end
   end
end
addThemeRefresher(function() applySideProfile(sideProfileMode) end)
local function refreshLowGraphics()
   if antiLagRequested or potatoGraphicsEnabled then enableAntiLag() else disableAntiLag() end
end
local KORU_KORBLOX_MESH="rbxassetid://101851696"
local KORU_KORBLOX_TEX="rbxassetid://101851254"
local function applyKorbloxSide(char,side,enabled)
   if not char then return end
   local hum=char:FindFirstChildOfClass("Humanoid");if not hum then return end
   local tag="KuruKorblox"..side
   local old=char:FindFirstChild(tag);if old then old:Destroy() end
   if hum.RigType==Enum.HumanoidRigType.R6 then
       local leg=char:FindFirstChild(side.." Leg");if not leg then return end
       for _,child in ipairs(leg:GetChildren()) do
           if child:IsA("SpecialMesh") and child.Name==tag then child:Destroy() end
       end
       if not enabled then return end
       local mesh=Instance.new("SpecialMesh");mesh.Name=tag;mesh.MeshType=Enum.MeshType.FileMesh
       mesh.MeshId=KORU_KORBLOX_MESH;mesh.TextureId=KORU_KORBLOX_TEX;mesh.Parent=leg
   else
       local upper=char:FindFirstChild(side.."UpperLeg")
       local lower=char:FindFirstChild(side.."LowerLeg")
       local foot=char:FindFirstChild(side.."Foot")
       if not enabled then
           if upper then upper.Transparency=0 end;if lower then lower.Transparency=0 end;if foot then foot.Transparency=0 end
           return
       end
       if not upper then return end
       upper.Transparency=1;if lower then lower.Transparency=1 end;if foot then foot.Transparency=1 end
       local leg=Instance.new("Part");leg.Name=tag;leg.Size=Vector3.new(1,2,1);leg.Anchored=false
       leg.CanCollide=false;leg.Massless=true;leg.Color=Color3.fromRGB(64,64,64);leg.Parent=char
       local mesh=Instance.new("SpecialMesh");mesh.Name=tag.."Mesh";mesh.MeshType=Enum.MeshType.FileMesh
       mesh.MeshId=KORU_KORBLOX_MESH;mesh.TextureId=KORU_KORBLOX_TEX;mesh.Parent=leg
       local weld=Instance.new("Weld");weld.Part0=upper;weld.Part1=leg;weld.C0=CFrame.new(0,-0.8,0);weld.Parent=leg
   end
end
local function applyKuruKorblox(mode)
   koruKorbloxMode=mode or "Off"
   korbloxEnabled=false
   pcall(removeMeshItem,"Korblox")
   local char=LP.Character
   applyKorbloxSide(char,"Right",koruKorbloxMode=="Right Leg" or koruKorbloxMode=="Both")
   applyKorbloxSide(char,"Left",koruKorbloxMode=="Left Leg" or koruKorbloxMode=="Both")
end
local function bypassFindBat()
   local char=LP.Character;if not char then return nil end
   for _,tool in ipairs(char:GetChildren()) do
       if tool:IsA("Tool") and (tool.Name:lower():find("bat") or tool.Name:lower():find("slap")) then return tool end
   end
   local bp=LP:FindFirstChild("Backpack")
   if bp then for _,tool in ipairs(bp:GetChildren()) do
       if tool:IsA("Tool") and (tool.Name:lower():find("bat") or tool.Name:lower():find("slap")) then return tool end
   end end
end
local function bypassClosest()
   local root=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
   if not root then return nil,math.huge end
   local closest,dist=nil,math.huge
   for _,plr in ipairs(Players:GetPlayers()) do
       if plr~=LP and plr.Character then
           local target=plr.Character:FindFirstChild("HumanoidRootPart")
           local hum=plr.Character:FindFirstChildOfClass("Humanoid")
           if target and hum and hum.Health>0 then
               local d=(target.Position-root.Position).Magnitude
               if d<dist then closest,dist=target,d end
           end
       end
   end
   return closest,dist
end
function stopVynxBypass()
   if bypassAimbotConn then bypassAimbotConn:Disconnect();bypassAimbotConn=nil end
   bypassAimbotEnabled=false
   local char=LP.Character;local root=char and char:FindFirstChild("HumanoidRootPart")
   local hum=char and char:FindFirstChildOfClass("Humanoid")
   if root then root.AssemblyAngularVelocity=Vector3.zero end
   if hum then hum.AutoRotate=true end
   if bypassPausedAutoTP then
       bypassPausedAutoTP=false;autoTPEnabled=true
       if setAutoTPVisual then setAutoTPVisual(true) end
       startAutoTP()
   end
end
function startVynxBypass()
   if safeModeTryStart and not safeModeTryStart() then setToggleVisual("Bat Aimbot",false);return false end
   stopVynxBypass()
   if autoBatEnabled then disableAutoBat() end
   if autoLeftEnabled then autoLeftEnabled=false;stopAutoLeft() end
   if autoRightEnabled then autoRightEnabled=false;stopAutoRight() end
   if autoTPEnabled then bypassPausedAutoTP=true;stopAutoTP();if setAutoTPVisual then setAutoTPVisual(false) end end
   bypassAimbotEnabled=true
   local lastSwing=0
   bypassAimbotConn=RunService.Heartbeat:Connect(function()
       if not bypassAimbotEnabled then return end
       if isWalkSpeedZero() then stopVynxBypass();if autoBatSetVisual then autoBatSetVisual(false) end return end
       local char=LP.Character;local root=char and char:FindFirstChild("HumanoidRootPart")
       local hum=char and char:FindFirstChildOfClass("Humanoid")
       if not root or not hum or hum.Health<=0 then return end
       local bat=char:FindFirstChildOfClass("Tool") or bypassFindBat()
       if bat and bat.Parent~=char then pcall(function() hum:EquipTool(bat) end) end
       local target,dist=bypassClosest();if not target then return end
       local flat=Vector3.new(target.Position.X-root.Position.X,0,target.Position.Z-root.Position.Z)
       local look=flat.Magnitude>0.05 and flat.Unit or root.CFrame.LookVector
       local stand=target.Position-look*2.4
       if dist>3.3 then
           root.CFrame=CFrame.new(Vector3.new(stand.X,target.Position.Y,stand.Z),target.Position)
           root.AssemblyLinearVelocity=Vector3.new(0,root.AssemblyLinearVelocity.Y*0.15,0)
       else
           root.CFrame=CFrame.lookAt(root.Position,Vector3.new(target.Position.X,root.Position.Y,target.Position.Z))
       end
       root.AssemblyAngularVelocity=Vector3.zero;hum.AutoRotate=false
       if autoSwingEnabled and bat and tick()-lastSwing>=0.08 then lastSwing=tick();pcall(function() bat:Activate() end) end
   end)
   return true
end
LP.CharacterAdded:Connect(function(char)
   task.wait(0.5)
   if animationPackEnabled then VynxLogic.animPackEnabled=true;VynxLogic.applyAnimPack(selectedAnimPack) end
   if koruKorbloxMode~="Off" then applyKuruKorblox(koruKorbloxMode) end
   if medusaAutoResetEnabled then setupMedusa(char) end
end)
setToggleVisual = function(name, value)
   local item=Toggles[name]
   if item and item.set then item.set(value,true) end
end
local function bindToggle(name, callback)
   LogicHandlers[name]=function(on)
       callback(on)
       if saveConfig then saveConfig() end
   end
end
local function bindInput(name, callback)
   InputHandlers[name]=function(value, box)
       local accepted=callback(value,box)
       if accepted~=false and saveConfig then saveConfig() end
       return accepted
   end
end
bindInput("Normal Speed",function(v) if v>0 and v<=500 then NS=v return true end return false end)
bindInput("Carry Speed",function(v) if v>0 and v<=500 then CS=v return true end return false end)
bindInput("Lagger Normal Speed",function(v) if v>0 and v<=500 then LAGGER_SPEED=v return true end return false end)
bindInput("Lagger Carry Speed",function(v) if v>0 and v<=500 then LAGGER_CARRY_SPEED=v return true end return false end)
bindInput("Auto TP Height",function(v) if v>=0 and v<=500 then autoTPHeight=v return true end return false end)
bindInput("Radius",function(v)
   if v>=0.5 and v<=300 then
       STEAL_RADII.Normal=v
       if STEAL_MODE=="Normal" then Steal.StealRadius=v end
       return true
   end
   return false
end)
bindInput("Duration",function(v)
   if v>=0.1 and v<=10 then
       Steal.StealDuration=v
       GRAB.HOLD_MIN=v
       GRAB.HOLD_MAX=math.max(v+1.3,v)
       return true
   end
   return false
end)
bindInput("Bar Size",function(v)
   if v>=60 and v<=200 then
       STEAL_BAR_PCT=math.floor(v)
       if resizeAutoStealBar then resizeAutoStealBar(v) end
       return true
   end
   return false
end)
bindInput("Auto Bat Speed",function(v)
   if v>=10 and v<=250 then AUTO_BAT_SPEED=v return true end
   return false
end)
bindInput("Lock Radius",function(v)
   if v>=1 and v<=250 then
       bodyLockRadius=v
       bodyLockTarget=nil
       return true
   end
   return false
end)
bindInput("Screen Button Size",function(v)
   if v>=30 and v<=140 then MB_SCALE=v;if applyButtonScale then applyButtonScale(v) end;return true end
   return false
end)
bindInput("Stretch Res Value",function(v)
   if v>=0.1 and v<=3 then STRETCH_REZ_VALUE=v return true end
   return false
end)
bindInput("FOV Value",function(v)
   if v>=0 and v<=120 then setUserFov(v) return true end
   return false
end)
bindToggle("Carry Mode",function(on)
   speedMode=on
   if on then laggerToggled=false;laggerPhase=0;setToggleVisual("Lagger Mode",false) end
   refreshSpeedModeLabel()
   if _updateMobileCarry then _updateMobileCarry(speedMode) end
   if _updateMobileLaggerNormal then _updateMobileLaggerNormal(false) end
   if _updateMobileLaggerCarry then _updateMobileLaggerCarry(false) end
end)
bindToggle("Auto Carry Mode",function(on) autoCarryEnabled=on;refreshSpeedModeLabel() end)
bindToggle("Lagger Mode",function(on)
   laggerToggled=on
   if on then
       speedMode=false
       setToggleVisual("Carry Mode",false)
       local mode=Modes["LAGGER NORMAL|LAGGER CARRY"]
       laggerPhase=(mode and mode.get()~=false) and 1 or 2
   else laggerPhase=0 end
   refreshSpeedModeLabel()
   if _updateMobileCarry then _updateMobileCarry(false) end
   if _updateMobileLaggerNormal then _updateMobileLaggerNormal(on and laggerPhase==1) end
   if _updateMobileLaggerCarry then _updateMobileLaggerCarry(on and laggerPhase==2) end
end)
bindToggle("Auto TP Down",function(on) autoTPEnabled=on;if on then startAutoTP() else stopAutoTP() end end)
bindToggle("Infinite Jump",function(on)
   infJumpEnabled=on
   if on and holdInfJumpEnabled then holdInfJumpEnabled=false;setToggleVisual("Hold Infinite Jump",false) end
end)
bindToggle("Hold Infinite Jump",function(on)
   holdInfJumpEnabled=on
   if on and infJumpEnabled then infJumpEnabled=false;setToggleVisual("Infinite Jump",false) end
end)
bindToggle("Anti Ragdoll",function(on) antiRagdollEnabled=on;if on then startAntiRagdoll() else stopAntiRagdoll() end end)
bindToggle("Unwalk",function(on) unwalkEnabled=on;if on then startUnwalk() else stopUnwalk() end end)
bindToggle("Auto Left",function(on) autoLeftEnabled=on;if on then queueAutoLeftStart() else stopAutoLeft() end;if _updateMobileAutoLeft then _updateMobileAutoLeft(on) end end)
bindToggle("Auto Right",function(on) autoRightEnabled=on;if on then queueAutoRightStart() else stopAutoRight() end;if _updateMobileAutoRight then _updateMobileAutoRight(on) end end)
bindToggle("Auto Steal",function(on)
   Steal.AutoStealEnabled=on
   if autoStealBar and autoStealBar.Parent then autoStealBar.Visible=on end
   if on then
       if not pcall(startAutoSteal) then Steal.AutoStealEnabled=false;setToggleVisual("Auto Steal",false) end
   else stopAutoSteal() end
end)
bindToggle("Bat Aimbot",function(on)
   if not on then
       if autoBatEnabled then disableAutoBat() end
       if bypassAimbotEnabled then stopVynxBypass() end
       if _updateMobileAutoBat then _updateMobileAutoBat(false) end
       return
   end
   if batAimbotMode=="Bypass" then
       autoBatEnabled=false
       if not startVynxBypass() then setToggleVisual("Bat Aimbot",false) end
   else
       stopVynxBypass();autoBatEnabled=true;queueAutoBatStart()
   end
   if _updateMobileAutoBat then _updateMobileAutoBat(autoBatEnabled or bypassAimbotEnabled) end
end)
bindToggle("Auto Swing",function(on) autoSwingEnabled=on end)
bindToggle("Auto Lagger Carry Steal Speed",function(on) autoLaggerCarryEnabled=on;refreshSpeedModeLabel() end)
bindToggle("Mirror TP",function(on) setMirrorTPDown(on) end)
bindToggle("TP Bat",function(on) BT.toggle(on) end)
bindToggle("Anti Die",function(on) antiDieEnabled=on;if on then startAntiDie() else stopAntiDie() end end)
bindToggle("Safe Mode",function(on)
   safeModeEnabled=on
   if on then safeModeForceStop();stopBodyLock();setToggleVisual("Body Lock",false) end
end)
bindToggle("Body Lock",function(on)
   if on and safeModeEnabled then
       stopBodyLock();setToggleVisual("Body Lock",false);return
   end
   if on then startBodyLock() else stopBodyLock() end
end)
bindToggle("Lock Screen Buttons",function(on) MB_LOCKED=on end)
bindToggle("Hide Screen Buttons",function(on) HIDE_MOBILE_BUTTONS=on;if applyHideMobileButtons then applyHideMobileButtons() end end)
bindToggle("Circle Screen Buttons",function(on) CIRCLE_BUTTONS=on;if applyCircleButtons then applyCircleButtons() end end)
bindToggle("Bat Counter",function(on)
   batCounterEnabled=on
   if not on then autoCounterEnabled=false;setToggleVisual("Auto Counter",false) end
   if on then startBatCounter() else stopBatCounter() end
end)
bindToggle("Medusa Counter",function(on)
   medusaCounterEnabled=on
   if not on then autoCounterEnabled=false;setToggleVisual("Auto Counter",false) end
   if on or medusaAutoResetEnabled then setupMedusa(LP.Character) else stopMedusaCounter() end
end)
bindToggle("Medusa Auto Reset",function(on)
   medusaAutoResetEnabled=on
   if on or medusaCounterEnabled then setupMedusa(LP.Character) else stopMedusaCounter() end
end)
bindToggle("Auto Counter",function(on)
   autoCounterEnabled=on
   batCounterEnabled=on;medusaCounterEnabled=on
   setToggleVisual("Bat Counter",on);setToggleVisual("Medusa Counter",on)
   if on then
       startBatCounter();setupMedusa(LP.Character)
   else
       stopBatCounter()
       if not medusaAutoResetEnabled then stopMedusaCounter() end
   end
end)
bindToggle("Headless",function(on) headlessEnabled=on;applyAvatarLooks();applyHeadlessLook() end)
bindToggle("Anti-Lag",function(on) antiLagRequested=on;refreshLowGraphics() end)
bindToggle("Potato Graphics",function(on) potatoGraphicsEnabled=on;refreshLowGraphics() end)
bindToggle("Try Hard Animation",function(on)
   animationPackEnabled=on;VynxLogic.animPackEnabled=on
   if on then VynxLogic.applyAnimPack(selectedAnimPack)
   elseif VynxLogic.savedAnimate and LP.Character then VynxLogic.resetAnimations(LP.Character) end
end)
bindToggle("FOV Change",function(on) setFovEnabled(on) end)
bindToggle("Stretch Res",function(on) if on then enableStretchRez() else disableStretchRez() end end)
bindToggle("Full Bright",function(on) FB.enabled=on;if on then FB.enable() else FB.disable() end end)
bindToggle("ESP",function(on)
   ESP.Box=on
   if not on and not ESP.Line and not ESP.Speed and ESP.clear then ESP.clear() end
end)
bindToggle("Show Tracer",function(on)
   ESP.Line=on
   if not on and not ESP.Box and not ESP.Speed and ESP.clear then ESP.clear() end
end)
bindToggle("Esp Player Speed",function(on)
   ESP.Speed=on
   if not on and not ESP.Box and not ESP.Line and ESP.clear then ESP.clear() end
end)
bindToggle("Auto Save",function(on) CONFIG_AUTOSAVE=on;saveConfig(true) end)
ModeHandlers["LAGGER NORMAL|LAGGER CARRY"]=function(left)
   if laggerToggled then
       laggerPhase=left and 1 or 2;refreshSpeedModeLabel()
       if _updateMobileLaggerNormal then _updateMobileLaggerNormal(left) end
       if _updateMobileLaggerCarry then _updateMobileLaggerCarry(not left) end
       saveConfig()
   end
end
ModeHandlers["DEFAULT|BYPASS"]=function(left)
   local nextMode=left and "Default" or "Bypass"
   if nextMode==batAimbotMode then return end
   batAimbotMode=nextMode
   if Toggles["Bat Aimbot"] and Toggles["Bat Aimbot"].get() then
       if autoBatEnabled then disableAutoBat() end
       if bypassAimbotEnabled then stopVynxBypass() end
       if batAimbotMode=="Bypass" then startVynxBypass() else autoBatEnabled=true;queueAutoBatStart() end
   end
   saveConfig()
end
ModeHandlers["SURE HIT|HIGH PING"]=function(left)
   batTPMode=left and "Sure Hit" or "High Ping"
   if batTPMode=="High Ping" then
       BT.range=14;BT.hitCd=0.025;BT.offset=1.35;BT.stick=45
   else
       BT.range=10;BT.hitCd=0.04;BT.offset=1.05;BT.stick=32
   end
   saveConfig()
end
SelectorHandlers["Sky"]=function(_,value)
   if value=="Off" then
       skyEnabled=false;skyTheme="Off";applyCustomSky("Off")
   elseif SKY_PRESETS[value] then
       skyEnabled=true;skyTheme=value;applyCustomSky(value)
   else
       notify(value.." sky logic is not in the source file")
   end
   saveConfig()
end
SelectorHandlers["Korblox"]=function(_,value)
   applyKuruKorblox(value)
   saveConfig()
end
SelectorHandlers["Side Profile"]=function(_,value)
   applySideProfile(value)
   saveConfig()
end

Actions["Drop"].MouseButton1Click:Connect(runDrop)
Actions["TP Down"].MouseButton1Click:Connect(runTPFloor)
Actions["Insta Reset"].MouseButton1Click:Connect(cursedInstaReset)
saveScreenButtonsBtn.MouseButton1Click:Connect(function() if saveButtonPlaces then saveButtonPlaces();notify("All positions saved") end end)
resetScreenButtonsBtn.MouseButton1Click:Connect(function() if resetButtonPlaces then resetButtonPlaces();notify("All positions reset") end end)

autoLeftSetVisual=function(v) setToggleVisual("Auto Left",v) end
autoRightSetVisual=function(v) setToggleVisual("Auto Right",v) end
autoBatSetVisual=function(v) setToggleVisual("Bat Aimbot",v);if _updateMobileAutoBat then _updateMobileAutoBat(v) end end
setAutoSwingVisual=function(v) setToggleVisual("Auto Swing",v) end
BT.setVisual=function(v) setToggleVisual("TP Bat",v) end
setAutoTPVisual=function(v) setToggleVisual("Auto TP Down",v) end
setAntiRagVisual=function(v) setToggleVisual("Anti Ragdoll",v) end
setInfJumpVisual=function(v) setToggleVisual("Infinite Jump",v) end
setInfJumpVisualRef=setInfJumpVisual
setUnwalkVisual=function(v) setToggleVisual("Unwalk",v) end
setMirrorTPVisual=function(v) setToggleVisual("Mirror TP",v) end
setSafeModeVisual=function(v) setToggleVisual("Safe Mode",v) end
setBatCounterVisual=function(v) setToggleVisual("Bat Counter",v) end
setMedusaVisual=function(v) setToggleVisual("Medusa Counter",v) end
setAntiLagVisual=function(v) setToggleVisual("Anti-Lag",v) end
setStretchRezVisual=function(v) setToggleVisual("Stretch Res",v) end
setFovVisual=function(v) setToggleVisual("FOV Change",v) end
setHeadlessVisual=function(v) setToggleVisual("Headless",v) end
setInstaGrab=function(v) setToggleVisual("Auto Steal",v) end
setLineEspVisual=function(v) setToggleVisual("Show Tracer",v) end
setBoxEspVisual=function(v) setToggleVisual("ESP",v) end
setSpeedEspVisual=function(v) setToggleVisual("Esp Player Speed",v) end
setAutoCarryVisual=function(v) setToggleVisual("Auto Carry Mode",v) end
function createMobilePanel()
   if mobilePanel and mobilePanel.Parent then return mobilePanel end
   local gui=Instance.new("ScreenGui")
   gui.Name="MeowlDuelsScreenButtons";gui.ResetOnSpawn=false;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
   pcall(function() gui.Parent=game:GetService("CoreGui") end)
   if not gui.Parent then gui.Parent=LP:WaitForChild("PlayerGui") end

   local function makeButton(text,isToggle,callback,initial)
       local pad=Instance.new("Frame")
       local w,h=getButtonDimensions()
       pad.Size=UDim2.new(0,w,0,h);pad.BackgroundTransparency=1
       pad.BorderSizePixel=0;pad.Active=true;pad.ZIndex=52
       local vis=Instance.new("Frame",pad)
       vis.Name="ShapeVis";vis.Size=UDim2.new(1,0,1,0);vis.BackgroundColor3=Color3.fromRGB(0,0,0)
       vis.BorderSizePixel=0;vis.ZIndex=52
       local bimg=Instance.new("ImageLabel",vis)
       bimg.Name="BtnBgImg";bimg.Size=UDim2.new(1,0,1,0);bimg.BackgroundTransparency=1
       bimg.Image="rbxassetid://100782004631885";bimg.ImageTransparency=0.45;bimg.ScaleType=Enum.ScaleType.Crop
       bimg.ZIndex=52
       Instance.new("UICorner",bimg).CornerRadius=mobileButtonCornerRadius(w,h)
       applyMobileShape(vis,w,h)
       local button=Instance.new("TextButton",pad)
       button.Size=UDim2.new(1,0,1,0);button.BackgroundTransparency=1;button.Text=text
       button.TextColor3=Color3.fromRGB(255,255,255);button.Font=Enum.Font.GothamBold
       button.TextSize=math.clamp(math.floor(w*0.2),8,42);button.TextWrapped=true
       button.AutoButtonColor=false;button.ZIndex=53
       local active=initial==true
       local function paintShape(c)
           vis.BackgroundColor3=c
           for _,d in ipairs(vis:GetChildren()) do
               if d:IsA("Frame") and d:GetAttribute("ShapePart") then d.BackgroundColor3=c end
           end
       end
       local function setActive(value)
           active=value==true
           if isToggle then
               local blackTheme=(THEME_DEFS[ACCENT_IDX] and THEME_DEFS[ACCENT_IDX].name=="BLACK")
               paintShape(active and (blackTheme and Color3.fromRGB(255,255,255) or ACCENT) or Color3.fromRGB(0,0,0))
               button.TextColor3=active and blackTheme and Color3.fromRGB(0,0,0) or Color3.fromRGB(255,255,255)
           end
       end
       setActive(active)
       table.insert(MB_REFRESH,function() setActive(active) end)
       button.MouseButton1Down:Connect(function()
           if not isToggle then
               local blackTheme=(THEME_DEFS[ACCENT_IDX] and THEME_DEFS[ACCENT_IDX].name=="BLACK")
               paintShape(blackTheme and Color3.fromRGB(255,255,255) or ACCENT)
               button.TextColor3=blackTheme and Color3.fromRGB(0,0,0) or Color3.fromRGB(255,255,255)
               task.delay(0.15,function() if pad.Parent then paintShape(Color3.fromRGB(0,0,0));button.TextColor3=Color3.fromRGB(255,255,255) end end)
           end
       end)
       button.MouseButton1Click:Connect(function()
           if pad:GetAttribute("Dragged") then pad:SetAttribute("Dragged",false);return end
           if isToggle then
               setActive(not active)
               if callback then callback(active,setActive) end
           elseif callback then callback(setActive) end
       end)
       return {BG=pad,Btn=button,setActive=setActive,isActive=function() return active end}
   end

   local buttonWidth,buttonHeight=getButtonDimensions()
   local gapX,gapY=6,6
   local rowY=buttonHeight+gapY
   local baseX,baseY=-(buttonWidth*2+gapX+14),-((rowY*4)/2)
   local function place(control,column,row,yNudge,xNudge)
       local pad,button=control.BG,control.Btn
       pad.Parent=gui
       local key=button.Text:gsub("\n","_")
       local default=UDim2.new(1,baseX+column*(buttonWidth+gapX)+(xNudge or 0),0.5,baseY+row*rowY+(yNudge or 0))
       MB_DEFAULTS[key]=default;MB_PADS[key]=pad
       local saved=MB_POS[key]
       pad.Position=(type(saved)=="table" and saved.xs) and UDim2.new(saved.xs,saved.xo,saved.ys,saved.yo) or default

       local held,startPosition,originalPosition,moved=nil,nil,nil,false
       local function begin(input)
           if MB_LOCKED or held then return end
           if input.UserInputType~=Enum.UserInputType.Touch and input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
           held=input;startPosition=input.Position;originalPosition=pad.Position;moved=false;pad:SetAttribute("Dragged",false)
       end
       button.InputBegan:Connect(begin);pad.InputBegan:Connect(begin)
       local moveConnection=UIS.InputChanged:Connect(function(input)
           if not held then return end
           local matching=input==held or (held.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)
           if not matching then return end
           local dx,dy=input.Position.X-startPosition.X,input.Position.Y-startPosition.Y
           if not moved and (math.abs(dx)>10 or math.abs(dy)>10) then moved=true;pad:SetAttribute("Dragged",true) end
           if moved then pad.Position=UDim2.new(originalPosition.X.Scale,originalPosition.X.Offset+dx,originalPosition.Y.Scale,originalPosition.Y.Offset+dy) end
       end)
       local endConnection=UIS.InputEnded:Connect(function(input)
           if held and (input==held or input.UserInputType==Enum.UserInputType.MouseButton1) then held=nil;moved=false end
       end)
       pad.Destroying:Connect(function() moveConnection:Disconnect();endConnection:Disconnect() end)
   end

   local tpButton=makeButton("TP\nDOWN",false,function() runTPFloor() end,false)
   local leftButton=makeButton("AUTO\nLEFT",true,function(state,set) Toggles["Auto Left"].set(state);set(Toggles["Auto Left"].get()) end,autoLeftEnabled)
   local rightButton=makeButton("AUTO\nRIGHT",true,function(state,set) Toggles["Auto Right"].set(state);set(Toggles["Auto Right"].get()) end,autoRightEnabled)
   local dropButton=makeButton("DROP\nBR",false,function() runDrop() end,false)
   local batTPButton=makeButton("BAT\nTP",true,function(state,set) Toggles["TP Bat"].set(state);set(BT.enabled) end,BT.enabled)
   local carryButton=makeButton("CARRY\nSPD",true,function(state,set) Toggles["Carry Mode"].set(state);set(speedMode) end,speedMode)
   local autoBatButton=makeButton("AUTO\nBAT",true,function(state,set) Toggles["Bat Aimbot"].set(state);set(autoBatEnabled or bypassAimbotEnabled) end,autoBatEnabled or bypassAimbotEnabled)
   local resetButton=makeButton("INSTANT\nRESET",false,function() cursedInstaReset() end,false)
   local lagNormalButton=makeButton("LAGGER\nMODE",true,function(state,set)
       if state and Modes["LAGGER NORMAL|LAGGER CARRY"] then Modes["LAGGER NORMAL|LAGGER CARRY"].set(true,true) end
       Toggles["Lagger Mode"].set(state);set(laggerToggled and laggerPhase==1)
   end,laggerToggled and laggerPhase==1)
   local lagCarryButton=makeButton("LAGGER\nCARRY",true,function(state,set)
       if state and Modes["LAGGER NORMAL|LAGGER CARRY"] then Modes["LAGGER NORMAL|LAGGER CARRY"].set(false,true) end
       Toggles["Lagger Mode"].set(state);set(laggerToggled and laggerPhase==2)
   end,laggerToggled and laggerPhase==2)

   place(tpButton,0,0);place(leftButton,1,0);place(rightButton,0,1);place(dropButton,1,1)
   place(carryButton,0,2);place(autoBatButton,1,2);place(lagNormalButton,0,3);place(lagCarryButton,1,3)
   place(batTPButton,-1,1,rowY/2,-8);place(resetButton,-1,0,rowY/2,-8)

   applyButtonScale=function(value)
       MB_SCALE=math.clamp(tonumber(value) or tonumber(MB_SCALE) or 60,30,140)
       local w,h=getButtonDimensions()
       for _,pad in pairs(MB_PADS) do
           if pad and pad.Parent then
               pad.Size=UDim2.new(0,w,0,h)
               local vis=pad:FindFirstChild("ShapeVis")
               if vis then applyMobileShape(vis,w,h) end
               local button=pad:FindFirstChildOfClass("TextButton")
               if button then button.TextSize=math.clamp(math.floor(w*0.2),8,42) end
           end
       end
   end
   saveButtonPlaces=function()
       MB_POS={}
       for key,pad in pairs(MB_PADS) do
           local position=pad.Position
           MB_POS[key]={xs=position.X.Scale,xo=position.X.Offset,ys=position.Y.Scale,yo=position.Y.Offset}
       end
       if uiToggleRef and uiToggleRef.Parent then
           local p=uiToggleRef.Position
           TOGGLE_POS={x=p.X.Offset,y=p.Y.Offset}
       end
       if autoStealBar and autoStealBar.Parent then
           local p=autoStealBar.Position
           BAR_POS={xs=p.X.Scale,xo=p.X.Offset,ys=p.Y.Scale,yo=p.Y.Offset}
       end
       saveConfig(true)
   end
   resetButtonPlaces=function()
       MB_POS={}
       for key,pad in pairs(MB_PADS) do if MB_DEFAULTS[key] then pad.Position=MB_DEFAULTS[key] end end
       TOGGLE_POS=nil
       BAR_POS=nil
       if uiToggleRef and uiToggleRef.Parent then uiToggleRef.Position=UDim2.new(0,14,0.35,0) end
       if autoStealBar and autoStealBar.Parent then autoStealBar.Position=UDim2.new(0.5,0,1,-66) end
       saveConfig(true)
   end
   applyHideMobileButtons=function() if mobilePanel then mobilePanel.Enabled=not HIDE_MOBILE_BUTTONS end end
   applyCircleButtons=function() if applyButtonScale then applyButtonScale(MB_SCALE) end end

   mobilePanel=gui;BT.mobile=batTPButton.setActive
   _updateMobileAutoLeft=leftButton.setActive;_updateMobileAutoRight=rightButton.setActive;_updateMobileAutoBat=autoBatButton.setActive
   _updateMobileCarry=carryButton.setActive;_updateMobileLaggerNormal=lagNormalButton.setActive;_updateMobileLaggerCarry=lagCarryButton.setActive
   applyButtonScale(MB_SCALE);applyHideMobileButtons()
   return gui
end
function createAutoStealBar()
   if autoStealBar and autoStealBar.Parent then return autoStealBar end
   local bar=Instance.new("Frame",RaVe)
   bar.Name="AutoStealStatusBar"; bar.AnchorPoint=Vector2.new(0.5,0)
   bar.Position=UDim2.new(0.5,0,1,-66); bar.Size=UDim2.new(0,412,0,54)
   bar.BackgroundColor3=Color3.fromRGB(9,8,6); bar.BorderSizePixel=0
   bar.Active=true; bar.ClipsDescendants=false; bar.ZIndex=70
   bar.Visible=Steal.AutoStealEnabled==true
   Instance.new("UICorner",bar).CornerRadius=UDim.new(0,14)
   local barScale=Instance.new("UIScale",bar)
   barScale.Scale=(tonumber(STEAL_BAR_PCT) or 100)/100
   local border=Instance.new("UIStroke",bar); border.Thickness=1.5
   border.Color=Color3.fromRGB(255,255,255); border.Transparency=0
   local glow=Instance.new("UIStroke",bar); glow.Thickness=3.2; glow.Transparency=0.8
   glow.Color=(THEME_DEFS[ACCENT_IDX] and THEME_DEFS[ACCENT_IDX].name=="BLACK") and Color3.fromRGB(255,255,255) or ACCENT
   themeReg(glow,"Color")
   task.spawn(function()
      local t=0
      while bar.Parent do
         t=t+0.06
         glow.Transparency=0.76+math.sin(t)*0.1
         task.wait(0.04)
      end
   end)
   local function accentForBlackOrNot()
      return (THEME_DEFS[ACCENT_IDX] and THEME_DEFS[ACCENT_IDX].name=="BLACK") and Color3.fromRGB(255,255,255) or ACCENT
   end
   local dial=Instance.new("Frame",bar)
   dial.Position=UDim2.new(0,5,0.5,-22); dial.Size=UDim2.new(0,44,0,44)
   dial.BackgroundTransparency=1; dial.ZIndex=71
   task.spawn(function()
      while dial and dial.Parent do
         dial.Rotation=(dial.Rotation+0.42)%360
         task.wait(0.03)
      end
   end)
   local needle=Instance.new("Frame",dial)
   needle.AnchorPoint=Vector2.new(0.5,1); needle.Position=UDim2.new(0.5,0,0.5,0)
   needle.Size=UDim2.new(0,2,0,19); needle.BackgroundColor3=onColor()
   needle.BackgroundTransparency=0.2; needle.BorderSizePixel=0; needle.ZIndex=73
   themeReg(needle,"BackgroundColor3")
   Instance.new("UICorner",needle).CornerRadius=UDim.new(1,0)
   task.spawn(function()
      while needle and needle.Parent do
         needle.Rotation=(needle.Rotation+2.6)%360
         task.wait(0.02)
      end
   end)
   local dsegs={}
   for i=1,12 do
      local ang=math.rad(i*30-90)
      local seg=Instance.new("Frame",dial)
      seg.Position=UDim2.new(0,math.floor(22+math.cos(ang)*17-2+0.5),0,math.floor(22+math.sin(ang)*17-4.5+0.5))
      seg.Size=UDim2.new(0,4,0,9)
      seg.Rotation=i*30
      seg.BackgroundColor3=Color3.fromRGB(42,38,30); seg.BorderSizePixel=0; seg.ZIndex=72
      Instance.new("UICorner",seg).CornerRadius=UDim.new(1,0)
      dsegs[i]=seg
   end
   progressPct=Instance.new("TextLabel",dial)
   progressPct.AnchorPoint=Vector2.new(0.5,0.5); progressPct.Position=UDim2.new(0.5,0,0.5,0)
   progressPct.Size=UDim2.new(0,30,0,13)
   progressPct.BackgroundTransparency=1; progressPct.RichText=true
   progressPct.Text="0%"; progressPct.TextColor3=Color3.fromRGB(255,255,255)
   progressPct.Font=Enum.Font.GothamBlack; progressPct.TextSize=9
   progressPct.TextXAlignment=Enum.TextXAlignment.Center; progressPct.ZIndex=74
   local face=Instance.new("ImageLabel",bar)
   face.Size=UDim2.new(0,30,0,30); face.Position=UDim2.new(0,55,0.5,-15)
   face.BackgroundColor3=Color3.fromRGB(12,10,8); face.BorderSizePixel=0
   face.ZIndex=72; face.ScaleType=Enum.ScaleType.Crop
   face.Image="rbxthumb://type=AvatarHeadShot&id="..tostring(LP.UserId).."&w=150&h=150"
   Instance.new("UICorner",face).CornerRadius=UDim.new(1,0)
   local ring=Instance.new("UIStroke",face); ring.Thickness=2.2; ring.Transparency=0.05
   ring.Color=accentForBlackOrNot()
   themeReg(ring,"Color")
   local rg=Instance.new("UIGradient",ring); rg.Color=accentSequence(); table.insert(GRADS,rg)
   spinGradient(rg,3.2)
   local mid=Instance.new("Frame",bar)
   mid.Position=UDim2.new(0,93,0,0); mid.Size=UDim2.new(0,189,1,0)
   mid.BackgroundTransparency=1; mid.ZIndex=71
   local title=Instance.new("TextLabel",mid)
   title.Position=UDim2.new(0,0,0,6); title.Size=UDim2.new(0,100,0,14)
   title.BackgroundTransparency=1; title.RichText=true
   title.Text="<b><i>AUTO STEAL</i></b>"; title.TextColor3=Color3.fromRGB(232,225,209)
   title.Font=Enum.Font.GothamBlack; title.TextSize=10
   title.TextXAlignment=Enum.TextXAlignment.Left; title.ZIndex=74
   progressStatus=Instance.new("TextLabel",mid)
   progressStatus.AnchorPoint=Vector2.new(1,0); progressStatus.Position=UDim2.new(1,0,0,4)
   progressStatus.Size=UDim2.new(0,82,0,18)
   progressStatus.BackgroundColor3=Color3.fromRGB(28,24,19); progressStatus.BackgroundTransparency=0.15
   progressStatus.BorderSizePixel=0
   progressStatus.Text="UNREADY"; progressStatus.TextColor3=Color3.fromRGB(140,133,121)
   progressStatus.Font=Enum.Font.GothamBlack; progressStatus.TextSize=8
   progressStatus.TextXAlignment=Enum.TextXAlignment.Center; progressStatus.ZIndex=75
   Instance.new("UICorner",progressStatus).CornerRadius=UDim.new(1,0)
   local statusDot=Instance.new("Frame",progressStatus)
   statusDot.Position=UDim2.new(0,5,0.5,-2); statusDot.Size=UDim2.new(0,4,0,4)
   statusDot.BackgroundColor3=Color3.fromRGB(140,133,121); statusDot.BorderSizePixel=0; statusDot.ZIndex=76
   Instance.new("UICorner",statusDot).CornerRadius=UDim.new(1,0)
   progressStatus:GetPropertyChangedSignal("Text"):Connect(function()
      local plain=string.upper(tostring(progressStatus.Text)):gsub("<[^>]->","")
      if plain=="READY" then
         progressStatus.BackgroundColor3=Color3.fromRGB(12,52,34)
         progressStatus.TextColor3=Color3.fromRGB(120,255,170)
         statusDot.BackgroundColor3=Color3.fromRGB(120,255,170)
      elseif plain=="UNREADY" then
         progressStatus.BackgroundColor3=Color3.fromRGB(28,24,19)
         progressStatus.TextColor3=Color3.fromRGB(140,133,121)
         statusDot.BackgroundColor3=Color3.fromRGB(140,133,121)
      else
         progressStatus.BackgroundColor3=accentForBlackOrNot():Lerp(Color3.fromRGB(10,8,6),0.72)
         progressStatus.TextColor3=accentForBlackOrNot()
         statusDot.BackgroundColor3=accentForBlackOrNot()
      end
      TweenService:Create(progressStatus,TweenInfo.new(0.14,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.new(0,90,0,20)}):Play()
      task.delay(0.16,function()
         if progressStatus.Parent then
            TweenService:Create(progressStatus,TweenInfo.new(0.18),{Size=UDim2.new(0,82,0,18)}):Play()
         end
      end)
   end)
   local segRow=Instance.new("Frame",mid)
   segRow.Position=UDim2.new(0,0,0,31); segRow.Size=UDim2.new(1,0,0,10)
   segRow.BackgroundTransparency=1; segRow.ZIndex=71
   local cells={}
   for i=1,12 do
      local cell=Instance.new("Frame",segRow)
      cell.Position=UDim2.new(0,(i-1)*16,0,1); cell.Size=UDim2.new(0,13,0,8)
      cell.BackgroundColor3=Color3.fromRGB(42,38,30); cell.BorderSizePixel=0; cell.ZIndex=72
      Instance.new("UICorner",cell).CornerRadius=UDim.new(0,3)
      cells[i]=cell
   end
   progressFill=Instance.new("Frame",segRow)
   progressFill.Size=UDim2.new(0,0,1,0); progressFill.BackgroundTransparency=1
   progressFill.BorderSizePixel=0; progressFill.ZIndex=70
   local cellsOn=0
   local function setProgress(p)
      local lit=math.clamp(math.floor((tonumber(p) or 0)*12+0.5),0,12)
      if lit==cellsOn then return end
      cellsOn=lit
      local c1=accentForBlackOrNot()
      for i=1,12 do
         local on=i<=lit
         cells[i].BackgroundColor3=on and c1 or Color3.fromRGB(42,38,30)
         dsegs[i].BackgroundColor3=on and c1 or Color3.fromRGB(42,38,30)
      end
   end
   progressFill:GetPropertyChangedSignal("Size"):Connect(function()
      setProgress(progressFill.Size.X.Scale)
   end)
   addThemeRefresher(function()
      local c1=accentForBlackOrNot()
      for i=1,12 do
         if i<=cellsOn then
            cells[i].BackgroundColor3=c1
            dsegs[i].BackgroundColor3=c1
         end
      end
      ring.Color=c1
      glow.Color=c1
   end)
   local statsText=Instance.new("TextLabel",bar)
   statsText.Position=UDim2.new(0,292,0,0); statsText.Size=UDim2.new(1,-300,1,0)
   statsText.BackgroundTransparency=1; statsText.RichText=true
   statsText.Text="<b><i>FPS:60 | PING:15MS</i></b>"; statsText.TextColor3=Color3.fromRGB(255,255,255)
   statsText.Font=Enum.Font.GothamBlack; statsText.TextSize=8
   statsText.TextXAlignment=Enum.TextXAlignment.Left; statsText.ZIndex=74
   local dragging,dragInput,dragStart,startPosition=false,nil,nil,nil
   bar.InputBegan:Connect(function(input)
       if GUI_LOCKED then return end
       if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
           dragging=true; dragStart=input.Position; startPosition=bar.Position
           input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then dragging=false; if bar.Parent then BAR_POS={xs=bar.Position.X.Scale,xo=bar.Position.X.Offset,ys=bar.Position.Y.Scale,yo=bar.Position.Y.Offset} end end end)
       end
   end)
   bar.InputChanged:Connect(function(input)
       if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then dragInput=input end
   end)
   UserInputService.InputChanged:Connect(function(input)
       if dragging and input==dragInput and not GUI_LOCKED then
           local delta=input.Position-dragStart
           bar.Position=UDim2.new(startPosition.X.Scale,startPosition.X.Offset+delta.X,startPosition.Y.Scale,startPosition.Y.Offset+delta.Y)
       end
   end)
   task.spawn(function()
       local frames,last=0,tick()
       local stats=game:GetService("Stats")
       while bar.Parent do
           RunService.RenderStepped:Wait(); frames=frames+1
           local now=tick()
           if now-last>=1 then
               local fps=frames; frames=0; last=now; local ping=0
               pcall(function() ping=math.floor(stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
               statsText.Text=string.format("<b><i>FPS:%d | PING:%dMS</i></b>",fps,ping)
               statsText.TextColor3=fps>=50 and Color3.fromRGB(150,255,190) or (fps>=30 and Color3.fromRGB(255,220,120) or Color3.fromRGB(255,120,120))
           end
       end
   end)
   if BAR_POS and type(BAR_POS.xs)=="number" then
      bar.Position=UDim2.new(BAR_POS.xs,BAR_POS.xo,BAR_POS.ys,BAR_POS.yo)
   end
   resizeAutoStealBar=function(pct)
      pct=math.clamp(math.floor(tonumber(pct) or STEAL_BAR_PCT or 100),60,200)
      STEAL_BAR_PCT=pct
      if barScale and barScale.Parent then
         barScale.Scale=pct/100
      end
   end
   autoStealBar=bar
   return bar
end
local animationPackNames={}
for name in pairs(VynxLogic.PACKS) do table.insert(animationPackNames,name) end
table.sort(animationPackNames)
for index,name in ipairs(animationPackNames) do
   local option=smallBtn({Parent=animationPackContainer,Size=UDim2.new(1,0,0,25),Text=name,Col=TEXT_PRIMARY,TS=10,CR=5})
   option.LayoutOrder=index
   option.MouseButton1Click:Connect(function()
       selectedAnimPack=name;VynxLogic.animPack=name
       animationPackButton.Text=name.."  v"
       if animationPackEnabled then VynxLogic.applyAnimPack(name) end
       saveConfig()
   end)
end
animationPackButton.Text=selectedAnimPack.."  v"
KeybindHandlers["Carry Mode"]=function(k,isGp) if isGp then KB.CarrySpeed.gp=k;KB.CarrySpeed.kb=nil else KB.CarrySpeed.kb=k;KB.CarrySpeed.gp=nil end;saveConfig() end
KeybindHandlers["Lagger Mode"]=function(k,isGp) if isGp then KB.LaggerSpeed.gp=k;KB.LaggerSpeed.kb=nil else KB.LaggerSpeed.kb=k;KB.LaggerSpeed.gp=nil end;saveConfig() end
KeybindHandlers["Auto Left"]=function(k,isGp) if isGp then KB.AutoLeft.gp=k;KB.AutoLeft.kb=nil else KB.AutoLeft.kb=k;KB.AutoLeft.gp=nil end;saveConfig() end
KeybindHandlers["Auto Right"]=function(k,isGp) if isGp then KB.AutoRight.gp=k;KB.AutoRight.kb=nil else KB.AutoRight.kb=k;KB.AutoRight.gp=nil end;saveConfig() end
KeybindHandlers["Bat Aimbot"]=function(k,isGp) if isGp then KB.AutoBat.gp=k;KB.AutoBat.kb=nil else KB.AutoBat.kb=k;KB.AutoBat.gp=nil end;saveConfig() end
KeybindHandlers["TP Bat"]=function(k,isGp) if isGp then KB.BatTP.gp=k;KB.BatTP.kb=nil else KB.BatTP.kb=k;KB.BatTP.gp=nil end;saveConfig() end
KeybindHandlers["Drop"]=function(k,isGp) if isGp then KB.DropBrainrot.gp=k;KB.DropBrainrot.kb=nil else KB.DropBrainrot.kb=k;KB.DropBrainrot.gp=nil end;saveConfig() end
KeybindHandlers["TP Down"]=function(k,isGp) if isGp then KB.TPFloor.gp=k;KB.TPFloor.kb=nil else KB.TPFloor.kb=k;KB.TPFloor.gp=nil end;saveConfig() end
KeybindHandlers["Insta Reset"]=function(k,isGp) if isGp then KB.InstaReset.gp=k;KB.InstaReset.kb=nil else KB.InstaReset.kb=k;KB.InstaReset.gp=nil end;saveConfig() end
UserInputService.InputBegan:Connect(function(input,gpe)
   if gpe or UserInputService:GetFocusedTextBox() then return end
   if not isBindableInput(input) then return end
   local function hit(e) return (e.kb and input.KeyCode==e.kb) or (e.gp and input.KeyCode==e.gp) end
   if hit(KB.DropBrainrot) then runDrop()
   elseif hit(KB.TPFloor) then runTPFloor()
   elseif hit(KB.InstaReset) then cursedInstaReset()
   elseif hit(KB.BatTP) then
       if Toggles["TP Bat"] then Toggles["TP Bat"].set(not Toggles["TP Bat"].get()) end
   end
end)
local function applySavedKuruConfig()
   if not (isfile and readfile and isfile("meowlduels.json")) then return false end
   local ok,cfg=pcall(function() return HS:JSONDecode(readfile("meowlduels.json")) end)
   if not ok or type(cfg)~="table" then return false end
   if type(cfg.buttonPlaces)=="table" then MB_POS=cfg.buttonPlaces end
   if type(cfg.togglePos)=="table" then TOGGLE_POS=cfg.togglePos end
   if type(cfg.stealBarPos)=="table" then BAR_POS=cfg.stealBarPos end
   if type(cfg.buttonShape)=="string" then
       local shapes={"SQUARE","ROUNDED","SQUIRCLE","PILL","CIRCLE","DIAMOND","STAR"}
       for si,sn in ipairs(shapes) do
           if sn==string.upper(cfg.buttonShape) then
               MB_SHAPE=sn
               if Selectors["Screen Button Shape"] then Selectors["Screen Button Shape"].set(si,true) end
               break
           end
       end
   end
   if cfg.autoSave~=nil then CONFIG_AUTOSAVE=cfg.autoSave==true;setToggleVisual("Auto Save",CONFIG_AUTOSAVE) end
   local values={
       ["Normal Speed"]=cfg.normalSpeed,["Carry Speed"]=cfg.carrySpeed,
       ["Lagger Normal Speed"]=cfg.laggerSpeed,["Lagger Carry Speed"]=cfg.laggerCarrySpeed,
       ["Radius"]=cfg.grabRadius,
       ["Duration"]=cfg.stealDuration,["Bar Size"]=cfg.stealBarPct,["Auto TP Height"]=cfg.autoTPHeight,
       ["FOV Value"]=cfg.fovValue,["Auto Bat Speed"]=cfg.autoBatSpeed,
       ["Lock Radius"]=cfg.bodyLockRadius,["Screen Button Size"]=cfg.buttonSize,
       ["Stretch Res Value"]=cfg.stretchRezValue
   }
   if cfg.batAimbotMode=="Bypass" then
       batAimbotMode="Bypass"
       if Modes["DEFAULT|BYPASS"] then Modes["DEFAULT|BYPASS"].set(false,true) end
   else
       batAimbotMode="Default"
       if Modes["DEFAULT|BYPASS"] then Modes["DEFAULT|BYPASS"].set(true,true) end
   end
   if cfg.batTPMode=="High Ping" then
       batTPMode="High Ping"
       if Modes["SURE HIT|HIGH PING"] then Modes["SURE HIT|HIGH PING"].set(false,true) end
       BT.range=14;BT.hitCd=0.025;BT.offset=1.35;BT.stick=45
   else
       batTPMode="Sure Hit"
       if Modes["SURE HIT|HIGH PING"] then Modes["SURE HIT|HIGH PING"].set(true,true) end
       BT.range=10;BT.hitCd=0.04;BT.offset=1.05;BT.stick=32
   end
   if type(cfg.animPack)=="string" and VynxLogic.PACKS[cfg.animPack] then
       selectedAnimPack=cfg.animPack;VynxLogic.animPack=cfg.animPack
       if animationPackButton then animationPackButton.Text=cfg.animPack.."  v" end
   end
   if cfg.animPackEnabled~=nil then animationPackEnabled=cfg.animPackEnabled==true;VynxLogic.animPackEnabled=animationPackEnabled end
   for name,value in pairs(values) do
       if type(value)=="number" and Inputs[name] and InputHandlers[name] then
           Inputs[name].Text=tostring(value);pcall(InputHandlers[name],value,Inputs[name])
       end
   end
   if type(cfg.guiSize)=="number" then
       local size=math.clamp(cfg.guiSize,50,200)
       if IS_PHONE then size=math.min(size,math.floor(PHONE_FIT_SCALE*100+0.5)) end
       size=applyUiScalePercent(size)
       uiSizeBox.Text=tostring(size)
   end
   STEAL_MODE="Normal"
      local states={
       ["Anti Ragdoll"]=cfg.antiRagdoll,["Auto Steal"]=cfg.autoStealEnabled,
       ["Infinite Jump"]=cfg.infiniteJump,["Hold Infinite Jump"]=cfg.holdInfiniteJump,["Medusa Counter"]=cfg.medusaCounter,
       ["Bat Counter"]=cfg.batCounter,["Auto Carry Mode"]=cfg.autoCarry,["Auto Lagger Carry Steal Speed"]=cfg.autoLaggerCarry,
       ["Auto Swing"]=cfg.autoSwing,["Bat Aimbot"]=cfg.autoBat,
       ["Mirror TP"]=cfg.mirrorTPDown,["TP Bat"]=cfg.batTp,
       ["Safe Mode"]=cfg.safeMode,["Anti Die"]=cfg.antiDie,["Unwalk"]=cfg.unwalkEnabled,
       ["Anti-Lag"]=cfg.antiLag,["Stretch Res"]=cfg.stretchRez,
       ["Auto TP Down"]=cfg.autoTPEnabled,["FOV Change"]=cfg.fovOn,
       ["Headless"]=cfg.headless,["Show Tracer"]=cfg.lineEsp,["Full Bright"]=cfg.fullBright,
       ["Medusa Auto Reset"]=cfg.medusaAutoReset,
       ["Try Hard Animation"]=cfg.animPackEnabled,["Potato Graphics"]=cfg.potatoGraphics,
       ["Auto Counter"]=(cfg.autoCounter==true) and true or nil,
       ["Body Lock"]=cfg.bodyLock,["Lock Screen Buttons"]=cfg.lockButtons,
       ["Hide Screen Buttons"]=cfg.hideMobileButtons,["Circle Screen Buttons"]=cfg.circleButtons
   }
   if cfg.boxEsp~=nil or cfg.speedEsp~=nil then states["ESP"]=cfg.boxEsp==true or cfg.speedEsp==true end
   for name,state in pairs(states) do
       if state~=nil and Toggles[name] then Toggles[name].set(state==true) end
   end
   if cfg.laggerMode then
       if Modes["LAGGER NORMAL|LAGGER CARRY"] then Modes["LAGGER NORMAL|LAGGER CARRY"].set(cfg.laggerCarryMode~=true,true) end
       Toggles["Lagger Mode"].set(true)
   elseif cfg.carryMode then Toggles["Carry Mode"].set(true) end
   if type(cfg.skyTheme)=="string" and cfg.skyEnabled then
       for i,name in ipairs({"Off","Stars","Sunset","Night","Galaxy"}) do
           if name==cfg.skyTheme and Selectors["Sky"] then Selectors["Sky"].set(i) break end
       end
   end
   local savedKorbloxMode=cfg.koruKorbloxMode or (cfg.korblox and "Right Leg" or "Off")
   for i,name in ipairs({"Off","Right Leg","Left Leg","Both"}) do
       if name==savedKorbloxMode and Selectors["Korblox"] then Selectors["Korblox"].set(i) break end
   end
   local savedProfile=cfg.sideProfileMode or "PLAYER"
   for i,name in ipairs({"PLAYER","OUTLINE","SILHOUETTE"}) do
       if name==savedProfile and Selectors["Side Profile"] then Selectors["Side Profile"].set(i) break end
   end
   return true
end
ESP.RED=ACCENT
local loadedConfig=applySavedKuruConfig()
antiDieEnabled=true
if Toggles["Anti Die"] then Toggles["Anti Die"].set(true,true) end
pcall(startAntiDie)
if TOGGLE_POS and uiToggleRef and uiToggleRef.Parent then
   local tvp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800,600)
   local tx=math.clamp(tonumber(TOGGLE_POS.x) or 14,-40,tvp.X-60)
   local ty=math.clamp(tonumber(TOGGLE_POS.y) or 0,0,math.max(tvp.Y-40,40))
   uiToggleRef.Position=UDim2.new(0,tx,0,ty)
end
if not loadedConfig then
   for name,handler in pairs(InputHandlers) do
       local box=Inputs[name]
       local value=box and tonumber(box.Text)
       if value then pcall(handler,value,box) end
   end
   Toggles["Auto Steal"].set(true)
   Toggles["ESP"].set(true)
   Toggles["Show Tracer"].set(true)
   autoSwingEnabled=Toggles["Auto Swing"].get()
end
createMobilePanel()
createAutoStealBar()
resetProgressBar()
resetBtn.MouseButton1Click:Connect(function()
   for name,d in pairs(Toggles) do if d.set then d.set(name=="Auto Save") end end
   local defaults={
       ["Normal Speed"]=59.5,["Carry Speed"]=28.8,["Lagger Normal Speed"]=40,
       ["Lagger Carry Speed"]=20,["Auto TP Height"]=20,
       ["Radius"]=62,["Duration"]=1.3,["Bar Size"]=100,
       ["Auto Bat Speed"]=48,["FOV Value"]=120,["Lock Radius"]=20,["Screen Button Size"]=60,
       ["Stretch Res Value"]=0.8
   }
   for name,value in pairs(defaults) do
       if Inputs[name] then Inputs[name].Text=tostring(value) end
       if InputHandlers[name] then pcall(InputHandlers[name],value,Inputs[name]) end
   end
   for _,control in pairs(Modes) do control.set(true,true) end
   batAimbotMode="Default";batTPMode="Sure Hit";stopVynxBypass()
   BT.range=10;BT.hitCd=0.04;BT.offset=1.05;BT.stick=32
   if Selectors["Sky"] then Selectors["Sky"].set(1) end
   if Selectors["Korblox"] then Selectors["Korblox"].set(1) end
   if Selectors["Side Profile"] then Selectors["Side Profile"].set(1) end
   applyThemeIndex(1)
   local resetSize=IS_PHONE and math.floor(PHONE_FIT_SCALE*100+0.5) or 100
   resetSize=applyUiScalePercent(resetSize);uiSizeBox.Text=tostring(resetSize)
   saveConfig(true)
   notify("All supported settings reset!")
end)