local Players = game:GetService("Players")
local SpawnFolder = workspace.Map.Lockers.LockerRoom.StartingSpawns
local RS = game:GetService("ReplicatedStorage").Events
local ts = game:GetService("TweenService")
local Players = game:GetService("Players")
local MessagingService = game:GetService("MessagingService")
local RF = require(RS.Parent.RemoteFunction)
local TweenServce = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local ServerBoard1 = workspace.Map.Lockers.LockerRoom.ServerBoard
local cdt
local countpg
local TS = game:GetService("TweenService")
local TInfo = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local KickOffReq = require(game.ServerScriptService.MainScript.StartGame.Kickoff)
local AutoRefSystem = require(game.ServerScriptService.MainScript.AutoRefSystem)

-- Function to move a single limb/joint
local MoveCamToHome = TS:Create(game.Workspace.Map.CutsceneCams.CoinTossCam, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {CFrame = workspace.Map.CutsceneCams.CTPos2.CFrame})
local MoveCamToAway = TS:Create(game.Workspace.Map.CutsceneCams.CoinTossCam, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {CFrame = workspace.Map.CutsceneCams.CTPos3.CFrame})
local MoveCamToMid = TS:Create(game.Workspace.Map.CutsceneCams.CoinTossCam, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {CFrame = workspace.Map.CutsceneCams.CTPos1.CFrame})
local ZoomToCoin = TS:Create(game.Workspace.Map.CutsceneCams.CoinTossCam, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {CFrame = workspace.Map.CutsceneCams.CTPos4.CFrame})
--
local TweenInfo1 = TweenInfo.new(1.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut, 0, false, 0)
local captains = {12341231231}
--local MainSys = require()
local HomePicking = false
local PlayarDataOOP = require(game.ServerScriptService.MainScript.PlayarDataOOP)
local StartGame = RF.new("StartGame")
local ProcessingPick = false -- Prevents double-picking
local activeTimer
local hometeam
local awayteam
local HomeTeam = {}
local AwayTeam = {}
local HomeCaps = {}
local AwayCaps = {}
local HomeCapsAvailable = {}
local AwayCapsAvailable = {}
local HomeCapNum = 0
local AwayCapNum = 0
local OrigJump = {}
local OrigSpeed = {}
local function MoveLimb(bodypart, targetCFrame, duration)
	if not bodypart or not targetCFrame or not duration then return end
	local startC0 = bodypart.C0
	local elapsed = 0
	local con

	con = RunService.Heartbeat:Connect(function(dt)
		elapsed = elapsed + dt
		local alpha = math.clamp(elapsed / duration, 0, 1)
		local easedAlpha = 1 - math.pow(1 - alpha, 3) -- exponential ease-out

		bodypart.C0 = startC0:Lerp(targetCFrame, easedAlpha)

		if alpha >= 1 then
			bodypart.C0 = targetCFrame
			con:Disconnect()
			con = nil
		end
	end)
end

local function randomWait(minTime, maxTime)
	return math.random() * (maxTime - minTime) + minTime
end

local function LookAroundNpc(Rig)
	if not Rig then return end
	task.wait(randomWait(1.5, 4))
	MoveLimb(Rig.Torso["Right Shoulder"], CFrame.new(1, 0.5, 0) * CFrame.Angles(math.rad(-15), math.rad(80), math.rad(-180)), 0.3)
	MoveLimb(Rig.Torso["Left Shoulder"], CFrame.new(-1, 0.5, 0) * CFrame.Angles(math.rad(-15), math.rad(-80), math.rad(180)), 0.3)
	MoveLimb(Rig.Torso.Neck, CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(100), math.rad(180), math.rad(0)), 0.3)

	task.wait(randomWait(1.5, 2.5))

	MoveLimb(Rig.Torso["Left Shoulder"], CFrame.new(-1, 0.5, 0) * CFrame.Angles(math.rad(0), math.rad(-90), math.rad(0)), 0.5)
	MoveLimb(Rig.Torso["Right Shoulder"], CFrame.new(1, 0.5, 0) * CFrame.Angles(math.rad(0), math.rad(90), math.rad(0)), 0.5)
	MoveLimb(Rig.Torso.Neck, CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(90), math.rad(180), math.rad(0)), 0.3)

	task.wait(randomWait(0.2, 0.5))

	MoveLimb(Rig.Torso.Neck, CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(80), math.rad(175), math.rad(-40)), 1)
	task.wait(randomWait(1, 1.5))
	MoveLimb(Rig.Torso.Neck, CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(80), math.rad(185), math.rad(40)), 1)
	task.wait(randomWait(1, 1.5))

	MoveLimb(Rig.Torso.Neck, CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(90), math.rad(180), math.rad(0)), 0.3)
end
local ChosenCframe
local ChosenAngle
local function RevertLimb(bodypart)
	if not bodypart then return end

	if bodypart.Name == "Neck" then
		ChosenCframe = CFrame.new(0, 1, 0)
		ChosenAngle = CFrame.Angles(math.rad(90),math.rad(-180),math.rad(0))
	elseif bodypart.Name == "Right Shoulder" then
		ChosenCframe = CFrame.new(1, .5, 0)
		ChosenAngle = CFrame.Angles(math.rad(0),math.rad(90),math.rad(0))
	elseif bodypart.Name == "Left Shoulder" then
		ChosenCframe = CFrame.new(-1, .5, 0)
		ChosenAngle = CFrame.Angles(math.rad(0),math.rad(-90),math.rad(0))
	elseif bodypart.Name == "Right Hip" then
		ChosenCframe = CFrame.new(1, -1, 0)
		ChosenAngle = CFrame.Angles(math.rad(0),math.rad(90),math.rad(0))
	elseif bodypart.Name == "Left Hip" then
		ChosenCframe = CFrame.new(-1, -1, 0)
		ChosenAngle = CFrame.Angles(math.rad(0),math.rad(-90),math.rad(0))
	end
	MoveLimb(bodypart, ChosenCframe * ChosenAngle, 0.3)
end
-- Spawn all NPC animations simultaneously
local function LookAtHomeTeam(Rig)
	if not Rig then return end
	MoveCamToHome:Play()

	MoveLimb(Rig.Torso["Right Shoulder"], CFrame.new(1.1, 0.4, -0.5) * CFrame.Angles(math.rad(0), math.rad(45), math.rad(45)), 0.3)
	MoveLimb(Rig.Torso.Neck, CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(90), math.rad(180), math.rad(-25)), 0.3)
	task.spawn(function()
		wait(3)
		RevertLimb(Rig.Torso["Right Shoulder"])
	end)
end


local function LookAtAwayTeam(Rig)
	if not Rig then return end
	MoveCamToAway:Play()

	MoveLimb(Rig.Torso["Left Shoulder"], CFrame.new(-1.1, 0.4, 0.5) * CFrame.Angles(math.rad(0), math.rad(-45), math.rad(-45)), 0.3)
	MoveLimb(Rig.Torso.Neck, CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(90), math.rad(180), math.rad(25)), 0.3)
end
local function HomeLookAtRef(Rig)
	if not Rig then return end
	MoveLimb(Rig.Torso.Neck, CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(90), math.rad(180), math.rad(25)), 0.3)

end
local function AwayLookAtRef(Rig)
	if not Rig then return end
	MoveLimb(Rig.Torso.Neck, CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(90), math.rad(180), math.rad(-25)), 0.3)

end

warn(22222)
--// Kickoff Function
local function KickOffFunc(poss)
	local possesion = "Home"
	KickOffReq:KickOffPlaceHome()
	--[[if poss == "Home" then
		possesion = "Away"
		KickOffReq:KickOffPlaceAway()
		elseif poss == "Away" then
		possesion = "Home"
		KickOffReq:KickOffPlaceHome()
	end
	--]]
	local HomeTeam 
	local AwayTeam
	for i, v in pairs(game.Teams:GetChildren()) do
		if v:HasTag("Home") then
			HomeTeam = v
		elseif v:HasTag("Away") then
			AwayTeam = v
		end
	end
	--AutoRefSystem.RunClock()
	RS.RemoteEvent:FireAllClients("FadeOut")
	ServerScriptService.MainScript.ServerEvent:Fire("KickOff", possesion)
	wait(5)
	ReplicatedStorage.Events.RemoteEvent:FireAllClients("TweenScoreBoard", "true")
	if possesion == "Home" then
		warn("Possesion is " , possesion)
		for i, plr in pairs(game.Players:GetPlayers()) do
			if plr.Character and plr.Character:FindFirstChild("Torso") then
				warn("Has character")
				if plr.Team == AwayTeam then 
					warn("Yes")
					plr.Character.Torso.Anchored = false

				--plr.Character.Humanoid.JumpPower = OrigJump[i]
				if OrigJump[plr.Name] ~= nil then
					plr.Character.Humanoid.JumpPower = OrigJump[plr.Name]
					OrigJump[plr.Name] = nil
				end
				if OrigSpeed[plr.Name] ~= nil then
					plr.Character.Humanoid.WalkSpeed = OrigSpeed[plr.Name]
				end
				end
			end
		end
		wait(5)
		for i, plr in pairs(game.Players:GetPlayers()) do
			if plr.Character and plr.Character:FindFirstChild("Torso") then
				if plr.Team == HomeTeam then 
					plr.Character.Torso.Anchored = false

					--plr.Character.Humanoid.JumpPower = OrigJump[i]
					if OrigJump[plr.Name] ~= nil then
						plr.Character.Humanoid.JumpPower = OrigJump[plr.Name]
						OrigJump[plr.Name] = nil
					end
					if OrigSpeed[plr.Name] ~= nil then
						plr.Character.Humanoid.WalkSpeed = OrigSpeed[plr.Name]
					end
				end
			end
		end
	elseif possesion == "Away" then
		for i, plr in pairs(game.Players:GetPlayers()) do
			if plr.Character and plr.Character:FindFirstChild("Torso") then
				if plr.Team == HomeTeam then 
					plr.Character.Torso.Anchored = false	
					--plr.Character.Humanoid.JumpPower = OrigJump[i]
					if OrigJump[plr.Name] ~= nil then
						plr.Character.Humanoid.JumpPower = OrigJump[plr.Name]
						OrigJump[plr.Name] = nil
					end
					if OrigSpeed[plr.Name] ~= nil then
						plr.Character.Humanoid.WalkSpeed = OrigSpeed[plr.Name]
						OrigSpeed[plr.Name] = nil
					end
				end
			end
		end	
		wait(5)
		for i, plr in pairs(game.Players:GetPlayers()) do
			if plr.Character and plr.Character:FindFirstChild("Torso") then
				if plr.Team == AwayTeam then 
					plr.Character.Torso.Anchored = false	
					--plr.Character.Humanoid.JumpPower = OrigJump[i]
					if OrigJump[plr.Name] ~= nil then
						plr.Character.Humanoid.JumpPower = OrigJump[plr.Name]
						OrigJump[plr.Name] = nil
					end
					if OrigSpeed[plr.Name] ~= nil then
						plr.Character.Humanoid.WalkSpeed = OrigSpeed[plr.Name]
						OrigSpeed[plr.Name] = nil
					end
				end
			end
		end	
	end
	
	
end












local function CoinFlip(Rig, targetPosition)

	-- Random wait before toss
	local waitin = randomWait(1, 3)
	wait(waitin)

	-- Animate arm and neck for toss
	MoveLimb(Rig.Torso["Right Shoulder"], CFrame.new(1,0.5,-0.5) * CFrame.Angles(math.rad(0),math.rad(125),math.rad(25)), 0.4)
	MoveLimb(Rig.Torso.Neck, CFrame.new(0,1,0) * CFrame.Angles(math.rad(65),math.rad(-180),0), 0.4)
	wait(0.5)

	-- Clone coin
	local coin = Rig.Coin.Handle:Clone()
	coin.CFrame = Rig.Coin.Handle.CFrame
	coin.Parent = workspace
	coin.Anchored = true
	coin.CanCollide = false
	Rig.Coin.Handle:Destroy()

	-- Determine heads/tails randomly
	local finalRotationX = math.random(0,1) == 1 and 0 or math.rad(180) -- 0 = heads, 180 = tails
	print(finalRotationX)
	-- Projectile calculation
	local startPos = coin.Position
	local endPos = targetPosition
	local flightTime = 1.5
	local peakHeight = 8
	local dt = 0.03

	local positions = {}
	for t = 0, flightTime, dt do
		local alpha = t / flightTime
		local horizontal = startPos:Lerp(endPos, alpha)
		local height = 4 * peakHeight * alpha * (1 - alpha)
		table.insert(positions, Vector3.new(horizontal.X, horizontal.Y + height, horizontal.Z))
	end

	-- Animate coin along positions with spin
	task.spawn(function()
		for i, pos in ipairs(positions) do
			local spin = CFrame.Angles(math.rad(360*i/5), math.rad(360*i/3), math.rad(360*i/7))
			coin.CFrame = CFrame.new(pos) * spin
			wait(dt)
		end
		-- Coin lands with random heads/tails
		coin.CFrame = CFrame.new(endPos) * CFrame.Angles(finalRotationX, 0, 0)
		
	end)

	-- Toss follow-through animation
	MoveLimb(Rig.Torso.Neck, CFrame.new(0,1,0) * CFrame.Angles(math.rad(115),math.rad(-180),0), 0.5)
	MoveLimb(Rig.Torso["Right Shoulder"], CFrame.new(1,0.5,-0.5) * CFrame.Angles(math.rad(0),math.rad(125),math.rad(75)),0.3)

	wait(1)
	RevertLimb(Rig.Torso["Right Shoulder"])
	MoveLimb(Rig.Torso.Neck, CFrame.new(0,1,0) * CFrame.Angles(math.rad(70),math.rad(-180),0),0.6)
	wait(1)
	ZoomToCoin:Play()
	
	
	ReplicatedStorage.Events.RemoteEvent:FireAllClients("Cointoss", "ZoomCoin", "Start")
	wait(5)


	-- Decide where the referee looks

	if finalRotationX == 0 then
		LookAtHomeTeam(workspace.Map.CoinToss.Referee)
	else
		LookAtAwayTeam(workspace.Map.CoinToss.Referee)
	end
	ReplicatedStorage.Events.RemoteEvent:FireAllClients("Cointoss", "ZoomCoin", "Normal")
	wait(5)
	RS.RemoteEvent:FireAllClients("FadeIn")
	wait(1)
	workspace.Map.CoinToss:Destroy()
	workspace:WaitForChild("Handle"):Destroy()
	
	warn("Gave JumpPower Back")	
	ReplicatedStorage.Events.RemoteEvent:FireAllClients("Cointoss", "End")
	
	
	wait(1)
	game.ReplicatedStorage.GameStatus.Value = "Game"
	game.ReplicatedStorage.GameValues.Kickoff.Value = true
	KickOffFunc()
	AutoRefSystem.MatchState.MatchStarted = true
	
	--// After this Sort out players still in game and place them in kickoff, make kickoff function
	
	
	
end 

local function CoinFlipPrep(Rig)
	MoveCamToMid:Play()
	workspace.Map.CoinToss.Referee.Coin.Handle.Transparency = 0
	MoveLimb(Rig.Torso["Right Shoulder"], CFrame.new(1, 0.5, -0.5) * CFrame.Angles(math.rad(0), math.rad(125), math.rad(45)), 0.6)
end


--//start

local function TeamPlayer(id, team)
	local plr = Players:GetPlayerByUserId(id)

	warn(team)
	warn("Workin")

	local username = "Unknown"

	local success, result = pcall(function()
		return Players:GetNameFromUserIdAsync(id)
	end)

	if success then
		username = result
	end

	local plrdata = {
		id = id,
		user = username
	}

	if team == "Home" then
		HomeTeam[id] = true

		if plr and hometeam then
			plr.Team = hometeam
		end

		PlayarDataOOP.Teams.Home[id] = plrdata

	elseif team == "Away" then
		AwayTeam[id] = true

		if plr and awayteam then
			plr.Team = awayteam
		end

		PlayarDataOOP.Teams.Away[id] = plrdata
	end
end
local function countTable(t)
	local count = 0
	for _ in pairs(t) do count += 1 end
	return count
end

local function PickPlayer(team)
	warn("Picking Player")
	local players = PlayarDataOOP.Data
	warn(3)
	warn(players)
	local validPlayers = {}
	for _, plr in pairs(players) do
		warn(plr)
		warn(plr.Id)
		warn(plr["Id"])
		if not HomeTeam[plr.Id] and not AwayTeam[plr.Id] and plr.Id ~= captains[1] and plr.Id ~= captains[2] then
			local userid = plr.Id
			warn(plr.Id)
			warn("==========")
			table.insert(validPlayers, plr)
		end
	end
	-- ^ Gets all players
	warn(#validPlayers)
	if #validPlayers == 0 then
		warn("No valid players left")
		return
	end
	local randomIndex = math.random(1, #validPlayers)
	warn(validPlayers)
	warn(validPlayers[randomIndex])
	local chosenplr = validPlayers[randomIndex]
	if PlayarDataOOP.Data[chosenplr.Id] then
		warn("Found Player")
		if team == "Home" then
			HomeTeam[chosenplr.Id] = true
			TeamPlayer(chosenplr.Id, "Home")
			warn("Picked Player")
			RS.RemoteEvent:FireAllClients("PlayerPicked","Home", PlayarDataOOP.Data[chosenplr.Id].Username)
			for i, v in pairs(game.Teams:GetChildren())  do
				if CollectionService:HasTag(v, "Home") then
					warn(v.Name)
					
						local plr = Players:GetPlayerByUserId(chosenplr.Id)
						
						if plr then
							Players:GetPlayerByUserId(chosenplr.Id).Team = v
						end
						
					
				end
			end

		elseif team == "Away" then
			AwayTeam[chosenplr.Id] = true
			TeamPlayer(chosenplr.Id, "Away")
			warn("Picked Player")
			RS.RemoteEvent:FireAllClients("PlayerPicked","Away", PlayarDataOOP.Data[chosenplr.Id].Username)
			for i, v in pairs(game.Teams:GetChildren())  do
				if CollectionService:HasTag(v, "Away") then
					warn(v)
					
						local plr = Players:GetPlayerByUserId(chosenplr.Id)
						warn(plr)
						if plr then
							Players:GetPlayerByUserId(chosenplr.Id).Team = v
						end
						
					
				end
			end
		end
	else
		warn("Player not found")
		--PickPlayer(team)
		wait(.5)
	end
end
local function IsPlayerInServer(userid)
	local player = Players:GetPlayerByUserId(userid)
	
	warn(player)
	if player then
		return true
	else
		return false
	end
	
	
end

local Votes = 0
local VotesNeeded = 0
local Voting = false

local function StartCoinToss(tuple1)
	warn("Coin Toss")
	if tuple1 == "Start" then
		--//Reset Vars
		HomeCapsAvailable = {}
		AwayCapsAvailable = {}
		HomeCaps = {}
		AwayCaps = {}
		HomeCapNum = 0
		AwayCapNum = 0
		HomeCapsAvailable = HomeTeam
		AwayCapsAvailable = AwayTeam
		HomeCapsAvailable[captains[1]] = nil
		AwayCapsAvailable[captains[2]] = nil
		local HomeTeam
		local AwayTeam
		
		
		RS.RemoteEvent:FireAllClients("Skip PreGame", false)
		wait(5)
		RS.RemoteEvent:FireAllClients("FadeIn")
		OrigJump = {}
		OrigSpeed = {}
		for _, plr in pairs(game.Players:GetPlayers()) do
			if plr.Character and plr.Character:FindFirstChild("Torso") then
				OrigSpeed[plr.Name] = plr.Character.Humanoid.WalkSpeed
				OrigJump[plr.Name] = plr.Character.Humanoid.JumpPower
				plr.Character.Humanoid.WalkSpeed = 0
				plr.Character.Humanoid.JumpPower = 0
			end
		end
		wait(3)
		local CoinTossAssets = ReplicatedStorage.CoinToss:Clone()
		CoinTossAssets.Parent = workspace.Map
		workspace.Map.Props["Field Seperator"].CanCollide = false
		workspace.Map.Props["Field Seperator"].Transparency = 1
		workspace.Map.Props["Field Seperator"].CanTouch = false
	
		RS.RemoteEvent:FireAllClients("Cointoss", "Start")
		
		local cap1Player = Players:GetPlayerByUserId(captains[1])
		local cap1plr = cap1Player and cap1Player.Character or nil

		local cap2Player = Players:GetPlayerByUserId(captains[2])
		local cap2plr = cap2Player and cap2Player.Character or nil
		for i, v in pairs(game.Teams:GetChildren()) do
			if v:HasTag("Home") then
				HomeTeam = v
			elseif v:HasTag("Away") then
				AwayTeam = v
			end
		end
		-- comeback
		task.spawn(function()
			for i, v in pairs(HomeTeam) do
				if HomeCapNum < 4 then

					HomeCapNum += 1
					local positions = {
						CFrame.new(-8.616, 3.356, 3.611) * CFrame.Angles(0, math.rad(-90), 0),
						CFrame.new(-8.616, 3.356, -0.583) * CFrame.Angles(0, math.rad(-90), 0),
						CFrame.new(-8.616, 3.356, -4.876) * CFrame.Angles(0, math.rad(-90), 0),
						CFrame.new(-8.619, 0.356, 7.748) * CFrame.Angles(0, math.rad(-90), 0)
					}
					warn(i .. " is your number " .. HomeCapNum .. " Pick.")
					--Here 
					local HomeCapPlrCheck = Players:GetPlayerByUserId(i)

					local HomeCapPlr = HomeCapPlrCheck and HomeCapPlrCheck.Character or nil
					if HomeCapPlr then
						warn(HomeCapPlr)
						HomeCapPlr.HumanoidRootPart.CFrame = positions[HomeCapNum]
					end


					HomeCaps[i] = true
					if HomeCapNum == 4 then
						HomeCapNum += 1
						warn(i .. " is your number " .. HomeCapNum .. " Pick.")
					end

				end
			end
			for i, v in pairs(AwayTeam) do
				if AwayCapNum < 4 then
					AwayCapNum += 1
					warn(i .. " is your number " .. AwayCapNum .. " Pick.")

					local positions = {
						CFrame.new(6.613, 3.356, -0.599) * CFrame.Angles(0, math.rad(90), 0),
						CFrame.new(6.613, 0.356, 3.595) * CFrame.Angles(0, math.rad(90), 0),
						CFrame.new(6.613, 0.356, -4.876) * CFrame.Angles(0, math.rad(90), 0),
						CFrame.new(6.613, 0.356, 7.888) * CFrame.Angles(0, math.rad(90), 0)
					}
					local AwayCapPlrCheck = Players:GetPlayerByUserId(i)
					local AwayCapPlr = AwayCapPlrCheck and AwayCapPlrCheck.Character or nil

					if AwayCapPlr then
						warn(AwayCapPlr)
						AwayCapPlr.HumanoidRootPart.CFrame = positions[AwayCapNum]
					end
					AwayCaps[i] = true
					if AwayCapNum == 4 then
						AwayCapNum += 1
						warn(i .. " is your number " .. AwayCapNum .. " Pick.")
					end
				end
			end
		end)
		if cap2plr then
			cap2plr.HumanoidRootPart.CFrame = CFrame.new(4.034, 3.356, 2.271) * CFrame.Angles( 0, math.rad(90), 0)
		end
		if cap1plr then
			cap1plr.HumanoidRootPart.CFrame = CFrame.new(-6.332, 3.356, 2.271) * CFrame.Angles( 0, math.rad(-90), 0)
		end
		RS.RemoteEvent:FireAllClients("FadeOut")
		wait(4)
		warn("start")
		LookAtHomeTeam(workspace.Map.CoinToss.Referee)
		wait(.1)
		
		if cap1plr then
			HomeLookAtRef(cap1plr)
		end
		--[[for i, v in pairs(workspace.Map.CoinToss:GetChildren()) do
			if v.Name == "HomeNPC" then
				HomeLookAtRef(v)
			end
		end]]
		for i, v in pairs(HomeCaps) do
			warn(v)
			warn("Would have lerped home person")
			local plr = Players:GetPlayerByUserId(i)
			local CPlr = plr and plr.Character or nil
			if CPlr then
				HomeLookAtRef(CPlr)
			end
			
		end
		wait(5)
		if cap1plr then
			RevertLimb(cap1plr.Torso["Neck"])
		end
		for i, v in pairs(HomeCaps) do
			warn(v)
			warn("Would have lerped home person")
			local plr = Players:GetPlayerByUserId(i)
			local CPlr = plr and plr.Character or nil
			if CPlr then
				RevertLimb(CPlr.Torso["Neck"])
			end

		end
		LookAtAwayTeam(workspace.Map.CoinToss.Referee)
		if cap2plr then
		AwayLookAtRef(cap2plr)
		end
		for i, v in pairs(AwayCaps) do
			warn(v)
			warn("Would have lerped home person")
			local plr = Players:GetPlayerByUserId(i)
			local CPlr = plr and plr.Character or nil
			if CPlr then
				AwayLookAtRef(CPlr)
			end

		end
		wait(5)
		if cap2plr then
		RevertLimb(cap2plr.Torso["Neck"])
		end
		for i, v in pairs(AwayCaps) do
			warn(v)
			warn("Would have lerped home person")
			local plr = Players:GetPlayerByUserId(i)
			local CPlr = plr and plr.Character or nil
			if CPlr then
				RevertLimb(CPlr.Torso["Neck"])
			end

		end

		wait(.3)
		RevertLimb(workspace.Map.CoinToss.Referee.Torso["Neck"])
		RevertLimb(workspace.Map.CoinToss.Referee.Torso["Left Shoulder"])



		wait(.4)
		CoinFlipPrep(workspace.Map.CoinToss.Referee)
		wait(1)



		CoinFlip(workspace.Map.CoinToss.Referee,Vector3.new(-1.778, 0.546, 4.217))


	end
end


ReplicatedStorage.Events.RemoteEvent.OnServerEvent:Connect(function(plr, turple1)
	warn(turple1)
	if turple1 == "PlayerVoted" then
		if Voting then
			
			warn("Needed " .. VotesNeeded .. "Votes, Now " .. VotesNeeded - 1)
			if Votes < VotesNeeded then
				Votes += 1
				local text = "Skip Pre-Game (" .. Votes .. "/" .. VotesNeeded ..  ")"
				RS.RemoteEvent:FireAllClients("VoteConfirm", text )
				if Votes == VotesNeeded  then
					local text = "Skip Pre-Game (" .. Votes .. "/" .. VotesNeeded ..  ")"
					RS.RemoteEvent:FireAllClients("VoteConfirm", text )


					task.cancel(countpg)
					StartCoinToss("Start")
				end
			end
		end
	end


end)

local function VotingSystem()
	warn("Voting System Started")

	local players = PlayarDataOOP.Data
	local availableCount = 0
	for id, _ in pairs(players) do
		if not HomeTeam[id] and not AwayTeam[id] and id ~= captains[1] and id ~= captains[2] then
			availableCount += 1
		end
	end
	if activeTimer then 
		local success = pcall(function()
			task.cancel(activeTimer)
		end)
		activeTimer = nil
	end
	if availableCount == 0 then
		warn("DRAFT FINISHED")
		-- Safety check before canceling
		ReplicatedStorage.GameStatus.Value = "PreGame"
		 warn(HomeTeam)
		 warn(AwayTeam)
		 warn("Start Here")
		if IsPlayerInServer(captains[1]) then
			warn( IsPlayerInServer(captains[1]))
			local player = Players:GetPlayerByUserId(captains[1])
			if player then
				for i, v in pairs(game.Teams:GetChildren())  do
					if CollectionService:HasTag(v, "Home") then
						warn(v.Name)
						
							player.Team = v
						
					end
				end
			end
		end
		if IsPlayerInServer(captains[2]) then
			warn(IsPlayerInServer(captains[2]))
			local player = Players:GetPlayerByUserId(captains[2])
			if player then
				for i, v in pairs(game.Teams:GetChildren())  do
					if CollectionService:HasTag(v, "Away") then
						warn(v.Name)

						player.Team = v

					end
				end
			end
		end
		game.Workspace.Map.Props["Field Seperator"].CanCollide = true
		game.Workspace.Map.Props["Field Seperator"].Transparency = .3
		task.spawn(function()
			warn(3)
			wait(7)
			RS.RemoteEvent:FireAllClients("FadeIn")
			wait(1)
			RS.RemoteEvent:FireAllClients("SetCam", "Scriptable", "VotingCam", "Stop")
			RS.RemoteEvent:FireAllClients("SetCam", "Custom")
			RS.RemoteEvent:FireAllClients("SetCam", "FOV", 70)
			
			
			for i, v in pairs(game.Players:GetChildren()) do
				if v.Team:HasTag("Home") then
					RS.RemoteEvent:FireClient(v, "StartGameCutscene", "Home")
					elseif v.Team:HasTag("Away") then
					RS.RemoteEvent:FireClient(v, "StartGameCutscene", "Away")
				end
			end
			
			
			--RS.RemoteEvent:FireAllClients("TweenScoreBoard", true)
			task.spawn(function()
				
			
				wait(42)
				Voting = true
				Votes = 0
				cdt = 30
				local function GetTeamNumber()
					local number = 0
					for i ,v in pairs(game.Teams:GetChildren()) do
						if v:HasTag("Home") or v:HasTag("Away") then
						number += #v:GetPlayers()
						end
					end
					return number
				end
				VotesNeeded = math.ceil(GetTeamNumber() * .33) 
				local text = "Skip Pre-Game (0/" .. VotesNeeded ..  ")"
				RS.RemoteEvent:FireAllClients("VoteConfirm", text )
				RS.RemoteEvent:FireAllClients("Skip PreGame", true)
				countpg = task.spawn(function()
					wait(cdt + 1)
					warn("Canceled")
					
					StartCoinToss("Start")
					
				end)
					
					
				
			
			end)
			
			
			if RunService:IsStudio() then
				task.spawn(function()
					warn("AddedPlr")
					PlayarDataOOP:FakePlayer(5)


				end)
			end
			
			--RS.RemoteEvent:FireAllClients("FadeOut")
			
			
			
			
		end)
		return 
	end

	local HPlayers = countTable(HomeTeam)
	local APlayers = countTable(AwayTeam)
	HomePicking = (HPlayers == APlayers) 

	-- FIXED TIMER RESET
	-- 3. Reset Timer (The "Safe" Way)


	ProcessingPick = false -- Unlock the draft because a new turn just started

	if HomePicking then
		warn("Home's Turn (16s)")
		activeTimer = task.delay(10, function()
			if ProcessingPick then return end -- If captain just clicked, ignore this
			ProcessingPick = true -- Lock the draft for the AI

			PickPlayer("Home")
			VotingSystem() 
		end)
	else
		warn("Away's Turn (16s)")
		activeTimer = task.delay(10, function()
			if ProcessingPick then return end -- If captain just clicked, ignore this
			ProcessingPick = true -- Lock the draft for the AI

			PickPlayer("Away")
			VotingSystem() 
		end)
	end
end




warn(22222)
RF.new("VotingFired", function(player, id, username)
	
	if ProcessingPick then return end -- 🛑 LOCK: Stops them from clicking while AI is picking

	if player.UserId ~= captains[1] and player.UserId ~= captains[2] then return end 
	if HomeTeam[id] or AwayTeam[id] then return end 

	if HomePicking then
		-- Home's Turn: Only captain[1] can fire
		if player.UserId == captains[1] then
			ProcessingPick = true -- 🛑 LOCK THE DRAFT IMMEDIATELY

			warn(username .. " picked for Home")
			HomeTeam[id] = true
			TeamPlayer(id, "Home")
			RS.RemoteEvent:FireAllClients("PlayerPicked", "Home", username)
			local targetPlayer = Players:GetPlayerByUserId(id)

			if targetPlayer then
				for i, v in pairs(game.Teams:GetChildren())  do
					if CollectionService:HasTag(v, "Home") then
						targetPlayer.Team = v
					end
				end
			end

			if activeTimer then task.cancel(activeTimer) end
			VotingSystem() 
		end
	else
		-- Away's Turn: Only captain[2] can fire
		if player.UserId == captains[2] then
			ProcessingPick = true -- 🛑 LOCK THE DRAFT IMMEDIATELY

			warn(username .. " picked for Away")
			AwayTeam[id] = true
			TeamPlayer(id, "Away")
			RS.RemoteEvent:FireAllClients("PlayerPicked", "Away", username)
			local targetPlayer = Players:GetPlayerByUserId(id)

			if targetPlayer then
				for i, v in pairs(game.Teams:GetChildren())  do
					if CollectionService:HasTag(v, "Away") then
						targetPlayer.Team = v
					end
				end
			end

			if activeTimer then task.cancel(activeTimer) end
			VotingSystem() 
		end
	end
end)
warn(4123123)
--ReplicatedStorage.GameStatus:GetPropertyChangedSignal("Value"):Connect(function()
--	if ReplicatedStorage.GameStatus.Value == "Voting" then
		
--	end
--end)


--[=[
StartsGame


]=]
local CollServ = game:GetService("CollectionService")
local function startGame()
	local Teams = game:GetService("Teams")

	for _, team in ipairs(Teams:GetChildren()) do
		if CollectionService:HasTag(team, "Home") then
			hometeam = team
		elseif CollectionService:HasTag(team, "Away") then
			awayteam = team
		end
	end
	ReplicatedStorage.GameStatus.Value = "Voting"
	
	HomePicking = true
	local spawns = {}
	local fakeplr = {}
	captains = {}
	for _, obj in ipairs(SpawnFolder:GetChildren()) do
		if obj:IsA("BasePart") then
			table.insert(spawns, obj)
		end
	end

	for _, obj in ipairs(SpawnFolder:GetChildren()) do
		if obj:IsA("BasePart") then
			table.insert(spawns, obj)
		end
	end
	
	if #spawns == 0 then
		warn("No spawn parts found!")
		return
	end

	-- 2. Global Effects (Happens once for everyone)
	RS.RemoteEvent:FireAllClients("Disable", "DiveEnabled")
	RS.RemoteEvent:FireAllClients("Movement", "Off")
	RS.RemoteEvent:FireAllClients("ForceCloseMenu")

	task.delay(4, function()
		ts:Create(SpawnFolder.Parent.FinishLine, TweenInfo.new(1, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
	end)

	task.wait(3)
	RS.RemoteEvent:FireAllClients("FadeIn")

	-- 3. Prepare and Freeze Everyone (Instant Loop)
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if char and char:FindFirstChild("Humanoid") then
			char.Humanoid.WalkSpeed = 0
		end
	end

	task.wait(1) -- Wait for the screen to go black

	-- 4. The Teleport (Instant Loop)
	-- We move everyone at the SAME TIME while the screen is black
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")

		if hrp and #spawns > 0 then
			local ind = math.random(1, #spawns)
			local spwn = spawns[ind]
			table.remove(spawns, ind) -- Ensures no two people get the same spot

			hrp.CFrame = spwn.CFrame + Vector3.new(0, 3, 0)
		end
	end

	task.wait(0.1)
	RS.RemoteEvent:FireAllClients("FadeOut")

	-- 5. The Countdown/Wait
	task.wait(6)

	-- 6. Unfreeze Everyone (Instant Loop)
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if char and char:FindFirstChild("Humanoid") then
			char.Humanoid.WalkSpeed = 17
		end
	end

	RS.RemoteEvent:FireAllClients("Enable", "DiveEnabled")
	
	
	
	wait(1)
	SpawnFolder.Parent.FinishLine.CanTouch = true
	
	SpawnFolder.Parent.FinishLine.Touched:Connect(function(otherpart)
		
		if otherpart.Parent:FindFirstChild("Humanoid") then
			
			
			local plrfrmchar = game.Players:GetPlayerFromCharacter(otherpart.Parent)
			if captains[1] == plrfrmchar.UserId then return end
			if captains[2] == plrfrmchar.UserId then return end
			if captains[1] == nil then
				warn("No Home Captain, it will be this guy")
				captains[1] = plrfrmchar.UserId 
			elseif captains[1] ~= nil and captains[2] == nil then
				warn("No Away Captain, it will be this guy")
				captains[2] = plrfrmchar.UserId
				
				warn("We done")
				SpawnFolder.Parent.FinishLine.CanTouch = false
				SpawnFolder.Parent.FinishLine.Transparency = 1
				warn("Both Captains have been selected")
				warn(captains)
				--//StartGame
				wait(2.5)
				RS.RemoteEvent:FireAllClients("FadeIn")
				wait(1)
				warn()
				---//Move this to local
				warn(captains[2])
				
				local success, hname = pcall(function()
					return Players:GetNameFromUserIdAsync(captains[1])
				end)
				
				if success then
					warn("Worked")
				else
					warn("Failed")
					hname = "HomeCaptain"
				end
				local succ, aname = pcall(function()
					return Players:GetNameFromUserIdAsync(captains[2])
				end)
				
				if succ then
					warn("Worked")
				else
					warn("Failed")
					aname = "AwayCaptain"
				end
				
				
				
				local HContent, Ready = Players:GetUserThumbnailAsync(captains[1], Enum.ThumbnailType.HeadShot , Enum.ThumbnailSize.Size420x420)
				local AContent, Ready1 = Players:GetUserThumbnailAsync(captains[2], Enum.ThumbnailType.HeadShot , Enum.ThumbnailSize.Size420x420)
				
				
				local data1 = {
					["HomeCaptain"] = {
						userId = captains[1],
						Name = hname,
						HomeImg = HContent
					},
					["AwayCaptain"] = {
						userId = captains[2],
						Name = aname,
						AwayImg = AContent
						}
				}
				HomeTeam[captains[1]] = true
				TeamPlayer(captains[1], "Home")
				AwayTeam[captains[2]] = true
				TeamPlayer(captains[2], "Away")
				warn(data1)
				wait(2)
				RS.RemoteEvent:FireAllClients("VotingUI", data1)
				--//GettingPlayer
				if RunService:IsStudio() then
					task.spawn(function()
						PlayarDataOOP:FakePlayer(1)

						wait(7)
						PlayarDataOOP:FakePlayer(2)
						PlayarDataOOP:FakePlayer(3)
						wait(5)
						PlayarDataOOP:FakePlayer(4)
						
						
					end)
				end

				VotingSystem()
				
				
				
				
				RS.RemoteEvent:FireAllClients("SetCam", "Scriptable", "VotingCam", "Start")
				wait(1)
				RS.RemoteEvent:FireAllClients("FadeOut")
				wait(1)
				RS.RemoteEvent:FireAllClients("SetCam", "FOV" , "Tween" , 1.5, Enum.EasingStyle.Exponential , Enum.EasingDirection.InOut , 55)
			
				
				
			elseif captains[1] ~= nil and captains[2] ~= nil then return end
		end
		
	end)
	
	--VotingSystem
	


end








-- example trigger

RF.new("StartGame", function(plr)
	warn(plr.UserId)
	if plr.UserId ~= 4655444274 and plr.UserId ~= -1 then return end
	--warn("Starting game")
	if game.ReplicatedStorage.GameStatus.Value == "Intermission" then
		startGame()
	end
	
end)
--startGame()
wait(10)
startGame()
--// News Reporter Cutscene





--local function NewsReporterSel()
--	local gender = math.random(1,2)
--	local skinTone = math.random(1,3)
--	local hair = "Black"
--	local height = math.random(1,3)
--	local ReporterData = {
--		Gender = gender,
--		SkinColor = skinTone,
--		HairStyle = hair,
--		Height = height,
--		Hair = hair	
--	}
--	if height == 1 then
--		--Thin
		
--		ReporterData.Height = "Short"
--	elseif height == 2 then
--		--Average
		
--		ReporterData.Height = "Average"
--	elseif height == 3 then
--		ReporterData.Height = "Tall"
--	end
--	if gender == 1 then
--		--Boy
--		warn("Boy")
--		ReporterData.Gender = "Man"
--		if skinTone == 1 then
--			--Black
--			warn("Black")
--			ReporterData.SkinColor = "Black"
--			ReporterData.Hair = "Black"
--		elseif skinTone == 2 then
--			warn("White")
--			ReporterData.SkinColor = "White"
--			local hair = math.random(1,5)
--			if hair == 1 then
--				ReporterData.Hair = "Black"
--			elseif hair == 2 then
--				ReporterData.Hair = "White"
--			elseif hair == 3 then
--				ReporterData.Hair = "Blonde"
--			elseif hair == 4 then
--				ReporterData.Hair = "Brown"
--			elseif hair == 5 then
--				ReporterData.Hair = "Orange"

--			end
--			--black, white, blonde, red, orange

--		elseif skinTone == 3 then
--			--Asian
--			warn("Asian")
--			ReporterData.SkinColor = "Asian"
--			ReporterData.Hair = "Black"

--		end
--		local hairstyle = math.random(1,10)
--		ReporterData.HairStyle = hairstyle

--		if hairstyle == 1 then

--		elseif hairstyle == 2 then

--		elseif hairstyle == 3 then

--		elseif hairstyle == 4 then

--		elseif hairstyle == 5 then

--		elseif hairstyle == 6 then

--		elseif hairstyle == 7 then

--		elseif hairstyle == 8 then

--		elseif hairstyle == 9 then

--		elseif hairstyle == 10 then
--		end
--	else
--		--Girl

--		ReporterData.Gender = "Women"
--		if skinTone == 1 then
--			--Black

--			ReporterData.SkinColor = "Black"
--			ReporterData.Hair = "Black"
--		elseif skinTone == 2 then

--			ReporterData.SkinColor = "White"
--			local hair = math.random(1,5)
--			if hair == 1 then
--				ReporterData.Hair = "Black"
--			elseif hair == 2 then
--				ReporterData.Hair = "White"
--			elseif hair == 3 then
--				ReporterData.Hair = "Blonde"
--			elseif hair == 4 then
--				ReporterData.Hair = "Brown"
--			elseif hair == 5 then
--				ReporterData.Hair = "Orange"

--			end
--			--black, white, blonde, red, orange

--		elseif skinTone == 3 then
--			--Asian

--			ReporterData.SkinColor = "Asian"
--			ReporterData.Hair = "Black"

--		end
--		local hairstyle = math.random(1,10)
--		ReporterData.HairStyle = hairstyle

--		if hairstyle == 1 then

--		elseif hairstyle == 2 then

--		elseif hairstyle == 3 then

--		elseif hairstyle == 4 then

--		elseif hairstyle == 5 then

--		elseif hairstyle == 6 then

--		elseif hairstyle == 7 then

--		elseif hairstyle == 8 then

--		elseif hairstyle == 9 then

--		elseif hairstyle == 10 then
--		end
--	end
--	return ReporterData
--end








--local function GenReporter()
--	local RIG = game.Workspace.Map.Props.NewsReporter
--	local GetReporter = NewsReporterSel()
--	warn(GetReporter.Gender)
--	warn(GetReporter.SkinColor)
--	warn(GetReporter.Hair)
--	warn(GetReporter.HairStyle)
--	warn(GetReporter.Height)
--	local skincolor
--	if GetReporter.SkinColor == "Black" then
--		skincolor = Color3.fromRGB(105, 64, 40)
--	elseif GetReporter.SkinColor == "White" then
--		skincolor = Color3.fromRGB(241, 146, 92)
--	elseif GetReporter.SkinColor == "Asian" then
--		skincolor = Color3.fromRGB(248, 217, 109)
--	end
--	for i,v in pairs(game.Workspace.Map.Props.NewsReporter:GetChildren()) do
--		if v.ClassName == "Part" then
--			v.Color = skincolor
--		end 
--	end
--end

--GenReporter()



