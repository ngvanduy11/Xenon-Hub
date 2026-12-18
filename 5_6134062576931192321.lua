-- Serennity Hub | Fishing Master (decrypted source, strings inlined)
-- Standalone: no loader, no key, no server calls.
local _FMScript = function(...)
local _="3fdafa6d16f5";
do
local rs=game:GetService("ReplicatedStorage")
local pid=tonumber(game.PlaceId) or 0
local gid=tonumber(game.GameId) or 0
local isFishingMaster=(gid==10039889230)
or (gid==10708913337)
or (pid==99925503388128)
or (pid==113290951185459)
or (rs:FindFirstChild("Stardust")~=nil)
if not isFishingMaster then
print("[Serennity Hub] Map mismatch (PlaceId=" .. tostring(game.PlaceId) .. ", GameId=" .. tostring(game.GameId) .. "). Fishing Master script aborted.")
return
end
end
if _G._SERENNITY_FISH_LOADING and (os.clock() - (tonumber(_G._SERENNITY_FISH_LOAD_CLOCK) or 0) < 4.5) then
return
end
_G._SERENNITY_FISH_LOADING=true
_G._SERENNITY_FISH_LOAD_CLOCK=os.clock()
if _G.KvkAutoFishCleanup then
pcall(_G.KvkAutoFishCleanup)
end
if type(_G._KvkActiveConnections)=="table" then
for _,c in ipairs(_G._KvkActiveConnections) do
pcall(function()
if c and c.Connected then
c:Disconnect()
end
end)
end
table.clear(_G._KvkActiveConnections)
end
pcall(function()
if typeof(getconnections)=="function" then
for _,conn in ipairs(getconnections(game:GetService("RunService").Heartbeat)) do
local fn=conn.Function
if fn and (typeof(islclosure)~="function" or islclosure(fn)) and debug and debug.getinfo then
local info=debug.getinfo(fn)
if info and info.linedefined and info.linedefined > 9500 then
pcall(function()
conn:Disconnect()
end)
end
end
end
end
end)
_G.AutoFishConfig={
Enabled=false,
AutoEquipRod=true,
AutoBuyBestRod=false,
AutoEquipBestRod=false,
AutoEquipBestSkills=false,
AutoUpgradeStats=false,
SelectedStats={
skill=true,
handAndEnergy=true,
defense=false,
support=false,
},
AutoCast=true,
AutoFirstPull=true,
AutoReelClick=true,
AutoQTE=true,
AutoSkill=true,
AutoConfirmLoot=true,
AutoIslandQuest=false,
AutoDailyQuest=false,
AutoRodQuest=false,
AutoWorldBoss=false,
AutoSuperBoss=false,
AutoSummonSuperBoss=false,
AutoRaidDungeon=false,
AutoFarmRaidTicket=false,
_moveCancelEpoch=0,
SelectedRodQuest="crimson_bead_rod",
SelectedRodQuests={
crimson_bead_rod=true,
bamboo_rod=true,
heaven_piercer_turtle_rod=true,
zen_staff_rod=true,
dread_fish_rod=true,
godslayer_rod_v1=true,
diamond_dragon_rod=true,
golden_beast_rod=true,
godslayer_rod_v2=true,
},
AutoMoveToQuestIsland=true,
AutoLock=false,
AutoUnlockUnselected=false,
AutoSellWhenFull=false,
AutoRollSkillBook=false,
AutoRollUnit=false,
AutoRollAura=false,
AutoClaimRewards=false,
AutoRedeemCodes=false,
BoostFPS=true,
AntiAFK=true,
MaxSafeTension=90,
MinHpPctToFish=25,
MinEnergyPctToFish=20,
MoveSpeed=36,
MenuKeybind="RightControl",
AutoFishKeybind="F",
SelectedVehicle="truck",
SmartVehicleFallback=true,
KeepRarities={
Common=false,
Uncommon=false,
Rare=false,
Epic=true,
Legendary=true,
Mythical=true,
Divine=true,
Huge=true,
},
}
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local CollectionService=game:GetService("CollectionService")
local TweenService=game:GetService("TweenService")
local UserInputService=game:GetService("UserInputService")
local MarketplaceService=game:GetService("MarketplaceService")
local HttpService=game:GetService("HttpService")
local LocalPlayer=Players.LocalPlayer
local PlayerGui=LocalPlayer:WaitForChild("PlayerGui")
local ClientDeviceType="PC"
local ClientExecutorName="Unknown"
local IsMobileDevice=false
do
pcall(function()
if typeof(identifyexecutor)=="function" then
ClientExecutorName=tostring((identifyexecutor()))
elseif typeof(getexecutorname)=="function" then
ClientExecutorName=tostring((getexecutorname()))
end
end)
local lowExec=string.lower(ClientExecutorName or "")
local isMobileExec=(string.find(lowExec,"delta",1,true)~=nil)
or (string.find(lowExec,"codex",1,true)~=nil)
or (string.find(lowExec,"arceus",1,true)~=nil)
or (string.find(lowExec,"vega",1,true)~=nil)
or (string.find(lowExec,"appleware",1,true)~=nil)
or (string.find(lowExec,"hydrogen",1,true)~=nil)
or (string.find(lowExec,"cryptic",1,true)~=nil)
or (string.find(lowExec,"android",1,true)~=nil)
or (string.find(lowExec,"ios",1,true)~=nil)
local hasTouchGui=(PlayerGui:FindFirstChild("TouchGui")~=nil)
local sensorMobile=UserInputService.TouchEnabled and (not UserInputService.MouseEnabled or UserInputService.GyroscopeEnabled or UserInputService.AccelerometerEnabled)
IsMobileDevice=hasTouchGui or isMobileExec or sensorMobile
ClientDeviceType=IsMobileDevice and "Mobile" or "PC"
_G.AutoFishConfig._deviceType=ClientDeviceType
_G.AutoFishConfig._executorName=ClientExecutorName
_G.AutoFishConfig._isMobileDevice=IsMobileDevice
end
for _,gui in ipairs(PlayerGui:GetChildren()) do
if gui.Name=="KvkAutoFishGui" or gui.Name=="SerennityHubGui" or gui.Name=="SerennityKeyGui" or (gui:IsA("ScreenGui") and gui.DisplayOrder==2147483647) then
pcall(function()
gui:Destroy()
end)
end
end
local CurrentMapName="[UDP2] Fishing Master"
task.spawn(function()
local ok,info=pcall(function()
return MarketplaceService:GetProductInfo(game.PlaceId)
end)
if ok and info and type(info.Name)=="string" and #info.Name > 0 then
CurrentMapName=info.Name
end
end)
local Stardust=require(ReplicatedStorage:WaitForChild("Stardust"))
local Client=Stardust.Client
local FishingController=Client.GetController("FishingController")
local RodController=Client.GetController("RodController")
local KeybindsController=Client.GetController("KeybindsController")
local LootController=Client.GetController("LootController")
local SellController=Client.GetController("SellController")
local PlayerDataV2Controller=Client.GetController("PlayerDataV2Controller")
local QuestController=Client.GetController("QuestController")
local IslandMarkerController=Client.GetController("IslandMarkerController")
local SwimmingController=Client.GetController("Swimming")
local FishingRodShopController=Client.GetController("FishingRodShopController")
local EquipmentsController=Client.GetController("EquipmentsController")
local UnitController=nil
pcall(function()
UnitController=Client.GetController("UnitController")
end)
local UIController=nil
pcall(function()
UIController=Client.GetController("UIController")
end)
local FishingPackets=require(ReplicatedStorage.Data.Packets.FishingPackets)
local FishingConfig=require(ReplicatedStorage.Data.Config.FishingConfig)
local EntitlementConfig=require(ReplicatedStorage.Data.Config.EntitlementConfig)
local SellConfig=require(ReplicatedStorage.Data.Config.SellConfig)
local SellEnums=require(ReplicatedStorage.Data.Enums.SellEnums)
local QuestConfig=require(ReplicatedStorage.Data.Config.QuestConfig)
local RodShopConfig=require(ReplicatedStorage.Data.Config.RodShopConfig)
local questRules=require(ReplicatedStorage.Shared.Lib.questRules)
local _R={}
do
pcall(function() _R.HeldToolController=Client.GetController("HeldToolController") end)
pcall(function() _R.FastTravelController=Client.GetController("FastTravelController") end)
pcall(function() _R.TutorialController=Client.GetController("TutorialController") end)
pcall(function() _R.StatController=Client.GetController("StatController") end)
pcall(function() _R.SkillGachaController=Client.GetController("SkillGachaController") end)
pcall(function()
local FaultCtrl=Client.GetController("FishingFaultController")
if FaultCtrl then
FaultCtrl.Report=function() end
FaultCtrl.ReportStuck=function() end
end
end)
pcall(function() _R.ProgressionConfig=require(ReplicatedStorage.Data.Config.ProgressionConfig) end)
pcall(function() _R.FastTravelPackets=require(ReplicatedStorage.Data.Packets.FastTravelPackets) end)
pcall(function() _R.StatPointPackets=require(ReplicatedStorage.Data.Packets.StatPointPackets) end)
pcall(function() _R.TutorialPackets=require(ReplicatedStorage.Data.Packets.TutorialPackets) end)
pcall(function() _R.VitalsPackets=require(ReplicatedStorage.Data.Packets.VitalsPackets) end)
pcall(function() _R.CodeRedeemPackets=require(ReplicatedStorage.Data.Packets.CodeRedeemPackets) end)
pcall(function() _R.playerLevel=require(ReplicatedStorage.Shared.Lib.playerLevel) end)
pcall(function() _R.rodLock=require(ReplicatedStorage.Shared.Lib.rodLock) end)
pcall(function() _R.gameDay=require(ReplicatedStorage.Shared.Lib.gameDay) end)
pcall(function() _R.statPointRules=require(ReplicatedStorage.Shared.Lib.statPointRules) end)
pcall(function() _R.playerVitals=require(ReplicatedStorage.Shared.Lib.playerVitals) end)
pcall(function() _R.fishingCastRules=require(ReplicatedStorage.Shared.Lib.fishingCastRules) end)
pcall(function() _R.skillRequirements=require(ReplicatedStorage.Shared.Lib.skillRequirements) end)
end
local getRequiredExp_Level=require(ReplicatedStorage.Shared.Lib.getRequiredExp_Level)
local skillBookAvailability=require(ReplicatedStorage.Utils.skillBookAvailability)
local Catalog=require(ReplicatedStorage.Data.Catalog)
local Promise=require(ReplicatedStorage.Packages.Promise)
local skillCastBlocked=require(ReplicatedStorage.Utils.skillCastBlocked)
local Connections={}
_G._KvkActiveConnections=Connections
if _R.VitalsPackets and _R.VitalsPackets.PlayerVitals and _R.VitalsPackets.PlayerVitals.OnClientEvent then
table.insert(Connections,_R.VitalsPackets.PlayerVitals.OnClientEvent:Connect(function(hp,maxHp,energy,maxEnergy)
_R.PlayerHpNow=tonumber(hp)
_R.PlayerMaxHpNow=tonumber(maxHp)
_R.PlayerEnergyNow=tonumber(energy)
_R.PlayerMaxEnergyNow=tonumber(maxEnergy)
end))
end
_R.RecoveringHpLatch=false
_R.RecoveringEnergyLatch=false
_R.LastRecoveryCancelClock=0
_R.LastEffectiveReelHp=nil
_R.LastEffectiveReelClock=0
local function parseVitalsBarCountText(barFrameName: string): (number?,number?)
local hud=PlayerGui and PlayerGui:FindFirstChild("HUD")
local bar=hud and hud:FindFirstChild(barFrameName)
local countLbl=bar and bar:FindFirstChild("Count")
if countLbl and countLbl:IsA("TextLabel") then
local clean=string.gsub(countLbl.Text or "","[,%s]","")
local curStr,maxStr=string.match(clean,"([%d%.]+)/([%d%.]+)")
local curN,maxN=tonumber(curStr),tonumber(maxStr)
if curN and maxN and maxN > 0 then
return curN,maxN
end
end
return nil,nil
end
function _R.getLivePlayerVitals(): (number,number,number,number,number,number)
local hp=tonumber(_R.PlayerHpNow)
local maxHp=tonumber(_R.PlayerMaxHpNow)
if not hp or not maxHp or maxHp<=0 then
local hCur,hMax=parseVitalsBarCountText("HP")
if hCur and hMax and hMax > 0 then
hp,maxHp=hCur,hMax
_R.PlayerHpNow=hp
_R.PlayerMaxHpNow=maxHp
end
end
local energy=tonumber(_R.PlayerEnergyNow)
local maxEnergy=tonumber(_R.PlayerMaxEnergyNow)
if not energy or not maxEnergy or maxEnergy<=0 then
local eCur,eMax=parseVitalsBarCountText("Energy")
if eCur and eMax and eMax > 0 then
energy,maxEnergy=eCur,eMax
_R.PlayerEnergyNow=energy
_R.PlayerMaxEnergyNow=maxEnergy
end
end
local safeHp=hp or 0
local safeMaxHp=maxHp or 0
local hpPct=(safeMaxHp > 0) and math.clamp((safeHp / safeMaxHp) * 100,0,100) or 100
local safeEn=energy or 0
local safeMaxEn=maxEnergy or 0
local energyPct=(safeMaxEn > 0) and math.clamp((safeEn / safeMaxEn) * 100,0,100) or 100
return safeHp,safeMaxHp,hpPct,safeEn,safeMaxEn,energyPct
end
function _R.updateVitalsRecoveryLatches(): (boolean,string?,number,number,boolean,boolean)
local cfg=_G.AutoFishConfig
local minHp=math.clamp(tonumber(cfg and cfg.MinHpPctToFish) or 0,0,100)
local minEn=math.clamp(tonumber(cfg and cfg.MinEnergyPctToFish) or 0,0,100)
local _,maxHp,hpPct,_,maxEn,energyPct=_R.getLivePlayerVitals()
if minHp<=0 or maxHp<=0 then
_R.RecoveringHpLatch=false
else
local fullHpTarget=math.max(99.5,math.min(99.9,minHp + 0.4))
if _R.RecoveringHpLatch then
if hpPct>=fullHpTarget then
_R.RecoveringHpLatch=false
end
elseif hpPct<=minHp and hpPct < fullHpTarget then
_R.RecoveringHpLatch=true
end
end
if minEn<=0 or maxEn<=0 then
_R.RecoveringEnergyLatch=false
else
local fullEnTarget=math.max(99.5,math.min(99.9,minEn + 0.4))
if _R.RecoveringEnergyLatch then
if energyPct>=fullEnTarget then
_R.RecoveringEnergyLatch=false
end
elseif energyPct<=minEn and energyPct < fullEnTarget then
_R.RecoveringEnergyLatch=true
end
end
local isRec=(_R.RecoveringHpLatch==true) or (_R.RecoveringEnergyLatch==true)
local statusMsg=nil
if _R.RecoveringHpLatch and _R.RecoveringEnergyLatch then
statusMsg=string.format("Recovering HP (%d%%) & Energy (%d%%) -> 100%%...",math.floor(hpPct + 0.5),math.floor(energyPct + 0.5))
elseif _R.RecoveringHpLatch then
statusMsg=string.format("Recovering HP (%d%% -> 100%%)...",math.floor(hpPct + 0.5))
elseif _R.RecoveringEnergyLatch then
statusMsg=string.format("Recovering Energy (%d%% -> 100%%)...",math.floor(energyPct + 0.5))
end
return isRec,statusMsg,hpPct,energyPct,_R.RecoveringHpLatch==true,_R.RecoveringEnergyLatch==true
end
local ScriptCleanedUp=false
local CurrentTension=0
local PendingQTE=false
local IsSelling=false
local IsDoingQuest=false
local IsSyncingLocks=false
local IsSyncingRodSkills=false
local IsBindingKey=false
local LastClickTime=0
local LastCastHoldTime=0
local LastSkillTime=0
local LastBagCheckTime=0
local LastFishCatchClock=0
local LastQuestStepTime=0
local LastRodSkillCheckTime=0
local FirstPullFired=false
local HoldingCast=false
local StatusTextOverride=nil
local AutoFishToggleAPI=nil
local AutoCastToggleAPI=nil
local AutoMiniGameToggleAPI=nil
local AutoSkillToggleAPI=nil
local MinHpSliderAPI=nil
local MinEnergySliderAPI=nil
local AutoBuyBestRodToggleAPI=nil
local AutoEquipBestRodToggleAPI=nil
local AutoEquipBestSkillsToggleAPI=nil
local AutoLockToggleAPI=nil
local AutoIslandQuestToggleAPI=nil
local AutoRodQuestToggleAPI=nil
local RodQuestDropdownAPI=nil
local AutoSellToggleAPI=nil
local LockRaritiesDropdownAPI=nil
local KeybindPickerAPI=nil
local AutoFishKeybindPickerAPI=nil
local StatusHeaderLabel=nil
local StatusBodyLabel=nil
local QuestHeaderLabel=nil
local QuestBodyLabel=nil
local RodQuestHeaderLabel=nil
local RodQuestBodyLabel=nil
local RodHeaderLabel=nil
local RodBodyLabel=nil
local SkillHeaderLabel=nil
local SkillBodyLabel=nil
local IslandQuestOrder={
{
questId="island_starter_easy",
name="Starter Island: Easy (Lv.1+)",
targetIsland="island_starter",
farmIsland="island_starter",
npcId="npc_main_island_1",
npcFallbackPos=Vector3.new(-94.5,13.1,407.6),
reqLevel=1,
nextLevel=100,
entryRod="wooden_rod",
entryRodPrice=0,
entryRodIsShop=true,
},
{
questId="island_jungle_easy",
name="Jungle Island: Easy (Lv.100+)",
targetIsland="island_jungle",
farmIsland="island_jungle",
npcId="npc_main_island_2",
npcFallbackPos=Vector3.new(-1321.2,12.9,-84.8),
reqLevel=100,
nextLevel=250,
entryRod="golden_rod",
entryRodPrice=2200000,
entryRodIsShop=true,
},
{
questId="island_desert_easy",
name="Desert Island: Easy (Lv.250+)",
targetIsland="island_desert",
farmIsland="island_desert",
npcId="npc_main_island_3",
npcFallbackPos=Vector3.new(40.3,10.6,-1088.4),
reqLevel=250,
nextLevel=400,
entryRod="golden_steel_rod",
entryRodPrice=11000000,
entryRodIsShop=true,
},
{
questId="island_snow_easy",
name="Snow Island: Easy (Lv.400+)",
targetIsland="island_snow",
farmIsland="island_snow",
npcId="npc_main_island_4",
npcFallbackPos=Vector3.new(1309.4,12.5,-80.3),
reqLevel=400,
nextLevel=550,
entryRod="taoist_rod",
entryRodPrice=46000000,
entryRodIsShop=true,
},
{
questId="island_volcano_easy",
name="Volcanic Island: Easy (Lv.550+)",
targetIsland="island_volcano",
farmIsland="island_volcano",
npcId="npc_main_island_5",
npcFallbackPos=Vector3.new(1956.2,11.6,1338.4),
reqLevel=550,
nextLevel=700,
entryRod="crimson_bead_rod",
entryRodPrice=150000000,
entryRodIsShop=false,
},
{
questId="island_fossil_easy",
name="Fossil Island: Easy (Lv.700+)",
targetIsland="island_fossil",
farmIsland="island_fossil",
npcId="npc_main_island_6",
npcFallbackPos=Vector3.new(-768.8,9.8,2673.6),
reqLevel=700,
nextLevel=850,
entryRod="heaven_piercer_turtle_rod",
entryRodPrice=520000000,
entryRodIsShop=false,
},
{
questId="island_lotus_easy",
name="Lotus Island: Easy (Lv.850+)",
targetIsland="island_lotus",
farmIsland="island_lotus",
npcId="npc_main_island_7",
npcFallbackPos=Vector3.new(1170.3,11.4,2931.4),
reqLevel=850,
nextLevel=1000,
entryRod="godslayer_rod_v1",
entryRodPrice=1500000000,
entryRodIsShop=false,
},
}
local IslandQuestById={}
for _,entry in ipairs(IslandQuestOrder) do
IslandQuestById[entry.questId]=entry
end
local RodQuestOrder={
{
questId="crimson_bead_rod",
rodId="crimson_bead_rod",
shortName="Crimson Bead (Lv.550)",
name="Crimson Bead Rod",
dmg=1013,
reqLevel=550,
reqIsland="island_snow",
reqIslandLabel="Snow Island (Lv.400) / Lv.550",
reqRod="legacy_rod",
reqRodIsShop=true,
reqRodShopPrice=85000000,
reqRodShopIsland="island_snow",
forceEquipRod="legacy_rod",
acceptIsland="island_volcano",
npcId="npc_crimson_bead_rod",
npcFallbackPos=Vector3.new(1903.1,40.8,1184.9),
farmIsland="island_snow",
},
{
questId="bamboo_rod",
rodId="bamboo_rod",
shortName="Bamboo Rod (Lv.625)",
name="Bamboo Rod",
dmg=1252,
reqLevel=625,
reqIsland="island_volcano",
reqIslandLabel="Volcanic Island (Lv.550) / Lv.625",
reqRod="crimson_bead_rod",
acceptIsland="island_volcano",
npcId="npc_bamboo_rod",
npcFallbackPos=Vector3.new(2136.6,42.5,1207.7),
farmIsland="island_jungle",
},
{
questId="heaven_piercer_turtle_rod",
rodId="heaven_piercer_turtle_rod",
shortName="Heaven Turtle (Lv.700)",
name="Heaven Piercer Turtle Rod",
dmg=1557,
reqLevel=700,
reqIsland="island_fossil",
reqIslandLabel="Fossil Island (Lv.700)",
reqRod="bamboo_rod",
forceEquipRod="bamboo_rod",
acceptIsland="island_fossil",
npcId="npc_ha_dieu_de_fossil",
npcFallbackPos=Vector3.new(-701.9,22.0,2403.8),
farmIsland="island_volcano",
},
{
questId="zen_staff_rod",
rodId="zen_staff_rod",
shortName="Zen Staff (Lv.775)",
name="Zen Staff Rod",
dmg=1937,
reqLevel=775,
reqIsland="island_fossil",
reqIslandLabel="Fossil Island (Lv.700) / Lv.775",
reqBook="taiji_hooking_art_v2",
forceEquipSkill="taiji_hooking_art_v2",
acceptIsland="island_fossil",
npcId="npc_fei_tian_fossil",
npcFallbackPos=Vector3.new(-881.9,26.8,2471.9),
farmIsland="island_fossil",
},
{
questId="dread_fish_rod",
rodId="dread_fish_rod",
shortName="Dread Fish (Lv.805)",
name="Dread Fish Rod",
dmg=2303,
reqLevel=805,
reqIsland="island_fossil",
reqIslandLabel="Fossil Island (Lv.700) / Lv.805",
acceptIsland="island_fossil",
npcId="npc_dread_fish_rod",
npcFallbackPos=Vector3.new(-824.2,48.2,2415.2),
farmIsland="island_fossil",
},
{
questId="godslayer_rod_v1",
rodId="godslayer_rod_v1",
shortName="Godslayer V1 (Lv.850)",
name="Godslayer Rod V1",
dmg=2424,
reqLevel=850,
reqIsland="island_lotus",
reqIslandLabel="Lotus Island (Lv.850)",
reqAnyRod={ "zen_staff_rod","dread_fish_rod" },
reqUnit="chu_xin",
acceptIsland="island_lotus",
npcId="npc_chu_xin_rod",
npcFallbackPos=Vector3.new(1202.7,21.7,2761.2),
farmIsland="island_fossil",
},
{
questId="diamond_dragon_rod",
rodId="diamond_dragon_rod",
shortName="Diamond Dragon (Lv.875)",
name="Diamond Dragon Rod",
dmg=2612,
reqLevel=875,
reqIsland="island_lotus",
reqIslandLabel="Lotus Island (Lv.850) / Lv.875",
reqQuestDone={ "godslayer_rod_v1" },
acceptIsland="island_lotus",
npcId="npc_chu_xin_rod",
npcFallbackPos=Vector3.new(1202.7,21.7,2761.2),
farmIsland="island_lotus",
},
{
questId="golden_beast_rod",
rodId="golden_beast_rod",
shortName="Golden Beast (Lv.900)",
name="Golden Beast Rod",
dmg=2815,
reqLevel=900,
reqIsland="island_lotus",
reqIslandLabel="Lotus Island (Lv.850) / Lv.900",
reqQuestDone={ "diamond_dragon_rod" },
acceptIsland="island_lotus",
npcId="npc_chu_xin_rod",
npcFallbackPos=Vector3.new(1202.7,21.7,2761.2),
farmIsland="island_lotus",
},
{
questId="godslayer_rod_v2",
rodId="godslayer_rod_v2",
shortName="Godslayer V2 (Lv.925)",
name="Godslayer Rod V2",
dmg=3033,
reqLevel=925,
reqIsland="island_lotus",
reqIslandLabel="Lotus Island (Lv.850) / Lv.925",
reqQuestDone={ "golden_beast_rod" },
reqBook="ultimate_taiji_nine_palaces",
unequipBookOnTurnIn="ultimate_taiji_nine_palaces",
acceptIsland="island_lotus",
npcId="npc_chu_xin_rod",
npcFallbackPos=Vector3.new(1202.7,21.7,2761.2),
turnInIsland="island_snow",
turnInNpcId="npc_giang_lao_snow",
turnInNpcFallbackPos=Vector3.new(1209.2,54.1,-296.2),
farmIsland="island_lotus",
},
}
local RodQuestById={}
for _,entry in ipairs(RodQuestOrder) do
RodQuestById[entry.questId]=entry
end
;(function()
local skillQuests={
taiji_hooking_art_v2={
questId="taiji_hooking_art_v2",
rewardBookId="taiji_hooking_art_v2",
isSkillQuest=true,
shortName="[Skill] Taiji Art V2",
name="Taiji Hooking Art V2 (Skill Quest)",
dmg=0,
reqLevel=400,
reqIsland="island_snow",
reqIslandLabel="Snow Island (Lv.400)",
acceptIsland="island_snow",
npcId="npc_giang_lao_snow",
npcFallbackPos=Vector3.new(1209.2,54.1,-296.2),
turnInIsland="island_snow",
turnInNpcId="npc_giang_lao_snow",
turnInNpcFallbackPos=Vector3.new(1209.2,54.1,-296.2),
farmIsland="island_desert",
},
primordial_eight_trigrams_art={
questId="primordial_eight_trigrams_art",
rewardBookId="primordial_eight_trigrams_art",
isSkillQuest=true,
shortName="[Skill] Primordial Eight Trigrams",
name="Primordial Eight Trigrams Art (Skill Quest)",
dmg=0,
reqLevel=700,
reqIsland="island_fossil",
reqIslandLabel="Fossil Island (Lv.700)",
reqUnit="giang_lao",
acceptIsland="island_snow",
npcId="npc_giang_lao_snow",
npcFallbackPos=Vector3.new(1209.2,54.1,-296.2),
turnInIsland="island_snow",
turnInNpcId="npc_giang_lao_snow",
turnInNpcFallbackPos=Vector3.new(1209.2,54.1,-296.2),
farmIsland="island_fossil",
},
ultimate_taiji_nine_palaces={
questId="ultimate_taiji_nine_palaces",
rewardBookId="ultimate_taiji_nine_palaces",
isSkillQuest=true,
shortName="[Skill] Ultimate Taiji Nine Palaces",
name="Ultimate Taiji Nine Palaces (Skill Quest)",
dmg=0,
reqLevel=850,
reqIsland="island_lotus",
reqIslandLabel="Lotus Island (Lv.850)",
reqQuestDone={ "golden_beast_rod" },
acceptIsland="island_snow",
npcId="npc_giang_lao_snow",
npcFallbackPos=Vector3.new(1209.2,54.1,-296.2),
turnInIsland="island_snow",
turnInNpcId="npc_giang_lao_snow",
turnInNpcFallbackPos=Vector3.new(1209.2,54.1,-296.2),
farmIsland="island_lotus",
},
}
local allOrder={
RodQuestById.crimson_bead_rod,
RodQuestById.bamboo_rod,
RodQuestById.heaven_piercer_turtle_rod,
skillQuests.taiji_hooking_art_v2,
RodQuestById.zen_staff_rod,
RodQuestById.dread_fish_rod,
RodQuestById.godslayer_rod_v1,
RodQuestById.diamond_dragon_rod,
RodQuestById.golden_beast_rod,
skillQuests.ultimate_taiji_nine_palaces,
skillQuests.primordial_eight_trigrams_art,
RodQuestById.godslayer_rod_v2,
}
local allById={}
for _,entry in ipairs(allOrder) do
if entry then
allById[entry.questId]=entry
end
end
local function isBookOrHigherOwned(pd,bookId: string): boolean
if not pd or not bookId then
return false
end
local invBooks=(pd.Inventory and pd.Inventory.Books) or {}
if (tonumber(invBooks[bookId]) or 0) > 0 then
return true
end
if questRules.IsCompleted(pd,bookId) then
return true
end
if bookId=="taiji_hooking_art_v2" then
return (pd.Rods and (pd.Rods.zen_staff_rod~=nil or pd.Rods.godslayer_rod_v1~=nil))
or questRules.IsCompleted(pd,"zen_staff_rod")
elseif bookId=="ultimate_taiji_nine_palaces" then
return (pd.Rods and pd.Rods.godslayer_rod_v2~=nil)
or questRules.IsCompleted(pd,"godslayer_rod_v2")
end
return false
end
local function isQuestEntryCompleted(pd,entry): boolean
if not pd or not entry then
return false
end
if entry.rodId then
return (pd.Rods and pd.Rods[entry.rodId]~=nil) or questRules.IsCompleted(pd,entry.questId)
end
if entry.rewardBookId then
return questRules.IsCompleted(pd,entry.questId) or isBookOrHigherOwned(pd,entry.rewardBookId)
end
return questRules.IsCompleted(pd,entry.questId)
end
_G.AutoFishConfig._AllProgressionOrder=allOrder
_G.AutoFishConfig._AllQuestById=allById
_G.AutoFishConfig._isBookOrHigherOwned=isBookOrHigherOwned
_G.AutoFishConfig._isQuestEntryCompleted=isQuestEntryCompleted
_G.AutoFishConfig._SnowFlowerSpawns={}
end)()
function _R.getPlayerLevel(pd): number
local expVal=tonumber(pd and pd.Exp) or 0
if _R.playerLevel and type(_R.playerLevel.LevelFromExp)=="function" then
return tonumber(_R.playerLevel.LevelFromExp(expVal)) or 1
end
return math.max(1,tonumber(pd and pd.Level) or 1)
end
function _R.getCatalogRodBaseStat(rodId: string?,statName: string): number
local cat=rodId and Catalog and Catalog.Rod and Catalog.Rod.GetById(rodId)
if not cat or type(cat.stats)~="table" then
return 0
end
local total=0
for _,entry in ipairs(cat.stats) do
if type(entry)=="table" and entry.stat==statName then
total += (tonumber(entry.value) or 0)
end
end
return total
end
local ToastContainer: Frame?=nil
local function formatNumber(n: number): string
local s=tostring(math.floor(tonumber(n) or 0))
return (s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
end
local function notify(title: string,desc: string,lifetime: number?)
if not ToastContainer or not ToastContainer.Parent then
return
end
task.spawn(function()
local isMultiLine=(string.find(tostring(desc or ""),"\n",1,true)~=nil) or (#tostring(desc or "") > 48)
local toastH=isMultiLine and 74 or 56
local descH=isMultiLine and 42 or 24
local toast=Instance.new("Frame")
toast.Name="Toast"
toast.Size=UDim2.new(1,0,0,toastH)
toast.BackgroundColor3=Color3.fromRGB(16,22,34)
toast.BorderSizePixel=0
toast.BackgroundTransparency=0.04
toast.Parent=ToastContainer
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,8)
corner.Parent=toast
local stroke=Instance.new("UIStroke")
stroke.Color=Color3.fromRGB(88,166,255)
stroke.Transparency=0.4
stroke.Thickness=1
stroke.Parent=toast
local accent=Instance.new("Frame")
accent.Size=UDim2.new(0,3,1,-14)
accent.Position=UDim2.new(0,8,0,7)
accent.BackgroundColor3=Color3.fromRGB(88,166,255)
accent.BorderSizePixel=0
accent.Parent=toast
local acCorner=Instance.new("UICorner")
acCorner.CornerRadius=UDim.new(1,0)
acCorner.Parent=accent
local tLbl=Instance.new("TextLabel")
tLbl.Size=UDim2.new(1,-24,0,20)
tLbl.Position=UDim2.new(0,18,0,6)
tLbl.BackgroundTransparency=1
tLbl.FontFace=Font.new("rbxasset://fonts/families/Ubuntu.json",Enum.FontWeight.Bold)
tLbl.TextSize=14
tLbl.TextColor3=Color3.fromRGB(242,248,255)
tLbl.TextXAlignment=Enum.TextXAlignment.Left
tLbl.Text=title
tLbl.Parent=toast
local dLbl=Instance.new("TextLabel")
dLbl.Size=UDim2.new(1,-24,0,descH)
dLbl.Position=UDim2.new(0,18,0,26)
dLbl.BackgroundTransparency=1
dLbl.FontFace=Font.new("rbxasset://fonts/families/Ubuntu.json",Enum.FontWeight.Medium)
dLbl.TextSize=13
dLbl.TextColor3=Color3.fromRGB(198,216,244)
dLbl.TextXAlignment=Enum.TextXAlignment.Left
dLbl.TextYAlignment=isMultiLine and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
dLbl.TextWrapped=true
dLbl.Text=desc
dLbl.Parent=toast
task.wait(lifetime or 4)
if toast and toast.Parent then
TweenService:Create(toast,TweenInfo.new(0.25),{ BackgroundTransparency=1 }):Play()
task.wait(0.25)
if toast and toast.Parent then
toast:Destroy()
end
end
end)
end
local function fireInputAction(actionName: string,state: boolean)
local action=KeybindsController:GetAction(actionName)
if action then
if state==true then
pcall(function()
action:Fire(false)
end)
end
action:Fire(state)
end
end
local function tapPrimaryInput()
fireInputAction("FishingPrimary",true)
task.defer(function()
fireInputAction("FishingPrimary",false)
end)
end
local function getBagInfo()
local pd=PlayerDataV2Controller:Fetch()
if not pd then
return 0,50,0,nil
end
local fishes=pd.Inventory and pd.Inventory.Fishes or {}
local count=0
local lockedCount=0
for _,f in pairs(fishes) do
count += 1
if f.locked then
lockedCount += 1
end
end
local maxCap=EntitlementConfig.FishCapacity(pd) or 50
return count,maxCap,lockedCount,pd
end
local function isIslandUnlocked(pd,islandId: string): boolean
if not pd or not islandId or islandId=="" then
return false
end
if type(questRules.IsIslandReached)=="function" then
return questRules.IsIslandReached(pd,islandId)
end
return _R.playerLevel.HasReached(_R.getPlayerLevel(pd),islandId)
end
local function getTargetIslandQuest(pd)
if not pd then
return nil
end
local curLevel=_R.getPlayerLevel(pd)
local bestEntry=IslandQuestOrder[1]
local nextBlockedEntry=nil
for idx,entry in ipairs(IslandQuestOrder) do
if curLevel>=(entry.reqLevel or 1) then
if entry.reqLevel==1 or questRules.OwnsIslandRod(pd,entry.farmIsland) then
bestEntry=entry
else
if not nextBlockedEntry then
nextBlockedEntry=entry
end
break
end
else
if not nextBlockedEntry then
nextBlockedEntry=entry
end
break
end
end
return bestEntry,nextBlockedEntry,curLevel
end
local function qualifiesIslandFishIgnoreLock(fishEntry,islandId: string,rarity: string,minWeight: number?): boolean
if type(fishEntry)~="table" then
return false
end
if minWeight~=nil then
if type(fishEntry.weight)~="number" or fishEntry.weight < minWeight then
return false
end
end
local fishCat=fishEntry.fishId and Catalog.Fish.GetById(fishEntry.fishId)
if not fishCat or fishCat.rarity~=rarity then
return false
end
local islandCat=Catalog.Island.GetById(islandId)
local pool=islandCat and islandCat.fishes or {}
for _,item in ipairs(pool) do
if item.fishId==fishEntry.fishId then
return true
end
end
return false
end
local function sortCandidatesCheapestFirst(candidates)
table.sort(candidates,function(a,b)
local fA=a.fish
local fB=b.fish
local hugeA=(fA.isHuge==true)
local hugeB=(fB.isHuge==true)
if hugeA~=hugeB then
return not hugeA
end
local valA=tonumber(fA.value) or 0
local valB=tonumber(fB.value) or 0
if valA~=valB then
return valA < valB
end
local wA=tonumber(fA.weight) or 0
local wB=tonumber(fB.weight) or 0
if wA~=wB then
return wA < wB
end
return tostring(a.uid) < tostring(b.uid)
end)
end
local function evaluateIslandQuestStatus(pd)
pd=pd or PlayerDataV2Controller:Fetch()
if not pd then
return nil
end
local questEntry,nextBlockedEntry,curLevel=getTargetIslandQuest(pd)
if curLevel>=1000 and questRules.OwnsIslandRod(pd,"island_lotus") then
return {
allUnlocked=true,
headerText="Max Level (Lv.1000) • All Islands Unlocked!",
bodyText="You have reached Lv.1000 and unlocked every island in the game.",
questKeepSet={},
readyToTurnIn=false,
canReachCoinBySelling=false,
}
end
if not questEntry then
return nil
end
local qData=QuestConfig.Data[questEntry.questId]
if not qData then
return nil
end
local curQuestId=(pd.Quest and pd.Quest.Current and pd.Quest.Current.Id) or ""
local isAccepted=(curQuestId==questEntry.questId)
local curProgress=(isAccepted and pd.Quest and pd.Quest.Current and pd.Quest.Current.Progress) or {}
local fishes=(pd.Inventory and pd.Inventory.Fishes) or {}
local questKeepSet={}
local curCoin=tonumber(pd.Coin) or 0
local activeFarmIsland=questEntry.farmIsland
local tr=qData.tracker
local trField=(tr and tr.field) or "Caught"
local trTarget=(tr and tonumber(tr.target)) or 5
local trCaught=(isAccepted and tonumber(curProgress[trField])) or 0
local xpReward=tonumber(qData.xp) or 0
local coinReward=(qData.reward and tonumber(qData.reward.coin)) or 0
local nonQuestSellValue=0
local nonQuestCount=0
for uid,fish in pairs(fishes) do
if not fish.locked then
nonQuestCount += 1
nonQuestSellValue += (tonumber(fish.value) or 0)
end
end
local needIslandShopRod=nil
local needQuestEntryRodId=nil
if nextBlockedEntry and curLevel>=(nextBlockedEntry.reqLevel or 1) and not questRules.OwnsIslandRod(pd,nextBlockedEntry.farmIsland) then
if nextBlockedEntry.entryRodIsShop then
local rId=nextBlockedEntry.entryRod
local rCat=Catalog.Rod.GetById(rId)
local rPrice=tonumber(nextBlockedEntry.entryRodPrice) or 0
needIslandShopRod={
id=rId,
name=(rCat and rCat.name) or rId,
price=rPrice,
dmg=_R.getCatalogRodBaseStat(rId,"attackDamage"),
islandId=nextBlockedEntry.farmIsland,
}
else
needQuestEntryRodId=nextBlockedEntry.entryRod
end
elseif activeFarmIsland and isIslandUnlocked(pd,activeFarmIsland) and _G.AutoFishConfig and (_G.AutoFishConfig.AutoBuyBestRod or _G.AutoFishConfig.AutoIslandQuest) then
local getBestShopFn=_G.AutoFishConfig._getBestShopRodForIsland
local getStrongestFn=_G.AutoFishConfig._getStrongestOwnedRod
if type(getBestShopFn)=="function" and type(getStrongestFn)=="function" then
local bestShop=getBestShopFn(activeFarmIsland,pd)
local _,maxOwnedDmg=getStrongestFn(pd)
if bestShop and not (pd.Rods and pd.Rods[bestShop.id]) and bestShop.dmg > maxOwnedDmg then
needIslandShopRod=bestShop
end
end
end
local questAction=isAccepted and "farm" or "accept"
local readyToTurnIn=(not isAccepted)
local canBuyShopRodNow=(needIslandShopRod~=nil) and (curCoin>=needIslandShopRod.price)
local canReachCoinBySelling=(needIslandShopRod~=nil) and (curCoin < needIslandShopRod.price) and (nonQuestCount > 0) and ((curCoin + nonQuestSellValue)>=needIslandShopRod.price)
local dailyBusy=(_G.AutoFishConfig and type(_G.AutoFishConfig._isDailyQuestBusy)=="function") and _G.AutoFishConfig._isDailyQuestBusy(pd) or false
local activeRodName=(_G.AutoFishConfig and _G.AutoFishConfig.AutoRodQuest and _G.AutoFishConfig._activeDoableRodName) or nil
local stateLabel="Farming..."
if dailyBusy and _G.AutoFishConfig.AutoIslandQuest then
stateLabel="Running Concurrent Daily Step..."
elseif activeRodName and _G.AutoFishConfig.AutoIslandQuest then
stateLabel=string.format("Synced (Standby for Rod Quest: %s)...",activeRodName)
elseif needQuestEntryRodId then
local nrCat=Catalog.Rod.GetById(needQuestEntryRodId)
stateLabel=string.format("Next Island Needs Quest Rod: %s",(nrCat and nrCat.name) or needQuestEntryRodId)
elseif needIslandShopRod then
if canBuyShopRodNow then
stateLabel=string.format("Buying Entry/Shop Rod: %s (%s Coins)...",needIslandShopRod.name,formatNumber(needIslandShopRod.price))
else
stateLabel=string.format("Farming for %s (%s / %s Coins)...",needIslandShopRod.name,formatNumber(curCoin),formatNumber(needIslandShopRod.price))
end
elseif not isAccepted then
stateLabel="Accepting Repeatable Island Quest..."
else
stateLabel=string.format("Farming %s (%d / %d)...",questEntry.name,trCaught,trTarget)
end
local goalLine=if nextBlockedEntry and curLevel < (nextBlockedEntry.reqLevel or 1)
then string.format("Player Lv.%d / %d (Next: %s)",curLevel,nextBlockedEntry.reqLevel,Catalog.Island.GetById(nextBlockedEntry.farmIsland).name)
elseif nextBlockedEntry then string.format("Player Lv.%d (Unlocking %s Entry Rod)",curLevel,Catalog.Island.GetById(nextBlockedEntry.farmIsland).name)
else string.format("Player Lv.%d / 1000 (Lotus Island)",curLevel)
local bodyLines={
goalLine,
string.format("Quest Progress: %d / %d Common or Uncommon",trCaught,trTarget),
string.format("Reward: +%s XP, +%s Coins (Auto-Complete)",formatNumber(xpReward),formatNumber(coinReward)),
"Status: " .. stateLabel,
}
return {
allUnlocked=false,
questEntry=questEntry,
questId=questEntry.questId,
isAccepted=isAccepted,
questAction=questAction,
activeFarmIsland=activeFarmIsland,
readyToCollectFlower=false,
waitingSnowFlowerWeather=false,
flowerSpawnIndex=nil,
flowerPos=nil,
headerText=questEntry.name,
bodyText=table.concat(bodyLines,"\n"),
questKeepSet=questKeepSet,
haveAllFish=true,
haveAllItems=true,
hasEnoughCoin=true,
hasEnoughGem=true,
needIslandShopRod=needIslandShopRod,
needQuestEntryRodId=needQuestEntryRodId,
canBuyShopRodNow=canBuyShopRodNow,
readyToTurnIn=readyToTurnIn,
canReachCoinBySelling=canReachCoinBySelling,
nonQuestCount=nonQuestCount,
}
end
_G.AutoFishConfig._evaluateIslandQuestStatus=evaluateIslandQuestStatus
local function findOwnedUnitUidById(pd,targetUnitId: string): string?
local owned=pd and pd.Units and pd.Units.Owned
if type(owned)~="table" then
return nil
end
local equippedList=(pd.Units and pd.Units.Equipped) or {}
local equippedSet={}
for _,eqUid in ipairs(equippedList) do
equippedSet[eqUid]=true
end
local bestUid=nil
for uid,uData in pairs(owned) do
if type(uData)=="table" and uData.UnitId==targetUnitId then
if equippedSet[uid] then
return uid
end
bestUid=bestUid or uid
end
end
return bestUid
end
local function isUnitIdEquipped(pd,targetUnitId: string): boolean
local owned=pd and pd.Units and pd.Units.Owned
local equippedList=pd and pd.Units and pd.Units.Equipped
if type(owned)~="table" or type(equippedList)~="table" then
return false
end
for _,eqUid in ipairs(equippedList) do
local uData=owned[eqUid]
if type(uData)=="table" and uData.UnitId==targetUnitId then
return true
end
end
return false
end
local function checkRodQuestBlocker(pd,questEntry)
if not pd or not questEntry then
return "Loading player data...","loading"
end
local cfg=_G.AutoFishConfig
local isCompletedFn=cfg and cfg._isQuestEntryCompleted
local isBookOwnedFn=cfg and cfg._isBookOrHigherOwned
local allById=(cfg and cfg._AllQuestById) or RodQuestById
local isOwned=if type(isCompletedFn)=="function"
then isCompletedFn(pd,questEntry)
else ((questEntry.rodId and pd.Rods and pd.Rods[questEntry.rodId]~=nil) or questRules.IsCompleted(pd,questEntry.questId))
if isOwned then
return "You already own " .. questEntry.name .. "!","owned"
end
local curLevel=_R.getPlayerLevel(pd)
local reqLvl=tonumber(questEntry.reqLevel) or 1
if curLevel < reqLvl then
return string.format("Requires Level %d (Current Lv.%d)!",reqLvl,curLevel),"island_locked"
end
if questEntry.reqIsland and not isIslandUnlocked(pd,questEntry.reqIsland) then
return string.format("Island Locked! Unlock %s first.",questEntry.reqIslandLabel or questEntry.reqIsland),"island_locked"
end
if questEntry.acceptIsland and not isIslandUnlocked(pd,questEntry.acceptIsland) then
local islCat=Catalog.Island.GetById(questEntry.acceptIsland)
local islName=(islCat and islCat.name) or questEntry.acceptIsland
return string.format("Island Locked! Unlock %s first.",islName),"island_locked"
end
if questEntry.turnInIsland and not isIslandUnlocked(pd,questEntry.turnInIsland) then
local islCat=Catalog.Island.GetById(questEntry.turnInIsland)
local islName=(islCat and islCat.name) or questEntry.turnInIsland
return string.format("Island Locked! Unlock %s first.",islName),"island_locked"
end
if questEntry.farmIsland and not isIslandUnlocked(pd,questEntry.farmIsland) then
local islCat=Catalog.Island.GetById(questEntry.farmIsland)
local islName=(islCat and islCat.name) or questEntry.farmIsland
return string.format("Island Locked! Unlock %s first.",islName),"island_locked"
end
if questEntry.reqQuestDone then
for _,preQId in ipairs(questEntry.reqQuestDone) do
local preEntry=allById[preQId]
local preDone=if (preEntry and type(isCompletedFn)=="function")
then isCompletedFn(pd,preEntry)
else questRules.IsCompleted(pd,preQId)
if not preDone then
local preName=(preEntry and preEntry.name) or preQId
return string.format("Prerequisite Locked! Complete %s first.",preName),"prereq_quest"
end
end
end
if questEntry.reqAnyRod then
local hasAny=false
for _,rId in ipairs(questEntry.reqAnyRod) do
if pd.Rods and pd.Rods[rId]~=nil then
hasAny=true
break
end
end
if not hasAny then
return "Prerequisite Locked! Need Zen Staff or Dread Fish Rod first.","prereq_rod"
end
end
if questEntry.reqRod then
local hasReqRod=(pd.Rods and pd.Rods[questEntry.reqRod]~=nil)
if not hasReqRod then
if questEntry.reqRodIsShop then
local shopPrice=questEntry.reqRodShopPrice or 85000000
local curCoin=tonumber(pd.Coin) or 0
if curCoin < shopPrice then
local rCat=Catalog.Rod.GetById(questEntry.reqRod)
return string.format("Need %s (%s Coins) first!",(rCat and rCat.name) or questEntry.reqRod,formatNumber(shopPrice)),"need_shop_rod"
end
else
local rCat=Catalog.Rod.GetById(questEntry.reqRod)
local rName=(rCat and rCat.name) or questEntry.reqRod
return string.format("Prerequisite Locked! Need %s first.",rName),"prereq_rod"
end
end
end
if questEntry.reqBook then
local hasBook=if type(isBookOwnedFn)=="function"
then isBookOwnedFn(pd,questEntry.reqBook)
else (((pd.Inventory and pd.Inventory.Books and tonumber(pd.Inventory.Books[questEntry.reqBook])) or 0) > 0)
if not hasBook then
local bCat=Catalog.Skill.GetById(questEntry.reqBook)
local bName=(bCat and bCat.name) or questEntry.reqBook
if questEntry.reqBookIsGacha then
local curC=tonumber(pd.Coin) or 0
return string.format("Farming 20M Batch for '%s' (%s / 20,000,000)...",bName,formatNumber(curC)),"need_gacha_book"
end
return string.format("Missing Skill Book: '%s'!",bName),"need_book"
end
end
if questEntry.reqBooks then
for _,bId in ipairs(questEntry.reqBooks) do
local hasBook=if type(isBookOwnedFn)=="function"
then isBookOwnedFn(pd,bId)
else (((pd.Inventory and pd.Inventory.Books and tonumber(pd.Inventory.Books[bId])) or 0) > 0)
if not hasBook then
local bCat=Catalog.Skill.GetById(bId)
local bName=(bCat and bCat.name) or bId
return string.format("Missing Skill Book: '%s'!",bName),"need_book"
end
end
end
if questEntry.reqUnit then
local unitUid=findOwnedUnitUidById(pd,questEntry.reqUnit)
if not unitUid then
local uCat=Catalog.Unit.GetById(questEntry.reqUnit)
local uName=(uCat and uCat.name) or questEntry.reqUnit
local curC=tonumber(pd.Coin) or 0
return string.format("Farming 20M Batch for '%s' (%s / 20,000,000)...",uName,formatNumber(curC)),"need_gacha_unit"
end
end
return nil,nil
end
local function hasActiveQuestServerProgress(pd): boolean
if not pd then
return false
end
local curQuestId=(pd.Quest and pd.Quest.Current and pd.Quest.Current.Id) or ""
if curQuestId=="" then
return false
end
if curQuestId=="unlock_island_7" and not isIslandUnlocked(pd,"island_lotus") then
return true
end
local curProgTable=pd.Quest and pd.Quest.Current and pd.Quest.Current.Progress
if type(curProgTable)=="table" then
if (tonumber(curProgTable.Step) or 1) > 1 then
return true
end
for k,v in pairs(curProgTable) do
if k~="Step" then
if type(v)=="number" and v > 0 then
return true
elseif type(v)=="table" and next(v)~=nil then
return true
end
end
end
end
return false
end
_G.AutoFishConfig._hasActiveQuestServerProgress=hasActiveQuestServerProgress
local function evaluateRodQuestStatus(pd,questIdOverride: string?)
pd=pd or PlayerDataV2Controller:Fetch()
if not pd then
return nil
end
local curQuestId=(pd.Quest and pd.Quest.Current and pd.Quest.Current.Id) or ""
local cfg=_G.AutoFishConfig
local allOrder=(cfg and cfg._AllProgressionOrder) or RodQuestOrder
local allById=(cfg and cfg._AllQuestById) or RodQuestById
local isCompletedFn=cfg and cfg._isQuestEntryCompleted
local function checkCompleted(entry)
if not entry then
return false
end
if type(isCompletedFn)=="function" then
return isCompletedFn(pd,entry)
end
return (entry.rodId and pd.Rods and pd.Rods[entry.rodId]~=nil) or questRules.IsCompleted(pd,entry.questId)
end
local fishes=(pd.Inventory and pd.Inventory.Fishes) or {}
local invItems=(pd.Inventory and pd.Inventory.Items) or {}
local function addQuestFishToKeepSet(qId: string,targetSet)
local qd=QuestConfig.Data[qId]
if not qd then
return
end
if qd.fish then
local req=qd.fish
local cands={}
for uid,fish in pairs(fishes) do
if qualifiesIslandFishIgnoreLock(fish,req.islandId,req.rarity,req.minWeight) then
table.insert(cands,{ uid=uid,fish=fish })
end
end
sortCandidatesCheapestFirst(cands)
for i=1,math.min(#cands,req.count or 1) do
targetSet[cands[i].uid]=true
end
elseif qd.namedFish then
local minWeights=qd.namedFishMinWeight
local strictWeight=(qd.namedFishStrictWeight==true)
for reqFishId,neededCount in pairs(qd.namedFish) do
local minW=minWeights and minWeights[reqFishId] or nil
local cands={}
for uid,fish in pairs(fishes) do
if type(fish)=="table" and fish.fishId==reqFishId then
local weightOk=true
if minW~=nil then
local w=tonumber(fish.weight) or 0
weightOk=if strictWeight then (w > minW) else (w>=minW)
end
if weightOk then
table.insert(cands,{ uid=uid,fish=fish })
end
end
end
sortCandidatesCheapestFirst(cands)
for i=1,math.min(#cands,neededCount) do
targetSet[cands[i].uid]=true
end
end
elseif qd.fishAny then
local req=qd.fishAny
local cands={}
for uid,fish in pairs(fishes) do
if type(fish)=="table" and type(fish.fishId)=="string" then
local fCat=Catalog.Fish.GetById(fish.fishId)
if fCat then
local kindOk=(not req.kind) or (fCat.kind==req.kind)
local rarityOk=(not req.rarity) or (fCat.rarity==req.rarity)
local weightOk=true
if req.minWeightExclusive~=nil then
weightOk=(type(fish.weight)=="number") and (fish.weight > req.minWeightExclusive)
end
if kindOk and rarityOk and weightOk then
table.insert(cands,{ uid=uid,fish=fish })
end
end
end
end
sortCandidatesCheapestFirst(cands)
for i=1,math.min(#cands,req.count or 1) do
targetSet[cands[i].uid]=true
end
end
end
local questEntry=nil
local totalQueued=0
local ownedQueued=0
local allSelectedOwned=false
local allQueuedKeepSet={}
if questIdOverride and allById[questIdOverride] then
questEntry=allById[questIdOverride]
totalQueued=1
if checkCompleted(questEntry) then
ownedQueued=1
allSelectedOwned=true
else
addQuestFishToKeepSet(questEntry.questId,allQueuedKeepSet)
end
else
local rawSel=(cfg and type(cfg.SelectedRodQuests)=="table" and cfg.SelectedRodQuests) or {}
local effectiveMap={}
local anyTicked=false
for _,entry in ipairs(RodQuestOrder) do
if rawSel[entry.questId]==true then
effectiveMap[entry.questId]=true
anyTicked=true
end
end
if not anyTicked then
local fallbackId=(cfg and cfg.SelectedRodQuest) or "crimson_bead_rod"
effectiveMap[fallbackId]=true
end
if curQuestId~="" and allById[curQuestId] and not checkCompleted(allById[curQuestId]) then
local curKeepCheck={}
addQuestFishToKeepSet(curQuestId,curKeepCheck)
local allTickedAlreadyOwned=true
for qId,isSel in pairs(effectiveMap) do
if isSel and allById[qId] and not checkCompleted(allById[qId]) then
allTickedAlreadyOwned=false
break
end
end
if hasActiveQuestServerProgress(pd) or next(curKeepCheck)~=nil or allTickedAlreadyOwned then
effectiveMap[curQuestId]=true
end
end
for pass=1,6 do
for i=#allOrder,1,-1 do
local entry=allOrder[i]
if entry and effectiveMap[entry.questId] then
if not checkCompleted(entry) then
if entry.reqRod and allById[entry.reqRod] then
effectiveMap[entry.reqRod]=true
end
if entry.reqAnyRod then
local hasAnyR=false
for _,rId in ipairs(entry.reqAnyRod) do
if pd.Rods and pd.Rods[rId]~=nil then
hasAnyR=true
break
end
end
if not hasAnyR and entry.reqAnyRod[1] and allById[entry.reqAnyRod[1]] then
effectiveMap[entry.reqAnyRod[1]]=true
end
end
if entry.reqQuestDone then
for _,preId in ipairs(entry.reqQuestDone) do
if allById[preId] then
effectiveMap[preId]=true
end
end
end
if entry.reqBook and allById[entry.reqBook] then
effectiveMap[entry.reqBook]=true
end
if entry.reqBooks then
for _,bId in ipairs(entry.reqBooks) do
if allById[bId] then
effectiveMap[bId]=true
end
end
end
end
end
end
end
local acceptedDoableEntry=nil
local firstGemReadyDoableEntry=nil
local firstDoableEntry=nil
local firstGachaEntry=nil
local firstIslandLockedEntry=nil
local firstBlockedEntry=nil
local lastQueuedEntry=nil
local curGemNow=tonumber(pd.Gem) or 0
local hasNonZeroServerTracker=hasActiveQuestServerProgress(pd)
for _,rEntry in ipairs(allOrder) do
if not checkCompleted(rEntry) then
addQuestFishToKeepSet(rEntry.questId,allQueuedKeepSet)
end
end
for _,entry in ipairs(allOrder) do
if entry and effectiveMap[entry.questId] then
totalQueued += 1
lastQueuedEntry=entry
local entryOwned=checkCompleted(entry)
if entryOwned then
ownedQueued += 1
else
addQuestFishToKeepSet(entry.questId,allQueuedKeepSet)
local _,bType=checkRodQuestBlocker(pd,entry)
if bType==nil or bType=="need_shop_rod" then
local eqd=QuestConfig.Data[entry.questId]
local entryReqGem=(eqd and eqd.cost and tonumber(eqd.cost.gem)) or 0
local entryHasGems=(curGemNow>=entryReqGem)
if curQuestId==entry.questId and not acceptedDoableEntry then
acceptedDoableEntry=entry
end
if entryHasGems and not firstGemReadyDoableEntry and not firstIslandLockedEntry then
firstGemReadyDoableEntry=entry
end
if not firstDoableEntry and not firstIslandLockedEntry then
firstDoableEntry=entry
end
elseif bType=="need_gacha_book" or bType=="need_gacha_unit" then
if not firstGachaEntry and not firstIslandLockedEntry then
firstGachaEntry=entry
end
else
if bType=="island_locked" and not firstIslandLockedEntry then
firstIslandLockedEntry=entry
end
if not firstBlockedEntry then
firstBlockedEntry=entry
end
end
end
end
end
allSelectedOwned=(totalQueued > 0 and ownedQueued>=totalQueued)
local chosenAccepted=acceptedDoableEntry
if chosenAccepted and firstGemReadyDoableEntry and chosenAccepted.questId~=firstGemReadyDoableEntry.questId and not hasNonZeroServerTracker then
local aqd=QuestConfig.Data[chosenAccepted.questId]
local aReqGem=(aqd and aqd.cost and tonumber(aqd.cost.gem)) or 0
if curGemNow < aReqGem then
chosenAccepted=nil
end
end
local activeDoable=chosenAccepted or firstGemReadyDoableEntry or firstDoableEntry or firstGachaEntry
if cfg then
cfg._activeDoableRodName=activeDoable and activeDoable.name or nil
end
questEntry=activeDoable or firstIslandLockedEntry or firstBlockedEntry or lastQueuedEntry or RodQuestOrder[1]
if cfg and questEntry and not questEntry.isSkillQuest then
cfg.SelectedRodQuest=questEntry.questId
end
end
local qData=QuestConfig.Data[questEntry.questId]
if not qData then
return nil
end
local isOwned=checkCompleted(questEntry)
local blockerMsg,blockerType=checkRodQuestBlocker(pd,questEntry)
local canRunNow=(not isOwned) and (blockerType==nil or blockerType=="need_shop_rod" or blockerType=="need_gacha_book" or blockerType=="need_gacha_unit")
local needShopRodNow=(not isOwned) and (blockerType=="need_shop_rod")
local needGachaBookNow=(not isOwned) and (blockerType=="need_gacha_book")
local needGachaUnitNow=(not isOwned) and (blockerType=="need_gacha_unit")
local isAccepted=(curQuestId==questEntry.questId)
local curProgress=(isAccepted and pd.Quest and pd.Quest.Current and pd.Quest.Current.Progress) or {}
local questKeepSet={}
local haveAllFish=true
local progressLines={}
local activeForceRod=questEntry.forceEquipRod
local activeForceSkill=questEntry.forceEquipSkill
local activeForceSecondarySkill=nil
local activeForceUnit=questEntry.reqUnit
local activeFarmIsland=questEntry.farmIsland
local activeLastHitSpec=nil
local activePriorityFirstSkill=nil
local questNeedsWorldBoss=false
local questNeedsSuperBoss=false
local trackerDone=true
if qData.tracker then
local tr=qData.tracker
local curVal=(isAccepted and tonumber(curProgress[tr.field])) or 0
local targVal=tonumber(tr.target) or 1
if curVal < targVal then
trackerDone=false
if tr.rodId then activeForceRod=tr.rodId end
if tr.skillId then activeForceSkill=tr.skillId end
if tr.equippedUnitId then activeForceUnit=tr.equippedUnitId end
if tr.islandId then activeFarmIsland=tr.islandId end
if tr.skillId and not tr.damage then
activeLastHitSpec={
skillId=tr.skillId,
rarity=tr.rarity,
fishIds=tr.fishId and { [tr.fishId]=true } or nil,
}
end
end
if tr.rodId then
local rCat=Catalog.Rod.GetById(tr.rodId)
table.insert(progressLines,string.format("Catch with %s: %d / %d",(rCat and rCat.name) or tr.rodId,curVal,targVal))
elseif tr.skillId then
local sCat=Catalog.Skill.GetById(tr.skillId)
table.insert(progressLines,string.format("%s Final Blows (%s): %d / %d",tr.rarity or "Fish",(sCat and sCat.name) or tr.skillId,curVal,targVal))
elseif tr.equippedUnitId then
local uCat=Catalog.Unit.GetById(tr.equippedUnitId)
local eqOk=isUnitIdEquipped(pd,tr.equippedUnitId)
table.insert(progressLines,string.format("Catches (%s %s): %d / %d",(uCat and uCat.name) or tr.equippedUnitId,eqOk and "Equipped" or "Not Equipped",curVal,targVal))
else
table.insert(progressLines,string.format("Progress: %d / %d",curVal,targVal))
end
elseif type(qData.trackers)=="table" then
if questEntry.questId=="ultimate_taiji_nine_palaces" then
local vbKills=(isAccepted and tonumber(curProgress.VermilionBirdCarpKills)) or 0
local moKills=(isAccepted and tonumber(curProgress.MutantOctopusKills)) or 0
local bsKills=(isAccepted and tonumber(curProgress.BullSharkKills)) or 0
local crKills=(isAccepted and tonumber(curProgress.CelestialRainbowKills)) or 0
if vbKills < 1 or moKills < 1 or bsKills < 1 or crKills < 1 then
trackerDone=false
end
if moKills < 1 then
activeFarmIsland="island_volcano"
elseif bsKills < 1 then
activeFarmIsland="island_fossil"
elseif crKills < 1 then
activeFarmIsland="island_lotus"
questNeedsSuperBoss=true
questNeedsWorldBoss=true
elseif vbKills < 1 then
activeFarmIsland="island_lotus"
questNeedsWorldBoss=true
end
table.insert(progressLines,string.format("Raid Boss (Vermilion Bird Carp): %d / 1",vbKills))
table.insert(progressLines,string.format("Volcano (Mutant Octopus): %d / 1",moKills))
table.insert(progressLines,string.format("Fossil (Bull Shark): %d / 1",bsKills))
table.insert(progressLines,string.format("Lotus SuperBoss (Celestial Rainbow): %d / 1",crKills))
else
for _,tr in ipairs(qData.trackers) do
local curVal=(isAccepted and tonumber(curProgress[tr.field])) or 0
local targVal=tonumber(tr.target) or 1
if curVal < targVal then
trackerDone=false
if tr.rodId then activeForceRod=tr.rodId end
if tr.skillId then activeForceSkill=tr.skillId end
if tr.islandId then activeFarmIsland=tr.islandId end
end
if tr.fishId then
local fCat=Catalog.Fish.GetById(tr.fishId)
table.insert(progressLines,string.format("Catch %s (>%dkg): %d / %d",(fCat and fCat.name) or tr.fishId,tr.minWeightExclusive or 0,curVal,targVal))
else
table.insert(progressLines,string.format("%s: %d / %d",tostring(tr.field),curVal,targVal))
end
end
end
end
if qData.fish then
local req=qData.fish
local candidates={}
for uid,fish in pairs(fishes) do
if qualifiesIslandFishIgnoreLock(fish,req.islandId,req.rarity,req.minWeight) then
table.insert(candidates,{ uid=uid,fish=fish })
end
end
sortCandidatesCheapestFirst(candidates)
local needed=req.count or 1
local kept=math.min(#candidates,needed)
for i=1,kept do
questKeepSet[candidates[i].uid]=true
end
if kept < needed then
haveAllFish=false
end
local islandCat=Catalog.Island.GetById(req.islandId)
local islandName=(islandCat and islandCat.name) or req.islandId
table.insert(progressLines,string.format("%s (%s): %d / %d",req.rarity,islandName,kept,needed))
elseif qData.namedFish then
local minWeights=qData.namedFishMinWeight
local strictWeight=(qData.namedFishStrictWeight==true)
for reqFishId,neededCount in pairs(qData.namedFish) do
local minW=minWeights and minWeights[reqFishId] or nil
local candidates={}
for uid,fish in pairs(fishes) do
if type(fish)=="table" and fish.fishId==reqFishId then
local weightOk=true
if minW~=nil then
local w=tonumber(fish.weight) or 0
weightOk=if strictWeight then (w > minW) else (w>=minW)
end
if weightOk then
table.insert(candidates,{ uid=uid,fish=fish })
end
end
end
sortCandidatesCheapestFirst(candidates)
local kept=math.min(#candidates,neededCount)
for i=1,kept do
questKeepSet[candidates[i].uid]=true
end
if kept < neededCount then
haveAllFish=false
end
local fishCat=Catalog.Fish.GetById(reqFishId)
local fishName=(fishCat and fishCat.name) or reqFishId
if minW then
local opStr=strictWeight and ">" or ">="
table.insert(progressLines,string.format("%s (%s%dkg): %d / %d",fishName,opStr,minW,kept,neededCount))
else
table.insert(progressLines,string.format("%s: %d / %d",fishName,kept,neededCount))
end
end
elseif qData.fishAny then
local req=qData.fishAny
local candidates={}
for uid,fish in pairs(fishes) do
if type(fish)=="table" and type(fish.fishId)=="string" then
local fCat=Catalog.Fish.GetById(fish.fishId)
if fCat then
local kindOk=(not req.kind) or (fCat.kind==req.kind)
local rarityOk=(not req.rarity) or (fCat.rarity==req.rarity)
local weightOk=true
if req.minWeightExclusive~=nil then
weightOk=(type(fish.weight)=="number") and (fish.weight > req.minWeightExclusive)
end
if kindOk and rarityOk and weightOk then
table.insert(candidates,{ uid=uid,fish=fish })
end
end
end
end
sortCandidatesCheapestFirst(candidates)
local needed=req.count or 1
local kept=math.min(#candidates,needed)
for i=1,kept do
questKeepSet[candidates[i].uid]=true
end
if kept < needed then
haveAllFish=false
if req.kind=="Boss" then
questNeedsWorldBoss=true
questNeedsSuperBoss=true
end
end
local labelStr=req.kind or req.rarity or "Fish"
if req.minWeightExclusive then
table.insert(progressLines,string.format("%s (>%dkg): %d / %d",labelStr,req.minWeightExclusive,kept,needed))
else
table.insert(progressLines,string.format("%s (Any Island): %d / %d",labelStr,kept,needed))
end
end
local haveAllItems=true
if qData.items then
if questEntry.questId=="primordial_eight_trigrams_art" then
activeForceUnit="giang_lao"
activeFarmIsland="island_fossil"
local haveFrags=0
for fragIdx=1,8 do
local fId="primordial_fragment_" .. tostring(fragIdx)
local entry=invItems[fId]
local cnt=(type(entry)=="number" and entry) or (type(entry)=="table" and tonumber(entry.count or entry.Count)) or 0
if cnt>=1 then
haveFrags += 1
else
haveAllItems=false
end
end
table.insert(progressLines,string.format("Trigram Fragments (Fossil + Giang Lao): %d / 8",haveFrags))
else
for itemId,neededCount in pairs(qData.items) do
local entry=invItems[itemId]
local cnt=(type(entry)=="number" and entry) or (type(entry)=="table" and tonumber(entry.count or entry.Count)) or 0
if cnt < neededCount then
haveAllItems=false
end
local matCat=Catalog.Material.GetById(itemId)
local matName=(matCat and matCat.name) or itemId
table.insert(progressLines,string.format("%s: %d / %d",matName,cnt,neededCount))
end
end
end
local haveAllBooks=true
if qData.books then
local invBooks=(pd.Inventory and pd.Inventory.Books) or {}
for bookId,neededCount in pairs(qData.books) do
local totalOwned=tonumber(invBooks[bookId]) or 0
if totalOwned < neededCount then
haveAllBooks=false
end
local bCat=Catalog.Skill.GetById(bookId)
local bName=(bCat and bCat.name) or bookId
table.insert(progressLines,string.format("Book [%s]: %d / %d",bName,totalOwned,neededCount))
end
end
local reqCoin=(qData.cost and qData.cost.coin) or 0
local curCoin=tonumber(pd.Coin) or 0
local reqGem=(qData.cost and qData.cost.gem) or 0
local curGem=tonumber(pd.Gem) or 0
for uid,v in pairs(questKeepSet) do
if v then
allQueuedKeepSet[uid]=true
end
end
if cfg and cfg.AutoIslandQuest then
local iqPre=evaluateIslandQuestStatus(pd)
if iqPre and not iqPre.allUnlocked and type(iqPre.questKeepSet)=="table" then
for uid,v in pairs(iqPre.questKeepSet) do
if v then
allQueuedKeepSet[uid]=true
end
end
end
end
local nonQuestSellValue=0
local nonQuestCount=0
for uid,fish in pairs(fishes) do
if not allQueuedKeepSet[uid] and not fish.locked then
nonQuestCount += 1
nonQuestSellValue += (tonumber(fish.value) or 0)
end
end
local hasEnoughCoin=(curCoin>=reqCoin)
local hasEnoughGem=(curGem>=reqGem)
local allObjectivesDone=trackerDone and haveAllFish and haveAllItems and haveAllBooks
local readyToTurnIn=(not isOwned) and (blockerType==nil) and isAccepted and allObjectivesDone and hasEnoughCoin and hasEnoughGem
local canReachCoinBySelling=(not isOwned) and (blockerType==nil) and isAccepted and allObjectivesDone and (not hasEnoughCoin) and (nonQuestCount > 0) and ((curCoin + nonQuestSellValue)>=reqCoin)
local shopRodPrice=questEntry.reqRodShopPrice or 1500000
local canReachShopRodBySelling=needShopRodNow and (nonQuestCount > 0) and ((curCoin + nonQuestSellValue)>=shopRodPrice)
if needShopRodNow or needGachaBookNow or needGachaUnitNow or (isAccepted and allObjectivesDone and (not hasEnoughCoin or not hasEnoughGem)) then
local highestOrder={
"island_lotus",
"island_fossil",
"island_volcano",
"island_snow",
"island_desert",
"island_jungle",
"island_starter",
}
for _,islId in ipairs(highestOrder) do
if isIslandUnlocked(pd,islId) then
activeFarmIsland=islId
break
end
end
end
if cfg and questIdOverride==nil then
if cfg.AutoRodQuest and isAccepted and not allObjectivesDone then
cfg._activeLastHitSpec=activeLastHitSpec
cfg._activePriorityFirstSkill=activePriorityFirstSkill
cfg._questNeedsWorldBoss=questNeedsWorldBoss
cfg._questNeedsSuperBoss=questNeedsSuperBoss
cfg._questNeedsGems=false
elseif cfg.AutoRodQuest and (not isOwned) and (blockerType==nil) and allObjectivesDone and not hasEnoughGem then
local hasRaidRod=(pd and pd.Rods and pd.Rods.dread_fish_rod~=nil)
or (type(cfg._hasMinimumRaidRod)=="function" and select(1,cfg._hasMinimumRaidRod(pd))==true)
cfg._activeLastHitSpec=nil
cfg._activePriorityFirstSkill=nil
cfg._questNeedsWorldBoss=true
cfg._questNeedsSuperBoss=false
cfg._questNeedsGems=hasRaidRod
else
cfg._activeLastHitSpec=nil
cfg._activePriorityFirstSkill=nil
cfg._questNeedsWorldBoss=false
cfg._questNeedsSuperBoss=false
cfg._questNeedsGems=false
end
end
local dailyBusy=(cfg and type(cfg._isDailyQuestBusy)=="function") and cfg._isDailyQuestBusy(pd) or false
local stateLabel="Idle"
if allSelectedOwned or isOwned then
stateLabel=string.format("All Selected Done (%d/%d Completed)",ownedQueued,math.max(1,totalQueued))
elseif dailyBusy and cfg and cfg.AutoRodQuest then
stateLabel="Standby (Daily Quest Roll)..."
elseif needShopRodNow then
stateLabel=string.format("Farming Coins for Legacy Rod (%s / %s)...",formatNumber(curCoin),formatNumber(shopRodPrice))
elseif needGachaBookNow or needGachaUnitNow then
stateLabel=tostring(blockerMsg)
elseif blockerType=="island_locked" then
if cfg and cfg.AutoRodQuest and cfg.AutoIslandQuest then
stateLabel=string.format("Synced -> Leveling Up for Lv.%d...",tonumber(questEntry.reqLevel) or 1)
else
stateLabel=tostring(blockerMsg)
end
elseif blockerMsg then
stateLabel=blockerMsg
elseif not isAccepted then
stateLabel=(cfg and cfg.AutoRodQuest) and "Accepting Quest at NPC..." or "Ready (Not Accepted Yet)"
elseif readyToTurnIn then
stateLabel="Ready to Complete Quest!"
elseif not trackerDone or not haveAllItems or not haveAllFish then
stateLabel=(cfg and cfg.AutoRodQuest) and "Farming Quest Objective..." or "In Progress"
elseif not hasEnoughCoin then
stateLabel=string.format("Need Coins (+%s in bag)...",formatNumber(nonQuestSellValue))
elseif not hasEnoughGem then
stateLabel=string.format("Need %s Gems!",formatNumber(reqGem - curGem))
end
local bodyLines={
string.format("Queue Progress: %d / %d Steps Completed",ownedQueued,math.max(1,totalQueued)),
}
if allSelectedOwned or isOwned then
local curLvlNow=_R.getPlayerLevel(pd)
local rId=questEntry.rodId
local isLockedByLvl=rId and _R.rodLock and not _R.rodLock.IsOpen(rId,curLvlNow)
local unlockLvl=(rId and _R.rodLock and _R.rodLock.RequiredLevel(rId)) or tonumber(questEntry.reqLevel) or 1
if isLockedByLvl then
table.insert(bodyLines,string.format("Rod Owned in Inventory (Unlocks at Lv.%d • Current Lv.%d)",unlockLvl,curLvlNow))
else
table.insert(bodyLines,"All selected Quest Rods are already owned in your inventory!")
end
else
if reqCoin > 0 then
table.insert(bodyLines,string.format("Coins: %s / %s",formatNumber(curCoin),formatNumber(reqCoin)))
end
if reqGem > 0 then
table.insert(bodyLines,string.format("Gems: %s / %s",formatNumber(curGem),formatNumber(reqGem)))
end
for _,line in ipairs(progressLines) do
table.insert(bodyLines,line)
end
end
table.insert(bodyLines,"Status: " .. stateLabel)
local badgeStr=(allSelectedOwned or isOwned) and "[Owned]"
or (blockerType=="island_locked" and "[Wait Island]")
or ((needShopRodNow or needGachaBookNow or needGachaUnitNow) and "[Prep]")
or (blockerType and "[Locked]")
or (isAccepted and "[Active]")
or "[Ready]"
local headerTitle=if questEntry.isSkillQuest
then string.format("%s %s",badgeStr,questEntry.name)
else string.format("%s %s (%s DMG)",badgeStr,questEntry.name,formatNumber(questEntry.dmg))
return {
isOwned=isOwned,
allSelectedOwned=allSelectedOwned,
canRunNow=canRunNow,
needShopRodNow=needShopRodNow,
needGachaBookNow=needGachaBookNow,
needGachaUnitNow=needGachaUnitNow,
canReachShopRodBySelling=canReachShopRodBySelling,
blockerMsg=blockerMsg,
blockerType=blockerType,
questEntry=questEntry,
questId=questEntry.questId,
isAccepted=isAccepted,
activeForceRod=(isAccepted and not allObjectivesDone) and activeForceRod or nil,
activeForceSkill=(isAccepted and not allObjectivesDone) and activeForceSkill or nil,
activeForceSecondarySkill=(isAccepted and not allObjectivesDone) and activeForceSecondarySkill or nil,
activeForceUnit=(isAccepted and not allObjectivesDone) and activeForceUnit or nil,
activeFarmIsland=activeFarmIsland,
headerText=headerTitle,
bodyText=table.concat(bodyLines,"\n"),
questKeepSet=questKeepSet,
allQueuedKeepSet=allQueuedKeepSet,
trackerDone=trackerDone,
haveAllFish=haveAllFish,
haveAllItems=haveAllItems,
haveAllBooks=haveAllBooks,
hasEnoughCoin=hasEnoughCoin,
hasEnoughGem=hasEnoughGem,
allObjectivesDone=allObjectivesDone,
readyToTurnIn=readyToTurnIn,
canReachCoinBySelling=canReachCoinBySelling,
nonQuestCount=nonQuestCount,
}
end
_G.AutoFishConfig._evaluateRodQuestStatus=evaluateRodQuestStatus
_G.AutoFishConfig._evaluateIslandQuestStatus=evaluateIslandQuestStatus
local function shouldKeepFishNormal(fishEntry): boolean
local keep=_G.AutoFishConfig.KeepRarities
if not keep then
return true
end
if fishEntry.isHuge and keep.Huge then
return true
end
local cat=Catalog.Fish.GetById(fishEntry.fishId)
local rarity=cat and cat.rarity or "Common"
return keep[rarity]==true
end
local ScriptLockedFishUids={}
local function syncQuestFishLocks(): (number,boolean)
if IsSyncingLocks then
return 0,false
end
IsSyncingLocks=true
local changedCount=0
local syncSuccess=false
if _G.AutoFishConfig then
_G.AutoFishConfig._lastQuestSyncOk=false
end
local ok,err=pcall(function()
local pd=PlayerDataV2Controller:Fetch()
local fishes=pd and pd.Inventory and pd.Inventory.Fishes
if not fishes then
return
end
local keepSet={}
local cfg=_G.AutoFishConfig
if not cfg then
return
end
for uid,fish in pairs(fishes) do
if type(fish)=="table" and fish.locked then
keepSet[uid]=true
end
end
local rqStatus=evaluateRodQuestStatus(pd)
local sourceKeep=(rqStatus and (rqStatus.allQueuedKeepSet or rqStatus.questKeepSet)) or nil
if sourceKeep then
for uid,v in pairs(sourceKeep) do
if v then
keepSet[uid]=true
end
end
end
local qStatus=evaluateIslandQuestStatus(pd)
if qStatus and not qStatus.allUnlocked and qStatus.questKeepSet then
for uid,v in pairs(qStatus.questKeepSet) do
if v then
keepSet[uid]=true
end
end
end
if type(cfg._getRaidTicketKeepSet)=="function" then
local rtKeep=cfg._getRaidTicketKeepSet(pd)
if type(rtKeep)=="table" then
for uid,v in pairs(rtKeep) do
if v then
keepSet[uid]=true
end
end
end
end
if (cfg.AutoSummonSuperBoss or cfg._questNeedsSuperBoss) and type(cfg._getSuperBossKeepSet)=="function" then
local sbKeep=cfg._getSuperBossKeepSet(pd)
if type(sbKeep)=="table" then
for uid,v in pairs(sbKeep) do
if v then
keepSet[uid]=true
end
end
end
end
if cfg.AutoLock then
for uid,fish in pairs(fishes) do
if type(fish)=="table" and shouldKeepFishNormal(fish) then
keepSet[uid]=true
end
end
end
cfg._lastQuestKeepSet=keepSet
cfg._lastQuestSyncOk=true
syncSuccess=true
for uid,fish in pairs(fishes) do
if keepSet[uid] and not fish.locked then
local status,newLocked=SellController:ToggleLock(uid)
if status==SellEnums.Status.Ok then
fish.locked=newLocked
if newLocked then
ScriptLockedFishUids[uid]=true
end
changedCount += 1
end
task.wait(0.05)
end
end
end)
if not ok then
warn("[K] syncQuestFishLocks error:",err)
end
IsSyncingLocks=false
return changedCount,(ok and syncSuccess)
end
local function syncFishLocks(_forceUnlockUnselected: boolean?)
return syncQuestFishLocks()
end
if _G.AutoFishConfig then
_G.AutoFishConfig._syncQuestFishLocks=syncQuestFishLocks
end
local ProximityPromptService=game:GetService("ProximityPromptService")
local ProximityPromptLock=nil
pcall(function()
ProximityPromptLock=require(ReplicatedStorage.Shared.Lib.ProximityPromptLock)
end)
local CarMerchantDialogueFactory=nil
pcall(function()
CarMerchantDialogueFactory=require(ReplicatedStorage.Data.Dialogues.npc_car_merchant)
end)
local function findNearestCarMerchant(): Model?
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if not hrp then
return nil
end
local bestModel: Model?=nil
local bestDist=math.huge
for _,inst in ipairs(CollectionService:GetTagged("Interactive")) do
if inst:IsA("Model") and inst:GetAttribute("InteractiveId")=="npc_car_merchant" then
local pos=inst:GetPivot().Position
local dist=(pos - hrp.Position).Magnitude
if dist < bestDist then
bestDist=dist
bestModel=inst
end
end
end
if not bestModel then
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
if islandsFolder then
for _,desc in ipairs(islandsFolder:GetDescendants()) do
if desc:IsA("Model") and (desc:GetAttribute("InteractiveId")=="npc_car_merchant" or string.find(desc.Name,"npc_car_merchant")) then
local pos=desc:GetPivot().Position
local dist=(pos - hrp.Position).Magnitude
if dist < bestDist then
bestDist=dist
bestModel=desc
end
end
end
end
end
return bestModel
end
local function findCarHeartbeatState(carModel: Model)
if not (getconnections and debug and debug.getupvalues) then
return nil
end
for _,conn in ipairs(getconnections(RunService.Heartbeat)) do
if conn.Function then
local ok,upvals=pcall(debug.getupvalues,conn.Function)
if ok and type(upvals)=="table" then
for _,uv in pairs(upvals) do
if type(uv)=="table" and type(uv[carModel])=="table" then
local st=uv[carModel]
if st.TargetPosition~=nil or (st.Seat~=nil and st.Base~=nil) then
return st
end
end
end
end
end
end
return nil
end
_G.AutoFishConfig._abortMovement=function()
if _G.AutoFishConfig then
_G.AutoFishConfig._moveCancelEpoch=(_G.AutoFishConfig._moveCancelEpoch or 0) + 1
_G.AutoFishConfig._activeTargetCastSpot=nil
end
IsDoingQuest=false
StatusTextOverride=nil
HoldingCast=false
pcall(function()
if type(_G._KvkFishingResetAll)=="function" then
_G._KvkFishingResetAll()
end
if type(_G._KvkClientResetAll)=="function" then
_G._KvkClientResetAll()
end
fireInputAction("FishingPrimary",false)
end)
pcall(function()
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
local hum=char and char:FindFirstChildOfClass("Humanoid")
if hrp then
hrp.Anchored=false
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.AssemblyAngularVelocity=Vector3.zero
end
if hum then
hum.PlatformStand=false
if hum.Sit or hum.SeatPart~=nil then
local sp=hum.SeatPart
hum:ChangeState(Enum.HumanoidStateType.Jumping)
hum.Sit=false
if sp then
local sw=sp:FindFirstChild("SeatWeld")
if sw then
pcall(function()
sw:Destroy()
end)
end
end
end
hum:Move(Vector3.zero)
end
local carsFolder=workspace:FindFirstChild("Cars")
local myCar=carsFolder and carsFolder:FindFirstChild(tostring(LocalPlayer.UserId))
local main=myCar and myCar:FindFirstChild("Main")
if main then
task.delay(0.15,function()
pcall(function()
local ap=main:FindFirstChildOfClass("AlignPosition")
local ao=main:FindFirstChildOfClass("AlignOrientation")
if ap then ap.Name="AlignPosition" end
if ao then ao.Name="AlignOrientation" end
end)
end)
end
if SwimmingController and hrp then
SwimmingController.Root=hrp
end
end)
end
local function localLandMoveTo(destPos: Vector3,stopDistance: number,maxTimeout: number?,finalCFrame: CFrame?)
local myMoveEpoch=(_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch) or 0
if ScriptCleanedUp then
return false
end
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
local hum=char and char:FindFirstChildOfClass("Humanoid")
if not hrp then
return false
end
if FishingController:GetState()~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true then
pcall(function()
FishingPackets.FishCancel:Fire()
FishingPackets.FishLootConfirm:Fire()
if type(_G._KvkFishingResetAll)=="function" then
_G._KvkFishingResetAll()
end
end)
local unfishWait=os.clock()
while LocalPlayer:GetAttribute("IsFishing")==true and (os.clock() - unfishWait < 1.2) do
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) then
return false
end
RunService.Heartbeat:Wait()
end
end
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) then
return false
end
if hum and (hum.Sit or hum.SeatPart~=nil) then
local sp=hum.SeatPart
hum:ChangeState(Enum.HumanoidStateType.Jumping)
hum.Sit=false
if sp then
local sw=sp:FindFirstChild("SeatWeld")
if sw then
pcall(function()
sw:Destroy()
end)
end
end
task.wait(0.1)
end
local runPct=0
pcall(function()
local StatCtrl=Client.GetController("StatController")
if StatCtrl and StatCtrl.Get then
runPct=math.clamp(tonumber(StatCtrl:Get("runSpeedPct")) or 0,0,0.6)
end
end)
local speed=23.2 * (1 + runPct)
hrp.Anchored=false
if hum then
hum.PlatformStand=false
if hum.WalkSpeed < 20 then
hum.WalkSpeed=20 * (1 + runPct)
end
end
local startPos=hrp.Position
local totalDist=(destPos - startPos).Magnitude
local minPhysicalTimeout=math.max(25,(totalDist / math.max(speed * 0.8,18)) + 15)
local timeout=math.max(maxTimeout or 0,minPhysicalTimeout)
local startClock=os.clock()
local savedSwimRoot=SwimmingController and SwimmingController.Root
local swimObj=SwimmingController and SwimmingController.Object
if SwimmingController then
SwimmingController.Root=nil
if swimObj then
swimObj.Enabled=false
end
pcall(function()
SwimmingController:SetSwimming(false)
LocalPlayer:SetAttribute("swimstate","none")
end)
end
local origCollide={}
for _,part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") then
origCollide[part]=part.CanCollide
end
end
local currentMoveVel=Vector3.zero
local steppedConn=RunService.Stepped:Connect(function()
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) or not char or not char.Parent then
return
end
for _,part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") then
part.CanCollide=false
end
end
if hrp and hrp.Parent then
hrp.Anchored=false
hrp.AssemblyLinearVelocity=currentMoveVel
hrp.AssemblyAngularVelocity=Vector3.zero
end
end)
table.insert(Connections,steppedConn)
local horizVec=Vector3.new(destPos.X - startPos.X,0,destPos.Z - startPos.Z)
local lookDir=(horizVec.Magnitude > 0.01) and horizVec.Unit or hrp.CFrame.LookVector
local getEnvParamsFn=_G.AutoFishConfig and _G.AutoFishConfig._getEnvRayParams
local rParams=(type(getEnvParamsFn)=="function") and getEnvParamsFn() or nil
if not rParams then
local fbRp=RaycastParams.new()
fbRp.FilterType=Enum.RaycastFilterType.Exclude
local exList={ char }
local carsF=workspace:FindFirstChild("Cars")
if carsF then
table.insert(exList,carsF)
end
fbRp.FilterDescendantsInstances=exList
fbRp.RespectCanCollide=true
rParams=fbRp
end
local curPos=startPos
local wpTol=math.max(stopDistance or 1.5,0.8)
local lastRealPos=startPos
local lastRealClock=os.clock()
local stuckStrikes=0
local sidestepSign=1
local sidestepUntil=0
local bypassLiftUntil=0
local activeWaypoints=nil
local wpIndex=1
local lastPathAttemptClock=-10
local function tryBuildPathWaypoints(fromPos: Vector3,toPos: Vector3)
if (os.clock() - lastPathAttemptClock) < 1.2 then
return false
end
lastPathAttemptClock=os.clock()
local okP,wps=pcall(function()
local path=game:GetService("PathfindingService"):CreatePath({
AgentRadius=2.5,
AgentHeight=5.0,
AgentCanJump=true,
AgentCanClimb=true,
WaypointSpacing=8,
})
path:ComputeAsync(fromPos,toPos)
if path.Status==Enum.PathStatus.Success then
return path:GetWaypoints()
end
return nil
end)
if okP and type(wps)=="table" and #wps>=2 then
activeWaypoints=wps
wpIndex=2
return true
end
return false
end
while (curPos - destPos).Magnitude > wpTol do
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) or (os.clock() - startClock > timeout) then
break
end
local dt=RunService.Heartbeat:Wait()
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) or not hrp.Parent then
break
end
if swimObj then
swimObj.Enabled=false
end
if hrp.Anchored then
hrp.Anchored=false
end
local now=os.clock()
local serverDesync=(hrp.Position - curPos).Magnitude > 8
if serverDesync then
curPos=hrp.Position
stuckStrikes += 1
sidestepSign=-sidestepSign
sidestepUntil=math.max(sidestepUntil,now + 0.65)
lastRealPos=hrp.Position
lastRealClock=now
elseif (hrp.Position - lastRealPos).Magnitude>=1.2 then
lastRealPos=hrp.Position
lastRealClock=now
if stuckStrikes > 0 and now > sidestepUntil and now > bypassLiftUntil then
stuckStrikes=0
end
elseif (now - lastRealClock)>=0.38 then
stuckStrikes += 1
sidestepSign=-sidestepSign
sidestepUntil=now + 0.65
lastRealClock=now
if hum then
hum.Jump=true
end
if stuckStrikes>=2 and not activeWaypoints then
tryBuildPathWaypoints(hrp.Position,destPos)
end
if stuckStrikes>=4 then
bypassLiftUntil=now + 0.45
end
end
if (curPos - destPos).Magnitude<=wpTol then
break
end
local stepTarget=destPos
local isIntermediateWp=false
if activeWaypoints and wpIndex<=#activeWaypoints then
local wp=activeWaypoints[wpIndex]
local wpPos=wp.Position + Vector3.new(0,2.8,0)
if Vector3.new(wpPos.X - curPos.X,0,wpPos.Z - curPos.Z).Magnitude<=3.8 or wpIndex==#activeWaypoints then
wpIndex += 1
if wpIndex<=#activeWaypoints then
wp=activeWaypoints[wpIndex]
wpPos=wp.Position + Vector3.new(0,2.8,0)
isIntermediateWp=true
stepTarget=wpPos
if wp.Action==Enum.PathWaypointAction.Jump and hum then
hum.Jump=true
end
end
else
isIntermediateWp=true
stepTarget=wpPos
end
end
local diff=stepTarget - curPos
local dist=diff.Magnitude
if dist<=0.05 then
break
end
local rawHoriz=Vector3.new(diff.X,0,diff.Z)
local horizDistToTarget=rawHoriz.Magnitude
local horizDir=(horizDistToTarget > 0.01) and rawHoriz.Unit or lookDir
local steeredHoriz=horizDir
local skipAvoidance=(not isIntermediateWp) and (Vector3.new(destPos.X - curPos.X,0,destPos.Z - curPos.Z).Magnitude<=4.0)
local stepUpBoostY=nil
if rParams and not skipAvoidance and horizDistToTarget > 2.0 then
local kneeOrigin=curPos + Vector3.new(0,-1.2,0)
local chestOrigin=curPos + Vector3.new(0,1.2,0)
local probeDist=math.min(6.5,horizDistToTarget)
local kneeHit=workspace:Raycast(kneeOrigin,horizDir * probeDist,rParams)
local chestHit=workspace:Raycast(chestOrigin,horizDir * probeDist,rParams)
if kneeHit or chestHit then
local aheadPt=curPos + horizDir * math.min(3.5,horizDistToTarget)
local stepHit=workspace:Raycast(Vector3.new(aheadPt.X,curPos.Y + 8.5,aheadPt.Z),Vector3.new(0,-11.5,0),rParams)
if stepHit and stepHit.Normal.Y>=0.28 and (stepHit.Position.Y + 2.8)<=(curPos.Y + 7.5) and (stepHit.Position.Y + 2.8) > curPos.Y then
stepUpBoostY=stepHit.Position.Y + 3.0
else
local foundSteer=nil
local angleOrder=(sidestepSign > 0)
and { 30,-30,55,-55,80,-80,105,-105,130,-130 }
or { -30,30,-55,55,-80,80,-105,105,-130,130 }
for _,deg in ipairs(angleOrder) do
local rad=math.rad(deg)
local cs,sn=math.cos(rad),math.sin(rad)
local candDir=Vector3.new(horizDir.X * cs - horizDir.Z * sn,0,horizDir.X * sn + horizDir.Z * cs).Unit
local cHit=workspace:Raycast(chestOrigin,candDir * 9.5,rParams)
if not cHit then
foundSteer=candDir
break
end
end
if foundSteer then
steeredHoriz=foundSteer
else
local rightVec=Vector3.new(-horizDir.Z,0,horizDir.X) * sidestepSign
steeredHoriz=(horizDir * 0.35 + rightVec * 0.94).Unit
end
end
end
end
if now < sidestepUntil then
local rightVec=Vector3.new(-horizDir.Z,0,horizDir.X) * sidestepSign
steeredHoriz=(steeredHoriz * 0.45 + rightVec * 0.89).Unit
end
local moveDir
if horizDistToTarget > 0.25 then
local desiredVert=math.clamp(diff.Y / math.max(horizDistToTarget,1),-1.2,1.2)
moveDir=Vector3.new(steeredHoriz.X,desiredVert,steeredHoriz.Z).Unit
else
moveDir=diff.Unit
end
local step=math.min(dist,speed * math.clamp(dt,0.005,0.06))
local nextPos=curPos + moveDir * step
local horizRemFinal=Vector3.new(destPos.X - nextPos.X,0,destPos.Z - nextPos.Z).Magnitude
if now < bypassLiftUntil then
local liftY=math.max(curPos.Y + 1.2,stepTarget.Y + 4.0)
nextPos=Vector3.new(nextPos.X,math.min(liftY,curPos.Y + 4.5),nextPos.Z)
elseif stepUpBoostY then
nextPos=Vector3.new(nextPos.X,nextPos.Y + (stepUpBoostY - nextPos.Y) * 0.5,nextPos.Z)
elseif rParams then
local probeStartY=curPos.Y + 4.8
local gRay=workspace:Raycast(Vector3.new(nextPos.X,probeStartY,nextPos.Z),Vector3.new(0,-14.0,0),rParams)
if not gRay and stepTarget.Y > (curPos.Y + 2.5) then
gRay=workspace:Raycast(Vector3.new(nextPos.X,math.min(stepTarget.Y + 6.0,curPos.Y + 11.0),nextPos.Z),Vector3.new(0,-16.0,0),rParams)
end
if gRay and gRay.Position.Y>=4.2 and gRay.Normal.Y>=0.22 then
local targetGroundY=math.min(gRay.Position.Y + 3.0,curPos.Y + 4.5)
if horizRemFinal < 3.5 and not isIntermediateWp then
local blend=math.clamp(horizRemFinal / 3.5,0,1)
targetGroundY=destPos.Y * (1 - blend) + targetGroundY * blend
end
nextPos=Vector3.new(nextPos.X,nextPos.Y + (targetGroundY - nextPos.Y) * 0.42,nextPos.Z)
elseif nextPos.Y < 8.2 then
local safeWaterGlideY=math.max(destPos.Y,8.5)
nextPos=Vector3.new(nextPos.X,nextPos.Y + (safeWaterGlideY - nextPos.Y) * 0.35,nextPos.Z)
end
end
curPos=nextPos
if steeredHoriz.Magnitude > 0.01 then
lookDir=steeredHoriz.Unit
end
currentMoveVel=moveDir * speed
if hum then
hum:Move(lookDir,false)
end
hrp.CFrame=CFrame.lookAt(curPos,curPos + lookDir)
hrp.AssemblyLinearVelocity=currentMoveVel
hrp.AssemblyAngularVelocity=Vector3.zero
end
local wasCancelled=ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch)
currentMoveVel=Vector3.zero
if not wasCancelled and finalCFrame and hrp and hrp.Parent then
local settleStart=os.clock()
while os.clock() - settleStart < 0.22 do
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) then
break
end
RunService.Heartbeat:Wait()
hrp.CFrame=finalCFrame
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.AssemblyAngularVelocity=Vector3.zero
end
elseif hrp and hrp.Parent then
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.AssemblyAngularVelocity=Vector3.zero
end
if steppedConn then
steppedConn:Disconnect()
end
for part,canCol in pairs(origCollide) do
if part and part.Parent then
part.CanCollide=canCol
end
end
if SwimmingController then
if SwimmingController.Object then
SwimmingController.Object.Enabled=false
end
pcall(function()
SwimmingController:SetSwimming(false)
if SwimmingController.SwimStateChanged and type(SwimmingController.SwimStateChanged.Fire)=="function" then
SwimmingController.SwimStateChanged:Fire(false)
end
LocalPlayer:SetAttribute("swimstate","none")
end)
SwimmingController.Root=hrp or savedSwimRoot
end
if wasCancelled then
return false
end
local endHorizDist=Vector3.new(destPos.X - hrp.Position.X,0,destPos.Z - hrp.Position.Z).Magnitude
return endHorizDist<=(stopDistance + 5)
end
local function forceResetFishingState()
HoldingCast=false
FirstPullFired=false
PendingQTE=false
pcall(function()
if type(LootController._grantQueue)=="table" then
table.clear(LootController._grantQueue)
end
if LootController.IsGrantLootActive and LootController:IsGrantLootActive() then
LootController:ResetGrant()
end
if LootController.IsFishingLootActive and LootController:IsFishingLootActive() then
LootController:Reset()
end
end)
pcall(function()
if FishingPackets.FishGiveUp then
FishingPackets.FishGiveUp:Fire()
end
FishingPackets.FishCancel:Fire()
FishingPackets.FishLootConfirm:Fire()
end)
pcall(function()
if not _G._KvkFishingResetAll and debug and debug.getupvalues and (debug.info or debug.getinfo) then
for _,fn in pairs({ FishingController.OnTick,FishingController.OnStart }) do
if type(fn)=="function" then
local okU,upvals=pcall(debug.getupvalues,fn)
if okU and type(upvals)=="table" then
for _,v in pairs(upvals) do
if type(v)=="function" then
local fnName=(debug.info and debug.info(v,"n")) or (debug.getinfo and debug.getinfo(v) and debug.getinfo(v).name)
if fnName=="ResetAll" then
_G._KvkFishingResetAll=v
break
end
end
end
end
end
if _G._KvkFishingResetAll then
break
end
end
end
if type(_G._KvkFishingResetAll)=="function" then
_G._KvkFishingResetAll()
end
end)
pcall(function()
local resetFn=_G._KvkClientResetAll
if type(resetFn)~="function" and typeof(getconnections)=="function" and debug and type(debug.getupvalues)=="function" then
local action=KeybindsController:GetAction("FishingPrimary")
local conns=action and getconnections(action.Released) or {}
for _,conn in ipairs(conns) do
if conn.Function then
local ok,upvals=pcall(debug.getupvalues,conn.Function)
if ok and type(upvals)=="table" then
for _,uv in pairs(upvals) do
if type(uv)=="function" and (debug.info or debug.getinfo) then
local lineDef=(debug.info and debug.info(uv,"l")) or (debug.getinfo and debug.getinfo(uv) and debug.getinfo(uv).linedefined)
if lineDef and lineDef>=1225 and lineDef<=1250 then
resetFn=uv
_G._KvkClientResetAll=uv
break
end
end
end
end
end
end
end
if type(resetFn)=="function" then
resetFn()
end
end)
pcall(function()
fireInputAction("FishingPrimary",false)
end)
pcall(function()
if EquipmentsController then
if type(EquipmentsController._SetLoadoutLocked)=="function" then
EquipmentsController:_SetLoadoutLocked(false)
else
EquipmentsController._loadoutLocked=false
end
end
if UIController then
if type(UIController.SetOpenLock)=="function" then
UIController:SetOpenLock(false)
end
if type(UIController.SetMode)=="function" then
UIController:SetMode("Default")
end
end
end)
pcall(function()
if ProximityPromptLock then
ProximityPromptLock.SetLocked("FishingController",false)
ProximityPromptLock.SetLocked("Dialogue",false)
ProximityPromptLock.SetLocked("InteractiveTrigger",false)
end
ProximityPromptService.Enabled=true
end)
end
do
local BackpackController=nil
pcall(function()
BackpackController=Client.GetController("BackpackController")
end)
local HeldToolController=nil
pcall(function()
HeldToolController=Client.GetController("HeldToolController")
end)
local TransitionController=nil
pcall(function()
TransitionController=Client.GetController("TransitionController")
end)
local TopbarPlus=nil
pcall(function()
TopbarPlus=require(ReplicatedStorage.Packages.TopbarPlus)
end)
local StarterGui=game:GetService("StarterGui")
local IsRespawning=false
local LastRespawnTime=0
local LastSuccessfulRespawnTime=0
local hookedRespawnClosure=nil
local originalTeleportToSpawnFn=nil
local originalUIOpenFn=nil
local respawnBindable=nil
local function isRespawnBusy(): boolean
return IsRespawning or (os.clock() - LastRespawnTime < 2.0)
end
local function isPlayerManagingInventoryOrUI(): boolean
if EquipmentsController and EquipmentsController._open==true then
return true
end
if UIController and type(UIController.GetActive)=="function" then
local ok,activeWin=pcall(UIController.GetActive,UIController)
if ok and (activeWin=="Equipments" or activeWin=="RodForge" or activeWin=="Craft" or activeWin=="Trade") then
return true
end
end
local pg=LocalPlayer:FindFirstChildOfClass("PlayerGui")
if pg then
local eqGui=pg:FindFirstChild("Equipments")
local eqFrame=eqGui and eqGui:FindFirstChild("Frame")
if eqFrame and eqFrame:IsA("GuiObject") and eqFrame.Visible then
return true
end
local satchelGui=pg:FindFirstChild("SatchelModal")
local satchelFrame=satchelGui and satchelGui:FindFirstChild("Frame")
if satchelFrame and satchelFrame:IsA("GuiObject") and satchelFrame.Visible and satchelFrame.Interactable then
return true
end
end
return false
end
local function unlockLoadoutAndCancelFishingForUI()
local curState=FishingController:GetState()
local isSrvFishing=(LocalPlayer:GetAttribute("IsFishing")==true)
local isLocked=(FishingController.IsLoadoutLocked and FishingController:IsLoadoutLocked()) or (EquipmentsController and EquipmentsController._loadoutLocked==true)
if HoldingCast or curState~="Idling" or isSrvFishing or isLocked then
forceResetFishingState()
end
pcall(function()
if UIController then
if type(UIController.SetOpenLock)=="function" then
UIController:SetOpenLock(false)
end
if type(UIController.SetMode)=="function" then
UIController:SetMode("Default")
end
end
if HeldToolController and type(HeldToolController.SetInputEnabled)=="function" then
HeldToolController:SetInputEnabled(true)
end
if EquipmentsController then
if type(EquipmentsController._categories)=="table" then
for _,cat in pairs(EquipmentsController._categories) do
if type(cat)=="table" and cat.inFlight then
cat.inFlight=false
cat.pendingKey=nil
end
end
end
if type(EquipmentsController._SetLoadoutLocked)=="function" then
EquipmentsController:_SetLoadoutLocked(false)
else
EquipmentsController._loadoutLocked=false
end
local pd=PlayerDataV2Controller and PlayerDataV2Controller:Fetch()
if pd and type(EquipmentsController._categories)=="table" and type(EquipmentsController._RenderViewer)=="function" then
for _,cat in pairs(EquipmentsController._categories) do
if type(cat)=="table" and cat.initialized then
cat.renderedKey=nil
pcall(EquipmentsController._RenderViewer,EquipmentsController,cat,pd)
end
end
end
end
end)
if isSrvFishing then
task.spawn(function()
local wStart=os.clock()
while LocalPlayer:GetAttribute("IsFishing")==true and (os.clock() - wStart < 0.8) do
RunService.Heartbeat:Wait()
end
if isPlayerManagingInventoryOrUI() and EquipmentsController then
pcall(function()
if type(EquipmentsController._SetLoadoutLocked)=="function" then
EquipmentsController:_SetLoadoutLocked(false)
else
EquipmentsController._loadoutLocked=false
end
end)
end
end)
end
end
pcall(function()
if UIController and type(UIController.Open)=="function" then
originalUIOpenFn=UIController.Open
UIController.Open=function(self,winName,opts)
pcall(function()
if FishingController:GetState()~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true or HoldingCast or (EquipmentsController and EquipmentsController._loadoutLocked==true) then
unlockLoadoutAndCancelFishingForUI()
else
if type(UIController.SetOpenLock)=="function" then
UIController:SetOpenLock(false)
end
if type(UIController.SetMode)=="function" then
UIController:SetMode("Default")
end
end
end)
local res=originalUIOpenFn(self,winName,opts)
if winName=="Equipments" then
pcall(unlockLoadoutAndCancelFishingForUI)
end
return res
end
end
end)
local function safeRespawnNow()
if IsRespawning or ScriptCleanedUp then
return
end
local now=os.clock()
if now < LastSuccessfulRespawnTime then
if type(originalTeleportToSpawnFn)=="function" then
pcall(originalTeleportToSpawnFn)
else
notify("Respawn Cooldown",string.format("Spawn teleport is on cooldown (%ds).",math.ceil(LastSuccessfulRespawnTime - now)),3)
end
return
end
IsRespawning=true
LastRespawnTime=now
StatusTextOverride="Respawning..."
task.spawn(function()
pcall(function()
if _G.AutoFishConfig and type(_G.AutoFishConfig._abortMovement)=="function" then
_G.AutoFishConfig._abortMovement()
end
if _G.AutoFishConfig then
_G.AutoFishConfig._activeTargetCastSpot=nil
end
for _,old in ipairs(workspace:GetChildren()) do
if old.Name=="SerennitySpeedBoat" then
pcall(function()
old:Destroy()
end)
end
end
if UIController and type(UIController.GetActive)=="function" and type(UIController.Close)=="function" then
local okA,activeWin=pcall(UIController.GetActive,UIController)
if okA and activeWin~=nil then
pcall(UIController.Close,UIController,activeWin)
end
end
local char=LocalPlayer.Character
local hum=char and char:FindFirstChildOfClass("Humanoid")
if hum and (hum.Sit or hum.SeatPart~=nil) then
local sp=hum.SeatPart
hum:ChangeState(Enum.HumanoidStateType.Jumping)
hum.Sit=false
if sp then
local sw=sp:FindFirstChild("SeatWeld")
if sw then
pcall(function()
sw:Destroy()
end)
end
end
task.wait(0.08)
end
if FishingController:GetState()~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true or HoldingCast then
forceResetFishingState()
local waitStart=os.clock()
while (FishingController:GetState()~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true) and (os.clock() - waitStart < 1.2) do
RunService.Heartbeat:Wait()
end
if FishingController:GetState()~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true then
forceResetFishingState()
task.wait(0.1)
end
end
local teleported=false
if TransitionController and type(TransitionController.Run)=="function" and BackpackController and BackpackController.TeleportToSpawn then
TransitionController:Run(function()
if FishingController:GetState()~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true then
forceResetFishingState()
end
local okT,resT=pcall(function()
return BackpackController.TeleportToSpawn:Fire()
end)
if okT and resT then
teleported=true
LastRespawnTime=os.clock()
LastSuccessfulRespawnTime=os.clock() + 5
local tpChar=LocalPlayer.Character
local tpHrp=tpChar and tpChar:FindFirstChild("HumanoidRootPart")
if tpHrp and _G.AutoFishConfig then
_G.AutoFishConfig._lastRespawnLandingPos=tpHrp.Position
end
return true
end
return false
end)
elseif BackpackController and BackpackController.TeleportToSpawn then
local okT,resT=pcall(function()
return BackpackController.TeleportToSpawn:Fire()
end)
if okT and resT then
teleported=true
LastRespawnTime=os.clock()
LastSuccessfulRespawnTime=os.clock() + 5
end
end
if not teleported and type(originalTeleportToSpawnFn)=="function" then
pcall(originalTeleportToSpawnFn)
end
if FishingController:GetState()~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true then
forceResetFishingState()
end
LastRespawnTime=os.clock()
local afterChar=LocalPlayer.Character
local afterHrp=afterChar and afterChar:FindFirstChild("HumanoidRootPart")
if afterHrp and _G.AutoFishConfig then
_G.AutoFishConfig._lastRespawnLandingPos=afterHrp.Position
end
task.wait(0.4)
afterChar=LocalPlayer.Character
afterHrp=afterChar and afterChar:FindFirstChild("HumanoidRootPart")
if afterHrp and _G.AutoFishConfig then
_G.AutoFishConfig._lastRespawnLandingPos=afterHrp.Position
end
end)
LastRespawnTime=os.clock()
if StatusTextOverride=="Respawning..." then
StatusTextOverride=nil
end
IsRespawning=false
end)
end
task.spawn(function()
pcall(function()
if TopbarPlus then
local icons=(type(TopbarPlus.getIcons)=="function" and TopbarPlus.getIcons()) or TopbarPlus.icons or {}
for _,icon in pairs(icons) do
if type(icon)=="table" and icon.name=="Respawn" then
if type(icon.selected)=="table" and debug and type(debug.getupvalues)=="function" and type(debug.setupvalue)=="function" then
local node=icon.selected._handlerListHead
while type(node)=="table" do
if type(node._fn)=="function" then
local ok1,ups1=pcall(debug.getupvalues,node._fn)
if ok1 and type(ups1)=="table" and type(ups1[1])=="function" then
local innerFn=ups1[1]
local ok2,ups2=pcall(debug.getupvalues,innerFn)
if ok2 and type(ups2)=="table" and type(ups2[2])=="function" then
hookedRespawnClosure=innerFn
originalTeleportToSpawnFn=ups2[2]
pcall(debug.setupvalue,innerFn,2,safeRespawnNow)
break
end
end
end
node=node._next
end
end
if type(icon.selected)=="table" and type(icon.selected.Connect)=="function" then
table.insert(Connections,icon.selected:Connect(function()
pcall(function()
if type(icon.deselect)=="function" then
icon:deselect()
end
end)
safeRespawnNow()
end))
end
break
end
end
end
end)
pcall(function()
respawnBindable=Instance.new("BindableEvent")
table.insert(Connections,respawnBindable.Event:Connect(function()
safeRespawnNow()
end))
StarterGui:SetCore("ResetButtonCallback",respawnBindable)
end)
pcall(function()
local pg=LocalPlayer:WaitForChild("PlayerGui",10)
if not pg then
return
end
local eqGui=pg:WaitForChild("Equipments",10)
local eqFrame=eqGui and eqGui:FindFirstChild("Frame")
if eqFrame and eqFrame:IsA("GuiObject") then
table.insert(Connections,eqFrame:GetPropertyChangedSignal("Visible"):Connect(function()
if eqFrame.Visible then
unlockLoadoutAndCancelFishingForUI()
end
end))
local main=eqFrame:FindFirstChild("Main")
local viewer=main and main:FindFirstChild("Viewer")
if viewer then
for _,catFrame in ipairs(viewer:GetChildren()) do
local actions=catFrame:FindFirstChild("Actions")
local buttons=actions and actions:FindFirstChild("Buttons")
local equipBtn=(buttons and buttons:FindFirstChild("Equip")) or catFrame:FindFirstChild("Equip",true)
if equipBtn and equipBtn:IsA("GuiButton") then
table.insert(Connections,equipBtn.MouseButton1Down:Connect(function()
unlockLoadoutAndCancelFishingForUI()
end))
table.insert(Connections,equipBtn.Activated:Connect(function()
unlockLoadoutAndCancelFishingForUI()
if catFrame.Name=="Rods" and _G.AutoFishConfig and _G.AutoFishConfig.AutoEquipBestRod and not _G.AutoFishConfig.AutoRodQuest then
_G.AutoFishConfig.AutoEquipBestRod=false
if AutoEquipBestRodToggleAPI then
pcall(function()
AutoEquipBestRodToggleAPI:UpdateState(false,false)
end)
end
notify("Manual Rod Selected","Paused Auto Equip Best Rod so your chosen rod stays equipped.",4)
end
end))
end
end
end
local skillEquip=eqFrame:FindFirstChild("SkillEquip")
local skillMain=skillEquip and skillEquip:FindFirstChild("Main")
if skillMain then
for _,slotObj in ipairs(skillMain:GetDescendants()) do
if slotObj:IsA("GuiButton") and slotObj.Name=="Holder" then
table.insert(Connections,slotObj.MouseButton1Down:Connect(function()
unlockLoadoutAndCancelFishingForUI()
end))
table.insert(Connections,slotObj.Activated:Connect(function()
if _G.AutoFishConfig and _G.AutoFishConfig.AutoEquipBestSkills and not _G.AutoFishConfig.AutoRodQuest then
_G.AutoFishConfig.AutoEquipBestSkills=false
if AutoEquipBestSkillsToggleAPI then
pcall(function()
AutoEquipBestSkillsToggleAPI:UpdateState(false,false)
end)
end
notify("Manual Skill Selected","Paused Auto Equip Best Skills so your chosen skills stay equipped.",4)
end
end))
end
end
end
end
local satchelGui=pg:FindFirstChild("SatchelModal")
local satchelFrame=satchelGui and satchelGui:FindFirstChild("Frame")
if satchelFrame and satchelFrame:IsA("GuiObject") then
table.insert(Connections,satchelFrame:GetPropertyChangedSignal("Interactable"):Connect(function()
if satchelFrame.Interactable then
unlockLoadoutAndCancelFishingForUI()
end
end))
end
local bpGui=pg:FindFirstChild("Backpack")
local bpHolder=bpGui and bpGui:FindFirstChild("Frame") and bpGui.Frame:FindFirstChild("Holder")
if bpHolder then
for _,slotChild in ipairs(bpHolder:GetDescendants()) do
if slotChild:IsA("GuiButton") and slotChild.Parent and slotChild.Parent.Name~="1" and slotChild.Name~="1" then
table.insert(Connections,slotChild.MouseButton1Down:Connect(function()
if FishingController:GetState()~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true or HoldingCast then
unlockLoadoutAndCancelFishingForUI()
end
end))
end
end
end
end)
end)
local function cleanupRespawnAndEquipHooks()
pcall(function()
if UIController and originalUIOpenFn then
UIController.Open=originalUIOpenFn
end
end)
pcall(function()
if hookedRespawnClosure and originalTeleportToSpawnFn and debug and type(debug.setupvalue)=="function" then
debug.setupvalue(hookedRespawnClosure,2,originalTeleportToSpawnFn)
end
end)
pcall(function()
StarterGui:SetCore("ResetButtonCallback",false)
if respawnBindable then
respawnBindable:Destroy()
respawnBindable=nil
end
end)
end
_G.AutoFishConfig._isRespawnBusy=isRespawnBusy
_G.AutoFishConfig._isPlayerManagingInventoryOrUI=isPlayerManagingInventoryOrUI
_G.AutoFishConfig._unlockLoadoutAndCancelFishingForUI=unlockLoadoutAndCancelFishingForUI
_G.AutoFishConfig._safeRespawnNow=safeRespawnNow
_G.AutoFishConfig._cleanupRespawnAndEquipHooks=cleanupRespawnAndEquipHooks
end
local function safeRequestStream(pos: Vector3,timeout: number?)
if not pos then
return
end
task.spawn(function()
pcall(function()
LocalPlayer:RequestStreamAroundAsync(pos,timeout or 3)
end)
end)
task.wait(0.2)
end
local function getIslandSpawnPosition(islModel: Instance?): Vector3?
local sp=islModel and islModel:FindFirstChild("SpawnPoint")
if not sp then
return nil
end
local spawners=sp:FindFirstChild("Spawners")
if spawners then
local sum=Vector3.zero
local cnt=0
for _,ch in ipairs(spawners:GetChildren()) do
if ch:IsA("BasePart") then
sum += ch.Position
cnt += 1
end
end
if cnt > 0 then
return sum / cnt
end
end
for _,desc in ipairs(sp:GetDescendants()) do
if desc:IsA("BasePart") and desc.Name~="Indicator" then
return desc.Position
end
end
local anyPart=sp:FindFirstChildWhichIsA("BasePart",true)
if anyPart then
return anyPart.Position
end
if sp:IsA("Model") then
return sp:GetPivot().Position
elseif sp:IsA("BasePart") then
return sp.Position
end
return nil
end
local function spawnAndTravelWithNpcBoat(destPos: Vector3,stopDistance: number,maxTimeout: number?,finalCFrame: CFrame?): boolean
local myMoveEpoch=(_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch) or 0
if ScriptCleanedUp then
return false
end
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
local hum=char and char:FindFirstChildOfClass("Humanoid")
if not (hrp and hum) then
return false
end
if FishingController:GetState()~="Idling" then
forceResetFishingState()
else
pcall(function()
if ProximityPromptLock then
ProximityPromptLock.SetLocked("FishingController",false)
ProximityPromptLock.SetLocked("Dialogue",false)
ProximityPromptLock.SetLocked("InteractiveTrigger",false)
end
ProximityPromptService.Enabled=true
end)
end
local function isModelRedTruck(carMdl: Instance?): boolean
if not carMdl then
return false
end
local spd=tonumber(carMdl:GetAttribute("Speed")) or 0
return spd > 35 or (carMdl:FindFirstChild("three",true)~=nil)
end
local wantRedTruck=false
pcall(function()
local cfg=_G.AutoFishConfig
if cfg and cfg.SelectedVehicle=="red_truck" then
if cfg.SmartVehicleFallback==false then
wantRedTruck=true
else
local pd=PlayerDataV2Controller and PlayerDataV2Controller:Fetch()
local coins=(pd and tonumber(pd.Coin)) or 0
if coins>=500000 then
local reserveNeeded=0
if cfg.AutoIslandQuest or cfg.AutoRodQuest then
local curQId=(pd and pd.Quest and pd.Quest.Current and pd.Quest.Current.Id) or ""
local qEntry=(curQId~="" and (IslandQuestById[curQId] or RodQuestById[curQId])) or nil
if qEntry and tonumber(qEntry.reqCoins) and tonumber(qEntry.reqCoins) > 0 then
reserveNeeded=tonumber(qEntry.reqCoins) or 0
end
end
if reserveNeeded<=0 or (coins - 500000)>=reserveNeeded then
wantRedTruck=true
end
end
end
end
end)
local carsFolder=workspace:FindFirstChild("Cars")
local existingCar=carsFolder and carsFolder:FindFirstChild(tostring(LocalPlayer.UserId))
local existingSeat=existingCar and existingCar:FindFirstChild("DSeat")
local existingMain=existingCar and existingCar:FindFirstChild("Main")
local existingCarDist=(existingMain and (existingMain.Position - hrp.Position).Magnitude) or math.huge
local canReuseExistingCar=existingCar and existingSeat and existingMain and (
existingSeat.Occupant==hum
or (hrp.Position.X > 7000 and existingMain.Position.X > 7000 and existingCarDist<=2500)
or (hrp.Position.X<=7000 and existingCarDist<=260)
)
if canReuseExistingCar and existingSeat.Occupant~=hum and hrp.Position.X<=7000 and wantRedTruck and not isModelRedTruck(existingCar) then
local nearMerch=findNearestCarMerchant()
if nearMerch and (nearMerch:GetPivot().Position - hrp.Position).Magnitude<=350 then
canReuseExistingCar=false
end
end
if not canReuseExistingCar and hrp.Position.X<=7000 then
local carMerchant=findNearestCarMerchant()
if not carMerchant or (carMerchant:GetPivot().Position - hrp.Position).Magnitude > 350 then
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
if islandsFolder then
local bestSpPos=nil
local bestSpDist=math.huge
for _,islModel in ipairs(islandsFolder:GetChildren()) do
local spPos=getIslandSpawnPosition(islModel)
if spPos then
local d=(spPos - hrp.Position).Magnitude
if d < bestSpDist then
bestSpDist=d
bestSpPos=spPos
end
end
end
if bestSpPos and bestSpDist<=850 then
safeRequestStream(bestSpPos,3)
carMerchant=findNearestCarMerchant()
end
end
end
local distToMerchant=(carMerchant and (carMerchant:GetPivot().Position - hrp.Position).Magnitude) or math.huge
if distToMerchant > 380 and (not (existingCar and existingSeat and existingMain) or existingCarDist > 380) and (destPos - hrp.Position).Magnitude > 450 then
StatusTextOverride="Recovering from Ocean to Island Spawn..."
pcall(function()
local bpCtrl=Client.GetController("BackpackController")
if bpCtrl and bpCtrl.TeleportToSpawn and type(bpCtrl.TeleportToSpawn.Fire)=="function" then
bpCtrl.TeleportToSpawn:Fire()
end
end)
task.wait(0.45)
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) then
return false
end
char=LocalPlayer.Character
hrp=char and char:FindFirstChild("HumanoidRootPart")
hum=char and char:FindFirstChildOfClass("Humanoid")
if not (hrp and hum) then
return false
end
carMerchant=findNearestCarMerchant()
distToMerchant=(carMerchant and (carMerchant:GetPivot().Position - hrp.Position).Magnitude) or math.huge
existingCarDist=(existingMain and (existingMain.Position - hrp.Position).Magnitude) or math.huge
end
if existingCar and existingSeat and existingMain and existingCarDist<=650 and existingCarDist < (distToMerchant - 40) and (not wantRedTruck or distToMerchant > 350) then
canReuseExistingCar=true
elseif carMerchant and CarMerchantDialogueFactory and distToMerchant<=800 then
local npcPivot=carMerchant:GetPivot().Position
StatusTextOverride="Going to Boat NPC..."
local walkTimeout=math.clamp(distToMerchant / 20 + 15,25,50)
localLandMoveTo(npcPivot + Vector3.new(0,1.5,-4),3.0,walkTimeout)
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) then
return false
end
task.wait(0.2)
StatusTextOverride=wantRedTruck and "Spawning Red Truck..." or "Spawning Boat at NPC..."
pcall(function()
local dlg=CarMerchantDialogueFactory({
npc_id="npc_car_merchant",
player=LocalPlayer,
npc_model=carMerchant,
})
local page4=dlg and dlg.pages and dlg.pages[4]
if page4 and page4.actions then
local chosenAct=nil
if wantRedTruck then
for _,act in ipairs(page4.actions) do
if type(act)=="table" and act.on_select and string.find(string.lower(tostring(act.text or "")),"red truck",1,true) then
chosenAct=act
break
end
end
if not chosenAct and page4.actions[2] and page4.actions[2].on_select then
chosenAct=page4.actions[2]
end
end
if not chosenAct and page4.actions[1] and page4.actions[1].on_select then
chosenAct=page4.actions[1]
end
if chosenAct and chosenAct.on_select then
chosenAct.on_select()
end
end
end)
task.wait(0.65)
if wantRedTruck then
local checkCars=workspace:FindFirstChild("Cars")
local checkMyCar=checkCars and checkCars:FindFirstChild(tostring(LocalPlayer.UserId))
if not checkMyCar or not isModelRedTruck(checkMyCar) then
pcall(function()
local dlg=CarMerchantDialogueFactory({
npc_id="npc_car_merchant",
player=LocalPlayer,
npc_model=carMerchant,
})
local page4=dlg and dlg.pages and dlg.pages[4]
if page4 and page4.actions and page4.actions[1] and page4.actions[1].on_select then
page4.actions[1].on_select()
end
end)
task.wait(0.5)
end
end
end
end
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) then
return false
end
carsFolder=workspace:FindFirstChild("Cars")
local myCar=carsFolder and carsFolder:FindFirstChild(tostring(LocalPlayer.UserId))
local dseat=myCar and myCar:FindFirstChild("DSeat")
local main=myCar and myCar:FindFirstChild("Main")
local maxAllowedCarDist=(hrp.Position.X > 7000) and 2500 or 340
if
not (myCar and dseat and main)
or (dseat.Occupant~=hum and (
(main.Position - hrp.Position).Magnitude > maxAllowedCarDist
or (hrp.Position.X > 7000 and main.Position.X<=7000)
or (hrp.Position.X<=7000 and main.Position.X > 7000)
))
then
if hrp.Position.X<=7000 and Vector3.new(destPos.X - hrp.Position.X,0,destPos.Z - hrp.Position.Z).Magnitude > 450 then
pcall(function()
local bpCtrl=Client.GetController("BackpackController")
if bpCtrl and bpCtrl.TeleportToSpawn and type(bpCtrl.TeleportToSpawn.Fire)=="function" then
bpCtrl.TeleportToSpawn:Fire()
end
end)
task.wait(0.35)
return false
end
return localLandMoveTo(destPos,stopDistance,maxTimeout,finalCFrame)
end
if dseat.Occupant~=hum then
StatusTextOverride="Boarding Boat..."
if FishingController:GetState()~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true or HoldingCast then
forceResetFishingState()
end
local function tryBoardCarSeat(carMdl: Instance,seatPart: VehicleSeat)
local dseatPrompt=seatPart:FindFirstChildWhichIsA("ProximityPrompt",true)
for _,p in ipairs(carMdl:GetDescendants()) do
if p:IsA("ProximityPrompt") and p~=dseatPrompt then
p.Enabled=false
end
end
if dseatPrompt then
dseatPrompt.Enabled=true
dseatPrompt.RequiresLineOfSight=false
dseatPrompt.MaxActivationDistance=22
dseatPrompt.HoldDuration=0.25
end
pcall(function()
seatPart.Disabled=false
end)
local savedSwimRoot=SwimmingController and SwimmingController.Root
if SwimmingController then
SwimmingController.Root=nil
if SwimmingController.Object then
SwimmingController.Object.Enabled=false
end
end
local seatDist=(seatPart.Position - hrp.Position).Magnitude
local seatWalkTimeout=math.clamp(seatDist / 18 + 14,18,50)
localLandMoveTo(seatPart.Position + Vector3.new(0,2.5,0),2.0,seatWalkTimeout)
task.wait(0.12)
if seatPart.Parent and hrp and hrp.Parent and (seatPart.Position - hrp.Position).Magnitude > 12 then
local safeStartY=math.max(hrp.Position.Y,seatPart.Position.Y + 4.0,9.0)
local glideCur=Vector3.new(hrp.Position.X,safeStartY,hrp.Position.Z)
local glideTarget=Vector3.new(seatPart.Position.X,math.max(seatPart.Position.Y + 3.0,8.5),seatPart.Position.Z)
local gStart=os.clock()
while (glideCur - glideTarget).Magnitude > 4.0 and (os.clock() - gStart) < 20 do
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) or not hrp.Parent or not seatPart.Parent then
break
end
local gdt=RunService.Heartbeat:Wait()
local diffG=glideTarget - glideCur
if diffG.Magnitude<=4.0 then
break
end
local stepG=math.min(diffG.Magnitude,24 * math.clamp(gdt,0.005,0.06))
glideCur=glideCur + diffG.Unit * stepG
hrp.CFrame=CFrame.lookAt(glideCur,glideTarget)
hrp.AssemblyLinearVelocity=diffG.Unit * 24
hrp.AssemblyAngularVelocity=Vector3.zero
end
task.wait(0.1)
end
for attempt=1,4 do
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) or seatPart.Occupant==hum then
break
end
if FishingController:GetState()~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true or HoldingCast then
forceResetFishingState()
end
if ProximityPromptLock then
pcall(function()
ProximityPromptLock.SetLocked("FishingController",false)
ProximityPromptLock.SetLocked("Dialogue",false)
ProximityPromptLock.SetLocked("InteractiveTrigger",false)
end)
end
ProximityPromptService.Enabled=true
pcall(function()
seatPart.Disabled=false
hrp.Anchored=false
hum.PlatformStand=false
hum:SetStateEnabled(Enum.HumanoidStateType.Seated,true)
hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,true)
end)
hrp.CFrame=seatPart.CFrame * CFrame.new(0,2.2,0)
hrp.AssemblyLinearVelocity=Vector3.zero
if dseatPrompt then
pcall(function()
dseatPrompt:InputHoldBegin()
end)
task.wait(0.32)
pcall(function()
dseatPrompt:InputHoldEnd()
end)
task.wait(0.2)
if seatPart.Occupant~=hum and fireproximityprompt then
pcall(fireproximityprompt,dseatPrompt)
task.wait(0.2)
end
end
if seatPart.Occupant~=hum then
pcall(function()
seatPart:Sit(hum)
end)
task.wait(0.2)
end
end
if SwimmingController then
SwimmingController.Root=hrp or savedSwimRoot
end
end
tryBoardCarSeat(myCar,dseat)
if dseat.Occupant~=hum and not ScriptCleanedUp and ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)==myMoveEpoch) and hrp.Position.X<=7000 then
local retryMerchant=findNearestCarMerchant()
if retryMerchant and CarMerchantDialogueFactory and (retryMerchant:GetPivot().Position - hrp.Position).Magnitude<=420 then
StatusTextOverride="Re-spawning Boat at NPC..."
local npcPos=retryMerchant:GetPivot().Position
localLandMoveTo(npcPos + Vector3.new(0,1.5,-4),3.0,25)
task.wait(0.15)
pcall(function()
local dlg=CarMerchantDialogueFactory({
npc_id="npc_car_merchant",
player=LocalPlayer,
npc_model=retryMerchant,
})
local page4=dlg and dlg.pages and dlg.pages[4]
if page4 and page4.actions and page4.actions[1] and page4.actions[1].on_select then
page4.actions[1].on_select()
end
end)
task.wait(0.6)
carsFolder=workspace:FindFirstChild("Cars")
myCar=carsFolder and carsFolder:FindFirstChild(tostring(LocalPlayer.UserId))
dseat=myCar and myCar:FindFirstChild("DSeat")
main=myCar and myCar:FindFirstChild("Main")
if myCar and dseat and main then
tryBoardCarSeat(myCar,dseat)
end
end
end
end
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) then
return false
end
if not (myCar and dseat and main) or dseat.Occupant~=hum then
if hrp.Position.X<=7000 and Vector3.new(destPos.X - hrp.Position.X,0,destPos.Z - hrp.Position.Z).Magnitude > 450 then
LastQuestStepTime=os.clock() + 6
return false
end
return localLandMoveTo(destPos,stopDistance,nil,finalCFrame)
end
StatusTextOverride="Sailing to Island..."
task.wait(0.1)
local carState=findCarHeartbeatState(myCar)
local origCarCollide={}
for _,p in ipairs(myCar:GetDescendants()) do
if p:IsA("BasePart") then
origCarCollide[p]=p.CanCollide
p.CanCollide=false
end
end
local origCharCollide={}
if char then
for _,p in ipairs(char:GetDescendants()) do
if p:IsA("BasePart") then
origCharCollide[p]=p.CanCollide
p.CanCollide=false
end
end
end
local sailSteppedConn=RunService.Stepped:Connect(function()
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) then
return
end
if myCar and myCar.Parent then
for _,p in ipairs(myCar:GetDescendants()) do
if p:IsA("BasePart") then
p.CanCollide=false
end
end
end
local curChar=LocalPlayer.Character
if curChar then
for _,p in ipairs(curChar:GetDescendants()) do
if p:IsA("BasePart") then
p.CanCollide=false
end
end
end
end)
local boatSpeed=(carState and tonumber(carState.Speed)) or tonumber(myCar:GetAttribute("Speed")) or 45
local totalDist=Vector3.new(destPos.X - main.Position.X,0,destPos.Z - main.Position.Z).Magnitude
local minSailTimeout=math.max(45,(totalDist / math.max(boatSpeed,25)) + 30)
local sailTimeout=math.max(maxTimeout or 0,minSailTimeout)
local sailStart=os.clock()
local lastProgressPos=main.Position
local lastProgressClock=sailStart
local alignPos=main:FindFirstChildOfClass("AlignPosition")
local alignOri=main:FindFirstChildOfClass("AlignOrientation")
if alignPos then
alignPos.ApplyAtCenterOfMass=true
alignPos.Name="_SerennityAlignPos"
end
if alignOri then
alignOri.Name="_SerennityAlignOri"
end
local sailTargetPos=destPos
if destPos.X > 7000 and destPos.Y > 8 then
local approachVec=Vector3.new(main.Position.X - destPos.X,0,main.Position.Z - destPos.Z)
if approachVec.Magnitude > 28 then
local shoreApproach=destPos + approachVec.Unit * 20
sailTargetPos=Vector3.new(shoreApproach.X,destPos.Y,shoreApproach.Z)
end
end
while os.clock() - sailStart < sailTimeout do
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) or not (myCar.Parent and main.Parent and dseat.Parent) then
break
end
local delta=Vector3.new(sailTargetPos.X - main.Position.X,0,sailTargetPos.Z - main.Position.Z)
if delta.Magnitude<=16 then
break
end
if dseat.Occupant~=hum then
if (main.Position - hrp.Position).Magnitude<=120 then
local dseatPrompt=dseat:FindFirstChildWhichIsA("ProximityPrompt",true)
hrp.CFrame=dseat.CFrame * CFrame.new(0,2.5,0)
hrp.AssemblyLinearVelocity=Vector3.zero
if dseatPrompt and fireproximityprompt then
pcall(fireproximityprompt,dseatPrompt)
end
task.wait(0.2)
end
if dseat.Occupant~=hum then
break
end
end
if not carState then
carState=findCarHeartbeatState(myCar)
end
local preWaitPos=main.Position
local dt=RunService.Heartbeat:Wait()
if not (myCar.Parent and main.Parent) then
break
end
delta=Vector3.new(sailTargetPos.X - main.Position.X,0,sailTargetPos.Z - main.Position.Z)
if delta.Magnitude<=16 then
break
end
local dir=delta.Unit
local targetAngle=math.atan2(-dir.X,-dir.Z)
local curSpeed=(carState and tonumber(carState.Speed)) or boatSpeed
local stepLead=main.Position + dir * math.min(delta.Magnitude,curSpeed * 0.55)
local targetY=(carState and tonumber(carState.TargetY)) or main.Position.Y
if carState then
carState.HullSize=Vector3.zero
carState.TargetAngle=targetAngle
carState.TargetPosition=Vector3.new(stepLead.X,targetY,stepLead.Z)
end
if alignOri and alignOri:IsA("AlignOrientation") then
alignOri.CFrame=CFrame.Angles(0,targetAngle,0)
end
if alignPos and alignPos:IsA("AlignPosition") then
alignPos.Position=Vector3.new(stepLead.X,targetY,stepLead.Z)
end
local clampedDt=math.clamp(dt,0.016,0.08)
local expectedStep=curSpeed * clampedDt
local frameMoved=Vector3.new(main.Position.X - preWaitPos.X,0,main.Position.Z - preWaitPos.Z).Magnitude
if (not carState) or (carState.TargetPosition==nil) or (frameMoved < (expectedStep * 0.65)) then
local stepAdvance=math.min(delta.Magnitude,expectedStep)
local nextPos=Vector3.new(
main.Position.X + dir.X * stepAdvance,
targetY,
main.Position.Z + dir.Z * stepAdvance
)
local nextCF=CFrame.new(nextPos) * CFrame.Angles(0,targetAngle,0)
main.CFrame=nextCF
main.AssemblyLinearVelocity=dir * curSpeed
main.AssemblyAngularVelocity=Vector3.zero
if carState then
carState.TargetPosition=nextPos
end
if alignPos and alignPos:IsA("AlignPosition") then
alignPos.Position=nextPos
end
end
end
if main and main.Parent then
local stopY=(carState and tonumber(carState.TargetY)) or main.Position.Y
local stopPos=Vector3.new(main.Position.X,stopY,main.Position.Z)
if carState then
carState.TargetPosition=stopPos
end
if alignPos and alignPos:IsA("AlignPosition") then
alignPos.Position=stopPos
end
main.AssemblyLinearVelocity=Vector3.zero
main.AssemblyAngularVelocity=Vector3.zero
end
local preDismountSwimRoot=SwimmingController and SwimmingController.Root
if SwimmingController then
SwimmingController.Root=nil
if SwimmingController.Object then
SwimmingController.Object.Enabled=false
end
end
if hum and hum.Parent then
pcall(function()
if dseat then
dseat.Disabled=true
end
end)
hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,true)
hum.Jump=true
hum:ChangeState(Enum.HumanoidStateType.Jumping)
hum.Sit=false
local seatWeld=dseat and dseat:FindFirstChild("SeatWeld")
if seatWeld then
pcall(function()
seatWeld:Destroy()
end)
end
task.wait(0.25)
pcall(function()
if dseat then
dseat.Disabled=false
end
end)
end
pcall(function()
if alignPos and alignPos.Parent then
alignPos.Name="AlignPosition"
end
if alignOri and alignOri.Parent then
alignOri.Name="AlignOrientation"
end
end)
if sailSteppedConn then
sailSteppedConn:Disconnect()
end
for p,canCol in pairs(origCarCollide) do
if p and p.Parent then
p.CanCollide=canCol
end
end
for p,canCol in pairs(origCharCollide) do
if p and p.Parent then
p.CanCollide=canCol
end
end
if SwimmingController and not SwimmingController.Root then
SwimmingController.Root=hrp or preDismountSwimRoot
end
if ScriptCleanedUp or ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch) then
return false
end
if hrp and hrp.Parent and hrp.Position.X<=7000 and Vector3.new(destPos.X - hrp.Position.X,0,destPos.Z - hrp.Position.Z).Magnitude > 450 then
pcall(function()
local bpCtrl=Client.GetController("BackpackController")
if bpCtrl and bpCtrl.TeleportToSpawn and type(bpCtrl.TeleportToSpawn.Fire)=="function" then
bpCtrl.TeleportToSpawn:Fire()
end
end)
task.wait(0.35)
return false
end
return localLandMoveTo(destPos,stopDistance,nil,finalCFrame)
end
local function smoothMoveTo(destPos: Vector3,stopDistance: number,maxTimeout: number?,finalCFrame: CFrame?)
for _,old in ipairs(workspace:GetChildren()) do
if old.Name=="SerennitySpeedBoat" then
pcall(function()
old:Destroy()
end)
end
end
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if not hrp then
return false
end
local totalDist=(destPos - hrp.Position).Magnitude
local isLongTravel=totalDist > 550
if isLongTravel then
return spawnAndTravelWithNpcBoat(destPos,stopDistance,maxTimeout,finalCFrame)
end
return localLandMoveTo(destPos,stopDistance,maxTimeout,finalCFrame)
end
local function findNearestFishSeller(): BasePart?
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if not hrp then
return nil
end
local function scanLoadedSellers(): (BasePart?,number)
local bestPart=nil
local bestDist=math.huge
for _,inst in ipairs(CollectionService:GetTagged("Interactive")) do
if inst:GetAttribute("InteractiveId")=="npc_fish_seller" or string.find(inst.Name,"npc_fish_seller") then
local part=inst:IsA("Model") and (inst:FindFirstChild("HumanoidRootPart") or inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")) or (inst:IsA("BasePart") and inst or nil)
if part then
local dist=(part.Position - hrp.Position).Magnitude
if dist < bestDist then
bestDist=dist
bestPart=part
end
end
end
end
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
if islandsFolder then
for _,islModel in ipairs(islandsFolder:GetChildren()) do
local inter=islModel:FindFirstChild("Interactives")
if inter then
for _,desc in ipairs(inter:GetChildren()) do
if desc:GetAttribute("InteractiveId")=="npc_fish_seller" or string.find(desc.Name,"npc_fish_seller") then
local part=desc:IsA("Model") and (desc:FindFirstChild("HumanoidRootPart") or desc.PrimaryPart or desc:FindFirstChildWhichIsA("BasePart")) or (desc:IsA("BasePart") and desc or nil)
if part then
local dist=(part.Position - hrp.Position).Magnitude
if dist < bestDist then
bestDist=dist
bestPart=part
end
end
end
end
end
end
end
return bestPart,bestDist
end
local bestPart,bestDist=scanLoadedSellers()
if not bestPart or bestDist > 350 then
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
if islandsFolder then
local bestSpPos=nil
local bestSpDist=math.huge
for _,islModel in ipairs(islandsFolder:GetChildren()) do
local spPos=getIslandSpawnPosition(islModel)
if spPos then
local d=(spPos - hrp.Position).Magnitude
if d < bestSpDist then
bestSpDist=d
bestSpPos=spPos
end
end
end
if bestSpPos and bestSpDist<=850 then
safeRequestStream(bestSpPos,3)
bestPart,bestDist=scanLoadedSellers()
end
end
end
return bestPart
end
local function findQuestNpcPart(npcId: string,targetIsland: string): BasePart?
for _,inst in ipairs(CollectionService:GetTagged("Interactive")) do
if inst.Name==npcId or inst:GetAttribute("InteractiveId")==npcId then
local part=inst:IsA("Model") and (inst:FindFirstChild("HumanoidRootPart") or inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")) or (inst:IsA("BasePart") and inst or nil)
if part then
return part
end
end
end
local islandFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands") and workspace.World.Islands:FindFirstChild(targetIsland)
local inter=islandFolder and islandFolder:FindFirstChild("Interactives")
local model=inter and inter:FindFirstChild(npcId)
if model then
return model:IsA("Model") and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")) or (model:IsA("BasePart") and model or nil)
end
return nil
end
do
local CastMapGuardMod=nil
local WaterBodyMod=nil
pcall(function()
CastMapGuardMod=require(ReplicatedStorage.Shared.Lib.CastMapGuard)
WaterBodyMod=require(ReplicatedStorage.Shared.WaterBody)
end)
local envRayParams=RaycastParams.new()
envRayParams.FilterType=Enum.RaycastFilterType.Include
envRayParams.RespectCanCollide=true
local function getEnvRayParams(): RaycastParams
local filterList={}
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
local raidSlotsFolder=workspace:FindFirstChild("RaidSlots")
local oceanFolder=workspace:FindFirstChild("Ocean")
if islandsFolder then
table.insert(filterList,islandsFolder)
end
if raidSlotsFolder then
table.insert(filterList,raidSlotsFolder)
end
if oceanFolder then
table.insert(filterList,oceanFolder)
end
if workspace.Terrain then
table.insert(filterList,workspace.Terrain)
end
envRayParams.FilterDescendantsInstances=filterList
return envRayParams
end
local function isCastDirectionClear(originPos: Vector3,lookDir: Vector3,islandId: string?): boolean
local horiz=Vector3.new(lookDir.X,0,lookDir.Z)
if horiz.Magnitude < 0.001 then
return false
end
local unitDir=horiz.Unit
local rParams=getEnvRayParams()
local nearRay10=workspace:Raycast(originPos + unitDir * 10 + Vector3.new(0,35,0),Vector3.new(0,-70,0),rParams)
if nearRay10 then
local inst10=nearRay10.Instance
local mat10=inst10.Material
local name10=string.lower(inst10.Name)
local isDock10=(mat10==Enum.Material.WoodPlanks or mat10==Enum.Material.Wood)
or (string.find(name10,"dock")~=nil)
or (string.find(name10,"pier")~=nil)
or (string.find(name10,"bridge")~=nil)
if isDock10 or nearRay10.Position.Y > (originPos.Y + 0.5) then
return false
end
end
for _,nearDist in ipairs({ 18,24 }) do
local fp=originPos + unitDir * nearDist
local ray=workspace:Raycast(fp + Vector3.new(0,35,0),Vector3.new(0,-70,0),rParams)
if ray then
local hitInst=ray.Instance
local hitName=hitInst.Name
local hitY=ray.Position.Y
local mat=hitInst.Material
if mat==Enum.Material.WoodPlanks or mat==Enum.Material.Wood then
return false
end
if not (hitY<=4.8 or string.find(hitName,"Plane") or string.find(hitName,"Water")) then
return false
end
end
end
if CastMapGuardMod and CastMapGuardMod.IsBlocked then
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
local waterY=(Catalog and Catalog.Island and Catalog.Island.GetWaterY and Catalog.Island.GetWaterY(islandId or "")) or 0
local dummyRoot={ Position=originPos }
local baseAng=math.atan2(unitDir.Z,unitDir.X)
for _,dist in ipairs({ 28,34,40,46 }) do
local tx=originPos.X + unitDir.X * dist
local tz=originPos.Z + unitDir.Z * dist
local ty=(WaterBodyMod and WaterBodyMod.SurfaceY and WaterBodyMod.SurfaceY(tx,tz)) or waterY
if CastMapGuardMod.IsBlocked(dummyRoot,Vector3.new(tx,ty,tz),islandsFolder) then
return false
end
end
for _,coneOff in ipairs({ -6,6 }) do
local ang=baseAng + math.rad(coneOff)
local cDir=Vector3.new(math.cos(ang),0,math.sin(ang))
local tx=originPos.X + cDir.X * 35
local tz=originPos.Z + cDir.Z * 35
local ty=(WaterBodyMod and WaterBodyMod.SurfaceY and WaterBodyMod.SurfaceY(tx,tz)) or waterY
if CastMapGuardMod.IsBlocked(dummyRoot,Vector3.new(tx,ty,tz),islandsFolder) then
return false
end
end
end
return true
end
local FastTravelPortalFallbacks={
island_starter=Vector3.new(-113.89,13.40,322.07),
island_jungle=Vector3.new(-1206.61,11.44,-138.11),
island_desert=Vector3.new(-31.66,12.46,-1066.71),
island_snow=Vector3.new(1246.92,12.21,-312.91),
island_volcano=Vector3.new(1876.96,14.52,1054.35),
island_fossil=Vector3.new(-570.04,15.02,2297.42),
island_lotus=Vector3.new(1140.33,15.19,2381.94),
}
local CarMerchantFallbacks={
island_starter=Vector3.new(-37.41,11.09,305.89),
island_jungle=Vector3.new(-1161.10,10.82,-61.94),
island_desert=Vector3.new(-44.13,10.13,-935.37),
island_snow=Vector3.new(1171.72,9.38,-266.49),
island_volcano=Vector3.new(1772.52,9.18,1069.34),
island_fossil=Vector3.new(-543.17,10.55,2172.28),
island_lotus=Vector3.new(1180.80,11.91,2392.69),
}
local cachedIslandObstacles: { [string]: { builtAt: number,points: { { x: number,z: number,r: number,isPortal: boolean } },nonQueryParts: { BasePart } } }={}
local function getIslandObstacleCache(islandId: string?)
local key=(islandId and islandId~="") and islandId or "_all"
local now=os.clock()
local existing=cachedIslandObstacles[key]
if existing and (now - existing.builtAt) < 30 then
return existing
end
local points={}
local nonQueryParts={}
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
local folder=(islandId and islandId~="" and islandsFolder) and islandsFolder:FindFirstChild(islandId) or islandsFolder
if folder then
for _,d in ipairs(folder:GetDescendants()) do
if d:IsA("Model") then
local lname=string.lower(d.Name)
if string.find(lname,"fast_travel") or string.find(lname,"portal") then
local ok,bbCf=pcall(function()
return select(1,d:GetBoundingBox())
end)
local piv=ok and bbCf and bbCf.Position or nil
if piv then
table.insert(points,{ x=piv.X,z=piv.Z,r=18,isPortal=true })
end
end
elseif d:IsA("ProximityPrompt") and d.Enabled then
local p=d.Parent
local pos=nil
pcall(function()
pos=(p and p:IsA("BasePart") and p.Position)
or (p and p:IsA("Attachment") and p.WorldPosition)
or (p and p:IsA("Model") and select(1,p:GetBoundingBox()).Position)
end)
if pos then
local full=string.lower(d:GetFullName())
local isPortal=(string.find(full,"fast_travel")~=nil) or (string.find(full,"portal")~=nil)
table.insert(points,{ x=pos.X,z=pos.Z,r=isPortal and 18 or 13,isPortal=isPortal })
end
elseif d:IsA("BasePart") and d.CanCollide and not d.CanQuery then
table.insert(nonQueryParts,d)
end
end
end
local entry={
builtAt=now,
points=points,
nonQueryParts=nonQueryParts,
}
cachedIslandObstacles[key]=entry
return entry
end
local function isSpotBlockedByPortalOrNpc(standPos: Vector3,islandId: string?,includeNpcs: boolean?): boolean
for _,pPos in pairs(FastTravelPortalFallbacks) do
local dx=standPos.X - pPos.X
local dz=standPos.Z - pPos.Z
if math.sqrt(dx * dx + dz * dz) < 22 then
return true
end
end
local obsCache=getIslandObstacleCache(islandId)
if obsCache then
for _,pt in ipairs(obsCache.points) do
if pt.isPortal or includeNpcs then
local dx=standPos.X - pt.x
local dz=standPos.Z - pt.z
if math.sqrt(dx * dx + dz * dz) < pt.r then
return true
end
end
end
for _,d in ipairs(obsCache.nonQueryParts) do
if d and d.Parent then
local rel=d.CFrame:PointToObjectSpace(standPos)
local half=d.Size * 0.5
if math.abs(rel.X)<=(half.X + 3.5) and math.abs(rel.Y)<=(half.Y + 5.0) and math.abs(rel.Z)<=(half.Z + 3.5) then
return true
end
end
end
end
if includeNpcs then
for _,mPos in pairs(CarMerchantFallbacks) do
local dx=standPos.X - mPos.X
local dz=standPos.Z - mPos.Z
if math.sqrt(dx * dx + dz * dz) < 16 then
return true
end
end
local carsFolder=workspace:FindFirstChild("Cars")
if carsFolder then
for _,carMdl in ipairs(carsFolder:GetChildren()) do
local dseat=carMdl:FindFirstChild("DSeat") or carMdl:FindFirstChild("Main")
if dseat and dseat:IsA("BasePart") then
local dx=standPos.X - dseat.Position.X
local dz=standPos.Z - dseat.Position.Z
if math.sqrt(dx * dx + dz * dz) < 16 then
return true
end
end
end
end
local dailyFallbacks=_G.AutoFishConfig and _G.AutoFishConfig._dailyNpcFallbacks
local dailyNpcPos=(type(dailyFallbacks)=="table" and islandId) and dailyFallbacks[islandId] or nil
if dailyNpcPos and (standPos - dailyNpcPos).Magnitude < 16 then
return true
end
for _,iq in ipairs(IslandQuestOrder) do
if iq.npcFallbackPos and (standPos - iq.npcFallbackPos).Magnitude < 12 then
return true
end
end
for _,rq in ipairs(RodQuestOrder) do
if (rq.npcFallbackPos and (rq.npcFallbackPos - standPos).Magnitude < 12)
or (rq.turnInNpcFallbackPos and (rq.turnInNpcFallbackPos - standPos).Magnitude < 12)
then
return true
end
end
end
return false
end
_G.AutoFishConfig._isCastDirectionClear=isCastDirectionClear
_G.AutoFishConfig._getEnvRayParams=getEnvRayParams
_G.AutoFishConfig._isSpotBlockedByPortalOrNpc=isSpotBlockedByPortalOrNpc
end
local function findIslandShoreFishingSpot(islandId: string): (Vector3?,Vector3?)
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
local folder=islandsFolder and islandsFolder:FindFirstChild(islandId)
local spPos=getIslandSpawnPosition(folder)
if not spPos then
return nil,nil
end
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if hrp and (spPos - hrp.Position).Magnitude > 220 then
if not spawnAndTravelWithNpcBoat(spPos + Vector3.new(0,3,0),14,nil) then
return nil,nil
end
task.wait(0.25)
spPos=getIslandSpawnPosition(folder) or spPos
end
safeRequestStream(spPos,4)
spPos=getIslandSpawnPosition(folder) or spPos
local centerPos=nil
for _,m in pairs(IslandMarkerController._markers or {}) do
if m.IslandId==islandId then
centerPos=Vector3.new(m.CenterX,spPos.Y,m.CenterZ)
break
end
end
if not centerPos then
centerPos=spPos - Vector3.new(0,0,-50)
end
local outVec=Vector3.new(spPos.X - centerPos.X,0,spPos.Z - centerPos.Z)
local baseOutDir=(outVec.Magnitude > 0.01) and outVec.Unit or Vector3.new(0,0,-1)
local baseAngle=math.atan2(baseOutDir.Z,baseOutDir.X)
local isClearFn=_G.AutoFishConfig and _G.AutoFishConfig._isCastDirectionClear
local getEnvParamsFn=_G.AutoFishConfig and _G.AutoFishConfig._getEnvRayParams
local isSpotBlockedFn=_G.AutoFishConfig and _G.AutoFishConfig._isSpotBlockedByPortalOrNpc
local rParams=(type(getEnvParamsFn)=="function") and getEnvParamsFn() or nil
local angleOffsets={ 0,-15,15,-30,30,-45,45,-60,60,-75,75,-90,90,-110,110,-130,130,-150,150,-165,165,180 }
local aimOffsets360={ 0,-15,15,-30,30,-45,45,-60,60,-75,75,-90,90,-110,110,-135,135,-160,160,180 }
local fallbackSpot=nil
local fallbackDir=baseOutDir
local lastYieldClock=os.clock()
for _,degOff in ipairs(angleOffsets) do
if os.clock() - lastYieldClock > 0.012 then
task.wait()
lastYieldClock=os.clock()
end
local ang=baseAngle + math.rad(degOff)
local rayDir=Vector3.new(math.cos(ang),0,math.sin(ang))
local lastLandPos=spPos
local lastLandDist=0
local hadLandStep=false
for d=0,320,6 do
local p=Vector3.new(spPos.X,lastLandPos.Y,spPos.Z) + rayDir * d
local ray=if rParams
then workspace:Raycast(p + Vector3.new(0,45,0),Vector3.new(0,-90,0),rParams)
else workspace:Raycast(p + Vector3.new(0,45,0),Vector3.new(0,-90,0))
local isWater=false
if not ray then
isWater=true
else
local hitInst=ray.Instance
local hitName=hitInst.Name
local hitY=ray.Position.Y
local mat=hitInst.Material
local lowerName=string.lower(hitName)
local lowerParent=hitInst.Parent and string.lower(hitInst.Parent.Name) or ""
local isWoodenDockOrProp=(mat==Enum.Material.WoodPlanks or mat==Enum.Material.Wood)
or (string.find(lowerName,"dock")~=nil)
or (string.find(lowerName,"pier")~=nil)
or (string.find(lowerName,"bridge")~=nil)
or (string.find(lowerName,"crate")~=nil)
or (string.find(lowerName,"barrel")~=nil)
or (string.find(lowerParent,"dock")~=nil)
or (string.find(lowerParent,"pier")~=nil)
or (string.find(lowerParent,"bridge")~=nil)
if hitY<=4.5 or string.find(hitName,"Plane") or string.find(hitName,"Water") then
isWater=true
elseif isWoodenDockOrProp or hitY > (spPos.Y + 22) then
hadLandStep=false
elseif ray.Normal.Y>=0.55 then
lastLandPos=Vector3.new(p.X,hitY,p.Z)
lastLandDist=d
hadLandStep=true
elseif hadLandStep and (d - lastLandDist)<=18 then
hadLandStep=true
else
hadLandStep=false
end
end
if isWater and hadLandStep then
local standPos=lastLandPos + Vector3.new(0,3,0)
local blockedByPortal=(type(isSpotBlockedFn)=="function") and isSpotBlockedFn(standPos,islandId,false) or false
local tooCloseToNpc=(type(isSpotBlockedFn)=="function") and isSpotBlockedFn(standPos,islandId,true) or false
local clearAimDir=nil
if type(isClearFn)=="function" then
for _,aimOff in ipairs(aimOffsets360) do
local aimAng=ang + math.rad(aimOff)
local aimDir=Vector3.new(math.cos(aimAng),0,math.sin(aimAng))
if isClearFn(standPos,aimDir,islandId) then
clearAimDir=aimDir
break
end
end
else
clearAimDir=rayDir
end
if clearAimDir and not blockedByPortal then
if not fallbackSpot then
fallbackSpot=standPos
fallbackDir=clearAimDir
end
if not tooCloseToNpc then
return standPos,clearAimDir
end
end
hadLandStep=false
end
end
end
local finalSpot=fallbackSpot or (spPos + Vector3.new(0,3,0))
if type(isClearFn)=="function" and not isClearFn(finalSpot,fallbackDir,islandId) then
for _,aimOff in ipairs(aimOffsets360) do
local aimAng=baseAngle + math.rad(aimOff)
local aimDir=Vector3.new(math.cos(aimAng),0,math.sin(aimAng))
if isClearFn(finalSpot,aimDir,islandId) then
fallbackDir=aimDir
break
end
end
end
return finalSpot,fallbackDir
end
local function waitUntilFishingIdle(maxWaitSec: number?)
local myMoveEpoch=(_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch) or 0
if HoldingCast then
HoldingCast=false
fireInputAction("FishingPrimary",false)
end
local st=FishingController:GetState()
if st=="Throwing" or st=="Holding" then
fireInputAction("FishingPrimary",false)
pcall(function()
FishingPackets.FishCancel:Fire()
end)
elseif st=="Waiting" then
pcall(function()
FishingPackets.FishCancel:Fire()
end)
tapPrimaryInput()
end
local waitStart=os.clock()
local limit=maxWaitSec or 35
while not ScriptCleanedUp and ((_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)==myMoveEpoch) and (
FishingController:GetState()~="Idling"
or LocalPlayer:GetAttribute("IsFishing")==true
or LocalPlayer:GetAttribute("IsUsingSkill")==true
) and (os.clock() - waitStart < limit) do
StatusTextOverride="Waiting Fish End..."
local curState=FishingController:GetState()
if curState=="Throwing" or curState=="Holding" then
fireInputAction("FishingPrimary",false)
elseif curState=="Idling" and LocalPlayer:GetAttribute("IsFishing")==true and (os.clock() - waitStart > 1.5) then
pcall(function()
FishingPackets.FishCancel:Fire()
FishingPackets.FishLootConfirm:Fire()
end)
end
if LootController:IsFishingLootActive() then
pcall(function()
LootController:Reset()
FishingPackets.FishLootConfirm:Fire()
end)
end
if LootController.IsGrantLootActive and LootController:IsGrantLootActive() then
pcall(function()
if type(LootController._grantQueue)=="table" then
table.clear(LootController._grantQueue)
end
LootController:ResetGrant()
end)
end
task.wait(0.1)
end
if LootController:IsFishingLootActive() then
pcall(function()
LootController:Reset()
FishingPackets.FishLootConfirm:Fire()
end)
end
if LootController.IsGrantLootActive and LootController:IsGrantLootActive() then
pcall(function()
if type(LootController._grantQueue)=="table" then
table.clear(LootController._grantQueue)
end
LootController:ResetGrant()
end)
end
if FishingController:GetState()~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true then
forceResetFishingState()
end
task.wait(0.35)
end
local function performSellAll(isManual: boolean?)
if IsSelling or IsDoingQuest then
return
end
if _G.AutoFishConfig and type(_G.AutoFishConfig._isInRaidInstance)=="function" and _G.AutoFishConfig._isInRaidInstance() then
return
end
if not isManual and _G.AutoFishConfig and (_G.AutoFishConfig._sellBackoffUntil or 0) > os.clock() then
return
end
IsSelling=true
task.spawn(function()
local ok,err=pcall(function()
StatusTextOverride="Preparing to Sell..."
waitUntilFishingIdle(35)
pcall(function()
if LootController:IsFishingLootActive() then
LootController:Reset()
FishingPackets.FishLootConfirm:Fire()
LastFishCatchClock=os.clock()
end
end)
local sinceCatch=os.clock() - (LastFishCatchClock or 0)
if sinceCatch < 0.65 then
task.wait(math.clamp(0.65 - sinceCatch,0.1,0.65))
end
local function verifyAndLockProtectedFishBeforeSell(): boolean
local syncWaitStart=os.clock()
while IsSyncingLocks and (os.clock() - syncWaitStart < 10) do
task.wait(0.05)
end
if IsSyncingLocks then
if _G.AutoFishConfig then
_G.AutoFishConfig._sellBackoffUntil=os.clock() + 15
end
return false
end
StatusTextOverride="Locking Quest & Protected Fish..."
local _,syncOk=syncQuestFishLocks()
local checkPd=PlayerDataV2Controller:Fetch()
local checkFishes=checkPd and checkPd.Inventory and checkPd.Inventory.Fishes
local reqKeep=_G.AutoFishConfig and _G.AutoFishConfig._lastQuestKeepSet
if not syncOk or type(checkFishes)~="table" or type(reqKeep)~="table" then
warn("[K] Aborting SellAll: quest lock sync did not complete cleanly.")
if _G.AutoFishConfig then
_G.AutoFishConfig._sellBackoffUntil=os.clock() + 15
end
return false
end
local anyUnlockedQuestFish=false
for uid,keep in pairs(reqKeep) do
if keep and checkFishes[uid] and not checkFishes[uid].locked then
anyUnlockedQuestFish=true
break
end
end
if anyUnlockedQuestFish then
syncQuestFishLocks()
checkPd=PlayerDataV2Controller:Fetch() or checkPd
checkFishes=checkPd and checkPd.Inventory and checkPd.Inventory.Fishes or checkFishes
for uid,keep in pairs(reqKeep) do
if keep and checkFishes and checkFishes[uid] and not checkFishes[uid].locked then
warn("[K] Aborting SellAll: quest fish " .. tostring(uid) .. " is not locked yet!")
if _G.AutoFishConfig then
_G.AutoFishConfig._sellBackoffUntil=os.clock() + 15
end
return false
end
end
end
return true
end
if not verifyAndLockProtectedFishBeforeSell() then
return
end
local count,_,lockedCount,pd=getBagInfo()
if count<=lockedCount and not isManual then
return
end
local hasSellAnywhere=pd and pd.Entitlements and pd.Entitlements[SellConfig.SellAnywhereEntitlement]==true
if hasSellAnywhere then
if not verifyAndLockProtectedFishBeforeSell() then
return
end
StatusTextOverride="Selling Anywhere..."
local status,coins,soldCount=SellController:SellAllAnywhere()
if status==SellEnums.Status.Ok then
notify("Auto Sell",string.format("Sold %d fish for %s Coins!",soldCount or 0,formatNumber(coins or 0)),4)
end
task.wait(0.3)
else
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
local sellerPart=findNearestFishSeller()
if hrp and sellerPart then
local sellerDist=(sellerPart.Position - hrp.Position).Magnitude
if not isManual and sellerDist > 500 then
if _G.AutoFishConfig then
_G.AutoFishConfig._sellBackoffUntil=os.clock() + 15
end
return
end
local savedCFrame=hrp.CFrame
local savedPos=savedCFrame.Position
StatusTextOverride="Flying to Seller..."
smoothMoveTo(sellerPart.Position + Vector3.new(0,1.5,0),4,nil)
task.wait(0.35)
if not verifyAndLockProtectedFishBeforeSell() then
smoothMoveTo(savedPos,0.8,nil,savedCFrame)
return
end
StatusTextOverride="Selling Fish..."
local status,coins,soldCount=SellController:SellAll()
if status==SellEnums.Status.Busy or status==SellEnums.Status.OutOfRange then
localLandMoveTo(sellerPart.Position + Vector3.new(0,1.5,0),3.5,18)
task.wait(0.4)
if not verifyAndLockProtectedFishBeforeSell() then
smoothMoveTo(savedPos,0.8,nil,savedCFrame)
return
end
status,coins,soldCount=SellController:SellAll()
end
if status==SellEnums.Status.Ok then
notify("Serennity Auto Sell",string.format("Sold %d fish for %s Coins!",soldCount or 0,formatNumber(coins or 0)),4)
end
print(string.format("[K] AutoSell Result: status=%s, sold=%s, coins=%s",tostring(status),tostring(soldCount),tostring(coins)))
StatusTextOverride="Flying Back to Spot..."
smoothMoveTo(savedPos,0.8,nil,savedCFrame)
if hrp and hrp.Parent and (hrp.Position - savedPos).Magnitude<=25 then
hrp.CFrame=savedCFrame
hrp.AssemblyLinearVelocity=Vector3.zero
end
task.wait(0.25)
end
end
end)
if not ok then
warn("[K] performSellAll error:",err)
end
StatusTextOverride=nil
IsSelling=false
end)
end
_G.KvkPerformSellAll=performSellAll
do
local SnowFlowerCtrl=nil
local CollectSnowFlowerPacket=nil
local SkillGachaCtrl=nil
local UnitGachaCtrl=nil
local prereqGachaReqId=70000
local function getCollectSnowFlowerPacket()
if CollectSnowFlowerPacket and type(CollectSnowFlowerPacket.Fire)=="function" then
return CollectSnowFlowerPacket
end
pcall(function()
if not SnowFlowerCtrl then
SnowFlowerCtrl=Client.GetController("SnowFlowerController")
end
if SnowFlowerCtrl and debug and type(debug.getupvalues)=="function" then
for _,fn in pairs({ SnowFlowerCtrl.Refresh,SnowFlowerCtrl.OnStart }) do
if type(fn)=="function" then
local okU,ups=pcall(debug.getupvalues,fn)
if okU and type(ups)=="table" then
if type(ups[7])=="table" and type(ups[7].Fire)=="function" then
CollectSnowFlowerPacket=ups[7]
break
end
for _,uv in pairs(ups) do
if type(uv)=="table" and type(uv.Fire)=="function" and tostring(uv.Name or ""):find("SnowFlower") then
CollectSnowFlowerPacket=uv
break
end
end
end
end
if CollectSnowFlowerPacket then
break
end
end
end
end)
return CollectSnowFlowerPacket
end
local snowFlowerFailStreak=0
_G.AutoFishConfig._collectSnowFlowerNow=function(flowerPos: Vector3,spawnIdx: number?)
if IsDoingQuest or IsSelling or not flowerPos then
return
end
if _G.AutoFishConfig and type(_G.AutoFishConfig._isInRaidInstance)=="function" and _G.AutoFishConfig._isInRaidInstance() then
return
end
if (_G.AutoFishConfig and tonumber(_G.AutoFishConfig._snowFlowerBackoffUntil) or 0) > os.clock() then
return
end
IsDoingQuest=true
task.spawn(function()
local collectedOk=false
pcall(function()
local prePd=PlayerDataV2Controller:Fetch()
local preItems=prePd and prePd.Inventory and prePd.Inventory.Items or {}
local preEntry=preItems.snow_flower
local preFlowerCnt=(type(preEntry)=="number" and preEntry) or (type(preEntry)=="table" and tonumber(preEntry.count or preEntry.Count)) or 0
local preNextAt=(prePd and prePd.Quest and prePd.Quest.Current and prePd.Quest.Current.Progress and tonumber(prePd.Quest.Current.Progress.NextFlowerSpawnAt)) or 0
StatusTextOverride=string.format("Collecting Snow Flower #%s...",tostring(spawnIdx or 1))
notify("Lotus Island Quest",string.format("Flying to Snow Flower #%s (Rainbow Rain)...",tostring(spawnIdx or 1)),4)
waitUntilFishingIdle(25)
safeRequestStream(flowerPos,4)
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if not hrp then
return
end
local targetFlowerPos=flowerPos + Vector3.new(0,2.0,0)
if (hrp.Position - targetFlowerPos).Magnitude > 550 then
smoothMoveTo(targetFlowerPos,2.5,nil)
else
localLandMoveTo(targetFlowerPos,2.5,nil)
end
if hrp and hrp.Parent and (hrp.Position - targetFlowerPos).Magnitude > 18 and (hrp.Position - targetFlowerPos).Magnitude<=550 then
localLandMoveTo(targetFlowerPos,2.5,25)
end
task.wait(0.2)
if hrp and hrp.Parent and (hrp.Position - flowerPos).Magnitude<=28 then
local pkt=getCollectSnowFlowerPacket()
if pkt and type(pkt.Fire)=="function" then
pcall(function()
pkt:Fire()
end)
end
local spawnsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("SnowFlowerSpawns")
local spNode=spawnsFolder and spawnIdx and spawnsFolder:FindFirstChild(tostring(spawnIdx))
if spNode then
for _,desc in ipairs(spNode:GetDescendants()) do
if desc:IsA("ProximityPrompt") then
pcall(function()
desc:InputHoldBegin()
task.wait(0.2)
desc:InputHoldEnd()
end)
if typeof(fireproximityprompt)=="function" then
pcall(fireproximityprompt,desc)
end
end
end
end
task.wait(0.45)
end
local postPd=PlayerDataV2Controller:Fetch()
local postItems=postPd and postPd.Inventory and postPd.Inventory.Items or {}
local postEntry=postItems.snow_flower
local postFlowerCnt=(type(postEntry)=="number" and postEntry) or (type(postEntry)=="table" and tonumber(postEntry.count or postEntry.Count)) or 0
local postNextAt=(postPd and postPd.Quest and postPd.Quest.Current and postPd.Quest.Current.Progress and tonumber(postPd.Quest.Current.Progress.NextFlowerSpawnAt)) or 0
if postFlowerCnt > preFlowerCnt or postNextAt > preNextAt then
collectedOk=true
snowFlowerFailStreak=0
if _G.AutoFishConfig then
_G.AutoFishConfig._snowFlowerBackoffUntil=0
end
else
snowFlowerFailStreak += 1
if snowFlowerFailStreak>=2 and _G.AutoFishConfig then
_G.AutoFishConfig._snowFlowerBackoffUntil=os.clock() + 45
end
end
local nextQs=postPd and evaluateIslandQuestStatus(postPd)
if not (nextQs and nextQs.readyToCollectFlower) and not (nextQs and nextQs.readyToTurnIn) then
local shorePos,outDir=findIslandShoreFishingSpot("island_snow")
if shorePos and outDir and hrp and hrp.Parent then
local shoreCF=CFrame.lookAt(shorePos,shorePos + outDir)
StatusTextOverride="Returning to Snow Island Shore..."
smoothMoveTo(shorePos,1.2,nil,shoreCF)
if (hrp.Position - shorePos).Magnitude<=20 then
hrp.CFrame=shoreCF
hrp.AssemblyLinearVelocity=Vector3.zero
if _G.AutoFishConfig and type(_G.AutoFishConfig._markAtFishingShore)=="function" then
_G.AutoFishConfig._markAtFishingShore("island_snow",shorePos)
end
end
end
end
end)
StatusTextOverride=nil
IsDoingQuest=false
if collectedOk then
LastQuestStepTime=0
else
LastQuestStepTime=os.clock() + 6
end
end)
end
_G.AutoFishConfig._stepPrerequisiteGacha=function(pd,rqStatus,curState: string): boolean
if not (pd and rqStatus) or IsDoingQuest or IsSelling then
return false
end
local isBook=(rqStatus.needGachaBookNow==true)
local isUnit=(rqStatus.needGachaUnitNow==true)
if not (isBook or isUnit) then
return false
end
local curCoin=tonumber(pd.Coin) or 0
local nextCost=20000
local freeCredits=0
local srvNow=os.time()
pcall(function()
srvNow=workspace:GetServerTimeNow()
end)
if isBook then
local cycleStart=(pd.SkillGacha and tonumber(pd.SkillGacha.CoinCycleStartedAt)) or 0
local pulls=(pd.SkillGacha and tonumber(pd.SkillGacha.CoinPullCount)) or 0
if cycleStart > 0 and (srvNow - cycleStart)>=43200 then
pulls=0
end
nextCost=20000 + pulls * 5000
freeCredits=(pd.SkillGacha and tonumber(pd.SkillGacha.Credits)) or 0
elseif isUnit then
local cycleStart=(pd.UnitGacha and tonumber(pd.UnitGacha.CoinCycleStartedAt)) or 0
local pulls=(pd.UnitGacha and tonumber(pd.UnitGacha.CoinPullCount)) or 0
if cycleStart > 0 and (srvNow - cycleStart)>=43200 then
pulls=0
end
nextCost=50000 + pulls * 10000
freeCredits=(pd.UnitGacha and tonumber(pd.UnitGacha.Credits)) or 0
end
local batchTargetCoins=math.max(20000000,nextCost)
if curCoin>=batchTargetCoins or freeCredits > 0 then
if curState=="Idling" or curState=="Throwing" or curState=="Holding" then
IsDoingQuest=true
task.spawn(function()
local anyRollSucceeded=false
local ok,err=pcall(function()
if isBook and not SkillGachaCtrl then
SkillGachaCtrl=Client.GetController("SkillGachaController")
elseif isUnit and not UnitGachaCtrl then
UnitGachaCtrl=Client.GetController("UnitGachaController")
end
waitUntilFishingIdle(20)
while _G.AutoFishConfig and _G.AutoFishConfig.Enabled and _G.AutoFishConfig.AutoRodQuest do
local livePd=PlayerDataV2Controller:Fetch()
if not livePd then
break
end
local liveCoin=tonumber(livePd.Coin) or 0
local nowSrv=os.time()
pcall(function()
nowSrv=workspace:GetServerTimeNow()
end)
if isBook then
local reqB=rqStatus.questEntry.reqBook
local hasNow=if type(_G.AutoFishConfig._isBookOrHigherOwned)=="function"
then _G.AutoFishConfig._isBookOrHigherOwned(livePd,reqB)
else (((livePd.Inventory and livePd.Inventory.Books and tonumber(livePd.Inventory.Books[reqB])) or 0) > 0)
if hasNow then
anyRollSucceeded=true
break
end
local liveCycle=(livePd.SkillGacha and tonumber(livePd.SkillGacha.CoinCycleStartedAt)) or 0
local livePulls=(livePd.SkillGacha and tonumber(livePd.SkillGacha.CoinPullCount)) or 0
if liveCycle > 0 and (nowSrv - liveCycle)>=43200 then
livePulls=0
end
local liveCost=20000 + livePulls * 5000
local liveCreds=(livePd.SkillGacha and tonumber(livePd.SkillGacha.Credits)) or 0
if SkillGachaCtrl and SkillGachaCtrl.GetQuote then
local qOk,qRes=pcall(function()
return SkillGachaCtrl.GetQuote:Fire(1)
end)
if qOk and type(qRes)=="table" and qRes.ok then
liveCost=tonumber(qRes.coin_cost) or liveCost
liveCreds=tonumber(qRes.credits_available) or liveCreds
end
end
if liveCoin < liveCost and liveCreds<=0 then
break
end
if not (SkillGachaCtrl and SkillGachaCtrl.Pull) then
break
end
prereqGachaReqId += 1
StatusTextOverride=string.format("Batch Rolling Skill Gacha (%s Coins left)...",formatNumber(liveCoin))
local res=SkillGachaCtrl.Pull:Fire("Coin",1,prereqGachaReqId)
if res and res.ok and type(res.results)=="table" then
anyRollSucceeded=true
local gotTarget=false
for _,item in ipairs(res.results) do
if item.skill_id==reqB then
gotTarget=true
notify("Prerequisite Acquired!","Rolled required Skill Book: Taiji Hooking Art!",6)
end
end
if gotTarget then
break
end
else
break
end
elseif isUnit then
local reqU=rqStatus.questEntry.reqUnit
if findOwnedUnitUidById(livePd,reqU) then
anyRollSucceeded=true
break
end
local liveCycle=(livePd.UnitGacha and tonumber(livePd.UnitGacha.CoinCycleStartedAt)) or 0
local livePulls=(livePd.UnitGacha and tonumber(livePd.UnitGacha.CoinPullCount)) or 0
if liveCycle > 0 and (nowSrv - liveCycle)>=43200 then
livePulls=0
end
local liveCost=50000 + livePulls * 10000
local liveCreds=(livePd.UnitGacha and tonumber(livePd.UnitGacha.Credits)) or 0
if UnitGachaCtrl and UnitGachaCtrl.GetQuote then
local qOk,qRes=pcall(function()
return UnitGachaCtrl.GetQuote:Fire(1)
end)
if qOk and type(qRes)=="table" and qRes.ok then
liveCost=tonumber(qRes.coin_cost) or liveCost
liveCreds=tonumber(qRes.credits_available) or liveCreds
if tonumber(qRes.storage_available) and tonumber(qRes.storage_available)<=0 then
notify("Unit Storage Full!","Cannot roll Unit Gacha because Unit inventory is full!",5)
break
end
end
end
if liveCoin < liveCost and liveCreds<=0 then
break
end
if not (UnitGachaCtrl and UnitGachaCtrl.Pull) then
break
end
prereqGachaReqId += 1
local uCat=reqU and Catalog.Unit.GetById(reqU)
local uName=(uCat and uCat.name) or tostring(reqU)
StatusTextOverride=string.format("Batch Rolling Unit Gacha (%s Coins left)...",formatNumber(liveCoin))
local res=UnitGachaCtrl.Pull:Fire(1,prereqGachaReqId)
if res and res.ok and type(res.results)=="table" then
anyRollSucceeded=true
local gotTarget=false
for _,item in ipairs(res.results) do
if item.unit_id==reqU then
gotTarget=true
notify("Prerequisite Acquired!","Rolled required Unit: " .. uName .. "!",6)
end
end
if gotTarget then
break
end
else
break
end
end
task.wait(0.25)
end
task.wait(0.25)
end)
if not ok then
warn("[K] _stepPrerequisiteGacha error:",err)
end
StatusTextOverride=nil
IsDoingQuest=false
if anyRollSucceeded then
LastQuestStepTime=0
else
LastQuestStepTime=os.clock() + 15
end
end)
return true
end
else
local fishes=(pd.Inventory and pd.Inventory.Fishes) or {}
local keepMap=rqStatus.allQueuedKeepSet or rqStatus.questKeepSet or {}
local sellVal=0
local sellCnt=0
for uid,f in pairs(fishes) do
if not keepMap[uid] and not f.locked then
sellCnt += 1
sellVal += (tonumber(f.value) or 0)
end
end
if sellCnt > 0 and (curCoin + sellVal)>=batchTargetCoins and (curState=="Idling" or curState=="Throwing" or curState=="Holding") then
performSellAll(false)
return true
end
end
return false
end
end
function _R.tryFastTravelToIsland(targetIsland: string?,pd: any?): boolean
if not targetIsland or targetIsland=="" then
return false
end
if not (_R.FastTravelPackets and _R.FastTravelPackets.TravelToIsland) then
return false
end
local curPd=pd or (PlayerDataV2Controller and PlayerDataV2Controller:Fetch())
if not isIslandUnlocked(curPd,targetIsland) then
return false
end
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
local curIsland=_R.getCurrentPlayerIsland and _R.getCurrentPlayerIsland()
if curIsland==targetIsland and hrp then
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
local islFolder=islandsFolder and islandsFolder:FindFirstChild(targetIsland)
local spPos=getIslandSpawnPosition(islFolder)
if not spPos or (hrp.Position - spPos).Magnitude<=450 then
return false
end
end
local ok1,code1=pcall(function()
return _R.FastTravelPackets.TravelToIsland:Fire(targetIsland,true)
end)
if ok1 and code1==3 then
local ok2,code2=pcall(function()
return _R.FastTravelPackets.TravelToIsland:Fire(targetIsland,false)
end)
if ok2 and code2==0 then
task.wait(0.35)
return true
end
end
return false
end
local QuestInteractFailCount={}
local function moveAndVerifyNearNpc(npcId: string,islandId: string,fallbackPos: Vector3,questLabel: string): (boolean,BasePart?,Vector3)
local myMoveEpoch=(_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch) or 0
if islandId and islandId~="" then
StatusTextOverride="Fast Traveling to " .. questLabel .. "..."
_R.tryFastTravelToIsland(islandId,nil)
if (_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch then
return false,nil,fallbackPos
end
end
StatusTextOverride="Streaming " .. questLabel .. " NPC..."
safeRequestStream(fallbackPos,4)
local npcPart=findQuestNpcPart(npcId,islandId)
local targetPos=(npcPart and npcPart.Position) or fallbackPos
StatusTextOverride="Moving to " .. questLabel .. " NPC..."
smoothMoveTo(targetPos + Vector3.new(0,1.5,0),4.5,nil)
if (_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch then
return false,nil,fallbackPos
end
task.wait(0.3)
npcPart=findQuestNpcPart(npcId,islandId)
local finalNpcPos=(npcPart and npcPart.Position) or targetPos
if npcPart then
smoothMoveTo(npcPart.Position + Vector3.new(0,1.5,0),3.8,15)
if (_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch then
return false,nil,fallbackPos
end
task.wait(0.25)
finalNpcPos=npcPart.Position
end
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if not hrp then
return false,npcPart,finalNpcPos
end
local distNow=(hrp.Position - finalNpcPos).Magnitude
if distNow > 16 then
localLandMoveTo(finalNpcPos + Vector3.new(0,1.5,0),3.2,18)
if (_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch then
return false,nil,fallbackPos
end
task.wait(0.2)
npcPart=findQuestNpcPart(npcId,islandId) or npcPart
finalNpcPos=(npcPart and npcPart.Position) or finalNpcPos
distNow=(hrp.Position - finalNpcPos).Magnitude
end
return (distNow<=28),npcPart,finalNpcPos
end
local function computeQuestInteractBackoff(questId: string): (number,number)
local prev=tonumber(QuestInteractFailCount[questId]) or 0
local nextCnt=prev + 1
QuestInteractFailCount[questId]=nextCnt
local waitSec=math.min(60,8 * (2 ^ math.min(nextCnt - 1,3)))
return waitSec,nextCnt
end
local function performQuestTurnIn(questEntry)
if IsDoingQuest or IsSelling then
return
end
IsDoingQuest=true
task.spawn(function()
local completedSuccess=false
local ok,err=pcall(function()
local myMoveEpoch=(_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch) or 0
StatusTextOverride="Preparing Quest Step..."
waitUntilFishingIdle(35)
if (_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch or not (_G.AutoFishConfig and _G.AutoFishConfig.AutoIslandQuest) then
return
end
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if not hrp then
return
end
local savedCFrame=hrp.CFrame
local pd=PlayerDataV2Controller:Fetch()
if not pd then
return
end
local qStatus=evaluateIslandQuestStatus(pd)
if qStatus and qStatus.needIslandShopRod and qStatus.canBuyShopRodNow and FishingRodShopController and FishingRodShopController.PurchaseRod then
local shopRod=qStatus.needIslandShopRod
StatusTextOverride="Buying " .. shopRod.name .. "..."
local bought=FishingRodShopController.PurchaseRod:Fire(shopRod.id)
if not bought then
local shopIsl=shopRod.islandId or questEntry.farmIsland
_R.tryFastTravelToIsland(shopIsl,pd)
local shopIslModel=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands") and workspace.World.Islands:FindFirstChild(shopIsl)
local shopPos=getIslandSpawnPosition(shopIslModel)
if shopPos and hrp then
smoothMoveTo(shopPos + Vector3.new(0,2,0),8,25)
task.wait(0.25)
bought=FishingRodShopController.PurchaseRod:Fire(shopRod.id)
end
end
if bought then
completedSuccess=true
notify("Entry Rod Purchased!",string.format("Purchased %s (%s DMG)!",shopRod.name,formatNumber(shopRod.dmg)),5)
task.wait(0.3)
return
end
end
notify("Island Quest","Moving to " .. questEntry.name .. " NPC...",4)
local nearOk=moveAndVerifyNearNpc(questEntry.npcId,questEntry.targetIsland,questEntry.npcFallbackPos,questEntry.name)
if (_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch or not (_G.AutoFishConfig and _G.AutoFishConfig.AutoIslandQuest) then
return
end
if not nearOk then
local waitSec,failCnt=computeQuestInteractBackoff(questEntry.questId)
warn(string.format("[K] Island Quest NPC unreachable (%s, attempt #%d) -> retry in %ds",questEntry.questId,failCnt,waitSec))
notify("Island Quest Retry",string.format("Could not reach %s NPC yet (retry in %ds)",questEntry.name,waitSec),4)
LastQuestStepTime=os.clock() + waitSec
StatusTextOverride="Returning to Spot..."
smoothMoveTo(savedCFrame.Position,0.8,nil,savedCFrame)
if hrp and hrp.Parent then
hrp.CFrame=savedCFrame
hrp.AssemblyLinearVelocity=Vector3.zero
end
return
end
pd=PlayerDataV2Controller:Fetch()
if not pd then
return
end
local curQuestId=(pd.Quest and pd.Quest.Current and pd.Quest.Current.Id) or ""
if curQuestId~=questEntry.questId then
if curQuestId~="" and _G.AutoFishConfig and _G.AutoFishConfig.AutoRodQuest and hasActiveQuestServerProgress(pd) then
LastQuestStepTime=os.clock() + 8
return
end
if curQuestId~="" then
StatusTextOverride="Switching Quest..."
QuestController:Cancel(curQuestId)
task.wait(0.3)
end
StatusTextOverride="Accepting " .. questEntry.questId .. "..."
local accOk,accMsg=QuestController:Accept(questEntry.questId)
print("[K] Island Quest Accept:",questEntry.questId,accOk,accMsg)
if not accOk then
local waitSec,failCnt=computeQuestInteractBackoff(questEntry.questId)
notify("Quest Accept Info",string.format("%s (Attempt #%d, retry in %ds)",tostring(accMsg or "Cannot accept quest yet"),failCnt,waitSec),4)
LastQuestStepTime=os.clock() + waitSec
smoothMoveTo(savedCFrame.Position,0.8,nil,savedCFrame)
if hrp and hrp.Parent then
hrp.CFrame=savedCFrame
hrp.AssemblyLinearVelocity=Vector3.zero
end
return
end
end
completedSuccess=true
QuestInteractFailCount[questEntry.questId]=0
notify("Island Quest Accepted!","Farming: " .. questEntry.name,4)
task.wait(0.25)
if _G.AutoFishConfig.AutoMoveToQuestIsland then
StatusTextOverride="Moving to Island Shore..."
_R.tryFastTravelToIsland(questEntry.farmIsland,pd)
local shorePos,outDir=findIslandShoreFishingSpot(questEntry.farmIsland)
if shorePos and outDir and hrp and hrp.Parent then
local shoreCF=CFrame.lookAt(shorePos,shorePos + outDir)
smoothMoveTo(shorePos,1.0,nil,shoreCF)
hrp.CFrame=shoreCF
hrp.AssemblyLinearVelocity=Vector3.zero
if _G.AutoFishConfig and type(_G.AutoFishConfig._markAtFishingShore)=="function" then
_G.AutoFishConfig._markAtFishingShore(questEntry.farmIsland,shorePos)
end
if _R.ensureRodEquipped then
_R.ensureRodEquipped()
end
task.wait(0.25)
end
end
end)
if not ok then
warn("[K] performQuestTurnIn error:",err)
pcall(syncQuestFishLocks)
end
StatusTextOverride=nil
IsDoingQuest=false
if completedSuccess then
LastQuestStepTime=0
elseif LastQuestStepTime<=os.clock() then
LastQuestStepTime=os.clock() + 8
end
end)
end
local syncRodAndSkills
local function performRodQuestAccept(questEntry)
if IsDoingQuest or IsSelling or not questEntry then
return
end
IsDoingQuest=true
task.spawn(function()
local acceptedSuccess=false
local ok,err=pcall(function()
local pd=PlayerDataV2Controller:Fetch()
local blockerMsg,blockerType=checkRodQuestBlocker(pd,questEntry)
if blockerType and blockerType~="need_shop_rod" then
notify("Rod Quest Standby",tostring(blockerMsg),4)
return
end
local preCurQ=(pd and pd.Quest and pd.Quest.Current and pd.Quest.Current.Id) or ""
if preCurQ~="" and preCurQ~=questEntry.questId and hasActiveQuestServerProgress(pd) then
LastQuestStepTime=os.clock() + 5
return
end
local preWaitEpoch=(_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch) or 0
StatusTextOverride="Preparing Quest..."
waitUntilFishingIdle(35)
if (_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=preWaitEpoch or not (_G.AutoFishConfig and _G.AutoFishConfig.AutoRodQuest) then
return
end
pd=PlayerDataV2Controller:Fetch()
if not pd then
return
end
if questEntry.reqRod and questEntry.reqRodIsShop and not (pd.Rods and pd.Rods[questEntry.reqRod]) then
if FishingRodShopController and FishingRodShopController.PurchaseRod then
StatusTextOverride="Buying Legacy Rod..."
local bought=FishingRodShopController.PurchaseRod:Fire(questEntry.reqRod)
if not bought then
local shopCfg=RodShopConfig and RodShopConfig[questEntry.reqRod]
local shopIsl=(shopCfg and shopCfg.islandId) or questEntry.reqRodShopIsland or "island_snow"
_R.tryFastTravelToIsland(shopIsl,pd)
local shopIslModel=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands") and workspace.World.Islands:FindFirstChild(shopIsl)
local shopPos=getIslandSpawnPosition(shopIslModel) or Vector3.new(1319.86,20.38,-289.20)
if shopPos then
smoothMoveTo(shopPos + Vector3.new(0,2,0),8,35)
task.wait(0.25)
bought=FishingRodShopController.PurchaseRod:Fire(questEntry.reqRod)
end
end
if bought then
notify("Rod Quest Prep",string.format("Purchased Legacy Rod (%s Coins)!",formatNumber(questEntry.reqRodShopPrice or 85000000)),4)
task.wait(0.3)
pd=PlayerDataV2Controller:Fetch() or pd
else
LastQuestStepTime=os.clock() + 12
return
end
end
end
local curQuestId=(pd.Quest and pd.Quest.Current and pd.Quest.Current.Id) or ""
if curQuestId~="" and curQuestId~=questEntry.questId then
if hasActiveQuestServerProgress(pd) and IslandQuestById[curQuestId]==nil then
LastQuestStepTime=os.clock() + 5
return
end
StatusTextOverride="Cancelling Previous Quest..."
pcall(function()
QuestController:Cancel(curQuestId)
end)
task.wait(0.3)
end
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if not hrp then
return
end
local savedCFrame=hrp.CFrame
local myMoveEpoch=(_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch) or 0
notify("Quest Progression","Moving to " .. questEntry.name .. " NPC...",4)
local nearOk=moveAndVerifyNearNpc(questEntry.npcId,questEntry.acceptIsland,questEntry.npcFallbackPos,questEntry.name)
if (_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch or not (_G.AutoFishConfig and _G.AutoFishConfig.AutoRodQuest) then
return
end
if not nearOk then
local waitSec,failCnt=computeQuestInteractBackoff(questEntry.questId)
warn(string.format("[K] Rod Quest Accept NPC unreachable (%s, attempt #%d) -> retry in %ds",questEntry.questId,failCnt,waitSec))
notify("Quest Retry",string.format("Could not reach %s NPC yet (retry in %ds)",questEntry.name,waitSec),4)
LastQuestStepTime=os.clock() + waitSec
StatusTextOverride="Returning to Spot..."
smoothMoveTo(savedCFrame.Position,0.8,nil,savedCFrame)
if hrp and hrp.Parent then
hrp.CFrame=savedCFrame
hrp.AssemblyLinearVelocity=Vector3.zero
end
return
end
StatusTextOverride="Accepting " .. questEntry.name .. "..."
local accOk,accMsg=QuestController:Accept(questEntry.questId)
print("[K] Rod/Skill Quest Accept:",questEntry.questId,accOk,accMsg)
if accOk then
acceptedSuccess=true
QuestInteractFailCount[questEntry.questId]=0
notify("Quest Accepted","Started quest: " .. questEntry.name,5)
task.wait(0.35)
local newPd=PlayerDataV2Controller:Fetch() or pd
local newRq=evaluateRodQuestStatus(newPd,questEntry.questId)
local targetFarmIsl=(newRq and newRq.activeFarmIsland) or questEntry.farmIsland
if targetFarmIsl then
StatusTextOverride="Moving to Fishing Shore..."
_R.tryFastTravelToIsland(targetFarmIsl,newPd)
local shorePos,outDir=findIslandShoreFishingSpot(targetFarmIsl)
if shorePos and outDir and hrp and hrp.Parent then
local shoreCF=CFrame.lookAt(shorePos,shorePos + outDir)
smoothMoveTo(shorePos,1.2,nil,shoreCF)
hrp.CFrame=shoreCF
hrp.AssemblyLinearVelocity=Vector3.zero
if _G.AutoFishConfig and type(_G.AutoFishConfig._markAtFishingShore)=="function" then
_G.AutoFishConfig._markAtFishingShore(targetFarmIsl,shorePos)
end
task.wait(0.3)
end
end
else
local waitSec,failCnt=computeQuestInteractBackoff(questEntry.questId)
warn(string.format("[K] Rod Quest Accept failed (%s, attempt #%d): %s -> retry in %ds",questEntry.questId,failCnt,tostring(accMsg),waitSec))
notify("Quest Info",string.format("%s (Attempt #%d, retry in %ds)",tostring(accMsg or "Could not accept quest"),failCnt,waitSec),5)
StatusTextOverride="Returning to Spot..."
smoothMoveTo(savedCFrame.Position,0.8,nil,savedCFrame)
if hrp and hrp.Parent then
hrp.CFrame=savedCFrame
hrp.AssemblyLinearVelocity=Vector3.zero
end
LastQuestStepTime=os.clock() + waitSec
end
end)
if not ok then
warn("[K] performRodQuestAccept error:",err)
end
StatusTextOverride=nil
IsDoingQuest=false
if acceptedSuccess then
LastQuestStepTime=0
task.spawn(syncQuestFishLocks)
task.spawn(syncRodAndSkills)
elseif LastQuestStepTime<=os.clock() then
LastQuestStepTime=os.clock() + 8
end
end)
end
local function performRodQuestTurnIn(questEntry)
if IsDoingQuest or IsSelling or not questEntry then
return
end
IsDoingQuest=true
task.spawn(function()
local completedSuccess=false
local ok,err=pcall(function()
StatusTextOverride="Preparing Quest Turn-In..."
waitUntilFishingIdle(35)
local syncWait=0
while IsSyncingRodSkills and syncWait < 6 do
task.wait(0.1)
syncWait += 0.1
end
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if not hrp then
return
end
local savedCFrame=hrp.CFrame
local pd=PlayerDataV2Controller:Fetch()
if not pd then
return
end
local qData=QuestConfig.Data[questEntry.questId]
local booksToUnequip={}
if questEntry.unequipBookOnTurnIn then
booksToUnequip[questEntry.unequipBookOnTurnIn]=true
end
if qData and type(qData.books)=="table" then
for bId,_ in pairs(qData.books) do
booksToUnequip[bId]=true
end
end
local function unequipRequiredBooksNow()
if next(booksToUnequip)==nil or not (EquipmentsController and EquipmentsController.EquipMoveset) then
return
end
pd=PlayerDataV2Controller:Fetch() or pd
local eqRodId=pd and pd.RodEquip
for rId,rData in pairs((pd and pd.Rods) or {}) do
if type(rData)=="table" and type(rData.BookSlots)=="table" then
for sIdx=1,4 do
local slottedBook=rData.BookSlots["Slot" .. sIdx]
if slottedBook and booksToUnequip[slottedBook] then
StatusTextOverride="Unequipping Required Book..."
if rId~=eqRodId and EquipmentsController.EquipmentEquip then
EquipmentsController.EquipmentEquip:Fire("rod",rId)
task.wait(0.18)
end
EquipmentsController.EquipMoveset:Fire("",sIdx)
task.wait(0.18)
if rId~=eqRodId and eqRodId and EquipmentsController.EquipmentEquip then
EquipmentsController.EquipmentEquip:Fire("rod",eqRodId)
task.wait(0.18)
end
end
end
end
end
pd=PlayerDataV2Controller:Fetch() or pd
end
unequipRequiredBooksNow()
local turnInIsland=questEntry.turnInIsland or questEntry.acceptIsland
local turnInNpcId=questEntry.turnInNpcId or questEntry.npcId
local turnInFallbackPos=questEntry.turnInNpcFallbackPos or questEntry.npcFallbackPos
notify("Quest Turn-In","Flying to " .. questEntry.name .. " NPC...",4)
local myMoveEpoch=(_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch) or 0
local nearOk,npcPart=moveAndVerifyNearNpc(turnInNpcId,turnInIsland,turnInFallbackPos,questEntry.name)
if (_G.AutoFishConfig and _G.AutoFishConfig._moveCancelEpoch or 0)~=myMoveEpoch or not (_G.AutoFishConfig and _G.AutoFishConfig.AutoRodQuest) then
syncQuestFishLocks()
return
end
if not nearOk then
local waitSec,failCnt=computeQuestInteractBackoff(questEntry.questId)
warn(string.format("[K] Rod Quest Turn-In NPC unreachable (%s, attempt #%d) -> retry in %ds",questEntry.questId,failCnt,waitSec))
notify("Quest Turn-In Retry",string.format("Could not reach %s NPC yet (retry in %ds)",questEntry.name,waitSec),4)
StatusTextOverride="Re-locking Quest Fish..."
syncQuestFishLocks()
StatusTextOverride="Returning to Spot..."
smoothMoveTo(savedCFrame.Position,0.8,nil,savedCFrame)
if hrp and hrp.Parent then
hrp.CFrame=savedCFrame
hrp.AssemblyLinearVelocity=Vector3.zero
end
LastQuestStepTime=os.clock() + waitSec
return
end
unequipRequiredBooksNow()
StatusTextOverride="Unlocking Quest Fish..."
for pass=1,2 do
pd=PlayerDataV2Controller:Fetch() or pd
local rqStatus=evaluateRodQuestStatus(pd,questEntry.questId)
local keepSet=(rqStatus and rqStatus.questKeepSet) or {}
local fishes=(pd and pd.Inventory and pd.Inventory.Fishes) or {}
for uid,fish in pairs(fishes) do
if keepSet[uid] and fish.locked then
local status,newLocked=SellController:ToggleLock(uid)
if status==SellEnums.Status.Ok then
fish.locked=newLocked
end
task.wait(0.18)
end
end
task.wait(0.25)
end
StatusTextOverride="Completing " .. questEntry.name .. "..."
local compOk,compMsg=QuestController:Complete(questEntry.questId)
print("[K] Rod/Skill Quest Complete:",questEntry.questId,compOk,compMsg)
if not compOk and npcPart then
unequipRequiredBooksNow()
smoothMoveTo(npcPart.Position + Vector3.new(0,1.0,0),3.0,10)
task.wait(0.35)
compOk,compMsg=QuestController:Complete(questEntry.questId)
print("[K] Rod/Skill Quest Complete Retry:",questEntry.questId,compOk,compMsg)
end
if compOk then
completedSuccess=true
QuestInteractFailCount[questEntry.questId]=0
notify(
questEntry.isSkillQuest and "Skill Unlocked!" or "Rod Unlocked!",
"Successfully obtained: " .. questEntry.name .. "!",
6
)
task.wait(0.4)
local newPd=PlayerDataV2Controller:Fetch() or pd
local nextRq=evaluateRodQuestStatus(newPd)
if nextRq and nextRq.allSelectedOwned then
_G.AutoFishConfig.AutoRodQuest=false
if AutoRodQuestToggleAPI then
AutoRodQuestToggleAPI:UpdateState(false,false)
end
notify("All Rod Quests Done!","Completed all selected Rod Quests!",6)
end
else
local waitSec,failCnt=computeQuestInteractBackoff(questEntry.questId)
warn(string.format("[K] Rod/Skill Quest Complete failed (%s, attempt #%d): %s -> retry in %ds",questEntry.questId,failCnt,tostring(compMsg),waitSec))
notify("Quest Turn-In Info",string.format("%s (Attempt #%d, retry in %ds)",tostring(compMsg),failCnt,waitSec),5)
StatusTextOverride="Re-locking Quest Fish..."
syncQuestFishLocks()
StatusTextOverride="Returning to Spot..."
smoothMoveTo(savedCFrame.Position,0.8,nil,savedCFrame)
hrp.CFrame=savedCFrame
hrp.AssemblyLinearVelocity=Vector3.zero
LastQuestStepTime=os.clock() + waitSec
end
end)
if not ok then
warn("[K] performRodQuestTurnIn error:",err)
pcall(syncQuestFishLocks)
end
StatusTextOverride=nil
IsDoingQuest=false
if completedSuccess then
LastQuestStepTime=0
elseif LastQuestStepTime<=os.clock() then
LastQuestStepTime=os.clock() + 8
end
task.spawn(syncQuestFishLocks)
task.spawn(syncRodAndSkills)
end)
end
local originalShowCatch=LootController.ShowCatch
LootController.ShowCatch=function(self,fishData,...)
if _G.AutoFishConfig and _G.AutoFishConfig.AutoConfirmLoot then
pcall(function()
if type(self._grantQueue)=="table" then
table.clear(self._grantQueue)
end
if self.ResetGrant then
self:ResetGrant()
end
end)
local delayTime=(FishingConfig.Loot and FishingConfig.Loot.ConfirmReadyDelay or 0.75) + 0.05
return Promise.delay(delayTime)
end
return originalShowCatch(self,fishData,...)
end
local function formatRaidGrantItemsAndNotify(items,fallbackPreGems: number?): boolean
local cfg=_G.AutoFishConfig
if type(items)~="table" or #items==0 then
return false
end
local gemsEarned=0
local rewardParts={}
for _,entry in ipairs(items) do
if type(entry)=="table" then
local kind=tostring(entry.kind or "")
local id=tostring(entry.id or "")
local qty=math.max(1,math.floor(tonumber(entry.quantity) or 1))
local isNewTag=entry.isNew and " [NEW!]" or ""
if kind=="Currency" then
if string.lower(id)=="gem" or string.lower(id)=="gems" then
gemsEarned += qty
elseif string.lower(id)=="coin" or string.lower(id)=="coins" then
table.insert(rewardParts,string.format("+%s Coins",formatNumber(qty)))
else
table.insert(rewardParts,string.format("+%s %s",formatNumber(qty),id))
end
elseif kind=="Unit" then
local uId,uRarity=string.match(id,"^([^:]+):(.+)$")
uId=uId or id
local uCat=Catalog and Catalog.Unit and Catalog.Unit.GetById and Catalog.Unit.GetById(uId)
local uName=(uCat and uCat.name) or uId
local rLabel=uRarity or (uCat and uCat.rarity) or "Unit"
table.insert(rewardParts,string.format("[%s] %s (Unit)%s",tostring(rLabel),tostring(uName),isNewTag))
elseif kind=="Aura" then
local aCat=Catalog and Catalog.Aura and Catalog.Aura.GetById and Catalog.Aura.GetById(id)
local aName=(aCat and aCat.name) or id
local rLabel=(aCat and aCat.rarity) or "Aura"
table.insert(rewardParts,string.format("[%s] %s (Aura)%s",tostring(rLabel),tostring(aName),isNewTag))
elseif kind=="Skill" then
local sCat=Catalog and Catalog.Skill and Catalog.Skill.GetById and Catalog.Skill.GetById(id)
local sName=(sCat and sCat.name) or id
local rLabel=(sCat and sCat.rarity) or "Skill"
table.insert(rewardParts,string.format("[%s] %s (Skill)%s",tostring(rLabel),tostring(sName),isNewTag))
elseif kind=="Skin" or kind=="Rod" then
local catTbl=(kind=="Rod") and (Catalog and Catalog.Rod) or (Catalog and Catalog.RodSkin)
local c=catTbl and catTbl.GetById and catTbl.GetById(id)
local cName=(c and c.name) or id
local rLabel=(c and c.rarity) or kind
table.insert(rewardParts,string.format("[%s] %s%s",tostring(rLabel),tostring(cName),isNewTag))
elseif kind=="Material" then
local mCat=Catalog and Catalog.Material and Catalog.Material.GetById and Catalog.Material.GetById(id)
local mName=(mCat and mCat.name) or id
table.insert(rewardParts,string.format("%s x%s%s",tostring(mName),formatNumber(qty),isNewTag))
elseif id~="" then
table.insert(rewardParts,string.format("%s x%s%s",id,formatNumber(qty),isNewTag))
end
end
end
local pdNow=PlayerDataV2Controller and PlayerDataV2Controller:Fetch()
local totalGems=tonumber(pdNow and pdNow.Gem) or 0
local preG=tonumber(fallbackPreGems) or (cfg and tonumber(cfg._preRaidGems)) or nil
if gemsEarned<=0 and preG and totalGems > preG then
gemsEarned=totalGems - preG
end
local rewardStr=(#rewardParts > 0) and table.concat(rewardParts," • ") or "Raid Clear Bonus"
local msg=string.format(
"Gems: +%s (Total: %s)\nGot: %s",
formatNumber(gemsEarned),
formatNumber(totalGems),
rewardStr
)
if cfg then
cfg._lastRaidRewardNotifiedClock=os.clock()
cfg._lastRaidRewardSummary=msg
cfg._preRaidGems=totalGems
end
notify("Sea Raid Completed!",msg,9)
return true
end
if _G.AutoFishConfig then
_G.AutoFishConfig._formatRaidGrantItemsAndNotify=formatRaidGrantItemsAndNotify
end
local originalRevealGrant=LootController.RevealGrant
LootController.RevealGrant=function(self,items,onDone,onFail,...)
pcall(function()
local cfg=_G.AutoFishConfig
if cfg and type(items)=="table" and #items > 0 then
local inRaidNow=(type(cfg._isInRaidInstance)=="function") and cfg._isInRaidInstance() or false
local recentRaid=(os.clock() - (tonumber(cfg._lastRaidActiveClock) or 0))<=15
if inRaidNow or recentRaid then
formatRaidGrantItemsAndNotify(items,cfg._preRaidGems)
end
end
end)
if _G.AutoFishConfig and _G.AutoFishConfig.AutoConfirmLoot then
pcall(function()
if type(self._grantQueue)=="table" then
table.clear(self._grantQueue)
end
if self.ResetGrant then
self:ResetGrant()
end
end)
if type(onDone)=="function" then
task.defer(onDone)
end
return
end
return originalRevealGrant(self,items,onDone,onFail,...)
end
pcall(function()
if type(LootController._grantQueue)=="table" then
table.clear(LootController._grantQueue)
end
if LootController.IsGrantLootActive and LootController:IsGrantLootActive() then
LootController:ResetGrant()
end
if LootController.IsFishingLootActive and LootController:IsFishingLootActive() then
LootController:Reset()
FishingPackets.FishLootConfirm:Fire()
end
if FishingController:GetState()=="Idling" and LocalPlayer:GetAttribute("IsFishing")==true then
FishingPackets.FishCancel:Fire()
FishingPackets.FishLootConfirm:Fire()
end
end)
if FishingPackets.FishReset and FishingPackets.FishReset.OnClientEvent then
table.insert(Connections,FishingPackets.FishReset.OnClientEvent:Connect(function(reason)
local rStr=tostring(reason or "")
if rStr=="SessionActive" or rStr=="StateBusy" or rStr=="CastFailed" then
HoldingCast=false
FirstPullFired=false
pcall(function()
FishingPackets.FishCancel:Fire()
FishingPackets.FishLootConfirm:Fire()
end)
end
end))
end
if FishingPackets.FishCatchResult and FishingPackets.FishCatchResult.OnClientEvent then
table.insert(Connections,FishingPackets.FishCatchResult.OnClientEvent:Connect(function()
LastFishCatchClock=os.clock()
task.delay(0.45,function()
if not _G.AutoFishConfig then
return
end
local wStart=os.clock()
while IsSyncingLocks and (os.clock() - wStart < 5) do
task.wait(0.05)
end
syncQuestFishLocks()
end)
end))
end
if FishingPackets.FishTensionUpdate and FishingPackets.FishTensionUpdate.OnClientEvent then
table.insert(Connections,FishingPackets.FishTensionUpdate.OnClientEvent:Connect(function(tension)
CurrentTension=tonumber(tension) or 0
end))
end
local DirectionToKey=(FishingConfig.Counter and FishingConfig.Counter.DirectionToKey) or {
Left="A",
Right="D",
Up="W",
Down="S",
}
if FishingPackets.FishQTEPrompt and FishingPackets.FishQTEPrompt.OnClientEvent then
table.insert(Connections,FishingPackets.FishQTEPrompt.OnClientEvent:Connect(function(direction)
if not (_G.AutoFishConfig and _G.AutoFishConfig.Enabled and _G.AutoFishConfig.AutoQTE) then
return
end
local key=DirectionToKey[direction]
if not key then
return
end
PendingQTE=true
local reactionDelay=0.16 + (math.random() * 0.06)
task.delay(reactionDelay,function()
PendingQTE=false
if FishingController:GetState()=="Reeling" then
local actionName="QTE_" .. key
fireInputAction(actionName,true)
task.defer(function()
fireInputAction(actionName,false)
end)
end
end)
end))
end
local function ensureRodEquipped(): boolean
local cfg=_G.AutoFishConfig
if (cfg and type(cfg._isRespawnBusy)=="function" and cfg._isRespawnBusy()) or (cfg and type(cfg._isPlayerManagingInventoryOrUI)=="function" and cfg._isPlayerManagingInventoryOrUI()) then
return false
end
if RodController:IsRodEquipped() then
return true
end
if not _G.AutoFishConfig.AutoEquipRod then
return false
end
local character=LocalPlayer.Character
local humanoid=character and character:FindFirstChildOfClass("Humanoid")
local backpack=LocalPlayer:FindFirstChildOfClass("Backpack")
if not (humanoid and backpack) then
return false
end
if _R.HeldToolController and type(_R.HeldToolController.GetCurrentSlot)=="function" and type(_R.HeldToolController.Select)=="function" then
pcall(function()
if _R.HeldToolController:GetCurrentSlot()~=1 then
_R.HeldToolController:Select(1)
end
end)
elseif _R.HeldToolController and _R.HeldToolController.SetHeldSlot and type(_R.HeldToolController.SetHeldSlot.Fire)=="function" then
pcall(function()
_R.HeldToolController.SetHeldSlot:Fire(1)
end)
end
if RodController:IsRodEquipped() then
return true
end
local pd=PlayerDataV2Controller and PlayerDataV2Controller:Fetch()
local equippedRodId=(pd and pd.RodEquip) or RodController:GetEquippedRodId()
local rodTool=(equippedRodId and backpack:FindFirstChild(equippedRodId)) or nil
if not rodTool then
for _,item in ipairs(backpack:GetChildren()) do
if item:IsA("Tool") and ((Catalog and Catalog.Rod and Catalog.Rod.GetById and Catalog.Rod.GetById(item.Name)~=nil) or string.find(string.lower(item.Name),"rod") or item:GetAttribute("RodId")) then
rodTool=item
break
end
end
end
if not rodTool then
for _,item in ipairs(backpack:GetChildren()) do
if item:IsA("Tool") then
rodTool=item
break
end
end
end
if not rodTool and character then
for _,item in ipairs(character:GetChildren()) do
if item:IsA("Tool") and ((Catalog and Catalog.Rod and Catalog.Rod.GetById and Catalog.Rod.GetById(item.Name)~=nil) or string.find(string.lower(item.Name),"rod") or item:GetAttribute("RodId")) then
pcall(function()
humanoid:UnequipTools()
end)
rodTool=item
break
end
end
end
if rodTool then
pcall(function()
humanoid:EquipTool(rodTool)
end)
return RodController:IsRodEquipped() or (rodTool.Parent==character)
end
return false
end
_R.ensureRodEquipped=ensureRodEquipped
local SkillSlots={ "Slot1","Slot2","Slot3","Slot4" }
local SkillRarityOrder={
Common=1,
Uncommon=2,
Rare=3,
Epic=4,
Legendary=5,
Mythical=6,
Divine=7,
}
function _R.findSkillEffect(sCat: any?,effType: string)
if not sCat or type(sCat.effects)~="table" then
return nil
end
for _,eff in ipairs(sCat.effects) do
if type(eff)=="table" and eff.type==effType then
return eff
end
end
return nil
end
function _R.isDangerousSkillForAuto(sCat: any?): boolean
if not sCat then
return false
end
if _R.findSkillEffect(sCat,"LoseIfHpBelowPct")~=nil then
return true
end
local selfHpEff=_R.findSkillEffect(sCat,"SelfHpCostPct")
if selfHpEff and (tonumber(selfHpEff.value) or 0)>=0.5 then
return true
end
return false
end
local function getRodAttackDamage(rodId: string,_rodData: any?): number
return _R.getCatalogRodBaseStat(rodId,"attackDamage")
end
local function getCurrentPlayerIsland(): string?
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if not hrp then
return nil
end
local pos=hrp.Position
local bestIsland=nil
local bestDist=math.huge
for _,m in pairs(IslandMarkerController._markers or {}) do
if m.IslandId and m.CenterX and m.CenterZ then
local dx=pos.X - m.CenterX
local dz=pos.Z - m.CenterZ
local dist=math.sqrt(dx * dx + dz * dz)
if dist < bestDist then
bestDist=dist
bestIsland=m.IslandId
end
end
end
if not bestIsland then
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
if islandsFolder then
for _,folder in ipairs(islandsFolder:GetChildren()) do
local spPos=getIslandSpawnPosition(folder)
if spPos then
local dx=pos.X - spPos.X
local dz=pos.Z - spPos.Z
local dist=math.sqrt(dx * dx + dz * dz)
if dist < bestDist then
bestDist=dist
bestIsland=folder.Name
end
end
end
end
end
return bestIsland
end
_R.getCurrentPlayerIsland=getCurrentPlayerIsland
local function getBestShopRodForIsland(islandId: string?,pdOverride: any?)
if not islandId then
return nil
end
local pd=pdOverride or (PlayerDataV2Controller and PlayerDataV2Controller:Fetch())
local curLevel=pd and _R.getPlayerLevel(pd) or 1
local bestRod=nil
for rodId,shopCfg in pairs(RodShopConfig) do
if shopCfg.islandId==islandId and (shopCfg.currency==nil or shopCfg.currency=="Coin") then
local progEntry=_R.ProgressionConfig and _R.ProgressionConfig.Rods and _R.ProgressionConfig.Rods[rodId]
local reqLevel=tonumber((progEntry and progEntry.requiredLevel) or shopCfg.requiredLevel) or 1
if curLevel>=reqLevel then
local cat=Catalog.Rod.GetById(rodId)
local dmg=getRodAttackDamage(rodId,nil)
local price=tonumber((progEntry and progEntry.price) or shopCfg.price) or 0
if not bestRod or dmg > bestRod.dmg or (dmg==bestRod.dmg and price > bestRod.price) then
bestRod={
id=rodId,
name=(cat and cat.name) or rodId,
price=price,
dmg=dmg,
reqLevel=reqLevel,
islandId=islandId,
}
end
end
end
end
return bestRod
end
function _R.getNextLockedShopRodForIsland(islandId: string?,pd: any?)
if not islandId then
return nil
end
local curLevel=pd and _R.getPlayerLevel(pd) or 1
local nextRod=nil
for rodId,shopCfg in pairs(RodShopConfig) do
if shopCfg.islandId==islandId and (shopCfg.currency==nil or shopCfg.currency=="Coin") then
local progEntry=_R.ProgressionConfig and _R.ProgressionConfig.Rods and _R.ProgressionConfig.Rods[rodId]
local reqLevel=tonumber((progEntry and progEntry.requiredLevel) or shopCfg.requiredLevel) or 1
if curLevel < reqLevel and not (pd and pd.Rods and pd.Rods[rodId]) then
local cat=Catalog.Rod.GetById(rodId)
local dmg=getRodAttackDamage(rodId,nil)
local price=tonumber((progEntry and progEntry.price) or shopCfg.price) or 0
if not nextRod or reqLevel < nextRod.reqLevel then
nextRod={
id=rodId,
name=(cat and cat.name) or rodId,
price=price,
dmg=dmg,
reqLevel=reqLevel,
islandId=islandId,
}
end
end
end
end
return nextRod
end
local function getStrongestOwnedRod(pd,preferCombatPower: boolean?)
local rods=pd and pd.Rods
if type(rods)~="table" then
return nil,0,"None",nil,nil
end
local curLevel=_R.getPlayerLevel(pd)
local curEquip=pd.RodEquip
local bestId=nil
local bestDmg=-1
local bestMetric=-1
local bestName="None"
local nextLockedName=nil
local nextLockedReqLvl=nil
for rodId,rodData in pairs(rods) do
local isOpen=(not _R.rodLock) or _R.rodLock.IsOpen(rodId,curLevel)
local dmg=getRodAttackDamage(rodId,rodData)
local cat=Catalog.Rod.GetById(rodId)
local name=(cat and cat.name) or rodId
if isOpen then
local metric=dmg
if preferCombatPower and cat and type(rodData)=="table" and getRequiredExp_Level and getRequiredExp_Level.getLevel then
local rodLvl=getRequiredExp_Level.getLevel(rodData.MasteryXp or 0)
local maxSlots=math.min(cat.skillSlots or 4,4)
local unlockLvls=cat.slotUnlockLevels or {}
local unlockedCount=0
for sIdx=1,maxSlots do
if rodLvl>=(unlockLvls[sIdx] or 1) then
unlockedCount += 1
end
end
metric=dmg * (1 + math.min(unlockedCount,4) * 0.14)
end
if metric > bestMetric or (math.abs(metric - bestMetric) < 0.001 and (dmg > bestDmg or (dmg==bestDmg and rodId==curEquip))) then
bestId=rodId
bestDmg=dmg
bestMetric=metric
bestName=name
end
else
local reqLvl=(_R.rodLock and _R.rodLock.RequiredLevel(rodId))
or (_R.ProgressionConfig and _R.ProgressionConfig.Rods and _R.ProgressionConfig.Rods[rodId] and _R.ProgressionConfig.Rods[rodId].requiredLevel)
or 999
if not nextLockedReqLvl or reqLvl < nextLockedReqLvl then
nextLockedReqLvl=reqLvl
nextLockedName=name
end
end
end
return bestId,math.max(0,bestDmg),bestName,nextLockedName,nextLockedReqLvl
end
_G.AutoFishConfig._getBestShopRodForIsland=getBestShopRodForIsland
_G.AutoFishConfig._getStrongestOwnedRod=getStrongestOwnedRod
local MIN_RAID_ROD_DMG=2303
local function hasMinimumRaidRod(pd): (boolean,string,number)
pd=pd or (PlayerDataV2Controller and PlayerDataV2Controller:Fetch())
if not pd or type(pd.Rods)~="table" then
return false,"None",0
end
local _,bestDmg,bestName=getStrongestOwnedRod(pd)
if (tonumber(bestDmg) or 0)>=MIN_RAID_ROD_DMG then
return true,tostring(bestName~="None" and bestName or "Dread Fish Rod"),tonumber(bestDmg) or MIN_RAID_ROD_DMG
end
return false,tostring(bestName or "Wooden Rod"),tonumber(bestDmg) or 0
end
_G.AutoFishConfig._hasMinimumRaidRod=hasMinimumRaidRod
local function evaluateRodAndSkillStatus(pd)
pd=pd or PlayerDataV2Controller:Fetch()
if not pd then
return nil
end
local playerLvl=_R.getPlayerLevel(pd)
local eqId=pd.RodEquip or "wooden_rod"
local eqData=pd.Rods and pd.Rods[eqId]
local eqCat=Catalog.Rod.GetById(eqId)
local eqName=(eqCat and eqCat.name) or eqId
local eqDmg=getRodAttackDamage(eqId,eqData)
local eqLvl=getRequiredExp_Level.getLevel(eqData and eqData.MasteryXp or 0)
local curIsland=getCurrentPlayerIsland()
local islandCat=curIsland and Catalog.Island.GetById(curIsland)
local islandName=(islandCat and islandCat.name) or (curIsland or "Unknown")
local bestShop=getBestShopRodForIsland(curIsland,pd)
local _,_,_,nextLockedName,nextLockedReqLvl=getStrongestOwnedRod(pd)
local rodLines={
string.format("Player Lv.%d • Rod Lv.%d • DMG: %s (%s)",playerLvl,eqLvl,formatNumber(eqDmg),islandName),
}
if bestShop then
local isOwned=(pd.Rods and pd.Rods[bestShop.id]~=nil)
table.insert(rodLines,string.format("Shop: %s (%s)",bestShop.name,isOwned and "Owned" or (formatNumber(bestShop.price) .. " Coins")))
else
local nextShop=_R.getNextLockedShopRodForIsland(curIsland,pd)
if nextShop then
table.insert(rodLines,string.format("Shop: %s (Unlocks Lv.%d)",nextShop.name,nextShop.reqLevel))
else
table.insert(rodLines,"Shop: None (Quest/Boss Only)")
end
end
if nextLockedName and nextLockedReqLvl then
table.insert(rodLines,string.format("Next Owned: %s (Unlocks Lv.%d)",nextLockedName,nextLockedReqLvl))
end
local availPts=(_R.statPointRules and type(_R.statPointRules.Available)=="function" and tonumber(_R.statPointRules.Available(pd))) or 0
local sp=(pd and type(pd.StatPoints)=="table" and pd.StatPoints) or {}
table.insert(
rodLines,
string.format(
"Stats: Skill %d | Atk/EN %d | Def %d | Sup %d (Free: %d)",
tonumber(sp.skill) or 0,
tonumber(sp.handAndEnergy) or 0,
tonumber(sp.defense) or 0,
tonumber(sp.support) or 0,
availPts
)
)
local maxSlots=math.min((eqCat and eqCat.skillSlots) or 4,4)
local unlockLvls=(eqCat and eqCat.slotUnlockLevels) or {}
local bookSlots=(eqData and eqData.BookSlots) or {}
local slotLines={}
local unlockedCount=0
for i=1,maxSlots do
local reqLvl=unlockLvls[i] or 1
if eqLvl < reqLvl then
table.insert(slotLines,string.format("Slot %d: Locked (Lv.%d)",i,reqLvl))
else
unlockedCount += 1
local sId=bookSlots["Slot" .. i] or ""
if sId=="" then
table.insert(slotLines,string.format("Slot %d: Empty",i))
else
local sCat=Catalog.Skill.GetById(sId)
local sRarity=(sCat and sCat.rarity) or "Common"
local sName=(sCat and sCat.name) or sId
table.insert(slotLines,string.format("Slot %d: %s [%s]",i,sName,sRarity))
end
end
end
return {
rodHeader="Equipped: " .. eqName,
rodBody=table.concat(rodLines,"\n"),
skillHeader=string.format("Slots: %d / %d (Lv.%d)",unlockedCount,maxSlots,eqLvl),
skillBody=table.concat(slotLines,"\n"),
}
end
local LastSyncRodSkillsStartClock=0
_R.LastPrereqTutorialSkipClock=0
_R.LastPrereqGachaClock=0
_R.prereqGachaReqCounter=81000
function _R.ensureMinimumCastPrerequisites(pd,cfg,inRaidNow: boolean)
if not pd or type(pd.Rods)~="table" then
return pd
end
local nowClk=os.clock()
local wantsAutomation=(cfg and (cfg.Enabled or cfg.AutoEquipBestRod or cfg.AutoEquipBestSkills or cfg.AutoIslandQuest or cfg.AutoRodQuest or cfg.AutoDailyQuest)) or inRaidNow
if not wantsAutomation then
return pd
end
if pd.Tutorial and pd.Tutorial.State~="Completed" and (nowClk - _R.LastPrereqTutorialSkipClock)>=5.0 then
_R.LastPrereqTutorialSkipClock=nowClk
if _R.TutorialPackets and _R.TutorialPackets.Skip and type(_R.TutorialPackets.Skip.Fire)=="function" then
pcall(function()
_R.TutorialPackets.Skip:Fire()
end)
task.wait(0.25)
pd=PlayerDataV2Controller:Fetch() or pd
elseif _R.TutorialController and _R.TutorialController.Skip and type(_R.TutorialController.Skip.Fire)=="function" then
pcall(function()
_R.TutorialController.Skip:Fire()
end)
task.wait(0.25)
pd=PlayerDataV2Controller:Fetch() or pd
end
end
local curLvl=_R.getPlayerLevel(pd)
local eqRodId=pd.RodEquip
local eqValidAndOpen=(type(eqRodId)=="string" and eqRodId~="" and pd.Rods[eqRodId]~=nil and _R.rodLock.IsOpen(eqRodId,curLvl))
if not eqValidAndOpen and EquipmentsController and EquipmentsController.EquipmentEquip then
local bestOpenId,bestOpenDmg=nil,-1
for rId,rData in pairs(pd.Rods) do
if _R.rodLock.IsOpen(rId,curLvl) then
local d=getRodAttackDamage(rId,rData)
if d > bestOpenDmg then
bestOpenDmg=d
bestOpenId=rId
end
end
end
if bestOpenId then
local eqOk=EquipmentsController.EquipmentEquip:Fire("rod",bestOpenId)
if eqOk then
local rCat=Catalog.Rod.GetById(bestOpenId)
notify("Rod Unlocked Guard","Equipped unlocked rod: " .. ((rCat and rCat.name) or bestOpenId),4)
task.wait(0.2)
pd=PlayerDataV2Controller:Fetch() or pd
end
end
end
eqRodId=pd.RodEquip
local eqRodData=eqRodId and pd.Rods and pd.Rods[eqRodId]
local bookSlots=(eqRodData and eqRodData.BookSlots) or {}
if eqRodData and not _R.fishingCastRules.HasAnySkillEquipped(bookSlots) and EquipmentsController and EquipmentsController.EquipMoveset then
local invBooks=(pd.Inventory and pd.Inventory.Books) or {}
local hasAnyBook=false
for _,cnt in pairs(invBooks) do
if type(cnt)=="number" and cnt > 0 then
hasAnyBook=true
break
end
end
if not hasAnyBook and _R.SkillGachaController and _R.SkillGachaController.Pull and (nowClk - _R.LastPrereqGachaClock)>=6.0 then
local credits=(pd.SkillGacha and tonumber(pd.SkillGacha.Credits)) or 0
local filtCredits=0
if pd.SkillGacha and type(pd.SkillGacha.FilteredCredits)=="table" then
for _,fc in pairs(pd.SkillGacha.FilteredCredits) do
filtCredits += (tonumber(fc) or 0)
end
end
local coins=tonumber(pd.Coin) or 0
if (credits + filtCredits) > 0 or coins>=260000 then
_R.LastPrereqGachaClock=nowClk
_R.prereqGachaReqCounter += 1
pcall(function()
_R.SkillGachaController.Pull:Fire("Coin",1,_R.prereqGachaReqCounter)
end)
task.wait(0.3)
pd=PlayerDataV2Controller:Fetch() or pd
invBooks=(pd.Inventory and pd.Inventory.Books) or {}
eqRodData=pd.RodEquip and pd.Rods and pd.Rods[pd.RodEquip]
bookSlots=(eqRodData and eqRodData.BookSlots) or {}
end
end
local bestBookId,bestBookScore,bestBookName=nil,-math.huge,nil
for bookId,cnt in pairs(invBooks) do
if type(cnt)=="number" and cnt > 0 then
local sCat=Catalog.Skill.GetById(bookId)
local avail=sCat and skillBookAvailability.GetCounts(pd,bookId)
if sCat and avail and avail.available > 0 and #_R.skillRequirements.Missing(bookId,bookSlots)==0 then
local sc=(tonumber(sCat.damageCoef) or 0) + (SkillRarityOrder[sCat.rarity or "Common"] or 1) * 100
if _R.isDangerousSkillForAuto(sCat) then
sc=sc * 0.05
end
if sc > bestBookScore then
bestBookScore=sc
bestBookId=bookId
bestBookName=sCat.name or bookId
end
end
end
end
if not bestBookId then
for otherRodId,otherRodData in pairs(pd.Rods) do
if otherRodId~=eqRodId and type(otherRodData)=="table" and type(otherRodData.BookSlots)=="table" then
for sIdx=1,4 do
local movedSkId=otherRodData.BookSlots["Slot" .. sIdx]
if type(movedSkId)=="string" and movedSkId~="" then
local sCat=Catalog.Skill.GetById(movedSkId)
if sCat and #_R.skillRequirements.Missing(movedSkId,bookSlots)==0 then
pcall(function()
EquipmentsController.EquipmentEquip:Fire("rod",otherRodId)
task.wait(0.15)
EquipmentsController.EquipMoveset:Fire("",sIdx)
task.wait(0.15)
EquipmentsController.EquipmentEquip:Fire("rod",eqRodId)
task.wait(0.2)
end)
pd=PlayerDataV2Controller:Fetch() or pd
bestBookId=movedSkId
bestBookName=(sCat and sCat.name) or movedSkId
break
end
end
end
if bestBookId then
break
end
end
end
end
if bestBookId then
local res=EquipmentsController.EquipMoveset:Fire(bestBookId,1)
if res=="Success" then
notify("Auto Skill Cast Guard",string.format("Equipped Slot 1: %s (required to cast).",tostring(bestBookName or bestBookId)),4)
task.wait(0.15)
pd=PlayerDataV2Controller:Fetch() or pd
end
end
end
return pd
end
_R.LastStatAllocClock=0
_R.StatUpgradeOrder={
{ idx=3,name="skill",label="Skill (Skill DMG)" },
{ idx=1,name="handAndEnergy",label="Hand & Energy (Atk & Energy)" },
{ idx=2,name="defense",label="Defense (Max HP)" },
{ idx=4,name="support",label="Support (Heal & Buff)" },
}
function _R.autoAllocateStatPoints(pd,cfg,inRaidNow)
if not pd or not (_R.statPointRules and _R.StatPointPackets and _R.StatPointPackets.Allocate) then
return pd
end
local shouldAlloc=cfg and (cfg.AutoUpgradeStats==true or inRaidNow==true or cfg.AutoRaidDungeon==true or cfg.AutoRodQuest==true)
if not shouldAlloc then
return pd
end
if (os.clock() - (_R.LastStatAllocClock or 0)) < 1.0 then
return pd
end
local avail=tonumber(_R.statPointRules.Available(pd)) or 0
if avail<=0 then
return pd
end
local selMap=(type(cfg.SelectedStats)=="table" and cfg.SelectedStats) or {}
local activeStats={}
for _,st in ipairs(_R.StatUpgradeOrder) do
if selMap[st.name]==true then
local room=tonumber(_R.statPointRules.Room(pd,st.name)) or 0
if room>=1 then
table.insert(activeStats,st)
end
end
end
if #activeStats==0 then
return pd
end
_R.LastStatAllocClock=os.clock()
for i,st in ipairs(activeStats) do
local curAvail=tonumber(_R.statPointRules.Available(pd)) or 0
if curAvail<=0 then
break
end
local room=tonumber(_R.statPointRules.Room(pd,st.name)) or 0
local remCount=math.max(1,#activeStats - i + 1)
local share=math.ceil(curAvail / remCount)
local alloc=math.min(curAvail,room,share)
if alloc>=1 then
local okA,resOk=pcall(function()
return _R.StatPointPackets.Allocate:Fire(st.idx,alloc)
end)
if okA and resOk then
task.wait(0.12)
pd=PlayerDataV2Controller:Fetch() or pd
end
end
end
return pd
end
function syncRodAndSkills()
local cfg=_G.AutoFishConfig
if IsSyncingRodSkills and (os.clock() - LastSyncRodSkillsStartClock) > 6.0 then
IsSyncingRodSkills=false
end
if IsSyncingRodSkills or IsSelling or IsDoingQuest or (cfg and type(cfg._isRespawnBusy)=="function" and cfg._isRespawnBusy()) or (cfg and type(cfg._isPlayerManagingInventoryOrUI)=="function" and cfg._isPlayerManagingInventoryOrUI()) then
return
end
local inRaidNow=(cfg and type(cfg._isInRaidInstance)=="function") and cfg._isInRaidInstance() or false
if not cfg or not (cfg.Enabled or cfg.AutoUpgradeStats or cfg.AutoBuyBestRod or cfg.AutoEquipBestRod or cfg.AutoEquipBestSkills or cfg.AutoIslandQuest or cfg.AutoRodQuest or cfg.AutoDailyQuest or inRaidNow) then
return
end
if FishingController:GetState()~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true or LocalPlayer:GetAttribute("IsUsingSkill")==true then
return
end
IsSyncingRodSkills=true
LastSyncRodSkillsStartClock=os.clock()
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
if not pd or type(pd.Rods)~="table" then
return
end
pd=_R.ensureMinimumCastPrerequisites(pd,cfg,inRaidNow)
if not pd or type(pd.Rods)~="table" then
return
end
pd=_R.autoAllocateStatPoints(pd,cfg,inRaidNow)
local rqStatus=(not inRaidNow and cfg.AutoRodQuest) and evaluateRodQuestStatus(pd) or nil
local forcedRodId=nil
local forcedSkillId=nil
local secondarySkillId=nil
local forcedUnitId=nil
if rqStatus and not rqStatus.isOwned and not rqStatus.blockerType then
if rqStatus.isAccepted and not rqStatus.allObjectivesDone then
forcedRodId=rqStatus.activeForceRod or rqStatus.questEntry.forceEquipRod
forcedSkillId=rqStatus.activeForceSkill or rqStatus.questEntry.forceEquipSkill
secondarySkillId=rqStatus.activeForceSecondarySkill
forcedUnitId=rqStatus.activeForceUnit or rqStatus.questEntry.reqUnit
end
end
if forcedUnitId and UnitController and not isUnitIdEquipped(pd,forcedUnitId) then
local targetUid=findOwnedUnitUidById(pd,forcedUnitId)
if targetUid then
local eqList=(pd.Units and pd.Units.Equipped) or {}
local cap=(pd.Units and tonumber(pd.Units.Capacity)) or 1
if #eqList>=cap and eqList[1] then
pcall(function()
UnitController:Unequip(eqList[1])
end)
task.wait(0.2)
end
local eqOk=UnitController:Equip(targetUid)
if eqOk then
local uCat=Catalog.Unit.GetById(forcedUnitId)
notify("Quest Unit Override","Equipped Unit: " .. ((uCat and uCat.name) or forcedUnitId),4)
task.wait(0.2)
pd=PlayerDataV2Controller:Fetch() or pd
end
end
elseif not forcedUnitId and (cfg.AutoEquipBestRod or inRaidNow or cfg.AutoRaidDungeon) and UnitController and pd.Units and type(pd.Units.Owned)=="table" then
local eqList=pd.Units.Equipped or {}
local cap=math.max(1,tonumber(pd.Units.Capacity) or 1)
local curEqSet={}
for _,eUid in ipairs(eqList) do
curEqSet[eUid]=true
end
local rankedUnits={}
for uid,uData in pairs(pd.Units.Owned) do
if type(uData)=="table" then
local cSpd=tonumber(uData.ClickSpeed) or 0
local sMult=tonumber(uData.SkillDamageMultiplier) or 0
local rOrd=SkillRarityOrder[tostring(uData.Rarity or "Common")] or 1
local score=(cSpd * 100) + (sMult * 120) + (rOrd * 5)
table.insert(rankedUnits,{ uid=uid,score=score })
end
end
table.sort(rankedUnits,function(a,b)
if math.abs(a.score - b.score) > 0.001 then
return a.score > b.score
end
local aEq=curEqSet[a.uid] and 1 or 0
local bEq=curEqSet[b.uid] and 1 or 0
if aEq~=bEq then
return aEq > bEq
end
return tostring(a.uid) < tostring(b.uid)
end)
local targetCount=math.min(cap,#rankedUnits)
local desiredSet={}
for i=1,targetCount do
desiredSet[rankedUnits[i].uid]=true
end
local equippedSet={}
for _,eUid in ipairs(eqList) do
equippedSet[eUid]=true
end
local changedUnits=false
for _,eUid in ipairs(eqList) do
if not desiredSet[eUid] then
pcall(function()
UnitController:Unequip(eUid)
end)
equippedSet[eUid]=nil
changedUnits=true
task.wait(0.15)
end
end
for i=1,targetCount do
local bestUid=rankedUnits[i].uid
if not equippedSet[bestUid] then
local eqOk=UnitController:Equip(bestUid)
if eqOk then
equippedSet[bestUid]=true
changedUnits=true
task.wait(0.15)
end
end
end
if changedUnits then
pd=PlayerDataV2Controller:Fetch() or pd
end
end
if (cfg.AutoBuyBestRod or cfg.AutoRodQuest or cfg.AutoIslandQuest) and FishingRodShopController and FishingRodShopController.PurchaseRod then
local curIsland=getCurrentPlayerIsland()
if curIsland and isIslandUnlocked(pd,curIsland) then
local bestShopRod=getBestShopRodForIsland(curIsland,pd)
local _,maxOwnedDmg=getStrongestOwnedRod(pd)
local curCoin=tonumber(pd.Coin) or 0
if bestShopRod and not pd.Rods[bestShopRod.id] and (bestShopRod.dmg > maxOwnedDmg or (bestShopRod.id=="legacy_rod" and cfg.AutoRodQuest)) and curCoin>=bestShopRod.price then
StatusTextOverride="Buying " .. bestShopRod.name .. "..."
local bought=FishingRodShopController.PurchaseRod:Fire(bestShopRod.id)
if not bought then
local hrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
local savedCF=hrp and hrp.CFrame
local shopIslModel=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands") and workspace.World.Islands:FindFirstChild(curIsland)
local shopPos=getIslandSpawnPosition(shopIslModel)
if shopPos and hrp then
smoothMoveTo(shopPos + Vector3.new(0,2,0),8,25)
task.wait(0.2)
bought=FishingRodShopController.PurchaseRod:Fire(bestShopRod.id)
if savedCF then
smoothMoveTo(savedCF.Position,1.2,25,savedCF)
hrp.CFrame=savedCF
hrp.AssemblyLinearVelocity=Vector3.zero
end
end
end
if bought then
notify(
"Auto Buy Best Rod",
string.format("Purchased best island rod: %s (%s DMG).",bestShopRod.name,formatNumber(bestShopRod.dmg)),
4
)
task.wait(0.25)
pd=PlayerDataV2Controller:Fetch() or pd
end
StatusTextOverride=nil
end
end
end
if (cfg.AutoEquipBestRod or forcedRodId or inRaidNow) and EquipmentsController and EquipmentsController.EquipmentEquip then
local targetRodId,targetRodDmg,targetRodName
if forcedRodId and pd.Rods[forcedRodId] then
targetRodId=forcedRodId
targetRodDmg=getRodAttackDamage(forcedRodId,pd.Rods[forcedRodId])
local fCat=Catalog.Rod.GetById(forcedRodId)
targetRodName=(fCat and fCat.name) or forcedRodId
elseif cfg.AutoEquipBestRod or inRaidNow then
targetRodId,targetRodDmg,targetRodName=getStrongestOwnedRod(pd,inRaidNow)
end
if targetRodId and pd.RodEquip~=targetRodId then
local oldRodData=pd.RodEquip and pd.Rods[pd.RodEquip]
local oldSlots=oldRodData and oldRodData.BookSlots
if type(oldSlots)=="table" and EquipmentsController.EquipMoveset then
for slotIdx=1,4 do
local sKey="Slot" .. slotIdx
if type(oldSlots[sKey])=="string" and oldSlots[sKey]~="" then
pcall(function()
EquipmentsController.EquipMoveset:Fire("",slotIdx)
end)
task.wait(0.06)
end
end
end
StatusTextOverride="Equipping " .. targetRodName .. "..."
local equippedOk=EquipmentsController.EquipmentEquip:Fire("rod",targetRodId)
if equippedOk then
notify(
forcedRodId and "Quest Rod Override" or "Auto Equip Best Rod",
string.format("Equipped rod: %s (%s DMG).",targetRodName,formatNumber(targetRodDmg)),
4
)
task.wait(0.25)
pd=PlayerDataV2Controller:Fetch() or pd
ensureRodEquipped()
end
StatusTextOverride=nil
end
end
if (cfg.AutoEquipBestSkills or forcedSkillId or secondarySkillId or inRaidNow) and EquipmentsController and EquipmentsController.EquipMoveset then
local eqRodId=pd.RodEquip
local rodData=eqRodId and pd.Rods and pd.Rods[eqRodId]
local rodCat=eqRodId and Catalog.Rod.GetById(eqRodId)
if rodData and rodCat then
local rodLvl=getRequiredExp_Level.getLevel(rodData.MasteryXp or 0)
local maxSlots=math.min(rodCat.skillSlots or 4,4)
local unlockLvls=rodCat.slotUnlockLevels or {}
local bookSlots=rodData.BookSlots or {}
local unlockedIndices={}
local currentlyOnThisRod={}
for slotIdx=1,maxSlots do
local reqLvl=unlockLvls[slotIdx] or 1
if rodLvl>=reqLvl then
table.insert(unlockedIndices,slotIdx)
end
local curSkill=bookSlots["Slot" .. slotIdx]
if type(curSkill)=="string" and curSkill~="" then
currentlyOnThisRod[curSkill]=slotIdx
end
end
if #unlockedIndices > 0 then
for _,reqSkId in ipairs({ forcedSkillId,secondarySkillId }) do
if reqSkId and not currentlyOnThisRod[reqSkId] then
local availF=skillBookAvailability.GetCounts(pd,reqSkId)
if availF and availF.available<=0 and availF.total > 0 then
for otherRodId,otherRodData in pairs(pd.Rods) do
if otherRodId~=eqRodId and type(otherRodData)=="table" and type(otherRodData.BookSlots)=="table" then
for sIdx=1,4 do
if otherRodData.BookSlots["Slot" .. sIdx]==reqSkId then
EquipmentsController.EquipmentEquip:Fire("rod",otherRodId)
task.wait(0.15)
EquipmentsController.EquipMoveset:Fire("",sIdx)
task.wait(0.15)
EquipmentsController.EquipmentEquip:Fire("rod",eqRodId)
task.wait(0.2)
pd=PlayerDataV2Controller:Fetch() or pd
break
end
end
end
end
end
end
end
local booksInv=(pd.Inventory and pd.Inventory.Books) or {}
local candidates={}
for bookId,count in pairs(booksInv) do
if type(count)=="number" and count > 0 then
local sCat=Catalog.Skill.GetById(bookId)
if sCat then
local availInfo=skillBookAvailability.GetCounts(pd,bookId)
local isUsable=(currentlyOnThisRod[bookId]~=nil) or (availInfo and availInfo.available > 0)
local reqMissingOk=(#unlockedIndices > 1) or (#_R.skillRequirements.Missing(bookId,{})==0)
if isUsable and (reqMissingOk or bookId==forcedSkillId or bookId==secondarySkillId) then
local hpPctVal=math.max(tonumber(sCat.fishCurrentHpPct) or 0,tonumber(sCat.fishMaxHpPct) or 0)
local dCoef=tonumber(sCat.damageCoef) or (hpPctVal * 80000)
local cd=math.max(4,tonumber(sCat.cooldown) or 15)
local ct=math.max(2,tonumber(sCat.castTime) or 6)
local cycleDps=dCoef / cd
local burstDps=dCoef / ct
local combatScore=(cycleDps * 10) + (burstDps * 6) + (dCoef * 0.35)
if _R.isDangerousSkillForAuto(sCat) and bookId~=forcedSkillId and bookId~=secondarySkillId then
combatScore=combatScore * 0.05
end
local rWeight=if bookId==forcedSkillId
then 1000000000
elseif (secondarySkillId and bookId==secondarySkillId) then 900000000
elseif dCoef > 0 then combatScore
else (SkillRarityOrder[sCat.rarity or "Common"] or 1)
table.insert(candidates,{
id=bookId,
name=sCat.name or bookId,
rarity=sCat.rarity or "Common",
rarityWeight=rWeight,
damageCoef=dCoef,
})
end
end
end
end
table.sort(candidates,function(a,b)
if a.rarityWeight~=b.rarityWeight then
return a.rarityWeight > b.rarityWeight
end
if a.damageCoef~=b.damageCoef then
return a.damageCoef > b.damageCoef
end
return a.id < b.id
end)
local targetCount=math.min(#unlockedIndices,#candidates)
local topList={}
local topSet={}
for i=1,targetCount do
topList[i]=candidates[i]
topSet[candidates[i].id]=true
end
local placed={}
for _,slotIdx in ipairs(unlockedIndices) do
local curSkill=bookSlots["Slot" .. slotIdx] or ""
if curSkill~="" and topSet[curSkill] then
placed[curSkill]=true
end
end
for _,slotIdx in ipairs(unlockedIndices) do
local curSkill=bookSlots["Slot" .. slotIdx] or ""
if curSkill=="" or not topSet[curSkill] then
local nextBest=nil
for _,cand in ipairs(topList) do
if not placed[cand.id] then
nextBest=cand
break
end
end
if nextBest then
local existingSlot=currentlyOnThisRod[nextBest.id]
if existingSlot and existingSlot~=slotIdx then
pcall(function()
EquipmentsController.EquipMoveset:Fire("",existingSlot)
end)
task.wait(0.06)
end
local res=EquipmentsController.EquipMoveset:Fire(nextBest.id,slotIdx)
if res=="Success" then
placed[nextBest.id]=true
bookSlots["Slot" .. slotIdx]=nextBest.id
notify(
"Auto Equip Skill",
string.format("Equipped Slot [%d]: %s (%s).",slotIdx,nextBest.name,nextBest.rarity),
4
)
task.wait(0.08)
end
end
end
end
end
end
end
if cfg and cfg.Enabled and cfg.AutoEquipRod and FishingController:GetState()=="Idling" then
ensureRodEquipped()
end
end)
IsSyncingRodSkills=false
end
do
local cachedRodSkillCooldownMap=nil
local function getActiveSkillCooldownMap()
if type(cachedRodSkillCooldownMap)=="table" then
return cachedRodSkillCooldownMap
end
if type(RodController.CooldownActive)=="table" then
cachedRodSkillCooldownMap=RodController.CooldownActive
return cachedRodSkillCooldownMap
end
if debug and type(debug.getupvalues)=="function" and type(RodController.OnTick)=="function" then
local ok,upvals=pcall(debug.getupvalues,RodController.OnTick)
if ok and type(upvals)=="table" and type(upvals[2])=="table" then
cachedRodSkillCooldownMap=upvals[2]
return cachedRodSkillCooldownMap
end
end
return nil
end
local function isSkillSlotCasting(slotName: string): boolean
local cdMap=getActiveSkillCooldownMap()
if type(cdMap)=="table" then
local entry=cdMap[slotName]
if type(entry)=="table" and entry.phase=="Casting" then
return true
end
end
return false
end
local function getSkillSlotRemainingCooldown(slotName: string): number
local cdMap=getActiveSkillCooldownMap()
if type(cdMap)=="table" then
local entry=cdMap[slotName]
if type(entry)=="table" then
if type(entry.endTick)=="number" and entry.phase=="Cooldown" then
local nowRef=(entry.endTick > 1e8) and tick() or os.clock()
return math.max(0,entry.endTick - nowRef)
end
return 1.5
elseif entry~=nil then
return 1.5
end
end
return 0
end
local function isSkillSlotOnCooldown(slotName: string): boolean
return getSkillSlotRemainingCooldown(slotName) > 0
end
_G.AutoFishConfig._isSkillSlotCasting=isSkillSlotCasting
_G.AutoFishConfig._isSkillSlotOnCooldown=isSkillSlotOnCooldown
_G.AutoFishConfig._getSkillSlotRemainingCooldown=getSkillSlotRemainingCooldown
end
local FinisherHoldStartClock=0
local LastFinisherCastClock=0
local LastFinisherCastDuration=0
local LastFinisherFishKey=""
function _R.estimateSkillDamage(fSkillCat: any?,eqRodId: string?,eqRodData: any?,pd: any?): (number,number)
local baseRodDmg=math.max(100,getRodAttackDamage(eqRodId or "wooden_rod",eqRodData))
local liveAtk=(_R.StatController and type(_R.StatController.Get)=="function" and tonumber(_R.StatController:Get("attackDamage"))) or baseRodDmg
local rawCoef=tonumber(fSkillCat and fSkillCat.damageCoef) or 12500
local unitSkillMult=1.0
local eqUnits=pd and pd.Units and pd.Units.Equipped
local ownedUnits=pd and pd.Units and pd.Units.Owned
if type(eqUnits)=="table" and type(ownedUnits)=="table" and eqUnits[1] and type(ownedUnits[eqUnits[1]])=="table" then
local uMult=tonumber(ownedUnits[eqUnits[1]].SkillDamageMultiplier)
if uMult and uMult > 0 then
unitSkillMult=math.clamp(uMult,0.75,1.5)
end
end
local baseSkillDmg=0
if fSkillCat and ((tonumber(fSkillCat.fishCurrentHpPct) or 0) > 0 or (tonumber(fSkillCat.fishMaxHpPct) or 0) > 0) then
baseSkillDmg=liveAtk * 4.5
elseif rawCoef > 100 then
local statSkillBase=(_R.StatController and type(_R.StatController.Get)=="function" and tonumber(_R.StatController:Get("skillBaseDamage"))) or 1
local statSkillPct=(_R.StatController and type(_R.StatController.Get)=="function" and tonumber(_R.StatController:Get("skillDamagePct"))) or 0
baseSkillDmg=rawCoef * statSkillBase * (1 + statSkillPct) * 0.85
else
baseSkillDmg=liveAtk * rawCoef
end
return baseSkillDmg * unitSkillMult,liveAtk
end
function _R.isSkillSlotReadyAndSafe(slotName: string,_pd: any,eqRodData: any?,eqRodCat: any?,curLevel: number): boolean
if not (eqRodData and eqRodCat) then
return false
end
local slotIndex=tonumber(string.match(slotName,"%d+"))
if not slotIndex or slotIndex > (eqRodCat.skillSlots or 4) then
return false
end
local rodLvl=getRequiredExp_Level.getLevel(eqRodData.MasteryXp or 0)
local unlockLvl=eqRodCat.slotUnlockLevels and eqRodCat.slotUnlockLevels[slotIndex]
if not unlockLvl or rodLvl < unlockLvl then
return false
end
local bookSlots=eqRodData.BookSlots or {}
local skId=bookSlots[slotName]
if type(skId)~="string" or skId=="" then
return false
end
local sCat=Catalog.Skill.GetById(skId)
if not sCat then
return false
end
if #_R.skillRequirements.Missing(skId,bookSlots) > 0 then
return false
end
if _R.PlayerEnergyNow~=nil and _R.playerVitals and type(_R.playerVitals.SkillCost)=="function" then
local okC,cost=pcall(_R.playerVitals.SkillCost,sCat.rarity,sCat.energyCostPct,curLevel)
if okC and type(cost)=="number" and _R.PlayerEnergyNow < cost then
return false
end
end
if _R.PlayerHpNow~=nil and _R.PlayerMaxHpNow~=nil and _R.PlayerMaxHpNow > 0 then
local hpRatio=_R.PlayerHpNow / _R.PlayerMaxHpNow
local loseEff=_R.findSkillEffect(sCat,"LoseIfHpBelowPct")
if loseEff and hpRatio<=((tonumber(loseEff.value) or 0.5) + 0.12) then
return false
end
local selfCostEff=_R.findSkillEffect(sCat,"SelfHpCostPct")
if selfCostEff and hpRatio<=((tonumber(selfCostEff.value) or 0.5) + 0.15) then
return false
end
end
return true
end
function _R.hasAnyCastableSkillNow(): boolean
local cfg=_G.AutoFishConfig
if not (cfg and cfg.AutoSkill) then
return false
end
local pd=PlayerDataV2Controller and PlayerDataV2Controller:Fetch()
local curLevel=_R.getPlayerLevel(pd)
local eqRodId=pd and pd.RodEquip
local eqRodData=eqRodId and pd.Rods and pd.Rods[eqRodId]
local eqRodCat=eqRodId and Catalog.Rod.GetById(eqRodId)
if not (eqRodData and eqRodCat) then
return false
end
local isSlotOnCd=cfg._isSkillSlotOnCooldown
for _,slotName in ipairs(SkillSlots) do
local onCd=(type(isSlotOnCd)=="function") and isSlotOnCd(slotName) or false
if not onCd and _R.isSkillSlotReadyAndSafe(slotName,pd,eqRodData,eqRodCat,curLevel) then
return true
end
end
return false
end
local function tryCastAutoSkill()
local cfg=_G.AutoFishConfig
if not cfg then
return
end
cfg._holdNormalClickForFinisher=false
local isSlotCasting=cfg._isSkillSlotCasting
local isSlotOnCd=cfg._isSkillSlotOnCooldown
local getSlotRemCd=cfg._getSkillSlotRemainingCooldown
local inRaidNow=(type(cfg._isInRaidInstance)=="function") and cfg._isInRaidInstance() or false
local lastHitSpec=(not inRaidNow and cfg.AutoRodQuest) and cfg._activeLastHitSpec or nil
local priorityFirstSkillId=(not inRaidNow and cfg.AutoRodQuest) and cfg._activePriorityFirstSkill or nil
local fishId,curHp,maxHp=FishingController:GetFishInfo()
curHp=tonumber(curHp) or 0
maxHp=tonumber(maxHp) or 0
local curFishKey=tostring(fishId or "") .. "_" .. tostring(maxHp)
if curFishKey~=LastFinisherFishKey then
LastFinisherFishKey=curFishKey
FinisherHoldStartClock=0
LastFinisherCastClock=0
LastFinisherCastDuration=0
end
if LastFinisherCastClock > 0 and (os.clock() - LastFinisherCastClock)<=LastFinisherCastDuration and LocalPlayer:GetAttribute("IsUsingSkill")==true then
cfg._holdNormalClickForFinisher=true
return
end
local pd=PlayerDataV2Controller:Fetch()
local curLevel=_R.getPlayerLevel(pd)
local eqRodId=pd and pd.RodEquip
local eqRodData=eqRodId and pd.Rods and pd.Rods[eqRodId]
local eqRodCat=eqRodId and Catalog.Rod.GetById(eqRodId)
local bookSlots=(eqRodData and eqRodData.BookSlots) or {}
if not lastHitSpec and cfg.AutoDailyQuest and pd and pd.DailyQuest and type(pd.DailyQuest.Active)=="table" and pd.DailyQuest.Active.Template=="skill_kill" then
local bestSkId=nil
local bestRemCd=math.huge
for _,slotName in ipairs(SkillSlots) do
local skId=bookSlots[slotName]
if type(skId)=="string" and skId~="" and _R.isSkillSlotReadyAndSafe(slotName,pd,eqRodData,eqRodCat,curLevel) then
local sCat=Catalog.Skill.GetById(skId)
if sCat and ((tonumber(sCat.damageCoef) or 0) > 0 or (tonumber(sCat.fishCurrentHpPct) or 0) > 0 or (tonumber(sCat.fishMaxHpPct) or 0) > 0) then
local remCd=(type(getSlotRemCd)=="function") and getSlotRemCd(slotName) or 0
if remCd < bestRemCd then
bestRemCd=remCd
bestSkId=skId
if remCd<=0 then
break
end
end
end
end
end
if bestSkId then
lastHitSpec={
skillId=bestSkId,
rarity=nil,
fishIds=nil,
}
end
end
local needsSkillLastHit=false
local finisherSlotName=nil
local finisherSkillId=nil
if cfg.AutoSkill and lastHitSpec and type(lastHitSpec.skillId)=="string" and type(fishId)=="string" and fishId~="" and curHp > 0 then
local fCat=Catalog.Fish.GetById(fishId)
local rarityOk=(not lastHitSpec.rarity) or (fCat and fCat.rarity==lastHitSpec.rarity)
local fishOk=(not lastHitSpec.fishIds) or (lastHitSpec.fishIds[fishId]==true)
if rarityOk and fishOk then
for _,slotName in ipairs(SkillSlots) do
if bookSlots[slotName]==lastHitSpec.skillId then
needsSkillLastHit=true
finisherSlotName=slotName
finisherSkillId=lastHitSpec.skillId
break
end
end
end
end
local prioritySlotName=nil
if priorityFirstSkillId then
for _,slotName in ipairs(SkillSlots) do
if bookSlots[slotName]==priorityFirstSkillId then
prioritySlotName=slotName
break
end
end
end
local keysTable=KeybindsController.Keys
if not keysTable then
return
end
if needsSkillLastHit and finisherSlotName and finisherSkillId then
local nowClock=os.clock()
local isFinisherCastingNow=(type(isSlotCasting)=="function" and isSlotCasting(finisherSlotName))
or (LastFinisherCastClock > 0 and (nowClock - LastFinisherCastClock)<=LastFinisherCastDuration and LocalPlayer:GetAttribute("IsUsingSkill")==true)
if isFinisherCastingNow then
cfg._holdNormalClickForFinisher=true
return
end
local fSkillCat=Catalog.Skill.GetById(finisherSkillId)
local skillDmg,liveAtk=_R.estimateSkillDamage(fSkillCat,eqRodId,eqRodData,pd)
local effectiveClickDmg=math.clamp(math.max(liveAtk,tonumber(cfg._lastObservedClickDmg) or 0),liveAtk,liveAtk * 3.0)
local executeHp=math.max(skillDmg * 0.88,effectiveClickDmg * 1.35)
local holdSafeHp=math.max(skillDmg * 2.15,effectiveClickDmg * 2.80,maxHp * 0.22)
if curHp<=executeHp then
local remCd=(type(getSlotRemCd)=="function") and getSlotRemCd(finisherSlotName) or 0
if FinisherHoldStartClock==0 then
FinisherHoldStartClock=nowClock
end
if remCd<=5.0 and (nowClock - FinisherHoldStartClock)<=6.0 then
cfg._holdNormalClickForFinisher=true
else
cfg._holdNormalClickForFinisher=false
end
if not cfg.AutoSkill or PendingQTE or (nowClock - LastSkillTime < 0.22) or skillCastBlocked(LocalPlayer) then
return
end
local onCd=(type(isSlotOnCd)=="function") and isSlotOnCd(finisherSlotName) or false
local readySafe=_R.isSkillSlotReadyAndSafe(finisherSlotName,pd,eqRodData,eqRodCat,curLevel)
local keyEntry=keysTable[finisherSlotName]
if not onCd and readySafe and keyEntry and type(keyEntry.callback)=="function" then
LastSkillTime=nowClock
LastFinisherCastClock=nowClock
LastFinisherCastDuration=(tonumber(fSkillCat and fSkillCat.castTime) or 15) + 1.0
cfg._holdNormalClickForFinisher=true
task.spawn(keyEntry.callback,false)
end
return
elseif curHp<=holdSafeHp then
FinisherHoldStartClock=0
cfg._holdNormalClickForFinisher=false
return
else
FinisherHoldStartClock=0
end
else
FinisherHoldStartClock=0
end
if not cfg.AutoSkill or PendingQTE then
return
end
if os.clock() - LastSkillTime < 0.25 then
return
end
if skillCastBlocked(LocalPlayer) then
return
end
if prioritySlotName and prioritySlotName~=finisherSlotName then
local onCd=(type(isSlotOnCd)=="function") and isSlotOnCd(prioritySlotName) or false
local readySafe=_R.isSkillSlotReadyAndSafe(prioritySlotName,pd,eqRodData,eqRodCat,curLevel)
local keyEntry=keysTable[prioritySlotName]
if not onCd and readySafe and keyEntry and type(keyEntry.callback)=="function" then
LastSkillTime=os.clock()
task.spawn(keyEntry.callback,false)
return
end
end
for _,slotName in ipairs(SkillSlots) do
local allowThisSlot=not (needsSkillLastHit and slotName==finisherSlotName)
if allowThisSlot then
local isOnCooldown=(type(isSlotOnCd)=="function") and isSlotOnCd(slotName) or false
local readySafe=_R.isSkillSlotReadyAndSafe(slotName,pd,eqRodData,eqRodCat,curLevel)
local keyEntry=keysTable[slotName]
if not isOnCooldown and readySafe and keyEntry and type(keyEntry.callback)=="function" then
LastSkillTime=os.clock()
task.spawn(keyEntry.callback,false)
break
end
end
end
end
local Theme={
WindowBg=Color3.fromRGB(13,18,28),
SidebarBg=Color3.fromRGB(11,16,25),
CardBg=Color3.fromRGB(18,25,38),
ControlBg=Color3.fromRGB(12,17,26),
ActiveTabBg=Color3.fromRGB(26,41,66),
HoverTabBg=Color3.fromRGB(19,30,48),
BadgeBg=Color3.fromRGB(24,40,66),
Stroke=Color3.fromRGB(32,46,70),
ActiveStroke=Color3.fromRGB(58,98,160),
AccentBlue=Color3.fromRGB(101,191,255),
AccentDeep=Color3.fromRGB(52,126,232),
SliderThumb=Color3.fromRGB(122,188,255),
ToggleOffBg=Color3.fromRGB(32,43,60),
ToggleOffKnob=Color3.fromRGB(120,138,164),
ToggleOnKnob=Color3.fromRGB(12,20,34),
TextPrimary=Color3.fromRGB(240,245,255),
TextSecondary=Color3.fromRGB(214,228,248),
SidebarText=Color3.fromRGB(168,184,208),
TextMuted=Color3.fromRGB(127,147,174),
OnlineGreen=Color3.fromRGB(67,181,129),
}
local FontBold=Font.new("rbxasset://fonts/families/Ubuntu.json",Enum.FontWeight.Bold)
local FontMedium=Font.new("rbxasset://fonts/families/Ubuntu.json",Enum.FontWeight.Medium)
local CustomSvgDefinitions: { [string]: string }={
main=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<rect x="3.0" y="3.0" width="7.2" height="7.2" rx="2.0" />
<rect x="13.8" y="3.0" width="7.2" height="7.2" rx="2.0" />
<rect x="3.0" y="13.8" width="7.2" height="7.2" rx="2.0" />
<rect x="13.8" y="13.8" width="7.2" height="7.2" rx="2.0" />
</svg>]],
rod_skills=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M 3.5 20.5 L 16.5 3.5" />
<path d="M 5.5 15.2 L 8.8 18.5" />
<circle cx="9.5" cy="16.2" r="2.0" />
<path d="M 16.5 3.5 C 19.6 6.2 19.8 10.4 18.5 14.5" />
<path d="M 18.5 14.5 L 18.5 17.0 C 18.5 19.4 14.6 19.4 14.6 17.0 L 16.2 17.9" />
</svg>]],
quests=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<circle cx="12.0" cy="12.0" r="8.5" />
<path d="M 12.0 2.2 L 12.0 4.4 M 12.0 19.6 L 12.0 21.8 M 2.2 12.0 L 4.4 12.0 M 19.6 12.0 L 21.8 12.0" />
<path d="M 15.6 8.4 L 13.4 13.4 L 8.4 15.6 L 10.6 10.6 Z" />
</svg>]],
gacha=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M 7.4 4.0 L 16.6 4.0 L 21.0 9.6 L 12.0 20.4 L 3.0 9.6 Z" />
<path d="M 3.0 9.6 L 21.0 9.6" />
<path d="M 7.4 4.0 L 9.2 9.6 L 12.0 20.4 L 14.8 9.6 L 16.6 4.0" />
</svg>]],
settings=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<circle cx="12.0" cy="12.0" r="3.2" />
<path d="M 10.1 5.5 L 10.2 2.8 L 13.8 2.8 L 13.9 5.5 L 16.7 7.1 L 19.1 5.8 L 20.9 8.9 L 18.6 10.4 L 18.6 13.6 L 20.9 15.1 L 19.1 18.2 L 16.7 16.9 L 13.9 18.5 L 13.8 21.2 L 10.2 21.2 L 10.1 18.5 L 7.3 16.9 L 4.9 18.2 L 3.1 15.1 L 5.4 13.6 L 5.4 10.4 L 3.1 8.9 L 4.9 5.8 L 7.3 7.1 Z" />
</svg>]],
search=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<circle cx="10.5" cy="10.5" r="6.2" />
<path d="M 15.1 15.1 L 20.2 20.2" />
</svg>]],
collapse=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M 14.5 4.0 L 20.0 4.0 L 20.0 9.5 M 20.0 4.0 L 13.8 10.2 M 9.5 20.0 L 4.0 20.0 L 4.0 14.5 M 4.0 20.0 L 10.2 13.8" />
</svg>]],
chevron_right=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M 9.0 6.0 L 15.0 12.0 L 9.0 18.0" />
</svg>]],
check=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2.0" stroke-linecap="round" stroke-linejoin="round">
<path d="M 5.0 12.5 L 9.6 17.0 L 19.0 7.5" />
</svg>]],
auto_fish=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<circle cx="12.0" cy="4.8" r="2.0" />
<path d="M 12.0 6.8 L 12.0 15.2 C 12.0 20.0 18.2 20.0 18.2 14.8 L 18.2 12.4 L 15.8 14.6 M 4.5 14.2 L 8.5 14.2 M 3.5 18.0 L 7.8 18.0" />
</svg>]],
sell_lock=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<rect x="5.0" y="10.5" width="14.0" height="10.0" rx="2.5" />
<path d="M 8.2 10.5 L 8.2 7.4 C 8.2 4.6 15.8 4.6 15.8 7.4 L 15.8 10.5 M 12.0 14.2 L 12.0 17.0" />
</svg>]],
skill_book=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<rect x="4.5" y="3.5" width="15.0" height="17.0" rx="2.2" />
<path d="M 8.2 3.5 L 8.2 20.5 M 11.5 8.5 L 16.2 8.5 M 11.5 12.5 L 15.2 12.5" />
</svg>]],
rod_quest=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M 12.0 3.0 L 19.2 6.0 L 19.2 12.2 C 19.2 16.6 15.9 19.6 12.0 21.2 C 8.1 19.6 4.8 16.6 4.8 12.2 L 4.8 6.0 Z" />
<path d="M 8.8 15.2 L 15.2 8.8 M 12.2 8.8 L 15.2 8.8 L 15.2 11.8" />
</svg>]],
daily_star=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M 12.0 3.2 L 14.6 8.6 L 20.5 9.5 L 16.2 13.7 L 17.2 19.6 L 12.0 16.8 L 6.8 19.6 L 7.8 13.7 L 3.5 9.5 L 9.4 8.6 Z" />
</svg>]],
unit_crest=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M 12.0 3.0 L 19.8 7.5 L 19.8 16.5 L 12.0 21.0 L 4.2 16.5 L 4.2 7.5 Z" />
<path d="M 12.0 8.2 L 15.8 12.0 L 12.0 15.8 L 8.2 12.0 Z" />
</svg>]],
ocean_chest=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<rect x="3.5" y="8.5" width="17.0" height="11.5" rx="2.2" />
<path d="M 3.5 12.8 L 20.5 12.8 M 6.5 8.5 C 6.5 5.2 17.5 5.2 17.5 8.5 M 12.0 11.2 L 12.0 14.8" />
</svg>]],
aura_sparkle=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M 11.5 3.5 L 13.8 9.8 L 20.0 12.0 L 13.8 14.2 L 11.5 20.5 L 9.2 14.2 L 3.0 12.0 L 9.2 9.8 Z" />
<path d="M 18.5 3.5 L 18.5 7.5 M 16.5 5.5 L 20.5 5.5" />
</svg>]],
dragon_crest=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M 12.0 4.0 L 16.5 8.5 L 21.0 6.2 L 18.6 14.6 L 12.0 20.2 L 5.4 14.6 L 3.0 6.2 L 7.5 8.5 Z" />
<path d="M 12.0 9.2 L 14.6 13.0 L 12.0 16.4 L 9.4 13.0 Z" />
</svg>]],
raid_swords=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M 14.5 17.5 L 3.0 6.0 L 3.0 3.0 L 6.0 3.0 L 17.5 14.5 M 13.0 19.0 L 19.0 13.0 M 16.0 16.0 L 20.0 20.0 M 19.0 21.0 L 21.0 19.0" />
<path d="M 14.5 6.5 L 18.0 3.0 L 21.0 3.0 L 21.0 6.0 L 17.5 9.5 M 5.0 13.0 L 11.0 19.0 M 8.0 16.0 L 4.0 20.0 M 3.0 19.0 L 5.0 21.0" />
</svg>]],
reroll_bolt=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M 13.2 3.0 L 5.5 13.2 L 11.5 13.2 L 10.2 21.0 L 18.5 10.6 L 12.5 10.6 Z" />
</svg>]],
keybind=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<rect x="3.0" y="5.5" width="18.0" height="13.0" rx="2.5" />
<path d="M 7.0 9.5 L 8.5 9.5 M 11.2 9.5 L 12.8 9.5 M 15.5 9.5 L 17.0 9.5 M 7.0 13.2 L 8.5 13.2 M 15.5 13.2 L 17.0 13.2 M 9.5 15.0 L 14.5 15.0" />
</svg>]],
vehicle=[[
<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M 3.0 13.5 L 6.0 7.5 L 15.5 7.5 L 18.5 11.5 L 21.0 12.2 L 21.0 16.5 L 3.0 16.5 Z" />
<circle cx="7.2" cy="17.5" r="2.2" />
<circle cx="16.8" cy="17.5" r="2.2" />
</svg>]],
}
local function resolveSvgIconId(rawIdOrTitle: string?): string
local key=string.lower(tostring(rawIdOrTitle or "main"))
if CustomSvgDefinitions[key] then
return key
end
if string.find(key,"main") then return "main" end
if string.find(key,"vehicle") or string.find(key,"boat") or string.find(key,"truck") or string.find(key,"sail") then return "vehicle" end
if string.find(key,"rod quest") then return "rod_quest" end
if string.find(key,"rod") then return "rod_skills" end
if string.find(key,"daily") then return "daily_star" end
if string.find(key,"quest") or string.find(key,"island") then return "quests" end
if string.find(key,"gacha") then return "gacha" end
if string.find(key,"setting") or string.find(key,"config") then return "settings" end
if string.find(key,"fish") then return "auto_fish" end
if string.find(key,"sell") or string.find(key,"lock") then return "sell_lock" end
if string.find(key,"skill book") or string.find(key,"auto skill") then return "skill_book" end
if string.find(key,"reroll") then return "reroll_bolt" end
if string.find(key,"unit") then return "unit_crest" end
if string.find(key,"ocean") or string.find(key,"chest") then return "ocean_chest" end
if string.find(key,"aura") then return "aura_sparkle" end
if string.find(key,"raid") or string.find(key,"dungeon") then return "raid_swords" end
if string.find(key,"dragon") or string.find(key,"boss") then return "dragon_crest" end
if string.find(key,"keybind") or string.find(key,"system") then return "keybind" end
return "main"
end
local function createCustomSvgIcon(
parent: Instance,
iconName: string,
iconSize: number?,
initialColor: Color3?,
position: UDim2?
)
local sz=iconSize or 18
local curColor=initialColor or Theme.TextMuted
local strokePx=math.clamp(1.8 * (sz / 18),1.4,2.2)
local container=Instance.new("Frame")
container.Name="SvgIcon_" .. tostring(iconName)
container.Size=UDim2.fromOffset(sz,sz)
container.Position=position or UDim2.new(0,0,0,0)
container.BackgroundTransparency=1
container.BorderSizePixel=0
container.Parent=parent
local strokeTargets: { UIStroke }={}
local fillTargets: { Frame }={}
local function drawVectorSegment(x0: number,y0: number,x1: number,y1: number)
local px0=(x0 / 24) * sz
local py0=(y0 / 24) * sz
local px1=(x1 / 24) * sz
local py1=(y1 / 24) * sz
local dx=px1 - px0
local dy=py1 - py0
local dist=math.sqrt(dx * dx + dy * dy)
if dist < 0.05 then
return
end
local seg=Instance.new("Frame")
seg.AnchorPoint=Vector2.new(0.5,0.5)
seg.Position=UDim2.fromOffset((px0 + px1) * 0.5,(py0 + py1) * 0.5)
seg.Size=UDim2.fromOffset(dist + strokePx * 0.85,strokePx)
seg.Rotation=math.deg(math.atan2(dy,dx))
seg.BackgroundColor3=curColor
seg.BorderSizePixel=0
seg.Parent=container
local cap=Instance.new("UICorner")
cap.CornerRadius=UDim.new(1,0)
cap.Parent=seg
table.insert(fillTargets,seg)
end
local function parseAndRenderSvgPath(d: string)
local cleanD=string.gsub(d,"([A-Za-z])"," %1 ")
cleanD=string.gsub(cleanD,","," ")
local tokens={}
for tok in string.gmatch(cleanD,"%S+") do
table.insert(tokens,tok)
end
local i=1
local curX,curY=0,0
local startX,startY=0,0
local cmd="M"
while i<=#tokens do
local t=tokens[i]
if string.match(t,"^[A-Za-z]$") then
cmd=t
i += 1
end
if cmd=="M" then
local nx=tonumber(tokens[i]) or 0
local ny=tonumber(tokens[i + 1]) or 0
curX,curY=nx,ny
startX,startY=nx,ny
i += 2
cmd="L"
elseif cmd=="L" then
local nx=tonumber(tokens[i]) or 0
local ny=tonumber(tokens[i + 1]) or 0
drawVectorSegment(curX,curY,nx,ny)
curX,curY=nx,ny
i += 2
elseif cmd=="H" then
local nx=tonumber(tokens[i]) or 0
drawVectorSegment(curX,curY,nx,curY)
curX=nx
i += 1
elseif cmd=="V" then
local ny=tonumber(tokens[i]) or 0
drawVectorSegment(curX,curY,curX,ny)
curY=ny
i += 1
elseif cmd=="C" then
local x1=tonumber(tokens[i]) or 0
local y1=tonumber(tokens[i + 1]) or 0
local x2=tonumber(tokens[i + 2]) or 0
local y2=tonumber(tokens[i + 3]) or 0
local ex=tonumber(tokens[i + 4]) or 0
local ey=tonumber(tokens[i + 5]) or 0
local steps=7
local prevX,prevY=curX,curY
for s=1,steps do
local u=s / steps
local inv=1 - u
local bx=(inv ^ 3) * curX + 3 * (inv ^ 2) * u * x1 + 3 * inv * (u ^ 2) * x2 + (u ^ 3) * ex
local by=(inv ^ 3) * curY + 3 * (inv ^ 2) * u * y1 + 3 * inv * (u ^ 2) * y2 + (u ^ 3) * ey
drawVectorSegment(prevX,prevY,bx,by)
prevX,prevY=bx,by
end
curX,curY=ex,ey
i += 6
elseif cmd=="Q" then
local x1=tonumber(tokens[i]) or 0
local y1=tonumber(tokens[i + 1]) or 0
local ex=tonumber(tokens[i + 2]) or 0
local ey=tonumber(tokens[i + 3]) or 0
local steps=6
local prevX,prevY=curX,curY
for s=1,steps do
local u=s / steps
local inv=1 - u
local bx=(inv ^ 2) * curX + 2 * inv * u * x1 + (u ^ 2) * ex
local by=(inv ^ 2) * curY + 2 * inv * u * y1 + (u ^ 2) * ey
drawVectorSegment(prevX,prevY,bx,by)
prevX,prevY=bx,by
end
curX,curY=ex,ey
i += 4
elseif cmd=="Z" or cmd=="z" then
drawVectorSegment(curX,curY,startX,startY)
curX,curY=startX,startY
else
i += 1
end
end
end
local function buildIconGeometry(targetIconName: string)
for _,ch in ipairs(container:GetChildren()) do
ch:Destroy()
end
table.clear(strokeTargets)
table.clear(fillTargets)
local resolved=resolveSvgIconId(targetIconName)
local svgMarkup=CustomSvgDefinitions[resolved] or CustomSvgDefinitions.main
for rectTag in string.gmatch(svgMarkup,"<rect[^/>]+/>") do
local x=tonumber(string.match(rectTag,"x=\"([^\"]+)\"")) or 0
local y=tonumber(string.match(rectTag,"y=\"([^\"]+)\"")) or 0
local w=tonumber(string.match(rectTag,"width=\"([^\"]+)\"")) or 0
local h=tonumber(string.match(rectTag,"height=\"([^\"]+)\"")) or 0
local rx=tonumber(string.match(rectTag,"rx=\"([^\"]+)\"")) or 0
local rf=Instance.new("Frame")
rf.Position=UDim2.fromOffset((x / 24) * sz,(y / 24) * sz)
rf.Size=UDim2.fromOffset((w / 24) * sz,(h / 24) * sz)
rf.BackgroundTransparency=1
rf.BorderSizePixel=0
rf.Parent=container
if rx > 0 then
local rc=Instance.new("UICorner")
rc.CornerRadius=UDim.new(0,math.max(1,math.floor((rx / 24) * sz + 0.5)))
rc.Parent=rf
end
local rs=Instance.new("UIStroke")
rs.Color=curColor
rs.Thickness=strokePx
rs.LineJoinMode=Enum.LineJoinMode.Round
rs.Parent=rf
table.insert(strokeTargets,rs)
end
for circleTag in string.gmatch(svgMarkup,"<circle[^/>]+/>") do
local cx=tonumber(string.match(circleTag,"cx=\"([^\"]+)\"")) or 12
local cy=tonumber(string.match(circleTag,"cy=\"([^\"]+)\"")) or 12
local r=tonumber(string.match(circleTag,"r=\"([^\"]+)\"")) or 4
local cf=Instance.new("Frame")
cf.Position=UDim2.fromOffset(((cx - r) / 24) * sz,((cy - r) / 24) * sz)
cf.Size=UDim2.fromOffset(((r * 2) / 24) * sz,((r * 2) / 24) * sz)
cf.BackgroundTransparency=1
cf.BorderSizePixel=0
cf.Parent=container
local cc=Instance.new("UICorner")
cc.CornerRadius=UDim.new(1,0)
cc.Parent=cf
local cs=Instance.new("UIStroke")
cs.Color=curColor
cs.Thickness=strokePx
cs.Parent=cf
table.insert(strokeTargets,cs)
end
for pathD in string.gmatch(svgMarkup,"<path[^>]-d=\"([^\"]+)\"") do
parseAndRenderSvgPath(pathD)
end
end
buildIconGeometry(iconName)
local iconController={
Frame=container,
}
function iconController:SetColor(newColor: Color3,tweenSec: number?)
curColor=newColor
if tweenSec and tweenSec > 0 then
local ti=TweenInfo.new(tweenSec)
for _,st in ipairs(strokeTargets) do
TweenService:Create(st,ti,{ Color=newColor }):Play()
end
for _,fl in ipairs(fillTargets) do
TweenService:Create(fl,ti,{ BackgroundColor3=newColor }):Play()
end
else
for _,st in ipairs(strokeTargets) do
st.Color=newColor
end
for _,fl in ipairs(fillTargets) do
fl.BackgroundColor3=newColor
end
end
end
function iconController:SetIcon(newIconName: string)
buildIconGeometry(newIconName)
end
function iconController:SetRotation(deg: number,tweenSec: number?)
if tweenSec and tweenSec > 0 then
TweenService:Create(container,TweenInfo.new(tweenSec),{ Rotation=deg }):Play()
else
container.Rotation=deg
end
end
return iconController
end
local ScreenGui=Instance.new("ScreenGui")
ScreenGui.Name="SerennityHubGui"
ScreenGui.ResetOnSpawn=false
ScreenGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder=2147483647
ScreenGui.Parent=PlayerGui
ToastContainer=Instance.new("Frame")
ToastContainer.Name="ToastContainer"
ToastContainer.Size=UDim2.new(0,270,0,260)
ToastContainer.Position=UDim2.new(1,-286,1,-276)
ToastContainer.BackgroundTransparency=1
ToastContainer.Parent=ScreenGui
do
local ToastLayout=Instance.new("UIListLayout")
ToastLayout.SortOrder=Enum.SortOrder.LayoutOrder
ToastLayout.VerticalAlignment=Enum.VerticalAlignment.Bottom
ToastLayout.Padding=UDim.new(0,8)
ToastLayout.Parent=ToastContainer
end
local FloatingBtn=Instance.new("TextButton")
FloatingBtn.Name="SerennityFloatBtn"
FloatingBtn.Size=UDim2.new(0,52,0,52)
FloatingBtn.Position=UDim2.new(0,24,0,24)
FloatingBtn.BackgroundColor3=Theme.WindowBg
FloatingBtn.BorderSizePixel=0
FloatingBtn.Text=""
FloatingBtn.AutoButtonColor=false
FloatingBtn.Visible=IsMobileDevice or false
FloatingBtn.Parent=ScreenGui
do
local fbCorner=Instance.new("UICorner")
fbCorner.CornerRadius=UDim.new(0,12)
fbCorner.Parent=FloatingBtn
local fbStroke=Instance.new("UIStroke")
fbStroke.Color=Theme.AccentBlue
fbStroke.Transparency=0.25
fbStroke.Thickness=1.4
fbStroke.Parent=FloatingBtn
end
local CustomLogoAsset=""
local CustomLogoContent=nil
local applyCrossPlatformLogo=nil
;(function()
local logoFile="serennity_logo_v4.png"
local rgbaB64File="serennity_logo_96x96.b64"
local b64Chars="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local b64Lut={}
for i=1,#b64Chars do
b64Lut[string.byte(b64Chars,i)]=i - 1
end
local function decodeBase64Pure(b64: string): string
local clean=string.gsub(b64,"[^%w%+%/%=]","")
local out=table.create(math.floor(#clean * 3 / 4))
local outIdx=0
for i=1,#clean,4 do
local c1,c2,c3,c4=string.byte(clean,i,i + 3)
local v1=b64Lut[c1] or 0
local v2=b64Lut[c2] or 0
local v3=b64Lut[c3] or 0
local v4=b64Lut[c4] or 0
local n=bit32.bor(bit32.lshift(v1,18),bit32.lshift(v2,12),bit32.lshift(v3,6),v4)
outIdx += 1
out[outIdx]=string.char(bit32.band(bit32.rshift(n,16),0xFF))
if c3 and c3~=61 then
outIdx += 1
out[outIdx]=string.char(bit32.band(bit32.rshift(n,8),0xFF))
end
if c4 and c4~=61 then
outIdx += 1
out[outIdx]=string.char(bit32.band(n,0xFF))
end
end
return table.concat(out)
end
local function buildEditableLogoContent(rawRgbaB64: string)
local clean=string.gsub(rawRgbaB64,"[^%w%+%/%=]","")
local totalBytes=96 * 96 * 4
local buf=buffer.create(totalBytes)
local outOffset=0
for i=1,#clean,4 do
local c1,c2,c3,c4=string.byte(clean,i,i + 3)
local v1=b64Lut[c1] or 0
local v2=b64Lut[c2] or 0
local v3=b64Lut[c3] or 0
local v4=b64Lut[c4] or 0
local n=bit32.bor(bit32.lshift(v1,18),bit32.lshift(v2,12),bit32.lshift(v3,6),v4)
if outOffset < totalBytes then
buffer.writeu8(buf,outOffset,bit32.band(bit32.rshift(n,16),0xFF))
outOffset += 1
end
if c3 and c3~=61 and outOffset < totalBytes then
buffer.writeu8(buf,outOffset,bit32.band(bit32.rshift(n,8),0xFF))
outOffset += 1
end
if c4 and c4~=61 and outOffset < totalBytes then
buffer.writeu8(buf,outOffset,bit32.band(n,0xFF))
outOffset += 1
end
end
if outOffset < totalBytes then
return nil
end
local AS=game:GetService("AssetService")
local ei=AS:CreateEditableImage({ Size=Vector2.new(96,96) })
ei:WritePixelsBuffer(Vector2.zero,Vector2.new(96,96),buf)
return Content.fromObject(ei)
end
pcall(function()
if typeof(isfile)=="function" and typeof(readfile)=="function" and isfile(rgbaB64File) then
local cachedB64=readfile(rgbaB64File)
if type(cachedB64)=="string" and #cachedB64>=48000 then
CustomLogoContent=buildEditableLogoContent(cachedB64)
end
end
end)
if not CustomLogoContent and typeof(getcustomasset)=="function" then
pcall(function()
local validCached=false
for _,candidate in ipairs({ logoFile,"serennity_logo_v3.png" }) do
if typeof(isfile)=="function" and typeof(readfile)=="function" and isfile(candidate) then
local raw=readfile(candidate)
if type(raw)=="string" and #raw==69156 and string.sub(raw,1,4)=="\137PNG" then
local okA,resA=pcall(getcustomasset,candidate)
if okA and type(resA)=="string" and resA~="" then
CustomLogoAsset=resA
validCached=true
break
end
end
end
end
if not validCached then
CustomLogoAsset=""
end
end)
end
applyCrossPlatformLogo=function(fbImg: ImageLabel,sideImg: ImageLabel)
if CustomLogoContent then
pcall(function()
fbImg.ImageContent=CustomLogoContent
sideImg.ImageContent=CustomLogoContent
end)
return
end
task.spawn(function()
local appliedEditable=false
pcall(function()
local rawRgbaB64=game:HttpGet("https://pastefy.app/cM3JgxLc/raw")
if type(rawRgbaB64)=="string" and #rawRgbaB64>=48000 then
if typeof(writefile)=="function" then
pcall(writefile,rgbaB64File,rawRgbaB64)
end
local contentObj=buildEditableLogoContent(rawRgbaB64)
if contentObj then
CustomLogoContent=contentObj
fbImg.ImageContent=contentObj
sideImg.ImageContent=contentObj
appliedEditable=true
end
end
end)
if appliedEditable then
return
end
if typeof(getcustomasset)=="function" and CustomLogoAsset=="" then
pcall(function()
local rawB64=game:HttpGet("https://pastefy.app/7Rg2zUmZ/raw")
if type(rawB64)=="string" and #rawB64 > 1000 then
local pngBytes=decodeBase64Pure(rawB64)
if type(pngBytes)=="string" and #pngBytes==69156 and string.sub(pngBytes,1,4)=="\137PNG" then
if typeof(writefile)=="function" then
pcall(writefile,logoFile,pngBytes)
end
local okA,resA=pcall(getcustomasset,logoFile)
if okA and type(resA)=="string" and resA~="" then
CustomLogoAsset=resA
fbImg.Image=resA
sideImg.Image=resA
end
end
end
end)
end
task.wait(0.8)
if not fbImg.IsLoaded and not CustomLogoContent then
createCustomSvgIcon(FloatingBtn,"fish",24,Theme.AccentBlue,UDim2.new(0.5,-12,0.5,-12))
createCustomSvgIcon(sideImg.Parent,"fish",28,Theme.AccentBlue,UDim2.new(0,22,0,24))
end
end)
end
end)()
local fbLogo=Instance.new("ImageLabel")
fbLogo.Name="FloatLogo"
fbLogo.Size=UDim2.new(1,-8,1,-8)
fbLogo.Position=UDim2.new(0,4,0,4)
fbLogo.BackgroundTransparency=1
fbLogo.ScaleType=Enum.ScaleType.Fit
fbLogo.Image=CustomLogoAsset
fbLogo.Parent=FloatingBtn
local MainWindow=Instance.new("Frame")
MainWindow.Name="MainWindow"
MainWindow.Size=UDim2.new(0,880,0,556)
MainWindow.Position=UDim2.new(0.5,-440,0.5,-278)
MainWindow.BackgroundColor3=Theme.WindowBg
MainWindow.BorderSizePixel=0
MainWindow.ClipsDescendants=true
MainWindow.Parent=ScreenGui
do
local mwCorner=Instance.new("UICorner")
mwCorner.CornerRadius=UDim.new(0,12)
mwCorner.Parent=MainWindow
local mwStroke=Instance.new("UIStroke")
mwStroke.Color=Theme.Stroke
mwStroke.Thickness=1.2
mwStroke.Parent=MainWindow
end
local function makeDraggable(dragHandle: GuiObject,targetFrame: GuiObject)
local dragging=false
local dragInput=nil
local dragStart=nil
local startPos=nil
table.insert(Connections,dragHandle.InputBegan:Connect(function(input)
if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
dragging=true
dragHandle:SetAttribute("_WasDragged",false)
dragStart=input.Position
startPos=targetFrame.Position
input.Changed:Connect(function()
if input.UserInputState==Enum.UserInputState.End then
dragging=false
end
end)
end
end))
table.insert(Connections,dragHandle.InputChanged:Connect(function(input)
if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then
dragInput=input
end
end))
table.insert(Connections,UserInputService.InputChanged:Connect(function(input)
if input==dragInput and dragging and dragStart and startPos then
local delta=input.Position - dragStart
if delta.Magnitude > 14 then
dragHandle:SetAttribute("_WasDragged",true)
end
targetFrame.Position=UDim2.new(
startPos.X.Scale,
startPos.X.Offset + delta.X,
startPos.Y.Scale,
startPos.Y.Offset + delta.Y
)
end
end))
end
makeDraggable(FloatingBtn,FloatingBtn)
;(function()
local mwScale=Instance.new("UIScale")
mwScale.Name="ResponsiveScale"
mwScale.Scale=1
mwScale.Parent=MainWindow
local lastAppliedScale=1
local function updateMobileResponsiveScale()
local cam=workspace.CurrentCamera
if not cam then
return
end
local vp=cam.ViewportSize
if vp.X<=0 or vp.Y<=0 then
return
end
local newScale=1
if vp.X < 910 or vp.Y < 580 then
newScale=math.clamp(math.min((vp.X - 20) / 880,(vp.Y - 20) / 556),0.45,1)
end
if math.abs(newScale - lastAppliedScale) > 0.01 then
lastAppliedScale=newScale
mwScale.Scale=newScale
MainWindow.Position=UDim2.new(0.5,-math.floor(440 * newScale),0.5,-math.floor(278 * newScale))
end
end
updateMobileResponsiveScale()
if workspace.CurrentCamera then
table.insert(Connections,workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateMobileResponsiveScale))
end
end)()
local Sidebar=Instance.new("Frame")
Sidebar.Name="Sidebar"
Sidebar.Size=UDim2.new(0,240,1,0)
Sidebar.BackgroundColor3=Theme.SidebarBg
Sidebar.BorderSizePixel=0
Sidebar.Parent=MainWindow
do
local sbCorner=Instance.new("UICorner")
sbCorner.CornerRadius=UDim.new(0,12)
sbCorner.Parent=Sidebar
local SidebarDivider=Instance.new("Frame")
SidebarDivider.Name="SidebarDivider"
SidebarDivider.Size=UDim2.new(0,1,1,0)
SidebarDivider.Position=UDim2.new(1,-1,0,0)
SidebarDivider.BackgroundColor3=Theme.Stroke
SidebarDivider.BorderSizePixel=0
SidebarDivider.Parent=Sidebar
local BrandHeader=Instance.new("Frame")
BrandHeader.Name="BrandHeader"
BrandHeader.Size=UDim2.new(1,0,0,76)
BrandHeader.BackgroundTransparency=1
BrandHeader.Parent=Sidebar
makeDraggable(BrandHeader,MainWindow)
local LogoImage=Instance.new("ImageLabel")
LogoImage.Name="SerennityLogo"
LogoImage.Size=UDim2.new(0,48,0,48)
LogoImage.Position=UDim2.new(0,12,0,14)
LogoImage.BackgroundTransparency=1
LogoImage.ScaleType=Enum.ScaleType.Fit
LogoImage.Image=CustomLogoAsset
LogoImage.Parent=BrandHeader
if type(applyCrossPlatformLogo)=="function" then
applyCrossPlatformLogo(fbLogo,LogoImage)
end
local MapTitleLabel=Instance.new("TextLabel")
MapTitleLabel.Name="MapTitleLabel"
MapTitleLabel.Size=UDim2.new(1,-74,0,22)
MapTitleLabel.Position=UDim2.new(0,66,0,15)
MapTitleLabel.BackgroundTransparency=1
MapTitleLabel.FontFace=FontBold
MapTitleLabel.TextSize=14
MapTitleLabel.TextColor3=Theme.TextPrimary
MapTitleLabel.TextXAlignment=Enum.TextXAlignment.Left
MapTitleLabel.TextTruncate=Enum.TextTruncate.AtEnd
MapTitleLabel.Text=CurrentMapName
MapTitleLabel.Parent=BrandHeader
local HubSubLabel=Instance.new("TextLabel")
HubSubLabel.Name="HubSubLabel"
HubSubLabel.Size=UDim2.new(1,-72,0,20)
HubSubLabel.Position=UDim2.new(0,66,0,39)
HubSubLabel.BackgroundTransparency=1
HubSubLabel.FontFace=FontMedium
HubSubLabel.TextSize=13
HubSubLabel.TextColor3=Theme.AccentBlue
HubSubLabel.TextXAlignment=Enum.TextXAlignment.Left
HubSubLabel.Text="Serennity Hub • v3.9"
HubSubLabel.Parent=BrandHeader
task.spawn(function()
while task.wait(1) and MapTitleLabel and MapTitleLabel.Parent do
if MapTitleLabel.Text~=CurrentMapName then
MapTitleLabel.Text=CurrentMapName
end
end
end)
end
local NavListFrame=Instance.new("ScrollingFrame")
NavListFrame.Name="NavList"
NavListFrame.Size=UDim2.new(1,-24,1,-162)
NavListFrame.Position=UDim2.new(0,12,0,80)
NavListFrame.BackgroundTransparency=1
NavListFrame.BorderSizePixel=0
NavListFrame.ScrollBarThickness=0
NavListFrame.ScrollingDirection=Enum.ScrollingDirection.Y
NavListFrame.CanvasSize=UDim2.new(0,0,0,0)
NavListFrame.AutomaticCanvasSize=Enum.AutomaticSize.Y
NavListFrame.Parent=Sidebar
do
local NavListLayout=Instance.new("UIListLayout")
NavListLayout.SortOrder=Enum.SortOrder.LayoutOrder
NavListLayout.Padding=UDim.new(0,6)
NavListLayout.Parent=NavListFrame
end
do
local UserCard=Instance.new("Frame")
UserCard.Name="UserCard"
UserCard.Size=UDim2.new(1,-24,0,62)
UserCard.Position=UDim2.new(0,12,1,-74)
UserCard.BackgroundColor3=Theme.CardBg
UserCard.BorderSizePixel=0
UserCard.Parent=Sidebar
local ucCorner=Instance.new("UICorner")
ucCorner.CornerRadius=UDim.new(0,10)
ucCorner.Parent=UserCard
local ucStroke=Instance.new("UIStroke")
ucStroke.Color=Theme.Stroke
ucStroke.Thickness=1
ucStroke.Parent=UserCard
local AvatarImg=Instance.new("ImageLabel")
AvatarImg.Name="AvatarImg"
AvatarImg.Size=UDim2.new(0,38,0,38)
AvatarImg.Position=UDim2.new(0,10,0.5,-19)
AvatarImg.BackgroundColor3=Theme.ControlBg
AvatarImg.BorderSizePixel=0
AvatarImg.Image="rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150"
AvatarImg.Parent=UserCard
local avCorner=Instance.new("UICorner")
avCorner.CornerRadius=UDim.new(1,0)
avCorner.Parent=AvatarImg
local OnlineDot=Instance.new("Frame")
OnlineDot.Size=UDim2.new(0,10,0,10)
OnlineDot.Position=UDim2.new(0,38,0.5,9)
OnlineDot.BackgroundColor3=Theme.OnlineGreen
OnlineDot.BorderSizePixel=0
OnlineDot.Parent=UserCard
local odCorner=Instance.new("UICorner")
odCorner.CornerRadius=UDim.new(1,0)
odCorner.Parent=OnlineDot
local odStroke=Instance.new("UIStroke")
odStroke.Color=Theme.CardBg
odStroke.Thickness=1.5
odStroke.Parent=OnlineDot
local UcTitle=Instance.new("TextLabel")
UcTitle.Size=UDim2.new(1,-78,0,20)
UcTitle.Position=UDim2.new(0,56,0,10)
UcTitle.BackgroundTransparency=1
UcTitle.FontFace=FontBold
UcTitle.TextSize=15
UcTitle.TextColor3=Theme.TextPrimary
UcTitle.TextXAlignment=Enum.TextXAlignment.Left
UcTitle.TextTruncate=Enum.TextTruncate.AtEnd
UcTitle.Text=LocalPlayer.DisplayName
UcTitle.Parent=UserCard
local UcSub=Instance.new("TextLabel")
UcSub.Size=UDim2.new(1,-78,0,18)
UcSub.Position=UDim2.new(0,56,0,33)
UcSub.BackgroundTransparency=1
UcSub.FontFace=FontMedium
UcSub.TextSize=13
UcSub.TextColor3=Theme.AccentBlue
UcSub.TextXAlignment=Enum.TextXAlignment.Left
UcSub.TextTruncate=Enum.TextTruncate.AtEnd
UcSub.Text="@" .. LocalPlayer.Name .. " • " .. ClientDeviceType
UcSub.Parent=UserCard
createCustomSvgIcon(UserCard,"chevron_right",16,Theme.TextMuted,UDim2.new(1,-24,0.5,-8))
end
local ContentArea=Instance.new("Frame")
ContentArea.Name="ContentArea"
ContentArea.Size=UDim2.new(1,-240,1,0)
ContentArea.Position=UDim2.new(0,240,0,0)
ContentArea.BackgroundTransparency=1
ContentArea.Parent=MainWindow
local TopBar=Instance.new("Frame")
TopBar.Name="TopBar"
TopBar.Size=UDim2.new(1,0,0,58)
TopBar.BackgroundTransparency=1
TopBar.Parent=ContentArea
makeDraggable(TopBar,MainWindow)
local TopBarDivider=Instance.new("Frame")
TopBarDivider.Size=UDim2.new(1,0,0,1)
TopBarDivider.Position=UDim2.new(0,0,1,-1)
TopBarDivider.BackgroundColor3=Theme.Stroke
TopBarDivider.BorderSizePixel=0
TopBarDivider.Parent=TopBar
local ActiveTabIconCtrl=createCustomSvgIcon(TopBar,"main",18,Theme.AccentBlue,UDim2.new(0,24,0.5,-9))
local ActiveTabTitleLabel=Instance.new("TextLabel")
ActiveTabTitleLabel.Size=UDim2.new(0,240,0,26)
ActiveTabTitleLabel.Position=UDim2.new(0,50,0.5,-13)
ActiveTabTitleLabel.BackgroundTransparency=1
ActiveTabTitleLabel.FontFace=FontBold
ActiveTabTitleLabel.TextSize=19
ActiveTabTitleLabel.TextColor3=Theme.TextPrimary
ActiveTabTitleLabel.TextXAlignment=Enum.TextXAlignment.Left
ActiveTabTitleLabel.Text="Main"
ActiveTabTitleLabel.Parent=TopBar
local SearchFrame=Instance.new("Frame")
SearchFrame.Name="SearchFrame"
SearchFrame.Size=UDim2.new(0,210,0,34)
SearchFrame.Position=UDim2.new(1,-264,0.5,-17)
SearchFrame.BackgroundColor3=Theme.SidebarBg
SearchFrame.BorderSizePixel=0
SearchFrame.Parent=TopBar
local sfCorner=Instance.new("UICorner")
sfCorner.CornerRadius=UDim.new(0,7)
sfCorner.Parent=SearchFrame
local sfStroke=Instance.new("UIStroke")
sfStroke.Color=Theme.Stroke
sfStroke.Thickness=1
sfStroke.Parent=SearchFrame
local SearchIconCtrl=createCustomSvgIcon(SearchFrame,"search",16,Theme.TextMuted,UDim2.new(0,10,0.5,-8))
local SearchBox=Instance.new("TextBox")
SearchBox.Name="SearchBox"
SearchBox.Size=UDim2.new(1,-38,1,0)
SearchBox.Position=UDim2.new(0,32,0,0)
SearchBox.BackgroundTransparency=1
SearchBox.FontFace=FontMedium
SearchBox.TextSize=13
SearchBox.TextColor3=Theme.TextPrimary
SearchBox.PlaceholderText="Search"
SearchBox.PlaceholderColor3=Theme.TextMuted
SearchBox.TextXAlignment=Enum.TextXAlignment.Left
SearchBox.ClearTextOnFocus=false
SearchBox.Text=""
SearchBox.Parent=SearchFrame
SearchBox.Focused:Connect(function()
sfStroke.Color=Theme.AccentBlue
SearchIconCtrl:SetColor(Theme.AccentBlue,0.14)
end)
SearchBox.FocusLost:Connect(function()
sfStroke.Color=Theme.Stroke
SearchIconCtrl:SetColor(Theme.TextMuted,0.14)
end)
local CollapseBtn=Instance.new("TextButton")
CollapseBtn.Name="CollapseBtn"
CollapseBtn.Size=UDim2.new(0,30,0,30)
CollapseBtn.Position=UDim2.new(1,-42,0.5,-15)
CollapseBtn.BackgroundTransparency=1
CollapseBtn.Text=""
CollapseBtn.AutoButtonColor=false
CollapseBtn.Parent=TopBar
local CollapseIconCtrl=createCustomSvgIcon(CollapseBtn,"collapse",18,Theme.TextMuted,UDim2.new(0.5,-9,0.5,-9))
CollapseBtn.MouseEnter:Connect(function()
CollapseIconCtrl:SetColor(Theme.TextPrimary,0.12)
end)
CollapseBtn.MouseLeave:Connect(function()
CollapseIconCtrl:SetColor(Theme.TextMuted,0.12)
end)
local function setWindowVisible(vis: boolean)
MainWindow.Visible=vis
FloatingBtn.Visible=(not vis) or IsMobileDevice
end
CollapseBtn.MouseButton1Click:Connect(function()
setWindowVisible(false)
end)
local lastFloatingBtnToggleClock=0
local function onFloatingBtnActivated()
if FloatingBtn:GetAttribute("_WasDragged") then
FloatingBtn:SetAttribute("_WasDragged",false)
return
end
local now=os.clock()
if now - lastFloatingBtnToggleClock < 0.18 then
return
end
lastFloatingBtnToggleClock=now
if IsMobileDevice then
setWindowVisible(not MainWindow.Visible)
else
setWindowVisible(not MainWindow.Visible)
end
end
FloatingBtn.MouseButton1Click:Connect(onFloatingBtnActivated)
table.insert(Connections,FloatingBtn.InputEnded:Connect(function(input)
if input.UserInputType==Enum.UserInputType.Touch then
task.defer(onFloatingBtnActivated)
end
end))
table.insert(Connections,UserInputService.InputBegan:Connect(function(input,gp)
if IsBindingKey or IsMobileDevice then
return
end
if not gp and input.UserInputType==Enum.UserInputType.Keyboard then
local pressedName=input.KeyCode.Name
local targetMenuKey=(_G.AutoFishConfig and _G.AutoFishConfig.MenuKeybind) or "RightControl"
local targetFishKey=(_G.AutoFishConfig and _G.AutoFishConfig.AutoFishKeybind) or "None"
if pressedName==targetMenuKey then
setWindowVisible(not MainWindow.Visible)
elseif targetFishKey~="" and targetFishKey~="None" and pressedName==targetFishKey then
local nextState=not (_G.AutoFishConfig and _G.AutoFishConfig.Enabled)
if AutoFishToggleAPI then
AutoFishToggleAPI:UpdateState(nextState,true)
elseif _G.AutoFishConfig then
_G.AutoFishConfig.Enabled=nextState
end
notify(
nextState and "Auto Fish [ON]" or "Auto Fish [OFF]",
string.format("Auto Fish %s via keybind [%s].",nextState and "enabled" or "disabled",targetFishKey),
2.5
)
end
end
end))
local TabsRegistry={}
local AllSearchableCards={}
local CurrentSelectedTab=nil
local function createTab(tabName: string,iconId: string)
local resolvedIcon=resolveSvgIconId(iconId~="" and iconId or tabName)
local navBtn=Instance.new("TextButton")
navBtn.Name="Tab_" .. tabName
navBtn.Size=UDim2.new(1,0,0,42)
navBtn.BackgroundColor3=Theme.ActiveTabBg
navBtn.BackgroundTransparency=1
navBtn.BorderSizePixel=0
navBtn.AutoButtonColor=false
navBtn.Text=""
navBtn.Parent=NavListFrame
local nbCorner=Instance.new("UICorner")
nbCorner.CornerRadius=UDim.new(0,8)
nbCorner.Parent=navBtn
local nbStroke=Instance.new("UIStroke")
nbStroke.Color=Theme.ActiveStroke
nbStroke.Thickness=1
nbStroke.Transparency=1
nbStroke.Parent=navBtn
local nbIconCtrl=createCustomSvgIcon(navBtn,resolvedIcon,18,Theme.TextMuted,UDim2.new(0,14,0.5,-9))
local nbTitle=Instance.new("TextLabel")
nbTitle.Size=UDim2.new(1,-48,1,0)
nbTitle.Position=UDim2.new(0,42,0,0)
nbTitle.BackgroundTransparency=1
nbTitle.FontFace=FontMedium
nbTitle.TextSize=15
nbTitle.TextColor3=Theme.SidebarText
nbTitle.TextXAlignment=Enum.TextXAlignment.Left
nbTitle.Text=tabName
nbTitle.Parent=navBtn
local pageContainer=Instance.new("Frame")
pageContainer.Name="Page_" .. tabName
pageContainer.Size=UDim2.new(1,0,1,-58)
pageContainer.Position=UDim2.new(0,0,0,58)
pageContainer.BackgroundTransparency=1
pageContainer.Visible=false
pageContainer.Parent=ContentArea
local scroll=Instance.new("ScrollingFrame")
scroll.Name="ColumnsScroll"
scroll.Size=UDim2.new(1,-44,1,-28)
scroll.Position=UDim2.new(0,22,0,14)
scroll.BackgroundTransparency=1
scroll.BorderSizePixel=0
scroll.ScrollBarThickness=2
scroll.ScrollBarImageColor3=Theme.AccentBlue
scroll.ScrollingDirection=Enum.ScrollingDirection.Y
scroll.CanvasSize=UDim2.new(0,0,0,0)
scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
scroll.Parent=pageContainer
local leftCol=Instance.new("Frame")
leftCol.Name="LeftColumn"
leftCol.Size=UDim2.new(0.5,-8,0,0)
leftCol.Position=UDim2.new(0,0,0,0)
leftCol.BackgroundTransparency=1
leftCol.AutomaticSize=Enum.AutomaticSize.Y
leftCol.Parent=scroll
local leftLayout=Instance.new("UIListLayout")
leftLayout.SortOrder=Enum.SortOrder.LayoutOrder
leftLayout.Padding=UDim.new(0,14)
leftLayout.Parent=leftCol
local rightCol=Instance.new("Frame")
rightCol.Name="RightColumn"
rightCol.Size=UDim2.new(0.5,-8,0,0)
rightCol.Position=UDim2.new(0.5,8,0,0)
rightCol.BackgroundTransparency=1
rightCol.AutomaticSize=Enum.AutomaticSize.Y
rightCol.Parent=scroll
local rightLayout=Instance.new("UIListLayout")
rightLayout.SortOrder=Enum.SortOrder.LayoutOrder
rightLayout.Padding=UDim.new(0,14)
rightLayout.Parent=rightCol
local tabEntry={
Name=tabName,
Icon=resolvedIcon,
NavBtn=navBtn,
NavStroke=nbStroke,
NavIcon=nbIconCtrl,
NavTitle=nbTitle,
Page=pageContainer,
Left=leftCol,
Right=rightCol,
}
function tabEntry:Select()
CurrentSelectedTab=tabEntry
ActiveTabIconCtrl:SetIcon(resolvedIcon)
ActiveTabIconCtrl:SetColor(Theme.AccentBlue)
ActiveTabTitleLabel.Text=tabName
for _,other in ipairs(TabsRegistry) do
local isMe=(other==tabEntry)
other.Page.Visible=isMe
other.NavBtn.BackgroundColor3=Theme.ActiveTabBg
other.NavBtn.BackgroundTransparency=isMe and 0 or 1
other.NavStroke.Transparency=isMe and 0 or 1
other.NavIcon:SetColor(isMe and Theme.TextPrimary or Theme.TextMuted,0.14)
other.NavTitle.TextColor3=isMe and Theme.TextPrimary or Theme.SidebarText
other.NavTitle.FontFace=isMe and FontBold or FontMedium
end
end
navBtn.MouseEnter:Connect(function()
if CurrentSelectedTab~=tabEntry then
TweenService:Create(navBtn,TweenInfo.new(0.12),{
BackgroundColor3=Theme.HoverTabBg,
BackgroundTransparency=0.35,
}):Play()
nbIconCtrl:SetColor(Theme.AccentBlue,0.12)
TweenService:Create(nbTitle,TweenInfo.new(0.12),{ TextColor3=Theme.TextPrimary }):Play()
end
end)
navBtn.MouseLeave:Connect(function()
if CurrentSelectedTab~=tabEntry then
TweenService:Create(navBtn,TweenInfo.new(0.12),{
BackgroundColor3=Theme.ActiveTabBg,
BackgroundTransparency=1,
}):Play()
nbIconCtrl:SetColor(Theme.TextMuted,0.12)
TweenService:Create(nbTitle,TweenInfo.new(0.12),{ TextColor3=Theme.SidebarText }):Play()
end
end)
navBtn.MouseButton1Click:Connect(function()
tabEntry:Select()
end)
table.insert(TabsRegistry,tabEntry)
return tabEntry
end
local function createSectionCard(parentColumn: Frame,cardTitle: string,cardIcon: string,defaultExpanded: boolean?)
local isExpanded=(defaultExpanded~=false)
local resolvedCardIcon=resolveSvgIconId(cardIcon~="" and cardIcon or cardTitle)
local card=Instance.new("Frame")
card.Name="Card_" .. cardTitle
card.Size=UDim2.new(1,0,0,0)
card.AutomaticSize=Enum.AutomaticSize.Y
card.BackgroundColor3=Theme.CardBg
card.BorderSizePixel=0
card.Parent=parentColumn
local cCorner=Instance.new("UICorner")
cCorner.CornerRadius=UDim.new(0,10)
cCorner.Parent=card
local cStroke=Instance.new("UIStroke")
cStroke.Color=Theme.Stroke
cStroke.Thickness=1
cStroke.Parent=card
local headerBtn=Instance.new("TextButton")
headerBtn.Name="Header"
headerBtn.Size=UDim2.new(1,0,0,46)
headerBtn.BackgroundTransparency=1
headerBtn.Text=""
headerBtn.AutoButtonColor=false
headerBtn.Parent=card
local hIconCtrl=createCustomSvgIcon(headerBtn,resolvedCardIcon,18,Theme.AccentBlue,UDim2.new(0,16,0.5,-9))
local hTitle=Instance.new("TextLabel")
hTitle.Name="CardTitle"
hTitle.Size=UDim2.new(1,-96,1,0)
hTitle.Position=UDim2.new(0,42,0,0)
hTitle.BackgroundTransparency=1
hTitle.FontFace=FontBold
hTitle.TextSize=15
hTitle.TextColor3=Theme.TextPrimary
hTitle.TextXAlignment=Enum.TextXAlignment.Left
hTitle.TextTruncate=Enum.TextTruncate.AtEnd
hTitle.Text=cardTitle
hTitle.Parent=headerBtn
local popHolder=Instance.new("Frame")
popHolder.Size=UDim2.new(0,14,0,12)
popHolder.Position=UDim2.new(1,-48,0.5,-6)
popHolder.BackgroundTransparency=1
popHolder.Parent=headerBtn
local popOuter=Instance.new("Frame")
popOuter.Size=UDim2.new(0,11,0,9)
popOuter.Position=UDim2.new(0,0,0,1)
popOuter.BackgroundTransparency=1
popOuter.Parent=popHolder
local poCorner=Instance.new("UICorner")
poCorner.CornerRadius=UDim.new(0,2)
poCorner.Parent=popOuter
local poStroke=Instance.new("UIStroke")
poStroke.Color=Theme.TextMuted
poStroke.Thickness=1.1
poStroke.Parent=popOuter
local popInner=Instance.new("Frame")
popInner.Size=UDim2.new(0,5,0,4)
popInner.Position=UDim2.new(0,7,0,6)
popInner.BackgroundColor3=Theme.CardBg
popInner.Parent=popHolder
local piCorner=Instance.new("UICorner")
piCorner.CornerRadius=UDim.new(0,1)
piCorner.Parent=popInner
local piStroke=Instance.new("UIStroke")
piStroke.Color=Theme.TextMuted
piStroke.Thickness=1.1
piStroke.Parent=popInner
local chevronCtrl=createCustomSvgIcon(headerBtn,"chevron_right",16,Theme.TextMuted,UDim2.new(1,-27,0.5,-8))
chevronCtrl:SetRotation(isExpanded and 90 or 0)
local bodyFrame=Instance.new("Frame")
bodyFrame.Name="Body"
bodyFrame.Size=UDim2.new(1,0,0,0)
bodyFrame.Position=UDim2.new(0,0,0,46)
bodyFrame.AutomaticSize=Enum.AutomaticSize.Y
bodyFrame.BackgroundTransparency=1
bodyFrame.Visible=isExpanded
bodyFrame.Parent=card
local hDivider=Instance.new("Frame")
hDivider.Size=UDim2.new(1,-28,0,1)
hDivider.Position=UDim2.new(0,14,0,0)
hDivider.BackgroundColor3=Theme.Stroke
hDivider.BorderSizePixel=0
hDivider.Parent=bodyFrame
local itemsContainer=Instance.new("Frame")
itemsContainer.Name="Items"
itemsContainer.Size=UDim2.new(1,0,0,0)
itemsContainer.AutomaticSize=Enum.AutomaticSize.Y
itemsContainer.BackgroundTransparency=1
itemsContainer.Parent=bodyFrame
local itemsPadding=Instance.new("UIPadding")
itemsPadding.PaddingTop=UDim.new(0,10)
itemsPadding.PaddingBottom=UDim.new(0,14)
itemsPadding.PaddingLeft=UDim.new(0,16)
itemsPadding.PaddingRight=UDim.new(0,16)
itemsPadding.Parent=itemsContainer
local itemsLayout=Instance.new("UIListLayout")
itemsLayout.SortOrder=Enum.SortOrder.LayoutOrder
itemsLayout.Padding=UDim.new(0,10)
itemsLayout.Parent=itemsContainer
headerBtn.MouseEnter:Connect(function()
hIconCtrl:SetColor(Theme.TextPrimary,0.12)
chevronCtrl:SetColor(Theme.TextPrimary,0.12)
end)
headerBtn.MouseLeave:Connect(function()
hIconCtrl:SetColor(Theme.AccentBlue,0.12)
chevronCtrl:SetColor(Theme.TextMuted,0.12)
end)
headerBtn.MouseButton1Click:Connect(function()
isExpanded=not isExpanded
bodyFrame.Visible=isExpanded
chevronCtrl:SetRotation(isExpanded and 90 or 0,0.15)
end)
local searchKeywords={ string.lower(cardTitle) }
table.insert(AllSearchableCards,{
Card=card,
Keywords=searchKeywords,
})
local cardAPI={}
function cardAPI:AddToggle(labelText: string,defaultVal: boolean,callback: (boolean) -> ())
table.insert(searchKeywords,string.lower(labelText))
local state=(defaultVal==true)
local row=Instance.new("Frame")
row.Size=UDim2.new(1,0,0,28)
row.BackgroundTransparency=1
row.Parent=itemsContainer
local lbl=Instance.new("TextLabel")
lbl.Size=UDim2.new(1,-54,1,0)
lbl.BackgroundTransparency=1
lbl.FontFace=FontMedium
lbl.TextSize=14
lbl.TextColor3=Theme.TextSecondary
lbl.TextXAlignment=Enum.TextXAlignment.Left
lbl.TextTruncate=Enum.TextTruncate.AtEnd
lbl.Text=labelText
lbl.Parent=row
local switchBtn=Instance.new("TextButton")
switchBtn.Size=UDim2.new(0,42,0,22)
switchBtn.Position=UDim2.new(1,-42,0.5,-11)
switchBtn.BackgroundColor3=state and Theme.AccentBlue or Theme.ToggleOffBg
switchBtn.BorderSizePixel=0
switchBtn.Text=""
switchBtn.AutoButtonColor=false
switchBtn.Parent=row
local swCorner=Instance.new("UICorner")
swCorner.CornerRadius=UDim.new(1,0)
swCorner.Parent=switchBtn
local knob=Instance.new("Frame")
knob.Size=UDim2.new(0,16,0,16)
knob.Position=state and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
knob.BackgroundColor3=state and Theme.ToggleOnKnob or Theme.ToggleOffKnob
knob.BorderSizePixel=0
knob.Parent=switchBtn
local knCorner=Instance.new("UICorner")
knCorner.CornerRadius=UDim.new(1,0)
knCorner.Parent=knob
local toggleObj={}
function toggleObj:UpdateState(newVal: boolean,fireCb: boolean?)
state=(newVal==true)
TweenService:Create(switchBtn,TweenInfo.new(0.16),{
BackgroundColor3=state and Theme.AccentBlue or Theme.ToggleOffBg,
}):Play()
TweenService:Create(knob,TweenInfo.new(0.16),{
Position=state and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8),
BackgroundColor3=state and Theme.ToggleOnKnob or Theme.ToggleOffKnob,
}):Play()
if fireCb and callback then
task.spawn(callback,state)
end
end
switchBtn.MouseButton1Click:Connect(function()
toggleObj:UpdateState(not state,true)
end)
return toggleObj
end
function cardAPI:AddSlider(
labelText: string,
minVal: number,
maxVal: number,
defaultVal: number,
step: number?,
suffix: string?,
callback: ((number) -> ())?
)
table.insert(searchKeywords,string.lower(labelText))
local stepVal=step or 1
local unitSuffix=suffix or ""
local curVal=math.clamp(tonumber(defaultVal) or minVal,minVal,maxVal)
local function formatVal(v: number): string
if stepVal < 1 then
return string.format("%.1f%s",v,unitSuffix)
end
return string.format("%d%s",math.floor(v + 0.5),unitSuffix)
end
local box=Instance.new("Frame")
box.Name="Slider_" .. labelText
box.Size=UDim2.new(1,0,0,42)
box.BackgroundTransparency=1
box.Parent=itemsContainer
local topRow=Instance.new("Frame")
topRow.Size=UDim2.new(1,0,0,20)
topRow.BackgroundTransparency=1
topRow.Parent=box
local lbl=Instance.new("TextLabel")
lbl.Size=UDim2.new(1,-68,1,0)
lbl.BackgroundTransparency=1
lbl.FontFace=FontMedium
lbl.TextSize=14
lbl.TextColor3=Theme.TextSecondary
lbl.TextXAlignment=Enum.TextXAlignment.Left
lbl.TextTruncate=Enum.TextTruncate.AtEnd
lbl.Text=labelText
lbl.Parent=topRow
local valLbl=Instance.new("TextLabel")
valLbl.Name="ValueLabel"
valLbl.Size=UDim2.new(0,64,1,0)
valLbl.Position=UDim2.new(1,-64,0,0)
valLbl.BackgroundTransparency=1
valLbl.FontFace=FontBold
valLbl.TextSize=13
valLbl.TextColor3=Theme.AccentBlue
valLbl.TextXAlignment=Enum.TextXAlignment.Right
valLbl.Text=formatVal(curVal)
valLbl.Parent=topRow
local trackBtn=Instance.new("TextButton")
trackBtn.Name="Track_" .. labelText
trackBtn.Size=UDim2.new(1,0,0,14)
trackBtn.Position=UDim2.new(0,0,0,24)
trackBtn.BackgroundTransparency=1
trackBtn.Text=""
trackBtn.AutoButtonColor=false
trackBtn.Parent=box
local trackBg=Instance.new("Frame")
trackBg.Size=UDim2.new(1,0,0,6)
trackBg.Position=UDim2.new(0,0,0.5,-3)
trackBg.BackgroundColor3=Theme.ControlBg
trackBg.BorderSizePixel=0
trackBg.Parent=trackBtn
local tbC=Instance.new("UICorner")
tbC.CornerRadius=UDim.new(1,0)
tbC.Parent=trackBg
local tbS=Instance.new("UIStroke")
tbS.Color=Theme.Stroke
tbS.Thickness=1
tbS.Parent=trackBg
local initAlpha=math.clamp((curVal - minVal) / math.max(0.0001,maxVal - minVal),0,1)
local fill=Instance.new("Frame")
fill.Size=UDim2.new(initAlpha,0,1,0)
fill.BackgroundColor3=Theme.AccentBlue
fill.BorderSizePixel=0
fill.Parent=trackBg
local flC=Instance.new("UICorner")
flC.CornerRadius=UDim.new(1,0)
flC.Parent=fill
local thumb=Instance.new("Frame")
thumb.Size=UDim2.new(0,12,0,12)
thumb.AnchorPoint=Vector2.new(0.5,0.5)
thumb.Position=UDim2.new(initAlpha,0,0.5,0)
thumb.BackgroundColor3=Theme.SliderThumb or Theme.TextPrimary
thumb.BorderSizePixel=0
thumb.Parent=trackBg
local thC=Instance.new("UICorner")
thC.CornerRadius=UDim.new(1,0)
thC.Parent=thumb
local sObj={}
function sObj:SetValue(newVal: number,fireCb: boolean?)
local snapped=minVal + math.floor(((newVal - minVal) / stepVal) + 0.5) * stepVal
if stepVal < 1 then
snapped=tonumber(string.format("%.2f",snapped)) or snapped
end
curVal=math.clamp(snapped,minVal,maxVal)
local alpha=math.clamp((curVal - minVal) / math.max(0.0001,maxVal - minVal),0,1)
fill.Size=UDim2.new(alpha,0,1,0)
thumb.Position=UDim2.new(alpha,0,0.5,0)
valLbl.Text=formatVal(curVal)
if fireCb and callback then
task.spawn(callback,curVal)
end
end
function sObj:GetValue(): number
return curVal
end
local dragging=false
local function updateFromX(screenX: number)
local absPos=trackBg.AbsolutePosition.X
local absSize=math.max(1,trackBg.AbsoluteSize.X)
local alpha=math.clamp((screenX - absPos) / absSize,0,1)
local raw=minVal + alpha * (maxVal - minVal)
sObj:SetValue(raw,true)
end
trackBtn.InputBegan:Connect(function(input)
if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
dragging=true
updateFromX(input.Position.X)
end
end)
table.insert(Connections,UserInputService.InputChanged:Connect(function(input)
if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
updateFromX(input.Position.X)
end
end))
table.insert(Connections,UserInputService.InputEnded:Connect(function(input)
if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
dragging=false
end
end))
return sObj
end
function cardAPI:AddMultiDropdown(labelText: string,options: { string },defaultSelectedMap: { [string]: boolean },callback: ({ [string]: boolean }) -> ())
table.insert(searchKeywords,string.lower(labelText))
local selected={}
for _,opt in ipairs(options) do
selected[opt]=(defaultSelectedMap[opt]==true)
end
local isOpen=false
local wrapper=Instance.new("Frame")
wrapper.Size=UDim2.new(1,0,0,32)
wrapper.AutomaticSize=Enum.AutomaticSize.Y
wrapper.BackgroundTransparency=1
wrapper.Parent=itemsContainer
local topRow=Instance.new("Frame")
topRow.Size=UDim2.new(1,0,0,32)
topRow.BackgroundTransparency=1
topRow.Parent=wrapper
local lbl=Instance.new("TextLabel")
lbl.Size=UDim2.new(0.42,-6,1,0)
lbl.BackgroundTransparency=1
lbl.FontFace=FontMedium
lbl.TextSize=14
lbl.TextColor3=Theme.TextSecondary
lbl.TextXAlignment=Enum.TextXAlignment.Left
lbl.TextTruncate=Enum.TextTruncate.AtEnd
lbl.Text=labelText
lbl.Parent=topRow
local dropBtn=Instance.new("TextButton")
dropBtn.Size=UDim2.new(0.58,0,0,30)
dropBtn.Position=UDim2.new(0.42,0,0.5,-15)
dropBtn.BackgroundColor3=Theme.ControlBg
dropBtn.BorderSizePixel=0
dropBtn.Text=""
dropBtn.AutoButtonColor=false
dropBtn.Parent=topRow
local dbCorner=Instance.new("UICorner")
dbCorner.CornerRadius=UDim.new(0,6)
dbCorner.Parent=dropBtn
local dbStroke=Instance.new("UIStroke")
dbStroke.Color=Theme.Stroke
dbStroke.Thickness=1
dbStroke.Parent=dropBtn
local sumText=Instance.new("TextLabel")
sumText.Size=UDim2.new(1,-28,1,0)
sumText.Position=UDim2.new(0,10,0,0)
sumText.BackgroundTransparency=1
sumText.FontFace=FontMedium
sumText.TextSize=13
sumText.TextColor3=Theme.TextPrimary
sumText.TextXAlignment=Enum.TextXAlignment.Left
sumText.TextTruncate=Enum.TextTruncate.AtEnd
sumText.Parent=dropBtn
local arrowCtrl=createCustomSvgIcon(dropBtn,"chevron_right",14,Theme.TextMuted,UDim2.new(1,-21,0.5,-7))
arrowCtrl:SetRotation(90)
local function refreshSummary()
local activeList={}
for _,opt in ipairs(options) do
if selected[opt] then
table.insert(activeList,opt)
end
end
if #activeList==0 then
sumText.Text="None"
elseif #activeList<=2 then
sumText.Text=table.concat(activeList,", ")
else
sumText.Text=string.format("%s, %s +%d",activeList[1],activeList[2],#activeList - 2)
end
end
refreshSummary()
local listFrame=Instance.new("Frame")
listFrame.Size=UDim2.new(1,0,0,0)
listFrame.Position=UDim2.new(0,0,0,36)
listFrame.AutomaticSize=Enum.AutomaticSize.Y
listFrame.BackgroundColor3=Theme.ControlBg
listFrame.BorderSizePixel=0
listFrame.Visible=false
listFrame.Parent=wrapper
local lfCorner=Instance.new("UICorner")
lfCorner.CornerRadius=UDim.new(0,6)
lfCorner.Parent=listFrame
local lfStroke=Instance.new("UIStroke")
lfStroke.Color=Theme.Stroke
lfStroke.Thickness=1
lfStroke.Parent=listFrame
local lfPadding=Instance.new("UIPadding")
lfPadding.PaddingTop=UDim.new(0,6)
lfPadding.PaddingBottom=UDim.new(0,6)
lfPadding.PaddingLeft=UDim.new(0,6)
lfPadding.PaddingRight=UDim.new(0,6)
lfPadding.Parent=listFrame
local lfLayout=Instance.new("UIListLayout")
lfLayout.SortOrder=Enum.SortOrder.LayoutOrder
lfLayout.Padding=UDim.new(0,4)
lfLayout.Parent=listFrame
local filterBar=Instance.new("Frame")
filterBar.LayoutOrder=1
filterBar.Size=UDim2.new(1,0,0,26)
filterBar.BackgroundTransparency=1
filterBar.Visible=#options > 6
filterBar.Parent=listFrame
local filterBox=Instance.new("TextBox")
filterBox.Size=UDim2.new(1,-86,1,0)
filterBox.BackgroundColor3=Theme.SidebarBg
filterBox.BorderSizePixel=0
filterBox.FontFace=FontMedium
filterBox.TextSize=12
filterBox.TextColor3=Theme.TextPrimary
filterBox.PlaceholderText="Search..."
filterBox.PlaceholderColor3=Theme.TextMuted
filterBox.TextXAlignment=Enum.TextXAlignment.Left
filterBox.ClearTextOnFocus=false
filterBox.Text=""
filterBox.Parent=filterBar
local fbC=Instance.new("UICorner")
fbC.CornerRadius=UDim.new(0,5)
fbC.Parent=filterBox
local fbP=Instance.new("UIPadding")
fbP.PaddingLeft=UDim.new(0,8)
fbP.PaddingRight=UDim.new(0,6)
fbP.Parent=filterBox
local btnAll=Instance.new("TextButton")
btnAll.Size=UDim2.new(0,38,1,0)
btnAll.Position=UDim2.new(1,-80,0,0)
btnAll.BackgroundColor3=Theme.ActiveTabBg
btnAll.BorderSizePixel=0
btnAll.FontFace=FontBold
btnAll.TextSize=11
btnAll.TextColor3=Theme.AccentBlue
btnAll.Text="All"
btnAll.Parent=filterBar
local baC=Instance.new("UICorner")
baC.CornerRadius=UDim.new(0,5)
baC.Parent=btnAll
local btnClr=Instance.new("TextButton")
btnClr.Size=UDim2.new(0,38,1,0)
btnClr.Position=UDim2.new(1,-38,0,0)
btnClr.BackgroundColor3=Theme.SidebarBg
btnClr.BorderSizePixel=0
btnClr.FontFace=FontBold
btnClr.TextSize=11
btnClr.TextColor3=Theme.TextSecondary
btnClr.Text="Clear"
btnClr.Parent=filterBar
local bcC=Instance.new("UICorner")
bcC.CornerRadius=UDim.new(0,5)
bcC.Parent=btnClr
local optScroll=Instance.new("ScrollingFrame")
optScroll.LayoutOrder=2
optScroll.Size=UDim2.new(1,0,0,math.min(#options * 29,175))
optScroll.BackgroundTransparency=1
optScroll.BorderSizePixel=0
optScroll.ScrollBarThickness=3
optScroll.ScrollBarImageColor3=Theme.AccentBlue
optScroll.CanvasSize=UDim2.new(0,0,0,0)
optScroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
optScroll.Parent=listFrame
local osLayout=Instance.new("UIListLayout")
osLayout.SortOrder=Enum.SortOrder.LayoutOrder
osLayout.Padding=UDim.new(0,3)
osLayout.Parent=optScroll
local optUIs={}
local function applyFilter()
local q=string.lower(string.gsub(filterBox.Text or "","^%s*(.-)%s*$","%1"))
local visCount=0
for _,opt in ipairs(options) do
local ui=optUIs[opt]
if ui then
local vis=(q=="") or (string.find(string.lower(opt),q,1,true)~=nil)
ui.btn.Visible=vis
if vis then
visCount += 1
end
end
end
optScroll.Size=UDim2.new(1,0,0,math.clamp(visCount * 29,29,175))
end
local function rebuildMultiOptions(newOpts: { string })
options=newOpts
for _,ch in ipairs(optScroll:GetChildren()) do
if ch:IsA("TextButton") then
ch:Destroy()
end
end
table.clear(optUIs)
filterBar.Visible=#options > 6
for idx,opt in ipairs(options) do
local optBtn=Instance.new("TextButton")
optBtn.LayoutOrder=idx
optBtn.Size=UDim2.new(1,-4,0,26)
optBtn.BackgroundColor3=Theme.ActiveTabBg
optBtn.BackgroundTransparency=selected[opt] and 0.2 or 1
optBtn.BorderSizePixel=0
optBtn.AutoButtonColor=false
optBtn.Text=""
optBtn.Parent=optScroll
local obCorner=Instance.new("UICorner")
obCorner.CornerRadius=UDim.new(0,5)
obCorner.Parent=optBtn
local obText=Instance.new("TextLabel")
obText.Size=UDim2.new(1,-22,1,0)
obText.Position=UDim2.new(0,8,0,0)
obText.BackgroundTransparency=1
obText.FontFace=FontMedium
obText.TextSize=11
obText.TextColor3=selected[opt] and Theme.AccentBlue or Theme.TextSecondary
obText.TextXAlignment=Enum.TextXAlignment.Left
obText.TextTruncate=Enum.TextTruncate.AtEnd
obText.Text=opt
obText.Parent=optBtn
local checkDot=Instance.new("Frame")
checkDot.Size=UDim2.new(0,7,0,7)
checkDot.Position=UDim2.new(1,-16,0.5,-3)
checkDot.BackgroundColor3=Theme.AccentBlue
checkDot.BorderSizePixel=0
checkDot.Visible=selected[opt]==true
checkDot.Parent=optBtn
local cdCorner=Instance.new("UICorner")
cdCorner.CornerRadius=UDim.new(1,0)
cdCorner.Parent=checkDot
optUIs[opt]={ btn=optBtn,text=obText,dot=checkDot }
optBtn.MouseButton1Click:Connect(function()
selected[opt]=not selected[opt]
optBtn.BackgroundTransparency=selected[opt] and 0.2 or 1
obText.TextColor3=selected[opt] and Theme.AccentBlue or Theme.TextSecondary
checkDot.Visible=selected[opt]==true
refreshSummary()
if callback then
callback(selected)
end
end)
end
applyFilter()
refreshSummary()
end
rebuildMultiOptions(options)
filterBox:GetPropertyChangedSignal("Text"):Connect(applyFilter)
btnAll.MouseButton1Click:Connect(function()
for _,opt in ipairs(options) do
local ui=optUIs[opt]
if ui and ui.btn.Visible then
selected[opt]=true
ui.btn.BackgroundTransparency=0.2
ui.text.TextColor3=Theme.AccentBlue
ui.dot.Visible=true
end
end
refreshSummary()
if callback then
callback(selected)
end
end)
btnClr.MouseButton1Click:Connect(function()
for _,opt in ipairs(options) do
selected[opt]=false
local ui=optUIs[opt]
if ui then
ui.btn.BackgroundTransparency=1
ui.text.TextColor3=Theme.TextSecondary
ui.dot.Visible=false
end
end
refreshSummary()
if callback then
callback(selected)
end
end)
dropBtn.MouseButton1Click:Connect(function()
isOpen=not isOpen
if isOpen then
optScroll.CanvasPosition=Vector2.new(0,0)
end
listFrame.Visible=isOpen
arrowCtrl:SetRotation(isOpen and -90 or 90,0.14)
end)
local multiDropObj={}
function multiDropObj:UpdateSelection(newMap: { [string]: boolean })
for _,opt in ipairs(options) do
local isSel=(newMap and newMap[opt]==true) or false
selected[opt]=isSel
local ui=optUIs[opt]
if ui then
ui.btn.BackgroundTransparency=isSel and 0.2 or 1
ui.text.TextColor3=isSel and Theme.AccentBlue or Theme.TextSecondary
ui.dot.Visible=isSel
end
end
refreshSummary()
end
function multiDropObj:SetOptions(newOpts: { string },newMap: { [string]: boolean }?)
table.clear(selected)
if newMap then
for k,v in pairs(newMap) do
if v then
selected[k]=true
end
end
end
rebuildMultiOptions(newOpts)
end
function multiDropObj:GetSelection(): { [string]: boolean }
return selected
end
return multiDropObj
end
function cardAPI:AddSingleDropdown(labelText: string,options: { string },defaultSelected: string,callback: (string) -> ())
table.insert(searchKeywords,string.lower(labelText))
local currentVal=defaultSelected or (options[1] or "default")
local isOpen=false
local wrapper=Instance.new("Frame")
wrapper.Size=UDim2.new(1,0,0,32)
wrapper.AutomaticSize=Enum.AutomaticSize.Y
wrapper.BackgroundTransparency=1
wrapper.Parent=itemsContainer
local topRow=Instance.new("Frame")
topRow.Size=UDim2.new(1,0,0,32)
topRow.BackgroundTransparency=1
topRow.Parent=wrapper
local lbl=Instance.new("TextLabel")
lbl.Size=UDim2.new(0.42,-6,1,0)
lbl.BackgroundTransparency=1
lbl.FontFace=FontMedium
lbl.TextSize=14
lbl.TextColor3=Theme.TextSecondary
lbl.TextXAlignment=Enum.TextXAlignment.Left
lbl.TextTruncate=Enum.TextTruncate.AtEnd
lbl.Text=labelText
lbl.Parent=topRow
local dropBtn=Instance.new("TextButton")
dropBtn.Size=UDim2.new(0.58,0,0,30)
dropBtn.Position=UDim2.new(0.42,0,0.5,-15)
dropBtn.BackgroundColor3=Theme.ControlBg
dropBtn.BorderSizePixel=0
dropBtn.Text=""
dropBtn.AutoButtonColor=false
dropBtn.Parent=topRow
local dbCorner=Instance.new("UICorner")
dbCorner.CornerRadius=UDim.new(0,6)
dbCorner.Parent=dropBtn
local dbStroke=Instance.new("UIStroke")
dbStroke.Color=Theme.Stroke
dbStroke.Thickness=1
dbStroke.Parent=dropBtn
local sumText=Instance.new("TextLabel")
sumText.Size=UDim2.new(1,-24,1,0)
sumText.Position=UDim2.new(0,8,0,0)
sumText.BackgroundTransparency=1
sumText.FontFace=FontMedium
sumText.TextSize=11
sumText.TextColor3=Theme.TextPrimary
sumText.TextXAlignment=Enum.TextXAlignment.Left
sumText.TextTruncate=Enum.TextTruncate.AtEnd
sumText.Text=currentVal
sumText.Parent=dropBtn
local arrowCtrl=createCustomSvgIcon(dropBtn,"chevron_right",14,Theme.TextMuted,UDim2.new(1,-21,0.5,-7))
arrowCtrl:SetRotation(90)
local listFrame=Instance.new("Frame")
listFrame.Size=UDim2.new(1,0,0,0)
listFrame.Position=UDim2.new(0,0,0,36)
listFrame.AutomaticSize=Enum.AutomaticSize.Y
listFrame.BackgroundColor3=Theme.ControlBg
listFrame.BorderSizePixel=0
listFrame.Visible=false
listFrame.Parent=wrapper
local lfCorner=Instance.new("UICorner")
lfCorner.CornerRadius=UDim.new(0,6)
lfCorner.Parent=listFrame
local lfStroke=Instance.new("UIStroke")
lfStroke.Color=Theme.Stroke
lfStroke.Thickness=1
lfStroke.Parent=listFrame
local lfPadding=Instance.new("UIPadding")
lfPadding.PaddingTop=UDim.new(0,5)
lfPadding.PaddingBottom=UDim.new(0,5)
lfPadding.PaddingLeft=UDim.new(0,6)
lfPadding.PaddingRight=UDim.new(0,6)
lfPadding.Parent=listFrame
local lfLayout=Instance.new("UIListLayout")
lfLayout.SortOrder=Enum.SortOrder.LayoutOrder
lfLayout.Padding=UDim.new(0,3)
lfLayout.Parent=listFrame
local function rebuildList(opts: { string },selVal: string?)
for _,ch in ipairs(listFrame:GetChildren()) do
if ch:IsA("TextButton") then
ch:Destroy()
end
end
if selVal and selVal~="" then
currentVal=selVal
elseif #opts > 0 then
local found=false
for _,o in ipairs(opts) do
if o==currentVal then
found=true
break
end
end
if not found then
currentVal=opts[1]
end
end
sumText.Text=currentVal
for _,opt in ipairs(opts) do
local isMe=(opt==currentVal)
local optBtn=Instance.new("TextButton")
optBtn.Size=UDim2.new(1,0,0,26)
optBtn.BackgroundColor3=Theme.ActiveTabBg
optBtn.BackgroundTransparency=isMe and 0.2 or 1
optBtn.BorderSizePixel=0
optBtn.AutoButtonColor=false
optBtn.Text=""
optBtn.Parent=listFrame
local obCorner=Instance.new("UICorner")
obCorner.CornerRadius=UDim.new(0,5)
obCorner.Parent=optBtn
local obText=Instance.new("TextLabel")
obText.Size=UDim2.new(1,-28,1,0)
obText.Position=UDim2.new(0,10,0,0)
obText.BackgroundTransparency=1
obText.FontFace=FontMedium
obText.TextSize=13
obText.TextColor3=isMe and Theme.AccentBlue or Theme.TextSecondary
obText.TextXAlignment=Enum.TextXAlignment.Left
obText.TextTruncate=Enum.TextTruncate.AtEnd
obText.Text=opt
obText.Parent=optBtn
local checkDot=Instance.new("Frame")
checkDot.Size=UDim2.new(0,7,0,7)
checkDot.Position=UDim2.new(1,-16,0.5,-3)
checkDot.BackgroundColor3=Theme.AccentBlue
checkDot.BorderSizePixel=0
checkDot.Visible=isMe
checkDot.Parent=optBtn
local cdCorner=Instance.new("UICorner")
cdCorner.CornerRadius=UDim.new(1,0)
cdCorner.Parent=checkDot
optBtn.MouseButton1Click:Connect(function()
currentVal=opt
sumText.Text=currentVal
isOpen=false
listFrame.Visible=false
arrowCtrl:SetRotation(90,0.14)
rebuildList(opts,currentVal)
if callback then
callback(currentVal)
end
end)
end
end
rebuildList(options,currentVal)
dropBtn.MouseButton1Click:Connect(function()
isOpen=not isOpen
listFrame.Visible=isOpen
arrowCtrl:SetRotation(isOpen and -90 or 90,0.14)
end)
local singleDropObj={}
function singleDropObj:SetOptions(newOptions: { string },newSelected: string?)
options=newOptions
rebuildList(options,newSelected)
end
function singleDropObj:GetSelected(): string
return currentVal
end
return singleDropObj
end
function cardAPI:AddTextBox(labelText: string,placeholderText: string,defaultText: string,callback: ((string) -> ())?)
table.insert(searchKeywords,string.lower(labelText))
local row=Instance.new("Frame")
row.Size=UDim2.new(1,0,0,32)
row.BackgroundTransparency=1
row.Parent=itemsContainer
local lbl=Instance.new("TextLabel")
lbl.Size=UDim2.new(0.42,-6,1,0)
lbl.BackgroundTransparency=1
lbl.FontFace=FontMedium
lbl.TextSize=14
lbl.TextColor3=Theme.TextSecondary
lbl.TextXAlignment=Enum.TextXAlignment.Left
lbl.TextTruncate=Enum.TextTruncate.AtEnd
lbl.Text=labelText
lbl.Parent=row
local boxBg=Instance.new("Frame")
boxBg.Size=UDim2.new(0.58,0,0,30)
boxBg.Position=UDim2.new(0.42,0,0.5,-15)
boxBg.BackgroundColor3=Theme.ControlBg
boxBg.BorderSizePixel=0
boxBg.Parent=row
local bbCorner=Instance.new("UICorner")
bbCorner.CornerRadius=UDim.new(0,6)
bbCorner.Parent=boxBg
local bbStroke=Instance.new("UIStroke")
bbStroke.Color=Theme.Stroke
bbStroke.Thickness=1
bbStroke.Parent=boxBg
local inputBox=Instance.new("TextBox")
inputBox.Size=UDim2.new(1,-20,1,0)
inputBox.Position=UDim2.new(0,10,0,0)
inputBox.BackgroundTransparency=1
inputBox.FontFace=FontMedium
inputBox.TextSize=13
inputBox.TextColor3=Theme.TextPrimary
inputBox.PlaceholderText=placeholderText
inputBox.PlaceholderColor3=Theme.TextMuted
inputBox.TextXAlignment=Enum.TextXAlignment.Left
inputBox.ClearTextOnFocus=false
inputBox.Text=defaultText or ""
inputBox.Parent=boxBg
inputBox.Focused:Connect(function()
bbStroke.Color=Theme.AccentBlue
end)
inputBox.FocusLost:Connect(function()
bbStroke.Color=Theme.Stroke
if callback then
callback(inputBox.Text)
end
end)
local tbObj={}
function tbObj:GetText(): string
return inputBox.Text
end
function tbObj:SetText(txt: string)
inputBox.Text=txt
end
return tbObj
end
function cardAPI:AddKeybind(labelText: string,defaultKeyName: string,callback: (string) -> ())
table.insert(searchKeywords,string.lower(labelText))
local currentKey=defaultKeyName or "RightControl"
local row=Instance.new("Frame")
row.Size=UDim2.new(1,0,0,32)
row.BackgroundTransparency=1
row.Parent=itemsContainer
local lbl=Instance.new("TextLabel")
lbl.Size=UDim2.new(0.52,0,1,0)
lbl.BackgroundTransparency=1
lbl.FontFace=FontMedium
lbl.TextSize=14
lbl.TextColor3=Theme.TextSecondary
lbl.TextXAlignment=Enum.TextXAlignment.Left
lbl.TextTruncate=Enum.TextTruncate.AtEnd
lbl.Text=labelText
lbl.Parent=row
local keyBtn=Instance.new("TextButton")
keyBtn.Size=UDim2.new(0.48,0,0,30)
keyBtn.Position=UDim2.new(0.52,0,0.5,-15)
keyBtn.BackgroundColor3=Theme.ControlBg
keyBtn.BorderSizePixel=0
keyBtn.FontFace=FontBold
keyBtn.TextSize=13
keyBtn.TextColor3=Theme.AccentBlue
keyBtn.Text="[" .. currentKey .. "]"
keyBtn.AutoButtonColor=false
keyBtn.Parent=row
local kbCorner=Instance.new("UICorner")
kbCorner.CornerRadius=UDim.new(0,6)
kbCorner.Parent=keyBtn
local kbStroke=Instance.new("UIStroke")
kbStroke.Color=Theme.Stroke
kbStroke.Thickness=1
kbStroke.Parent=keyBtn
keyBtn.MouseButton1Click:Connect(function()
if IsBindingKey then
return
end
IsBindingKey=true
keyBtn.Text="[Press Key...]"
keyBtn.TextColor3=Theme.TextPrimary
kbStroke.Color=Theme.AccentBlue
local bindConn
bindConn=UserInputService.InputBegan:Connect(function(input)
if input.UserInputType==Enum.UserInputType.Keyboard and input.KeyCode~=Enum.KeyCode.Unknown then
bindConn:Disconnect()
if input.KeyCode==Enum.KeyCode.Backspace or input.KeyCode==Enum.KeyCode.Delete then
currentKey="None"
elseif input.KeyCode~=Enum.KeyCode.Escape then
currentKey=input.KeyCode.Name
end
keyBtn.Text="[" .. currentKey .. "]"
keyBtn.TextColor3=Theme.AccentBlue
kbStroke.Color=Theme.Stroke
task.delay(0.15,function()
IsBindingKey=false
end)
if callback then
callback(currentKey)
end
end
end)
end)
local kbObj={}
function kbObj:SetKey(newKey: string)
currentKey=newKey
keyBtn.Text="[" .. currentKey .. "]"
end
return kbObj
end
function cardAPI:AddButton(btnText: string,callback: () -> ())
table.insert(searchKeywords,string.lower(btnText))
local btn=Instance.new("TextButton")
btn.Size=UDim2.new(1,0,0,34)
btn.BackgroundColor3=Theme.ActiveTabBg
btn.BorderSizePixel=0
btn.FontFace=FontBold
btn.TextSize=13
btn.TextColor3=Theme.TextPrimary
btn.TextTruncate=Enum.TextTruncate.AtEnd
btn.Text=btnText
btn.AutoButtonColor=false
btn.Parent=itemsContainer
local bCorner=Instance.new("UICorner")
bCorner.CornerRadius=UDim.new(0,7)
bCorner.Parent=btn
local bStroke=Instance.new("UIStroke")
bStroke.Color=Theme.ActiveStroke
bStroke.Thickness=1
bStroke.Parent=btn
btn.MouseEnter:Connect(function()
TweenService:Create(btn,TweenInfo.new(0.12),{ BackgroundColor3=Color3.fromRGB(34,54,88) }):Play()
end)
btn.MouseLeave:Connect(function()
TweenService:Create(btn,TweenInfo.new(0.12),{ BackgroundColor3=Theme.ActiveTabBg }):Play()
end)
btn.MouseButton1Click:Connect(function()
if callback then
callback()
end
end)
end
function cardAPI:AddButtonRow(leftText: string,leftCb: () -> (),rightText: string,rightCb: () -> ())
table.insert(searchKeywords,string.lower(leftText))
table.insert(searchKeywords,string.lower(rightText))
local row=Instance.new("Frame")
row.Size=UDim2.new(1,0,0,32)
row.BackgroundTransparency=1
row.Parent=itemsContainer
local function makeHalfBtn(txt: string,posScale: number,posOff: number,cb: () -> ())
local btn=Instance.new("TextButton")
btn.Size=UDim2.new(0.5,-4,1,0)
btn.Position=UDim2.new(posScale,posOff,0,0)
btn.BackgroundColor3=Theme.ActiveTabBg
btn.BorderSizePixel=0
btn.FontFace=FontBold
btn.TextSize=13
btn.TextColor3=Theme.TextPrimary
btn.TextTruncate=Enum.TextTruncate.AtEnd
btn.Text=txt
btn.AutoButtonColor=false
btn.Parent=row
local bCorner=Instance.new("UICorner")
bCorner.CornerRadius=UDim.new(0,7)
bCorner.Parent=btn
local bStroke=Instance.new("UIStroke")
bStroke.Color=Theme.ActiveStroke
bStroke.Thickness=1
bStroke.Parent=btn
btn.MouseEnter:Connect(function()
TweenService:Create(btn,TweenInfo.new(0.12),{ BackgroundColor3=Color3.fromRGB(34,54,88) }):Play()
end)
btn.MouseLeave:Connect(function()
TweenService:Create(btn,TweenInfo.new(0.12),{ BackgroundColor3=Theme.ActiveTabBg }):Play()
end)
btn.MouseButton1Click:Connect(function()
if cb then
cb()
end
end)
end
makeHalfBtn(leftText,0,0,leftCb)
makeHalfBtn(rightText,0.5,4,rightCb)
end
function cardAPI:AddInfoParagraph(headerText: string,bodyText: string)
table.insert(searchKeywords,string.lower(headerText))
local box=Instance.new("Frame")
box.Size=UDim2.new(1,0,0,0)
box.AutomaticSize=Enum.AutomaticSize.Y
box.BackgroundColor3=Theme.ControlBg
box.BorderSizePixel=0
box.Parent=itemsContainer
local bxCorner=Instance.new("UICorner")
bxCorner.CornerRadius=UDim.new(0,7)
bxCorner.Parent=box
local bxStroke=Instance.new("UIStroke")
bxStroke.Color=Theme.Stroke
bxStroke.Thickness=1
bxStroke.Parent=box
local pad=Instance.new("UIPadding")
pad.PaddingTop=UDim.new(0,10)
pad.PaddingBottom=UDim.new(0,12)
pad.PaddingLeft=UDim.new(0,12)
pad.PaddingRight=UDim.new(0,12)
pad.Parent=box
local lay=Instance.new("UIListLayout")
lay.SortOrder=Enum.SortOrder.LayoutOrder
lay.Padding=UDim.new(0,6)
lay.Parent=box
local hLbl=Instance.new("TextLabel")
hLbl.LayoutOrder=1
hLbl.Size=UDim2.new(1,0,0,18)
hLbl.BackgroundTransparency=1
hLbl.FontFace=FontBold
hLbl.TextSize=14
hLbl.TextColor3=Theme.AccentBlue
hLbl.TextXAlignment=Enum.TextXAlignment.Left
hLbl.TextTruncate=Enum.TextTruncate.AtEnd
hLbl.TextWrapped=false
hLbl.Text=headerText
hLbl.Parent=box
local bLbl=Instance.new("TextLabel")
bLbl.LayoutOrder=2
bLbl.Size=UDim2.new(1,0,0,0)
bLbl.AutomaticSize=Enum.AutomaticSize.Y
bLbl.BackgroundTransparency=1
bLbl.FontFace=FontMedium
bLbl.TextSize=13
bLbl.LineHeight=1.25
bLbl.TextColor3=Theme.TextSecondary
bLbl.TextXAlignment=Enum.TextXAlignment.Left
bLbl.TextWrapped=true
bLbl.Text=bodyText
bLbl.Parent=box
return hLbl,bLbl
end
return cardAPI
end
SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
local q=string.lower(string.gsub(SearchBox.Text or "","^%s*(.-)%s*$","%1"))
for _,entry in ipairs(AllSearchableCards) do
if q=="" then
entry.Card.Visible=true
else
local matched=false
for _,kw in ipairs(entry.Keywords) do
if string.find(kw,q,1,true) then
matched=true
break
end
end
entry.Card.Visible=matched
end
end
end)
local TabMain=createTab("Main","main")
local TabRodSkills=createTab("Rod & Skills","rod_skills")
local TabQuest=createTab("Quests","quests")
_G.AutoFishConfig._tabRaidBoss=createTab("Raids & Boss","raid_swords")
_G.AutoFishConfig._tabVehicle=createTab("Vehicle","vehicle")
local TabGacha=createTab("Gacha & Roll","gacha")
local TabSettings=createTab("Settings","settings")
;(function()
local AutoFishCard=createSectionCard(TabMain.Left,"Auto Fishing","auto_fish",true)
AutoFishToggleAPI=AutoFishCard:AddToggle("Auto Fish",_G.AutoFishConfig.Enabled,function(val)
_G.AutoFishConfig.Enabled=val
if val then
if not _G.AutoFishConfig.AutoCast and not _G.AutoFishConfig.AutoReelClick and not _G.AutoFishConfig.AutoSkill then
_G.AutoFishConfig.AutoCast=true
_G.AutoFishConfig.AutoFirstPull=true
_G.AutoFishConfig.AutoReelClick=true
_G.AutoFishConfig.AutoQTE=true
_G.AutoFishConfig.AutoSkill=true
if AutoCastToggleAPI then AutoCastToggleAPI:UpdateState(true,false) end
if AutoMiniGameToggleAPI then AutoMiniGameToggleAPI:UpdateState(true,false) end
if AutoSkillToggleAPI then AutoSkillToggleAPI:UpdateState(true,false) end
end
else
HoldingCast=false
fireInputAction("FishingPrimary",false)
if type(_G.AutoFishConfig._abortMovement)=="function" then
_G.AutoFishConfig._abortMovement()
end
if FishingController:GetState()~="Idling" then
pcall(forceResetFishingState)
end
end
end)
AutoCastToggleAPI=AutoFishCard:AddToggle("Auto Cast",_G.AutoFishConfig.AutoCast,function(val)
_G.AutoFishConfig.AutoCast=val
end)
AutoMiniGameToggleAPI=AutoFishCard:AddToggle("Auto Mini Game",_G.AutoFishConfig.AutoReelClick,function(val)
_G.AutoFishConfig.AutoFirstPull=val
_G.AutoFishConfig.AutoReelClick=val
_G.AutoFishConfig.AutoQTE=val
end)
AutoSkillToggleAPI=AutoFishCard:AddToggle("Auto Skill",_G.AutoFishConfig.AutoSkill,function(val)
_G.AutoFishConfig.AutoSkill=val
end)
MinHpSliderAPI=AutoFishCard:AddSlider("Wait If HP Below (%)",0,100,_G.AutoFishConfig.MinHpPctToFish or 25,1,"%",function(val)
_G.AutoFishConfig.MinHpPctToFish=val
if val<=0 then
_R.RecoveringHpLatch=false
end
if type(_R.updateVitalsRecoveryLatches)=="function" then
_R.updateVitalsRecoveryLatches()
end
end)
MinEnergySliderAPI=AutoFishCard:AddSlider("Wait If Energy Below (%)",0,100,_G.AutoFishConfig.MinEnergyPctToFish or 20,1,"%",function(val)
_G.AutoFishConfig.MinEnergyPctToFish=val
if val<=0 then
_R.RecoveringEnergyLatch=false
end
if type(_R.updateVitalsRecoveryLatches)=="function" then
_R.updateVitalsRecoveryLatches()
end
end)
;(function()
local RewardCodeCard=createSectionCard(TabMain.Left,"Rewards & Codes","gift_box",true)
local DailyRewardUtil=nil
pcall(function()
DailyRewardUtil=require(ReplicatedStorage.Shared.Lib.DailyRewardUtil)
end)
local DailyRewardCtrl,GroupRewardCtrl,GiftCtrl,CodeRedeemCtrl=nil,nil,nil,nil
pcall(function() DailyRewardCtrl=Client.GetController("DailyRewardController") end)
pcall(function() GroupRewardCtrl=Client.GetController("GroupRewardController") end)
pcall(function() GiftCtrl=Client.GetController("GiftController") end)
pcall(function() CodeRedeemCtrl=Client.GetController("CodeRedeemController") end)
local ALL_GAME_CODES={
"RAIDANDBOSS",
"UPDDELAY",
"FMUPD22026",
"LOVEFM2026",
"BIGUPDFM",
"THANKS20KCCU",
"FMROBLOX",
"WFM2026",
"UPD1FM",
"LOVE10KCCU",
"2MVISITS",
"1MVISITS",
"TRUNGTHU2026",
"UPD2FM",
"UDP2FM",
}
local knownCodeSet={}
for _,c in ipairs(ALL_GAME_CODES) do
knownCodeSet[c]=true
end
local function addDiscoveredCode(rawCode: string): boolean
if type(rawCode)~="string" then
return false
end
local clean=string.upper(string.gsub(rawCode,"^%s*(.-)%s*$","%1"))
if #clean < 4 or #clean > 24 or not string.match(clean,"^[%u%d_]+$") then
return false
end
if knownCodeSet[clean] then
return false
end
knownCodeSet[clean]=true
table.insert(ALL_GAME_CODES,clean)
return true
end
local LIVE_CODE_SOURCES={
"https://www.destructoid.com/roblox-fishing-master-codes/",
"https://tryhardguides.com/fishing-master-codes/",
}
local lastLiveCodeSync=0
local function syncLiveGameCodes(forceSync: boolean?): number
local now=os.clock()
if not forceSync and lastLiveCodeSync > 0 and (now - lastLiveCodeSync) < 600 then
return 0
end
lastLiveCodeSync=now
local addedCount=0
pcall(function()
if typeof(isfile)=="function" and typeof(readfile)=="function" and isfile("SerennityHub/codes.txt") then
local content=readfile("SerennityHub/codes.txt")
for token in string.gmatch(content or "","([%w_]+)") do
if addDiscoveredCode(token) then
addedCount += 1
end
end
end
end)
pcall(function()
local customUrl=_G.AutoFishConfig and _G.AutoFishConfig.RemoteCodesUrl
if type(customUrl)=="string" and #customUrl > 8 then
local body=game:HttpGet(customUrl)
for token in string.gmatch(body or "","([%u%d_]+)") do
if addDiscoveredCode(token) then
addedCount += 1
end
end
end
end)
for _,url in ipairs(LIVE_CODE_SOURCES) do
pcall(function()
local html=game:HttpGet(url)
if type(html)=="string" and #html > 100 then
for code in string.gmatch(html,"<li>%s*<strong>%s*([%u%d_]+)%s*</strong>") do
if addDiscoveredCode(code) then
addedCount += 1
end
end
for code in string.gmatch(html,"<code>%s*([%u%d_]+)%s*</code>") do
if addDiscoveredCode(code) then
addedCount += 1
end
end
end
end)
end
pcall(function()
if game.GameId and game.GameId > 0 then
local rawJson=game:HttpGet("https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId))
local decoded=HttpService:JSONDecode(rawJson)
local data=decoded and decoded.data and decoded.data[1]
if type(data)=="table" then
local title=tostring(data.name or "")
local desc=tostring(data.description or "")
for code in string.gmatch(desc,"[Cc][Oo][Dd][Ee][Ss]?%s*[:%-]%s*([%u%d_]+)") do
if addDiscoveredCode(code) then
addedCount += 1
end
end
local updNumStr=string.match(title,"[Uu][Pp][Dd]%s*(%d+)") or string.match(title,"[Uu][Dd][Pp]%s*(%d+)")
local maxUpd=math.clamp((tonumber(updNumStr) or 2) + 1,2,15)
for n=1,maxUpd do
addDiscoveredCode(string.format("FMUPD%d2026",n))
addDiscoveredCode(string.format("UPD%dFM",n))
addDiscoveredCode(string.format("UDP%dFM",n))
end
end
end
end)
return addedCount
end
local triedCodeSession={}
local isClaimingRewards=false
local isRedeemingCodes=false
local RewardHeaderLbl,RewardBodyLbl=nil,nil
local AutoClaimToggleAPI,AutoRedeemToggleAPI=nil,nil
local function getRedeemPacket()
if CodeRedeemCtrl and type(CodeRedeemCtrl.RedeemCode)=="function" and debug and type(debug.getupvalue)=="function" then
for i=1,8 do
local okU,uv=pcall(debug.getupvalue,CodeRedeemCtrl.RedeemCode,i)
if okU and type(uv)=="table" and type(uv.Fire)=="function" and tostring(rawget(uv,"Name") or "")=="RedeemCode" then
return uv
end
end
end
if _R.CodeRedeemPackets and type(_R.CodeRedeemPackets.RedeemCode)=="table" and type(_R.CodeRedeemPackets.RedeemCode.Fire)=="function" then
return _R.CodeRedeemPackets.RedeemCode
end
return nil
end
local function refreshRewardCodeStatus()
if not (RewardHeaderLbl and RewardBodyLbl) then
return
end
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
if not pd then
return
end
local drClaimed=(pd.DailyReward and tonumber(pd.DailyReward.Claimed)) or 0
local secNext=0
if DailyRewardUtil and pd.DailyReward then
secNext=tonumber(DailyRewardUtil.seconds_until_next_claim(pd.DailyReward,DailyRewardUtil.get_now())) or 0
end
local drStatus=(secNext<=0) and "READY!" or string.format("Next in %dh %02dm",math.floor(secNext / 3600),math.floor((secNext % 3600) / 60))
local grpClaimed=(pd.GroupRewards and pd.GroupRewards.lotus_fan==true)
local giftCnt=(GiftCtrl and type(GiftCtrl.unclaimed_count)=="function" and tonumber(GiftCtrl.unclaimed_count())) or 0
local codeCnt=0
if type(pd.Codes)=="table" then
for _,v in pairs(pd.Codes) do
if v then codeCnt += 1 end
end
end
RewardHeaderLbl.Text=string.format("Daily: Day %d (%s) • Codes: %d/%d",drClaimed,drStatus,codeCnt,#ALL_GAME_CODES)
RewardBodyLbl.Text=string.format(
"Group: %s • Gifts: %d\nAuto Claim: %s • Auto Redeem: %s",
grpClaimed and "Claimed" or "Ready",
giftCnt,
(_G.AutoFishConfig.AutoClaimRewards~=false) and "ON" or "OFF",
(_G.AutoFishConfig.AutoRedeemCodes~=false) and "ON" or "OFF"
)
end)
end
local function claimAllRewardsNow(isManual: boolean?)
if isClaimingRewards then
return
end
isClaimingRewards=true
task.spawn(function()
local claimedAny=0
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
if not pd then
return
end
if DailyRewardCtrl and DailyRewardCtrl.Claim and type(DailyRewardCtrl.Claim.Fire)=="function" then
local secNext=0
if DailyRewardUtil and pd.DailyReward then
secNext=tonumber(DailyRewardUtil.seconds_until_next_claim(pd.DailyReward,DailyRewardUtil.get_now())) or 0
end
if secNext<=0 or isManual then
local okD,resD=pcall(function()
return DailyRewardCtrl.Claim:Fire()
end)
if okD and resD then
claimedAny += 1
notify("Daily Login Reward","Claimed Daily Login Reward!",4)
end
task.wait(0.25)
end
end
local grpDone=(pd.GroupRewards and pd.GroupRewards.lotus_fan==true)
if not grpDone and GroupRewardCtrl and GroupRewardCtrl.Claim and type(GroupRewardCtrl.Claim.Fire)=="function" then
local okG,resG=pcall(function()
return GroupRewardCtrl.Claim:Fire()
end)
if okG and ((type(resG)=="table" and resG.ok==true) or resG==0 or resG==true) then
claimedAny += 1
notify("Group Reward","Claimed Group Reward (Lotus Fan)!",4)
end
task.wait(0.25)
end
local giftCnt=(GiftCtrl and type(GiftCtrl.unclaimed_count)=="function" and tonumber(GiftCtrl.unclaimed_count())) or 0
if (giftCnt > 0 or isManual) and GiftCtrl and GiftCtrl.ClaimAll and type(GiftCtrl.ClaimAll.Fire)=="function" then
pcall(function()
GiftCtrl.ClaimAll:Fire()
end)
if giftCnt > 0 then
claimedAny += 1
notify("Gift Claim",string.format("Claimed %d Pending Gift(s)!",giftCnt),4)
end
task.wait(0.25)
end
end)
refreshRewardCodeStatus()
if isManual and claimedAny==0 then
notify("Claim All Rewards","All available rewards are already claimed!",3)
end
isClaimingRewards=false
end)
end
local function redeemAllCodesNow(isManual: boolean?)
if isRedeemingCodes then
return
end
isRedeemingCodes=true
task.spawn(function()
local newlyRedeemed=0
pcall(function()
syncLiveGameCodes(isManual==true)
local pd=PlayerDataV2Controller:Fetch()
local ownedCodes=(pd and type(pd.Codes)=="table" and pd.Codes) or {}
local pkt=getRedeemPacket()
for _,codeStr in ipairs(ALL_GAME_CODES) do
if not ownedCodes[codeStr] and (isManual or not triedCodeSession[codeStr]) then
triedCodeSession[codeStr]=true
if pkt then
local res=pkt:Fire(codeStr)
local retries=0
while res==6 and retries < 5 do
retries += 1
task.wait(0.55)
res=pkt:Fire(codeStr)
end
if res==0 or res==7 or (type(res)=="table" and res.ok==true) then
newlyRedeemed += 1
notify("Code Redeemed!","Redeemed code: " .. codeStr,4)
end
elseif CodeRedeemCtrl and type(CodeRedeemCtrl.RedeemCode)=="function" then
pcall(function()
CodeRedeemCtrl:RedeemCode(codeStr)
end)
end
task.wait(0.45)
end
end
end)
refreshRewardCodeStatus()
if isManual then
if newlyRedeemed > 0 then
notify("Auto Redeem Codes",string.format("Successfully redeemed %d new code(s)!",newlyRedeemed),4)
else
notify("Auto Redeem Codes","All active codes have already been redeemed!",3)
end
end
isRedeemingCodes=false
end)
end
AutoClaimToggleAPI=RewardCodeCard:AddToggle("Auto Claim All Rewards",_G.AutoFishConfig.AutoClaimRewards~=false,function(val)
_G.AutoFishConfig.AutoClaimRewards=val
refreshRewardCodeStatus()
if val then
claimAllRewardsNow(false)
end
end)
AutoRedeemToggleAPI=RewardCodeCard:AddToggle("Auto Redeem All Codes",_G.AutoFishConfig.AutoRedeemCodes~=false,function(val)
_G.AutoFishConfig.AutoRedeemCodes=val
refreshRewardCodeStatus()
if val then
redeemAllCodesNow(false)
end
end)
RewardCodeCard:AddButtonRow("Claim All",function()
claimAllRewardsNow(true)
end,"Redeem All",function()
redeemAllCodesNow(true)
end)
RewardHeaderLbl,RewardBodyLbl=RewardCodeCard:AddInfoParagraph(
"Daily: Checking...  •  Redeemed: 0",
"Loading rewards & live codes status..."
)
_G.AutoFishConfig._updateRewardToggles=function()
if AutoClaimToggleAPI then
AutoClaimToggleAPI:UpdateState(_G.AutoFishConfig.AutoClaimRewards~=false,false)
end
if AutoRedeemToggleAPI then
AutoRedeemToggleAPI:UpdateState(_G.AutoFishConfig.AutoRedeemCodes~=false,false)
end
refreshRewardCodeStatus()
end
task.spawn(function()
task.wait(1.5)
refreshRewardCodeStatus()
if _G.AutoFishConfig and _G.AutoFishConfig.AutoClaimRewards~=false then
claimAllRewardsNow(false)
end
if _G.AutoFishConfig and _G.AutoFishConfig.AutoRedeemCodes~=false then
redeemAllCodesNow(false)
end
local loopTicks=0
while ScreenGui and ScreenGui.Parent do
task.wait(20)
loopTicks += 1
refreshRewardCodeStatus()
if _G.AutoFishConfig and _G.AutoFishConfig.AutoClaimRewards~=false then
claimAllRewardsNow(false)
end
if loopTicks % 30==0 and _G.AutoFishConfig and _G.AutoFishConfig.AutoRedeemCodes~=false then
redeemAllCodesNow(false)
end
end
end)
end)()
local SellLockCard=createSectionCard(TabMain.Right,"Auto Sell & Lock","sell_lock",true)
AutoSellToggleAPI=SellLockCard:AddToggle("Auto Sell (Bag Full)",_G.AutoFishConfig.AutoSellWhenFull,function(val)
_G.AutoFishConfig.AutoSellWhenFull=val
end)
AutoLockToggleAPI=SellLockCard:AddToggle("Auto Lock Fish",_G.AutoFishConfig.AutoLock,function(val)
if val and _G.AutoFishConfig.AutoIslandQuest then
_G.AutoFishConfig.AutoLock=false
task.defer(function()
if AutoLockToggleAPI then
AutoLockToggleAPI:UpdateState(false,false)
end
end)
notify("Island Quest Active","Please disable Auto Island Quest before enabling normal Auto Lock.",3)
return
end
_G.AutoFishConfig.AutoLock=val
if val then
task.spawn(function()
syncFishLocks(true)
end)
end
end)
local AllRarityOptions={ "Common","Uncommon","Rare","Epic","Legendary","Mythical","Divine","Huge" }
LockRaritiesDropdownAPI=SellLockCard:AddMultiDropdown("Lock Rarities",AllRarityOptions,_G.AutoFishConfig.KeepRarities,function(sel)
for _,rName in ipairs(AllRarityOptions) do
_G.AutoFishConfig.KeepRarities[rName]=(sel[rName]==true)
end
if _G.AutoFishConfig.AutoLock and not _G.AutoFishConfig.AutoIslandQuest then
task.spawn(function()
syncFishLocks(true)
end)
end
end)
SellLockCard:AddButton("Sell Unlocked Fish Now",function()
performSellAll(true)
end)
StatusHeaderLabel,StatusBodyLabel=SellLockCard:AddInfoParagraph(
"State: Initializing...",
"Bag: 0 / 50 (Locked: 0)\nCoins: 0"
)
end)()
;(function()
local AutoRodCard=createSectionCard(TabRodSkills.Left,"Auto Rod","rod_skills",true)
AutoBuyBestRodToggleAPI=AutoRodCard:AddToggle("Auto Buy Best Island Rod",_G.AutoFishConfig.AutoBuyBestRod,function(val)
_G.AutoFishConfig.AutoBuyBestRod=val
if val then
task.spawn(syncRodAndSkills)
end
end)
AutoEquipBestRodToggleAPI=AutoRodCard:AddToggle("Auto Equip Best Rod",_G.AutoFishConfig.AutoEquipBestRod,function(val)
_G.AutoFishConfig.AutoEquipBestRod=val
if val then
task.spawn(syncRodAndSkills)
end
end)
local statDropdownOptions={}
local defaultStatLabelMap={}
if type(_G.AutoFishConfig.SelectedStats)~="table" then
_G.AutoFishConfig.SelectedStats={
skill=true,
handAndEnergy=true,
defense=false,
support=false,
}
end
for _,entry in ipairs(_R.StatUpgradeOrder) do
table.insert(statDropdownOptions,entry.label)
defaultStatLabelMap[entry.label]=(_G.AutoFishConfig.SelectedStats[entry.name]==true)
end
_R.AutoUpgradeStatsToggleAPI=AutoRodCard:AddToggle("Auto Upgrade Stats",_G.AutoFishConfig.AutoUpgradeStats==true,function(val)
if val then
local anyTicked=false
for _,entry in ipairs(_R.StatUpgradeOrder) do
if _G.AutoFishConfig.SelectedStats and _G.AutoFishConfig.SelectedStats[entry.name]==true then
anyTicked=true
break
end
end
if not anyTicked then
_G.AutoFishConfig.SelectedStats={
skill=true,
handAndEnergy=true,
defense=false,
support=false,
}
if _R.TargetStatsDropdownAPI and _R.TargetStatsDropdownAPI.UpdateSelection then
local fallbackMap={}
for _,entry in ipairs(_R.StatUpgradeOrder) do
fallbackMap[entry.label]=(_G.AutoFishConfig.SelectedStats[entry.name]==true)
end
_R.TargetStatsDropdownAPI:UpdateSelection(fallbackMap)
end
end
end
_G.AutoFishConfig.AutoUpgradeStats=val
if val then
_R.LastStatAllocClock=0
task.spawn(syncRodAndSkills)
end
end)
_R.TargetStatsDropdownAPI=AutoRodCard:AddMultiDropdown("Target Stats",statDropdownOptions,defaultStatLabelMap,function(selectedMap)
if type(_G.AutoFishConfig.SelectedStats)~="table" then
_G.AutoFishConfig.SelectedStats={}
end
for _,entry in ipairs(_R.StatUpgradeOrder) do
_G.AutoFishConfig.SelectedStats[entry.name]=(selectedMap[entry.label]==true)
end
if _G.AutoFishConfig.AutoUpgradeStats then
_R.LastStatAllocClock=0
task.spawn(syncRodAndSkills)
end
end)
RodHeaderLabel,RodBodyLabel=AutoRodCard:AddInfoParagraph(
"Equipped: Scanning...",
"Checking rod stats and island shop..."
)
local AutoSkillEquipCard=createSectionCard(TabRodSkills.Right,"Auto Skills","skill_book",true)
AutoEquipBestSkillsToggleAPI=AutoSkillEquipCard:AddToggle("Auto Equip Best Skills",_G.AutoFishConfig.AutoEquipBestSkills,function(val)
_G.AutoFishConfig.AutoEquipBestSkills=val
if val then
task.spawn(syncRodAndSkills)
end
end)
SkillHeaderLabel,SkillBodyLabel=AutoSkillEquipCard:AddInfoParagraph(
"Unlocked Slots: 0 / 4",
"Checking equipped skill books..."
)
end)()
;(function()
local DailyQuestUtil=require(ReplicatedStorage.Shared.Lib.DailyQuestUtil)
local DailyQuestPackets=require(ReplicatedStorage.Data.Packets.DailyQuestPackets)
local SkillGachaCtrl=Client.GetController("SkillGachaController")
local AutoDailyQuestToggleAPI=nil
local DailyHeaderLabel,DailyBodyLabel=nil,nil
local isDoingDailyStep=false
local lastDailyCheckClock=0
local dailyAcceptBackoffUntil=0
local dailySkillGachaBackoffUntil=0
local lastDailyGachaSellClock=0
local lastNotifiedDailyDoneResetAt=0
local lastDailyShoreIsland=nil
local lastDailyShorePos=nil
local dailySkillReqId=9000
local lastNonDailyQuestMode="island"
local DailyNpcFallbackByIsland={
island_starter=Vector3.new(-4.01,11.10,305.30),
island_jungle=Vector3.new(-1302.88,11.09,-63.18),
island_desert=Vector3.new(4.70,10.40,-1078.13),
island_snow=Vector3.new(1309.75,28.33,-361.40),
island_volcano=Vector3.new(1951.67,9.64,1071.74),
island_fossil=Vector3.new(-663.02,15.46,2316.47),
island_lotus=Vector3.new(1170.52,12.02,2449.04),
}
_G.AutoFishConfig._dailyNpcFallbacks=DailyNpcFallbackByIsland
_G.AutoFishConfig._updateDailyToggle=function(val: boolean)
if AutoDailyQuestToggleAPI then
AutoDailyQuestToggleAPI:UpdateState(val,false)
end
end
local rodQuestLabelToId={}
local rodQuestOptions={}
for idx,entry in ipairs(RodQuestOrder) do
local lbl=string.format("%d. %s",idx,entry.shortName)
rodQuestLabelToId[lbl]=entry.questId
entry.dropdownLabel=lbl
table.insert(rodQuestOptions,lbl)
end
local function refreshRodQuestStatusBox()
if not (RodQuestHeaderLabel and RodQuestBodyLabel) then
return
end
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
local rqStatus=evaluateRodQuestStatus(pd)
if rqStatus then
RodQuestHeaderLabel.Text=rqStatus.headerText
RodQuestBodyLabel.Text=rqStatus.bodyText
end
end)
end
local IslandQuestCard=createSectionCard(TabQuest.Left,"Island Quest","quests",true)
AutoIslandQuestToggleAPI=IslandQuestCard:AddToggle("Auto Island Quest",_G.AutoFishConfig.AutoIslandQuest,function(val)
_G.AutoFishConfig.AutoIslandQuest=val
_G.AutoFishConfig._islandAutoSyncedByRod=false
if val then
lastNonDailyQuestMode="island"
task.spawn(function()
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
if not _G.AutoFishConfig.AutoRodQuest then
local curQ=(pd and pd.Quest and pd.Quest.Current and pd.Quest.Current.Id) or ""
if curQ~="" and not IslandQuestById[curQ] and not hasActiveQuestServerProgress(pd) then
QuestController:Cancel(curQ)
end
end
end)
end)
if _G.AutoFishConfig.AutoLock then
_G.AutoFishConfig.AutoLock=false
if AutoLockToggleAPI then
AutoLockToggleAPI:UpdateState(false,false)
end
notify("Auto Lock Disabled","Disabled normal Auto Lock to keep only Quest fish.",4)
end
if not _G.AutoFishConfig.AutoSellWhenFull then
_G.AutoFishConfig.AutoSellWhenFull=true
if AutoSellToggleAPI then
AutoSellToggleAPI:UpdateState(true,false)
end
end
if not (_G.AutoFishConfig.AutoBuyBestRod and _G.AutoFishConfig.AutoEquipBestRod and _G.AutoFishConfig.AutoEquipBestSkills) then
_G.AutoFishConfig._rodEquipAutoSyncedByQuest=true
end
_G.AutoFishConfig.Enabled=true
_G.AutoFishConfig.AutoCast=true
_G.AutoFishConfig.AutoFirstPull=true
_G.AutoFishConfig.AutoReelClick=true
_G.AutoFishConfig.AutoQTE=true
_G.AutoFishConfig.AutoSkill=true
_G.AutoFishConfig.AutoBuyBestRod=true
_G.AutoFishConfig.AutoEquipBestRod=true
_G.AutoFishConfig.AutoEquipBestSkills=true
if AutoFishToggleAPI then AutoFishToggleAPI:UpdateState(true,false) end
if AutoCastToggleAPI then AutoCastToggleAPI:UpdateState(true,false) end
if AutoMiniGameToggleAPI then AutoMiniGameToggleAPI:UpdateState(true,false) end
if AutoSkillToggleAPI then AutoSkillToggleAPI:UpdateState(true,false) end
if AutoBuyBestRodToggleAPI then AutoBuyBestRodToggleAPI:UpdateState(true,false) end
if AutoEquipBestRodToggleAPI then AutoEquipBestRodToggleAPI:UpdateState(true,false) end
if AutoEquipBestSkillsToggleAPI then AutoEquipBestSkillsToggleAPI:UpdateState(true,false) end
LastQuestStepTime=0
refreshRodQuestStatusBox()
task.spawn(syncQuestFishLocks)
task.spawn(syncRodAndSkills)
else
if _G.AutoFishConfig._rodAutoSyncedByIsland then
_G.AutoFishConfig._rodAutoSyncedByIsland=false
_G.AutoFishConfig.AutoRodQuest=false
if AutoRodQuestToggleAPI then
AutoRodQuestToggleAPI:UpdateState(false,false)
end
end
if not _G.AutoFishConfig.AutoRodQuest and _G.AutoFishConfig._rodEquipAutoSyncedByQuest then
_G.AutoFishConfig._rodEquipAutoSyncedByQuest=false
_G.AutoFishConfig.AutoBuyBestRod=false
_G.AutoFishConfig.AutoEquipBestRod=false
_G.AutoFishConfig.AutoEquipBestSkills=false
if AutoBuyBestRodToggleAPI then AutoBuyBestRodToggleAPI:UpdateState(false,false) end
if AutoEquipBestRodToggleAPI then AutoEquipBestRodToggleAPI:UpdateState(false,false) end
if AutoEquipBestSkillsToggleAPI then AutoEquipBestSkillsToggleAPI:UpdateState(false,false) end
end
if type(_G.AutoFishConfig._abortMovement)=="function" then
_G.AutoFishConfig._abortMovement()
end
StatusTextOverride=nil
LastQuestStepTime=0
refreshRodQuestStatusBox()
task.spawn(syncQuestFishLocks)
end
end)
QuestHeaderLabel,QuestBodyLabel=IslandQuestCard:AddInfoParagraph(
"Scanning Island Quest...",
"Checking quest requirements..."
)
local RodQuestCard=createSectionCard(TabQuest.Left,"Rod Quests","rod_quest",true)
if type(_G.AutoFishConfig.SelectedRodQuests)~="table" then
_G.AutoFishConfig.SelectedRodQuests={}
for _,entry in ipairs(RodQuestOrder) do
_G.AutoFishConfig.SelectedRodQuests[entry.questId]=true
end
end
local defaultRodLabelMap={}
for _,entry in ipairs(RodQuestOrder) do
defaultRodLabelMap[entry.dropdownLabel]=(_G.AutoFishConfig.SelectedRodQuests[entry.questId]==true)
end
RodQuestDropdownAPI=RodQuestCard:AddMultiDropdown("Target Rods",rodQuestOptions,defaultRodLabelMap,function(selectedMap)
if type(_G.AutoFishConfig.SelectedRodQuests)~="table" then
_G.AutoFishConfig.SelectedRodQuests={}
end
local firstSelectedId=nil
for _,entry in ipairs(RodQuestOrder) do
local isTick=(selectedMap[entry.dropdownLabel]==true)
_G.AutoFishConfig.SelectedRodQuests[entry.questId]=isTick
if isTick and not firstSelectedId then
firstSelectedId=entry.questId
end
end
if firstSelectedId then
_G.AutoFishConfig.SelectedRodQuest=firstSelectedId
end
LastQuestStepTime=0
refreshRodQuestStatusBox()
if _G.AutoFishConfig.AutoRodQuest then
task.spawn(syncQuestFishLocks)
task.spawn(syncRodAndSkills)
end
end)
AutoRodQuestToggleAPI=RodQuestCard:AddToggle("Auto Rod Quest",_G.AutoFishConfig.AutoRodQuest,function(val)
if val then
if type(_G.AutoFishConfig.SelectedRodQuests)~="table" then
_G.AutoFishConfig.SelectedRodQuests={}
end
local hasAny=false
for _,entry in ipairs(RodQuestOrder) do
if _G.AutoFishConfig.SelectedRodQuests[entry.questId]==true then
hasAny=true
break
end
end
if not hasAny then
local allLabelMap={}
for _,entry in ipairs(RodQuestOrder) do
_G.AutoFishConfig.SelectedRodQuests[entry.questId]=true
allLabelMap[entry.dropdownLabel]=true
end
if RodQuestDropdownAPI and RodQuestDropdownAPI.UpdateSelection then
RodQuestDropdownAPI:UpdateSelection(allLabelMap)
end
end
_G.AutoFishConfig.AutoRodQuest=true
lastNonDailyQuestMode="rod"
local pd=PlayerDataV2Controller:Fetch()
local rqStatus=evaluateRodQuestStatus(pd)
if rqStatus and rqStatus.blockerType=="island_locked" and not _G.AutoFishConfig.AutoIslandQuest then
_G.AutoFishConfig.AutoIslandQuest=true
_G.AutoFishConfig._islandAutoSyncedByRod=true
if AutoIslandQuestToggleAPI then
AutoIslandQuestToggleAPI:UpdateState(true,false)
end
notify("Quest Sync Active","Auto-enabled Island Quest to level up for " .. tostring(rqStatus.questEntry.name or "Rod Quest") .. " first!",5)
end
if _G.AutoFishConfig.AutoLock then
_G.AutoFishConfig.AutoLock=false
if AutoLockToggleAPI then
AutoLockToggleAPI:UpdateState(false,false)
end
end
if not _G.AutoFishConfig.AutoSellWhenFull then
_G.AutoFishConfig.AutoSellWhenFull=true
if AutoSellToggleAPI then
AutoSellToggleAPI:UpdateState(true,false)
end
end
if not (_G.AutoFishConfig.AutoBuyBestRod and _G.AutoFishConfig.AutoEquipBestRod and _G.AutoFishConfig.AutoEquipBestSkills) then
_G.AutoFishConfig._rodEquipAutoSyncedByQuest=true
end
_G.AutoFishConfig.Enabled=true
_G.AutoFishConfig.AutoCast=true
_G.AutoFishConfig.AutoFirstPull=true
_G.AutoFishConfig.AutoReelClick=true
_G.AutoFishConfig.AutoQTE=true
_G.AutoFishConfig.AutoSkill=true
_G.AutoFishConfig.AutoBuyBestRod=true
_G.AutoFishConfig.AutoEquipBestRod=true
_G.AutoFishConfig.AutoEquipBestSkills=true
if AutoFishToggleAPI then AutoFishToggleAPI:UpdateState(true,false) end
if AutoCastToggleAPI then AutoCastToggleAPI:UpdateState(true,false) end
if AutoMiniGameToggleAPI then AutoMiniGameToggleAPI:UpdateState(true,false) end
if AutoSkillToggleAPI then AutoSkillToggleAPI:UpdateState(true,false) end
if AutoBuyBestRodToggleAPI then AutoBuyBestRodToggleAPI:UpdateState(true,false) end
if AutoEquipBestRodToggleAPI then AutoEquipBestRodToggleAPI:UpdateState(true,false) end
if AutoEquipBestSkillsToggleAPI then AutoEquipBestSkillsToggleAPI:UpdateState(true,false) end
LastQuestStepTime=0
refreshRodQuestStatusBox()
task.spawn(syncQuestFishLocks)
task.spawn(syncRodAndSkills)
task.spawn(syncRodAndSkills)
else
_G.AutoFishConfig.AutoRodQuest=false
if _G.AutoFishConfig._islandAutoSyncedByRod then
_G.AutoFishConfig._islandAutoSyncedByRod=false
_G.AutoFishConfig.AutoIslandQuest=false
if AutoIslandQuestToggleAPI then
AutoIslandQuestToggleAPI:UpdateState(false,false)
end
end
if not _G.AutoFishConfig.AutoIslandQuest and _G.AutoFishConfig._rodEquipAutoSyncedByQuest then
_G.AutoFishConfig._rodEquipAutoSyncedByQuest=false
_G.AutoFishConfig.AutoBuyBestRod=false
_G.AutoFishConfig.AutoEquipBestRod=false
_G.AutoFishConfig.AutoEquipBestSkills=false
if AutoBuyBestRodToggleAPI then AutoBuyBestRodToggleAPI:UpdateState(false,false) end
if AutoEquipBestRodToggleAPI then AutoEquipBestRodToggleAPI:UpdateState(false,false) end
if AutoEquipBestSkillsToggleAPI then AutoEquipBestSkillsToggleAPI:UpdateState(false,false) end
end
_G.AutoFishConfig._activeDoableRodName=nil
_G.AutoFishConfig._activeLastHitSpec=nil
_G.AutoFishConfig._activePriorityFirstSkill=nil
_G.AutoFishConfig._questNeedsWorldBoss=false
_G.AutoFishConfig._questNeedsSuperBoss=false
_G.AutoFishConfig._questNeedsGems=false
if type(_G.AutoFishConfig._abortMovement)=="function" then
_G.AutoFishConfig._abortMovement()
end
StatusTextOverride=nil
LastQuestStepTime=0
refreshRodQuestStatusBox()
task.spawn(syncQuestFishLocks)
task.spawn(syncRodAndSkills)
end
end)
RodQuestHeaderLabel,RodQuestBodyLabel=RodQuestCard:AddInfoParagraph(
"Scanning Rod Quest...",
"Select target rod quests above..."
)
task.defer(refreshRodQuestStatusBox)
local function findNearestDailyQuestNpcPos(): Vector3
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
local myPos=hrp and hrp.Position or Vector3.zero
local bestPos=nil
local bestDist=math.huge
for _,inst in ipairs(CollectionService:GetTagged("Interactive")) do
if inst:GetAttribute("InteractiveId")=="npc_daily_quest" then
local ok,p=pcall(function()
return inst:GetPivot().Position
end)
if ok and p then
local d=(p - myPos).Magnitude
if d < bestDist then
bestDist=d
bestPos=p
end
end
end
end
if bestPos and bestDist<=380 then
return bestPos
end
local curIsland=getCurrentPlayerIsland() or "island_starter"
local fallbackPos=DailyNpcFallbackByIsland[curIsland] or DailyNpcFallbackByIsland.island_starter
safeRequestStream(fallbackPos,4)
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
local islFolder=islandsFolder and islandsFolder:FindFirstChild(curIsland)
local inter=islFolder and islFolder:FindFirstChild("Interactives")
if inter then
for _,ch in ipairs(inter:GetChildren()) do
if ch:GetAttribute("InteractiveId")=="npc_daily_quest" or string.find(ch.Name,"npc_daily_quest") then
local ok,p=pcall(function()
return ch:GetPivot().Position
end)
if ok and p then
return p
end
end
end
end
return bestPos or fallbackPos
end
local function isPlayerAtDailyFishingShore(targetIslandId: string): boolean
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if not hrp then
return false
end
local curIsland=getCurrentPlayerIsland()
if curIsland~=targetIslandId then
return false
end
local swimState=tostring(LocalPlayer:GetAttribute("swimstate") or "none")
if (swimState~="none" and swimState~="") or hrp.Position.Y<=6.2 then
lastDailyShoreIsland=nil
lastDailyShorePos=nil
return false
end
local isSpotBlockedFn=_G.AutoFishConfig and _G.AutoFishConfig._isSpotBlockedByPortalOrNpc
if type(isSpotBlockedFn)=="function" and isSpotBlockedFn(hrp.Position,targetIslandId,false) then
lastDailyShoreIsland=nil
lastDailyShorePos=nil
return false
end
local isClearFn=_G.AutoFishConfig and _G.AutoFishConfig._isCastDirectionClear
if lastDailyShoreIsland==targetIslandId and typeof(lastDailyShorePos)=="Vector3" then
local horizFromCached=Vector3.new(hrp.Position.X - lastDailyShorePos.X,0,hrp.Position.Z - lastDailyShorePos.Z).Magnitude
local vertFromCached=math.abs(hrp.Position.Y - lastDailyShorePos.Y)
if horizFromCached<=14 and vertFromCached<=4.5 then
if type(isClearFn)=="function" then
if isClearFn(hrp.Position,hrp.CFrame.LookVector,targetIslandId) then
return true
end
local curLook=hrp.CFrame.LookVector
local baseAng=math.atan2(curLook.Z,curLook.X)
for _,degOff in ipairs({ -20,20,-40,40,-65,65,-90,90,-125,125,-155,155,180 }) do
local ang=baseAng + math.rad(degOff)
local candDir=Vector3.new(math.cos(ang),0,math.sin(ang))
if isClearFn(hrp.Position,candDir,targetIslandId) then
if FishingController:GetState()=="Idling" then
hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position + candDir)
end
lastDailyShorePos=hrp.Position
return true
end
end
lastDailyShoreIsland=nil
lastDailyShorePos=nil
return false
end
return true
end
end
if type(isSpotBlockedFn)=="function" and isSpotBlockedFn(hrp.Position,targetIslandId,true) then
return false
end
local npcFallback=DailyNpcFallbackByIsland[targetIslandId]
if npcFallback and (hrp.Position - npcFallback).Magnitude < 16 then
return false
end
for _,iq in ipairs(IslandQuestOrder) do
if iq.npcFallbackPos and (hrp.Position - iq.npcFallbackPos).Magnitude < 12 then
return false
end
end
for _,rq in ipairs(RodQuestOrder) do
if rq.npcFallbackPos and (hrp.Position - rq.npcFallbackPos).Magnitude < 12 then
return false
end
if rq.turnInNpcFallbackPos and (hrp.Position - rq.turnInNpcFallbackPos).Magnitude < 12 then
return false
end
end
if type(isClearFn)=="function" then
if not isClearFn(hrp.Position,hrp.CFrame.LookVector,targetIslandId) then
local curLook=hrp.CFrame.LookVector
local baseAng=math.atan2(curLook.Z,curLook.X)
for _,degOff in ipairs({ -20,20,-40,40,-65,65,-90,90,-125,125,-155,155,180 }) do
local ang=baseAng + math.rad(degOff)
local candDir=Vector3.new(math.cos(ang),0,math.sin(ang))
if isClearFn(hrp.Position,candDir,targetIslandId) then
if FishingController:GetState()=="Idling" then
hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position + candDir)
end
lastDailyShoreIsland=targetIslandId
lastDailyShorePos=hrp.Position
return true
end
end
lastDailyShoreIsland=nil
lastDailyShorePos=nil
return false
end
else
for _,checkDist in ipairs({ 10,18 }) do
local frontPos=hrp.Position + hrp.CFrame.LookVector * checkDist
local ray=workspace:Raycast(frontPos + Vector3.new(0,10,0),Vector3.new(0,-30,0))
if ray then
local hitName=ray.Instance.Name
local hitY=ray.Position.Y
if not (hitY<=4.5 or string.find(hitName,"Plane") or string.find(hitName,"Water")) then
return false
end
end
end
end
lastDailyShoreIsland=targetIslandId
lastDailyShorePos=hrp.Position
return true
end
_G.AutoFishConfig._markAtFishingShore=function(islandId: string,pos: Vector3)
lastDailyShoreIsland=islandId
lastDailyShorePos=pos
end
local function hasActiveDaily(act): boolean
return type(act)=="table" and type(act.Template)=="string" and act.Template~=""
end
local function canSellForDailyGacha(pd,targetCoin: number): boolean
if os.clock() - lastDailyGachaSellClock < 25 then
return false
end
local cnt,maxBag,lck=getBagInfo()
if cnt<=lck then
return false
end
if cnt>=maxBag then
return true
end
local estUnlockedVal=0
local fishes=pd and pd.Inventory and pd.Inventory.Fishes
if type(fishes)=="table" then
local keepSet=_G.AutoFishConfig and _G.AutoFishConfig._lastQuestKeepSet
for uid,fish in pairs(fishes) do
if type(fish)=="table" and not fish.locked and not (keepSet and keepSet[uid]) then
estUnlockedVal += (tonumber(fish.value) or 0)
end
end
end
local curCoin=(pd and tonumber(pd.Coin)) or 0
return (estUnlockedVal > 0) and ((curCoin + estUnlockedVal)>=targetCoin)
end
local function estimateDailySkillCost(pd): (number,number)
local credits=(pd and pd.SkillGacha and tonumber(pd.SkillGacha.Credits)) or 0
if pd and pd.SkillGacha and type(pd.SkillGacha.FilteredCredits)=="table" then
for _,fc in pairs(pd.SkillGacha.FilteredCredits) do
credits += (tonumber(fc) or 0)
end
end
if credits > 0 then
return 0,credits
end
local quote=SkillGachaCtrl and SkillGachaCtrl.GetQuote and SkillGachaCtrl.GetQuote:Fire(1)
if type(quote)=="table" and tonumber(quote.coin_cost) then
return tonumber(quote.coin_cost) or 260000,tonumber(quote.credits_used) or 0
end
local pullPrices=_R.ProgressionConfig and _R.ProgressionConfig.PullPriceByLevel
local lvl=math.max(1,_R.getPlayerLevel(pd))
local floorLvl=(pd and tonumber(pd.PullPriceFloor)) or 1
local idx=pullPrices and math.min(math.max(lvl,floorLvl),#pullPrices) or 1
local base=(pullPrices and pullPrices[idx]) or 260000
return math.round(base),0
end
local function isDailyQuestPriorityActive(pdOverride): boolean
local cfg=_G.AutoFishConfig
if not (cfg and cfg.AutoDailyQuest) then
return false
end
local pd=pdOverride or PlayerDataV2Controller:Fetch()
local dq=pd and pd.DailyQuest
if not dq or not hasActiveDaily(dq.Active) then
return false
end
if DailyQuestUtil.IsSkillGachaQuest(dq.Active) and os.clock()>=dailySkillGachaBackoffUntil then
local estCost,estCredits=estimateDailySkillCost(pd)
local estCoin=tonumber(pd.Coin) or 0
if estCredits > 0 or estCoin>=estCost or canSellForDailyGacha(pd,estCost) then
return true
end
end
if cfg.AutoIslandQuest or cfg.AutoRodQuest then
return false
end
return true
end
_G.AutoFishConfig._isDailyQuestBusy=isDailyQuestPriorityActive
_G.AutoFishConfig._isAtFishingShore=isPlayerAtDailyFishingShore
local function formatCycleTimer(sec: number): string
local s=math.max(0,math.floor(tonumber(sec) or 0))
local h=math.floor(s / 3600)
local m=math.floor((s % 3600) / 60)
return string.format("%dh %02dm",h,m)
end
local function refreshDailyStatusBox()
if not (DailyHeaderLabel and DailyBodyLabel) then
return
end
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
local dq=pd and pd.DailyQuest
if not dq then
DailyHeaderLabel.Text="Status: Loading..."
DailyBodyLabel.Text="Waiting for Daily Quest data..."
return
end
local nowUnix=os.time()
local deckTotal=(DailyQuestUtil.DeckSize and DailyQuestUtil.DeckSize()) or 10
local left=(DailyQuestUtil.QuestsLeft and DailyQuestUtil.QuestsLeft(dq,nowUnix)) or 0
local doneToday=(DailyQuestUtil.QuestsUsed and DailyQuestUtil.QuestsUsed(dq,nowUnix)) or math.clamp(deckTotal - left,0,deckTotal)
local nextResetAt=(_R.gameDay and type(_R.gameDay.NextReset)=="function" and _R.gameDay.NextReset(nowUnix)) or (nowUnix + 3600)
local secUntilReset=math.max(0,nextResetAt - nowUnix)
local resetStr=formatCycleTimer(secUntilReset)
local act=dq.Active
if hasActiveDaily(act) then
local tier=tostring(act.Tier or "Easy")
local prog=tonumber(act.Progress) or 0
local targ=tonumber(act.Target) or 1
local desc=DailyQuestUtil.Describe(act)
local gems,coins=DailyQuestUtil.QuestReward(act)
local islName="Any Island"
if type(act.IslandId)=="string" and act.IslandId~="" then
local islCat=Catalog.Island.GetById(act.IslandId)
islName=(islCat and islCat.name) or act.IslandId
end
DailyHeaderLabel.Text=string.format(
"Active [%s]: %d / %d  •  Today: %d / %d",
tier,prog,targ,doneToday,deckTotal
)
DailyBodyLabel.Text=string.format(
"Task: %s\nIsland: %s • Reward: +%d Gems, +%s Coins (Concurrent)",
desc,islName,tonumber(gems) or 0,formatNumber(coins or 0)
)
elseif left<=0 then
DailyHeaderLabel.Text=string.format("Status: All %d Done!  •  Reset: %s",deckTotal,resetStr)
DailyBodyLabel.Text=string.format("Completed all %d Daily Quests for this cycle.\nWaiting for next 24h cycle reset.",deckTotal)
else
local skips=tonumber(dq.Skips) or 0
local bonusStr=(skips==0) and "Eligible (+25 Gems)" or ("Used Skips: " .. tostring(skips))
DailyHeaderLabel.Text=string.format("Status: Waiting Auto-Assign  •  Left: %d / %d",left,deckTotal)
DailyBodyLabel.Text=string.format(
"Server auto-assigns next Daily Quest.\nFull Clear Bonus: %s • Reset: %s",
bonusStr,resetStr
)
end
end)
end
local function stepAutoDailyQuest()
local cfgGuard=_G.AutoFishConfig
if ScriptCleanedUp or isDoingDailyStep or IsDoingQuest or IsSelling or (cfgGuard and type(cfgGuard._isRespawnBusy)=="function" and cfgGuard._isRespawnBusy()) or (cfgGuard and type(cfgGuard._isPlayerManagingInventoryOrUI)=="function" and cfgGuard._isPlayerManagingInventoryOrUI()) then
return
end
isDoingDailyStep=true
IsDoingQuest=true
task.spawn(function()
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
local dq=pd and pd.DailyQuest
if not dq or not hasActiveDaily(dq.Active) then
return
end
local act=dq.Active
if DailyQuestUtil.IsSkillGachaQuest(act) then
local curIsl=getCurrentPlayerIsland() or "island_starter"
if os.clock() < dailySkillGachaBackoffUntil then
if not (cfgGuard.AutoIslandQuest or cfgGuard.AutoRodQuest) and not isPlayerAtDailyFishingShore(curIsl) then
waitUntilFishingIdle(35)
local shorePos,outDir=findIslandShoreFishingSpot(curIsl)
local hrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if shorePos and outDir and hrp and _G.AutoFishConfig and _G.AutoFishConfig.AutoDailyQuest and _G.AutoFishConfig.Enabled then
local shoreCF=CFrame.lookAt(shorePos,shorePos + outDir)
StatusTextOverride="Moving to Shore for Coins..."
if smoothMoveTo(shorePos,1.2,nil,shoreCF) then
hrp.CFrame=shoreCF
hrp.AssemblyLinearVelocity=Vector3.zero
lastDailyShoreIsland=curIsl
lastDailyShorePos=shorePos
end
end
end
StatusTextOverride=nil
return
end
local estCost,estCredits=estimateDailySkillCost(pd)
local estCoin=tonumber(pd.Coin) or 0
if estCoin < estCost and estCredits<=0 then
if canSellForDailyGacha(pd,estCost) then
lastDailyGachaSellClock=os.clock()
IsDoingQuest=false
performSellAll(false)
return
end
if not (cfgGuard.AutoIslandQuest or cfgGuard.AutoRodQuest) and not isPlayerAtDailyFishingShore(curIsl) then
waitUntilFishingIdle(35)
local shorePos,outDir=findIslandShoreFishingSpot(curIsl)
local hrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if shorePos and outDir and hrp and _G.AutoFishConfig and _G.AutoFishConfig.AutoDailyQuest and _G.AutoFishConfig.Enabled then
local shoreCF=CFrame.lookAt(shorePos,shorePos + outDir)
StatusTextOverride="Moving to Shore for Coins..."
if smoothMoveTo(shorePos,1.2,nil,shoreCF) then
hrp.CFrame=shoreCF
hrp.AssemblyLinearVelocity=Vector3.zero
lastDailyShoreIsland=curIsl
lastDailyShorePos=shorePos
end
end
end
StatusTextOverride=nil
return
end
waitUntilFishingIdle(35)
local attempts=0
local stagnantPulls=0
while _G.AutoFishConfig and _G.AutoFishConfig.AutoDailyQuest do
pd=PlayerDataV2Controller:Fetch()
act=pd and pd.DailyQuest and pd.DailyQuest.Active
if not (act and hasActiveDaily(act) and DailyQuestUtil.IsSkillGachaQuest(act)) then
break
end
local prog=tonumber(act.Progress) or 0
local targ=tonumber(act.Target) or 1
if prog>=targ then
break
end
local maxAttempts=math.max(3,(targ - prog) + 2)
if attempts>=maxAttempts then
dailySkillGachaBackoffUntil=os.clock() + 45
break
end
local cost,credits=estimateDailySkillCost(pd)
local curCoin=(pd and tonumber(pd.Coin)) or 0
if curCoin < cost and credits==0 then
if canSellForDailyGacha(pd,cost) then
lastDailyGachaSellClock=os.clock()
IsDoingQuest=false
performSellAll(false)
return
end
if not (cfgGuard.AutoIslandQuest or cfgGuard.AutoRodQuest) then
local curIslNow=getCurrentPlayerIsland() or "island_starter"
if not isPlayerAtDailyFishingShore(curIslNow) then
local shorePos,outDir=findIslandShoreFishingSpot(curIslNow)
local hrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if shorePos and outDir and hrp then
local shoreCF=CFrame.lookAt(shorePos,shorePos + outDir)
StatusTextOverride="Moving to Shore for Coins..."
smoothMoveTo(shorePos,1.2,nil,shoreCF)
hrp.CFrame=shoreCF
hrp.AssemblyLinearVelocity=Vector3.zero
lastDailyShoreIsland=curIslNow
lastDailyShorePos=shorePos
end
end
end
break
end
StatusTextOverride=string.format("Daily Skill Roll (%d/%d)...",prog + 1,targ)
dailySkillReqId += 1
attempts += 1
local pullRes=SkillGachaCtrl.Pull:Fire("Coin",1,dailySkillReqId)
task.wait(0.45)
refreshDailyStatusBox()
local afterPd=PlayerDataV2Controller:Fetch()
local afterAct=afterPd and afterPd.DailyQuest and afterPd.DailyQuest.Active
local afterProg=(afterAct and tonumber(afterAct.Progress)) or prog
if (type(pullRes)=="table" and pullRes.ok==false) or (afterAct and hasActiveDaily(afterAct) and afterProg<=prog) then
stagnantPulls += 1
if stagnantPulls>=2 or (type(pullRes)=="table" and pullRes.ok==false) then
dailySkillGachaBackoffUntil=os.clock() + 45
break
end
else
stagnantPulls=0
end
end
StatusTextOverride=nil
return
end
if cfgGuard.AutoIslandQuest or cfgGuard.AutoRodQuest then
return
end
local targetIsland=act.IslandId
if type(targetIsland)=="string" and targetIsland~="" and isIslandUnlocked(pd,targetIsland) then
if not isPlayerAtDailyFishingShore(targetIsland) then
waitUntilFishingIdle(35)
_R.tryFastTravelToIsland(targetIsland,pd)
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if hrp then
local islCat=Catalog.Island.GetById(targetIsland)
local islName=(islCat and islCat.name) or targetIsland
StatusTextOverride="Moving to " .. islName .. "..."
notify("Daily Quest Travel","Moving to " .. islName .. " Shore...",4)
local shorePos,outDir=findIslandShoreFishingSpot(targetIsland)
if shorePos and outDir and _G.AutoFishConfig and _G.AutoFishConfig.AutoDailyQuest and _G.AutoFishConfig.Enabled then
local shoreCF=CFrame.lookAt(shorePos,shorePos + outDir)
if smoothMoveTo(shorePos,1.2,nil,shoreCF) then
hrp.CFrame=shoreCF
hrp.AssemblyLinearVelocity=Vector3.zero
lastDailyShoreIsland=targetIsland
lastDailyShorePos=shorePos
task.wait(0.3)
end
end
end
StatusTextOverride=nil
end
end
end)
StatusTextOverride=nil
IsDoingQuest=false
isDoingDailyStep=false
refreshDailyStatusBox()
end)
end
local DailyQuestCard=createSectionCard(TabQuest.Right,"Daily Quest","daily_star",true)
AutoDailyQuestToggleAPI=DailyQuestCard:AddToggle("Auto Daily Quest",_G.AutoFishConfig.AutoDailyQuest,function(val)
_G.AutoFishConfig.AutoDailyQuest=val
if val then
refreshRodQuestStatusBox()
_G.AutoFishConfig.Enabled=true
_G.AutoFishConfig.AutoCast=true
_G.AutoFishConfig.AutoFirstPull=true
_G.AutoFishConfig.AutoReelClick=true
_G.AutoFishConfig.AutoQTE=true
_G.AutoFishConfig.AutoSkill=true
if AutoFishToggleAPI then AutoFishToggleAPI:UpdateState(true,false) end
if AutoCastToggleAPI then AutoCastToggleAPI:UpdateState(true,false) end
if AutoMiniGameToggleAPI then AutoMiniGameToggleAPI:UpdateState(true,false) end
if AutoSkillToggleAPI then AutoSkillToggleAPI:UpdateState(true,false) end
lastDailyCheckClock=0
refreshDailyStatusBox()
if isDailyQuestPriorityActive() then
task.spawn(stepAutoDailyQuest)
end
else
if type(_G.AutoFishConfig._abortMovement)=="function" then
_G.AutoFishConfig._abortMovement()
end
StatusTextOverride=nil
LastQuestStepTime=0
refreshDailyStatusBox()
refreshRodQuestStatusBox()
end
end)
DailyQuestCard:AddButtonRow("Refresh Daily",function()
lastDailyCheckClock=0
refreshDailyStatusBox()
notify("Daily Quest","Refreshed Daily Quest status.",3)
end,"Skip Daily (Gem)",function()
task.spawn(function()
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
local act=pd and pd.DailyQuest and pd.DailyQuest.Active
if not (act and hasActiveDaily(act)) then
notify("Daily Quest","No active Daily Quest to skip.",3)
return
end
if DailyQuestPackets and DailyQuestPackets.Action and type(DailyQuestPackets.Action.Fire)=="function" then
local ok,msg=DailyQuestPackets.Action:Fire("skip",act.Template,tonumber(act.AcceptedAt) or 0)
if ok then
lastDailyShoreIsland=nil
lastDailyShorePos=nil
notify("Daily Quest Skipped","Skipped current Daily Quest.",3)
elseif msg then
notify("Daily Quest",tostring(msg),3)
end
end
refreshDailyStatusBox()
end)
end)
end)
DailyHeaderLabel,DailyBodyLabel=DailyQuestCard:AddInfoParagraph(
"Status: Scanning...",
"Checking daily quest progress..."
)
if DailyQuestPackets.Completed and DailyQuestPackets.Completed.OnClientEvent then
table.insert(Connections,DailyQuestPackets.Completed.OnClientEvent:Connect(function(gems,coins)
lastDailyShoreIsland=nil
lastDailyShorePos=nil
lastDailyCheckClock=0
notify(
"Daily Quest Completed!",
string.format("Reward: +%d Gems, +%s Coins!",tonumber(gems) or 0,formatNumber(coins or 0)),
5
)
task.delay(0.3,refreshDailyStatusBox)
end))
end
table.insert(Connections,RunService.Heartbeat:Connect(function()
local now=os.clock()
if now - lastDailyCheckClock < 1.2 then
return
end
lastDailyCheckClock=now
refreshDailyStatusBox()
refreshRodQuestStatusBox()
local cfg=_G.AutoFishConfig
local bossOrRaidBusy=(type(cfg and cfg._isBossOrRaidBusy)=="function") and cfg._isBossOrRaidBusy() or false
if cfg and cfg.Enabled and cfg.AutoDailyQuest and not bossOrRaidBusy and not isDoingDailyStep and not IsDoingQuest and not IsSelling then
local pd=PlayerDataV2Controller:Fetch()
local dq=pd and pd.DailyQuest
if dq then
local nowUnix=os.time()
local hasAct=hasActiveDaily(dq.Active)
local left=(DailyQuestUtil.QuestsLeft and DailyQuestUtil.QuestsLeft(dq,nowUnix)) or 0
local deckTotal=(DailyQuestUtil.DeckSize and DailyQuestUtil.DeckSize()) or 10
if not hasAct and left<=0 then
local curResetAt=(_R.gameDay and type(_R.gameDay.NextReset)=="function" and _R.gameDay.NextReset(nowUnix)) or (nowUnix + 3600)
if curResetAt~=lastNotifiedDailyDoneResetAt then
lastNotifiedDailyDoneResetAt=curResetAt
notify(string.format("Daily Quests Done (%d/%d)",deckTotal,deckTotal),"Completed all Daily Quests for today! Standby until next 24h reset.",5)
LastQuestStepTime=0
refreshDailyStatusBox()
refreshRodQuestStatusBox()
end
elseif hasAct and isDailyQuestPriorityActive(pd) then
if DailyQuestUtil.IsSkillGachaQuest(dq.Active) then
local estCost,estCredits=estimateDailySkillCost(pd)
local estCoin=tonumber(pd.Coin) or 0
local curIsl=getCurrentPlayerIsland() or "island_starter"
if (os.clock()>=dailySkillGachaBackoffUntil and (estCoin>=estCost or estCredits > 0 or canSellForDailyGacha(pd,estCost)))
or (not (cfg.AutoIslandQuest or cfg.AutoRodQuest) and not isPlayerAtDailyFishingShore(curIsl))
then
stepAutoDailyQuest()
end
elseif type(dq.Active.IslandId)=="string" and dq.Active.IslandId~="" then
if not isPlayerAtDailyFishingShore(dq.Active.IslandId) then
stepAutoDailyQuest()
end
end
end
end
end
end))
task.defer(refreshDailyStatusBox)
end)()
;(function()
local TabRaidBoss=_G.AutoFishConfig._tabRaidBoss
if not TabRaidBoss then
return
end
local RaidController=nil
local BossRegionController=nil
local EventController=nil
local IslandRegionController=nil
pcall(function() RaidController=Client.GetController("RaidController") end)
pcall(function() BossRegionController=Client.GetController("BossRegionController") end)
pcall(function() EventController=Client.GetController("EventController") end)
pcall(function() IslandRegionController=Client.GetController("IslandRegionController") end)
local RaidConfig=require(ReplicatedStorage.Data.Config.RaidConfig)
local RaidEnums=require(ReplicatedStorage.Data.Enums.RaidEnums)
local RaidPackets=require(ReplicatedStorage.Data.Packets.RaidPackets)
local raidWindow=require(ReplicatedStorage.Shared.Lib.raidWindow)
local BossSpawnerFX=require(ReplicatedStorage.Shared.Lib.BossSpawnerFX)
local SuperBossConfig=require(ReplicatedStorage.Data.Config.SuperBossConfig)
local SuperBossEnums=require(ReplicatedStorage.Data.Enums.SuperBossEnums)
local SuperBossPackets=require(ReplicatedStorage.Data.Packets.SuperBossPackets)
local QuestFishRules=require(ReplicatedStorage.Shared.Lib.QuestFishRules)
local CastMapGuard=require(ReplicatedStorage.Shared.Lib.CastMapGuard)
local WaterBody=require(ReplicatedStorage.Shared.WaterBody)
local Phase=RaidEnums.Phase
local Status=RaidEnums.Status
local CelestialCfg=SuperBossConfig.Bosses and SuperBossConfig.Bosses.celestial_rainbow
local RaidToggleAPI=nil
local RaidTicketToggleAPI=nil
local WorldBossToggleAPI=nil
local SuperBossToggleAPI=nil
local SummonSuperBossToggleAPI=nil
local RaidHeaderLbl,RaidBodyLbl=nil,nil
local BossHeaderLbl,BossBodyLbl=nil,nil
local isDoingRaidOrBossStep=false
local lastRaidBossTick=0
local lastFullBossStreamScan=0
local lastSuperBossStreamScan=0
local lastRaidBossActionFailAt=0
local raidJoinBackoffUntil=0
local raidExchangeBackoffUntil=0
local superSummonBackoffUntil=0
local raidJoinFailStreak=0
local raidExchangeFailStreak=0
local superSummonFailStreak=0
local bossMoveFailStreaks={}
local invalidBossRegions={}
local currentBossTarget=nil
local currentRaidSpotPart=nil
local lastRaidStandSpotPart=nil
local lastRaidStandPos=nil
local lastRaidFishLeft=0
local lastRaidStartedIsland=0
local takenRaidSpots={}
local lastSuperBossSpawnSignalAt=-math.huge
local lastTicketFarmIsland=nil
local lastBossWeatherKey=""
local checkedBossIslandsForWeather={}
local bossLockedIslandForWeather=nil
local BOSS_REGION_COORDS={
{ island="island_starter",idx="1",id="boss_region_starter_1",name="Shallow Verge",pos=Vector3.new(67.52,2.25,269.42),shorePos=Vector3.new(30.5,11.0,333.5),half=60 },
{ island="island_starter",idx="2",id="boss_region_starter_2",name="Driftwood Shoal",pos=Vector3.new(-352.84,2.25,473.65),shorePos=Vector3.new(-278.8,9.5,473.6),half=60 },
{ island="island_jungle",idx="1",id="boss_region_jungle_1",name="Mangrove Hollow",pos=Vector3.new(-1091.85,2.25,-132.84),shorePos=Vector3.new(-1152.5,10.6,-97.8),half=60 },
{ island="island_jungle",idx="2",id="boss_region_jungle_2",name="Verdant Basin",pos=Vector3.new(-1554.56,2.25,-279.32),shorePos=Vector3.new(-1488.8,10.4,-255.4),half=60 },
{ island="island_desert",idx="1",id="boss_region_desert_1",name="Sunken Oasis",pos=Vector3.new(228.62,2.25,-1189.36),shorePos=Vector3.new(199.2,13.6,-1206.4),half=60 },
{ island="island_desert",idx="2",id="boss_region_desert_2",name="Mirage Flats",pos=Vector3.new(-155.33,2.25,-962.73),shorePos=Vector3.new(-86.4,10.1,-950.6),half=60 },
{ island="island_snow",idx="1",id="boss_region_snow_1",name="Glacier Rift",pos=Vector3.new(1104.65,2.01,-406.13),shorePos=Vector3.new(1178.7,9.4,-406.1),half=60 },
{ island="island_snow",idx="2",id="boss_region_snow_2",name="Frostbound Strait",pos=Vector3.new(1478.24,2.25,-116.31),shorePos=Vector3.new(1445.2,9.9,-173.5),half=60 },
{ island="island_volcano",idx="1",id="boss_region_volcano_1",name="Cinder Trench",pos=Vector3.new(2281.62,2.25,1091.14),shorePos=Vector3.new(2220.6,12.0,1101.9),half=60 },
{ island="island_volcano",idx="2",id="boss_region_volcano_2",name="Emberflow Caldera",pos=Vector3.new(1828.81,2.25,963.03),shorePos=Vector3.new(1804.9,8.9,1028.8),half=60 },
{ island="island_fossil",idx="1",id="boss_region_fossil_1",name="Bonebed Abyss",pos=Vector3.new(-1185.35,2.26,2571.55),shorePos=Vector3.new(-1128.2,9.2,2604.6),half=60 },
{ island="island_fossil",idx="2",id="boss_region_fossil_2",name="Petrified Depths",pos=Vector3.new(-646.58,2.25,2157.41),shorePos=Vector3.new(-585.5,10.5,2168.2),half=60 },
}
local SUPER_BOSS_COORDS={
{ island="island_lotus",idx="1",id="super_boss_lotus_1",name="Lotus Sanctuary 1",pos=Vector3.new(869.43,24.24,2604.75),shorePos=Vector3.new(950.2,23.9,2619.0),half=90,isSuper=true },
{ island="island_lotus",idx="2",id="super_boss_lotus_2",name="Lotus Sanctuary 2",pos=Vector3.new(1081.10,12.45,2312.66),shorePos=Vector3.new(1107.8,11.9,2386.0),half=90,isSuper=true },
{ island="island_lotus",idx="3",id="super_boss_lotus_3",name="Lotus Sanctuary 3",pos=Vector3.new(1428.96,24.57,2590.36),shorePos=Vector3.new(1375.3,23.9,2621.4),half=90,isSuper=true },
}
local WEATHER_BOSS_INFO={
weather_rainbow_rain={ fishId="dragon_koi",name="Dragon Koi",gems=30,weatherName="Rainbow Rain" },
weather_snowfall={ fishId="kun_version_1",name="Kun Version 1",gems=50,weatherName="Snowfall" },
weather_blood_moon={ fishId="halangu_true_form",name="HaLaNgu True Form",gems=100,weatherName="Blood Moon" },
weather_thunderstorm={ fishId="halangu_awakened",name="HaLaNgu Awakened",gems=200,weatherName="Thunderstorm" },
weather_void_storm={ fishId="kun_version_2",name="Kun Version 2",gems=500,weatherName="Void Storm" },
}
local RAID_TICKET_NPC_POS=Vector3.new(1395.36,27.56,-280.70)
local RAID_PAD_POSITIONS={
Vector3.new(1360.81,27.77,-292.17),
Vector3.new(1382.25,27.77,-261.96),
Vector3.new(1361.37,27.23,-247.71),
Vector3.new(1339.24,27.37,-276.61),
}
local RAINBOW_CRAFTER_NPC_POS=Vector3.new(1010.85,28.84,2691.31)
local SUPER_BOSS_SUMMONER_NPC_POS=Vector3.new(982.44,24.29,2634.70)
if FishingPackets and FishingPackets.FishCast and FishingPackets.FishCast._kvkHooked then
pcall(function()
if type(FishingPackets.FishCast._kvkOrigFire)=="function" then
FishingPackets.FishCast.Fire=FishingPackets.FishCast._kvkOrigFire
elseif debug and type(debug.getupvalues)=="function" then
local uvs=debug.getupvalues(FishingPackets.FishCast.Fire)
for _,uv in pairs(uvs or {}) do
if type(uv)=="function" and uv~=FishingPackets.FishCast.Fire then
FishingPackets.FishCast.Fire=uv
break
end
end
end
FishingPackets.FishCast._kvkHooked=nil
end)
end
local consecutiveCastFails=0
if FishingPackets and FishingPackets.FishReset and FishingPackets.FishReset.OnClientEvent then
table.insert(Connections,FishingPackets.FishReset.OnClientEvent:Connect(function(reason)
local rStr=tostring(reason or "")
if string.find(rStr,"RaidSpotTaken") or string.find(rStr,"RaidNoSpot") or reason==6 or reason==7 then
if currentRaidSpotPart then
takenRaidSpots[currentRaidSpotPart]=os.clock() + 8
currentRaidSpotPart=nil
end
elseif string.find(rStr,"Swimming") then
pcall(function()
if SwimmingController then
if SwimmingController.Object then
SwimmingController.Object.Enabled=false
end
SwimmingController:SetSwimming(false)
if SwimmingController.SwimStateChanged and type(SwimmingController.SwimStateChanged.Fire)=="function" then
SwimmingController.SwimStateChanged:Fire(false)
end
end
LocalPlayer:SetAttribute("swimstate","none")
end)
elseif string.find(rStr,"Seated") then
pcall(function()
local hum=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
if hum then
hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,true)
hum.Jump=true
hum:ChangeState(Enum.HumanoidStateType.Jumping)
hum.Sit=false
end
end)
elseif string.find(rStr,"CastFailed") or string.find(rStr,"InvalidTarget") or string.find(rStr,"TooFar") or string.find(rStr,"MapBlocked") then
consecutiveCastFails += 1
if consecutiveCastFails>=2 then
consecutiveCastFails=0
if currentRaidSpotPart then
takenRaidSpots[currentRaidSpotPart]=os.clock() + 6
currentRaidSpotPart=nil
end
pcall(function()
if SwimmingController then
SwimmingController:SetSwimming(false)
if SwimmingController.SwimStateChanged and type(SwimmingController.SwimStateChanged.Fire)=="function" then
SwimmingController.SwimStateChanged:Fire(false)
end
end
local hrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if hrp and not (_G.AutoFishConfig and type(_G.AutoFishConfig._isInRaidInstance)=="function" and _G.AutoFishConfig._isInRaidInstance()) then
local look=Vector3.new(hrp.CFrame.LookVector.X,0,hrp.CFrame.LookVector.Z)
if look.Magnitude > 0.01 then
local ang=math.atan2(look.Z,look.X) + math.rad(12)
local newDir=Vector3.new(math.cos(ang),0,math.sin(ang))
hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position + newDir)
end
end
end)
end
end
end))
end
if FishingPackets and FishingPackets.FishWaitingAck and FishingPackets.FishWaitingAck.OnClientEvent then
table.insert(Connections,FishingPackets.FishWaitingAck.OnClientEvent:Connect(function()
consecutiveCastFails=0
end))
end
if BossRegionController and BossRegionController.BossSpawnSound and BossRegionController.BossSpawnSound.OnClientEvent then
table.insert(Connections,BossRegionController.BossSpawnSound.OnClientEvent:Connect(function()
lastFullBossStreamScan=0
lastBossWeatherKey=""
table.clear(checkedBossIslandsForWeather)
table.clear(bossMoveFailStreaks)
table.clear(invalidBossRegions)
bossLockedIslandForWeather=nil
notify("World Boss Spawned!","A World Boss has appeared! Scanning Boss Regions...",5)
end))
end
if BossRegionController and BossRegionController.BossSpawnClaimed and BossRegionController.BossSpawnClaimed.OnClientEvent then
table.insert(Connections,BossRegionController.BossSpawnClaimed.OnClientEvent:Connect(function(claimed)
if claimed then
currentBossTarget=nil
if _G.AutoFishConfig then
_G.AutoFishConfig._activeTargetCastSpot=nil
end
notify("World Boss Claimed","The World Boss for this weather has been caught/claimed.",4)
else
lastFullBossStreamScan=0
lastBossWeatherKey=""
table.clear(checkedBossIslandsForWeather)
table.clear(bossMoveFailStreaks)
table.clear(invalidBossRegions)
bossLockedIslandForWeather=nil
end
end))
end
if SuperBossPackets and SuperBossPackets.Spawned and SuperBossPackets.Spawned.OnClientEvent then
table.insert(Connections,SuperBossPackets.Spawned.OnClientEvent:Connect(function()
lastSuperBossSpawnSignalAt=os.clock()
lastSuperBossStreamScan=0
table.clear(bossMoveFailStreaks)
table.clear(invalidBossRegions)
notify("Celestial Rainbow Spawned!","Someone summoned Celestial Rainbow (+400 Gems) on Lotus Island!",6)
end))
end
local function isInRaidInstance(): boolean
if RaidController and type(RaidController._phase)=="number" and RaidController._phase>=Phase.Counting then
return true
end
if IslandRegionController and type(IslandRegionController.GetRaidRegionId)=="function" then
local rid=IslandRegionController:GetRaidRegionId()
if type(rid)=="string" and rid~="" then
return true
end
end
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if hrp and hrp.Position.X > 7000 then
return true
end
return false
end
_G.AutoFishConfig._isInRaidInstance=isInRaidInstance
local function formatTimerShort(sec: number?): string
local s=math.max(0,math.floor(tonumber(sec) or 0))
local h=math.floor(s / 3600)
local m=math.floor((s % 3600) / 60)
local rem=s % 60
if h > 0 then
return string.format("%dh %02dm",h,m)
end
return string.format("%02dm %02ds",m,rem)
end
local function getQuestReservedFishUids(pd): { [string]: boolean }
local reserved={}
local rqStatus=evaluateRodQuestStatus(pd)
local rqKeep=rqStatus and (rqStatus.allQueuedKeepSet or rqStatus.questKeepSet)
if type(rqKeep)=="table" then
for uid,v in pairs(rqKeep) do
if v then
reserved[uid]=true
end
end
end
local iqStatus=evaluateIslandQuestStatus(pd)
if iqStatus and not iqStatus.allUnlocked and type(iqStatus.questKeepSet)=="table" then
for uid,v in pairs(iqStatus.questKeepSet) do
if v then
reserved[uid]=true
end
end
end
return reserved
end
local function evaluateRaidTicketFish(pd)
pd=pd or PlayerDataV2Controller:Fetch()
local fishes=(pd and pd.Inventory and pd.Inventory.Fishes) or {}
local questReserved=getQuestReservedFishUids(pd)
local keepSet={}
local countsByIsland={}
local uidsByIsland={}
local firstMissingIsland=nil
local totalHave=0
local perIsland=(RaidConfig.Exchange and RaidConfig.Exchange.PerIsland) or 2
local exIslands=(RaidConfig.Exchange and RaidConfig.Exchange.Islands) or { "island_starter","island_jungle","island_desert","island_snow" }
for _,isl in ipairs(exIslands) do
local candidates={}
for uid,fish in pairs(fishes) do
if type(fish)=="table" and not fish.isHuge and not questReserved[uid] and qualifiesIslandFishIgnoreLock(fish,isl,"Legendary",nil) then
table.insert(candidates,{ uid=uid,fish=fish })
end
end
sortCandidatesCheapestFirst(candidates)
local kept=math.min(#candidates,perIsland)
countsByIsland[isl]=kept
uidsByIsland[isl]={}
totalHave += kept
for i=1,kept do
local u=candidates[i].uid
keepSet[u]=true
table.insert(uidsByIsland[isl],u)
end
if kept < perIsland and not firstMissingIsland then
firstMissingIsland=isl
end
end
return {
keepSet=keepSet,
countsByIsland=countsByIsland,
uidsByIsland=uidsByIsland,
firstMissingIsland=firstMissingIsland,
readyToExchange=(firstMissingIsland==nil),
totalHave=totalHave,
totalNeeded=perIsland * #exIslands,
}
end
_G.AutoFishConfig._getRaidTicketKeepSet=function(pd)
local info=evaluateRaidTicketFish(pd)
return info and info.keepSet or {}
end
local function evaluateSuperBossBaitFish(pd)
pd=pd or PlayerDataV2Controller:Fetch()
local fishes=(pd and pd.Inventory and pd.Inventory.Fishes) or {}
local questReserved=getQuestReservedFishUids(pd)
local keepSet={}
local uids={}
local speciesList=(CelestialCfg and CelestialCfg.recipe and QuestFishRules.SpeciesOf(CelestialCfg.recipe.islandId,CelestialCfg.recipe.rarity)) or {}
local haveSpecies=0
for _,fishId in ipairs(speciesList) do
local candidates={}
for uid,fish in pairs(fishes) do
if type(fish)=="table" and not fish.isHuge and not questReserved[uid] and fish.fishId==fishId then
table.insert(candidates,{ uid=uid,fish=fish })
end
end
sortCandidatesCheapestFirst(candidates)
if #candidates > 0 then
haveSpecies += 1
keepSet[candidates[1].uid]=true
table.insert(uids,candidates[1].uid)
end
end
return {
keepSet=keepSet,
uids=uids,
haveSpecies=haveSpecies,
totalSpecies=#speciesList,
readyToCraft=(#speciesList > 0 and haveSpecies>=#speciesList),
}
end
_G.AutoFishConfig._getSuperBossKeepSet=function(pd)
local info=evaluateSuperBossBaitFish(pd)
return info and info.keepSet or {}
end
local function getItemCount(pd,itemId: string): number
local items=pd and pd.Inventory and pd.Inventory.Items
if not items then
return 0
end
local entry=items[itemId]
if type(entry)=="number" then
return entry
elseif type(entry)=="table" then
return tonumber(entry.count or entry.Count or entry.amount) or 0
end
return 0
end
local function getRaidWindowStats(pd)
pd=pd or PlayerDataV2Controller:Fetch()
local raidData=(pd and pd.Raid) or { RunWindowStart=0,RunCount=0,RewardWindowStart=0,RewardCount=0,ExchangeWindowStart=0,ExchangeCount=0 }
local nowServer=workspace:GetServerTimeNow()
local maxRuns=RaidConfig.RewardsPerWindow or RaidConfig.RunsPerWindow or 3
local rewardUsed=raidWindow.Used(raidData.RewardWindowStart or 0,raidData.RewardCount or 0,nowServer)
local runUsed=raidWindow.Used(raidData.RunWindowStart or 0,raidData.RunCount or 0,nowServer)
local runsUsed=math.min(math.max(rewardUsed,runUsed),maxRuns)
local runsRemSec=raidWindow.Remaining(raidData.RewardWindowStart or raidData.RunWindowStart or 0,nowServer) or 0
local maxEx=RaidConfig.ExchangesPerWindow or 4
local exUsed=math.min(raidWindow.Used(raidData.ExchangeWindowStart or 0,raidData.ExchangeCount or 0,nowServer),maxEx)
local exRemSec=raidWindow.Remaining(raidData.ExchangeWindowStart or 0,nowServer) or 0
local tickets=getItemCount(pd,RaidConfig.TicketId or "raid_ticket")
local snowUnlocked=isIslandUnlocked(pd,RaidConfig.RequiredIsland or "island_snow")
return {
runsUsed=runsUsed,
runsMax=maxRuns,
runsRemSec=runsRemSec,
exUsed=exUsed,
exMax=maxEx,
exRemSec=exRemSec,
tickets=tickets,
snowUnlocked=snowUnlocked,
}
end
local function getSuperBossWindowStats(pd)
pd=pd or PlayerDataV2Controller:Fetch()
local sbData=(pd and pd.SuperBoss and CelestialCfg and pd.SuperBoss[CelestialCfg.id]) or { CraftWindowStart=0,CraftCount=0,JoinWindowStart=0,JoinCount=0 }
local nowServer=workspace:GetServerTimeNow()
local maxCrafts=(CelestialCfg and CelestialCfg.craftsPerWindow) or 5
local maxJoins=(CelestialCfg and (CelestialCfg.stealsPerWindow or CelestialCfg.joinsPerWindow)) or 3
local craftsUsed=math.min(raidWindow.Used(sbData.CraftWindowStart or 0,sbData.CraftCount or 0,nowServer),maxCrafts)
local joinsUsed=math.min(raidWindow.Used(sbData.JoinWindowStart or 0,sbData.JoinCount or 0,nowServer),maxJoins)
local baits=getItemCount(pd,(CelestialCfg and CelestialCfg.baitId) or "rainbow_fish_bait")
local lotusUnlocked=isIslandUnlocked(pd,"island_lotus")
return {
craftsUsed=craftsUsed,
maxCrafts=maxCrafts,
joinsUsed=joinsUsed,
maxJoins=maxJoins,
baits=baits,
lotusUnlocked=lotusUnlocked,
}
end
local function getActiveBossWeather()
local activeMap=EventController and (EventController._active_events or EventController.ActiveEvents)
if type(activeMap)~="table" then
return nil
end
for k,ev in pairs(activeMap) do
local evId=(type(ev)=="table" and ev.id) or (type(k)=="string" and k) or nil
if evId and WEATHER_BOSS_INFO[evId] then
return WEATHER_BOSS_INFO[evId],ev
end
end
return nil
end
local function isRegionPartBossActive(regionPart: BasePart?,isSuper: boolean?): boolean
if not (regionPart and regionPart:IsA("BasePart")) then
return false
end
local fx=BossSpawnerFX.GetForRegion(regionPart)
if not fx then
return false
end
if not BossSpawnerFX.IsActive(fx) then
return false
end
if isSuper then
for _,d in ipairs(fx:GetDescendants()) do
if (d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("PointLight")) and d.Enabled then
return true
end
end
return false
end
return true
end
local function findActiveBossTarget(allowStreamScan: boolean?,pdOverride)
local pd=pdOverride or PlayerDataV2Controller:Fetch()
if not pd then
return nil
end
local cfg=_G.AutoFishConfig
local wantWorldBoss=(cfg.AutoWorldBoss or cfg._questNeedsWorldBoss)==true
local wantSuperBoss=(cfg.AutoSuperBoss or cfg.AutoSummonSuperBoss or cfg._questNeedsSuperBoss)==true
local weatherBoss,weatherEv=getActiveBossWeather()
local bossClaimed=(BossRegionController and BossRegionController._claimed==true)
if not weatherBoss or bossClaimed then
lastBossWeatherKey=""
table.clear(checkedBossIslandsForWeather)
bossLockedIslandForWeather=nil
else
local wKey=tostring(weatherBoss.fishId) .. "_" .. tostring(type(weatherEv)=="table" and (weatherEv.started_at or weatherEv.expire_at) or "active")
if wKey~=lastBossWeatherKey then
lastBossWeatherKey=wKey
table.clear(checkedBossIslandsForWeather)
table.clear(bossMoveFailStreaks)
table.clear(invalidBossRegions)
bossLockedIslandForWeather=nil
end
end
if currentBossTarget then
if invalidBossRegions[currentBossTarget.id] then
currentBossTarget=nil
elseif currentBossTarget.isSuper then
if wantSuperBoss then
local lotus=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands") and workspace.World.Islands:FindFirstChild("island_lotus")
local sbFolder=lotus and lotus:FindFirstChild("SuperBoss")
local part=sbFolder and sbFolder:FindFirstChild(currentBossTarget.idx)
if part and isRegionPartBossActive(part,true) then
return currentBossTarget
end
end
currentBossTarget=nil
else
if wantWorldBoss and weatherBoss and not bossClaimed then
local isl=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands") and workspace.World.Islands:FindFirstChild(currentBossTarget.island)
local br=isl and isl:FindFirstChild("BossRegions")
local part=br and br:FindFirstChild(currentBossTarget.idx)
if not part or isRegionPartBossActive(part,false) then
currentBossTarget.bossInfo=weatherBoss
return currentBossTarget
end
end
currentBossTarget=nil
end
end
if wantWorldBoss and weatherBoss and not bossClaimed then
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
if islandsFolder then
local function checkStreamedBossRegions()
for _,entry in ipairs(BOSS_REGION_COORDS) do
if not invalidBossRegions[entry.id] then
local isl=islandsFolder:FindFirstChild(entry.island)
local br=isl and isl:FindFirstChild("BossRegions")
local part=br and br:FindFirstChild(entry.idx)
if part and isRegionPartBossActive(part,false) then
if isIslandUnlocked(pd,entry.island) then
currentBossTarget=table.clone(entry)
currentBossTarget.bossInfo=weatherBoss
return currentBossTarget
else
bossLockedIslandForWeather=entry.island
end
end
end
end
for _,islId in ipairs({ "island_starter","island_jungle","island_desert","island_snow","island_volcano","island_fossil" }) do
local isl=islandsFolder:FindFirstChild(islId)
local br=isl and isl:FindFirstChild("BossRegions")
local p1=br and br:FindFirstChild("1")
local p2=br and br:FindFirstChild("2")
if p1 and p2 and BossSpawnerFX.GetForRegion(p1) and BossSpawnerFX.GetForRegion(p2) then
if not isRegionPartBossActive(p1,false) and not isRegionPartBossActive(p2,false) then
checkedBossIslandsForWeather[islId]=true
end
end
end
return nil
end
local immediateHit=checkStreamedBossRegions()
if immediateHit then
return immediateHit
end
if allowStreamScan and not bossLockedIslandForWeather and (os.clock() - lastFullBossStreamScan>=6) then
lastFullBossStreamScan=os.clock()
for _,entry in ipairs(BOSS_REGION_COORDS) do
if not checkedBossIslandsForWeather[entry.island] then
local isl=islandsFolder:FindFirstChild(entry.island)
local br=isl and isl:FindFirstChild("BossRegions")
local part=br and br:FindFirstChild(entry.idx)
if not (part and BossSpawnerFX.GetForRegion(part)) then
safeRequestStream(entry.pos,3)
end
end
end
task.wait(0.15)
local hitAfterStream=checkStreamedBossRegions()
if hitAfterStream then
return hitAfterStream
end
local allUnlockedVerifiedEmpty=true
for _,islId in ipairs({ "island_starter","island_jungle","island_desert","island_snow","island_volcano","island_fossil" }) do
if isIslandUnlocked(pd,islId) and not checkedBossIslandsForWeather[islId] then
allUnlockedVerifiedEmpty=false
break
end
end
if allUnlockedVerifiedEmpty and not currentBossTarget and not bossLockedIslandForWeather then
bossLockedIslandForWeather="locked_island"
notify("World Boss Scanner",string.format("%s spawned on a locked island. Resuming farming!",weatherBoss.name),5)
end
end
end
end
if wantSuperBoss and isIslandUnlocked(pd,"island_lotus") then
local sbStats=getSuperBossWindowStats(pd)
if sbStats.joinsUsed < sbStats.maxJoins then
local islandsFolder=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Islands")
local lotus=islandsFolder and islandsFolder:FindFirstChild("island_lotus")
local sbFolder=lotus and lotus:FindFirstChild("SuperBoss")
if not sbFolder and allowStreamScan and (os.clock() - lastSuperBossSpawnSignalAt<=600) and (os.clock() - lastSuperBossStreamScan>=8) then
lastSuperBossStreamScan=os.clock()
for _,entry in ipairs(SUPER_BOSS_COORDS) do
safeRequestStream(entry.pos,3)
end
task.wait(0.15)
lotus=islandsFolder and islandsFolder:FindFirstChild("island_lotus")
sbFolder=lotus and lotus:FindFirstChild("SuperBoss")
end
if sbFolder then
for _,entry in ipairs(SUPER_BOSS_COORDS) do
if not invalidBossRegions[entry.id] then
local part=sbFolder:FindFirstChild(entry.idx)
if part and isRegionPartBossActive(part,true) then
currentBossTarget=table.clone(entry)
currentBossTarget.bossInfo={ fishId="celestial_rainbow",name="Celestial Rainbow",gems=400,weatherName="SuperBoss Summon" }
return currentBossTarget
end
end
end
end
end
end
return nil
end
local function shouldActivelyTravelForRaidTickets(pd,tInfo): boolean
local cfg=_G.AutoFishConfig
if tInfo and tInfo.readyToExchange then
local needJoinBackoff=cfg and (cfg.AutoRaidDungeon or cfg._questNeedsGems) and hasMinimumRaidRod(pd)
return os.clock()>=raidExchangeBackoffUntil and (not needJoinBackoff or os.clock()>=raidJoinBackoffUntil)
end
if not cfg then
return false
end
if cfg.AutoIslandQuest then
local iq=evaluateIslandQuestStatus(pd)
if iq and not iq.allUnlocked then
return false
end
end
if cfg.AutoRodQuest then
local rq=evaluateRodQuestStatus(pd)
if rq and not rq.allSelectedOwned and rq.canRunNow and not (rq.allObjectivesDone and not rq.hasEnoughGem) then
return false
end
end
if cfg._questNeedsGems then
return true
end
return true
end
local function isBossOrRaidPriorityActive(pdOverride): boolean
local cfg=_G.AutoFishConfig
if not cfg then
return false
end
if isInRaidInstance() then
return true
end
local pd=pdOverride or PlayerDataV2Controller:Fetch()
if not pd then
return false
end
if cfg.AutoIslandQuest then
local iq=evaluateIslandQuestStatus(pd)
if iq and not iq.allUnlocked and (iq.readyToCollectFlower or iq.waitingSnowFlowerWeather) then
return false
end
end
if cfg.AutoWorldBoss or cfg.AutoSuperBoss or cfg.AutoSummonSuperBoss or cfg._questNeedsWorldBoss or cfg._questNeedsSuperBoss then
local bTarget=findActiveBossTarget(false,pd)
if bTarget then
return true
end
end
if cfg.AutoRaidDungeon or cfg.AutoFarmRaidTicket or cfg._questNeedsGems then
local rStats=getRaidWindowStats(pd)
if rStats.snowUnlocked then
local canEnterRaid=(cfg.AutoRaidDungeon or cfg._questNeedsGems) and hasMinimumRaidRod(pd) and (rStats.runsUsed < rStats.runsMax)
if canEnterRaid and rStats.tickets > 0 and os.clock()>=raidJoinBackoffUntil then
return true
end
if (cfg.AutoFarmRaidTicket or (canEnterRaid and cfg._questNeedsGems)) and rStats.exUsed < rStats.exMax then
local tInfo=evaluateRaidTicketFish(pd)
if shouldActivelyTravelForRaidTickets(pd,tInfo) then
return true
end
end
end
end
return false
end
_G.AutoFishConfig._isBossOrRaidBusy=isBossOrRaidPriorityActive
local function getActiveRaidSlotModel(): Model?
local raidSlots=workspace:FindFirstChild("RaidSlots")
if not raidSlots then
return nil
end
local slotIdx=RaidController and tonumber(RaidController._slot) or 0
if slotIdx and slotIdx>=1 and slotIdx<=4 then
local m=raidSlots:FindFirstChild("Slot" .. tostring(slotIdx))
if m then
return m
end
end
if IslandRegionController and type(IslandRegionController.GetRaidRegionId)=="function" then
local rid=IslandRegionController:GetRaidRegionId()
local n=string.match(tostring(rid or ""),"(%d+)")
if n then
local m=raidSlots:FindFirstChild("Slot" .. n)
if m then
return m
end
end
end
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if hrp and hrp.Position.X > 7000 then
local bestSlot=nil
local bestDist=math.huge
for _,slot in ipairs(raidSlots:GetChildren()) do
local ind1=slot:FindFirstChild("Indicators") and slot.Indicators:FindFirstChild("1")
if ind1 and ind1:IsA("BasePart") then
local d=math.abs(hrp.Position.X - ind1.Position.X)
if d < bestDist then
bestDist=d
bestSlot=slot
end
end
end
return bestSlot
end
return nil
end
local function findRaidSpotShoreStandPos(slotModel: Model,islandIdx: number,spotPos: Vector3): (Vector3,number)
local islModel=slotModel:FindFirstChild(tostring(islandIdx))
local indPart=slotModel:FindFirstChild("Indicators") and slotModel.Indicators:FindFirstChild(tostring(islandIdx))
local indPos=(indPart and indPart:IsA("BasePart") and indPart.Position) or (spotPos + Vector3.new(0,8,35))
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
local pPos=(hrp and hrp.Position) or indPos
local rp=RaycastParams.new()
rp.FilterType=Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances=islModel and { islModel } or { slotModel }
rp.RespectCanCollide=true
local spawnersFolder=slotModel:FindFirstChild("Spawners")
local regionModel=slotModel:FindFirstChild("Region")
local npcsFolder=slotModel:FindFirstChild("NPCs")
local function probeDryGroundAt(tx: number,tz: number)
for _,startY in ipairs({ 26,44 }) do
local hit=workspace:Raycast(Vector3.new(tx,startY,tz),Vector3.new(0,-(startY - 2),0),rp)
if hit and hit.Instance and hit.Instance.CanCollide and hit.Normal.Y>=0.48 then
if not (spawnersFolder and hit.Instance:IsDescendantOf(spawnersFolder))
and not (regionModel and hit.Instance:IsDescendantOf(regionModel))
and not (npcsFolder and hit.Instance:IsDescendantOf(npcsFolder))
then
local hy=hit.Position.Y
if hy>=5.0 and hy<=34.0 then
return hit
end
end
end
end
return nil
end
local otherSpotPositions={}
local fSpotsFolder=(islModel and islModel:FindFirstChild("FishSpots")) or slotModel:FindFirstChild("FishSpots")
if fSpotsFolder then
local nowT=os.clock()
for _,ch in ipairs(fSpotsFolder:GetDescendants()) do
if ch:IsA("BasePart") and ((ch.Parent and ch.Parent.Name=="FishSpots") or ch.Name=="rarity_part") then
local exp=takenRaidSpots[ch]
if (not exp or nowT>=exp) and (ch.Position - spotPos).Magnitude > 4 and (ch.Position - indPos).Magnitude<=520 then
table.insert(otherSpotPositions,ch.Position)
end
end
end
end
local toInd=Vector3.new(indPos.X - spotPos.X,0,indPos.Z - spotPos.Z)
local baseAng=(toInd.Magnitude > 0.1) and math.atan2(toInd.Z,toInd.X) or 0
local bestStand=nil
local bestScore=math.huge
for _,dist in ipairs({ 35,33,37,31,39,29,41,44,27,48,52,24,56,60 }) do
for _,degOff in ipairs({ 0,-15,15,-30,30,-45,45,-60,60,-75,75,-90,90,-110,110,-135,135,-160,160,180 }) do
local ang=baseAng + math.rad(degOff)
local tx=spotPos.X + math.cos(ang) * dist
local tz=spotPos.Z + math.sin(ang) * dist
local hit=probeDryGroundAt(tx,tz)
if hit then
local standPos=hit.Position + Vector3.new(0,3.0,0)
local castOrigin=standPos + Vector3.new(0,1.5,0)
local castTarget=Vector3.new(spotPos.X,math.max(spotPos.Y + 2.5,4.5),spotPos.Z)
local losHit=workspace:Raycast(castOrigin,castTarget - castOrigin,rp)
local losBlocked=(losHit~=nil and (losHit.Position - castOrigin).Magnitude < (dist - 8))
local multiCoverCount=0
if not losBlocked then
for _,oPos in ipairs(otherSpotPositions) do
local od=Vector3.new(oPos.X - standPos.X,0,oPos.Z - standPos.Z).Magnitude
if od>=18 and od<=60 then
multiCoverCount += 1
end
end
end
local walkDist=Vector3.new(standPos.X - pPos.X,0,standPos.Z - pPos.Z).Magnitude
local castPenalty=math.abs(dist - 35) * 1.8
local lowPenalty=(hit.Position.Y < 5.6) and 45 or 0
local highCliffPenalty=(islandIdx < 6 and hit.Position.Y > 14.5) and ((hit.Position.Y - 14.5) * 25 + 120) or 0
local blockPenalty=losBlocked and 220 or 0
local multiCoverBonus=math.min(multiCoverCount,4) * 14
local score=walkDist + castPenalty + lowPenalty + highCliffPenalty + blockPenalty - multiCoverBonus
if score < bestScore then
bestScore=score
bestStand=standPos
end
end
end
end
if bestStand then
return bestStand,bestScore
end
return indPos + Vector3.new(0,3.0,0),999
end
_G.AutoFishConfig._findRaidSpotShoreStandPos=findRaidSpotShoreStandPos
local function findNearestRaidFishSpot(slotModel: Model,islandIdx: number): BasePart?
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
local myPos=(hrp and hrp.Position) or Vector3.zero
local indPart=slotModel:FindFirstChild("Indicators") and slotModel.Indicators:FindFirstChild(tostring(islandIdx))
local refPos=(indPart and indPart:IsA("BasePart") and indPart.Position) or myPos
local now=os.clock()
if currentRaidSpotPart and currentRaidSpotPart.Parent and currentRaidSpotPart:IsDescendantOf(slotModel) then
local exp=takenRaidSpots[currentRaidSpotPart]
if not exp or now>=exp then
if (currentRaidSpotPart.Position - refPos).Magnitude<=520 then
return currentRaidSpotPart
end
end
end
local candidates={}
local function collectFromContainer(container: Instance?,ignoreTaken: boolean?)
if not container then
return
end
for _,ch in ipairs(container:GetDescendants()) do
if ch:IsA("BasePart") then
local isSpot=(ch.Parent and ch.Parent.Name=="FishSpots")
or ch.Name=="rarity_part"
or (ch:FindFirstChild("Attachment") and (
ch.Attachment:FindFirstChild("snhine")
or ch.Attachment:FindFirstChild("3dray")
or ch.Attachment:FindFirstChild("burst")
)~=nil)
if isSpot then
local exp=takenRaidSpots[ch]
if (ignoreTaken or not exp or now>=exp) and (ch.Position - refPos).Magnitude<=520 then
table.insert(candidates,ch)
end
end
end
end
end
local islModel=slotModel:FindFirstChild(tostring(islandIdx))
if islModel and islModel:FindFirstChild("FishSpots") then
collectFromContainer(islModel.FishSpots,false)
end
if #candidates==0 and slotModel:FindFirstChild("FishSpots") then
collectFromContainer(slotModel.FishSpots,false)
end
if #candidates==0 then
collectFromContainer(slotModel,false)
end
if #candidates==0 then
table.clear(takenRaidSpots)
if slotModel:FindFirstChild("FishSpots") then
collectFromContainer(slotModel.FishSpots,true)
else
collectFromContainer(slotModel,true)
end
end
local bestPart=nil
local bestCombinedScore=math.huge
for _,p in ipairs(candidates) do
local d=(p.Position - myPos).Magnitude
local _,shoreScore=findRaidSpotShoreStandPos(slotModel,islandIdx,p.Position)
local combined=d * 0.55 + (shoreScore or 0) * 0.45
if combined < bestCombinedScore then
bestCombinedScore=combined
bestPart=p
end
end
currentRaidSpotPart=bestPart
return bestPart
end
local function refreshRaidAndBossStatusBoxes()
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
if not pd then
return
end
if RaidHeaderLbl and RaidBodyLbl then
local rStats=getRaidWindowStats(pd)
local tInfo=evaluateRaidTicketFish(pd)
local phase=RaidController and tonumber(RaidController._phase) or Phase.Waiting
local started=RaidController and tonumber(RaidController._started) or 0
local done=RaidController and tonumber(RaidController._done) or 0
local fishLeft=RaidController and tonumber(RaidController._fishLeft) or 0
local fishTotal=RaidController and tonumber(RaidController._fishTotal) or 0
local endsAt=RaidController and tonumber(RaidController._endsAt) or 0
local remRunSec=math.max(0,endsAt - workspace:GetServerTimeNow())
if isInRaidInstance() and _G.AutoFishConfig then
_G.AutoFishConfig._lastRaidActiveClock=os.clock()
if phase~=Phase.Won and tonumber(pd.Gem) then
_G.AutoFishConfig._preRaidGems=tonumber(pd.Gem)
end
end
local hasRaidRod=hasMinimumRaidRod(pd)
local phaseLabel="Idle"
if phase==Phase.Counting then
phaseLabel=string.format("Pad Countdown (%ds)",math.ceil(remRunSec))
elseif phase==Phase.Locked then
phaseLabel="Loading Raid Map..."
elseif phase==Phase.AwaitReady then
phaseLabel="Starting Island 1..."
elseif phase==Phase.Running then
if done < started then
phaseLabel=string.format("Island %d/6 • Fish: %d/%d (%s)",started,fishLeft,fishTotal,formatTimerShort(remRunSec))
else
phaseLabel=string.format("Moving to Island %d/6 (%s)",math.min(6,done + 1),formatTimerShort(remRunSec))
end
elseif phase==Phase.Won then
phaseLabel="Cleared! Claiming Reward..."
elseif phase==Phase.Failed then
phaseLabel="Raid Failed"
elseif not rStats.snowUnlocked then
phaseLabel="Locked (Requires Snow Island)"
elseif not hasRaidRod then
if tInfo.readyToExchange and rStats.exUsed < rStats.exMax then
phaseLabel="Ready to Trade (8/8)"
elseif _G.AutoFishConfig.AutoFarmRaidTicket and rStats.exUsed < rStats.exMax then
phaseLabel=string.format("Farming Ticket (%d/8)",tInfo.totalHave)
else
phaseLabel="Locked (Need Dread Rod)"
end
elseif tInfo.readyToExchange and rStats.exUsed < rStats.exMax and (_G.AutoFishConfig.AutoFarmRaidTicket or rStats.tickets==0) then
phaseLabel="Ready to Trade (8/8)"
elseif _G.AutoFishConfig.AutoFarmRaidTicket and rStats.exUsed < rStats.exMax and (rStats.tickets==0 or not _G.AutoFishConfig.AutoRaidDungeon or rStats.runsUsed>=rStats.runsMax) then
phaseLabel=string.format("Farming Ticket (%d/8)",tInfo.totalHave)
elseif rStats.runsUsed>=rStats.runsMax then
phaseLabel="Daily Limit (" .. formatTimerShort(rStats.runsRemSec) .. ")"
elseif rStats.tickets > 0 then
phaseLabel=_G.AutoFishConfig.AutoRaidDungeon and "Ready to Enter Raid!" or "Ticket Ready"
end
RaidHeaderLbl.Text=string.format(
"Runs: %d/%d • Tickets: %d • %s",
rStats.runsUsed,rStats.runsMax,rStats.tickets,phaseLabel
)
RaidBodyLbl.Text=string.format(
"Trades: %d/%d  •  Reset: %s\nFish: S %d/2 • J %d/2 • D %d/2 • Sn %d/2",
rStats.exUsed,
rStats.exMax,
rStats.runsRemSec and formatTimerShort(rStats.runsRemSec) or "Ready",
tInfo.countsByIsland.island_starter or 0,
tInfo.countsByIsland.island_jungle or 0,
tInfo.countsByIsland.island_desert or 0,
tInfo.countsByIsland.island_snow or 0
)
end
if BossHeaderLbl and BossBodyLbl then
local weatherBoss=getActiveBossWeather()
local bossClaimed=(BossRegionController and BossRegionController._claimed==true)
local sbStats=getSuperBossWindowStats(pd)
local sbFish=evaluateSuperBossBaitFish(pd)
local activeTarget=currentBossTarget
local bossStatusStr="No Active Boss Weather"
if activeTarget and activeTarget.bossInfo then
bossStatusStr=string.format(
"ACTIVE: %s (+%d Gems) @ %s",
activeTarget.bossInfo.name,
activeTarget.bossInfo.gems,
activeTarget.name
)
elseif weatherBoss then
if bossClaimed then
bossStatusStr=string.format("%s (%s) • Claimed",weatherBoss.name,weatherBoss.weatherName)
elseif bossLockedIslandForWeather then
bossStatusStr=string.format("SPAWNED: %s (+%d Gems) • Locked Island",weatherBoss.name,weatherBoss.gems)
else
bossStatusStr=string.format("SPAWNED: %s (+%d Gems) • Scanning...",weatherBoss.name,weatherBoss.gems)
end
end
BossHeaderLbl.Text=bossStatusStr
BossBodyLbl.Text=string.format(
"Celestial Joins: %d/%d  •  Crafts: %d/%d\nRainbow Baits: %d  •  Lotus Fish: %d/%d",
sbStats.joinsUsed,
sbStats.maxJoins,
sbStats.craftsUsed,
sbStats.maxCrafts,
sbStats.baits,
sbFish.haveSpecies,
sbFish.totalSpecies
)
end
end)
end
local function performExchangeRaidTicket(isManual: boolean?): boolean
local pd=PlayerDataV2Controller:Fetch()
if not pd then
return false
end
local rStats=getRaidWindowStats(pd)
if not rStats.snowUnlocked then
if isManual then notify("Raid Ticket","Unlock Snow Island first!",4) end
return false
end
if rStats.exUsed>=rStats.exMax then
if isManual then notify("Raid Ticket","Used all 5 ticket trades for today!",4) end
return false
end
local tInfo=evaluateRaidTicketFish(pd)
if not tInfo.readyToExchange then
if isManual then
notify("Raid Ticket",string.format("Need 2 Legendary fish from Starter, Jungle, Desert, Snow (%d/8)!",tInfo.totalHave),4)
end
return false
end
StatusTextOverride="Preparing Ticket Trade..."
waitUntilFishingIdle(30)
safeRequestStream(RAID_TICKET_NPC_POS,4)
StatusTextOverride="Moving to Ticket Keeper..."
smoothMoveTo(RAID_TICKET_NPC_POS + Vector3.new(0,1.5,-3),4.0,35)
task.wait(0.25)
local checkHrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if not checkHrp or (checkHrp.Position - RAID_TICKET_NPC_POS).Magnitude > 28 then
StatusTextOverride=nil
return false
end
pd=PlayerDataV2Controller:Fetch() or pd
tInfo=evaluateRaidTicketFish(pd)
local fishes=(pd and pd.Inventory and pd.Inventory.Fishes) or {}
local unlockedForTrade={}
for _,uidList in pairs(tInfo.uidsByIsland) do
for _,uid in ipairs(uidList) do
local f=fishes[uid]
if f and f.locked then
local st,newLocked=SellController:ToggleLock(uid)
if st==SellEnums.Status.Ok then
f.locked=newLocked
if not newLocked then
table.insert(unlockedForTrade,uid)
end
end
task.wait(0.05)
end
end
end
task.wait(0.15)
StatusTextOverride="Exchanging Raid Ticket..."
local res=RaidPackets.ExchangeTicket:Fire()
StatusTextOverride=nil
if res==Status.Ok then
notify("Raid Ticket Acquired!","Traded 8 Legendary fish for 1 Raid Ticket!",5)
task.wait(0.3)
refreshRaidAndBossStatusBoxes()
return true
else
pd=PlayerDataV2Controller:Fetch() or pd
fishes=(pd and pd.Inventory and pd.Inventory.Fishes) or {}
for _,uid in ipairs(unlockedForTrade) do
local f=fishes[uid]
if f and not f.locked then
local st,newLocked=SellController:ToggleLock(uid)
if st==SellEnums.Status.Ok then
f.locked=newLocked
end
task.wait(0.05)
end
end
if isManual then
notify("Raid Ticket","Exchange returned status: " .. tostring(res),4)
end
return false
end
end
local function performJoinRaidPad(isManual: boolean?): boolean
local pd=PlayerDataV2Controller:Fetch()
if not pd then
return false
end
local okRod,bestName,bestDmg=hasMinimumRaidRod(pd)
if not okRod then
if _G.AutoFishConfig and _G.AutoFishConfig.AutoRaidDungeon then
_G.AutoFishConfig.AutoRaidDungeon=false
if RaidToggleAPI then
RaidToggleAPI:UpdateState(false,false)
end
end
notify(
"Raid Dungeon Locked",
string.format("Requires Dread Fish Rod (2,303 DMG) or higher to enter Sea Raid! (Best owned: %s • %s DMG)",tostring(bestName),formatNumber(bestDmg)),
5
)
return false
end
local rStats=getRaidWindowStats(pd)
if not rStats.snowUnlocked then
if isManual then notify("Raid Dungeon","Unlock Snow Island first!",4) end
return false
end
if rStats.runsUsed>=rStats.runsMax then
if isManual then notify("Raid Dungeon","Used all 3 Raid runs for today!",4) end
return false
end
if rStats.tickets<=0 then
if isManual then notify("Raid Dungeon","You need a Raid Ticket first!",4) end
return false
end
StatusTextOverride="Preparing for Raid Pad..."
waitUntilFishingIdle(30)
safeRequestStream(RAID_PAD_POSITIONS[1],4)
local raidsFolder=workspace:FindFirstChild("Raids")
local padOrder={ 1,2,3,4 }
if raidsFolder then
table.sort(padOrder,function(a,b)
local pa=raidsFolder:FindFirstChild(tostring(a))
local pb=raidsFolder:FindFirstChild(tostring(b))
local pha=(pa and tonumber(pa:GetAttribute("RaidPhase"))) or 99
local phb=(pb and tonumber(pb:GetAttribute("RaidPhase"))) or 99
if pha~=phb then
return pha < phb
end
return a < b
end)
end
for _,padIdx in ipairs(padOrder) do
local padModel=raidsFolder and raidsFolder:FindFirstChild(tostring(padIdx))
local padHrp=padModel and padModel:FindFirstChild("HumanoidRootPart")
local padPos=(padHrp and padHrp.Position) or RAID_PAD_POSITIONS[padIdx]
local padPhase=padModel and tonumber(padModel:GetAttribute("RaidPhase")) or 0
local padMembers=padModel and tonumber(padModel:GetAttribute("RaidMembers")) or 0
if padPhase<=Phase.Counting and padMembers < (RaidConfig.MaxMembers or 4) then
StatusTextOverride="Moving to Raid Pad " .. tostring(padIdx) .. "..."
smoothMoveTo(padPos + Vector3.new(0,2.0,0),2.5,35)
task.wait(0.25)
local joinRes=RaidPackets.JoinPad:Fire()
if joinRes==Status.Ok or (RaidController and RaidController._phase>=Phase.Counting) then
notify("Joined Raid Pad!","Waiting for countdown to enter Sea Raid...",5)
StatusTextOverride=nil
refreshRaidAndBossStatusBoxes()
return true
end
end
end
StatusTextOverride=nil
return false
end
local function performSummonCelestialRainbow(isManual: boolean?): boolean
local pd=PlayerDataV2Controller:Fetch()
if not pd then
return false
end
local sbStats=getSuperBossWindowStats(pd)
if not sbStats.lotusUnlocked then
if isManual then notify("Celestial Rainbow","Unlock Lotus Island first!",4) end
return false
end
if sbStats.joinsUsed>=sbStats.maxJoins then
if isManual then notify("Celestial Rainbow","Used all 3 Celestial Rainbow attempts today!",4) end
return false
end
if sbStats.baits<=0 then
if sbStats.craftsUsed>=sbStats.maxCrafts then
if isManual then notify("Celestial Rainbow","No Rainbow Fish Bait and 5/5 daily crafts used!",4) end
return false
end
local sbFish=evaluateSuperBossBaitFish(pd)
if not sbFish.readyToCraft then
if isManual then
notify("Celestial Rainbow",string.format("Need 1 unlocked Lotus Legendary of each 3 species (%d/%d)!",sbFish.haveSpecies,sbFish.totalSpecies),4)
end
return false
end
StatusTextOverride="Moving to Bait Alchemist..."
waitUntilFishingIdle(30)
safeRequestStream(RAINBOW_CRAFTER_NPC_POS,4)
smoothMoveTo(RAINBOW_CRAFTER_NPC_POS + Vector3.new(0,1.5,-3),3.5,35)
task.wait(0.25)
local checkHrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if not checkHrp or (checkHrp.Position - RAINBOW_CRAFTER_NPC_POS).Magnitude > 28 then
StatusTextOverride=nil
return false
end
pd=PlayerDataV2Controller:Fetch() or pd
sbFish=evaluateSuperBossBaitFish(pd)
local fishes=(pd and pd.Inventory and pd.Inventory.Fishes) or {}
local unlockedForCraft={}
for _,uid in ipairs(sbFish.uids) do
local f=fishes[uid]
if f and f.locked then
local st,newLocked=SellController:ToggleLock(uid)
if st==SellEnums.Status.Ok then
f.locked=newLocked
if not newLocked then
table.insert(unlockedForCraft,uid)
end
end
task.wait(0.05)
end
end
task.wait(0.15)
StatusTextOverride="Crafting Rainbow Bait..."
local craftRes=SuperBossPackets.CraftBait:Fire()
if craftRes~=SuperBossEnums.Status.Ok then
StatusTextOverride=nil
pd=PlayerDataV2Controller:Fetch() or pd
fishes=(pd and pd.Inventory and pd.Inventory.Fishes) or {}
for _,uid in ipairs(unlockedForCraft) do
local f=fishes[uid]
if f and not f.locked then
local st,newLocked=SellController:ToggleLock(uid)
if st==SellEnums.Status.Ok then
f.locked=newLocked
end
task.wait(0.05)
end
end
if isManual then notify("Celestial Rainbow","CraftBait returned: " .. tostring(craftRes),4) end
return false
end
notify("Rainbow Bait Crafted!","Crafted 1 Rainbow Fish Bait!",4)
task.wait(0.3)
end
StatusTextOverride="Moving to Boss Summoner..."
waitUntilFishingIdle(30)
safeRequestStream(SUPER_BOSS_SUMMONER_NPC_POS,4)
smoothMoveTo(SUPER_BOSS_SUMMONER_NPC_POS + Vector3.new(0,1.5,-3),3.5,35)
task.wait(0.25)
StatusTextOverride="Summoning Celestial Rainbow..."
local sumRes=SuperBossPackets.Summon:Fire()
StatusTextOverride=nil
if sumRes==SuperBossEnums.Status.Ok then
lastSuperBossSpawnSignalAt=os.clock()
lastSuperBossStreamScan=0
notify("Celestial Rainbow Summoned!","Scanning Lotus Island for Celestial Rainbow (+400 Gems)!",5)
return true
else
if isManual then notify("Celestial Rainbow","Summon returned: " .. tostring(sumRes),4) end
return false
end
end
local preBossReturnCFrame=nil
local lastRaidSpotCheckClock=0
local lastRaidSpotCheckedPart=nil
local function stepRaidAndBoss()
local cfg=_G.AutoFishConfig
if not cfg then
return
end
if isDoingRaidOrBossStep or IsDoingQuest or IsSelling or (type(cfg._isRespawnBusy)=="function" and cfg._isRespawnBusy()) or (type(cfg._isPlayerManagingInventoryOrUI)=="function" and cfg._isPlayerManagingInventoryOrUI()) then
return
end
isDoingRaidOrBossStep=true
task.spawn(function()
local setDoingQuestHere=false
local ok,err=pcall(function()
local pd=PlayerDataV2Controller:Fetch()
if not pd then
return
end
if isInRaidInstance() then
cfg._lastRaidActiveClock=os.clock()
local phase=RaidController and tonumber(RaidController._phase) or Phase.Waiting
local started=RaidController and tonumber(RaidController._started) or 0
local done=RaidController and tonumber(RaidController._done) or 0
local fishLeft=RaidController and tonumber(RaidController._fishLeft) or 0
if phase~=Phase.Won and pd and tonumber(pd.Gem) then
cfg._preRaidGems=tonumber(pd.Gem)
end
if phase==Phase.Counting or phase==Phase.Locked then
cfg._activeTargetCastSpot=nil
StatusTextOverride="Raid Countdown..."
return
end
local slotModel=getActiveRaidSlotModel()
if not slotModel then
return
end
local indicators=slotModel:FindFirstChild("Indicators")
if phase==Phase.AwaitReady then
cfg._activeTargetCastSpot=nil
cfg._activeBossFight=false
lastRaidStandSpotPart=nil
lastRaidStandPos=nil
lastRaidFishLeft=0
lastRaidStartedIsland=0
lastRaidSpotCheckedPart=nil
lastRaidSpotCheckClock=0
local ind1=indicators and indicators:FindFirstChild("1")
if ind1 and ind1:IsA("BasePart") then
if IsDoingQuest or IsSelling then
return
end
setDoingQuestHere=true
IsDoingQuest=true
StatusTextOverride="Raid: Starting Island 1..."
waitUntilFishingIdle(15)
safeRequestStream(ind1.Position,4)
localLandMoveTo(ind1.Position + Vector3.new(0,1.8,0),3.0,30)
for startTry=1,3 do
local cHrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if cHrp and (cHrp.Position - ind1.Position).Magnitude > 13 then
localLandMoveTo(ind1.Position + Vector3.new(0,1.8,0),3.0,15)
end
task.wait(0.15)
RaidPackets.StartIsland:Fire()
task.wait(0.32)
local curSt=(RaidController and tonumber(RaidController._started)) or 0
local curPh=(RaidController and tonumber(RaidController._phase)) or Phase.AwaitReady
if curPh~=Phase.AwaitReady or curSt>=1 then
break
end
end
StatusTextOverride=nil
IsDoingQuest=false
setDoingQuestHere=false
end
return
elseif phase==Phase.Running then
cfg._activeBossFight=false
if done>=started and done < 6 then
cfg._activeTargetCastSpot=nil
currentRaidSpotPart=nil
lastRaidStandSpotPart=nil
lastRaidStandPos=nil
lastRaidSpotCheckedPart=nil
lastRaidSpotCheckClock=0
lastRaidFishLeft=0
local nextIdx=done + 1
local nextInd=indicators and indicators:FindFirstChild(tostring(nextIdx))
if nextInd and nextInd:IsA("BasePart") then
if IsDoingQuest or IsSelling then
return
end
setDoingQuestHere=true
IsDoingQuest=true
StatusTextOverride=string.format("Raid: Moving to Island %d/6...",nextIdx)
waitUntilFishingIdle(15)
safeRequestStream(nextInd.Position,4)
spawnAndTravelWithNpcBoat(nextInd.Position + Vector3.new(0,1.8,0),3.0,45)
StatusTextOverride=string.format("Raid: Starting Island %d/6...",nextIdx)
for startTry=1,3 do
local cHrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if cHrp and (cHrp.Position - nextInd.Position).Magnitude > 13 then
localLandMoveTo(nextInd.Position + Vector3.new(0,1.8,0),3.0,15)
end
task.wait(0.15)
RaidPackets.StartIsland:Fire()
task.wait(0.32)
local curSt=(RaidController and tonumber(RaidController._started)) or 0
if curSt>=nextIdx then
break
end
end
StatusTextOverride=nil
IsDoingQuest=false
setDoingQuestHere=false
end
return
elseif done < started and fishLeft > 0 then
if started~=lastRaidStartedIsland then
lastRaidStartedIsland=started
lastRaidFishLeft=fishLeft
lastRaidSpotCheckedPart=nil
lastRaidSpotCheckClock=0
elseif fishLeft < lastRaidFishLeft then
lastRaidFishLeft=fishLeft
lastRaidSpotCheckedPart=nil
lastRaidSpotCheckClock=0
if currentRaidSpotPart then
takenRaidSpots[currentRaidSpotPart]=os.clock() + 14
currentRaidSpotPart=nil
end
cfg._activeTargetCastSpot=nil
end
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if not hrp then
return
end
local isSwimming=(SwimmingController and SwimmingController:IsSwimming())==true
local fState=FishingController:GetState()
local srvFishing=(LocalPlayer:GetAttribute("IsFishing")==true)
if fState=="Reeling" or fState=="FirstPull" or fState=="Holding" then
lastRaidSpotCheckClock=os.clock()
end
if (fState=="Holding" or fState=="Throwing" or fState=="Waiting" or fState=="FirstPull" or fState=="Reeling" or srvFishing) and not isSwimming and cfg._activeTargetCastSpot~=nil then
StatusTextOverride=string.format("Raid %d/6 • Fish Left: %d",started,fishLeft)
return
end
local spotPart=findNearestRaidFishSpot(slotModel,started)
if not spotPart then
local curInd=indicators and indicators:FindFirstChild(tostring(started))
if curInd and curInd:IsA("BasePart") then
safeRequestStream(curInd.Position,4)
end
return
end
if spotPart~=lastRaidSpotCheckedPart then
lastRaidSpotCheckedPart=spotPart
lastRaidSpotCheckClock=os.clock()
end
local spotPos=spotPart.Position
local horizDist=Vector3.new(spotPos.X - hrp.Position.X,0,spotPos.Z - hrp.Position.Z).Magnitude
local canCastFromCurrentPos=false
if not isSwimming and hrp.Position.Y>=5.2 and horizDist>=18 and horizDist<=60 then
local islModel=slotModel:FindFirstChild(tostring(started))
local rp=RaycastParams.new()
rp.FilterType=Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances=islModel and { islModel } or { slotModel }
rp.RespectCanCollide=true
local castOrigin=hrp.Position + Vector3.new(0,1.5,0)
local castTarget=Vector3.new(spotPos.X,math.max(spotPos.Y + 2.5,4.5),spotPos.Z)
local losHit=workspace:Raycast(castOrigin,castTarget - castOrigin,rp)
if not (losHit~=nil and (losHit.Position - castOrigin).Magnitude < (horizDist - 8)) then
canCastFromCurrentPos=true
end
end
if canCastFromCurrentPos and (os.clock() - lastRaidSpotCheckClock) > 16 then
takenRaidSpots[spotPart]=os.clock() + 12
if currentRaidSpotPart==spotPart then
currentRaidSpotPart=nil
end
lastRaidStandSpotPart=nil
lastRaidSpotCheckedPart=nil
lastRaidSpotCheckClock=os.clock()
cfg._activeTargetCastSpot=nil
return
end
if canCastFromCurrentPos then
if spotPart~=lastRaidStandSpotPart then
local aimDir=Vector3.new(spotPos.X - hrp.Position.X,0,spotPos.Z - hrp.Position.Z)
if aimDir.Magnitude > 0.01 then
hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position + aimDir.Unit)
end
lastRaidStandSpotPart=spotPart
lastRaidStandPos=hrp.Position
end
else
if IsDoingQuest or IsSelling then
return
end
setDoingQuestHere=true
IsDoingQuest=true
StatusTextOverride=string.format("Raid %d/6: Moving to Fish Spot (%d left)...",started,fishLeft)
waitUntilFishingIdle(15)
local standPos=findRaidSpotShoreStandPos(slotModel,started,spotPos)
local curInd=indicators and indicators:FindFirstChild(tostring(started))
local islCenter=(curInd and curInd:IsA("BasePart") and curInd.Position) or nil
if islCenter and (standPos - hrp.Position).Magnitude > 40 then
local a=Vector2.new(hrp.Position.X,hrp.Position.Z)
local b=Vector2.new(standPos.X,standPos.Z)
local c=Vector2.new(islCenter.X,islCenter.Z)
local ab=b - a
local abLenSq=ab:Dot(ab)
if abLenSq > 1 then
local t=math.clamp((c - a):Dot(ab) / abLenSq,0.15,0.85)
local closest=a + ab * t
local centerClearance=(c - closest).Magnitude
local standR=(b - c).Magnitude
if centerClearance < 22 and standR>=24 then
local outVec=(closest - c)
local outDir2=(outVec.Magnitude > 1) and outVec.Unit or Vector2.new(-ab.Y,ab.X).Unit
local perimR=math.max(standR,36)
local perim2=c + outDir2 * perimR
local perimWp=Vector3.new(perim2.X,math.max(hrp.Position.Y,standPos.Y,6.8),perim2.Y)
localLandMoveTo(perimWp,4.0,20)
end
end
end
local aimDir=Vector3.new(spotPos.X - standPos.X,0,spotPos.Z - standPos.Z)
local standCF=CFrame.lookAt(standPos,standPos + ((aimDir.Magnitude > 0.01) and aimDir.Unit or Vector3.new(0,0,-1)))
localLandMoveTo(standPos,1.8,30,standCF)
hrp.CFrame=standCF
hrp.AssemblyLinearVelocity=Vector3.zero
lastRaidStandSpotPart=spotPart
lastRaidStandPos=standPos
lastRaidSpotCheckClock=os.clock()
cfg._activeTargetCastSpot=spotPos
task.wait(0.08)
StatusTextOverride=nil
IsDoingQuest=false
setDoingQuestHere=false
end
cfg._activeTargetCastSpot=spotPos
StatusTextOverride=string.format("Raid %d/6 • Fish Left: %d",started,fishLeft)
return
end
elseif phase==Phase.Won then
cfg._activeTargetCastSpot=nil
currentRaidSpotPart=nil
lastRaidStandSpotPart=nil
lastRaidStandPos=nil
lastRaidFishLeft=0
local ind6=indicators and indicators:FindFirstChild("6")
if ind6 and ind6:IsA("BasePart") then
if IsDoingQuest or IsSelling then
return
end
setDoingQuestHere=true
IsDoingQuest=true
StatusTextOverride="Raid Won! Claiming Reward..."
waitUntilFishingIdle(15)
safeRequestStream(ind6.Position,4)
localLandMoveTo(ind6.Position + Vector3.new(0,1.8,0),4.0,35)
task.wait(0.25)
local preClaimGems=tonumber(cfg._preRaidGems) or tonumber(pd and pd.Gem) or 0
local claimRes=RaidPackets.Claim:Fire()
task.wait(0.45)
if claimRes==Status.Ok and (os.clock() - (tonumber(cfg._lastRaidRewardNotifiedClock) or 0)) > 5 then
local pdAfter=PlayerDataV2Controller:Fetch()
local totalGems=tonumber(pdAfter and pdAfter.Gem) or preClaimGems
local deltaGems=math.max(0,totalGems - preClaimGems)
cfg._lastRaidRewardNotifiedClock=os.clock()
cfg._preRaidGems=totalGems
notify(
"Sea Raid Completed!",
string.format("Gems: +%s (Total: %s)\nGot: Raid Gem + Unit + Aura Rewards!",formatNumber(deltaGems),formatNumber(totalGems)),
9
)
end
task.wait(0.3)
StatusTextOverride=nil
IsDoingQuest=false
setDoingQuestHere=false
end
return
end
return
end
if cfg.AutoIslandQuest then
local iq=evaluateIslandQuestStatus(pd)
if iq and not iq.allUnlocked and (iq.readyToCollectFlower or iq.waitingSnowFlowerWeather) then
return
end
end
if cfg.AutoWorldBoss or cfg.AutoSuperBoss or cfg.AutoSummonSuperBoss or cfg._questNeedsWorldBoss or cfg._questNeedsSuperBoss then
local bTarget=findActiveBossTarget(true,pd)
if IsDoingQuest or IsSelling then
return
end
if not bTarget
and (cfg.AutoSummonSuperBoss or cfg._questNeedsSuperBoss)
and not getActiveBossWeather()
and os.clock()>=superSummonBackoffUntil
and (os.clock() - lastSuperBossSpawnSignalAt>=180)
then
local sbStats=getSuperBossWindowStats(pd)
local sbFish=evaluateSuperBossBaitFish(pd)
if sbStats.lotusUnlocked and sbStats.joinsUsed < sbStats.maxJoins then
if sbStats.baits > 0 or (sbStats.craftsUsed < sbStats.maxCrafts and sbFish.readyToCraft) then
if IsDoingQuest or IsSelling then
return
end
setDoingQuestHere=true
IsDoingQuest=true
local sumOk=false
pcall(function()
sumOk=performSummonCelestialRainbow(false)
end)
StatusTextOverride=nil
IsDoingQuest=false
setDoingQuestHere=false
if sumOk then
superSummonFailStreak=0
superSummonBackoffUntil=os.clock() + 120
bTarget=findActiveBossTarget(true,pd)
if IsDoingQuest or IsSelling then
return
end
else
superSummonFailStreak += 1
superSummonBackoffUntil=os.clock() + math.min(180,15 * (2 ^ (superSummonFailStreak - 1)))
end
end
end
end
if bTarget then
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if hrp then
local standPos=bTarget.shorePos
local aimVec=Vector3.new(bTarget.pos.X - standPos.X,0,bTarget.pos.Z - standPos.Z)
local aimDir=(aimVec.Magnitude > 0.01) and aimVec.Unit or Vector3.new(0,0,-1)
local standCF=CFrame.lookAt(standPos,standPos + aimDir)
local waterY=Catalog.Island.GetWaterY(bTarget.island) or 1.5
local castDist=math.clamp(aimVec.Magnitude,30,40)
local castTarget=Vector3.new(standPos.X + aimDir.X * castDist,waterY,standPos.Z + aimDir.Z * castDist)
if (hrp.Position - standPos).Magnitude > 8 then
if IsDoingQuest or IsSelling then
return
end
if not preBossReturnCFrame then
preBossReturnCFrame=hrp.CFrame
end
setDoingQuestHere=true
IsDoingQuest=true
local bossTitle=(bTarget.bossInfo and bTarget.bossInfo.name) or "World Boss"
StatusTextOverride="Moving to " .. bossTitle .. " (" .. bTarget.name .. ")..."
notify("World Boss Detected!",string.format("Moving to %s at %s (+%d Gems)!",bossTitle,bTarget.name,(bTarget.bossInfo and bTarget.bossInfo.gems) or 0),5)
waitUntilFishingIdle(25)
if smoothMoveTo(standPos,1.5,nil,standCF) then
hrp.CFrame=standCF
hrp.AssemblyLinearVelocity=Vector3.zero
task.wait(0.25)
end
IsDoingQuest=false
setDoingQuestHere=false
if (hrp.Position - standPos).Magnitude<=12 then
bossMoveFailStreaks[bTarget.id]=0
else
local fStreak=(bossMoveFailStreaks[bTarget.id] or 0) + 1
bossMoveFailStreaks[bTarget.id]=fStreak
if fStreak>=3 then
invalidBossRegions[bTarget.id]=true
currentBossTarget=nil
cfg._activeTargetCastSpot=nil
StatusTextOverride=nil
return
end
end
end
cfg._activeTargetCastSpot=castTarget
cfg._activeBossFight=true
StatusTextOverride=string.format(
"Boss: %s (+%d Gems)",
(bTarget.bossInfo and bTarget.bossInfo.name) or bTarget.name,
(bTarget.bossInfo and bTarget.bossInfo.gems) or 0
)
return
end
elseif preBossReturnCFrame then
local retCF=preBossReturnCFrame
preBossReturnCFrame=nil
cfg._activeTargetCastSpot=nil
if cfg.Enabled and not cfg.AutoIslandQuest and not cfg.AutoRodQuest and not cfg.AutoDailyQuest and not cfg.AutoRaidDungeon and not cfg._questNeedsGems and not IsDoingQuest and not IsSelling then
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if hrp and (hrp.Position - retCF.Position).Magnitude > 10 then
setDoingQuestHere=true
IsDoingQuest=true
StatusTextOverride="Boss Done! Returning to Fishing Spot..."
notify("World Boss Finished","Returning to your original fishing spot...",4)
waitUntilFishingIdle(25)
if smoothMoveTo(retCF.Position,1.2,nil,retCF) then
hrp.CFrame=retCF
hrp.AssemblyLinearVelocity=Vector3.zero
task.wait(0.25)
end
StatusTextOverride=nil
IsDoingQuest=false
setDoingQuestHere=false
return
end
end
end
end
cfg._activeBossFight=false
if cfg._activeTargetCastSpot~=nil then
cfg._activeTargetCastSpot=nil
if StatusTextOverride and (string.find(StatusTextOverride,"^Boss:") or string.find(StatusTextOverride,"^Raid")) then
StatusTextOverride=nil
end
end
if cfg.AutoRaidDungeon or cfg.AutoFarmRaidTicket or cfg._questNeedsGems then
if IsDoingQuest or IsSelling then
return
end
local rStats=getRaidWindowStats(pd)
if rStats.snowUnlocked then
local canEnterRaid=(cfg.AutoRaidDungeon or cfg._questNeedsGems) and hasMinimumRaidRod(pd) and (rStats.runsUsed < rStats.runsMax)
if canEnterRaid and rStats.tickets > 0 and os.clock()>=raidJoinBackoffUntil then
setDoingQuestHere=true
IsDoingQuest=true
local joined=false
pcall(function()
joined=performJoinRaidPad(false)
end)
if joined then
raidJoinFailStreak=0
raidJoinBackoffUntil=0
else
raidJoinFailStreak += 1
raidJoinBackoffUntil=os.clock() + math.min(90,12 * (2 ^ (raidJoinFailStreak - 1)))
end
StatusTextOverride=nil
IsDoingQuest=false
setDoingQuestHere=false
return
elseif (cfg.AutoFarmRaidTicket or (canEnterRaid and cfg._questNeedsGems)) and rStats.exUsed < rStats.exMax then
local tInfo=evaluateRaidTicketFish(pd)
if tInfo.readyToExchange and os.clock()>=raidExchangeBackoffUntil then
setDoingQuestHere=true
IsDoingQuest=true
local traded=false
pcall(function()
traded=performExchangeRaidTicket(false)
end)
if traded then
raidExchangeFailStreak=0
raidExchangeBackoffUntil=0
if canEnterRaid and os.clock()>=raidJoinBackoffUntil then
local joined=false
pcall(function()
joined=performJoinRaidPad(false)
end)
if joined then
raidJoinFailStreak=0
raidJoinBackoffUntil=0
else
raidJoinFailStreak += 1
raidJoinBackoffUntil=os.clock() + math.min(90,12 * (2 ^ (raidJoinFailStreak - 1)))
end
end
else
raidExchangeFailStreak += 1
raidExchangeBackoffUntil=os.clock() + math.min(120,15 * (2 ^ (raidExchangeFailStreak - 1)))
end
StatusTextOverride=nil
IsDoingQuest=false
setDoingQuestHere=false
return
elseif tInfo.firstMissingIsland and shouldActivelyTravelForRaidTickets(pd,tInfo) then
local targetIsl=tInfo.firstMissingIsland
local atShoreFn=cfg._isAtFishingShore
local isAtShore=(type(atShoreFn)=="function") and atShoreFn(targetIsl) or (getCurrentPlayerIsland()==targetIsl and lastTicketFarmIsland==targetIsl)
if not isAtShore then
setDoingQuestHere=true
IsDoingQuest=true
local islCat=Catalog.Island.GetById(targetIsl)
local islName=(islCat and islCat.name) or targetIsl
StatusTextOverride=string.format("Raid Ticket: Moving to %s (%d/8)...",islName,tInfo.totalHave)
waitUntilFishingIdle(25)
local shorePos,outDir=findIslandShoreFishingSpot(targetIsl)
local myHrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if shorePos and outDir and myHrp and (cfg.AutoRaidDungeon or cfg.AutoFarmRaidTicket or cfg._questNeedsGems) and cfg.Enabled then
local shoreCF=CFrame.lookAt(shorePos,shorePos + outDir)
if smoothMoveTo(shorePos,1.2,nil,shoreCF) then
myHrp.CFrame=shoreCF
myHrp.AssemblyLinearVelocity=Vector3.zero
lastTicketFarmIsland=targetIsl
if type(cfg._markAtFishingShore)=="function" then
cfg._markAtFishingShore(targetIsl,shorePos)
end
task.wait(0.25)
end
end
StatusTextOverride=nil
IsDoingQuest=false
setDoingQuestHere=false
return
end
end
end
end
end
end)
if not ok then
warn("[K] stepRaidAndBoss error:",err)
end
if setDoingQuestHere then
StatusTextOverride=nil
IsDoingQuest=false
end
isDoingRaidOrBossStep=false
end)
end
local RaidCard=createSectionCard(TabRaidBoss.Left,"Sea Raid Dungeon","raid_swords",true)
RaidToggleAPI=RaidCard:AddToggle("Auto Raid Dungeon (3/Day)",_G.AutoFishConfig.AutoRaidDungeon,function(val)
if val then
local okRod,bestName,bestDmg=hasMinimumRaidRod()
if not okRod then
_G.AutoFishConfig.AutoRaidDungeon=false
if RaidToggleAPI then
RaidToggleAPI:UpdateState(false,false)
end
notify(
"Raid Dungeon Locked",
string.format("Requires Dread Fish Rod (2,303 DMG) or higher to enter Sea Raid! (Best owned: %s • %s DMG). You can still farm Raid Tickets!",tostring(bestName),formatNumber(bestDmg)),
6
)
refreshRaidAndBossStatusBoxes()
return
end
_G.AutoFishConfig.AutoRaidDungeon=true
_G.AutoFishConfig.Enabled=true
_G.AutoFishConfig.AutoCast=true
_G.AutoFishConfig.AutoFirstPull=true
_G.AutoFishConfig.AutoReelClick=true
_G.AutoFishConfig.AutoQTE=true
_G.AutoFishConfig.AutoSkill=true
if AutoFishToggleAPI then AutoFishToggleAPI:UpdateState(true,false) end
if AutoCastToggleAPI then AutoCastToggleAPI:UpdateState(true,false) end
if AutoMiniGameToggleAPI then AutoMiniGameToggleAPI:UpdateState(true,false) end
if AutoSkillToggleAPI then AutoSkillToggleAPI:UpdateState(true,false) end
task.spawn(syncQuestFishLocks)
task.spawn(stepRaidAndBoss)
else
_G.AutoFishConfig.AutoRaidDungeon=false
if type(_G.AutoFishConfig._abortMovement)=="function" then
_G.AutoFishConfig._abortMovement()
end
_G.AutoFishConfig._activeTargetCastSpot=nil
StatusTextOverride=nil
end
refreshRaidAndBossStatusBoxes()
end)
RaidTicketToggleAPI=RaidCard:AddToggle("Auto Farm Raid Ticket",_G.AutoFishConfig.AutoFarmRaidTicket,function(val)
_G.AutoFishConfig.AutoFarmRaidTicket=val
if val then
_G.AutoFishConfig.Enabled=true
_G.AutoFishConfig.AutoCast=true
_G.AutoFishConfig.AutoFirstPull=true
_G.AutoFishConfig.AutoReelClick=true
_G.AutoFishConfig.AutoQTE=true
_G.AutoFishConfig.AutoSkill=true
if AutoFishToggleAPI then AutoFishToggleAPI:UpdateState(true,false) end
if AutoCastToggleAPI then AutoCastToggleAPI:UpdateState(true,false) end
if AutoMiniGameToggleAPI then AutoMiniGameToggleAPI:UpdateState(true,false) end
if AutoSkillToggleAPI then AutoSkillToggleAPI:UpdateState(true,false) end
task.spawn(syncQuestFishLocks)
task.spawn(stepRaidAndBoss)
else
if not _G.AutoFishConfig.AutoRaidDungeon then
if type(_G.AutoFishConfig._abortMovement)=="function" then
_G.AutoFishConfig._abortMovement()
end
StatusTextOverride=nil
end
end
refreshRaidAndBossStatusBoxes()
end)
RaidCard:AddButtonRow("Join Raid",function()
if isDoingRaidOrBossStep or IsDoingQuest or IsSelling then
return
end
isDoingRaidOrBossStep=true
IsDoingQuest=true
task.spawn(function()
pcall(performJoinRaidPad,true)
StatusTextOverride=nil
IsDoingQuest=false
isDoingRaidOrBossStep=false
end)
end,"Trade Ticket",function()
if isDoingRaidOrBossStep or IsDoingQuest or IsSelling then
return
end
isDoingRaidOrBossStep=true
IsDoingQuest=true
task.spawn(function()
pcall(performExchangeRaidTicket,true)
StatusTextOverride=nil
IsDoingQuest=false
isDoingRaidOrBossStep=false
end)
end)
RaidHeaderLbl,RaidBodyLbl=RaidCard:AddInfoParagraph(
"Runs: 0/3  •  Tickets: 0  •  Scanning...",
"Checking Sea Raid & Ticket Keeper status..."
)
local BossCard=createSectionCard(TabRaidBoss.Right,"World & Super Boss","dragon_crest",true)
WorldBossToggleAPI=BossCard:AddToggle("Auto World Boss",_G.AutoFishConfig.AutoWorldBoss,function(val)
_G.AutoFishConfig.AutoWorldBoss=val
if val then
_G.AutoFishConfig.Enabled=true
_G.AutoFishConfig.AutoCast=true
_G.AutoFishConfig.AutoFirstPull=true
_G.AutoFishConfig.AutoReelClick=true
_G.AutoFishConfig.AutoQTE=true
_G.AutoFishConfig.AutoSkill=true
if AutoFishToggleAPI then AutoFishToggleAPI:UpdateState(true,false) end
if AutoCastToggleAPI then AutoCastToggleAPI:UpdateState(true,false) end
if AutoMiniGameToggleAPI then AutoMiniGameToggleAPI:UpdateState(true,false) end
if AutoSkillToggleAPI then AutoSkillToggleAPI:UpdateState(true,false) end
lastFullBossStreamScan=0
lastBossWeatherKey=""
table.clear(checkedBossIslandsForWeather)
table.clear(bossMoveFailStreaks)
table.clear(invalidBossRegions)
bossLockedIslandForWeather=nil
task.spawn(stepRaidAndBoss)
else
if type(_G.AutoFishConfig._abortMovement)=="function" then
_G.AutoFishConfig._abortMovement()
end
if not _G.AutoFishConfig.AutoSuperBoss then
preBossReturnCFrame=nil
end
currentBossTarget=nil
_G.AutoFishConfig._activeTargetCastSpot=nil
StatusTextOverride=nil
end
refreshRaidAndBossStatusBoxes()
end)
SuperBossToggleAPI=BossCard:AddToggle("Auto Celestial Rainbow",_G.AutoFishConfig.AutoSuperBoss,function(val)
_G.AutoFishConfig.AutoSuperBoss=val
if val then
_G.AutoFishConfig.Enabled=true
_G.AutoFishConfig.AutoCast=true
_G.AutoFishConfig.AutoFirstPull=true
_G.AutoFishConfig.AutoReelClick=true
_G.AutoFishConfig.AutoQTE=true
_G.AutoFishConfig.AutoSkill=true
if AutoFishToggleAPI then AutoFishToggleAPI:UpdateState(true,false) end
if AutoCastToggleAPI then AutoCastToggleAPI:UpdateState(true,false) end
if AutoMiniGameToggleAPI then AutoMiniGameToggleAPI:UpdateState(true,false) end
if AutoSkillToggleAPI then AutoSkillToggleAPI:UpdateState(true,false) end
lastSuperBossStreamScan=0
table.clear(bossMoveFailStreaks)
table.clear(invalidBossRegions)
task.spawn(stepRaidAndBoss)
else
if type(_G.AutoFishConfig._abortMovement)=="function" then
_G.AutoFishConfig._abortMovement()
end
if currentBossTarget and currentBossTarget.isSuper then
currentBossTarget=nil
_G.AutoFishConfig._activeTargetCastSpot=nil
end
end
refreshRaidAndBossStatusBoxes()
end)
SummonSuperBossToggleAPI=BossCard:AddToggle("Auto Summon Celestial",_G.AutoFishConfig.AutoSummonSuperBoss,function(val)
_G.AutoFishConfig.AutoSummonSuperBoss=val
if val then
_G.AutoFishConfig.Enabled=true
_G.AutoFishConfig.AutoCast=true
_G.AutoFishConfig.AutoFirstPull=true
_G.AutoFishConfig.AutoReelClick=true
_G.AutoFishConfig.AutoQTE=true
_G.AutoFishConfig.AutoSkill=true
if AutoFishToggleAPI then AutoFishToggleAPI:UpdateState(true,false) end
if AutoCastToggleAPI then AutoCastToggleAPI:UpdateState(true,false) end
if AutoMiniGameToggleAPI then AutoMiniGameToggleAPI:UpdateState(true,false) end
if AutoSkillToggleAPI then AutoSkillToggleAPI:UpdateState(true,false) end
_G.AutoFishConfig.AutoSuperBoss=true
if SuperBossToggleAPI then
SuperBossToggleAPI:UpdateState(true,false)
end
task.spawn(syncQuestFishLocks)
task.spawn(stepRaidAndBoss)
else
if type(_G.AutoFishConfig._abortMovement)=="function" then
_G.AutoFishConfig._abortMovement()
end
end
refreshRaidAndBossStatusBoxes()
end)
BossCard:AddButtonRow("Scan Boss",function()
if isDoingRaidOrBossStep or IsDoingQuest or IsSelling then
notify("Boss Scanner","Busy with another action, please wait a moment.",3)
return
end
isDoingRaidOrBossStep=true
task.spawn(function()
local found=nil
pcall(function()
lastFullBossStreamScan=0
lastSuperBossStreamScan=0
lastBossWeatherKey=""
table.clear(checkedBossIslandsForWeather)
table.clear(bossMoveFailStreaks)
table.clear(invalidBossRegions)
bossLockedIslandForWeather=nil
found=findActiveBossTarget(true)
refreshRaidAndBossStatusBoxes()
end)
isDoingRaidOrBossStep=false
if found and found.bossInfo then
notify("Boss Found!",string.format("%s (+%d Gems) at %s!",found.bossInfo.name,found.bossInfo.gems,found.name),5)
task.spawn(stepRaidAndBoss)
else
notify("Boss Scanner","No active unclaimed World Boss or Celestial Rainbow right now.",4)
end
end)
end,"Summon Boss",function()
if isDoingRaidOrBossStep or IsDoingQuest or IsSelling then
return
end
isDoingRaidOrBossStep=true
IsDoingQuest=true
task.spawn(function()
pcall(performSummonCelestialRainbow,true)
StatusTextOverride=nil
IsDoingQuest=false
isDoingRaidOrBossStep=false
end)
end)
BossHeaderLbl,BossBodyLbl=BossCard:AddInfoParagraph(
"No Active Boss Weather",
"Scanning World Boss & Celestial Rainbow status..."
)
_G.AutoFishConfig._updateRaidBossToggles=function()
local cfg=_G.AutoFishConfig
if RaidToggleAPI then RaidToggleAPI:UpdateState(cfg.AutoRaidDungeon,false) end
if RaidTicketToggleAPI then RaidTicketToggleAPI:UpdateState(cfg.AutoFarmRaidTicket,false) end
if WorldBossToggleAPI then WorldBossToggleAPI:UpdateState(cfg.AutoWorldBoss,false) end
if SuperBossToggleAPI then SuperBossToggleAPI:UpdateState(cfg.AutoSuperBoss,false) end
if SummonSuperBossToggleAPI then SummonSuperBossToggleAPI:UpdateState(cfg.AutoSummonSuperBoss,false) end
refreshRaidAndBossStatusBoxes()
end
table.insert(Connections,RunService.Heartbeat:Connect(function()
local now=os.clock()
local tickInterval=isInRaidInstance() and 0.15 or 1.0
if now - lastRaidBossTick < tickInterval then
return
end
lastRaidBossTick=now
refreshRaidAndBossStatusBoxes()
local cfg=_G.AutoFishConfig
if cfg and cfg.Enabled and (cfg.AutoWorldBoss or cfg.AutoSuperBoss or cfg.AutoSummonSuperBoss or cfg._questNeedsWorldBoss or cfg._questNeedsSuperBoss or cfg.AutoRaidDungeon or cfg.AutoFarmRaidTicket or cfg._questNeedsGems or isInRaidInstance()) then
stepRaidAndBoss()
elseif cfg and cfg._activeTargetCastSpot~=nil and not isInRaidInstance() then
cfg._activeTargetCastSpot=nil
end
end))
task.defer(refreshRaidAndBossStatusBoxes)
end)()
;(function()
local SkillGachaCtrl=Client.GetController("SkillGachaController")
local AuraGachaCtrl=Client.GetController("AuraGachaController")
local UnitGachaCtrl=Client.GetController("UnitGachaController")
local UnitSkillGachaCtrl=Client.GetController("UnitSkillGachaController")
local CrateGachaCtrl=Client.GetController("CrateGachaController")
local AuraGachaCfg=require(ReplicatedStorage.Data.Config.AuraGachaConfig)
local CrateCfg=require(ReplicatedStorage.Data.Config.CrateConfig)
local UnitCore=require(ReplicatedStorage.Shared.Units.UnitCore)
local skillChannel=require(ReplicatedStorage.Utils.skillChannel)
local isRollingGacha=false
local skillReqCounter=5000
local unitReqCounter=5000
local CoinGachaHeaderLbl,CoinGachaBodyLbl
local GemGachaHeaderLbl,GemGachaBodyLbl
local RarityRank={
Divine=7,
Mythical=6,
Legendary=5,
Epic=4,
Rare=3,
Uncommon=2,
Common=1,
}
local function sortPoolEntries(list)
table.sort(list,function(a,b)
local ra=RarityRank[a.rarity] or 0
local rb=RarityRank[b.rarity] or 0
if ra~=rb then
return ra > rb
end
return tostring(a.name) < tostring(b.name)
end)
end
local skillPoolEntries={}
local skillIdByLabel={}
local skillOptions={}
pcall(function()
for _,s in pairs(Catalog.Skill.GetAll()) do
if skillChannel.AllowedIn(s,"SkillGacha") then
table.insert(skillPoolEntries,{
id=s.id,
name=s.name or s.id,
rarity=s.rarity or "Common",
})
end
end
sortPoolEntries(skillPoolEntries)
for _,entry in ipairs(skillPoolEntries) do
local lbl=string.format("[%s] %s",entry.rarity,entry.name)
skillIdByLabel[lbl]=entry.id
table.insert(skillOptions,lbl)
end
end)
local unitPoolEntries={}
local unitIdByLabel={}
local unitOptions={}
pcall(function()
for _,u in pairs(Catalog.Unit.GetAll()) do
if (tonumber(u.weight) or 0) > 0 and #(UnitCore.GetSkillPool(u.id) or {}) > 0 then
table.insert(unitPoolEntries,{
id=u.id,
name=u.name or u.id,
rarity=u.rarity or "Unit",
})
end
end
table.sort(unitPoolEntries,function(a,b)
return tostring(a.name) < tostring(b.name)
end)
for _,entry in ipairs(unitPoolEntries) do
local lbl=entry.name
unitIdByLabel[lbl]=entry.id
table.insert(unitOptions,lbl)
end
end)
local unitRarityOptions={ "Mythical","Legendary","Epic","Rare","Uncommon","Common" }
local oceanPoolEntries={}
local oceanSkinIdByLabel={}
local oceanSkinOptions={}
pcall(function()
local pool=CrateCfg.Crates and CrateCfg.Crates.crate_ocean_chest and CrateCfg.Crates.crate_ocean_chest.Pool or {}
for _,p in ipairs(pool) do
local skCat=Catalog.RodSkin and Catalog.RodSkin.GetById and Catalog.RodSkin.GetById(p.RodSkinId)
table.insert(oceanPoolEntries,{
id=p.RodSkinId,
name=(skCat and skCat.name) or p.RodSkinId,
rarity=(skCat and skCat.rarity) or "Epic",
})
end
sortPoolEntries(oceanPoolEntries)
for _,entry in ipairs(oceanPoolEntries) do
local lbl=string.format("[%s] %s",entry.rarity,entry.name)
oceanSkinIdByLabel[lbl]=entry.id
table.insert(oceanSkinOptions,lbl)
end
end)
local auraPoolEntries={}
local auraIdByLabel={}
local auraOptions={}
pcall(function()
local seenAura={}
for rarity,list in pairs(AuraGachaCfg.Pools or {}) do
for _,item in ipairs(list) do
local aId=type(item)=="table" and (item.id or item.auraId or item.AuraId) or item
if aId and not seenAura[aId] then
seenAura[aId]=true
local aCat=Catalog.Aura and Catalog.Aura.GetById and Catalog.Aura.GetById(aId)
table.insert(auraPoolEntries,{
id=aId,
name=(aCat and aCat.name) or tostring(aId),
rarity=(aCat and aCat.rarity) or rarity,
})
end
end
end
sortPoolEntries(auraPoolEntries)
for _,entry in ipairs(auraPoolEntries) do
local lbl=string.format("[%s] %s",entry.rarity,entry.name)
auraIdByLabel[lbl]=entry.id
table.insert(auraOptions,lbl)
end
end)
local dragonPoolEntries={}
local dragonSkinIdByLabel={}
local dragonSkinOptions={}
pcall(function()
local pool=CrateCfg.Crates and CrateCfg.Crates.crate_dragon_chest and CrateCfg.Crates.crate_dragon_chest.Pool or {}
for _,p in ipairs(pool) do
local skCat=Catalog.RodSkin and Catalog.RodSkin.GetById and Catalog.RodSkin.GetById(p.RodSkinId)
table.insert(dragonPoolEntries,{
id=p.RodSkinId,
name=(skCat and skCat.name) or p.RodSkinId,
rarity=(skCat and skCat.rarity) or "Epic",
})
end
sortPoolEntries(dragonPoolEntries)
for _,entry in ipairs(dragonPoolEntries) do
local lbl=string.format("[%s] %s",entry.rarity,entry.name)
dragonSkinIdByLabel[lbl]=entry.id
table.insert(dragonSkinOptions,lbl)
end
end)
local unitSkillIdByLabel={}
local function buildUnitSkillOptionsForUnit(unitId: string?)
table.clear(unitSkillIdByLabel)
local entries={}
local seen={}
pcall(function()
if unitId and unitId~="" then
for _,skId in ipairs(UnitCore.GetSkillPool(unitId) or {}) do
if not seen[skId] then
seen[skId]=true
local sCat=Catalog.Skill.GetById(skId)
table.insert(entries,{
id=skId,
name=(sCat and sCat.name) or skId,
rarity=(sCat and sCat.rarity) or "Common",
})
end
end
end
if #entries==0 then
for _,u in pairs(Catalog.Unit.GetAll()) do
for _,skId in ipairs(UnitCore.GetSkillPool(u.id) or {}) do
if not seen[skId] then
seen[skId]=true
local sCat=Catalog.Skill.GetById(skId)
table.insert(entries,{
id=skId,
name=(sCat and sCat.name) or skId,
rarity=(sCat and sCat.rarity) or "Common",
})
end
end
end
end
end)
sortPoolEntries(entries)
local opts={}
for _,entry in ipairs(entries) do
local lbl=string.format("[%s] %s",entry.rarity,entry.name)
unitSkillIdByLabel[lbl]=entry.id
table.insert(opts,lbl)
end
return opts
end
local TargetSkillIds={}
local TargetUnitIds={}
local TargetUnitRarities={ Mythical=true,Legendary=true }
local TargetOceanSkinIds={}
local TargetAuraIds={}
local TargetDragonSkinIds={}
local TargetUnitSkillIds={}
local AutoRollSkillToggleAPI,AutoRollUnitToggleAPI,AutoRollOceanToggleAPI
local AutoRollAuraToggleAPI,AutoRollDragonToggleAPI,AutoRollUnitSkillToggleAPI
local AutoRollOceanChest=false
local AutoRollDragonChest=false
local AutoRollUnitSkill=false
local RollStats={
Skill={ status="Idle",rolls=0,spent=0,last="None",hLbl=nil,bLbl=nil },
Unit={ status="Idle",rolls=0,spent=0,last="None",hLbl=nil,bLbl=nil },
Ocean={ status="Idle",rolls=0,spent=0,last="None",hLbl=nil,bLbl=nil },
Aura={ status="Idle",rolls=0,spent=0,last="None",hLbl=nil,bLbl=nil },
Dragon={ status="Idle",rolls=0,spent=0,last="None",hLbl=nil,bLbl=nil },
UnitSkill={ status="Idle",rolls=0,spent=0,last="None",hLbl=nil,bLbl=nil },
}
local gachaFailStreak={
Skill=0,
Unit=0,
Ocean=0,
Aura=0,
Dragon=0,
UnitSkill=0,
}
local function hasAnySelection(map): boolean
if type(map)~="table" then
return false
end
for _,v in pairs(map) do
if v==true then
return true
end
end
return false
end
local function refreshGachaStatusBoxes()
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
if not pd then
return
end
local coins=tonumber(pd.Coin) or 0
local gems=tonumber(pd.Gem) or 0
local sgPulls=(pd.SkillGacha and tonumber(pd.SkillGacha.CoinPullCount)) or 0
local nextSkill1x=20000 + (sgPulls * 5000)
local sgPityL=(pd.SkillGacha and pd.SkillGacha.Pity and pd.SkillGacha.Pity.Legendary) or 0
local sgPityM=(pd.SkillGacha and pd.SkillGacha.Pity and pd.SkillGacha.Pity.Mythical) or 0
local ugPulls=(pd.UnitGacha and tonumber(pd.UnitGacha.CoinPullCount)) or 0
local nextUnit1x=50000 + (ugPulls * 10000)
local ugPityL=(pd.UnitGacha and pd.UnitGacha.Pity and pd.UnitGacha.Pity.Legendary) or 0
local ugPityM=(pd.UnitGacha and pd.UnitGacha.Pity and pd.UnitGacha.Pity.Mythical) or 0
local agPityL=(pd.AuraGacha and pd.AuraGacha.Pity and pd.AuraGacha.Pity.Legendary) or 0
local agPityM=(pd.AuraGacha and pd.AuraGacha.Pity and pd.AuraGacha.Pity.Mythical) or 0
local agPityD=(pd.AuraGacha and pd.AuraGacha.Pity and pd.AuraGacha.Pity.Divine) or 0
local skillCredits=(pd.UnitGacha and tonumber(pd.UnitGacha.SkillRollCredits)) or 0
if RollStats.Skill.hLbl and RollStats.Skill.bLbl then
RollStats.Skill.hLbl.Text=string.format("Status: %s  •  Rolls: %d",RollStats.Skill.status,RollStats.Skill.rolls)
RollStats.Skill.bLbl.Text=string.format(
"Last: %s\nNext: %s Coins • Pity L:%d/50 M:%d/500",
RollStats.Skill.last,formatNumber(nextSkill1x),sgPityL,sgPityM
)
end
if RollStats.Unit.hLbl and RollStats.Unit.bLbl then
RollStats.Unit.hLbl.Text=string.format("Status: %s  •  Rolls: %d",RollStats.Unit.status,RollStats.Unit.rolls)
RollStats.Unit.bLbl.Text=string.format(
"Last: %s\nNext: %s Coins • Pity L:%d/100 M:%d/500",
RollStats.Unit.last,formatNumber(nextUnit1x),ugPityL,ugPityM
)
end
if RollStats.Ocean.hLbl and RollStats.Ocean.bLbl then
RollStats.Ocean.hLbl.Text=string.format("Status: %s  •  Opened: %d",RollStats.Ocean.status,RollStats.Ocean.rolls)
RollStats.Ocean.bLbl.Text=string.format(
"Last: %s\nCoins: %s • Spent: %s Coins",
RollStats.Ocean.last,formatNumber(coins),formatNumber(RollStats.Ocean.spent)
)
end
if RollStats.Aura.hLbl and RollStats.Aura.bLbl then
RollStats.Aura.hLbl.Text=string.format("Status: %s  •  Rolls: %d",RollStats.Aura.status,RollStats.Aura.rolls)
RollStats.Aura.bLbl.Text=string.format(
"Last: %s\nGems: %s • Pity L:%d/45 M:%d/150 D:%d/1000",
RollStats.Aura.last,formatNumber(gems),agPityL,agPityM,agPityD
)
end
if RollStats.Dragon.hLbl and RollStats.Dragon.bLbl then
RollStats.Dragon.hLbl.Text=string.format("Status: %s  •  Opened: %d",RollStats.Dragon.status,RollStats.Dragon.rolls)
RollStats.Dragon.bLbl.Text=string.format(
"Last: %s\nGems: %s • Spent: %s Gems",
RollStats.Dragon.last,formatNumber(gems),formatNumber(RollStats.Dragon.spent)
)
end
if RollStats.UnitSkill.hLbl and RollStats.UnitSkill.bLbl then
RollStats.UnitSkill.hLbl.Text=string.format("Status: %s  •  Rerolls: %d",RollStats.UnitSkill.status,RollStats.UnitSkill.rolls)
RollStats.UnitSkill.bLbl.Text=string.format(
"Last: %s\nGems: %s • Free Credits: %d",
RollStats.UnitSkill.last,formatNumber(gems),skillCredits
)
end
end)
end
local function doSkillBookRoll(count: number,isAuto: boolean?)
if isRollingGacha or FishingController:GetState()~="Idling" then
if not isAuto and FishingController:GetState()~="Idling" then
RollStats.Skill.status="Wait Fishing..."
refreshGachaStatusBoxes()
notify("Fishing Active","Wait until current fish is finished before rolling.",3)
end
return
end
if isAuto and not hasAnySelection(TargetSkillIds) then
_G.AutoFishConfig.AutoRollSkillBook=false
if AutoRollSkillToggleAPI then AutoRollSkillToggleAPI:UpdateState(false,false) end
RollStats.Skill.status="Select Target First"
refreshGachaStatusBoxes()
notify("Skill Book Roll","Please select at least 1 Target Skill first.",3)
return
end
isRollingGacha=true
RollStats.Skill.status=isAuto and "Auto Rolling..." or string.format("Rolling %dx...",count)
refreshGachaStatusBoxes()
task.spawn(function()
pcall(function()
local quote=SkillGachaCtrl and SkillGachaCtrl.GetQuote and SkillGachaCtrl.GetQuote:Fire(count)
local cost=(quote and tonumber(quote.coin_cost)) or (20000 * count)
local pd=PlayerDataV2Controller:Fetch()
local curCoin=(pd and tonumber(pd.Coin)) or 0
if curCoin < cost and ((quote and tonumber(quote.credits_used) or 0)==0) then
if isAuto then
_G.AutoFishConfig.AutoRollSkillBook=false
if AutoRollSkillToggleAPI then AutoRollSkillToggleAPI:UpdateState(false,false) end
end
RollStats.Skill.status="Not Enough Coins"
refreshGachaStatusBoxes()
notify("Skill Book Roll",string.format("Not enough Coins! Need %s (Have %s)",formatNumber(cost),formatNumber(curCoin)),3)
return
end
skillReqCounter += 1
local res=SkillGachaCtrl.Pull:Fire("Coin",count,skillReqCounter)
if res and res.ok and type(res.results)=="table" then
gachaFailStreak.Skill=0
local names={}
local hitTargetName=nil
for _,item in ipairs(res.results) do
local sCat=Catalog.Skill.GetById(item.skill_id)
local sName=(sCat and sCat.name) or tostring(item.skill_id)
table.insert(names,string.format("%s [%s]",sName,tostring(item.rarity)))
if TargetSkillIds[item.skill_id] then
hitTargetName=string.format("%s [%s]",sName,tostring(item.rarity))
end
end
local rolledStr=table.concat(names,", ")
RollStats.Skill.rolls += #res.results
RollStats.Skill.spent += (tonumber(res.coin_spent) or cost)
RollStats.Skill.last=rolledStr
RollStats.Skill.status=_G.AutoFishConfig.AutoRollSkillBook and "Auto Rolling..." or "Rolled"
if _G.AutoFishConfig.AutoEquipBestSkills then
task.delay(0.3,syncRodAndSkills)
end
if hitTargetName and _G.AutoFishConfig.AutoRollSkillBook then
_G.AutoFishConfig.AutoRollSkillBook=false
if AutoRollSkillToggleAPI then AutoRollSkillToggleAPI:UpdateState(false,false) end
RollStats.Skill.status="Target Reached!"
RollStats.Skill.last="[Target] " .. hitTargetName
notify("Target Reached!","Obtained " .. hitTargetName .. "! Auto Roll stopped.",5)
elseif not isAuto then
notify("Skill Book Roll",string.format("Rolled: %s",rolledStr),3)
end
refreshGachaStatusBoxes()
else
gachaFailStreak.Skill += 1
if isAuto and gachaFailStreak.Skill>=3 then
_G.AutoFishConfig.AutoRollSkillBook=false
if AutoRollSkillToggleAPI then AutoRollSkillToggleAPI:UpdateState(false,false) end
end
RollStats.Skill.status="Failed: " .. tostring(res and res.reason or "Error")
refreshGachaStatusBoxes()
end
end)
isRollingGacha=false
end)
end
local function doUnitRoll(count: number,isAuto: boolean?)
if isRollingGacha or FishingController:GetState()~="Idling" then
if not isAuto and FishingController:GetState()~="Idling" then
RollStats.Unit.status="Wait Fishing..."
refreshGachaStatusBoxes()
notify("Fishing Active","Wait until current fish is finished before rolling.",3)
end
return
end
if isAuto and not hasAnySelection(TargetUnitIds) and not hasAnySelection(TargetUnitRarities) then
_G.AutoFishConfig.AutoRollUnit=false
if AutoRollUnitToggleAPI then AutoRollUnitToggleAPI:UpdateState(false,false) end
RollStats.Unit.status="Select Target First"
refreshGachaStatusBoxes()
notify("Unit Roll","Please select Target Units or Rarity first.",3)
return
end
isRollingGacha=true
RollStats.Unit.status=isAuto and "Auto Rolling..." or string.format("Rolling %dx...",count)
refreshGachaStatusBoxes()
task.spawn(function()
pcall(function()
local quote=UnitGachaCtrl and UnitGachaCtrl.GetQuote and UnitGachaCtrl.GetQuote:Fire(count)
if quote and tonumber(quote.storage_available) and quote.storage_available < count then
if isAuto then
_G.AutoFishConfig.AutoRollUnit=false
if AutoRollUnitToggleAPI then AutoRollUnitToggleAPI:UpdateState(false,false) end
end
RollStats.Unit.status="Storage Full"
refreshGachaStatusBoxes()
notify("Unit Storage Full","Unit storage is full! Auto Roll stopped.",4)
return
end
local cost=(quote and tonumber(quote.coin_cost)) or (50000 * count)
local pd=PlayerDataV2Controller:Fetch()
local curCoin=(pd and tonumber(pd.Coin)) or 0
if curCoin < cost then
if isAuto then
_G.AutoFishConfig.AutoRollUnit=false
if AutoRollUnitToggleAPI then AutoRollUnitToggleAPI:UpdateState(false,false) end
end
RollStats.Unit.status="Not Enough Coins"
refreshGachaStatusBoxes()
notify("Unit Roll",string.format("Not enough Coins! Need %s (Have %s)",formatNumber(cost),formatNumber(curCoin)),3)
return
end
unitReqCounter += 1
local res=UnitGachaCtrl.Pull:Fire(count,unitReqCounter)
if res and res.ok and type(res.results)=="table" then
gachaFailStreak.Unit=0
local names={}
local hitTargetName=nil
local checkUnitId=hasAnySelection(TargetUnitIds)
local checkRarity=hasAnySelection(TargetUnitRarities)
for _,item in ipairs(res.results) do
local uCat=Catalog.Unit.GetById(item.unit_id)
local uName=(uCat and uCat.name) or tostring(item.unit_id)
local uRar=tostring(item.rarity or "Common")
table.insert(names,string.format("%s [%s]",uName,uRar))
local matchUnit=(not checkUnitId) or (TargetUnitIds[item.unit_id]==true)
local matchRar=(not checkRarity) or (TargetUnitRarities[uRar]==true)
if matchUnit and matchRar and (checkUnitId or checkRarity) then
hitTargetName=string.format("%s [%s]",uName,uRar)
end
end
local rolledStr=table.concat(names,", ")
RollStats.Unit.rolls += #res.results
RollStats.Unit.spent += (tonumber(res.coin_spent) or cost)
RollStats.Unit.last=rolledStr
RollStats.Unit.status=_G.AutoFishConfig.AutoRollUnit and "Auto Rolling..." or "Rolled"
if hitTargetName and _G.AutoFishConfig.AutoRollUnit then
_G.AutoFishConfig.AutoRollUnit=false
if AutoRollUnitToggleAPI then AutoRollUnitToggleAPI:UpdateState(false,false) end
RollStats.Unit.status="Target Reached!"
RollStats.Unit.last="[Target] " .. hitTargetName
notify("Target Reached!","Obtained " .. hitTargetName .. "! Auto Roll stopped.",5)
elseif not isAuto then
notify("Unit Roll",string.format("Rolled: %s",rolledStr),3)
end
refreshGachaStatusBoxes()
else
gachaFailStreak.Unit += 1
if isAuto and gachaFailStreak.Unit>=3 then
_G.AutoFishConfig.AutoRollUnit=false
if AutoRollUnitToggleAPI then AutoRollUnitToggleAPI:UpdateState(false,false) end
end
RollStats.Unit.status="Failed: " .. tostring(res and res.reason or "Error")
refreshGachaStatusBoxes()
end
end)
isRollingGacha=false
end)
end
local function doCrateRoll(crateId: string,count: number,isAuto: boolean?)
local isOcean=(crateId=="crate_ocean_chest")
local statObj=isOcean and RollStats.Ocean or RollStats.Dragon
if isRollingGacha or FishingController:GetState()~="Idling" then
if not isAuto and FishingController:GetState()~="Idling" then
statObj.status="Wait Fishing..."
refreshGachaStatusBoxes()
notify("Fishing Active","Wait until current fish is finished before opening chests.",3)
end
return
end
local targetMap=isOcean and TargetOceanSkinIds or TargetDragonSkinIds
if isAuto and not hasAnySelection(targetMap) then
if isOcean then
AutoRollOceanChest=false
if AutoRollOceanToggleAPI then AutoRollOceanToggleAPI:UpdateState(false,false) end
else
AutoRollDragonChest=false
if AutoRollDragonToggleAPI then AutoRollDragonToggleAPI:UpdateState(false,false) end
end
statObj.status="Select Target First"
refreshGachaStatusBoxes()
notify("Select Target Skin","Please select at least 1 Target Skin first.",3)
return
end
isRollingGacha=true
statObj.status=isAuto and "Auto Opening..." or string.format("Opening %dx...",count)
refreshGachaStatusBoxes()
task.spawn(function()
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
local curLvl=_R.getPlayerLevel(pd)
local pFloor=(pd and tonumber(pd.PullPriceFloor)) or 1
local cost=(CrateCfg and type(CrateCfg.GetPrice)=="function" and CrateCfg.GetPrice(crateId,count,curLvl,pFloor))
or (isOcean and (500000 * count) or (200 * count))
if isOcean then
local curCoin=(pd and tonumber(pd.Coin)) or 0
if curCoin < cost then
if isAuto then
AutoRollOceanChest=false
if AutoRollOceanToggleAPI then AutoRollOceanToggleAPI:UpdateState(false,false) end
end
statObj.status="Not Enough Coins"
refreshGachaStatusBoxes()
notify("Ocean Chest",string.format("Not enough Coins! Need %s (Have %s)",formatNumber(cost),formatNumber(curCoin)),3)
return
end
else
local curGem=(pd and tonumber(pd.Gem)) or 0
if curGem < cost then
if isAuto then
AutoRollDragonChest=false
if AutoRollDragonToggleAPI then AutoRollDragonToggleAPI:UpdateState(false,false) end
end
statObj.status="Not Enough Gems"
refreshGachaStatusBoxes()
notify("Dragon Chest",string.format("Not enough Gems! Need %s (Have %s)",formatNumber(cost),formatNumber(curGem)),3)
return
end
end
local res=CrateGachaCtrl.OpenPacket:Fire(crateId,count)
if res and res.ok and type(res.results)=="table" then
if isOcean then
gachaFailStreak.Ocean=0
else
gachaFailStreak.Dragon=0
end
local names={}
local hitTargetName=nil
for _,item in ipairs(res.results) do
local skCat=Catalog.RodSkin and Catalog.RodSkin.GetById and Catalog.RodSkin.GetById(item.rod_skin_id)
local skName=(skCat and skCat.name) or tostring(item.rod_skin_id)
table.insert(names,string.format("%s [%s]",skName,tostring(item.rarity)))
if targetMap[item.rod_skin_id] then
hitTargetName=string.format("%s [%s]",skName,tostring(item.rarity))
end
end
local rolledStr=table.concat(names,", ")
statObj.rolls += #res.results
statObj.spent += cost
statObj.last=rolledStr
local isStillAuto=isOcean and AutoRollOceanChest or AutoRollDragonChest
statObj.status=isStillAuto and "Auto Opening..." or "Opened"
if hitTargetName then
if isOcean and AutoRollOceanChest then
AutoRollOceanChest=false
if AutoRollOceanToggleAPI then AutoRollOceanToggleAPI:UpdateState(false,false) end
statObj.status="Target Reached!"
statObj.last="[Target] " .. hitTargetName
notify("Target Reached!","Obtained " .. hitTargetName .. "! Auto Open stopped.",5)
elseif (not isOcean) and AutoRollDragonChest then
AutoRollDragonChest=false
if AutoRollDragonToggleAPI then AutoRollDragonToggleAPI:UpdateState(false,false) end
statObj.status="Target Reached!"
statObj.last="[Target] " .. hitTargetName
notify("Target Reached!","Obtained " .. hitTargetName .. "! Auto Open stopped.",5)
end
elseif not isAuto then
notify(isOcean and "Ocean Chest" or "Dragon Chest",string.format("Opened: %s",rolledStr),3)
end
refreshGachaStatusBoxes()
else
if isOcean then
gachaFailStreak.Ocean += 1
if isAuto and gachaFailStreak.Ocean>=3 then
AutoRollOceanChest=false
if AutoRollOceanToggleAPI then AutoRollOceanToggleAPI:UpdateState(false,false) end
end
else
gachaFailStreak.Dragon += 1
if isAuto and gachaFailStreak.Dragon>=3 then
AutoRollDragonChest=false
if AutoRollDragonToggleAPI then AutoRollDragonToggleAPI:UpdateState(false,false) end
end
end
statObj.status="Failed: " .. tostring(res and res.reason or "Error")
refreshGachaStatusBoxes()
end
end)
isRollingGacha=false
end)
end
local function doAuraRoll(count: number,isAuto: boolean?)
if isRollingGacha or FishingController:GetState()~="Idling" then
if not isAuto and FishingController:GetState()~="Idling" then
RollStats.Aura.status="Wait Fishing..."
refreshGachaStatusBoxes()
notify("Fishing Active","Wait until current fish is finished before rolling.",3)
end
return
end
if isAuto and not hasAnySelection(TargetAuraIds) then
_G.AutoFishConfig.AutoRollAura=false
if AutoRollAuraToggleAPI then AutoRollAuraToggleAPI:UpdateState(false,false) end
RollStats.Aura.status="Select Target First"
refreshGachaStatusBoxes()
notify("Aura Roll","Please select at least 1 Target Aura first.",3)
return
end
isRollingGacha=true
RollStats.Aura.status=isAuto and "Auto Rolling..." or string.format("Rolling %dx...",count)
refreshGachaStatusBoxes()
task.spawn(function()
pcall(function()
local needGem=10 * count
local pd=PlayerDataV2Controller:Fetch()
local curGem=(pd and tonumber(pd.Gem)) or 0
local credits=(pd and pd.AuraGacha and tonumber(pd.AuraGacha.Credits)) or 0
if curGem < needGem and credits < count then
if isAuto then
_G.AutoFishConfig.AutoRollAura=false
if AutoRollAuraToggleAPI then AutoRollAuraToggleAPI:UpdateState(false,false) end
end
RollStats.Aura.status="Not Enough Gems"
refreshGachaStatusBoxes()
notify("Aura Roll",string.format("Not enough Gems! Need %d (Have %d)",needGem,curGem),3)
return
end
local res=AuraGachaCtrl.Pull:Fire(count)
if res and res.ok and type(res.results)=="table" then
gachaFailStreak.Aura=0
local names={}
local hitTargetName=nil
for _,item in ipairs(res.results) do
local aCat=Catalog.Aura and Catalog.Aura.GetById and Catalog.Aura.GetById(item.aura_id)
local aName=(aCat and aCat.name) or tostring(item.aura_id)
table.insert(names,string.format("%s [%s]",aName,tostring(item.rarity)))
if TargetAuraIds[item.aura_id] then
hitTargetName=string.format("%s [%s]",aName,tostring(item.rarity))
end
end
local rolledStr=table.concat(names,", ")
RollStats.Aura.rolls += #res.results
RollStats.Aura.spent += (tonumber(res.gem_spent) or needGem)
RollStats.Aura.last=rolledStr
RollStats.Aura.status=_G.AutoFishConfig.AutoRollAura and "Auto Rolling..." or "Rolled"
if hitTargetName and _G.AutoFishConfig.AutoRollAura then
_G.AutoFishConfig.AutoRollAura=false
if AutoRollAuraToggleAPI then AutoRollAuraToggleAPI:UpdateState(false,false) end
RollStats.Aura.status="Target Reached!"
RollStats.Aura.last="[Target] " .. hitTargetName
notify("Target Reached!","Obtained " .. hitTargetName .. "! Auto Roll stopped.",5)
elseif not isAuto then
notify("Aura Roll",string.format("Rolled: %s",rolledStr),3)
end
refreshGachaStatusBoxes()
else
gachaFailStreak.Aura += 1
if isAuto and gachaFailStreak.Aura>=3 then
_G.AutoFishConfig.AutoRollAura=false
if AutoRollAuraToggleAPI then AutoRollAuraToggleAPI:UpdateState(false,false) end
end
RollStats.Aura.status="Failed: " .. tostring(res and res.reason or "Error")
refreshGachaStatusBoxes()
end
end)
isRollingGacha=false
end)
end
local savedPreGachaState=nil
_G.AutoFishConfig._getSavedPreGachaState=function()
return savedPreGachaState
end
_G.AutoFishConfig._setSavedPreGachaState=function(st)
savedPreGachaState=st
end
local function isAnyGachaAutoRollActive(): boolean
local cfg=_G.AutoFishConfig
return (cfg and (cfg.AutoRollSkillBook or cfg.AutoRollUnit or cfg.AutoRollAura))
or AutoRollOceanChest
or AutoRollDragonChest
or AutoRollUnitSkill
end
local function stopAllAutoFishingForGacha()
local cfg=_G.AutoFishConfig
local wasActive=false
if cfg then
if cfg.Enabled or cfg.AutoCast or cfg.AutoReelClick or cfg.AutoSkill or cfg.AutoIslandQuest or cfg.AutoDailyQuest or cfg.AutoRodQuest or cfg.AutoRaidDungeon or cfg.AutoWorldBoss or cfg.AutoSuperBoss or cfg.AutoFarmRaidTicket or cfg.AutoSummonSuperBoss then
wasActive=true
if not savedPreGachaState then
savedPreGachaState={
Enabled=cfg.Enabled,
AutoCast=cfg.AutoCast,
AutoFirstPull=cfg.AutoFirstPull,
AutoReelClick=cfg.AutoReelClick,
AutoQTE=cfg.AutoQTE,
AutoSkill=cfg.AutoSkill,
AutoIslandQuest=cfg.AutoIslandQuest,
AutoDailyQuest=cfg.AutoDailyQuest,
AutoRodQuest=cfg.AutoRodQuest,
AutoRaidDungeon=cfg.AutoRaidDungeon,
AutoWorldBoss=cfg.AutoWorldBoss,
AutoSuperBoss=cfg.AutoSuperBoss,
AutoFarmRaidTicket=cfg.AutoFarmRaidTicket,
AutoSummonSuperBoss=cfg.AutoSummonSuperBoss,
}
end
end
cfg.Enabled=false
cfg.AutoCast=false
cfg.AutoFirstPull=false
cfg.AutoReelClick=false
cfg.AutoQTE=false
cfg.AutoSkill=false
cfg.AutoIslandQuest=false
cfg.AutoDailyQuest=false
cfg.AutoRodQuest=false
cfg.AutoRaidDungeon=false
cfg.AutoWorldBoss=false
cfg.AutoSuperBoss=false
cfg.AutoFarmRaidTicket=false
cfg.AutoSummonSuperBoss=false
cfg._activeTargetCastSpot=nil
if type(cfg._updateDailyToggle)=="function" then
pcall(cfg._updateDailyToggle,false)
end
if type(cfg._updateRaidBossToggles)=="function" then
pcall(cfg._updateRaidBossToggles)
end
end
HoldingCast=false
pcall(function()
fireInputAction("FishingPrimary",false)
end)
if AutoFishToggleAPI then AutoFishToggleAPI:UpdateState(false,false) end
if AutoCastToggleAPI then AutoCastToggleAPI:UpdateState(false,false) end
if AutoMiniGameToggleAPI then AutoMiniGameToggleAPI:UpdateState(false,false) end
if AutoSkillToggleAPI then AutoSkillToggleAPI:UpdateState(false,false) end
if AutoIslandQuestToggleAPI then AutoIslandQuestToggleAPI:UpdateState(false,false) end
if AutoRodQuestToggleAPI then AutoRodQuestToggleAPI:UpdateState(false,false) end
if FishingController:GetState()~="Idling" then
forceResetFishingState()
wasActive=true
end
if wasActive then
notify("Auto Fishing Paused","Paused Auto Fishing features while Gacha Auto Roll is running.",3)
end
end
local function restoreAutoFishingAfterGacha()
if not savedPreGachaState or isAnyGachaAutoRollActive() then
return
end
local cfg=_G.AutoFishConfig
local st=savedPreGachaState
savedPreGachaState=nil
if cfg and st then
cfg.Enabled=st.Enabled
cfg.AutoCast=st.AutoCast
cfg.AutoFirstPull=st.AutoFirstPull
cfg.AutoReelClick=st.AutoReelClick
cfg.AutoQTE=st.AutoQTE
cfg.AutoSkill=st.AutoSkill
cfg.AutoIslandQuest=st.AutoIslandQuest
cfg.AutoDailyQuest=st.AutoDailyQuest
cfg.AutoRodQuest=st.AutoRodQuest
cfg.AutoRaidDungeon=st.AutoRaidDungeon
cfg.AutoWorldBoss=st.AutoWorldBoss
cfg.AutoSuperBoss=st.AutoSuperBoss
cfg.AutoFarmRaidTicket=st.AutoFarmRaidTicket
cfg.AutoSummonSuperBoss=st.AutoSummonSuperBoss
if AutoFishToggleAPI then AutoFishToggleAPI:UpdateState(cfg.Enabled,false) end
if AutoCastToggleAPI then AutoCastToggleAPI:UpdateState(cfg.AutoCast,false) end
if AutoMiniGameToggleAPI then AutoMiniGameToggleAPI:UpdateState(cfg.AutoFirstPull and cfg.AutoReelClick and cfg.AutoQTE,false) end
if AutoSkillToggleAPI then AutoSkillToggleAPI:UpdateState(cfg.AutoSkill,false) end
if AutoIslandQuestToggleAPI then AutoIslandQuestToggleAPI:UpdateState(cfg.AutoIslandQuest,false) end
if AutoRodQuestToggleAPI then AutoRodQuestToggleAPI:UpdateState(cfg.AutoRodQuest,false) end
if type(cfg._updateDailyToggle)=="function" then
pcall(cfg._updateDailyToggle,cfg.AutoDailyQuest)
end
if type(cfg._updateRaidBossToggles)=="function" then
pcall(cfg._updateRaidBossToggles)
end
notify("Auto Fishing Resumed","Restored previous Auto Fishing & Quest toggles after Gacha Auto Roll.",3)
end
end
local SkillRollCard=createSectionCard(TabGacha.Left,"Skill Book Roll","skill_book",true)
SkillRollCard:AddMultiDropdown("Target Skills",skillOptions,{},function(selMap)
table.clear(TargetSkillIds)
for lbl,isSel in pairs(selMap) do
if isSel and skillIdByLabel[lbl] then
TargetSkillIds[skillIdByLabel[lbl]]=true
end
end
end)
AutoRollSkillToggleAPI=SkillRollCard:AddToggle("Auto Roll",_G.AutoFishConfig.AutoRollSkillBook,function(val)
if val and not hasAnySelection(TargetSkillIds) then
_G.AutoFishConfig.AutoRollSkillBook=false
task.defer(function()
if AutoRollSkillToggleAPI then AutoRollSkillToggleAPI:UpdateState(false,false) end
end)
RollStats.Skill.status="Select Target First"
refreshGachaStatusBoxes()
notify("Skill Book Roll","Select Target Skills first.",3)
return
end
if val then
stopAllAutoFishingForGacha()
end
_G.AutoFishConfig.AutoRollSkillBook=val
if not val then
task.defer(restoreAutoFishingAfterGacha)
end
RollStats.Skill.status=val and "Auto Rolling..." or "Idle"
refreshGachaStatusBoxes()
end)
SkillRollCard:AddButtonRow("Roll 1x",function()
doSkillBookRoll(1,false)
end,"Roll 10x",function()
doSkillBookRoll(10,false)
end)
RollStats.Skill.hLbl,RollStats.Skill.bLbl=SkillRollCard:AddInfoParagraph(
"Status: Idle  •  Rolls: 0",
"Last: None\nLoading skill pity..."
)
local UnitRollCard=createSectionCard(TabGacha.Left,"Unit Roll","unit_crest",true)
UnitRollCard:AddMultiDropdown("Target Units",unitOptions,{},function(selMap)
table.clear(TargetUnitIds)
for lbl,isSel in pairs(selMap) do
if isSel and unitIdByLabel[lbl] then
TargetUnitIds[unitIdByLabel[lbl]]=true
end
end
end)
UnitRollCard:AddMultiDropdown("Target Rarity",unitRarityOptions,TargetUnitRarities,function(selMap)
for _,r in ipairs(unitRarityOptions) do
TargetUnitRarities[r]=(selMap[r]==true)
end
end)
AutoRollUnitToggleAPI=UnitRollCard:AddToggle("Auto Roll",_G.AutoFishConfig.AutoRollUnit,function(val)
if val and not hasAnySelection(TargetUnitIds) and not hasAnySelection(TargetUnitRarities) then
_G.AutoFishConfig.AutoRollUnit=false
task.defer(function()
if AutoRollUnitToggleAPI then AutoRollUnitToggleAPI:UpdateState(false,false) end
end)
RollStats.Unit.status="Select Target First"
refreshGachaStatusBoxes()
notify("Unit Roll","Select Target Units or Rarity first.",3)
return
end
if val then
stopAllAutoFishingForGacha()
end
_G.AutoFishConfig.AutoRollUnit=val
if not val then
task.defer(restoreAutoFishingAfterGacha)
end
RollStats.Unit.status=val and "Auto Rolling..." or "Idle"
refreshGachaStatusBoxes()
end)
UnitRollCard:AddButtonRow("Roll 1x",function()
doUnitRoll(1,false)
end,"Roll 10x",function()
doUnitRoll(10,false)
end)
RollStats.Unit.hLbl,RollStats.Unit.bLbl=UnitRollCard:AddInfoParagraph(
"Status: Idle  •  Rolls: 0",
"Last: None\nLoading unit pity..."
)
local OceanRollCard=createSectionCard(TabGacha.Left,"Ocean Chest","ocean_chest",true)
OceanRollCard:AddMultiDropdown("Target Skins",oceanSkinOptions,{},function(selMap)
table.clear(TargetOceanSkinIds)
for lbl,isSel in pairs(selMap) do
if isSel and oceanSkinIdByLabel[lbl] then
TargetOceanSkinIds[oceanSkinIdByLabel[lbl]]=true
end
end
end)
AutoRollOceanToggleAPI=OceanRollCard:AddToggle("Auto Open",false,function(val)
if val and not hasAnySelection(TargetOceanSkinIds) then
AutoRollOceanChest=false
task.defer(function()
if AutoRollOceanToggleAPI then AutoRollOceanToggleAPI:UpdateState(false,false) end
end)
RollStats.Ocean.status="Select Target First"
refreshGachaStatusBoxes()
notify("Ocean Chest","Select Target Skins first.",3)
return
end
if val then
stopAllAutoFishingForGacha()
end
AutoRollOceanChest=val
if not val then
task.defer(restoreAutoFishingAfterGacha)
end
RollStats.Ocean.status=val and "Auto Opening..." or "Idle"
refreshGachaStatusBoxes()
end)
OceanRollCard:AddButtonRow("Open 1x",function()
doCrateRoll("crate_ocean_chest",1,false)
end,"Open 10x",function()
doCrateRoll("crate_ocean_chest",10,false)
end)
RollStats.Ocean.hLbl,RollStats.Ocean.bLbl=OceanRollCard:AddInfoParagraph(
"Status: Idle  •  Opened: 0",
"Last: None\nLoading coins balance..."
)
local AuraRollCard=createSectionCard(TabGacha.Right,"Aura Roll","aura_sparkle",true)
AuraRollCard:AddMultiDropdown("Target Auras",auraOptions,{},function(selMap)
table.clear(TargetAuraIds)
for lbl,isSel in pairs(selMap) do
if isSel and auraIdByLabel[lbl] then
TargetAuraIds[auraIdByLabel[lbl]]=true
end
end
end)
AutoRollAuraToggleAPI=AuraRollCard:AddToggle("Auto Roll",_G.AutoFishConfig.AutoRollAura,function(val)
if val and not hasAnySelection(TargetAuraIds) then
_G.AutoFishConfig.AutoRollAura=false
task.defer(function()
if AutoRollAuraToggleAPI then AutoRollAuraToggleAPI:UpdateState(false,false) end
end)
RollStats.Aura.status="Select Target First"
refreshGachaStatusBoxes()
notify("Aura Roll","Select Target Auras first.",3)
return
end
if val then
stopAllAutoFishingForGacha()
end
_G.AutoFishConfig.AutoRollAura=val
if not val then
task.defer(restoreAutoFishingAfterGacha)
end
RollStats.Aura.status=val and "Auto Rolling..." or "Idle"
refreshGachaStatusBoxes()
end)
AuraRollCard:AddButtonRow("Roll 1x",function()
doAuraRoll(1,false)
end,"Roll 10x",function()
doAuraRoll(10,false)
end)
RollStats.Aura.hLbl,RollStats.Aura.bLbl=AuraRollCard:AddInfoParagraph(
"Status: Idle  •  Rolls: 0",
"Last: None\nLoading aura pity..."
)
local DragonRollCard=createSectionCard(TabGacha.Right,"Dragon Chest","dragon_crest",true)
DragonRollCard:AddMultiDropdown("Target Skins",dragonSkinOptions,{},function(selMap)
table.clear(TargetDragonSkinIds)
for lbl,isSel in pairs(selMap) do
if isSel and dragonSkinIdByLabel[lbl] then
TargetDragonSkinIds[dragonSkinIdByLabel[lbl]]=true
end
end
end)
AutoRollDragonToggleAPI=DragonRollCard:AddToggle("Auto Open",false,function(val)
if val and not hasAnySelection(TargetDragonSkinIds) then
AutoRollDragonChest=false
task.defer(function()
if AutoRollDragonToggleAPI then AutoRollDragonToggleAPI:UpdateState(false,false) end
end)
RollStats.Dragon.status="Select Target First"
refreshGachaStatusBoxes()
notify("Dragon Chest","Select Target Skins first.",3)
return
end
if val then
stopAllAutoFishingForGacha()
end
AutoRollDragonChest=val
if not val then
task.defer(restoreAutoFishingAfterGacha)
end
RollStats.Dragon.status=val and "Auto Opening..." or "Idle"
refreshGachaStatusBoxes()
end)
DragonRollCard:AddButtonRow("Open 1x",function()
doCrateRoll("crate_dragon_chest",1,false)
end,"Open 10x",function()
doCrateRoll("crate_dragon_chest",10,false)
end)
RollStats.Dragon.hLbl,RollStats.Dragon.bLbl=DragonRollCard:AddInfoParagraph(
"Status: Idle  •  Opened: 0",
"Last: None\nLoading gems balance..."
)
local UnitSkillRollCard=createSectionCard(TabGacha.Right,"Unit Skill Reroll","reroll_bolt",true)
local selectedUnitEntry="None"
local unitMapByLabel={}
local unitIdByOwnedLabel={}
local TargetUnitSkillDropdownAPI
local function buildOwnedUnitList()
table.clear(unitMapByLabel)
table.clear(unitIdByOwnedLabel)
local list={}
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
local owned=pd and pd.Units and pd.Units.Owned
if type(owned)=="table" then
for uid,uData in pairs(owned) do
local uCat=Catalog.Unit.GetById(uData.UnitId)
local uName=(uCat and uCat.name) or tostring(uData.UnitId)
local shortUid=string.sub(tostring(uid),1,4)
local label=string.format("%s [%s] #%s",uName,tostring(uData.Rarity or "Common"),shortUid)
unitMapByLabel[label]=uid
unitIdByOwnedLabel[label]=uData.UnitId
table.insert(list,label)
end
end
end)
table.sort(list)
if #list==0 then
table.insert(list,"None")
end
return list
end
local initUnitList=buildOwnedUnitList()
selectedUnitEntry=initUnitList[1] or "None"
local initUnitSkillOpts=buildUnitSkillOptionsForUnit(unitIdByOwnedLabel[selectedUnitEntry])
local UnitSelectDropdownAPI=UnitSkillRollCard:AddSingleDropdown("Select Unit",initUnitList,selectedUnitEntry,function(sel)
selectedUnitEntry=sel
if TargetUnitSkillDropdownAPI then
local newSkillOpts=buildUnitSkillOptionsForUnit(unitIdByOwnedLabel[sel])
table.clear(TargetUnitSkillIds)
TargetUnitSkillDropdownAPI:SetOptions(newSkillOpts,{})
end
end)
TargetUnitSkillDropdownAPI=UnitSkillRollCard:AddMultiDropdown("Target Skills",initUnitSkillOpts,{},function(selMap)
table.clear(TargetUnitSkillIds)
for lbl,isSel in pairs(selMap) do
if isSel and unitSkillIdByLabel[lbl] then
TargetUnitSkillIds[unitSkillIdByLabel[lbl]]=true
end
end
end)
local function doUnitSkillReroll(isAuto: boolean?)
local targetUid=unitMapByLabel[selectedUnitEntry]
if not targetUid then
if isAuto then
AutoRollUnitSkill=false
if AutoRollUnitSkillToggleAPI then AutoRollUnitSkillToggleAPI:UpdateState(false,false) end
end
RollStats.UnitSkill.status="Select Unit First"
refreshGachaStatusBoxes()
notify("Unit Skill Reroll","Select an owned unit first.",3)
return
end
if isAuto and not hasAnySelection(TargetUnitSkillIds) then
AutoRollUnitSkill=false
if AutoRollUnitSkillToggleAPI then AutoRollUnitSkillToggleAPI:UpdateState(false,false) end
RollStats.UnitSkill.status="Select Target First"
refreshGachaStatusBoxes()
notify("Unit Skill Reroll","Select Target Skills first.",3)
return
end
if isRollingGacha then
return
end
isRollingGacha=true
RollStats.UnitSkill.status=isAuto and "Auto Rerolling..." or "Rerolling..."
refreshGachaStatusBoxes()
task.spawn(function()
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
local uData=pd and pd.Units and pd.Units.Owned and pd.Units.Owned[targetUid]
if isAuto and uData and uData.SkillBookId and TargetUnitSkillIds[uData.SkillBookId] then
AutoRollUnitSkill=false
if AutoRollUnitSkillToggleAPI then AutoRollUnitSkillToggleAPI:UpdateState(false,false) end
local sCat=Catalog.Skill.GetById(uData.SkillBookId)
local sName=tostring(sCat and sCat.name or uData.SkillBookId)
RollStats.UnitSkill.status="Target Reached!"
RollStats.UnitSkill.last="[Target] " .. sName
refreshGachaStatusBoxes()
notify("Target Reached!","Unit already has " .. sName .. "!",4)
return
end
local credits=(pd and pd.UnitGacha and tonumber(pd.UnitGacha.SkillRollCredits)) or 0
local gems=(pd and tonumber(pd.Gem)) or 0
if credits < 1 and gems < 200 then
if isAuto then
AutoRollUnitSkill=false
if AutoRollUnitSkillToggleAPI then AutoRollUnitSkillToggleAPI:UpdateState(false,false) end
end
RollStats.UnitSkill.status="Not Enough Gems"
refreshGachaStatusBoxes()
notify("Unit Skill Reroll",string.format("Not enough Gems! Need 200 (Have %d)",gems),3)
return
end
local res=UnitSkillGachaCtrl.SkillRollRequest:Fire(targetUid)
if res and res.ok then
gachaFailStreak.UnitSkill=0
local sCat=res.skill_id and Catalog.Skill.GetById(res.skill_id)
local sName=(sCat and sCat.name) or tostring(res.skill_id)
local sRarity=(sCat and sCat.rarity) or "Common"
local rolledStr=string.format("%s [%s]",sName,sRarity)
RollStats.UnitSkill.rolls += 1
RollStats.UnitSkill.last=rolledStr
RollStats.UnitSkill.status=AutoRollUnitSkill and "Auto Rerolling..." or "Rerolled"
if TargetUnitSkillIds[res.skill_id] and AutoRollUnitSkill then
AutoRollUnitSkill=false
if AutoRollUnitSkillToggleAPI then AutoRollUnitSkillToggleAPI:UpdateState(false,false) end
RollStats.UnitSkill.status="Target Reached!"
RollStats.UnitSkill.last="[Target] " .. rolledStr
notify("Target Reached!",string.format("Obtained %s! Auto Reroll stopped.",rolledStr),5)
elseif not isAuto then
notify("Unit Skill Reroll",string.format("Rolled: %s",rolledStr),3)
end
refreshGachaStatusBoxes()
else
gachaFailStreak.UnitSkill += 1
if isAuto and gachaFailStreak.UnitSkill>=3 then
AutoRollUnitSkill=false
if AutoRollUnitSkillToggleAPI then AutoRollUnitSkillToggleAPI:UpdateState(false,false) end
end
RollStats.UnitSkill.status="Failed: " .. tostring(res and res.reason or "Error")
refreshGachaStatusBoxes()
end
end)
isRollingGacha=false
end)
end
AutoRollUnitSkillToggleAPI=UnitSkillRollCard:AddToggle("Auto Reroll",false,function(val)
if val and (not unitMapByLabel[selectedUnitEntry] or not hasAnySelection(TargetUnitSkillIds)) then
AutoRollUnitSkill=false
task.defer(function()
if AutoRollUnitSkillToggleAPI then AutoRollUnitSkillToggleAPI:UpdateState(false,false) end
end)
RollStats.UnitSkill.status="Select Unit & Target"
refreshGachaStatusBoxes()
notify("Unit Skill Reroll","Select a Unit and Target Skills first.",3)
return
end
if val then
stopAllAutoFishingForGacha()
end
AutoRollUnitSkill=val
if not val then
task.defer(restoreAutoFishingAfterGacha)
end
RollStats.UnitSkill.status=val and "Auto Rerolling..." or "Idle"
refreshGachaStatusBoxes()
end)
UnitSkillRollCard:AddButtonRow("Reroll 1x",function()
doUnitSkillReroll(false)
end,"Refresh Units",function()
local list=buildOwnedUnitList()
selectedUnitEntry=list[1] or "None"
UnitSelectDropdownAPI:SetOptions(list,selectedUnitEntry)
if TargetUnitSkillDropdownAPI then
local newSkillOpts=buildUnitSkillOptionsForUnit(unitIdByOwnedLabel[selectedUnitEntry])
table.clear(TargetUnitSkillIds)
TargetUnitSkillDropdownAPI:SetOptions(newSkillOpts,{})
end
RollStats.UnitSkill.status="Units Refreshed"
refreshGachaStatusBoxes()
notify("Units Refreshed","Updated owned units list.",2)
end)
RollStats.UnitSkill.hLbl,RollStats.UnitSkill.bLbl=UnitSkillRollCard:AddInfoParagraph(
"Status: Idle  •  Rerolls: 0",
"Last: None\nLoading gems and credits..."
)
TabGacha.NavBtn.MouseButton1Click:Connect(function()
refreshGachaStatusBoxes()
end)
task.spawn(function()
refreshGachaStatusBoxes()
while task.wait(1.6) and ScreenGui and ScreenGui.Parent do
refreshGachaStatusBoxes()
local cfg=_G.AutoFishConfig
if savedPreGachaState and not isRollingGacha and not isAnyGachaAutoRollActive() then
restoreAutoFishingAfterGacha()
elseif cfg and not isRollingGacha and not IsSelling and not IsDoingQuest and FishingController:GetState()=="Idling" then
if cfg.AutoRollSkillBook then
doSkillBookRoll(1,true)
elseif cfg.AutoRollUnit then
doUnitRoll(1,true)
elseif AutoRollOceanChest then
doCrateRoll("crate_ocean_chest",1,true)
elseif cfg.AutoRollAura then
doAuraRoll(1,true)
elseif AutoRollDragonChest then
doCrateRoll("crate_dragon_chest",1,true)
elseif AutoRollUnitSkill then
doUnitSkillReroll(true)
end
end
end
end)
end)()
;(function()
local TabVehicle=_G.AutoFishConfig and _G.AutoFishConfig._tabVehicle
if not TabVehicle then
return
end
local VEHICLE_OPTIONS={
"Truck (Free • Spd 30)",
"Red Truck (500K • Spd 50)",
}
local VEHICLE_LABEL_TO_ID={
["Truck (Free • Spd 30)"]="truck",
["Red Truck (500K • Spd 50)"]="red_truck",
}
local VEHICLE_ID_TO_LABEL={
truck="Truck (Free • Spd 30)",
red_truck="Red Truck (500K • Spd 50)",
}
local VehicleCard=createSectionCard(TabVehicle.Left,"Vehicle Selection","vehicle",true)
local VehicleDropdownAPI=nil
local SmartFallbackToggleAPI=nil
local VehicleHeaderLbl,VehicleBodyLbl=nil,nil
local function isCarRedTruck(carMdl: Instance?): boolean
if not carMdl then
return false
end
local spd=tonumber(carMdl:GetAttribute("Speed")) or 0
return spd > 35 or (carMdl:FindFirstChild("three",true)~=nil)
end
local function refreshVehicleStatusBox()
if not (VehicleHeaderLbl and VehicleBodyLbl) then
return
end
pcall(function()
local cfg=_G.AutoFishConfig
local selId=(cfg and cfg.SelectedVehicle=="red_truck") and "red_truck" or "truck"
local selTitle=(selId=="red_truck") and "Red Truck (500K • Spd 50)" or "Truck (Free • Spd 30)"
local pd=PlayerDataV2Controller and PlayerDataV2Controller:Fetch()
local coins=(pd and tonumber(pd.Coin)) or 0
local carsFolder=workspace:FindFirstChild("Cars")
local myCar=carsFolder and carsFolder:FindFirstChild(tostring(LocalPlayer.UserId))
local spawnedStr="None"
if myCar then
local isRed=isCarRedTruck(myCar)
local spd=tonumber(myCar:GetAttribute("Speed")) or (isRed and 50 or 30)
local seat=myCar:FindFirstChild("DSeat")
local char=LocalPlayer.Character
local hum=char and char:FindFirstChildOfClass("Humanoid")
local seatedTag=(seat and hum and seat.Occupant==hum) and " [Seated]" or ""
spawnedStr=string.format("%s (Spd %d)%s",isRed and "Red Truck" or "Truck",spd,seatedTag)
end
local smartOn=(cfg and cfg.SmartVehicleFallback~=false)
VehicleHeaderLbl.Text="Selected: " .. selTitle
VehicleBodyLbl.Text=string.format(
"Spawned: %s\nCoins: %s  •  Fallback: %s",
spawnedStr,
formatNumber(coins),
smartOn and "ON" or "OFF"
)
end)
end
local defaultVehId=(_G.AutoFishConfig and _G.AutoFishConfig.SelectedVehicle=="red_truck") and "red_truck" or "truck"
VehicleDropdownAPI=VehicleCard:AddSingleDropdown(
"Travel Vehicle",
VEHICLE_OPTIONS,
VEHICLE_ID_TO_LABEL[defaultVehId] or VEHICLE_OPTIONS[1],
function(selLabel)
local chosenId=VEHICLE_LABEL_TO_ID[selLabel] or "truck"
_G.AutoFishConfig.SelectedVehicle=chosenId
if type(_G.AutoFishConfig._saveVehicleSystemSetting)=="function" then
pcall(_G.AutoFishConfig._saveVehicleSystemSetting)
end
refreshVehicleStatusBox()
notify(
"Vehicle Selected",
chosenId=="red_truck"
and "Selected Red Truck (500K Coins • Speed 50)."
or "Selected Truck (Free • Speed 30).",
3
)
end
)
SmartFallbackToggleAPI=VehicleCard:AddToggle(
"Smart Fallback (< 500K Coins)",
_G.AutoFishConfig.SmartVehicleFallback~=false,
function(val)
_G.AutoFishConfig.SmartVehicleFallback=val
if type(_G.AutoFishConfig._saveVehicleSystemSetting)=="function" then
pcall(_G.AutoFishConfig._saveVehicleSystemSetting)
end
refreshVehicleStatusBox()
notify(
"Smart Coin Fallback",
val and "Smart Coin Fallback enabled." or "Smart Coin Fallback disabled.",
3
)
end
)
VehicleHeaderLbl,VehicleBodyLbl=VehicleCard:AddInfoParagraph(
"Selected: Truck (Free • Spd 30)",
"Checking spawned vehicle and coins..."
)
_G.AutoFishConfig._updateVehicleUI=function()
local cfg=_G.AutoFishConfig
local selId=(cfg and cfg.SelectedVehicle=="red_truck") and "red_truck" or "truck"
if VehicleDropdownAPI then
VehicleDropdownAPI:SetOptions(VEHICLE_OPTIONS,VEHICLE_ID_TO_LABEL[selId] or VEHICLE_OPTIONS[1])
end
if SmartFallbackToggleAPI then
SmartFallbackToggleAPI:UpdateState(cfg and cfg.SmartVehicleFallback~=false,false)
end
refreshVehicleStatusBox()
end
TabVehicle.NavBtn.MouseButton1Click:Connect(function()
refreshVehicleStatusBox()
end)
task.spawn(function()
task.wait(1.0)
refreshVehicleStatusBox()
while task.wait(2.5) and ScreenGui and ScreenGui.Parent do
refreshVehicleStatusBox()
end
end)
end)()
;(function()
local ConfigRootFolder="SerennityHub"
local ConfigSubFolder="SerennityHub/Configs_v11"
local SystemSettingsPath="SerennityHub/settings_v11.json"
local SystemSettings={
AutoLoadConfig=false,
SelectedConfig="default",
AutoExecute=false,
AntiAFK=true,
BoostFPS=true,
MenuKeybind="RightControl",
AutoFishKeybind="F",
SelectedVehicle="truck",
SmartVehicleFallback=true,
}
local function ensureConfigFolders()
pcall(function()
if typeof(isfolder)=="function" and typeof(makefolder)=="function" then
if not isfolder(ConfigRootFolder) then
makefolder(ConfigRootFolder)
end
if not isfolder(ConfigSubFolder) then
makefolder(ConfigSubFolder)
end
end
end)
end
local function saveSystemSettings()
ensureConfigFolders()
pcall(function()
if typeof(writefile)=="function" then
writefile(SystemSettingsPath,HttpService:JSONEncode(SystemSettings))
end
end)
end
_G.AutoFishConfig._saveVehicleSystemSetting=function()
SystemSettings.SelectedVehicle=(_G.AutoFishConfig.SelectedVehicle=="red_truck") and "red_truck" or "truck"
SystemSettings.SmartVehicleFallback=(_G.AutoFishConfig.SmartVehicleFallback~=false)
saveSystemSettings()
end
local function loadSystemSettings()
ensureConfigFolders()
pcall(function()
if typeof(isfile)=="function" and typeof(readfile)=="function" and isfile(SystemSettingsPath) then
local decoded=HttpService:JSONDecode(readfile(SystemSettingsPath))
if type(decoded)=="table" then
if type(decoded.AutoLoadConfig)=="boolean" then
SystemSettings.AutoLoadConfig=decoded.AutoLoadConfig
end
if type(decoded.SelectedConfig)=="string" and #decoded.SelectedConfig > 0 then
SystemSettings.SelectedConfig=decoded.SelectedConfig
end
if type(decoded.AutoExecute)=="boolean" then
SystemSettings.AutoExecute=decoded.AutoExecute
end
if type(decoded.AntiAFK)=="boolean" then
SystemSettings.AntiAFK=decoded.AntiAFK
_G.AutoFishConfig.AntiAFK=decoded.AntiAFK
end
if type(decoded.BoostFPS)=="boolean" then
SystemSettings.BoostFPS=decoded.BoostFPS
_G.AutoFishConfig.BoostFPS=decoded.BoostFPS
end
if type(decoded.MenuKeybind)=="string" and #decoded.MenuKeybind > 0 then
SystemSettings.MenuKeybind=decoded.MenuKeybind
_G.AutoFishConfig.MenuKeybind=decoded.MenuKeybind
end
if type(decoded.AutoFishKeybind)=="string" and #decoded.AutoFishKeybind > 0 then
SystemSettings.AutoFishKeybind=decoded.AutoFishKeybind
_G.AutoFishConfig.AutoFishKeybind=decoded.AutoFishKeybind
end
if decoded.SelectedVehicle=="red_truck" or decoded.SelectedVehicle=="truck" then
SystemSettings.SelectedVehicle=decoded.SelectedVehicle
_G.AutoFishConfig.SelectedVehicle=decoded.SelectedVehicle
end
if type(decoded.SmartVehicleFallback)=="boolean" then
SystemSettings.SmartVehicleFallback=decoded.SmartVehicleFallback
_G.AutoFishConfig.SmartVehicleFallback=decoded.SmartVehicleFallback
end
end
end
end)
end
local function sanitizeConfigName(raw: string): string
local clean=string.gsub(raw or "","[<>:\"/\\|%?%*%c]","")
clean=string.gsub(clean,"^%s*(.-)%s*$","%1")
return clean
end
local function getSavedConfigNames(): { string }
ensureConfigFolders()
local names={}
pcall(function()
if typeof(listfiles)=="function" then
for _,fpath in ipairs(listfiles(ConfigSubFolder)) do
local fname=string.match(fpath,"([^/\\]+)%.json$")
if fname and #fname > 0 then
table.insert(names,fname)
end
end
end
end)
table.sort(names)
if #names==0 then
table.insert(names,"default")
end
return names
end
local function writeConfigToFile(cfgName: string): boolean
local clean=sanitizeConfigName(cfgName)
if #clean==0 then
return false
end
ensureConfigFolders()
local preGacha=(type(_G.AutoFishConfig._getSavedPreGachaState)=="function") and _G.AutoFishConfig._getSavedPreGachaState() or nil
local src=preGacha or _G.AutoFishConfig
local payload={
Enabled=src.Enabled,
AutoBuyBestRod=_G.AutoFishConfig.AutoBuyBestRod,
AutoEquipBestRod=_G.AutoFishConfig.AutoEquipBestRod,
AutoEquipBestSkills=_G.AutoFishConfig.AutoEquipBestSkills,
AutoUpgradeStats=_G.AutoFishConfig.AutoUpgradeStats,
SelectedStats=_G.AutoFishConfig.SelectedStats,
AutoCast=src.AutoCast,
AutoFirstPull=src.AutoFirstPull,
AutoReelClick=src.AutoReelClick,
AutoQTE=src.AutoQTE,
AutoSkill=src.AutoSkill,
MinHpPctToFish=_G.AutoFishConfig.MinHpPctToFish,
MinEnergyPctToFish=_G.AutoFishConfig.MinEnergyPctToFish,
AutoIslandQuest=src.AutoIslandQuest,
AutoDailyQuest=src.AutoDailyQuest,
AutoRodQuest=src.AutoRodQuest,
AutoWorldBoss=src.AutoWorldBoss,
AutoSuperBoss=src.AutoSuperBoss,
AutoSummonSuperBoss=src.AutoSummonSuperBoss,
AutoRaidDungeon=src.AutoRaidDungeon,
AutoFarmRaidTicket=src.AutoFarmRaidTicket,
SelectedRodQuest=_G.AutoFishConfig.SelectedRodQuest,
SelectedRodQuests=_G.AutoFishConfig.SelectedRodQuests,
AutoLock=_G.AutoFishConfig.AutoLock,
AutoSellWhenFull=_G.AutoFishConfig.AutoSellWhenFull,
AutoClaimRewards=_G.AutoFishConfig.AutoClaimRewards,
AutoRedeemCodes=_G.AutoFishConfig.AutoRedeemCodes,
BoostFPS=_G.AutoFishConfig.BoostFPS,
MenuKeybind=_G.AutoFishConfig.MenuKeybind,
AutoFishKeybind=_G.AutoFishConfig.AutoFishKeybind,
SelectedVehicle=_G.AutoFishConfig.SelectedVehicle,
SmartVehicleFallback=_G.AutoFishConfig.SmartVehicleFallback,
KeepRarities=_G.AutoFishConfig.KeepRarities,
}
local ok=pcall(function()
writefile(ConfigSubFolder .. "/" .. clean .. ".json",HttpService:JSONEncode(payload))
end)
return ok
end
local function syncAllUIFromConfig()
local cfg=_G.AutoFishConfig
if AutoFishToggleAPI then AutoFishToggleAPI:UpdateState(cfg.Enabled,false) end
if AutoBuyBestRodToggleAPI then AutoBuyBestRodToggleAPI:UpdateState(cfg.AutoBuyBestRod,false) end
if AutoEquipBestRodToggleAPI then AutoEquipBestRodToggleAPI:UpdateState(cfg.AutoEquipBestRod,false) end
if AutoEquipBestSkillsToggleAPI then AutoEquipBestSkillsToggleAPI:UpdateState(cfg.AutoEquipBestSkills,false) end
if _R.AutoUpgradeStatsToggleAPI then _R.AutoUpgradeStatsToggleAPI:UpdateState(cfg.AutoUpgradeStats==true,false) end
if _R.TargetStatsDropdownAPI and _R.TargetStatsDropdownAPI.UpdateSelection then
local lblMap={}
local selMap=type(cfg.SelectedStats)=="table" and cfg.SelectedStats or {}
for _,entry in ipairs(_R.StatUpgradeOrder) do
lblMap[entry.label]=(selMap[entry.name]==true)
end
_R.TargetStatsDropdownAPI:UpdateSelection(lblMap)
end
if AutoCastToggleAPI then AutoCastToggleAPI:UpdateState(cfg.AutoCast,false) end
if AutoMiniGameToggleAPI then AutoMiniGameToggleAPI:UpdateState(cfg.AutoReelClick,false) end
if AutoSkillToggleAPI then AutoSkillToggleAPI:UpdateState(cfg.AutoSkill,false) end
if MinHpSliderAPI then MinHpSliderAPI:SetValue(tonumber(cfg.MinHpPctToFish) or 25,false) end
if MinEnergySliderAPI then MinEnergySliderAPI:SetValue(tonumber(cfg.MinEnergyPctToFish) or 20,false) end
if AutoIslandQuestToggleAPI then AutoIslandQuestToggleAPI:UpdateState(cfg.AutoIslandQuest,false) end
if AutoRodQuestToggleAPI then AutoRodQuestToggleAPI:UpdateState(cfg.AutoRodQuest,false) end
if RodQuestDropdownAPI and RodQuestDropdownAPI.UpdateSelection then
local lblMap={}
local selMap=type(cfg.SelectedRodQuests)=="table" and cfg.SelectedRodQuests or {}
for _,entry in ipairs(RodQuestOrder) do
lblMap[entry.dropdownLabel]=(selMap[entry.questId]==true)
end
RodQuestDropdownAPI:UpdateSelection(lblMap)
end
if type(cfg._updateDailyToggle)=="function" then pcall(cfg._updateDailyToggle,cfg.AutoDailyQuest) end
if type(cfg._updateRaidBossToggles)=="function" then pcall(cfg._updateRaidBossToggles) end
if type(cfg._updateRewardToggles)=="function" then pcall(cfg._updateRewardToggles) end
if type(cfg._updateBoostFPSToggle)=="function" then pcall(cfg._updateBoostFPSToggle,cfg.BoostFPS) end
if type(cfg._updateVehicleUI)=="function" then pcall(cfg._updateVehicleUI) end
if AutoSellToggleAPI then AutoSellToggleAPI:UpdateState(cfg.AutoSellWhenFull,false) end
if AutoLockToggleAPI then AutoLockToggleAPI:UpdateState(cfg.AutoLock,false) end
if LockRaritiesDropdownAPI then LockRaritiesDropdownAPI:UpdateSelection(cfg.KeepRarities) end
if KeybindPickerAPI then KeybindPickerAPI:SetKey(cfg.MenuKeybind or "RightControl") end
if AutoFishKeybindPickerAPI then AutoFishKeybindPickerAPI:SetKey(cfg.AutoFishKeybind or "F") end
end
local function loadConfigFromFile(cfgName: string,silent: boolean?): boolean
local clean=sanitizeConfigName(cfgName)
if #clean==0 then
return false
end
ensureConfigFolders()
local path=ConfigSubFolder .. "/" .. clean .. ".json"
if typeof(isfile)~="function" or not isfile(path) then
return false
end
local ok,decoded=pcall(function()
return HttpService:JSONDecode(readfile(path))
end)
if not ok or type(decoded)~="table" then
return false
end
local cfg=_G.AutoFishConfig
local upgradedEmptyDefault=false
if not silent and clean=="default" then
local allMainOff=(not decoded.Enabled)
and (not decoded.AutoIslandQuest)
and (not decoded.AutoDailyQuest)
and (not decoded.AutoRodQuest)
and (not decoded.AutoWorldBoss)
and (not decoded.AutoSuperBoss)
and (not decoded.AutoRaidDungeon)
and (not decoded.AutoFarmRaidTicket)
if allMainOff then
decoded.Enabled=true
decoded.AutoCast=true
decoded.AutoFirstPull=true
decoded.AutoReelClick=true
decoded.AutoQTE=true
decoded.AutoSkill=true
decoded.AutoSellWhenFull=true
decoded.AutoBuyBestRod=true
decoded.AutoEquipBestRod=true
decoded.AutoEquipBestSkills=true
upgradedEmptyDefault=true
end
end
if type(decoded.Enabled)=="boolean" then cfg.Enabled=decoded.Enabled end
if type(decoded.AutoBuyBestRod)=="boolean" then cfg.AutoBuyBestRod=decoded.AutoBuyBestRod end
if type(decoded.AutoEquipBestRod)=="boolean" then cfg.AutoEquipBestRod=decoded.AutoEquipBestRod end
if type(decoded.AutoEquipBestSkills)=="boolean" then cfg.AutoEquipBestSkills=decoded.AutoEquipBestSkills end
if type(decoded.AutoUpgradeStats)=="boolean" then cfg.AutoUpgradeStats=decoded.AutoUpgradeStats end
if type(decoded.SelectedStats)=="table" then
if type(cfg.SelectedStats)~="table" then
cfg.SelectedStats={}
end
for _,entry in ipairs(_R.StatUpgradeOrder) do
if type(decoded.SelectedStats[entry.name])=="boolean" then
cfg.SelectedStats[entry.name]=decoded.SelectedStats[entry.name]
end
end
end
if type(decoded.AutoCast)=="boolean" then cfg.AutoCast=decoded.AutoCast end
if type(decoded.AutoFirstPull)=="boolean" then cfg.AutoFirstPull=decoded.AutoFirstPull end
if type(decoded.AutoReelClick)=="boolean" then cfg.AutoReelClick=decoded.AutoReelClick end
if type(decoded.AutoQTE)=="boolean" then cfg.AutoQTE=decoded.AutoQTE end
if type(decoded.AutoSkill)=="boolean" then cfg.AutoSkill=decoded.AutoSkill end
if type(decoded.MinHpPctToFish)=="number" then cfg.MinHpPctToFish=math.clamp(math.floor(decoded.MinHpPctToFish + 0.5),0,100) end
if type(decoded.MinEnergyPctToFish)=="number" then cfg.MinEnergyPctToFish=math.clamp(math.floor(decoded.MinEnergyPctToFish + 0.5),0,100) end
if type(decoded.AutoIslandQuest)=="boolean" then cfg.AutoIslandQuest=decoded.AutoIslandQuest end
if type(decoded.AutoDailyQuest)=="boolean" then cfg.AutoDailyQuest=decoded.AutoDailyQuest end
if type(decoded.AutoRodQuest)=="boolean" then cfg.AutoRodQuest=decoded.AutoRodQuest end
if type(decoded.AutoWorldBoss)=="boolean" then cfg.AutoWorldBoss=decoded.AutoWorldBoss end
if type(decoded.AutoSuperBoss)=="boolean" then cfg.AutoSuperBoss=decoded.AutoSuperBoss end
if type(decoded.AutoSummonSuperBoss)=="boolean" then cfg.AutoSummonSuperBoss=decoded.AutoSummonSuperBoss end
if type(decoded.AutoRaidDungeon)=="boolean" then
if decoded.AutoRaidDungeon and type(cfg._hasMinimumRaidRod)=="function" and not select(1,cfg._hasMinimumRaidRod()) then
cfg.AutoRaidDungeon=false
else
cfg.AutoRaidDungeon=decoded.AutoRaidDungeon
end
end
if type(decoded.AutoFarmRaidTicket)=="boolean" then cfg.AutoFarmRaidTicket=decoded.AutoFarmRaidTicket end
do
local legacyRodQuestMap={
godslayer_rod_v1_inheritance="godslayer_rod_v1",
diamond_dragon_rod_inheritance="diamond_dragon_rod",
golden_beast_rod_inheritance="golden_beast_rod",
godslayer_rod_v2_inheritance="godslayer_rod_v2",
}
if type(decoded.SelectedRodQuest)=="string" then
local mappedSel=legacyRodQuestMap[decoded.SelectedRodQuest] or decoded.SelectedRodQuest
if RodQuestById[mappedSel] then
cfg.SelectedRodQuest=mappedSel
end
end
if type(cfg.SelectedRodQuests)~="table" then
cfg.SelectedRodQuests={}
end
if type(decoded.SelectedRodQuests)=="table" then
local migratedSel={}
for k,v in pairs(decoded.SelectedRodQuests) do
if type(k)=="string" and type(v)=="boolean" then
local mappedK=legacyRodQuestMap[k] or k
migratedSel[mappedK]=v
end
end
for _,entry in ipairs(RodQuestOrder) do
if type(migratedSel[entry.questId])=="boolean" then
cfg.SelectedRodQuests[entry.questId]=migratedSel[entry.questId]
end
end
elseif type(cfg.SelectedRodQuest)=="string" and RodQuestById[cfg.SelectedRodQuest] then
cfg.SelectedRodQuests[cfg.SelectedRodQuest]=true
end
end
if type(decoded.AutoLock)=="boolean" then cfg.AutoLock=decoded.AutoLock end
if type(decoded.AutoSellWhenFull)=="boolean" then cfg.AutoSellWhenFull=decoded.AutoSellWhenFull end
if type(decoded.AutoClaimRewards)=="boolean" then cfg.AutoClaimRewards=decoded.AutoClaimRewards end
if type(decoded.AutoRedeemCodes)=="boolean" then cfg.AutoRedeemCodes=decoded.AutoRedeemCodes end
if type(decoded.BoostFPS)=="boolean" then
cfg.BoostFPS=decoded.BoostFPS
SystemSettings.BoostFPS=decoded.BoostFPS
end
if type(decoded.MenuKeybind)=="string" and #decoded.MenuKeybind > 0 then
cfg.MenuKeybind=decoded.MenuKeybind
SystemSettings.MenuKeybind=decoded.MenuKeybind
end
if type(decoded.AutoFishKeybind)=="string" and #decoded.AutoFishKeybind > 0 then
cfg.AutoFishKeybind=decoded.AutoFishKeybind
SystemSettings.AutoFishKeybind=decoded.AutoFishKeybind
end
if decoded.SelectedVehicle=="red_truck" or decoded.SelectedVehicle=="truck" then
cfg.SelectedVehicle=decoded.SelectedVehicle
SystemSettings.SelectedVehicle=decoded.SelectedVehicle
end
if type(decoded.SmartVehicleFallback)=="boolean" then
cfg.SmartVehicleFallback=decoded.SmartVehicleFallback
SystemSettings.SmartVehicleFallback=decoded.SmartVehicleFallback
end
if type(decoded.KeepRarities)=="table" then
for _,rName in ipairs({ "Common","Uncommon","Rare","Epic","Legendary","Mythical","Divine","Huge" }) do
if type(decoded.KeepRarities[rName])=="boolean" then
cfg.KeepRarities[rName]=decoded.KeepRarities[rName]
end
end
end
if cfg.AutoIslandQuest or cfg.AutoRodQuest or cfg.AutoDailyQuest or cfg.AutoFarmRaidTicket then
cfg.Enabled=true
cfg.AutoCast=true
cfg.AutoFirstPull=true
cfg.AutoReelClick=true
cfg.AutoQTE=true
cfg.AutoSkill=true
cfg.AutoSellWhenFull=true
cfg.AutoBuyBestRod=true
cfg.AutoEquipBestRod=true
cfg.AutoEquipBestSkills=true
end
if cfg.AutoRodQuest then
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
local st=evaluateRodQuestStatus(pd)
if st and st.blockerType=="island_locked" and not cfg.AutoIslandQuest then
cfg.AutoIslandQuest=true
cfg._autoSyncedIslandQuest=true
end
end)
end
if (cfg.AutoIslandQuest or cfg.AutoRodQuest) and cfg.AutoLock then
cfg.AutoLock=false
end
if type(cfg._getSavedPreGachaState)=="function" and cfg._getSavedPreGachaState()~=nil and type(cfg._setSavedPreGachaState)=="function" then
cfg._setSavedPreGachaState(nil)
end
cfg._lastRespawnLandingPos=nil
LastQuestStepTime=0
LastBagCheckTime=0
IsDoingQuest=false
IsSelling=false
if upgradedEmptyDefault then
pcall(writeConfigToFile,"default")
end
syncAllUIFromConfig()
pcall(syncQuestFishLocks)
if cfg.Enabled then
pcall(syncRodAndSkills)
end
if not silent then
notify("Config Loaded","Loaded config '" .. clean .. "'.",3)
end
return true
end
loadSystemSettings()
if _G.AutoFishConfig and type(_G.AutoFishConfig._updateVehicleUI)=="function" then
pcall(_G.AutoFishConfig._updateVehicleUI)
end
local existingList=getSavedConfigNames()
if typeof(isfile)=="function" and not isfile(ConfigSubFolder .. "/default.json") then
writeConfigToFile("default")
existingList=getSavedConfigNames()
end
local ConfigCard=createSectionCard(TabSettings.Left,"Configuration","settings",true)
local ConfigNameBoxAPI=ConfigCard:AddTextBox("Config Name","Enter config name...","")
local ConfigDropdownAPI=ConfigCard:AddSingleDropdown("Config List",existingList,SystemSettings.SelectedConfig,function(sel)
SystemSettings.SelectedConfig=sel
saveSystemSettings()
end)
local SettingsHeaderLbl,SettingsBodyLbl
local function refreshSettingsStatusBox()
if SettingsHeaderLbl and SettingsBodyLbl then
local devStr=string.format("%s (%s)",tostring(ClientDeviceType),tostring(ClientExecutorName))
SettingsHeaderLbl.Text="Config: " .. tostring(SystemSettings.SelectedConfig) .. " • " .. devStr
if not IsMobileDevice then
SettingsBodyLbl.Text=string.format(
"Auto Load: %s • Auto Execute: %s\nAnti AFK: %s • Boost FPS: %s • Keys: [%s] / [%s]",
SystemSettings.AutoLoadConfig and "ON" or "OFF",
SystemSettings.AutoExecute and "ON" or "OFF",
(_G.AutoFishConfig.AntiAFK~=false) and "ON" or "OFF",
(_G.AutoFishConfig.BoostFPS~=false) and "ON" or "OFF",
tostring(_G.AutoFishConfig.MenuKeybind or "RightControl"),
tostring(_G.AutoFishConfig.AutoFishKeybind or "F")
)
else
SettingsBodyLbl.Text=string.format(
"Auto Load: %s • Auto Execute: %s\nAnti AFK: %s • Boost FPS: %s • Touch UI",
SystemSettings.AutoLoadConfig and "ON" or "OFF",
SystemSettings.AutoExecute and "ON" or "OFF",
(_G.AutoFishConfig.AntiAFK~=false) and "ON" or "OFF",
(_G.AutoFishConfig.BoostFPS~=false) and "ON" or "OFF"
)
end
end
end
ConfigCard:AddButton("Create Config",function()
local rawName=ConfigNameBoxAPI:GetText()
local clean=sanitizeConfigName(rawName)
if #clean==0 then
notify("Create Config","Please enter a config name first.",3)
return
end
if writeConfigToFile(clean) then
SystemSettings.SelectedConfig=clean
saveSystemSettings()
ConfigDropdownAPI:SetOptions(getSavedConfigNames(),clean)
ConfigNameBoxAPI:SetText("")
refreshSettingsStatusBox()
notify("Config Created","Created and saved config '" .. clean .. "'.",3)
end
end)
ConfigCard:AddButton("Load Config",function()
local target=ConfigDropdownAPI:GetSelected()
if loadConfigFromFile(target,false) then
SystemSettings.SelectedConfig=target
saveSystemSettings()
refreshSettingsStatusBox()
else
notify("Load Failed","Config file '" .. tostring(target) .. "' not found.",3)
end
end)
ConfigCard:AddButton("Overwrite Config",function()
local target=ConfigDropdownAPI:GetSelected()
if writeConfigToFile(target) then
refreshSettingsStatusBox()
notify("Config Overwritten","Saved changes to '" .. tostring(target) .. "'.",3)
end
end)
ConfigCard:AddButton("Delete Config",function()
local target=ConfigDropdownAPI:GetSelected()
local clean=sanitizeConfigName(target)
if #clean==0 then
return
end
local path=ConfigSubFolder .. "/" .. clean .. ".json"
local deleted=false
pcall(function()
if typeof(isfile)=="function" and typeof(delfile)=="function" and isfile(path) then
delfile(path)
deleted=true
end
end)
if deleted then
local list=getSavedConfigNames()
if typeof(isfile)=="function" and not isfile(ConfigSubFolder .. "/" .. list[1] .. ".json") then
writeConfigToFile("default")
list=getSavedConfigNames()
end
SystemSettings.SelectedConfig=list[1] or "default"
saveSystemSettings()
ConfigDropdownAPI:SetOptions(list,SystemSettings.SelectedConfig)
refreshSettingsStatusBox()
notify("Config Deleted","Deleted config '" .. clean .. "'.",3)
end
end)
ConfigCard:AddButton("Refresh Configs",function()
local list=getSavedConfigNames()
ConfigDropdownAPI:SetOptions(list,SystemSettings.SelectedConfig)
refreshSettingsStatusBox()
notify("Configs Refreshed","Updated config list (" .. tostring(#list) .. " files).",3)
end)
ConfigCard:AddToggle("Auto Load Config",SystemSettings.AutoLoadConfig,function(val)
SystemSettings.AutoLoadConfig=val
saveSystemSettings()
refreshSettingsStatusBox()
notify("Auto Load Config",val and ("Auto Load enabled: '" .. SystemSettings.SelectedConfig .. "'") or "Auto Load disabled.",3)
end)
local SystemCard=createSectionCard(TabSettings.Right,"System & Keybind","keybind",true)
if not IsMobileDevice then
KeybindPickerAPI=SystemCard:AddKeybind("UI Toggle Keybind",_G.AutoFishConfig.MenuKeybind,function(newKey)
_G.AutoFishConfig.MenuKeybind=newKey
SystemSettings.MenuKeybind=newKey
saveSystemSettings()
refreshSettingsStatusBox()
notify("Keybind Updated","UI toggle keybind set to [" .. newKey .. "].",3)
end)
AutoFishKeybindPickerAPI=SystemCard:AddKeybind("Auto Fish Keybind",_G.AutoFishConfig.AutoFishKeybind or "F",function(newKey)
_G.AutoFishConfig.AutoFishKeybind=newKey
SystemSettings.AutoFishKeybind=newKey
saveSystemSettings()
refreshSettingsStatusBox()
notify("Auto Fish Keybind","Auto Fish keybind set to [" .. newKey .. "].",3)
end)
end
SystemCard:AddToggle("Anti AFK",_G.AutoFishConfig.AntiAFK~=false,function(val)
_G.AutoFishConfig.AntiAFK=val
SystemSettings.AntiAFK=val
saveSystemSettings()
if val and typeof(getconnections)=="function" then
pcall(function()
for _,conn in ipairs(getconnections(LocalPlayer.Idled)) do
if conn.Disable then
conn:Disable()
end
end
end)
end
refreshSettingsStatusBox()
notify("Anti AFK",val and "Anti-AFK protection enabled." or "Anti-AFK disabled.",3)
end)
SystemCard:AddToggle("Auto Execute",SystemSettings.AutoExecute,function(val)
SystemSettings.AutoExecute=val
saveSystemSettings()
refreshSettingsStatusBox()
notify("Auto Execute",val and "Auto-execute on teleport enabled." or "Auto-execute disabled.",3)
end)
do
local Lighting=game:GetService("Lighting")
local GraphicCtrl,SettingsCtrl=nil,nil
pcall(function() GraphicCtrl=Client.GetController("GraphicController") end)
pcall(function() SettingsCtrl=Client.GetController("SettingsController") end)
local boostDescendantConn=nil
local function isBossOrFishSpotDescendant(inst: Instance): boolean
local p=inst.Parent
while p and p~=workspace do
local n=p.Name
if n=="BossRegions" or n=="SuperBoss" or n=="FishSpots" or n=="SnowFlowerSpawns" then
return true
end
p=p.Parent
end
return false
end
local function optimizeSingleInstance(inst: Instance)
if isBossOrFishSpotDescendant(inst) then
return
end
if inst:IsA("BasePart") then
inst.CastShadow=false
elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") then
inst.Enabled=false
end
end
local function applyBoostFPS(enabled: boolean,showToast: boolean?)
pcall(function()
if GraphicCtrl and type(GraphicCtrl._SetEnabled)=="function" then
GraphicCtrl:_SetEnabled(enabled)
end
if SettingsCtrl and type(SettingsCtrl._SetLocal)=="function" then
pcall(function() SettingsCtrl:_SetLocal("ultra_low_graphic",enabled) end)
if enabled then
pcall(function() SettingsCtrl:_SetLocal("auto_fishing_hide_vfx",true) end)
pcall(function() SettingsCtrl:_SetLocal("show_others_vfx",false) end)
pcall(function() SettingsCtrl:_SetLocal("camera_shaking",false) end)
end
end
if settings then
pcall(function()
settings().Rendering.QualityLevel=enabled and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
end)
end
Lighting.GlobalShadows=not enabled
if enabled then
Lighting.FogEnd=9e9
end
for _,eff in ipairs(Lighting:GetChildren()) do
if eff:IsA("PostEffect") or eff:IsA("Atmosphere") then
if eff:IsA("PostEffect") then
eff.Enabled=not enabled
end
end
end
local terrain=workspace:FindFirstChildOfClass("Terrain")
if terrain and enabled then
terrain.WaterWaveSize=0
terrain.WaterWaveSpeed=0
terrain.WaterReflectance=0
terrain.WaterTransparency=0
end
if boostDescendantConn then
boostDescendantConn:Disconnect()
boostDescendantConn=nil
end
if enabled then
task.spawn(function()
local desc=workspace:GetDescendants()
for i,inst in ipairs(desc) do
pcall(optimizeSingleInstance,inst)
if i % 1500==0 then
task.wait()
end
end
end)
boostDescendantConn=workspace.DescendantAdded:Connect(function(inst)
if _G.AutoFishConfig and _G.AutoFishConfig.BoostFPS then
pcall(optimizeSingleInstance,inst)
end
end)
table.insert(Connections,boostDescendantConn)
end
end)
if showToast then
notify("Boost FPS",enabled and "Boost FPS Enabled! (Disabled heavy VFX, Shadows & Water Waves)" or "Boost FPS Disabled.",3)
end
end
local BoostFPSToggleAPI=SystemCard:AddToggle("Boost FPS",_G.AutoFishConfig.BoostFPS~=false,function(val)
_G.AutoFishConfig.BoostFPS=val
SystemSettings.BoostFPS=val
saveSystemSettings()
refreshSettingsStatusBox()
applyBoostFPS(val,true)
end)
SystemCard:AddButton("Clean Map VFX & Lag Now",function()
applyBoostFPS(true,true)
end)
SystemCard:AddButton("Copy Serennity Hub Discord Link",function()
pcall(function()
if typeof(setclipboard)=="function" then
setclipboard("https://discord.gg/ZpkczyxJbe")
end
end)
notify("Discord Copied","Copied Discord link (https://discord.gg/ZpkczyxJbe) to clipboard.",3)
end)
_G.AutoFishConfig._updateBoostFPSToggle=function(val)
if BoostFPSToggleAPI then
BoostFPSToggleAPI:UpdateState(val~=false,false)
end
applyBoostFPS(val~=false,false)
refreshSettingsStatusBox()
end
if _G.AutoFishConfig.BoostFPS~=false then
task.defer(function()
applyBoostFPS(true,false)
end)
end
end
SettingsHeaderLbl,SettingsBodyLbl=SystemCard:AddInfoParagraph(
"Active Config: " .. tostring(SystemSettings.SelectedConfig),
"Loading settings..."
)
;(function()
local VirtualUser=nil
pcall(function()
VirtualUser=game:GetService("VirtualUser")
end)
local function applyIdledHook()
if _G.AutoFishConfig and _G.AutoFishConfig.AntiAFK~=false and typeof(getconnections)=="function" then
pcall(function()
for _,conn in ipairs(getconnections(LocalPlayer.Idled)) do
if conn.Disable then
conn:Disable()
end
end
end)
end
end
local function pulseAntiAfk()
if not (_G.AutoFishConfig and _G.AutoFishConfig.AntiAFK~=false) then
return
end
applyIdledHook()
pcall(function()
if VirtualUser then
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.zero,workspace.CurrentCamera and workspace.CurrentCamera.CFrame or CFrame.new())
end
end)
end
applyIdledHook()
table.insert(Connections,LocalPlayer.Idled:Connect(function()
pulseAntiAfk()
end))
task.spawn(function()
while task.wait(180) and ScreenGui and ScreenGui.Parent do
pulseAntiAfk()
end
end)
end)()
table.insert(Connections,LocalPlayer.OnTeleport:Connect(function()
if SystemSettings.AutoExecute and typeof(queue_on_teleport)=="function" and not _G._SERENNITY_FISH_TELEPORT_QUEUED then
_G._SERENNITY_FISH_TELEPORT_QUEUED=true
pcall(function()
queue_on_teleport([[
if _G._SERENNITY_TELEPORT_EXECUTED then return end
_G._SERENNITY_TELEPORT_EXECUTED=true
repeat task.wait(0.5) until game:IsLoaded() and game:GetService("Players").LocalPlayer
local rs=game:GetService("ReplicatedStorage")
local pid=tonumber(game.PlaceId) or 0
local gid=tonumber(game.GameId) or 0
if gid~=10039889230 and gid~=10708913337 and pid~=99925503388128 and pid~=113290951185459 and not rs:WaitForChild("Stardust",4) then
return
end
if isfile and isfile("SerennityHub/loader.luau") then
loadfile("SerennityHub/loader.luau")()
end
]])
end)
end
end))
if SystemSettings.AutoLoadConfig and SystemSettings.SelectedConfig then
pcall(loadConfigFromFile,SystemSettings.SelectedConfig,true)
end
pcall(function()
local pd=PlayerDataV2Controller:Fetch()
local curQuestId=pd and pd.Quest and pd.Quest.Current and pd.Quest.Current.Id or ""
local cfg=_G.AutoFishConfig
local allById=(cfg and cfg._AllQuestById) or RodQuestById
local rqEntry=(curQuestId~="") and allById[curQuestId] or nil
local isDoneFn=cfg and cfg._isQuestEntryCompleted
local alreadyDone=if (rqEntry and type(isDoneFn)=="function")
then isDoneFn(pd,rqEntry)
else (rqEntry and rqEntry.rodId and pd.Rods and pd.Rods[rqEntry.rodId]~=nil)
if rqEntry and not alreadyDone and not rqEntry.isSkillQuest then
cfg.SelectedRodQuest=curQuestId
if type(cfg.SelectedRodQuests)=="table" then
cfg.SelectedRodQuests[curQuestId]=true
end
syncAllUIFromConfig()
end
end)
refreshSettingsStatusBox()
end)()
TabMain:Select()
;(function()
local BagCountCached,BagMaxCached,LockedCountCached=getBagInfo()
local LastReelHp=nil
local LastReelHpChangeTime=0
local clickDmgSamples={}
local lastSampledRodId=""
local QuestTravelPending=false
table.insert(Connections,RunService.Heartbeat:Connect(function()
local cfg=_G.AutoFishConfig
if not cfg then
return
end
if (cfg.AutoIslandQuest or cfg.AutoRodQuest) and cfg.AutoLock then
cfg.AutoLock=false
if AutoLockToggleAPI then
pcall(function()
AutoLockToggleAPI:UpdateState(false,false)
end)
end
end
local state=FishingController:GetState()
local now=os.clock()
local uiManaging=(type(cfg._isPlayerManagingInventoryOrUI)=="function") and cfg._isPlayerManagingInventoryOrUI() or false
local respawnBusy=(type(cfg._isRespawnBusy)=="function") and cfg._isRespawnBusy() or false
local isRecoveringVitals,vitalsRecoveryMsg,liveHpPct,liveEnergyPct=_R.updateVitalsRecoveryLatches()
if (not isRecoveringVitals or not cfg.Enabled) and type(StatusTextOverride)=="string" and string.sub(StatusTextOverride,1,11)=="Recovering " then
StatusTextOverride=nil
end
if uiManaging then
if state~="Idling" or LocalPlayer:GetAttribute("IsFishing")==true or (EquipmentsController and EquipmentsController._loadoutLocked==true) then
if type(cfg._unlockLoadoutAndCancelFishingForUI)=="function" then
cfg._unlockLoadoutAndCancelFishingForUI()
end
end
end
if now - LastBagCheckTime>=0.5 then
LastBagCheckTime=now
local pd
BagCountCached,BagMaxCached,LockedCountCached,pd=getBagInfo()
local rqStatus=evaluateRodQuestStatus(pd)
if cfg.AutoRodQuest and rqStatus and rqStatus.blockerType=="island_locked" and not cfg.AutoIslandQuest then
cfg.AutoIslandQuest=true
cfg._autoSyncedIslandQuest=true
if AutoIslandQuestToggleAPI then
pcall(function()
AutoIslandQuestToggleAPI:UpdateState(true,false)
end)
end
end
local qStatus=evaluateIslandQuestStatus(pd)
local rStatus=evaluateRodAndSkillStatus(pd)
pcall(function()
if StatusHeaderLabel then
local vitalsTag=(cfg.Enabled and isRecoveringVitals and vitalsRecoveryMsg) or nil
local statusStr=StatusTextOverride or vitalsTag or (uiManaging and "Paused (Inventory/UI Open)") or tostring(state)
StatusHeaderLabel.Text="State: " .. statusStr
end
if StatusBodyLabel then
StatusBodyLabel.Text=string.format(
"Bag: %d / %d (Locked: %d)\nCoins: %s | Tension: %.0f%%\nHP: %d%% | Energy: %d%%",
BagCountCached,
BagMaxCached,
LockedCountCached,
formatNumber(pd and pd.Coin or 0),
CurrentTension,
math.floor(liveHpPct + 0.5),
math.floor(liveEnergyPct + 0.5)
)
end
if qStatus and QuestHeaderLabel and QuestBodyLabel then
QuestHeaderLabel.Text=qStatus.headerText
QuestBodyLabel.Text=qStatus.bodyText
end
if rqStatus and RodQuestHeaderLabel and RodQuestBodyLabel then
RodQuestHeaderLabel.Text=rqStatus.headerText
RodQuestBodyLabel.Text=rqStatus.bodyText
end
if rStatus then
if RodHeaderLabel and RodBodyLabel then
RodHeaderLabel.Text=rStatus.rodHeader
RodBodyLabel.Text=rStatus.rodBody
end
if SkillHeaderLabel and SkillBodyLabel then
SkillHeaderLabel.Text=rStatus.skillHeader
SkillBodyLabel.Text=rStatus.skillBody
end
end
end)
if uiManaging or respawnBusy then
return
end
local dailyBusy=(type(cfg._isDailyQuestBusy)=="function") and cfg._isDailyQuestBusy(pd) or false
local bossOrRaidBusy=(type(cfg._isBossOrRaidBusy)=="function") and cfg._isBossOrRaidBusy(pd) or false
local inRaidNow=(type(cfg._isInRaidInstance)=="function") and cfg._isInRaidInstance() or false
QuestTravelPending=false
if cfg.AutoIslandQuest and qStatus and not qStatus.allUnlocked and qStatus.needQuestEntryRodId and not cfg.AutoRodQuest then
if type(cfg.SelectedRodQuests)~="table" then
cfg.SelectedRodQuests={}
end
cfg.SelectedRodQuests[qStatus.needQuestEntryRodId]=true
cfg.AutoRodQuest=true
cfg._rodAutoSyncedByIsland=true
if AutoRodQuestToggleAPI then
pcall(function()
AutoRodQuestToggleAPI:UpdateState(true,false)
end)
end
rqStatus=evaluateRodQuestStatus(pd)
end
if (cfg.AutoIslandQuest and qStatus and not qStatus.allUnlocked and (qStatus.readyToTurnIn or (qStatus.needIslandShopRod and qStatus.canBuyShopRodNow)))
or (cfg.AutoRodQuest and rqStatus and rqStatus.canRunNow and (not rqStatus.isAccepted or rqStatus.readyToTurnIn)) then
QuestTravelPending=true
end
if cfg.Enabled and not dailyBusy and not bossOrRaidBusy and not IsSelling and not IsDoingQuest and (now - LastQuestStepTime>=1.5) then
local curServerQuestId=(pd and pd.Quest and pd.Quest.Current and pd.Quest.Current.Id) or ""
local activeIslandQuestProtected=cfg.AutoIslandQuest and (IslandQuestById[curServerQuestId]~=nil) and hasActiveQuestServerProgress(pd)
if cfg.AutoRodQuest and rqStatus and not (activeIslandQuestProtected and not rqStatus.isAccepted) then
if rqStatus.allSelectedOwned then
cfg.AutoRodQuest=false
cfg._activeDoableRodName=nil
cfg._activeLastHitSpec=nil
cfg._activePriorityFirstSkill=nil
cfg._questNeedsWorldBoss=false
cfg._questNeedsSuperBoss=false
if AutoRodQuestToggleAPI then
AutoRodQuestToggleAPI:UpdateState(false,false)
end
notify("All Rod Quests Done!","Completed all selected Rod Quests!",5)
elseif rqStatus.canRunNow then
if rqStatus.needShopRodNow then
local shopPrice=rqStatus.questEntry.reqRodShopPrice or 85000000
local curCoin=tonumber(pd and pd.Coin) or 0
if curCoin>=shopPrice then
LastQuestStepTime=now
performRodQuestAccept(rqStatus.questEntry)
return
elseif rqStatus.canReachShopRodBySelling and (state=="Idling" or state=="Throwing" or state=="Holding") then
LastQuestStepTime=now
performSellAll(false)
return
end
elseif rqStatus.needGachaBookNow or rqStatus.needGachaUnitNow then
if type(cfg._stepPrerequisiteGacha)=="function" and cfg._stepPrerequisiteGacha(pd,rqStatus,state) then
LastQuestStepTime=now
return
end
elseif not rqStatus.isAccepted then
LastQuestStepTime=now
performRodQuestAccept(rqStatus.questEntry)
return
elseif rqStatus.readyToTurnIn then
LastQuestStepTime=now
performRodQuestTurnIn(rqStatus.questEntry)
return
elseif rqStatus.canReachCoinBySelling and (state=="Idling" or state=="Throwing" or state=="Holding") then
LastQuestStepTime=now
performSellAll(false)
return
end
local farmIsl=rqStatus.activeFarmIsland or rqStatus.questEntry.farmIsland
if farmIsl and isIslandUnlocked(pd,farmIsl) then
local isAtShore=false
if type(cfg._isAtFishingShore)=="function" then
isAtShore=cfg._isAtFishingShore(farmIsl)
else
isAtShore=(getCurrentPlayerIsland()==farmIsl)
end
if not isAtShore then
LastQuestStepTime=now
IsDoingQuest=true
task.spawn(function()
local movedOk=false
pcall(function()
waitUntilFishingIdle(35)
_R.tryFastTravelToIsland(farmIsl,pd)
local hrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if hrp then
local islCat=Catalog.Island.GetById(farmIsl)
local islName=(islCat and islCat.name) or farmIsl
StatusTextOverride="Moving to " .. islName .. "..."
notify("Quest Progression","Moving to " .. islName .. " Shore...",4)
local shorePos,outDir=findIslandShoreFishingSpot(farmIsl)
if shorePos and outDir and cfg.AutoRodQuest and cfg.Enabled then
local shoreCF=CFrame.lookAt(shorePos,shorePos + outDir)
local reached=smoothMoveTo(shorePos,2.5,nil,shoreCF)
if reached or Vector3.new(hrp.Position.X - shorePos.X,0,hrp.Position.Z - shorePos.Z).Magnitude<=14 then
hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position + outDir)
hrp.AssemblyLinearVelocity=Vector3.zero
if type(cfg._markAtFishingShore)=="function" then
cfg._markAtFishingShore(farmIsl,hrp.Position)
end
ensureRodEquipped()
movedOk=true
task.wait(0.25)
end
end
end
end)
StatusTextOverride=nil
IsDoingQuest=false
LastBagCheckTime=0
if not movedOk then
LastQuestStepTime=os.clock() + 5
end
end)
return
end
end
end
end
if cfg.AutoIslandQuest then
if qStatus and not qStatus.allUnlocked then
if qStatus.needIslandShopRod and qStatus.canBuyShopRodNow then
LastQuestStepTime=now
performQuestTurnIn(qStatus.questEntry)
return
elseif qStatus.readyToTurnIn then
LastQuestStepTime=now
performQuestTurnIn(qStatus.questEntry)
return
elseif qStatus.canReachCoinBySelling and (state=="Idling" or state=="Throwing" or state=="Holding") then
LastQuestStepTime=now
performSellAll(false)
return
else
local farmIsl=qStatus.activeFarmIsland or (qStatus.questEntry and qStatus.questEntry.farmIsland)
if farmIsl and isIslandUnlocked(pd,farmIsl) then
local isAtShore=false
if type(cfg._isAtFishingShore)=="function" then
isAtShore=cfg._isAtFishingShore(farmIsl)
else
isAtShore=(getCurrentPlayerIsland()==farmIsl)
end
if not isAtShore then
LastQuestStepTime=now
IsDoingQuest=true
task.spawn(function()
local movedOk=false
pcall(function()
waitUntilFishingIdle(35)
_R.tryFastTravelToIsland(farmIsl,pd)
local hrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if hrp then
local islCat=Catalog.Island.GetById(farmIsl)
local islName=(islCat and islCat.name) or farmIsl
StatusTextOverride="Moving to " .. islName .. "..."
notify("Island Quest Sync","Moving to " .. islName .. " Shore...",4)
local shorePos,outDir=findIslandShoreFishingSpot(farmIsl)
if shorePos and outDir and cfg.AutoIslandQuest and cfg.Enabled then
local shoreCF=CFrame.lookAt(shorePos,shorePos + outDir)
local reached=smoothMoveTo(shorePos,2.5,nil,shoreCF)
if reached or Vector3.new(hrp.Position.X - shorePos.X,0,hrp.Position.Z - shorePos.Z).Magnitude<=14 then
hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position + outDir)
hrp.AssemblyLinearVelocity=Vector3.zero
if type(cfg._markAtFishingShore)=="function" then
cfg._markAtFishingShore(farmIsl,hrp.Position)
end
ensureRodEquipped()
movedOk=true
task.wait(0.25)
end
end
end
end)
StatusTextOverride=nil
IsDoingQuest=false
LastBagCheckTime=0
if not movedOk then
LastQuestStepTime=os.clock() + 5
end
end)
return
elseif qStatus.needIslandShopRod and (tonumber(pd and pd.Coin) or 0)>=qStatus.needIslandShopRod.price and (state=="Idling" or state=="Throwing" or state=="Holding") then
LastQuestStepTime=now
task.spawn(syncRodAndSkills)
return
end
end
end
end
end
end
end
if not cfg.Enabled or uiManaging or respawnBusy then
return
end
if (IsSelling or IsDoingQuest) and state~="FirstPull" and state~="Reeling" then
return
end
local inRaid=(type(cfg._isInRaidInstance)=="function") and cfg._isInRaidInstance() or false
local isBossFight=(cfg._activeBossFight==true)
if not IsSelling and not IsDoingQuest and not inRaid and cfg.AutoSellWhenFull and BagCountCached>=BagMaxCached and (BagCountCached > LockedCountCached) then
if state=="Idling" or state=="Throwing" or state=="Holding" then
performSellAll(false)
return
end
end
if state~="FirstPull" then
FirstPullFired=false
end
if state~="Holding" and state~="Throwing" then
if HoldingCast then
HoldingCast=false
fireInputAction("FishingPrimary",false)
end
end
if state~="Reeling" then
CurrentTension=0
PendingQTE=false
LastReelHp=nil
LastReelHpChangeTime=0
_R.LastEffectiveReelHp=nil
_R.LastEffectiveReelClock=0
FinisherHoldStartClock=0
LastFinisherCastClock=0
LastFinisherCastDuration=0
cfg._holdNormalClickForFinisher=false
end
if isRecoveringVitals and not inRaid and not isBossFight and (state=="Holding" or state=="Throwing" or state=="Waiting") then
StatusTextOverride=vitalsRecoveryMsg
if HoldingCast then
HoldingCast=false
fireInputAction("FishingPrimary",false)
end
if (now - (_R.LastRecoveryCancelClock or 0)) > 0.8 then
_R.LastRecoveryCancelClock=now
pcall(forceResetFishingState)
end
return
end
if state=="Idling" then
if IsSyncingRodSkills and (now - LastSyncRodSkillsStartClock) > 6.0 then
IsSyncingRodSkills=false
end
if not IsSyncingRodSkills and (now - LastRodSkillCheckTime>=1.2) then
LastRodSkillCheckTime=now
task.spawn(syncRodAndSkills)
end
if cfg.AutoEquipRod and not RodController:IsRodEquipped() then
ensureRodEquipped()
end
if cfg.AutoConfirmLoot then
if LootController.IsGrantLootActive and LootController:IsGrantLootActive() then
pcall(function()
if type(LootController._grantQueue)=="table" then
table.clear(LootController._grantQueue)
end
LootController:ResetGrant()
end)
end
if LootController:IsFishingLootActive() and state=="Idling" then
pcall(function()
LootController:Reset()
FishingPackets.FishLootConfirm:Fire()
end)
end
end
if isRecoveringVitals and not inRaid and not isBossFight then
StatusTextOverride=vitalsRecoveryMsg
if HoldingCast then
HoldingCast=false
fireInputAction("FishingPrimary",false)
end
LastCastHoldTime=now
return
elseif type(StatusTextOverride)=="string" and string.sub(StatusTextOverride,1,11)=="Recovering " then
StatusTextOverride=nil
end
if cfg.AutoCast and not QuestTravelPending and not IsSyncingRodSkills and (now - LastCastHoldTime > 0.6) then
if cfg.AutoIslandQuest then
local livePd=PlayerDataV2Controller and PlayerDataV2Controller:Fetch()
local liveQId=(livePd and livePd.Quest and livePd.Quest.Current and livePd.Quest.Current.Id) or ""
if liveQId=="" then
LastBagCheckTime=0
return
end
end
if LootController:IsFishingLootActive() and cfg.AutoConfirmLoot then
pcall(function()
LootController:Reset()
FishingPackets.FishLootConfirm:Fire()
end)
LastCastHoldTime=now
return
end
local liveCount,liveMax,liveLocked=getBagInfo()
BagCountCached,BagMaxCached,LockedCountCached=liveCount,liveMax,liveLocked
if not inRaid and cfg.AutoSellWhenFull and liveCount>=liveMax and (liveCount > liveLocked) then
performSellAll(false)
return
end
local preChar=LocalPlayer.Character
local preHrp=preChar and preChar:FindFirstChild("HumanoidRootPart")
local isClearCastFn=cfg._isCastDirectionClear
local targetCastSpot=cfg._activeTargetCastSpot
if inRaid and typeof(targetCastSpot)~="Vector3" then
return
end
local isAutoTravelMode=(cfg.AutoIslandQuest or cfg.AutoRodQuest or cfg.AutoDailyQuest or cfg.AutoFarmRaidTicket or cfg._questNeedsGems)
if preHrp and not inRaid and not isAutoTravelMode then
if typeof(cfg._lastRespawnLandingPos)=="Vector3" then
if (preHrp.Position - cfg._lastRespawnLandingPos).Magnitude<=14 then
StatusTextOverride="At Spawn Point (Move to water to fish)..."
LastCastHoldTime=now
return
else
cfg._lastRespawnLandingPos=nil
end
end
elseif isAutoTravelMode and cfg._lastRespawnLandingPos then
cfg._lastRespawnLandingPos=nil
end
if StatusTextOverride=="Stand near water to Auto Fish..." or StatusTextOverride=="At Spawn Point (Move to water to fish)..." then
StatusTextOverride=nil
end
local preHum=preChar and preChar:FindFirstChildOfClass("Humanoid")
if preHum and (preHum.Sit or preHum.SeatPart~=nil) then
local sp=preHum.SeatPart
preHum:ChangeState(Enum.HumanoidStateType.Jumping)
preHum.Sit=false
if sp then
local sw=sp:FindFirstChild("SeatWeld")
if sw then
pcall(function()
sw:Destroy()
end)
end
end
end
if ensureRodEquipped() then
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
if hrp and typeof(targetCastSpot)=="Vector3" and Vector3.new(targetCastSpot.X - hrp.Position.X,0,targetCastSpot.Z - hrp.Position.Z).Magnitude<=85 then
local toSpot=Vector3.new(targetCastSpot.X - hrp.Position.X,0,targetCastSpot.Z - hrp.Position.Z)
if toSpot.Magnitude > 0.05 then
hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position + toSpot.Unit)
end
elseif hrp and isClearCastFn and not inRaid then
local curIsl=getCurrentPlayerIsland() or "island_starter"
local swimState=tostring(LocalPlayer:GetAttribute("swimstate") or "none")
local isInWaterNow=(swimState~="none" and swimState~="") or (hrp.Position.Y<=6.2)
local lookHorizontal=Vector3.new(hrp.CFrame.LookVector.X,0,hrp.CFrame.LookVector.Z)
if lookHorizontal.Magnitude > 0.01 then
lookHorizontal=lookHorizontal.Unit
else
lookHorizontal=Vector3.new(0,0,-1)
end
local isSpotBlockedFn=cfg._isSpotBlockedByPortalOrNpc
local isLookClearNow=isClearCastFn(hrp.Position,lookHorizontal,curIsl)
local isWedgedAtPortal=(type(isSpotBlockedFn)=="function") and isSpotBlockedFn(hrp.Position,curIsl,false) and (isAutoTravelMode or not isLookClearNow)
local isBlockedAtPortal=isWedgedAtPortal or (isAutoTravelMode and (type(isSpotBlockedFn)=="function") and isSpotBlockedFn(hrp.Position,curIsl,true))
if isInWaterNow or isBlockedAtPortal or not isLookClearNow then
local foundClearAngle=false
if not isInWaterNow and not isBlockedAtPortal then
for _,deg in ipairs({ -20,20,-45,45,-75,75,-110,110,-145,145,180 }) do
local rad=math.rad(deg)
local c,s=math.cos(rad),math.sin(rad)
local testDir=Vector3.new(
lookHorizontal.X * c - lookHorizontal.Z * s,
0,
lookHorizontal.X * s + lookHorizontal.Z * c
).Unit
if isClearCastFn(hrp.Position,testDir,curIsl) then
hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position + testDir)
foundClearAngle=true
break
end
end
end
if not foundClearAngle then
if (isAutoTravelMode or isWedgedAtPortal or cfg._lastRespawnLandingPos==nil) and curIsl~="" and not IsDoingQuest and not IsSelling then
IsDoingQuest=true
LastCastHoldTime=now
task.spawn(function()
pcall(function()
StatusTextOverride="Moving to Open Water Shore..."
local shorePos,outDir=findIslandShoreFishingSpot(curIsl)
local myHrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if shorePos and outDir and myHrp and cfg.Enabled then
local shoreCF=CFrame.lookAt(shorePos,shorePos + outDir)
local reached=smoothMoveTo(shorePos,2.5,nil,shoreCF)
if reached or Vector3.new(myHrp.Position.X - shorePos.X,0,myHrp.Position.Z - shorePos.Z).Magnitude<=14 then
myHrp.CFrame=CFrame.lookAt(myHrp.Position,myHrp.Position + outDir)
myHrp.AssemblyLinearVelocity=Vector3.zero
if type(cfg._markAtFishingShore)=="function" then
cfg._markAtFishingShore(curIsl,myHrp.Position)
end
ensureRodEquipped()
task.wait(0.25)
end
end
end)
StatusTextOverride=nil
IsDoingQuest=false
end)
else
StatusTextOverride="Stand near water to Auto Fish..."
LastCastHoldTime=now
end
return
end
end
end
HoldingCast=true
LastCastHoldTime=now
fireInputAction("FishingPrimary",true)
end
end
elseif state=="Throwing" then
if cfg.AutoCast then
local luckVal=FishingController:GetLuckBarValue() or 0
local targetThreshold=math.max((FishingConfig.LuckBar and FishingConfig.LuckBar.Threshold or 0.8),0.85)
local targetCastSpot=cfg._activeTargetCastSpot
local shouldReleaseCast=false
if inRaid and typeof(targetCastSpot)=="Vector3" then
local myHrp=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if myHrp then
local hDist=Vector3.new(targetCastSpot.X - myHrp.Position.X,0,targetCastSpot.Z - myHrp.Position.Z).Magnitude
local desiredCastDist=math.clamp(hDist,30,40)
local currentCastDist=30 + luckVal * 10
shouldReleaseCast=(luckVal>=targetThreshold)
or (math.abs(currentCastDist - desiredCastDist)<=3.0 and luckVal>=math.min(targetThreshold,math.clamp((desiredCastDist - 30) / 10,0.35,0.95)))
else
shouldReleaseCast=(luckVal>=targetThreshold)
end
else
shouldReleaseCast=(luckVal>=targetThreshold)
end
if shouldReleaseCast then
local char=LocalPlayer.Character
local hrp=char and char:FindFirstChild("HumanoidRootPart")
local isClearCastFn=cfg._isCastDirectionClear
local targetCastSpot=cfg._activeTargetCastSpot
if hrp and typeof(targetCastSpot)=="Vector3" and Vector3.new(targetCastSpot.X - hrp.Position.X,0,targetCastSpot.Z - hrp.Position.Z).Magnitude<=85 then
local toSpot=Vector3.new(targetCastSpot.X - hrp.Position.X,0,targetCastSpot.Z - hrp.Position.Z)
if toSpot.Magnitude > 0.05 then
hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position + toSpot.Unit)
end
elseif hrp and isClearCastFn and not inRaid then
local curIsl=getCurrentPlayerIsland() or "island_starter"
local lookHorizontal=Vector3.new(hrp.CFrame.LookVector.X,0,hrp.CFrame.LookVector.Z)
if lookHorizontal.Magnitude > 0.01 then
lookHorizontal=lookHorizontal.Unit
else
lookHorizontal=Vector3.new(0,0,-1)
end
if not isClearCastFn(hrp.Position,lookHorizontal,curIsl) then
for _,deg in ipairs({ -15,15,-30,30,-45,45,-60,60,-80,80,-100,100,-120,120,-140,140,-160,160,180 }) do
local rad=math.rad(deg)
local c,s=math.cos(rad),math.sin(rad)
local testDir=Vector3.new(
lookHorizontal.X * c - lookHorizontal.Z * s,
0,
lookHorizontal.X * s + lookHorizontal.Z * c
).Unit
if isClearCastFn(hrp.Position,testDir,curIsl) then
hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position + testDir)
break
end
end
end
end
HoldingCast=false
fireInputAction("FishingPrimary",false)
end
end
elseif state=="FirstPull" then
if cfg.AutoFirstPull and not FirstPullFired then
local pullVal=FishingController:GetPullBarValue() or 0
if pullVal>=0.885 then
FirstPullFired=true
tapPrimaryInput()
end
end
elseif state=="Reeling" then
local _,curHp,curMaxHp=FishingController:GetFishInfo()
tryCastAutoSkill()
local holdingForFinisher=(cfg._holdNormalClickForFinisher==true)
local serverIsFishing=(LocalPlayer:GetAttribute("IsFishing")==true)
if not serverIsFishing then
if LastReelHpChangeTime==0 then
LastReelHpChangeTime=now
elseif now - LastReelHpChangeTime > 1.2 then
LastReelHp=nil
LastReelHpChangeTime=0
forceResetFishingState()
return
end
else
if holdingForFinisher then
_R.LastEffectiveReelClock=now
elseif type(curHp)=="number" and type(curMaxHp)=="number" and curMaxHp > 0 then
if _R.LastEffectiveReelHp==nil or (_R.LastEffectiveReelHp - curHp)>=(curMaxHp * 0.03) then
_R.LastEffectiveReelHp=curHp
_R.LastEffectiveReelClock=now
end
end
local hpCritThresh=((tonumber(cfg.MinHpPctToFish) or 0) > 0) and math.min(cfg.MinHpPctToFish,15) or 0
local hasVitalsMaxHp=(tonumber(_R.PlayerMaxHpNow) or 0) > 0
local isCritLowHp=(hpCritThresh > 0) and hasVitalsMaxHp and (liveHpPct<=hpCritThresh)
local isStuckNoSkills=(not inRaid)
and (not isBossFight)
and isRecoveringVitals
and (not holdingForFinisher)
and (not _R.hasAnyCastableSkillNow())
and (_R.LastEffectiveReelClock > 0)
and ((now - _R.LastEffectiveReelClock) > 5.5)
if ((not inRaid) and (not isBossFight) and isRecoveringVitals and isCritLowHp and not _R.hasAnyCastableSkillNow()) or isStuckNoSkills then
StatusTextOverride=vitalsRecoveryMsg
_R.LastEffectiveReelHp=nil
_R.LastEffectiveReelClock=0
LastReelHp=nil
LastReelHpChangeTime=0
forceResetFishingState()
return
end
if curHp~=LastReelHp or CurrentTension>=((cfg.MaxSafeTension or 90) - 5) then
if LastReelHp and curHp and curHp < LastReelHp and not holdingForFinisher then
if (now - LastClickTime)<=0.22 and (now - LastSkillTime) > 0.75 then
local eqRodId=(RodController and type(RodController.GetEquippedRodId)=="function" and RodController:GetEquippedRodId()) or ""
if eqRodId~=lastSampledRodId then
lastSampledRodId=eqRodId
table.clear(clickDmgSamples)
cfg._lastObservedClickDmg=nil
end
local baseRodDmg=math.max(100,(eqRodId~="") and getRodAttackDamage(eqRodId) or 200)
local drop=LastReelHp - curHp
if drop>=(baseRodDmg * 0.4) and drop<=(baseRodDmg * 3.0) then
table.insert(clickDmgSamples,drop)
if #clickDmgSamples > 5 then
table.remove(clickDmgSamples,1)
end
local sorted=table.clone(clickDmgSamples)
table.sort(sorted)
cfg._lastObservedClickDmg=sorted[math.ceil(#sorted / 2)]
end
end
end
LastReelHp=curHp
LastReelHpChangeTime=now
elseif LastReelHpChangeTime > 0 and (now - LastReelHpChangeTime > (inRaid and 90.0 or 25.0)) then
LastReelHp=nil
LastReelHpChangeTime=now
forceResetFishingState()
return
end
end
local clickInterval=(inRaid or isBossFight) and 0.075 or 0.095
if cfg.AutoReelClick and not holdingForFinisher and (now - LastClickTime>=clickInterval) then
if CurrentTension < (cfg.MaxSafeTension or 90) then
LastClickTime=now
tapPrimaryInput()
end
end
end
end))
end)()
task.spawn(function()
syncQuestFishLocks()
syncRodAndSkills()
end)
-- [removed] Serennity telemetry block (ping/leave -> *.workers.dev), no data sent out
_G.KvkAutoFishCleanup=function()
ScriptCleanedUp=true
if _G.AutoFishConfig then
_G.AutoFishConfig.Enabled=false
_G.AutoFishConfig._activeTargetCastSpot=nil
end
for _,conn in ipairs(Connections) do
if conn.Connected then
conn:Disconnect()
end
end
table.clear(Connections)
if _G.AutoFishConfig and type(_G.AutoFishConfig._cleanupRespawnAndEquipHooks)=="function" then
_G.AutoFishConfig._cleanupRespawnAndEquipHooks()
end
LootController.ShowCatch=originalShowCatch
LootController.RevealGrant=originalRevealGrant
fireInputAction("FishingPrimary",false)
if ScreenGui and ScreenGui.Parent then
pcall(function()
ScreenGui:Destroy()
end)
end
for _,old in ipairs(workspace:GetChildren()) do
if old.Name=="SerennitySpeedBoat" then
pcall(function()
old:Destroy()
end)
end
end
print("[K] Serennity Hub (Blue Edition) stopped and cleaned up.")
end
_G._SERENNITY_FISH_LOADING=false
notify("Serennity Hub","Blue Edition Loaded! Press RightControl to toggle.",5)
print("[K] Serennity Hub (Blue Edition) initialized!")

end

_FMScript()
