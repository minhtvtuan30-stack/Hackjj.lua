-- =====================================================================
-- DONCHOIGAME HUB INTEGRATED WITH "HACK VỪA THÔI" (MOBILE FLY SCRIPT)
-- =====================================================================

local Players,CollectionService,RunService,UserInputService,Lighting,TweenService,StarterGui,MarketplaceService=game:GetService("Players"),game:GetService("CollectionService"),game:GetService("RunService"),game:GetService("UserInputService"),game:GetService("Lighting"),game:GetService("TweenService"),game:GetService("StarterGui"),game:GetService("MarketplaceService")
local localPlayer=Players.LocalPlayer;local playerGui=localPlayer:WaitForChild("PlayerGui")
local oldGui=playerGui:FindFirstChild("DonchoigameHub");if oldGui then oldGui:Destroy() end
local staleNightVision=Lighting:FindFirstChild("DonchoigameHubNightVision");if staleNightVision and staleNightVision:GetAttribute("DonchoigameHubKeep") then staleNightVision:Destroy() end

local state={FixLag=false,ESP=false,MonsterESP=false,Speed=false,GameSpeed=false,Fly=false,Noclip=false,Invisibility=false,AutoFarm=false,AutoAttack=false,Flycam=false,Fullbright=false,JumpBoost=false,Spectate=false,InfiniteJump=false,BuffHealth=false,GodMode=false,Aimbot=false,ClickTP=false,CloneFollow=false,HackVuaThoi=false}
local MIN_WALK_SPEED,MAX_WALK_SPEED,SPEED_STEP,selectedWalkSpeed,BOOST_JUMP_POWER,BOOST_JUMP_HEIGHT,CHARACTER_FLY_SPEED=8,120,4,32,85,14,50
local AUTO_FARM_TAG,AUTO_FARM_ATTRIBUTE,AUTO_FARM_REACH_DISTANCE="FarmTarget","IsFarmTarget",6
local COLORS={Background=Color3.fromRGB(13,17,28),Panel=Color3.fromRGB(20,26,42),PanelHover=Color3.fromRGB(27,35,56),Stroke=Color3.fromRGB(52,65,91),Text=Color3.fromRGB(241,245,255),Muted=Color3.fromRGB(151,163,188),Accent=Color3.fromRGB(82,124,255),Accent2=Color3.fromRGB(134,82,255),On=Color3.fromRGB(49,209,139),Off=Color3.fromRGB(78,88,110)}

local function addCorner(i,r)local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r);c.Parent=i;return c end
local function addStroke(i,c,t,tr)local s=Instance.new("UIStroke");s.Color=c;s.Thickness=t;s.Transparency=tr or 0;s.Parent=i;return s end
local function notify(t,x)task.spawn(function()for _=1,5 do if pcall(function()StarterGui:SetCore("SendNotification",{Title=t,Text=x,Duration=4})end)then return end;task.wait(0.35)end end)end

---------------------------------------------------------------------
-- HỆ THỐNG GIẢ LẬP GAMEPASS & COPY CODE
---------------------------------------------------------------------
local unlockedGamePasses = {}
local unlockAllGamePasses = false

local oldUserOwnsGamePassAsync
pcall(function()
	if hookfunction then
		oldUserOwnsGamePassAsync = hookfunction(MarketplaceService.UserOwnsGamePassAsync, function(self, userId, gamePassId)
			if userId == localPlayer.UserId then
				if unlockAllGamePasses or unlockedGamePasses[tonumber(gamePassId)] then
					return true
				end
			end
			return oldUserOwnsGamePassAsync(self, userId, gamePassId)
		end)
	end
end)

local function copyToClipboard(txt)
	if setclipboard then
		setclipboard(tostring(txt))
		notify("GamePass", "Đã copy ID/Code: " .. tostring(txt))
	elseif syn and syn.write_clipboard then
		syn.write_clipboard(tostring(txt))
		notify("GamePass", "Đã copy ID/Code: " .. tostring(txt))
	else
		notify("GamePass", "Mã: " .. tostring(txt) .. " (Executor không hỗ trợ setclipboard)")
	end
end

local screenGui=Instance.new("ScreenGui");screenGui.Name="DonchoigameHub";screenGui.ResetOnSpawn=false;screenGui.IgnoreGuiInset=false;screenGui.DisplayOrder=50;screenGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;screenGui.Parent=playerGui
local mobileControls=Instance.new("Frame");mobileControls.Name="FlycamMobileControls";mobileControls.AnchorPoint=Vector2.new(0.5,1);mobileControls.Position=UDim2.new(0.5,0,1,-24);mobileControls.Size=UDim2.fromOffset(270,116);mobileControls.BackgroundTransparency=1;mobileControls.Visible=false;mobileControls.ZIndex=30;mobileControls.Parent=screenGui
local flyMove={Forward=false,Backward=false,Left=false,Right=false,Up=false,Down=false,Boost=false}

local function makeFlyButton(txt,pos,mName)local b=Instance.new("TextButton");b.Name=mName;b.Position=pos;b.Size=UDim2.fromOffset(52,52);b.BackgroundColor3=COLORS.Panel;b.BackgroundTransparency=0.12;b.Text=txt;b.TextColor3=COLORS.Text;b.TextSize=22;b.Font=Enum.Font.GothamBold;b.AutoButtonColor=false;b.ZIndex=31;b.Parent=mobileControls;addCorner(b,15);addStroke(b,COLORS.Stroke,1,0.15);local function setP(p)flyMove[mName]=p;TweenService:Create(b,TweenInfo.new(0.1),{BackgroundColor3=p and COLORS.Accent or COLORS.Panel,BackgroundTransparency=p and 0 or 0.12}):Play()end;b.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then setP(true)end end);b.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then setP(false)end end);return b end
makeFlyButton("▲",UDim2.fromOffset(58,0),"Forward");makeFlyButton("◀",UDim2.fromOffset(0,58),"Left");makeFlyButton("▼",UDim2.fromOffset(58,58),"Backward");makeFlyButton("▶",UDim2.fromOffset(116,58),"Right");makeFlyButton("+",UDim2.fromOffset(208,0),"Up");makeFlyButton("−",UDim2.fromOffset(208,58),"Down")

---------------------------------------------------------------------
-- THÊM CHỨC NĂNG "HACK VỪA THÔI" (FLY DÀNH CHO MOBILE)
---------------------------------------------------------------------
local hvtSpeed = 45
local isHvtFlying = false
local hvtBodyVelocity, hvtBodyGyro, hvtRenderConn = nil, nil, nil

local HvtFrame = Instance.new("Frame")
HvtFrame.Name = "HackVuaThoiMobileFrame"
HvtFrame.Size = UDim2.new(0, 190, 0, 130)
HvtFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
HvtFrame.BackgroundColor3 = COLORS.Panel
HvtFrame.BorderSizePixel = 0
HvtFrame.Active = true
HvtFrame.Draggable = true
HvtFrame.Visible = false
HvtFrame.ZIndex = 40
HvtFrame.Parent = screenGui
addCorner(HvtFrame, 12)
addStroke(HvtFrame, COLORS.Stroke, 1.5)

local HvtTitle = Instance.new("TextLabel")
HvtTitle.Size = UDim2.new(1, 0, 0, 30)
HvtTitle.BackgroundColor3 = COLORS.Background
HvtTitle.Text = "🕊️ HACK VỪA THÔI (MOBILE)"
HvtTitle.TextColor3 = COLORS.Text
HvtTitle.TextSize = 12
HvtTitle.Font = Enum.Font.GothamBold
HvtTitle.Parent = HvtFrame
addCorner(HvtTitle, 12)

local HvtToggleBtn = Instance.new("TextButton")
HvtToggleBtn.Size = UDim2.new(0.9, 0, 0, 32)
HvtToggleBtn.Position = UDim2.new(0.05, 0, 0.3, 0)
HvtToggleBtn.BackgroundColor3 = COLORS.Off
HvtToggleBtn.Text = "Trạng Thái: TẮT"
HvtToggleBtn.TextColor3 = COLORS.Text
HvtToggleBtn.Font = Enum.Font.GothamBold
HvtToggleBtn.TextSize = 12
HvtToggleBtn.Parent = HvtFrame
addCorner(HvtToggleBtn, 8)

local HvtSpeedLabel = Instance.new("TextLabel")
HvtSpeedLabel.Size = UDim2.new(1, 0, 0, 20)
HvtSpeedLabel.Position = UDim2.new(0, 0, 0.58, 0)
HvtSpeedLabel.BackgroundTransparency = 1
HvtSpeedLabel.Text = "Tốc độ: " .. tostring(hvtSpeed)
HvtSpeedLabel.TextColor3 = COLORS.Muted
HvtSpeedLabel.TextSize = 11
HvtSpeedLabel.Font = Enum.Font.GothamMedium
HvtSpeedLabel.Parent = HvtFrame

local HvtUpBtn = Instance.new("TextButton")
HvtUpBtn.Size = UDim2.new(0.42, 0, 0, 24)
HvtUpBtn.Position = UDim2.new(0.05, 0, 0.76, 0)
HvtUpBtn.BackgroundColor3 = COLORS.Accent
HvtUpBtn.Text = "+ Tăng"
HvtUpBtn.TextColor3 = COLORS.Text
HvtUpBtn.Font = Enum.Font.GothamBold
HvtUpBtn.TextSize = 11
HvtUpBtn.Parent = HvtFrame
addCorner(HvtUpBtn, 6)

local HvtDownBtn = Instance.new("TextButton")
HvtDownBtn.Size = UDim2.new(0.42, 0, 0, 24)
HvtDownBtn.Position = UDim2.new(0.53, 0, 0.76, 0)
HvtDownBtn.BackgroundColor3 = COLORS.PanelHover
HvtDownBtn.Text = "- Giảm"
HvtDownBtn.TextColor3 = COLORS.Text
HvtDownBtn.Font = Enum.Font.GothamBold
HvtDownBtn.Parent = HvtFrame
addCorner(HvtDownBtn, 6)

local function stopHackVuaThoiFly()
	isHvtFlying = false
	HvtToggleBtn.Text = "Trạng Thái: TẮT"
	HvtToggleBtn.BackgroundColor3 = COLORS.Off
	if hvtRenderConn then hvtRenderConn:Disconnect(); hvtRenderConn = nil end
	if hvtBodyVelocity then hvtBodyVelocity:Destroy(); hvtBodyVelocity = nil end
	if hvtBodyGyro then hvtBodyGyro:Destroy(); hvtBodyGyro = nil end
	local c = localPlayer.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if h then h.PlatformStand = false end
end

local function startHackVuaThoiFly()
	local c = localPlayer.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not r or not h then return end

	isHvtFlying = true
	HvtToggleBtn.Text = "Trạng Thái: ĐANG BAY"
	HvtToggleBtn.BackgroundColor3 = COLORS.On
	h.PlatformStand = true

	hvtBodyVelocity = Instance.new("BodyVelocity")
	hvtBodyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	hvtBodyVelocity.Velocity = Vector3.zero
	hvtBodyVelocity.Parent = r

	hvtBodyGyro = Instance.new("BodyGyro")
	hvtBodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
	hvtBodyGyro.P = 10000
	hvtBodyGyro.CFrame = r.CFrame
	hvtBodyGyro.Parent = r

	hvtRenderConn = RunService.RenderStepped:Connect(function()
		if not isHvtFlying or not r or not r.Parent then return end
		local cam = workspace.CurrentCamera
		if not cam then return end

		local moveDir = Vector3.zero
		local md = h.MoveDirection

		if md.Magnitude > 0 then
			moveDir = cam.CFrame:VectorToWorldSpace(Vector3.new(md.X, 0, md.Z))
		end

		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			moveDir = moveDir + Vector3.new(0, 1, 0)
		end

		if moveDir.Magnitude > 0 then
			hvtBodyVelocity.Velocity = moveDir.Unit * hvtSpeed
		else
			hvtBodyVelocity.Velocity = Vector3.zero
		end
		hvtBodyGyro.CFrame = cam.CFrame
	end)
end

local function toggleHackVuaThoiFly()
	if isHvtFlying then
		stopHackVuaThoiFly()
	else
		startHackVuaThoiFly()
	end
end

HvtToggleBtn.MouseButton1Click:Connect(toggleHackVuaThoiFly)

HvtUpBtn.MouseButton1Click:Connect(function()
	hvtSpeed = math.min(150, hvtSpeed + 10)
	HvtSpeedLabel.Text = "Tốc độ: " .. tostring(hvtSpeed)
end)

HvtDownBtn.MouseButton1Click:Connect(function()
	hvtSpeed = math.max(10, hvtSpeed - 10)
	HvtSpeedLabel.Text = "Tốc độ: " .. tostring(hvtSpeed)
end)

local function setHackVuaThoi(enabled)
	state.HackVuaThoi = enabled
	HvtFrame.Visible = enabled
	if not enabled then
		stopHackVuaThoiFly()
		notify("Hack Vừa Thôi", "Đã tắt chế độ Bay Mobile")
	else
		notify("Hack Vừa Thôi", "Đã bật menu Bay Mobile thành công!")
	end
end

---------------------------------------------------------------------
-- CÁC XỬ LÝ KHÁC CỦA HUB
---------------------------------------------------------------------
local applyFullbright,postEffectOriginals={},{}
local function applyPostEffectPolicy()local d=state.FixLag or state.Fullbright;for i,_ in pairs(postEffectOriginals)do if not i or not i.Parent then postEffectOriginals[i]=nil end end;for _,i in ipairs(Lighting:GetDescendants())do if i:IsA("PostEffect") and not i:GetAttribute("DonchoigameHubKeep") then if d then if not postEffectOriginals[i] then postEffectOriginals[i]={Enabled=i.Enabled}end;i.Enabled=false else local o=postEffectOriginals[i];if o then i.Enabled=o.Enabled;postEffectOriginals[i]=nil end end end end end

local lagOriginals,lagConnections,lagGeneration={},{},0
local function rememberAndSet(i,p,n)local o=lagOriginals[i];if not o then o={};lagOriginals[i]=o end;if o[p]==nil then local s,v=pcall(function()return i[p]end);if not s then return end;o[p]={Value=v}end;pcall(function()i[p]=n end)end
local function belongsToHumanoidModel(i)local m=i:FindFirstAncestorOfClass("Model");return m~=nil and m:FindFirstChildOfClass("Humanoid")~=nil end
local function reduceInstance(i)if not state.FixLag or i:GetAttribute("DonchoigameHubKeep") then return end;if i:IsA("PostEffect") then applyPostEffectPolicy()return end;if i:IsA("ParticleEmitter") or i:IsA("Trail") or i:IsA("Beam") or i:IsA("Smoke") or i:IsA("Fire") or i:IsA("Sparkles") then rememberAndSet(i,"Enabled",false)return end;if i:IsA("BasePart") then rememberAndSet(i,"CastShadow",false);rememberAndSet(i,"Reflectance",0);if not belongsToHumanoidModel(i) then rememberAndSet(i,"Material",Enum.Material.SmoothPlastic)end;return end;if i:IsA("Decal") or i:IsA("Texture") then if not belongsToHumanoidModel(i) then rememberAndSet(i,"Transparency",1)end;return end;if i:IsA("PointLight") or i:IsA("SpotLight") or i:IsA("SurfaceLight") then rememberAndSet(i,"Shadows",false)return end;if i:IsA("BillboardGui") or i:IsA("SurfaceGui") then rememberAndSet(i,"Enabled",false)return end;if i:IsA("Terrain") then rememberAndSet(i,"WaterWaveSize",0);rememberAndSet(i,"WaterWaveSpeed",0);rememberAndSet(i,"WaterReflectance",0)end end

local function setFixLag(e)lagGeneration+=1;local tg=lagGeneration;for _,c in ipairs(lagConnections)do c:Disconnect()end;table.clear(lagConnections);if e then table.insert(lagConnections,workspace.DescendantAdded:Connect(reduceInstance));table.insert(lagConnections,Lighting.DescendantAdded:Connect(reduceInstance));task.spawn(function()local d=workspace:GetDescendants();for idx,inst in ipairs(d)do if not state.FixLag or lagGeneration~=tg then return end;reduceInstance(inst);if idx%250==0 then RunService.Heartbeat:Wait()end end;for _,inst in ipairs(Lighting:GetDescendants())do if not state.FixLag or lagGeneration~=tg then return end;reduceInstance(inst)end end)else for inst,orig in pairs(lagOriginals)do if inst and inst.Parent then for p,o in pairs(orig)do pcall(function()inst[p]=o.Value end)end end end;table.clear(lagOriginals);if state.Fullbright then task.defer(function()applyFullbright()end)end end;applyPostEffectPolicy()end

local espObjects,espCharacterConnections={},{}
local function clearESP(p)local e=espObjects[p];if not e then return end;if e.Highlight then e.Highlight:Destroy()end;if e.Billboard then e.Billboard:Destroy()end;espObjects[p]=nil end
local function getESPColor(p)return p.Team and p.TeamColor.Color or Color3.fromRGB(72,211,255)end
local function createESP(p)if p==localPlayer or not state.ESP then return end;clearESP(p);local c=p.Character;if not c then return end;local h,r=c:FindFirstChild("Head"),c:FindFirstChild("HumanoidRootPart");if not h or not r then return end;local clr=getESPColor(p);local hl=Instance.new("Highlight");hl.Name="DonchoigameESP";hl.Adornee=c;hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;hl.FillColor=clr;hl.FillTransparency=0.72;hl.OutlineColor=Color3.fromRGB(255,255,255);hl.OutlineTransparency=0.08;hl.Parent=c;local bb=Instance.new("BillboardGui");bb.Name="DonchoigameESPTag";bb.Adornee=h;bb.AlwaysOnTop=true;bb.LightInfluence=0;bb.MaxDistance=10000;bb.Size=UDim2.fromOffset(190,30);bb.StudsOffset=Vector3.new(0,2.7,0);bb.Parent=screenGui;local lbl=Instance.new("TextLabel");lbl.Size=UDim2.fromScale(1,1);lbl.BackgroundTransparency=1;lbl.Text=p.DisplayName;lbl.TextColor3=clr;lbl.TextSize=14;lbl.Font=Enum.Font.GothamSemibold;lbl.TextStrokeColor3=Color3.fromRGB(0,0,0);lbl.TextStrokeTransparency=0.25;lbl.Parent=bb;espObjects[p]={Highlight=hl,Billboard=bb,Label=lbl,Root=r}end
local function watchPlayerForESP(p)if p==localPlayer or espCharacterConnections[p] then return end;espCharacterConnections[p]=p.CharacterAdded:Connect(function(c)if not state.ESP then return end;c:WaitForChild("HumanoidRootPart",8);c:WaitForChild("Head",8);createESP(p)end);if state.ESP then createESP(p)end end
local function setESP(e)if e then for _,p in ipairs(Players:GetPlayers())do watchPlayerForESP(p);createESP(p)end else for p,_ in pairs(espObjects)do clearESP(p)end end end
Players.PlayerAdded:Connect(watchPlayerForESP);Players.PlayerRemoving:Connect(function(p)clearESP(p);if espCharacterConnections[p] then espCharacterConnections[p]:Disconnect();espCharacterConnections[p]=nil end end);for _,p in ipairs(Players:GetPlayers())do watchPlayerForESP(p)end

local espTimer=0;RunService.Heartbeat:Connect(function(dt)if not state.ESP then return end;espTimer+=dt;if espTimer<0.15 then return end;espTimer=0;local c=localPlayer.Character;local lr=c and c:FindFirstChild("HumanoidRootPart");if not lr then return end;for p,e in pairs(espObjects)do if e.Root and e.Root.Parent and e.Label then local dist=(e.Root.Position-lr.Position).Magnitude;local clr=getESPColor(p);e.Label.Text=string.format("%s  •  %dm",p.DisplayName,math.floor(dist+0.5));e.Label.TextColor3=clr;e.Highlight.FillColor=clr else createESP(p)end end end)

local MONSTER_COLOR,monsterESPObjects,monsterScanGeneration=Color3.fromRGB(255,91,91),{},0
local function isMonsterModel(m)if not m:IsA("Model") or not m:IsDescendantOf(workspace) or Players:GetPlayerFromCharacter(m) then return false end;local h=m:FindFirstChildOfClass("Humanoid");if not h or m:GetAttribute("IsMonster")==false then return false end;return true end
local function clearMonsterESP(m)local e=monsterESPObjects[m];if not e then return end;if e.DiedConnection then e.DiedConnection:Disconnect()end;if e.AncestryConnection then e.AncestryConnection:Disconnect()end;if e.Highlight then e.Highlight:Destroy()end;if e.Billboard then e.Billboard:Destroy()end;monsterESPObjects[m]=nil end
local function createMonsterESP(m)if not state.MonsterESP or not isMonsterModel(m) then return end;local cur=monsterESPObjects[m];if cur and cur.Root and cur.Root.Parent then return end;clearMonsterESP(m);local h=m:FindFirstChildOfClass("Humanoid");local r=m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart",true);local hd=m:FindFirstChild("Head",true) or r;if not h or not r or not hd then return end;local hl=Instance.new("Highlight");hl.Name="DonchoigameMonsterESP";hl.Adornee=m;hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;hl.FillColor=MONSTER_COLOR;hl.FillTransparency=0.64;hl.OutlineColor=Color3.fromRGB(255,228,174);hl.OutlineTransparency=0.04;hl.Parent=m;local bb=Instance.new("BillboardGui");bb.Name="DonchoigameMonsterESPTag";bb.Adornee=hd;bb.AlwaysOnTop=true;bb.LightInfluence=0;bb.MaxDistance=10000;bb.Size=UDim2.fromOffset(220,34);bb.StudsOffset=Vector3.new(0,3,0);bb.Parent=screenGui;local lbl=Instance.new("TextLabel");lbl.Size=UDim2.fromScale(1,1);lbl.BackgroundTransparency=1;lbl.Text=m.Name;lbl.TextColor3=MONSTER_COLOR;lbl.TextSize=14;lbl.Font=Enum.Font.GothamBold;lbl.TextStrokeColor3=Color3.fromRGB(0,0,0);lbl.TextStrokeTransparency=0.18;lbl.Parent=bb;local e={Highlight=hl,Billboard=bb,Label=lbl,Root=r,Humanoid=h};monsterESPObjects[m]=e;e.DiedConnection=h.Died:Connect(function()clearMonsterESP(m)end);e.AncestryConnection=m.AncestryChanged:Connect(function()if not m:IsDescendantOf(workspace) then clearMonsterESP(m)end end)end
local function findMonsterModel(i)return i:IsA("Model") and i or i:FindFirstAncestorOfClass("Model")end
local function setMonsterESP(e)monsterScanGeneration+=1;local tg=monsterScanGeneration;if e then task.spawn(function()local d=workspace:GetDescendants();for idx,inst in ipairs(d)do if not state.MonsterESP or monsterScanGeneration~=tg then return end;if inst:IsA("Model") then createMonsterESP(inst)end;if idx%200==0 then RunService.Heartbeat:Wait()end end end)else local t={};for m,_ in pairs(monsterESPObjects)do table.insert(t,m)end;for _,m in ipairs(t)do clearMonsterESP(m)end end end
workspace.DescendantAdded:Connect(function(i)if not state.MonsterESP then return end;task.defer(function()local m=findMonsterModel(i);if m then createMonsterESP(m)end end)end)

local monsterESPTimer=0;RunService.Heartbeat:Connect(function(dt)if not state.MonsterESP then return end;monsterESPTimer+=dt;if monsterESPTimer<0.15 then return end;monsterESPTimer=0;local c=localPlayer.Character;local lr=c and c:FindFirstChild("HumanoidRootPart");if not lr then return end;local refresh={};for m,e in pairs(monsterESPObjects)do if e.Root and e.Root.Parent and e.Humanoid and e.Humanoid.Parent and e.Humanoid.Health>0 then local dist=(e.Root.Position-lr.Position).Magnitude;local hp=math.max(0,math.floor(e.Humanoid.Health+0.5));local dn=e.Humanoid.DisplayName;if dn=="" then dn=m.Name end;e.Label.Text=string.format("%s  •  %dm  •  %d HP",dn,math.floor(dist+0.5),hp)else table.insert(refresh,m)end end;for _,m in ipairs(refresh)do clearMonsterESP(m);if m and m.Parent then createMonsterESP(m)end end end)

local selectedScale = 1
local function applyCharacterScale(sc)
	selectedScale = math.clamp(sc, 0.001, 100)
	local c = localPlayer.Character
	if not c then return end
	pcall(function()
		if c.ScaleTo then
			c:ScaleTo(selectedScale)
		end
	end)
	local h = c:FindFirstChildOfClass("Humanoid")
	if h then
		local scales = {"BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale"}
		for _, name in ipairs(scales) do
			local s = h:FindFirstChild(name)
			if s and s:IsA("NumberValue") then
				s.Value = selectedScale
			end
		end
	end
end

local buffHealthConnection=nil
local function applyHealthBuff()
	local c=localPlayer.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	if h then
		if h.MaxHealth<10000 then h.MaxHealth=10000 end
		if h.Health<10000 then h.Health=10000 end
	end
end
local function setBuffHealth(e)
	if buffHealthConnection then buffHealthConnection:Disconnect();buffHealthConnection=nil end
	if e then
		state.BuffHealth=true
		applyHealthBuff()
		buffHealthConnection=RunService.Heartbeat:Connect(function()
			if state.BuffHealth then applyHealthBuff() end
		end)
		notify("Donchoigame Hub","Đã bật Buff Máu (10,000 HP)")
	else
		state.BuffHealth=false
		notify("Donchoigame Hub","Đã tắt Buff Máu")
	end
end

local godModeConnection=nil
local function applyGodMode()
	local c=localPlayer.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	if h then
		h:SetStateEnabled(Enum.HumanoidStateType.Dead,false)
		if h.Health>0 and h.Health<h.MaxHealth then
			h.Health=h.MaxHealth
		end
	end
end
local function setGodMode(e)
	if godModeConnection then godModeConnection:Disconnect();godModeConnection=nil end
	if e then
		state.GodMode=true
		applyGodMode()
		godModeConnection=RunService.Heartbeat:Connect(function()
			if state.GodMode then applyGodMode() end
		end)
		notify("Donchoigame Hub","Đã bật Chế độ Bất Tử (God Mode)")
	else
		state.GodMode=false
		local c=localPlayer.Character
		local h=c and c:FindFirstChildOfClass("Humanoid")
		if h then
			h:SetStateEnabled(Enum.HumanoidStateType.Dead,true)
		end
		notify("Donchoigame Hub","Đã tắt Bất Tử")
	end
end

local movementDefaults=nil
local function rememberMovementDefaults(h)movementDefaults={Humanoid=h,WalkSpeed=h.WalkSpeed,UseJumpPower=h.UseJumpPower,JumpPower=h.JumpPower,JumpHeight=h.JumpHeight}end
local function applyClientMovement()local c=localPlayer.Character;local h=c and c:FindFirstChildOfClass("Humanoid");if not h then return end;if not movementDefaults or movementDefaults.Humanoid~=h then rememberMovementDefaults(h)end;if state.Speed then h.WalkSpeed=selectedWalkSpeed elseif movementDefaults then h.WalkSpeed=movementDefaults.WalkSpeed end;if state.JumpBoost then if h.UseJumpPower then h.JumpPower=BOOST_JUMP_POWER else h.JumpHeight=BOOST_JUMP_HEIGHT end elseif movementDefaults then if h.UseJumpPower then h.JumpPower=movementDefaults.JumpPower else h.JumpHeight=movementDefaults.JumpHeight end end end
localPlayer.CharacterAdded:Connect(function(c)
	local h=c:WaitForChild("Humanoid",10);
	if h then 
		rememberMovementDefaults(h);
		applyClientMovement();
		if state.GodMode then applyGodMode() end
		if selectedScale ~= 1 then task.wait(0.2); applyCharacterScale(selectedScale) end
		if state.HackVuaThoi then stopHackVuaThoiFly() end
	end 
end)
if localPlayer.Character then local cc=localPlayer.Character;task.spawn(function()local h=cc:FindFirstChildOfClass("Humanoid") or cc:WaitForChild("Humanoid",10);if h then rememberMovementDefaults(h);applyClientMovement();if state.GodMode then applyGodMode() end end end)end
RunService.Heartbeat:Connect(function()if not state.Speed and not state.JumpBoost then return end;local c=localPlayer.Character;local h=c and c:FindFirstChildOfClass("Humanoid");if not h then return end;if not movementDefaults or movementDefaults.Humanoid~=h then rememberMovementDefaults(h)end;if state.Speed and h.WalkSpeed~=selectedWalkSpeed then h.WalkSpeed=selectedWalkSpeed end;if state.JumpBoost then if h.UseJumpPower and h.JumpPower~=BOOST_JUMP_POWER then h.JumpPower=BOOST_JUMP_POWER elseif not h.UseJumpPower and h.JumpHeight~=BOOST_JUMP_HEIGHT then h.JumpHeight=BOOST_JUMP_HEIGHT end end end)

local infJumpConn=nil
local function setInfiniteJump(e)if infJumpConn then infJumpConn:Disconnect();infJumpConn=nil end;if e then infJumpConn=UserInputService.JumpRequest:Connect(function()if state.InfiniteJump then local c=localPlayer.Character;local h=c and c:FindFirstChildOfClass("Humanoid");if h then h:ChangeState(Enum.HumanoidStateType.Jumping)end end end)end end

local gameSpeedMultiplier,gameSpeedConnection=1.5,nil
local function applyGameSpeed()if not state.GameSpeed then return end;local c=localPlayer.Character;local h=c and c:FindFirstChildOfClass("Humanoid");if not h then return end;local a=h:FindFirstChildOfClass("Animator");if a then for _,t in ipairs(a:GetPlayingAnimationTracks())do t:AdjustSpeed(gameSpeedMultiplier)end end;if setfpscap then pcall(function()setfpscap(math.floor(60*gameSpeedMultiplier))end)end end
local function setGameSpeed(e)if gameSpeedConnection then gameSpeedConnection:Disconnect();gameSpeedConnection=nil end;if e then state.GameSpeed=true;gameSpeedConnection=RunService.Stepped:Connect(function()if state.GameSpeed then applyGameSpeed()end end);notify("Donchoigame Hub","Đã bật Tăng tốc game ("..string.format("%.1fx",gameSpeedMultiplier)..")")else state.GameSpeed=false;local c=localPlayer.Character;local h=c and c:FindFirstChildOfClass("Humanoid");if h then local a=h:FindFirstChildOfClass("Animator");if a then for _,t in ipairs(a:GetPlayingAnimationTracks())do t:AdjustSpeed(1)end end end;if setfpscap then pcall(function()setfpscap(60)end)end end end

local charFlyVelocity,charFlyGyro,charFlyConnection=nil,nil,nil
local function setFly(e)local c=localPlayer.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid");if charFlyConnection then charFlyConnection:Disconnect();charFlyConnection=nil end;if charFlyVelocity then charFlyVelocity:Destroy();charFlyVelocity=nil end;if charFlyGyro then charFlyGyro:Destroy();charFlyGyro=nil end;if e and r and h then h.PlatformStand=true;charFlyVelocity=Instance.new("BodyVelocity");charFlyVelocity.MaxForce=Vector3.new(1e6,1e6,1e6);charFlyVelocity.Velocity=Vector3.zero;charFlyVelocity.Parent=r;charFlyGyro=Instance.new("BodyGyro");charFlyGyro.MaxTorque=Vector3.new(1e6,1e6,1e6);charFlyGyro.P=1e4;charFlyGyro.CFrame=r.CFrame;charFlyGyro.Parent=r;charFlyConnection=RunService.Heartbeat:Connect(function()if not state.Fly or not r or not r.Parent then return end;local cam=workspace.CurrentCamera;if not cam then return end;local fv=Vector3.zero;local md=h.MoveDirection;if md.Magnitude>0 then local cCF=cam.CFrame;fv=(cCF.LookVector*(UserInputService:IsKeyDown(Enum.KeyCode.W) and 1 or (UserInputService:IsKeyDown(Enum.KeyCode.S) and -1 or 0)))+(cCF.RightVector*(UserInputService:IsKeyDown(Enum.KeyCode.D) and 1 or (UserInputService:IsKeyDown(Enum.KeyCode.A) and -1 or 0)));if fv.Magnitude==0 then fv=cam.CFrame:VectorToWorldSpace(Vector3.new(md.X,0,md.Z))end end;if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then fv=fv+Vector3.new(0,1,0)elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then fv=fv+Vector3.new(0,-1,0)end;charFlyVelocity.Velocity=fv.Magnitude>0 and fv.Unit*CHARACTER_FLY_SPEED or Vector3.zero;charFlyGyro.CFrame=cam.CFrame end)else if h then h.PlatformStand=false end end end

local noclipConnection=nil
local function setNoclip(e)if noclipConnection then noclipConnection:Disconnect();noclipConnection=nil end;if e then state.Noclip=true;notify("Donchoigame Hub","Đã bật Xuyên Vật Thể (Noclip)");noclipConnection=RunService.Stepped:Connect(function()if not state.Noclip then return end;local c=localPlayer.Character;if c then for _,p in ipairs(c:GetDescendants())do if p:IsA("BasePart") and p.CanCollide then p.CanCollide=false end end end end)else state.Noclip=false;local c=localPlayer.Character;if c then for _,p in ipairs(c:GetDescendants())do if p:IsA("BasePart") and p.Name=="HumanoidRootPart" then p.CanCollide=false elseif p:IsA("BasePart") then p.CanCollide=true end end end end end

local invisOriginals,invisConnection={},nil
local function applyInvisibility(c,en)if not c then return end;for _,d in ipairs(c:GetDescendants())do if d:IsA("BasePart") then if en then if invisOriginals[d]==nil then invisOriginals[d]=d.LocalTransparencyModifier end;d.LocalTransparencyModifier=1 else d.LocalTransparencyModifier=invisOriginals[d] or 0 end elseif d:IsA("Decal") or d:IsA("Texture") then if en then if invisOriginals[d]==nil then invisOriginals[d]=d.Transparency end;d.Transparency=1 else d.Transparency=invisOriginals[d] or 0 end end end end
local function setInvisibility(e)if invisConnection then invisConnection:Disconnect();invisConnection=nil end;local c=localPlayer.Character;if e then applyInvisibility(c,true);invisConnection=RunService.RenderStepped:Connect(function()if state.Invisibility and localPlayer.Character then applyInvisibility(localPlayer.Character,true)end end)else applyInvisibility(c,false);table.clear(invisOriginals)end end
localPlayer.CharacterAdded:Connect(function(c)if state.Invisibility then task.wait(0.5);setInvisibility(true)end end)

local fullbrightSnapshot,fullbrightConnection,fullbrightTimer,fullbrightAtmosphereSnapshots,nightVisionEffect=nil,nil,0,{},nil
applyFullbright=function()Lighting.Brightness=3;Lighting.FogStart=0;Lighting.FogEnd=1e6;Lighting.Ambient=Color3.fromRGB(205,205,215);Lighting.OutdoorAmbient=Color3.fromRGB(190,195,210);Lighting.GlobalShadows=false;Lighting.ExposureCompensation=0.18;Lighting.ColorShift_Top=Color3.fromRGB(0,0,0);Lighting.ColorShift_Bottom=Color3.fromRGB(0,0,0);Lighting.EnvironmentDiffuseScale=1;Lighting.EnvironmentSpecularScale=0.2;Lighting.ShadowSoftness=0;for _,i in ipairs(Lighting:GetDescendants())do if i:IsA("Atmosphere") then if not fullbrightAtmosphereSnapshots[i] then fullbrightAtmosphereSnapshots[i]={Density=i.Density,Offset=i.Offset,Haze=i.Haze,Glare=i.Glare}end;i.Density=0;i.Offset=0;i.Haze=0;i.Glare=0 end end;if not nightVisionEffect or not nightVisionEffect.Parent then nightVisionEffect=Instance.new("ColorCorrectionEffect");nightVisionEffect.Name="DonchoigameHubNightVision";nightVisionEffect:SetAttribute("DonchoigameHubKeep",true);nightVisionEffect.Brightness=0.07;nightVisionEffect.Contrast=0.06;nightVisionEffect.Saturation=-0.04;nightVisionEffect.TintColor=Color3.fromRGB(255,250,240);nightVisionEffect.Parent=Lighting end;nightVisionEffect.Enabled=true;applyPostEffectPolicy()end
local function setFullbright(e)if fullbrightConnection then fullbrightConnection:Disconnect();fullbrightConnection=nil end;if e then fullbrightSnapshot={Brightness=Lighting.Brightness,FogStart=Lighting.FogStart,FogEnd=Lighting.FogEnd,Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,GlobalShadows=Lighting.GlobalShadows,ExposureCompensation=Lighting.ExposureCompensation,ColorShift_Top=Lighting.ColorShift_Top,ColorShift_Bottom=Lighting.ColorShift_Bottom,EnvironmentDiffuseScale=Lighting.EnvironmentDiffuseScale,EnvironmentSpecularScale=Lighting.EnvironmentSpecularScale,ShadowSoftness=Lighting.ShadowSoftness};applyFullbright();fullbrightTimer=0;fullbrightConnection=RunService.Heartbeat:Connect(function(dt)fullbrightTimer+=dt;if fullbrightTimer>=0.5 then fullbrightTimer=0;applyFullbright()end end)elseif fullbrightSnapshot then for p,v in pairs(fullbrightSnapshot)do Lighting[p]=v end;fullbrightSnapshot=nil;for a,s in pairs(fullbrightAtmosphereSnapshots)do if a and a.Parent then for p,v in pairs(s)do a[p]=v end end end;table.clear(fullbrightAtmosphereSnapshots);if nightVisionEffect then nightVisionEffect:Destroy();nightVisionEffect=nil end;applyPostEffectPolicy();if state.FixLag then task.defer(function()for _,i in ipairs(Lighting:GetDescendants())do reduceInstance(i)end end)end end end

local FLYCAM_SPEED,FLYCAM_BOOST_MULTIPLIER,FLYCAM_LOOK_SENSITIVITY,FLYCAM_RENDER_NAME=55,2.5,0.0035,"DonchoigameHubFlycam"
local savedCamera,flyPosition,flyYaw,flyPitch,rotatingMouse,lookTouch,lastTouchPosition,playerControls=nil,Vector3.zero,0,0,false,nil,nil,nil
local keyboardMap={[Enum.KeyCode.W]="Forward",[Enum.KeyCode.S]="Backward",[Enum.KeyCode.A]="Left",[Enum.KeyCode.D]="Right",[Enum.KeyCode.E]="Up",[Enum.KeyCode.Q]="Down"}
local function clearFlyInput()for m,_ in pairs(flyMove)do flyMove[m]=false end;rotatingMouse=false;lookTouch=nil;lastTouchPosition=nil end
local function rotateFlycam(d)flyYaw-=d.X*FLYCAM_LOOK_SENSITIVITY;flyPitch=math.clamp(flyPitch-d.Y*FLYCAM_LOOK_SENSITIVITY,math.rad(-85),math.rad(85))end
UserInputService.InputBegan:Connect(function(i,g)if not state.Flycam then return end;local m=keyboardMap[i.KeyCode];if m and not g then flyMove[m]=true;return end;if i.KeyCode==Enum.KeyCode.LeftShift or i.KeyCode==Enum.KeyCode.RightShift then flyMove.Boost=true;return end;if i.UserInputType==Enum.UserInputType.MouseButton2 and not g then rotatingMouse=true;UserInputService.MouseBehavior=Enum.MouseBehavior.LockCurrentPosition;return end;if i.UserInputType==Enum.UserInputType.Touch and not g then local cam=workspace.CurrentCamera;local vw=cam and cam.ViewportSize.X or 0;if i.Position.X>vw*0.42 then lookTouch=i;lastTouchPosition=Vector2.new(i.Position.X,i.Position.Y)end end end)
UserInputService.InputChanged:Connect(function(i)if not state.Flycam then return end;if i.UserInputType==Enum.UserInputType.MouseMovement and rotatingMouse then rotateFlycam(i.Delta)elseif i.UserInputType==Enum.UserInputType.Touch and i==lookTouch then local pos=Vector2.new(i.Position.X,i.Position.Y);if lastTouchPosition then rotateFlycam(pos-lastTouchPosition)end;lastTouchPosition=pos end end)
UserInputService.InputEnded:Connect(function(i)local m=keyboardMap[i.KeyCode];if m then flyMove[m]=false end;if i.KeyCode==Enum.KeyCode.LeftShift or i.KeyCode==Enum.KeyCode.RightShift then flyMove.Boost=false end;if i.UserInputType==Enum.UserInputType.MouseButton2 then rotatingMouse=false;if state.Flycam then UserInputService.MouseBehavior=Enum.MouseBehavior.Default end end;if i==lookTouch then lookTouch=nil;lastTouchPosition=nil end end)
UserInputService.WindowFocusReleased:Connect(clearFlyInput)

local function getPlayerControls()if playerControls then return playerControls end;local s,r=pcall(function()return require(localPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()end);if s then playerControls=r end;return playerControls end

local function updatePlayerControlState()
	local c=getPlayerControls();if not c then return end;
	if state.Flycam then 
		c:Disable()
	else 
		c:Enable()
	end 
end

local function updateFlycam(dt)local cam=workspace.CurrentCamera;if not cam then return end;local x=(flyMove.Right and 1 or 0)-(flyMove.Left and 1 or 0);local y=(flyMove.Up and 1 or 0)-(flyMove.Down and 1 or 0);local z=(flyMove.Backward and 1 or 0)-(flyMove.Forward and 1 or 0);local md=Vector3.new(x,y,z);if md.Magnitude>0 then md=md.Unit end;local spd=FLYCAM_SPEED*(flyMove.Boost and FLYCAM_BOOST_MULTIPLIER or 1);local rot=CFrame.Angles(0,flyYaw,0)*CFrame.Angles(flyPitch,0,0);flyPosition+=rot:VectorToWorldSpace(md)*(spd*dt);cam.CFrame=CFrame.new(flyPosition)*rot end
local function setFlycam(e)local cam=workspace.CurrentCamera;if not cam then return end;if e then savedCamera={CFrame=cam.CFrame,CameraType=cam.CameraType,FieldOfView=cam.FieldOfView};flyPosition=cam.CFrame.Position;local rx,ry,_=cam.CFrame:ToOrientation();flyPitch=rx;flyYaw=ry;cam.CameraType=Enum.CameraType.Scriptable;RunService:BindToRenderStep(FLYCAM_RENDER_NAME,Enum.RenderPriority.Camera.Value+1,updateFlycam);mobileControls.Visible=UserInputService.TouchEnabled;updatePlayerControlState()else RunService:UnbindFromRenderStep(FLYCAM_RENDER_NAME);clearFlyInput();if UserInputService.MouseBehavior==Enum.MouseBehavior.LockCurrentPosition then UserInputService.MouseBehavior=Enum.MouseBehavior.Default end;if savedCamera then cam.CameraType=savedCamera.CameraType;cam.CFrame=savedCamera.CFrame;cam.FieldOfView=savedCamera.FieldOfView;savedCamera=nil end;mobileControls.Visible=false;updatePlayerControlState()end end

local autoFarmConnection,autoFarmCurrentModel,autoFarmCurrentPart,autoFarmLastSwitchTime,autoFarmBlacklist=nil,nil,nil,0,{}
local function isFarmTarget(i)
	if not i or not i.Parent then return false end
	if CollectionService:HasTag(i,AUTO_FARM_TAG) or i:GetAttribute(AUTO_FARM_ATTRIBUTE)==true then return true end
	if isMonsterModel(i) then return true end
	if i:IsA("Model") and i~=localPlayer.Character then 
		local h=i:FindFirstChildOfClass("Humanoid")
		if h and h.Health>0 and not Players:GetPlayerFromCharacter(i) then return true end 
	end
	return false 
end

local function getNextMonsterTarget()
	local c=localPlayer.Character
	local r=c and c:FindFirstChild("HumanoidRootPart")
	if not r then return nil, nil end

	local now=os.clock()
	for m, expireTime in pairs(autoFarmBlacklist) do
		if now >= expireTime then autoFarmBlacklist[m]=nil end
	end

	local sf=workspace:FindFirstChild("Monsters") or workspace
	local validTargets={}

	for _, o in ipairs(sf:GetDescendants()) do
		if isFarmTarget(o) then
			local m=o:IsA("Model") and o or o:FindFirstAncestorOfClass("Model")
			if m and not autoFarmBlacklist[m] then
				local h=m:FindFirstChildOfClass("Humanoid")
				local p=m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart",true)
				if p and (not h or h.Health>0) then
					local dist=(p.Position-r.Position).Magnitude
					table.insert(validTargets, {Model=m, Part=p, Dist=dist})
				end
			end
		end
	end

	table.sort(validTargets, function(a, b) return a.Dist < b.Dist end)

	if #validTargets > 0 then
		return validTargets[1].Model, validTargets[1].Part
	else
		table.clear(autoFarmBlacklist)
		local closestModel, closestPart = nil, nil
		local minDist = math.huge

		for _, o in ipairs(sf:GetDescendants()) do
			if isFarmTarget(o) then
				local m=o:IsA("Model") and o or o:FindFirstAncestorOfClass("Model")
				if m then
					local h=m:FindFirstChildOfClass("Humanoid")
					local p=m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart",true)
					if p and (not h or h.Health>0) then
						local dist=(p.Position-r.Position).Magnitude
						if dist < minDist then
							minDist = dist
							closestModel = m
							closestPart = p
						end
					end
				end
			end
		end
		return closestModel, closestPart
	end
end

local function setAutoFarm(e)
	if autoFarmConnection then autoFarmConnection:Disconnect(); autoFarmConnection=nil end
	if e then
		state.AutoFarm=true
		updatePlayerControlState()
		autoFarmLastSwitchTime=os.clock()
		autoFarmCurrentModel=nil
		autoFarmCurrentPart=nil
		table.clear(autoFarmBlacklist)

		notify("Donchoigame Hub","Đã bật Auto Tìm Quái (Tự di chuyển & đổi quái mỗi 5s)")

		autoFarmConnection=RunService.Heartbeat:Connect(function()
			if not state.AutoFarm then return end
			local c=localPlayer.Character
			local r=c and c:FindFirstChild("HumanoidRootPart")
			local h=c and c:FindFirstChildOfClass("Humanoid")
			if not r or not h then return end

			local now=os.clock()
			local needNewTarget=false

			if not autoFarmCurrentModel or not autoFarmCurrentModel.Parent or not autoFarmCurrentPart or not autoFarmCurrentPart.Parent then
				needNewTarget=true
			else
				local targetH=autoFarmCurrentModel:FindFirstChildOfClass("Humanoid")
				if targetH and targetH.Health<=0 then
					needNewTarget=true
				end
			end

			if now - autoFarmLastSwitchTime >= 5 then
				if autoFarmCurrentModel then
					autoFarmBlacklist[autoFarmCurrentModel]=now+5
				end
				needNewTarget=true
			end

			if needNewTarget then
				autoFarmCurrentModel, autoFarmCurrentPart = getNextMonsterTarget()
				autoFarmLastSwitchTime=now
			end

			if autoFarmCurrentPart then
				h:MoveTo(autoFarmCurrentPart.Position)
			end
		end)
	else
		state.AutoFarm=false
		updatePlayerControlState()
		autoFarmCurrentModel=nil
		autoFarmCurrentPart=nil
		table.clear(autoFarmBlacklist)
		notify("Donchoigame Hub","Đã tắt Auto Tìm Quái")
	end
end

local autoAttackConnection,attackTargetIndex=nil,1
local function getEquippedTool()local c=localPlayer.Character;return c and c:FindFirstChildOfClass("Tool")end

local killLoopConnection,isLoopKilling,isKillAll=nil,false,false
local function executeKill(target)
	if not target or not target.Character then return false end
	local tc=target.Character
	local tr=tc:FindFirstChild("HumanoidRootPart") or tc:FindFirstChild("Head")
	local th=tc:FindFirstChildOfClass("Humanoid")
	if not tr or not th or th.Health<=0 then return false end

	local c=localPlayer.Character
	local r=c and c:FindFirstChild("HumanoidRootPart")
	if not r then return false end

	r.CFrame=tr.CFrame*CFrame.new(0,0,1)

	local tool=getEquippedTool()
	if not tool and c then
		tool=localPlayer.Backpack:FindFirstChildOfClass("Tool")
		if tool then
			local h=c:FindFirstChildOfClass("Humanoid")
			if h then h:EquipTool(tool) end
		end
	end

	if tool then
		tool:Activate()
		local handle=tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
		if handle and firetouchinterest then
			pcall(function()
				firetouchinterest(handle,tr,0)
				firetouchinterest(handle,tr,1)
			end)
		end
	end
	return th.Health>0
end

local spawnedClones = {}
local cloneFollowConnection = nil

local function spawnClone()
	local c = localPlayer.Character
	if not c then notify("Lỗi", "Không tìm thấy nhân vật!") return end

	local pRoot = c:FindFirstChild("HumanoidRootPart")
	if not pRoot then notify("Lỗi", "Nhân vật chưa sẵn sàng!") return end

	c.Archivable = true
	local clone = c:Clone()
	c.Archivable = false

	for _, v in ipairs(clone:GetDescendants()) do
		if v:IsA("Script") or v:IsA("LocalScript") then
			v:Destroy()
		end
	end

	local root = clone:FindFirstChild("HumanoidRootPart")
	if root then
		root.CFrame = pRoot.CFrame * CFrame.new(math.random(-3,3), 0, math.random(-3,3))
	end

	clone.Name = localPlayer.Name .. " [Phân Thân]"
	clone.Parent = workspace

	table.insert(spawnedClones, clone)
	notify("Phân Thân", "Đã tạo 1 phân thân mới!")
end

local function clearClones()
	for _, clone in ipairs(spawnedClones) do
		if clone and clone.Parent then
			clone:Destroy()
		end
	end
	table.clear(spawnedClones)
	notify("Phân Thân", "Đã xóa toàn bộ phân thân!")
end

local function setCloneFollow(e)
	if cloneFollowConnection then cloneFollowConnection:Disconnect(); cloneFollowConnection=nil end
	state.CloneFollow = e
	if e then
		notify("Phân Thân", "Đã bật chế độ Phân Thân đi theo")
		cloneFollowConnection = RunService.Heartbeat:Connect(function()
			if not state.CloneFollow then return end
			local c = localPlayer.Character
			local r = c and c:FindFirstChild("HumanoidRootPart")
			if not r then return end

			for _, clone in ipairs(spawnedClones) do
				if clone and clone.Parent then
					local h = clone:FindFirstChildOfClass("Humanoid")
					if h then
						h:MoveTo(r.Position + Vector3.new(math.random(-4,4), 0, math.random(-4,4)))
					end
				end
			end
		end)
	else
		notify("Phân Thân", "Đã tắt Phân Thân đi theo")
	end
end

local function teleportToPlayer(tp)if not tp then notify("Lỗi","Chưa chọn người chơi!")return end;local c=localPlayer.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local tc=tp.Character;local tr=tc and tc:FindFirstChild("HumanoidRootPart");if r and tr then r.CFrame=tr.CFrame*CFrame.new(0,0,3);notify("Thành công","Đã dịch chuyển tới: "..tp.DisplayName)else notify("Lỗi","Người chơi hoặc bạn chưa hồi sinh!")end end

local function morphToPlayer(tp)
	if not tp then notify("Lỗi","Chưa chọn người chơi!")return end
	local c=localPlayer.Character;local h=c and c:FindFirstChildOfClass("Humanoid")
	if not c or not h then notify("Lỗi","Không tìm thấy nhân vật!")return end
	task.spawn(function()
		local s,desc=pcall(function()return Players:GetHumanoidDescriptionFromUserId(tp.UserId)end)
		if s and desc then
			local success,err=pcall(function()h:ApplyDescription(desc)end)
			if success then notify("Thành công","Đã biến thành: "..tp.DisplayName)
			else notify("Lỗi","Không thể áp dụng trang phục!")end
		else notify("Lỗi","Không tải được dữ liệu nhân vật!")end
	end)
end

local function resetMorph()
	local c=localPlayer.Character;local h=c and c:FindFirstChildOfClass("Humanoid")
	if not c or not h then notify("Lỗi","Không tìm thấy nhân vật!")return end
	task.spawn(function()
		local s,desc=pcall(function()return Players:GetHumanoidDescriptionFromUserId(localPlayer.UserId)end)
		if s and desc then
			pcall(function()h:ApplyDescription(desc)end)
			notify("Thành công","Đã trở về nhân vật ban đầu!")
		end
	end)
end

-- TẠO MAIN GUI
local mainFrame=Instance.new("Frame");mainFrame.Name="MainFrame";mainFrame.Size=UDim2.fromOffset(340,480);mainFrame.Position=UDim2.new(0.5,-170,0.5,-240);mainFrame.BackgroundColor3=COLORS.Background;mainFrame.ClipsDescendants=true;mainFrame.ZIndex=10;mainFrame.Parent=screenGui;addCorner(mainFrame,16);addStroke(mainFrame,COLORS.Stroke,1.5)
local dragging,dragInput,dragStart,startPos
mainFrame.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true;dragStart=i.Position;startPos=mainFrame.Position;i.Changed:Connect(function()if i.UserInputState==Enum.UserInputState.End then dragging=false end end)end end)
mainFrame.InputChanged:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then dragInput=i end end)
UserInputService.InputChanged:Connect(function(i)if i==dragInput and dragging then local d=i.Position-dragStart;mainFrame.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)end end)

local header=Instance.new("Frame");header.Name="Header";header.Size=UDim2.new(1,0,0,50);header.BackgroundColor3=COLORS.Panel;header.Parent=mainFrame;addCorner(header,16)
local headerTitle=Instance.new("TextLabel");headerTitle.Size=UDim2.new(1,-60,1,0);headerTitle.Position=UDim2.new(0,16,0,0);headerTitle.BackgroundTransparency=1;headerTitle.Text="DONCHOIGAME HUB";headerTitle.TextColor3=COLORS.Text;headerTitle.TextSize=16;headerTitle.Font=Enum.Font.GothamBold;headerTitle.TextXAlignment=Enum.TextXAlignment.Left;headerTitle.Parent=header
local closeButton=Instance.new("TextButton");closeButton.Size=UDim2.fromOffset(32,32);closeButton.Position=UDim2.new(1,-40,0.5,-16);closeButton.BackgroundColor3=COLORS.Background;closeButton.Text="✕";closeButton.TextColor3=COLORS.Muted;closeButton.TextSize=16;closeButton.Font=Enum.Font.GothamBold;closeButton.Parent=header;addCorner(closeButton,8)
closeButton.MouseButton1Click:Connect(function()mainFrame.Visible=false end)

local launcherButton=Instance.new("TextButton");launcherButton.Name="LauncherButton";launcherButton.Size=UDim2.fromOffset(50,50);launcherButton.Position=UDim2.new(0,15,0.5,-25);launcherButton.BackgroundColor3=COLORS.Panel;launcherButton.Text="HUB";launcherButton.TextColor3=COLORS.Accent;launcherButton.TextSize=14;launcherButton.Font=Enum.Font.GothamBold;launcherButton.Parent=screenGui;addCorner(launcherButton,12);addStroke(launcherButton,COLORS.Stroke,1)
launcherButton.MouseButton1Click:Connect(function()mainFrame.Visible=not mainFrame.Visible end)

local scrollContainer=Instance.new("ScrollingFrame");scrollContainer.Size=UDim2.new(1,-24,1,-65);scrollContainer.Position=UDim2.new(0,12,0,58);scrollContainer.BackgroundTransparency=1;scrollContainer.BorderSizePixel=0;scrollContainer.ScrollBarThickness=4;scrollContainer.ScrollBarImageColor3=COLORS.Stroke;scrollContainer.CanvasSize=UDim2.new(0,0,0,0);scrollContainer.AutomaticCanvasSize=Enum.AutomaticSize.Y;scrollContainer.Parent=mainFrame
local UIListLayout=Instance.new("UIListLayout");UIListLayout.SortOrder=Enum.SortOrder.LayoutOrder;UIListLayout.Padding=UDim.new(0,8);UIListLayout.Parent=scrollContainer

local function createToggle(n,k,cb)local f=Instance.new("Frame");f.Size=UDim2.new(1,0,0,44);f.BackgroundColor3=COLORS.Panel;f.Parent=scrollContainer;addCorner(f,10);addStroke(f,COLORS.Stroke,1);local l=Instance.new("TextLabel");l.Size=UDim2.new(1,-60,1,0);l.Position=UDim2.new(0,12,0,0);l.BackgroundTransparency=1;l.Text=n;l.TextColor3=COLORS.Text;l.TextSize=14;l.Font=Enum.Font.GothamSemibold;l.TextXAlignment=Enum.TextXAlignment.Left;l.Parent=f;local s=Instance.new("TextButton");s.Size=UDim2.fromOffset(40,22);s.Position=UDim2.new(1,-50,0.5,-11);s.BackgroundColor3=state[k] and COLORS.On or COLORS.Off;s.Text="";s.Parent=f;addCorner(s,11);local kn=Instance.new("Frame");kn.Size=UDim2.fromOffset(16,16);kn.Position=state[k] and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8);kn.BackgroundColor3=COLORS.Text;kn.Parent=s;addCorner(kn,8);s.MouseButton1Click:Connect(function()state[k]=not state[k];local o=state[k];TweenService:Create(s,TweenInfo.new(0.2),{BackgroundColor3=o and COLORS.On or COLORS.Off}):Play();TweenService:Create(kn,TweenInfo.new(0.2),{Position=o and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)}):Play();if cb then cb(o)end end);return f end

-- UI GAMEPASS (COPY ID & UNLOCK CODE GAMEPASS)
local function createGamePassControl()
	local f=Instance.new("Frame");f.Size=UDim2.new(1,0,0,165);f.BackgroundColor3=COLORS.Panel;f.Parent=scrollContainer;addCorner(f,10);addStroke(f,COLORS.Stroke,1)
	
	local tl=Instance.new("TextLabel");tl.Size=UDim2.new(1,-24,0,26);tl.Position=UDim2.new(0,12,0,6);tl.BackgroundTransparency=1;tl.Text="Quản Lý GamePass (Copy & Unlock Code)";tl.TextColor3=COLORS.Text;tl.TextSize=14;tl.Font=Enum.Font.GothamSemibold;tl.TextXAlignment=Enum.TextXAlignment.Left;tl.Parent=f

	local box=Instance.new("TextBox");box.Size=UDim2.new(1,-24,0,32);box.Position=UDim2.new(0,12,0,34);box.BackgroundColor3=COLORS.Background;box.Text="";box.PlaceholderText="Nhập ID GamePass hoặc Code tại đây...";box.TextColor3=COLORS.Text;box.PlaceholderColor3=COLORS.Muted;box.TextSize=12;box.Font=Enum.Font.GothamMedium;box.ClearTextOnFocus=false;box.Parent=f;addCorner(box,6);addStroke(box,COLORS.Stroke,1)

	local bCopy=Instance.new("TextButton");bCopy.Size=UDim2.new(0.48,0,0,34);bCopy.Position=UDim2.new(0,12,0,74);bCopy.BackgroundColor3=COLORS.Accent;bCopy.Text="Copy ID / Code";bCopy.TextColor3=COLORS.Text;bCopy.TextSize=12;bCopy.Font=Enum.Font.GothamBold;bCopy.Parent=f;addCorner(bCopy,6)

	local bUnlock=Instance.new("TextButton");bUnlock.Size=UDim2.new(0.48,0,0,34);bUnlock.Position=UDim2.new(0.52,-2,0,74);bUnlock.BackgroundColor3=COLORS.On;bUnlock.Text="Kích Hoạt (Unlock)";bUnlock.TextColor3=COLORS.Text;bUnlock.TextSize=12;bUnlock.Font=Enum.Font.GothamBold;bUnlock.Parent=f;addCorner(bUnlock,6)

	local bUnlockAll=Instance.new("TextButton");bUnlockAll.Size=UDim2.new(1,-24,0,34);bUnlockAll.Position=UDim2.new(0,12,0,118);bUnlockAll.BackgroundColor3=COLORS.PanelHover;bUnlockAll.Text="Bật / Tắt Unlock All GamePass";bUnlockAll.TextColor3=COLORS.Text;bUnlockAll.TextSize=12;bUnlockAll.Font=Enum.Font.GothamBold;bUnlockAll.Parent=f;addCorner(bUnlockAll,6);addStroke(bUnlockAll,COLORS.Stroke,1)

	bCopy.MouseButton1Click:Connect(function()
		local txt=box.Text
		if txt and txt~="" then
			copyToClipboard(txt)
		else
			notify("Lỗi","Vui lòng nhập ID hoặc Code GamePass trước!")
		end
	end)

	bUnlock.MouseButton1Click:Connect(function()
		local id=tonumber(box.Text)
		if id then
			unlockedGamePasses[id]=true
			notify("GamePass","Đã kích hoạt giả lập GamePass ID: "..tostring(id))
		else
			notify("Lỗi","ID GamePass phải là dãy số hợp lệ!")
		end
	end)

	bUnlockAll.MouseButton1Click:Connect(function()
		unlockAllGamePasses = not unlockAllGamePasses
		bUnlockAll.BackgroundColor3 = unlockAllGamePasses and COLORS.On or COLORS.PanelHover
		if unlockAllGamePasses then
			notify("GamePass","Đã BẬT giả lập sở hữu tất cả GamePass!")
		else
			notify("GamePass","Đã TẮT giả lập sở hữu tất cả GamePass")
		end
	end)
end

local function createScaleControl()
	local f=Instance.new("Frame");f.Size=UDim2.new(1,0,0,80);f.BackgroundColor3=COLORS.Panel;f.Parent=scrollContainer;addCorner(f,10);addStroke(f,COLORS.Stroke,1)
	local SCALE_STEPS={0.001,0.005,0.01,0.05,0.1,0.25,0.5,0.75,1,2,5,10,25,50,100}
	local scaleIdx=9

	local tl=Instance.new("TextLabel");tl.Size=UDim2.new(1,-24,0,28);tl.Position=UDim2.new(0,12,0,6);tl.BackgroundTransparency=1;tl.Text="Kích Thước Nhân Vật (Size)";tl.TextColor3=COLORS.Text;tl.TextSize=14;tl.Font=Enum.Font.GothamSemibold;tl.TextXAlignment=Enum.TextXAlignment.Left;tl.Parent=f

	local sl=Instance.new("TextLabel");sl.Size=UDim2.new(1,-140,0,32);sl.Position=UDim2.new(0,12,0,38);sl.BackgroundColor3=COLORS.Background;sl.Text=" Tỷ lệ: "..tostring(SCALE_STEPS[scaleIdx]).."x";sl.TextColor3=COLORS.Text;sl.TextSize=12;sl.Font=Enum.Font.GothamMedium;sl.TextXAlignment=Enum.TextXAlignment.Left;sl.ClipsDescendants=true;sl.Parent=f;addCorner(sl,6)

	local bm=Instance.new("TextButton");bm.Size=UDim2.fromOffset(30,32);bm.Position=UDim2.new(1,-122,0,38);bm.BackgroundColor3=COLORS.Background;bm.Text="-";bm.TextColor3=COLORS.Text;bm.TextSize=16;bm.Font=Enum.Font.GothamBold;bm.Parent=f;addCorner(bm,6)
	local bp=Instance.new("TextButton");bp.Size=UDim2.fromOffset(30,32);bp.Position=UDim2.new(1,-90,0,38);bp.BackgroundColor3=COLORS.Background;bp.Text="+";bp.TextColor3=COLORS.Text;bp.TextSize=16;bp.Font=Enum.Font.GothamBold;bp.Parent=f;addCorner(bp,6)
	local br=Instance.new("TextButton");br.Size=UDim2.fromOffset(52,32);br.Position=UDim2.new(1,-58,0,38);br.BackgroundColor3=COLORS.Accent;br.Text="1x";br.TextColor3=COLORS.Text;br.TextSize=12;br.Font=Enum.Font.GothamBold;br.Parent=f;addCorner(br,6)

	local function updScale()
		local val=SCALE_STEPS[scaleIdx]
		sl.Text=" Tỷ lệ: "..tostring(val).."x"
		applyCharacterScale(val)
	end

	bm.MouseButton1Click:Connect(function() scaleIdx=math.max(1,scaleIdx-1); updScale() end)
	bp.MouseButton1Click:Connect(function() scaleIdx=math.min(#SCALE_STEPS,scaleIdx+1); updScale() end)
	br.MouseButton1Click:Connect(function() scaleIdx=9; updScale() end)
end

local function createSpeedControl()local f=Instance.new("Frame");f.Size=UDim2.new(1,0,0,80);f.BackgroundColor3=COLORS.Panel;f.Parent=scrollContainer;addCorner(f,10);addStroke(f,COLORS.Stroke,1);local tf=createToggle("Tăng Tốc Nhân Vật (Speed)","Speed",function()applyClientMovement()end);tf.Size=UDim2.new(1,0,0,40);tf.Parent=f;tf.BackgroundTransparency=1;local sl=Instance.new("TextLabel");sl.Size=UDim2.new(1,-100,0,30);sl.Position=UDim2.new(0,12,0,42);sl.BackgroundTransparency=1;sl.Text="Tốc độ: "..tostring(selectedWalkSpeed);sl.TextColor3=COLORS.Muted;sl.TextSize=13;sl.Font=Enum.Font.GothamMedium;sl.TextXAlignment=Enum.TextXAlignment.Left;sl.Parent=f;local bm=Instance.new("TextButton");bm.Size=UDim2.fromOffset(30,26);bm.Position=UDim2.new(1,-80,0,44);bm.BackgroundColor3=COLORS.Background;bm.Text="-";bm.TextColor3=COLORS.Text;bm.TextSize=16;bm.Font=Enum.Font.GothamBold;bm.Parent=f;addCorner(bm,6);local bp=Instance.new("TextButton");bp.Size=UDim2.fromOffset(30,26);bp.Position=UDim2.new(1,-42,0,44);bp.BackgroundColor3=COLORS.Background;bp.Text="+";bp.TextColor3=COLORS.Text;bp.TextSize=16;bp.Font=Enum.Font.GothamBold;bp.Parent=f;addCorner(bp,6);bm.MouseButton1Click:Connect(function()selectedWalkSpeed=math.max(MIN_WALK_SPEED,selectedWalkSpeed-SPEED_STEP);sl.Text="Tốc độ: "..tostring(selectedWalkSpeed);if state.Speed then applyClientMovement()end end);bp.MouseButton1Click:Connect(function()selectedWalkSpeed=math.min(MAX_WALK_SPEED,selectedWalkSpeed+SPEED_STEP);sl.Text="Tốc độ: "..tostring(selectedWalkSpeed);if state.Speed then applyClientMovement()end end)end
local function createGameSpeedControl()local f=Instance.new("Frame");f.Size=UDim2.new(1,0,0,80);f.BackgroundColor3=COLORS.Panel;f.Parent=scrollContainer;addCorner(f,10);addStroke(f,COLORS.Stroke,1);local tf=createToggle("Tăng Tốc Game (Speedhack)","GameSpeed",function(e)setGameSpeed(e)end);tf.Size=UDim2.new(1,0,0,40);tf.Parent=f;tf.BackgroundTransparency=1;local sl=Instance.new("TextLabel");sl.Size=UDim2.new(1,-100,0,30);sl.Position=UDim2.new(0,12,0,42);sl.BackgroundTransparency=1;sl.Text="Hệ số tốc độ: "..string.format("%.1fx",gameSpeedMultiplier);sl.TextColor3=COLORS.Muted;sl.TextSize=13;sl.Font=Enum.Font.GothamMedium;sl.TextXAlignment=Enum.TextXAlignment.Left;sl.Parent=f;local bm=Instance.new("TextButton");bm.Size=UDim2.fromOffset(30,26);bm.Position=UDim2.new(1,-80,0,44);bm.BackgroundColor3=COLORS.Background;bm.Text="-";bm.TextColor3=COLORS.Text;bm.TextSize=16;bm.Font=Enum.Font.GothamBold;bm.Parent=f;addCorner(bm,6);local bp=Instance.new("TextButton");bp.Size=UDim2.fromOffset(30,26);bp.Position=UDim2.new(1,-42,0,44);bp.BackgroundColor3=COLORS.Background;bp.Text="+";bp.TextColor3=COLORS.Text;bp.TextSize=16;bp.Font=Enum.Font.GothamBold;bp.Parent=f;addCorner(bp,6);bm.MouseButton1Click:Connect(function()gameSpeedMultiplier=math.max(1,gameSpeedMultiplier-0.5);sl.Text="Hệ số tốc độ: "..string.format("%.1fx",gameSpeedMultiplier);if state.GameSpeed then setGameSpeed(true)end end);bp.MouseButton1Click:Connect(function()gameSpeedMultiplier=math.min(5,gameSpeedMultiplier+0.5);sl.Text="Hệ số tốc độ: "..string.format("%.1fx",gameSpeedMultiplier);if state.GameSpeed then setGameSpeed(true)end end)end

---------------------------------------------------------------------
-- HỆ THỐNG DỊCH CHUYỂN BẢN ĐỒ (MAP TELEPORT & HEIGHT/DEPTH ADJUST)
---------------------------------------------------------------------
local mapOffsetHeight = 0 -- Độ cao Y (+/-)
local mapOffsetDepth = 0  -- Độ sâu Z (+/-)
local mapLocations = {
	{Name = "Trung Tâm Map (Spawn)", Pos = Vector3.new(0, 50, 0)},
	{Name = "Đỉnh Trời (Sky Zone)", Pos = Vector3.new(0, 500, 0)},
	{Name = "Đáy Đất (Underground)", Pos = Vector3.new(0, -100, 0)}
}
local currentMapIndex = 1

local function createMapTeleportControl()
	local f=Instance.new("Frame");f.Size=UDim2.new(1,0,0,210);f.BackgroundColor3=COLORS.Panel;f.Parent=scrollContainer;addCorner(f,10);addStroke(f,COLORS.Stroke,1)
	
	local tl=Instance.new("TextLabel");tl.Size=UDim2.new(1,-24,0,26);tl.Position=UDim2.new(0,12,0,6);tl.BackgroundTransparency=1;tl.Text="Dịch Chuyển Bản Đồ & Độ Cao/Sâu";tl.TextColor3=COLORS.Text;tl.TextSize=14;tl.Font=Enum.Font.GothamSemibold;tl.TextXAlignment=Enum.TextXAlignment.Left;tl.Parent=f

	-- Chọn địa điểm bản đồ
	local tgt=Instance.new("TextLabel");tgt.Size=UDim2.new(1,-140,0,32);tgt.Position=UDim2.new(0,12,0,34);tgt.BackgroundColor3=COLORS.Background;tgt.Text=" "..mapLocations[currentMapIndex].Name;tgt.TextColor3=COLORS.Text;tgt.TextSize=12;tgt.Font=Enum.Font.GothamMedium;tgt.TextXAlignment=Enum.TextXAlignment.Left;tgt.ClipsDescendants=true;tgt.Parent=f;addCorner(tgt,6)
	
	local bp=Instance.new("TextButton");bp.Size=UDim2.fromOffset(28,32);bp.Position=UDim2.new(1,-122,0,34);bp.BackgroundColor3=COLORS.Background;bp.Text="◀";bp.TextColor3=COLORS.Text;bp.TextSize=13;bp.Font=Enum.Font.GothamBold;bp.Parent=f;addCorner(bp,6)
	local bn=Instance.new("TextButton");bn.Size=UDim2.fromOffset(28,32);bn.Position=UDim2.new(1,-90,0,34);bn.BackgroundColor3=COLORS.Background;bn.Text="▶";bn.TextColor3=COLORS.Text;bn.TextSize=13;bn.Font=Enum.Font.GothamBold;bn.Parent=f;addCorner(bn,6)
	local btp=Instance.new("TextButton");btp.Size=UDim2.fromOffset(52,32);btp.Position=UDim2.new(1,-58,0,34);btp.BackgroundColor3=COLORS.Accent;btp.Text="TP";btp.TextColor3=COLORS.Text;btp.TextSize=13;btp.Font=Enum.Font.GothamBold;btp.Parent=f;addCorner(btp,6)

	-- Tùy chỉnh Độ Cao (Height - Offset Y)
	local hLbl=Instance.new("TextLabel");hLbl.Size=UDim2.new(1,-140,0,32);hLbl.Position=UDim2.new(0,12,0,72);hLbl.BackgroundColor3=COLORS.Background;hLbl.Text=" Độ cao Y: " .. tostring(mapOffsetHeight) .. "m";hLbl.TextColor3=COLORS.Muted;hLbl.TextSize=12;hLbl.Font=Enum.Font.GothamMedium;hLbl.TextXAlignment=Enum.TextXAlignment.Left;hLbl.Parent=f;addCorner(hLbl,6)
	
	local hMinus=Instance.new("TextButton");hMinus.Size=UDim2.fromOffset(56,32);hMinus.Position=UDim2.new(1,-122,0,72);hMinus.BackgroundColor3=COLORS.Background;hMinus.Text="- 10m";hMinus.TextColor3=COLORS.Text;hMinus.TextSize=11;hMinus.Font=Enum.Font.GothamBold;hMinus.Parent=f;addCorner(hMinus,6)
	local hPlus=Instance.new("TextButton");hPlus.Size=UDim2.fromOffset(56,32);hPlus.Position=UDim2.new(1,-62,0,72);hPlus.BackgroundColor3=COLORS.Background;hPlus.Text="+ 10m";hPlus.TextColor3=COLORS.Text;hPlus.TextSize=11;hPlus.Font=Enum.Font.GothamBold;hPlus.Parent=f;addCorner(hPlus,6)

	-- Tùy chỉnh Độ Sâu / Tiến Lùi (Depth - Offset Z)
	local dLbl=Instance.new("TextLabel");dLbl.Size=UDim2.new(1,-140,0,32);dLbl.Position=UDim2.new(0,12,0,110);dLbl.BackgroundColor3=COLORS.Background;dLbl.Text=" Khoảng cách Z: " .. tostring(mapOffsetDepth) .. "m";dLbl.TextColor3=COLORS.Muted;dLbl.TextSize=12;dLbl.Font=Enum.Font.GothamMedium;dLbl.TextXAlignment=Enum.TextXAlignment.Left;dLbl.Parent=f;addCorner(dLbl,6)
	
	local dMinus=Instance.new("TextButton");dMinus.Size=UDim2.fromOffset(56,32);dMinus.Position=UDim2.new(1,-122,0,110);dMinus.BackgroundColor3=COLORS.Background;dMinus.Text="- 10m";dMinus.TextColor3=COLORS.Text;dMinus.TextSize=11;dMinus.Font=Enum.Font.GothamBold;dMinus.Parent=f;addCorner(dMinus,6)
	local dPlus=Instance.new("TextButton");dPlus.Size=UDim2.fromOffset(56,32);dPlus.Position=UDim2.new(1,-62,0,110);dPlus.BackgroundColor3=COLORS.Background;dPlus.Text="+ 10m";dPlus.TextColor3=COLORS.Text;dPlus.TextSize=11;dPlus.Font=Enum.Font.GothamBold;dPlus.Parent=f;addCorner(dPlus,6)

	-- Ô Nhập Tọa Độ Tùy Chỉnh X, Y, Z
	local customBox=Instance.new("TextBox");customBox.Size=UDim2.new(1,-24,0,32);customBox.Position=UDim2.new(0,12,0,150);customBox.BackgroundColor3=COLORS.Background;customBox.Text="";customBox.PlaceholderText="Hoặc nhập tọa độ dạng: X, Y, Z (VD: 100, 50, -200)";customBox.TextColor3=COLORS.Text;customBox.PlaceholderColor3=COLORS.Muted;customBox.TextSize=11;customBox.Font=Enum.Font.GothamMedium;customBox.ClearTextOnFocus=false;customBox.Parent=f;addCorner(customBox,6);addStroke(customBox,COLORS.Stroke,1)

	local function updateMapUI()
		tgt.Text = " " .. mapLocations[currentMapIndex].Name
		hLbl.Text = " Độ cao Y: " .. tostring(mapOffsetHeight) .. "m"
		dLbl.Text = " Khoảng cách Z: " .. tostring(mapOffsetDepth) .. "m"
	end

	bp.MouseButton1Click:Connect(function()
		currentMapIndex = currentMapIndex - 1
		if currentMapIndex < 1 then currentMapIndex = #mapLocations end
		updateMapUI()
	end)

	bn.MouseButton1Click:Connect(function()
		currentMapIndex = currentMapIndex + 1
		if currentMapIndex > #mapLocations then currentMapIndex = 1 end
		updateMapUI()
	end)

	hMinus.MouseButton1Click:Connect(function() mapOffsetHeight = math.clamp(mapOffsetHeight - 10, -100, 500); updateMapUI() end)
	hPlus.MouseButton1Click:Connect(function() mapOffsetHeight = math.clamp(mapOffsetHeight + 10, -100, 500); updateMapUI() end)
	dMinus.MouseButton1Click:Connect(function() mapOffsetDepth = math.clamp(mapOffsetDepth - 10, -200, 200); updateMapUI() end)
	dPlus.MouseButton1Click:Connect(function() mapOffsetDepth = math.clamp(mapOffsetDepth + 10, -200, 200); updateMapUI() end)

	btp.MouseButton1Click:Connect(function()
		local c = localPlayer.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		if not r then notify("Lỗi", "Nhân vật chưa sẵn sàng!") return end

		local targetPos
		if customBox.Text and customBox.Text ~= "" then
			local coords = {}
			for num in string.gmatch(customBox.Text, "[^,]+") do
				table.insert(coords, tonumber(num))
			end
			if #coords >= 3 then
				targetPos = Vector3.new(coords[1], coords[2], coords[3])
			else
				notify("Lỗi", "Định dạng tọa độ sai! Dùng X, Y, Z")
				return
			end
		else
			targetPos = mapLocations[currentMapIndex].Pos
		end

		local finalPos = targetPos + Vector3.new(0, mapOffsetHeight, mapOffsetDepth)
		r.CFrame = CFrame.new(finalPos)
		notify("Map Teleport", string.format("Đã TP tới: X:%.1f, Y:%.1f, Z:%.1f", finalPos.X, finalPos.Y, finalPos.Z))
	end)
end

local markedCFrame=nil
local clickTpConnection=nil

local function createMarkTeleportControl()
	local f=Instance.new("Frame");f.Size=UDim2.new(1,0,0,120);f.BackgroundColor3=COLORS.Panel;f.Parent=scrollContainer;addCorner(f,10);addStroke(f,COLORS.Stroke,1)
	local tl=Instance.new("TextLabel");tl.Size=UDim2.new(1,-24,0,26);tl.Position=UDim2.new(0,12,0,6);tl.BackgroundTransparency=1;tl.Text="Dịch Chuyển Đánh Dấu (Waypoint TP)";tl.TextColor3=COLORS.Text;tl.TextSize=14;tl.Font=Enum.Font.GothamSemibold;tl.TextXAlignment=Enum.TextXAlignment.Left;tl.Parent=f

	local statusLbl=Instance.new("TextLabel");statusLbl.Size=UDim2.new(1,-24,0,32);statusLbl.Position=UDim2.new(0,12,0,34);statusLbl.BackgroundColor3=COLORS.Background;statusLbl.Text=" Chưa có vị trí được đánh dấu";statusLbl.TextColor3=COLORS.Muted;statusLbl.TextSize=12;statusLbl.Font=Enum.Font.GothamMedium;statusLbl.TextXAlignment=Enum.TextXAlignment.Left;statusLbl.ClipsDescendants=true;statusLbl.Parent=f;addCorner(statusLbl,6)

	local bMark=Instance.new("TextButton");bMark.Size=UDim2.new(0.48,0,0,34);bMark.Position=UDim2.new(0,12,0,74);bMark.BackgroundColor3=COLORS.Accent;bMark.Text="Đánh Dấu Vị Trí";bMark.TextColor3=COLORS.Text;bMark.TextSize=12;bMark.Font=Enum.Font.GothamBold;bMark.Parent=f;addCorner(bMark,6)

	local bTP=Instance.new("TextButton");bTP.Size=UDim2.new(0.48,0,0,34);bTP.Position=UDim2.new(0.52,-2,0,74);bTP.BackgroundColor3=COLORS.On;bTP.Text="Dịch Chuyển Tới";bTP.TextColor3=COLORS.Text;bTP.TextSize=12;bTP.Font=Enum.Font.GothamBold;bTP.Parent=f;addCorner(bTP,6)

	bMark.MouseButton1Click:Connect(function()
		local c=localPlayer.Character
		local r=c and c:FindFirstChild("HumanoidRootPart")
		if r then
			markedCFrame=r.CFrame
			local pos=r.Position
			statusLbl.Text=string.format(" Đã lưu: X:%.1f, Y:%.1f, Z:%.1f", pos.X, pos.Y, pos.Z)
			statusLbl.TextColor3=COLORS.On
			notify("Waypoint","Đã đánh dấu vị trí hiện tại thành công!")
		else
			notify("Lỗi","Không tìm thấy nhân vật!")
		end
	end)

	bTP.MouseButton1Click:Connect(function()
		if not markedCFrame then
			notify("Lỗi","Bạn chưa đánh dấu vị trí nào!")
			return
		end
		local c=localPlayer.Character
		local r=c and c:FindFirstChild("HumanoidRootPart")
		if r then
			r.CFrame=markedCFrame
			notify("Waypoint","Đã dịch chuyển tới vị trí đánh dấu!")
		else
			notify("Lỗi","Không tìm thấy nhân vật!")
		end
	end)
end

local function setClickTP(e)
	if clickTpConnection then clickTpConnection:Disconnect(); clickTpConnection=nil end
	if e then
		state.ClickTP=true
		notify("Click TP","Đã bật! Chạm màn hình hoặc Click chuột để dịch chuyển.")
		clickTpConnection=UserInputService.InputBegan:Connect(function(input, g)
			if g then return end
			if (input.UserInputType==Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)) or input.UserInputType==Enum.UserInputType.Touch then
				local mouse=localPlayer:GetMouse()
				if mouse and mouse.Hit then
					local c=localPlayer.Character
					local r=c and c:FindFirstChild("HumanoidRootPart")
					if r then
						r.CFrame=CFrame.new(mouse.Hit.Position + Vector3.new(0,3,0))
					end
				end
			end
		end)
	else
		state.ClickTP=false
		notify("Click TP","Đã tắt Click TP")
	end
end

local function createCloneControl()
	local f=Instance.new("Frame");f.Size=UDim2.new(1,0,0,118);f.BackgroundColor3=COLORS.Panel;f.Parent=scrollContainer;addCorner(f,10);addStroke(f,COLORS.Stroke,1)
	local tl=Instance.new("TextLabel");tl.Size=UDim2.new(1,-24,0,26);tl.Position=UDim2.new(0,12,0,6);tl.BackgroundTransparency=1;tl.Text="Quản Lý Phân Thân (Clone Character)";tl.TextColor3=COLORS.Text;tl.TextSize=14;tl.Font=Enum.Font.GothamSemibold;tl.TextXAlignment=Enum.TextXAlignment.Left;tl.Parent=f

	local bSpawn=Instance.new("TextButton");bSpawn.Size=UDim2.new(0.48,0,0,34);bSpawn.Position=UDim2.new(0,12,0,34);bSpawn.BackgroundColor3=COLORS.Accent;bSpawn.Text="Tạo Phân Thân";bSpawn.TextColor3=COLORS.Text;bSpawn.TextSize=12;bSpawn.Font=Enum.Font.GothamBold;bSpawn.Parent=f;addCorner(bSpawn,6)
	local bClear=Instance.new("TextButton");bClear.Size=UDim2.new(0.48,0,0,34);bClear.Position=UDim2.new(0.52,-2,0,34);bClear.BackgroundColor3=Color3.fromRGB(220,70,70);bClear.Text="Xóa Phân Thân";bClear.TextColor3=COLORS.Text;bClear.TextSize=12;bClear.Font=Enum.Font.GothamBold;bClear.Parent=f;addCorner(bClear,6)

	local bFollow=Instance.new("TextButton");bFollow.Size=UDim2.new(1,-24,0,34);bFollow.Position=UDim2.new(0,12,0,74);bFollow.BackgroundColor3=COLORS.PanelHover;bFollow.Text="Bật / Tắt Phân Thân Đi Theo";bFollow.TextColor3=COLORS.Text;bFollow.TextSize=12;bFollow.Font=Enum.Font.GothamBold;bFollow.Parent=f;addCorner(bFollow,6);addStroke(bFollow,COLORS.Stroke,1)

	bSpawn.MouseButton1Click:Connect(function() spawnClone() end)
	bClear.MouseButton1Click:Connect(function() clearClones() end)
	bFollow.MouseButton1Click:Connect(function()
		local newState = not state.CloneFollow
		setCloneFollow(newState)
		bFollow.BackgroundColor3 = newState and COLORS.On or COLORS.PanelHover
	end)
end

local function createTeleportControl()local f=Instance.new("Frame");f.Size=UDim2.new(1,0,0,82);f.BackgroundColor3=COLORS.Panel;f.Parent=scrollContainer;addCorner(f,10);addStroke(f,COLORS.Stroke,1);local tl=Instance.new("TextLabel");tl.Size=UDim2.new(1,-24,0,28);tl.Position=UDim2.new(0,12,0,6);tl.BackgroundTransparency=1;tl.Text="Dịch Chuyển Đến Người Chơi";tl.TextColor3=COLORS.Text;tl.TextSize=14;tl.Font=Enum.Font.GothamSemibold;tl.TextXAlignment=Enum.TextXAlignment.Left;tl.Parent=f;local tgt=Instance.new("TextLabel");tgt.Size=UDim2.new(1,-140,0,32);tgt.Position=UDim2.new(0,12,0,38);tgt.BackgroundColor3=COLORS.Background;tgt.Text=" Đang tải...";tgt.TextColor3=COLORS.Muted;tgt.TextSize=12;tgt.Font=Enum.Font.GothamMedium;tgt.TextXAlignment=Enum.TextXAlignment.Left;tgt.ClipsDescendants=true;tgt.Parent=f;addCorner(tgt,6);local bp=Instance.new("TextButton");bp.Size=UDim2.fromOffset(28,32);bp.Position=UDim2.new(1,-122,0,38);bp.BackgroundColor3=COLORS.Background;bp.Text="◀";bp.TextColor3=COLORS.Text;bp.TextSize=13;bp.Font=Enum.Font.GothamBold;bp.Parent=f;addCorner(bp,6);local bn=Instance.new("TextButton");bn.Size=UDim2.fromOffset(28,32);bn.Position=UDim2.new(1,-90,0,38);bn.BackgroundColor3=COLORS.Background;bn.Text="▶";bn.TextColor3=COLORS.Text;bn.TextSize=13;bn.Font=Enum.Font.GothamBold;bn.Parent=f;addCorner(bn,6);local btp=Instance.new("TextButton");btp.Size=UDim2.fromOffset(52,32);btp.Position=UDim2.new(1,-58,0,38);btp.BackgroundColor3=COLORS.Accent;btp.Text="TP";btp.TextColor3=COLORS.Text;btp.TextSize=13;btp.Font=Enum.Font.GothamBold;btp.Parent=f;addCorner(btp,6);local idx=1;local function getValid()local l={}for _,p in ipairs(Players:GetPlayers())do if p~=localPlayer then table.insert(l,p)end end;return l end;local function upd()local v=getValid();if #v==0 then tgt.Text=" Không có ai trong SV";tgt.TextColor3=COLORS.Muted;return nil end;if idx>#v then idx=1 elseif idx<1 then idx=#v end;local c=v[idx];if c then tgt.Text=" "..c.DisplayName;tgt.TextColor3=COLORS.Text end;return c end;bp.MouseButton1Click:Connect(function()idx-=1;upd()end);bn.MouseButton1Click:Connect(function()idx+=1;upd()end);btp.MouseButton1Click:Connect(function()local t=upd();if t then teleportToPlayer(t)end end);Players.PlayerAdded:Connect(upd);Players.PlayerRemoving:Connect(upd);task.defer(upd)end
local function createSpectateControl()local f=Instance.new("Frame");f.Size=UDim2.new(1,0,0,82);f.BackgroundColor3=COLORS.Panel;f.Parent=scrollContainer;addCorner(f,10);addStroke(f,COLORS.Stroke,1);local tl=Instance.new("TextLabel");tl.Size=UDim2.new(1,-24,0,28);tl.Position=UDim2.new(0,12,0,6);tl.BackgroundTransparency=1;tl.Text="Xem Góc Nhìn (Spectate)";tl.TextColor3=COLORS.Text;tl.TextSize=14;tl.Font=Enum.Font.GothamSemibold;tl.TextXAlignment=Enum.TextXAlignment.Left;tl.Parent=f;local sl=Instance.new("TextLabel");sl.Size=UDim2.new(1,-170,0,32);sl.Position=UDim2.new(0,12,0,38);sl.BackgroundColor3=COLORS.Background;sl.Text=" Đang xem: Bản thân";sl.TextColor3=COLORS.Muted;sl.TextSize=12;sl.Font=Enum.Font.GothamMedium;sl.TextXAlignment=Enum.TextXAlignment.Left;sl.ClipsDescendants=true;sl.Parent=f;addCorner(sl,6);local bp=Instance.new("TextButton");bp.Size=UDim2.fromOffset(28,32);bp.Position=UDim2.new(1,-152,0,38);bp.BackgroundColor3=COLORS.Background;bp.Text="◀";bp.TextColor3=COLORS.Text;bp.TextSize=13;bp.Font=Enum.Font.GothamBold;bp.Parent=f;addCorner(bp,6);local bn=Instance.new("TextButton");bn.Size=UDim2.fromOffset(28,32);bn.Position=UDim2.new(1,-120,0,38);bn.BackgroundColor3=COLORS.Background;bn.Text="▶";bn.TextColor3=COLORS.Text;bn.TextSize=13;bp.Font=Enum.Font.GothamBold;bp.Parent=f;addCorner(bn,6);local br=Instance.new("TextButton");br.Size=UDim2.fromOffset(82,32);br.Position=UDim2.new(1,-88,0,38);br.BackgroundColor3=Color3.fromRGB(180,50,50);br.Text="Về mình";br.TextColor3=COLORS.Text;br.TextSize=12;br.Font=Enum.Font.GothamBold;br.Parent=f;addCorner(br,6);local sIdx,isSpec=1,false;local function getValid()local l={}for _,p in ipairs(Players:GetPlayers())do if p~=localPlayer then table.insert(l,p)end end;return l end;local function updSpec(s)local v=getValid();local cam=workspace.CurrentCamera;if #v==0 then sl.Text=" Không có ai trong SV";sl.TextColor3=COLORS.Muted;if localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid") and cam then cam.CameraSubject=localPlayer.Character.Humanoid end;isSpec=false;return end;sIdx+=s;if sIdx>#v then sIdx=1 end;if sIdx<1 then sIdx=#v end;local t=v[sIdx];if t and t.Character and t.Character:FindFirstChild("Humanoid") and cam then cam.CameraSubject=t.Character.Humanoid;sl.Text=" Đang xem: "..t.DisplayName;sl.TextColor3=COLORS.On;isSpec=true end end;local function resetSpec()local cam=workspace.CurrentCamera;if localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid") and cam then cam.CameraSubject=localPlayer.Character.Humanoid end;sl.Text=" Đang xem: Bản thân";sl.TextColor3=COLORS.Muted;isSpec=false end;bp.MouseButton1Click:Connect(function()updSpec(-1)end);bn.MouseButton1Click:Connect(function()updSpec(1)end);br.MouseButton1Click:Connect(function()resetSpec()end);RunService.RenderStepped:Connect(function()if isSpec then local cam=workspace.CurrentCamera;if cam and cam.CameraSubject then local sub=cam.CameraSubject;if sub~=localPlayer.Character:FindFirstChild("Humanoid") then local p=sub.Parent;if not p or not p:FindFirstChild("Humanoid") or p.Humanoid.Health<=0 then resetSpec()end end end end end)end

local function createMorphControl()
	local f=Instance.new("Frame");f.Size=UDim2.new(1,0,0,82);f.BackgroundColor3=COLORS.Panel;f.Parent=scrollContainer;addCorner(f,10);addStroke(f,COLORS.Stroke,1)
	local tl=Instance.new("TextLabel");tl.Size=UDim2.new(1,-24,0,28);tl.Position=UDim2.new(0,12,0,6);tl.BackgroundTransparency=1;tl.Text="Biến Thành Người Chơi (Morph)";tl.TextColor3=COLORS.Text;tl.TextSize=14;tl.Font=Enum.Font.GothamSemibold;tl.TextXAlignment=Enum.TextXAlignment.Left;tl.Parent=f
	local tgt=Instance.new("TextLabel");tgt.Size=UDim2.new(1,-175,0,32);tgt.Position=UDim2.new(0,12,0,38);tgt.BackgroundColor3=COLORS.Background;tgt.Text=" Đang tải...";tgt.TextColor3=COLORS.Muted;tgt.TextSize=12;tgt.Font=Enum.Font.GothamMedium;tgt.TextXAlignment=Enum.TextXAlignment.Left;tgt.ClipsDescendants=true;tgt.Parent=f;addCorner(tgt,6)
	local bp=Instance.new("TextButton");bp.Size=UDim2.fromOffset(28,32);bp.Position=UDim2.new(1,-158,0,38);bp.BackgroundColor3=COLORS.Background;bp.Text="◀";bp.TextColor3=COLORS.Text;bp.TextSize=13;bp.Font=Enum.Font.GothamBold;bp.Parent=f;addCorner(bp,6)
	local bn=Instance.new("TextButton");bn.Size=UDim2.fromOffset(28,32);bn.Position=UDim2.new(1,-126,0,38);bn.BackgroundColor3=COLORS.Background;bn.Text="▶";bn.TextColor3=COLORS.Text;bn.TextSize=13;bn.Font=Enum.Font.GothamBold;bn.Parent=f;addCorner(bn,6)
	local bm=Instance.new("TextButton");bm.Size=UDim2.fromOffset(42,32);bm.Position=UDim2.new(1,-94,0,38);bm.BackgroundColor3=COLORS.Accent;bm.Text="Morph";bm.TextColor3=COLORS.Text;bm.TextSize=11;bm.Font=Enum.Font.GothamBold;bm.Parent=f;addCorner(bm,6)
	local br=Instance.new("TextButton");br.Size=UDim2.fromOffset(46,32);br.Position=UDim2.new(1,-48,0,38);br.BackgroundColor3=Color3.fromRGB(180,50,50);br.Text="Reset";br.TextColor3=COLORS.Text;br.TextSize=11;br.Font=Enum.Font.GothamBold;br.Parent=f;addCorner(br,6)

	local mIdx=1
	local function getValid()
		local l={}
		for _,p in ipairs(Players:GetPlayers()) do
			if p~=localPlayer then table.insert(l,p) end
		end
		return l
	end
	local function updMorph()
		local v=getValid()
		if #v==0 then
			tgt.Text=" Không có ai trong SV"
			tgt.TextColor3=COLORS.Muted
			return nil
		end
		if mIdx>#v then mIdx=1 elseif mIdx<1 then mIdx=#v end
		local c=v[mIdx]
		if c then
			tgt.Text=" "..c.DisplayName
			tgt.TextColor3=COLORS.Text
		end
		return c
	end

	bp.MouseButton1Click:Connect(function() mIdx-=1; updMorph() end)
	bn.MouseButton1Click:Connect(function() mIdx+=1; updMorph() end)
	bm.MouseButton1Click:Connect(function()
		local t=updMorph()
		if t then morphToPlayer(t) end
	end)
	br.MouseButton1Click:Connect(function() resetMorph() end)
	Players.PlayerAdded:Connect(updMorph)
	Players.PlayerRemoving:Connect(updMorph)
	task.defer(updMorph)
end

-- KHỞI TẠO CÁC MỤC GIAO DIỆN CỦA HUB (BAO GỒM HACK VỪA THÔI FLY)
createToggle("Hack Vừa Thôi (Fly Mobile UI)", "HackVuaThoi", setHackVuaThoi)
createToggle("Tối Ưu Hoá Đồ Hoạ (Fix Lag)", "FixLag", setFixLag)
createToggle("ESP Người Chơi (X-Ray Player)", "ESP", setESP)
createToggle("ESP Quái Vật (Monster ESP)", "MonsterESP", setMonsterESP)
createToggle("Nhảy Cao (Jump Boost)", "JumpBoost", applyClientMovement)
createToggle("Nhảy Vô Hạn (Infinite Jump)", "InfiniteJump", setInfiniteJump)
createToggle("Bay Nhân Vật (Character Fly)", "Fly", setFly)
createToggle("Xuyên Tường (Noclip)", "Noclip", setNoclip)
createToggle("Tàng Hình (Invisibility)", "Invisibility", setInvisibility)
createToggle("Sáng Đêm (Fullbright)", "Fullbright", setFullbright)
createToggle("Tự Động Tìm & Di Chuyển Tới Quái", "AutoFarm", setAutoFarm)
createToggle("Buff Máu Nhân Vật (10.000 HP)", "BuffHealth", setBuffHealth)
createToggle("Chế Độ Bất Tử (God Mode)", "GodMode", setGodMode)
createToggle("Bay Tự Do Camera (Flycam)", "Flycam", setFlycam)
createToggle("Click Chuột Dịch Chuyển (Click TP)", "ClickTP", setClickTP)

createGamePassControl()
createScaleControl()
createSpeedControl()
createGameSpeedControl()
createMapTeleportControl()
createMarkTeleportControl()
createCloneControl()
createTeleportControl()
createSpectateControl()
createMorphControl()

notify("Donchoigame Hub", "Khởi chạy thành công Hub tích hợp Hack Vừa Thôi Mobile!")
