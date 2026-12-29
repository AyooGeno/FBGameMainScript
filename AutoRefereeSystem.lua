--// Services
local Events = game:GetService("ReplicatedStorage").Events
local TargetReq =  Events:WaitForChild("TargetReq")
local SS = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayClockRun
local RefSystem = {}
RefSystem.__index = RefSystem
RefSystem.ClassName = RefSystem
local ClockRunning = false
local WhistleBlown = false
local line = game.Workspace.Chains.TackleLine
local StopPlayDebounce = false
local NewPlayDebounce = false
local VotingSystem = require(game.ServerScriptService.Voting.VotingLibrary)
RefSystem.MatchState = {

	["MatchStarted"] = false,
	["QuarterBack"] = "",
	["Time"] = 90,
	["Quarter"] = 1,
	["Down"] = 1,
	["LOS"] = 30,
	["FD"] = 40,
	["PlayClock"] = 24,
	["Hiked"] = false,
	["TeamOnOffense"] = "Home",
	["TeamOnDefense"] = "Away",
	["HomeScore"] = 0,
	["AwayScore"] = 0,
	["BallPass0YL"] = false,
	["HomeBoxScore"] = {
		["Q1"] = 0,
		["Q2"] = 0,
		["Q3"] = 0,
		["Q4"] = 0	
	},
	["AwayBoxScore"] = {
		["Q1"] = 0,
		["Q2"] = 0,
		["Q3"] = 0,
		["Q4"] = 0	
	},

}


RefSystem.PlayerStats = {}
local function AddPlayerStats(player)
	RefSystem.PlayerStats[player] = {
		["Record"] = {
			["Wins"] = 0,
			["Losses"] = 0,
			["Ties"] = 0,
			["GamesPlayed"] = 0
		} ,
		["Offense"] = {
			["Passing"] = {
				["Attempts"] = 0, --
				["Completions"] = 0, --
				["Yards"] = 0, -- 
				["Touchdowns"] = 0, --
				["Interceptions"] = 0, -- 
				["Sacks"] = 0 --
			},
			["Rushing"] = {
				["Attempts"] = 0,  --
				["Yards"] = 0, --
				["Touchdowns"] = 0, --
			},
			["Receiving"] = { 
				["Yards"] = 0, --
				["Touchdowns"] = 0, --
				["Targets"] = 0, --
				["YAC"] = 0, -- 
				["Receptions"] = 0, --
				["IntAllowed"] = 0 --
			}
		},
		["Defense"] = {
			["Interceptions"] = 0, --
			["Touchdowns"] = 0, --
			["Targets"] = 0, --
			["CompAllowed"] = 0, --
			["MissedTackles"] = 0, 
			["Sacks"] = 0, --
			["TacklesForLoss"] = 0, --
			["ForcedFumbles"] = 0,
			["Tackles"] = 0, --
			["Safeties"] = 0, 
			["PBU"] = 0
		},
		["Kicking"] = {
			["Attemps"] = 0,
			["Made"] = 0,
			["Yards"] = 0,
			["FGs"] = 0
		}
	}
	warn(RefSystem.PlayerStats)
	Events.RemoteEvent:FireAllClients("PlayerStats", RefSystem.PlayerStats)
end


RefSystem.LeagueTeam = {
	["Home"] = {
		Name = "Home",
		Abbv = "HME",
		LogoId = 6749509227,
		Colors = {
			Primary = Color3.new(0.898039, 0.156863, 0.168627),
			Secondary = Color3.new(1,1,1),
			Accent = Color3.new(1, 0.666667, 0)
		},
		Jerseys = {
			
			["HomeJersey"] = {
				["Shoulder"] = "Primary",
				["Handle"] = "Primary",
				["Collar"] = "Secondary",
				["Number"] = "Accent",
				["Pants"] = "Secondary",
				["Cleat"] = "Secondary",
				["Sock"] = "Secondary",
				["Sleeve"] = "Primary",
				["Helmet"] = "Primary",
				["Decal"] = "Primary",
				["Facemask"] = "Secondary",
				["ChinStrap"] = "Secondary",
			},
			["AwayJersey"] = {
				["Shoulder"] = "Primary",
				["Handle"] = "Primary",
				["Collar"] = "Secondary",
				["Number"] = "Accent",
				["Pants"] = "Secondary",
				["Cleat"] = "Secondary",
				["Sock"] = "Secondary",
				["Sleeve"] = "Primary",
				["Helmet"] = "Primary",
				["Decal"] = "Primary",
				["Facemask"] = "Secondary",
				["ChinStrap"] = "Secondary",
			}
			
		}
		
	},
	["Away"] = {
		Name = "Away",
		Abbv = "AWY",
		LogoId = 6749712796,
		Colors = {
			Primary = Color3.new(0.0627451, 0.235294, 0.545098),
			Secondary = Color3.new(0.113725, 0.113725, 0.113725),
			Accent = Color3.new(1, 1, 1)
		},
		Jerseys = {

			["HomeJersey"] = {
				["Shoulder"] = "Primary",
				["Handle"] = "Primary",
				["Collar"] = "Secondary",
				["Number"] = "Accent",
				["Pants"] = "Secondary",
				["Cleat"] = "Secondary",
				["Sock"] = "Secondary",
				["Sleeve"] = "Primary",
				["Helmet"] = "Primary",
				["Decal"] = "Primary",
				["Facemask"] = "Secondary",
				["ChinStrap"] = "Secondary",
			},
			["AwayJersey"] = {
				["Shoulder"] = "Primary",
				["Handle"] = "Primary",
				["Collar"] = "Secondary",
				["Number"] = "Accent",
				["Pants"] = "Secondary",
				["Cleat"] = "Secondary",
				["Sock"] = "Secondary",
				["Sleeve"] = "Primary",
				["Helmet"] = "Primary",
				["Decal"] = "Primary",
				["Facemask"] = "Secondary",
				["ChinStrap"] = "Secondary",
			}

		}

	},
	["Florida Gators"] = {
		Name = "Florida Gators",
		Abbv = "FLA",
		LogoId = 100334094921050,
		Colors = {
			Primary = Color3.new(0.980392, 0.266667, 0.054902),
			Secondary = Color3.new(0, 0.172549, 0.533333),
			Accent = Color3.new(1, 0.666667, 0)
		},
		Jerseys = {

			["HomeJersey"] = {
				["Shoulder"] = "Primary",
				["Handle"] = "Primary",
				["Collar"] = "Secondary",
				["Number"] = "Accent",
				["Pants"] = "Secondary",
				["Cleat"] = "Secondary",
				["Sock"] = "Secondary",
				["Sleeve"] = "Primary",
				["Helmet"] = "Primary",
				["Decal"] = "Primary",
				["Facemask"] = "Secondary",
				["ChinStrap"] = "Secondary",
			},
			["AwayJersey"] = {
				["Shoulder"] = "Primary",
				["Handle"] = "Primary",
				["Collar"] = "Secondary",
				["Number"] = "Accent",
				["Pants"] = "Secondary",
				["Cleat"] = "Secondary",
				["Sock"] = "Secondary",
				["Sleeve"] = "Primary",
				["Helmet"] = "Primary",
				["Decal"] = "Primary",
				["Facemask"] = "Secondary",
				["ChinStrap"] = "Secondary",
			}

		}

	},
	["Ole Miss"] = {
		Name = "Ole Miss Rebels",
		Abbv = "MISS",
		LogoId = 123652650913655,
		Colors = {
			Primary = Color3.new(0.811765, 0.0823529, 0.176471),
			Secondary = Color3.new(0.0823529, 0.156863, 0.298039),
			Accent = Color3.new(1, 1, 1)
		},
		Jerseys = {

			["HomeJersey"] = {
				["Shoulder"] = "Primary",
				["Handle"] = "Primary",
				["Collar"] = "Secondary",
				["Number"] = "Accent",
				["Pants"] = "Secondary",
				["Cleat"] = "Secondary",
				["Sock"] = "Secondary",
				["Sleeve"] = "Primary",
				["Helmet"] = "Primary",
				["Decal"] = "Primary",
				["Facemask"] = "Secondary",
				["ChinStrap"] = "Secondary",
			},
			["AwayJersey"] = {
				["Shoulder"] = "Primary",
				["Handle"] = "Primary",
				["Collar"] = "Secondary",
				["Number"] = "Accent",
				["Pants"] = "Secondary",
				["Cleat"] = "Secondary",
				["Sock"] = "Secondary",
				["Sleeve"] = "Primary",
				["Helmet"] = "Primary",
				["Decal"] = "Primary",
				["Facemask"] = "Secondary",
				["ChinStrap"] = "Secondary",
			}

		}

	}

}

game.Players.PlayerAdded:Connect(function(plr)
	AddPlayerStats(plr.UserId)
	Events.RemoteEvent:FireAllClients("PlayerStats", RefSystem.PlayerStats)
end)


local speedHolder = {}
local Targets = {}

local Players = game:GetService("Players")

function RefSystem.SetTargetTable(table)
	warn(table)
	Targets = table
	return Targets
end

local KickOffReq = require(game.ServerScriptService.MainScript.StartGame.Kickoff)
local Intercepted = false
function RefSystem.GetTargets(catcher, int)
	local fbc = workspace:FindFirstChild("Football")
	local targettable = {}
	if int then
		warn("Interception")
		for i, v in pairs(workspace:GetChildren()) do
			if v:FindFirstChild("Humanoid") and not v:FindFirstChild("Football") then
				local distance = (v.HumanoidRootPart.Position - catcher.Character.HumanoidRootPart.Position).Magnitude
				warn(v.Name)
				warn(distance)
				if distance <= 10 then

					table.insert(targettable, v.Name)
					local v = game.Players:GetPlayerFromCharacter(v)
					if v.Team:HasTag("Home") then
						if game.ReplicatedStorage.GameValues.HomePossession.Value then
							RefSystem.PlayerStats[v.UserId].Offense.Receiving.Targets += 1
							RefSystem.PlayerStats[v.UserId].Offense.Receiving.IntAllowed += 1
						else
							RefSystem.PlayerStats[v.UserId].Defense.Defender.Targets += 1
						end
					elseif v.Team:HasTag("Away") then
						if game.ReplicatedStorage.GameValues.HomePossession.Value then
							RefSystem.PlayerStats[v.UserId].Defense.Defender.Targets += 1
						else
							RefSystem.PlayerStats[v.UserId].Offense.Receiving.Targets += 1
							RefSystem.PlayerStats[v.UserId].Offense.Receiving.IntAllowed += 1
						end
					end
				end
			end
		end
	else
		for i, v in pairs(workspace:GetChildren()) do
			if v:FindFirstChild("Humanoid") and not v:FindFirstChild("Football") then
				local distance = (v.HumanoidRootPart.Position - catcher.Character.HumanoidRootPart.Position).Magnitude
				warn(v.Name)
				warn(distance)
				if distance <= 10 then

					table.insert(targettable, v.Name)
					local v = game.Players:GetPlayerFromCharacter(v)
					if v.Team:HasTag("Home") then
						if game.ReplicatedStorage.GameValues.HomePossession.Value then
							RefSystem.PlayerStats[v.UserId].Offense.Receiving.Targets += 1
						else
							RefSystem.PlayerStats[v.UserId].Defense.Defender.Targets += 1
							RefSystem.PlayerStats[v.UserId].Defense.Defender.CompAllowed += 1
						end
					elseif v.Team:HasTag("Away") then
						if game.ReplicatedStorage.GameValues.HomePossession.Value then
							RefSystem.PlayerStats[v.UserId].Defense.Defender.Targets += 1
							RefSystem.PlayerStats[v.UserId].Defense.Defender.CompAllowed += 1
						else
							RefSystem.PlayerStats[v.UserId].Offense.Receiving.Targets += 1
						end
					end
				end
			end
		end
	end
	return targettable
end


function RefSystem.GetTargetsInc()
	local fbc = workspace:FindFirstChild("Football")
	local targettable = {}
	for i, v in pairs(workspace:GetChildren()) do
		if v:FindFirstChild("Humanoid") then
			local distance = (v.HumanoidRootPart.Position - fbc.Position).Magnitude
			warn(v.Name)
			warn(distance)
			if distance <= 10 then

				table.insert(targettable, v.Name)
				local v = game.Players:GetPlayerFromCharacter(v)
				if v.Team:HasTag("Home") then
					if game.ReplicatedStorage.GameValues.HomePossession.Value then
						RefSystem.PlayerStats[v.UserId].Offense.Receiving.Targets += 1
					else
						RefSystem.PlayerStats[v.UserId].Defense.Targets += 1
					end
				elseif v.Team:HasTag("Away") then
					if game.ReplicatedStorage.GameValues.HomePossession.Value then
						RefSystem.PlayerStats[v.UserId].Defense.Targets += 1
					else
						RefSystem.PlayerStats[v.UserId].Offense.Receiving.Targets += 1
					end
				end
			end
		end
	end

	return targettable
end

local HTeam, ATeam
local CatchLine
local function SpawnCirclePlayers(centerPart, radius, team)
	local players = {}
	warn(team)
	-- Get players on the team
	for _, player in ipairs(game.Players:GetPlayers()) do
		if player.Team == team then
			table.insert(players, player)
		end
	end

	local amount = #players

	if amount == 0 then
		return
	end

	-- Position each player around the circle
	for i, player in ipairs(players) do
		local character = player.Character

		if character then
			local angle = math.rad((360 / amount) * (i - 1))

			local x = math.cos(angle) * radius
			local z = math.sin(angle) * radius

			local position =
				(centerPart.CFrame * CFrame.new(x, 0, z)).Position

			-- Face the center
			local pivotCFrame = CFrame.lookAt(
				position,
				centerPart.Position
			)

			character:PivotTo(pivotCFrame)
		end
	end
end




function RefSystem.Flag(Reason, player)
	warn("Flag: " .. Reason)

	local TeamFlagged 

	if game.ReplicatedStorage.GameValues.HomePossession.Value then
		TeamFlagged = "Home"
	else
		TeamFlagged = "Away"
	end



	if player then
		ReplicatedStorage.Events.RemoteEvent:FireAllClients("Flag", TeamFlagged, Reason)
	else
		ReplicatedStorage.Events.RemoteEvent:FireAllClients("Flag", TeamFlagged, Reason , player)
	end


	if RefSystem.MatchState.QuarterBack ~= "" then
		warn("Flagged: " .. RefSystem.MatchState.QuarterBack)
		local player = game.Players:GetPlayerByUserId(RefSystem.MatchState.QuarterBack)
		local character = player.Character
		if player then
			warn("QB IS FOUND")
			ReplicatedStorage.Events.RemoteEvent:FireClient(player, "Snap", "Cancel")

		end
		local hrp = character:FindFirstChild("HumanoidRootPart")
		local humanoid = character:FindFirstChild("Humanoid")
		local animate = character:FindFirstChild("Animate")
		if hrp and humanoid then
			warn(RefSystem.MatchState.QuarterBack)

			hrp.Anchored = false
			humanoid.WalkSpeed = speedHolder[player.UserId]
			humanoid.AutoRotate = true
			speedHolder[player.UserId] = nil
			workspace.Chains.LOS.Border.CanCollide = false

			-- Turn animations back on
			if animate then
				animate.Enabled = true
			end
		end

	end
end

local qbChosen = false
local QBStance = "rbxassetid://104192552934281"
local Football = game.ServerStorage.Football
function RefSystem.BallPlacement(pos)
	qbChosen = false

	local Teams = game:GetService("Teams")
	speedHolder = {}
	local HTeam
	local ATeam
	qbChosen = false
	-- Find Home and Away teams using tags
	for _, team in ipairs(Teams:GetChildren()) do
		if team:HasTag("Home") then
			HTeam = team
		elseif team:HasTag("Away") then
			ATeam = team
		end
	end

	warn("HTeam:", HTeam)
	warn("ATeam:", ATeam)
	warn("Incoming pos:", pos)

	local pos = RefSystem.MatchState.LOS

	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 0
	part.Size = Vector3.new(1,1,1)
	part.CFrame = pos * CFrame.new(0, 10, 0)
	part.Name = "Ball"
	part.Parent = workspace.TestBall
	game.Debris:AddItem(part, 10)

	if workspace:FindFirstChild("QbSpot") then
		workspace.QbSpot:Destroy()
	end
	local QbSpot = Instance.new("Part")
	QbSpot.Anchored = true
	QbSpot.CanCollide = false
	QbSpot.Transparency = 0
	QbSpot.Size = Vector3.new(.162,3.5,3.5)
	QbSpot.Parent = workspace
	QbSpot.Color = Color3.new(1, 1, 0)
	QbSpot.Material = Enum.Material.Neon
	QbSpot.Name = "QbSpot"
	QbSpot.Shape = "Cylinder"
	workspace.Chains.LOS.Border.CFrame = pos *  CFrame.new( 0, 70.1669998, 0)
	workspace.Chains.LOS.Border.CanCollide = true
	local function MakeQB(player)
		qbChosen = true
		local character = player.Character
		RefSystem.MatchState.QuarterBack = player.UserId
		game.ReplicatedStorage.GameValues.QB.Value = player.UserId
		local humanoid = character:FindFirstChild("Humanoid")
		local hrp = character:FindFirstChild("HumanoidRootPart")
		local animate = character:FindFirstChild("Animate")
		local animation = Instance.new("Animation")
		animation.AnimationId = "rbxassetid://104192552934281"
		local animation1 = Instance.new("Animation")
		animation1.AnimationId = "rbxassetid://129317932576805"
		local QbStance = humanoid:LoadAnimation(animation)
		local Clap = humanoid:LoadAnimation(animation1)
		local animation2 = Instance.new("Animation")
		animation2.AnimationId = "rbxassetid://115742423179194"
		local Hike = humanoid:LoadAnimation(animation2)
		local clapsound = Instance.new("Sound", character.Head)
		clapsound.SoundId = "rbxassetid://135855235933251"
		local db1 = false


		if hrp and humanoid then
			speedHolder[player.UserId] = humanoid.WalkSpeed

			-- Put player at QB spot
			if game.ReplicatedStorage.GameValues.HomePossession.Value then
				character:PivotTo(
					QbSpot.CFrame *
						CFrame.Angles(math.rad(90), 0, math.rad(-90))
				)
			elseif not game.ReplicatedStorage.GameValues.HomePossession.Value then
				character:PivotTo(
					QbSpot.CFrame *
						CFrame.Angles(math.rad(-90), 0, math.rad(-90))
				)
			end

			-- Freeze player
			humanoid.WalkSpeed = 0
			humanoid.AutoRotate = false
			hrp.Anchored = true
			ReplicatedStorage.Events.RemoteEvent:FireClient(player, "Toggle", "Off", "Stance")
			-- Stop current animations
			for _, track in humanoid:GetPlayingAnimationTracks() do
				track:Stop(0)
			end

			-- Disable Roblox movement animations
			if animate then
				animate.Enabled = false	
			end

			QbSpot:Destroy()
			QbStance:Play()

			RefSystem.MatchState.Hiked = false
			ReplicatedStorage.Events.RemoteEvent:FireClient(player, "Snap", "Start")




			ReplicatedStorage.Events.RemoteEvent.OnServerEvent:Connect(function(player, arg1, arg2)

				if player == player then
					if arg1 == "Snap" then
						warn("Snapped")
						if player.UserId == RefSystem.MatchState.QuarterBack then
							warn("Correct Player") 
						else 
							warn("Wrong Player") 
							return
						end
						if RefSystem.MatchState.Hiked == true then warn("Alr Hiked") return end


						if game.ReplicatedStorage.GameValues.PlayClock.Value > 3 then
							RefSystem.MatchState.Hiked = true
							warn("Hiked")
							clapsound:Play()
							ReplicatedStorage.Events.RemoteEvent:FireClient(player, "Snap", "Cancel")
							wait(1)
							-- Unfreeze
							local fb = Football:Clone()
							fb.Parent = character
							character.Hitbox.CharacterValues.Mode.Value = "Pass"
							hrp.Anchored = false
							humanoid.WalkSpeed = speedHolder[player.UserId]
							humanoid.AutoRotate = true
							speedHolder[player.UserId] = nil
							game.ReplicatedStorage.GameValues.PlayLive.Value = true
							warn("Make live true on hike")
							workspace.Chains.LOS.Border.CanCollide = false

							-- Turn animations back on
							if animate then
								animate.Enabled = true
							end
						else
							ReplicatedStorage.Events.RemoteEvent:FireClient(player, "Snap", "Cancel")
							warn("Time is less than 3")
							clapsound:Play()
							wait(1)
							-- Unfreeze

							warn("Play Mad Animation")

							-- Turn animations back on
							if animate then
								animate.Enabled = true
							end
						end


						warn("Send event to client to listen for snap")
					elseif arg1 == "Audible" then
						if db1 then warn("Cooldown") return end
						if arg2 == "Clap" then
							warn("Clap")
							Clap:Play()
							clapsound:Play()
							db1 = true
							task.spawn(function()
								wait(2)
								db1 = false
							end)
						elseif arg2 == "FakeHike"  then
							warn("FakeHike")
							Hike:Play()
							clapsound:Play()
							db1 = true
							task.spawn(function()
								wait(2)
								db1 = false
							end)
						end

					end

				end
			end)

		end
	end
	QbSpot.Touched:Connect(function(hit)
		if qbChosen then return end
		local character = hit.Parent
		local player = game.Players:GetPlayerFromCharacter(character)

		if player then
			print("Player touched")
			if game.ReplicatedStorage.GameValues.HomePossession.Value and player.Team:HasTag("Home") then
				warn("Is on team")
				warn(VotingSystem.QBs)
				if #VotingSystem.QBs == 0 then
					warn("Can QB")
					qbChosen = true
					MakeQB(player)
				else
					if table.find(VotingSystem.QBs, player.UserId) then
						warn("Can QB")
						qbChosen = true
						MakeQB(player)
					end
				end

			elseif not game.ReplicatedStorage.GameValues.HomePossession.Value and player.Team:HasTag("Away") then
				warn("Is on team")
				warn(VotingSystem.QBs)
				if #VotingSystem.QBs == 0 then
					warn("Can QB")
					qbChosen = true
					MakeQB(player)
				else
					if table.find(VotingSystem.QBs, player.UserId) then
						warn("Can QB")
						qbChosen = true
						MakeQB(player)
					end
				end

			end
		end
	end)
	game.Debris:AddItem(QbSpot, 24)
	if game.ReplicatedStorage.GameValues.HomePossession.Value then
		QbSpot.CFrame = pos * CFrame.new(0, .5, -18)
		QbSpot.CFrame = QbSpot.CFrame * CFrame.Angles(0, math.rad(90), math.rad(90))
		workspace.Chains.LOS.Line.CFrame = pos

		if workspace.Chains.LOS.Line.Position.Z > workspace.Chains.FD.Line.Position.Z then
			warn("FirstDown")
			RefSystem.MatchState.Down = 1
			game.ReplicatedStorage.GameValues.Down.Value = 1
			local newPos = pos * CFrame.new(0, 0, 36.565704345703125)

			if newPos.Position.Z > workspace.Chains.Yardlines.GoalOne.Position.Z then
				warn("D and goal")
				workspace.Chains.FD.Line.CFrame =
					workspace.Chains.Yardlines.GoalOne.CFrame

				workspace.Chains.FD.Two.One.ANCHOR.CFrame =
					CFrame.new(
						workspace.Chains.FD.Two.One.ANCHOR.Position.X,
						workspace.Chains.FD.Two.One.ANCHOR.Position.Y,
						workspace.Chains.LOS.Line.Position.Z
					)

				workspace.Chains.FD.Two.Two.ANCHOR.CFrame =
					CFrame.new(
						workspace.Chains.FD.Two.Two.ANCHOR.Position.X,
						workspace.Chains.FD.Two.Two.ANCHOR.Position.Y,
						workspace.Chains.LOS.Line.Position.Z
					)

			else
		
				workspace.Chains.FD.Line.CFrame = newPos

				workspace.Chains.FD.Two.One.ANCHOR.CFrame =
					CFrame.new(
						workspace.Chains.FD.Two.One.ANCHOR.Position.X,
						workspace.Chains.FD.Two.One.ANCHOR.Position.Y,
						workspace.Chains.LOS.Line.Position.Z
					)

				workspace.Chains.FD.Two.Two.ANCHOR.CFrame =
					CFrame.new(
						workspace.Chains.FD.Two.Two.ANCHOR.Position.X,
						workspace.Chains.FD.Two.Two.ANCHOR.Position.Y,
						workspace.Chains.LOS.Line.Position.Z
					)
			end
		else
			warn("HAHAWDAWDAWDWAD")
		end

	else
		QbSpot.CFrame = pos * CFrame.new(0, .5, 18)
		QbSpot.CFrame = QbSpot.CFrame * CFrame.Angles(0, math.rad(90), math.rad(90))
		-- SET LOS FIRST
		workspace.Chains.LOS.Line.CFrame = pos

		if workspace.Chains.LOS.Line.Position.Z < workspace.Chains.FD.Line.Position.Z then
			warn("FirstDown")
			
			local newPos = pos * CFrame.new(0, 0, -36.565704345703125)

			if newPos.Position.Z < workspace.Chains.Yardlines.GoalTwo.Position.Z then
				warn("D and Goal")
				workspace.Chains.FD.Line.CFrame =
					workspace.Chains.Yardlines.GoalTwo.CFrame

				workspace.Chains.FD.Two.One.ANCHOR.CFrame =
					CFrame.new(
						workspace.Chains.FD.Two.One.ANCHOR.Position.X,
						workspace.Chains.FD.Two.One.ANCHOR.Position.Y,
						workspace.Chains.LOS.Line.Position.Z
					)

				workspace.Chains.FD.Two.Two.ANCHOR.CFrame =
					CFrame.new(
						workspace.Chains.FD.Two.Two.ANCHOR.Position.X,
						workspace.Chains.FD.Two.Two.ANCHOR.Position.Y,
						workspace.Chains.LOS.Line.Position.Z
					)

			else
				warn("Another Down")
				workspace.Chains.FD.Line.CFrame = newPos

				workspace.Chains.FD.Two.One.ANCHOR.CFrame =
					CFrame.new(
						workspace.Chains.FD.Two.One.ANCHOR.Position.X,
						workspace.Chains.FD.Two.One.ANCHOR.Position.Y,
						workspace.Chains.LOS.Line.Position.Z
					)

				workspace.Chains.FD.Two.Two.ANCHOR.CFrame =
					CFrame.new(
						workspace.Chains.FD.Two.Two.ANCHOR.Position.X,
						workspace.Chains.FD.Two.Two.ANCHOR.Position.Y,
						workspace.Chains.LOS.Line.Position.Z
					)
			end
		end
	end

	-- SPAWN PLAYERS AROUND BALL
	if game.ReplicatedStorage.GameValues.HomePossession.Value then
		warn("Possesion Home")
		local HomeSpawnP = Instance.new("Part", workspace)
		HomeSpawnP.Name = "HomeSpawn"
		HomeSpawnP.Anchored = true
		HomeSpawnP.CanCollide = false
		HomeSpawnP.Transparency = 0
		HomeSpawnP.Color = Color3.new(1, 0, 0)
		HomeSpawnP.Size = Vector3.new(1,1,1)
		HomeSpawnP.CFrame =
			pos * CFrame.new(
				35.14127731323242,
				6.9556061625480652,
				-27.76360321044922

			)

		local AwaySpawnP = Instance.new("Part", workspace)
		AwaySpawnP.Name = "AwaySpawn"
		AwaySpawnP.Anchored = true
		AwaySpawnP.CanCollide = false
		AwaySpawnP.Transparency = 0
		AwaySpawnP.Color = Color3.new(0, 0, 1)
		AwaySpawnP.Size = Vector3.new(1,1,1)
		AwaySpawnP.CFrame =
			pos * CFrame.new(
				0.14127731323242,
				6.9556061625480652,
				27.76360321044922
			)

		-- ACTUAL TEAM OBJECTS
		SpawnCirclePlayers(HomeSpawnP, 10, HTeam)
		SpawnCirclePlayers(AwaySpawnP, 10, ATeam)

		game.Debris:AddItem(HomeSpawnP, 2)
		game.Debris:AddItem(AwaySpawnP, 2)

	elseif not game.ReplicatedStorage.GameValues.HomePossession.Value then
		warn("Possesion Away")
		local HomeSpawnP = Instance.new("Part", workspace)
		HomeSpawnP.Name = "HomeSpawn"
		HomeSpawnP.Anchored = true
		HomeSpawnP.CanCollide = false
		HomeSpawnP.Transparency = 0
		HomeSpawnP.Color = Color3.new(1, 0, 0)
		HomeSpawnP.Size = Vector3.new(1,1,1)
		HomeSpawnP.CFrame =
			pos * CFrame.new(
				0.14127731323242,
				6.9556061625480652,
				-27.76360321044922
			)

		local AwaySpawnP = Instance.new("Part", workspace)
		AwaySpawnP.Name = "AwaySpawn"
		AwaySpawnP.Anchored = true
		AwaySpawnP.CanCollide = false
		AwaySpawnP.Transparency = 0
		AwaySpawnP.Color = Color3.new(0, 0, 1)
		AwaySpawnP.Size = Vector3.new(1,1,1)
		AwaySpawnP.CFrame =
			pos * CFrame.new(
				35.14127731323242,
				6.9556061625480652,
				27.76360321044922
			)

		-- ACTUAL TEAM OBJECTS
		SpawnCirclePlayers(HomeSpawnP, 10, HTeam)
		SpawnCirclePlayers(AwaySpawnP, 10, ATeam)

		game.Debris:AddItem(HomeSpawnP, 2)
		game.Debris:AddItem(AwaySpawnP, 2)
	end

end

local PassBroken = false

function RefSystem.NewPlay()
	if NewPlayDebounce then
		return
	end
	PassBroken = false
	game.ReplicatedStorage.GameValues.PlayLive.Value = false
	warn("newplay kills playlive")
	game.ReplicatedStorage.GameValues.QBPastLOS.Value = false
	game.ReplicatedStorage.GameValues.Thrown.Value = false
	CatchLine = nil
	if 	game.ReplicatedStorage.GameValues.QB.Value ~= "" then
		warn("QB is not empty")
		local player = game.Players:GetPlayerByUserId(game.ReplicatedStorage.GameValues.QB.Value)
		local character = player.Character
		local hrp = character:FindFirstChild("HumanoidRootPart")
		local humanoid = character:FindFirstChild("Humanoid")
		ReplicatedStorage.Events.RemoteEvent:FireClient(player, "Snap", "End")
		if speedHolder[player.UserId] then
			
			humanoid.WalkSpeed = speedHolder[player.UserId]
			speedHolder[player.UserId] = nil
		end
		hrp.Anchored = false
		
		humanoid.AutoRotate = true
		
		
		workspace.Chains.LOS.Border.CanCollide = false
	end
	RefSystem.MatchState.QuarterBack = ""
	game.ReplicatedStorage.GameValues.QB.Value = ""
	NewPlayDebounce = true

	warn("NewPlay Fired")
	RefSystem.ClearBalls()

	for i,v in pairs(game.Workspace:GetChildren()) do
		if v.Name == "Football" then
			v:Destroy()
		end
	end
	RefSystem.StartPlay()

	if game.ReplicatedStorage.GameValues.HomePossession.Value then
		warn("Home Possession")

	else
		warn("Away Possession")
	end

	NewPlayDebounce = false
end

function RefSystem.StartPlay()
	local pos = RefSystem.MatchState.LOS
	warn("Start Play")

	RefSystem.BallPlacement(pos)
	if PlayClockRun then
		task.cancel(PlayClockRun)
		PlayClockRun = nil
	end

	WhistleBlown = true
	RefSystem.MatchState.Hiked = false

	PlayClockRun = task.spawn(function()
		RefSystem.MatchState.PlayClock = 24
		game.ReplicatedStorage.GameValues.PlayClock.Value = RefSystem.MatchState.PlayClock

		while WhistleBlown == true and not RefSystem.MatchState.Hiked do
			task.wait(1)

			if RefSystem.MatchState.PlayClock >= 2 then
				RefSystem.MatchState.PlayClock -= 1
				game.ReplicatedStorage.GameValues.PlayClock.Value = RefSystem.MatchState.PlayClock
			else
				RefSystem.MatchState.PlayClock = 0
				game.ReplicatedStorage.GameValues.PlayClock.Value = RefSystem.MatchState.PlayClock
				warn("Delay of game")
				RefSystem.Flag("Delay Of Game")

				WhistleBlown = false

				-- This thread is about to call NewPlay,
				-- so don't let StartPlay try to cancel itself
				PlayClockRun = nil

				task.wait(3)
				RefSystem.NewPlay()
				return
			end


		end

		-- Clean up if the loop stopped normally
		if PlayClockRun == coroutine.running() then
			PlayClockRun = nil
		end
	end)
end
function RefSystem.NewQuarter()
	warn("New Quarter")
	local quarter = RefSystem.MatchState.Quarter
	if quarter == 4 then RefSystem.EndGame() return	end
	-- Save current quarter's scores
	RefSystem.MatchState.HomeBoxScore["Q" .. quarter] =
		RefSystem.MatchState.HomeScore
	- (RefSystem.MatchState.HomeBoxScore["Q" .. (quarter - 1)] or 0)

	RefSystem.MatchState.AwayBoxScore["Q" .. quarter] =
		RefSystem.MatchState.AwayScore
	- (RefSystem.MatchState.AwayBoxScore["Q" .. (quarter - 1)] or 0)

	-- Move to next quarter
	RefSystem.MatchState.Quarter += 1
	RefSystem.MatchState.Time = 90
	game.ReplicatedStorage.GameValues.Quarter.Value = RefSystem.MatchState.Quarter
end

function RefSystem.StopClock()
	warn("Stop Clock")
	ClockRunning = false
end

function RefSystem.Timeout()
	warn("Timeout")
	ClockRunning = false
end

function RefSystem.SubPlayer()

end

function RefSystem.StartGame()

end

function RefSystem.RunClock()
	warn("Run Clock")

	if ClockRunning then
		return
	end

	ClockRunning = true

	task.spawn(function()
		while ClockRunning do	
			task.wait(1)
			warn(3)
			if RefSystem.MatchState.Time >= 1 then
				RefSystem.MatchState.Time -= 1
				game.ReplicatedStorage.GameValues.ClockTime.Value = RefSystem.MatchState.Time
			else
				warn("Out")

				RefSystem.StopClock()
				RefSystem.NewQuarter()

				if RefSystem.MatchState.Quarter <= 4 then
					task.wait(3)
					RefSystem.RunClock()
				end

				return
			end

			local number = RefSystem.MatchState.Time
			local minutes = math.floor(number / 60)
			local seconds = number % 60
			local timea = string.format("%02d:%02d", minutes, seconds)

			print("Q" .. RefSystem.MatchState.Quarter .. " | " .. timea)
		end
	end)
end



function RefSystem.StopPlay(arg1, arg2, arg3, arg4, arg5)
	warn("Test1")
	warn(arg1)
	warn(arg2)
	warn("Tried to newplay")
	if not game.ReplicatedStorage.GameValues.PlayLive.Value and game.ReplicatedStorage.GameStatus.Value == "Game" then return end
	workspace.Sounds.Whistle:Play()
	game.ReplicatedStorage.GameValues.PlayLive.Value = false
	warn('Kill playlive for stopplay')
	if StopPlayDebounce then
		warn("StopPlay already active")
		return
	end
	warn(arg2)
	if arg3 then
		warn(arg3.Parent)
		if arg3.Parent == workspace then
			arg3 = Players:GetPlayerFromCharacter(arg3)
		end
		warn("Carrier " .. arg3.Name)
		local char = arg3.Character
		
		if arg3.Team:HasTag("Home") and char.HumanoidRootPart.Position.Z > workspace.Chains.Yardlines.GoalOne.Position.Z then 
			warn("Safety")
		end
		if CatchLine then
			warn("Passingplay")
			if workspace.Chains.LOS.Line.Position.Z > workspace.Chains.FD.Line.Position.Z then
				local yac = math.floor(((CatchLine - arg2.Position.Z)/3.65)+.5)
				local yards = math.floor(((workspace.Chains.LOS.Line.Position.Z - arg2.Position.Z)/3.65)+.5)
				warn(arg3.Name .. " YAC is " .. yac )
				RefSystem.PlayerStats[arg3.UserId].Offense.Receiving.YAC += yac
				RefSystem.PlayerStats[arg3.UserId].Offense.Receiving.Yards += yards
				RefSystem.PlayerStats[arg3.UserId].Offense.Passing.Yards += yards
			elseif workspace.Chains.LOS.Line.Position.Z < workspace.Chains.FD.Line.Position.Z then
				local yac = math.floor(((arg2.Position.Z - CatchLine)/3.65)+.5)
				local yards = math.floor((( arg2.Position.Z - workspace.Chains.LOS.Line.Position.Z)/3.65)+.5)
				warn(arg3.Name .. " YAC is " .. yac )
				RefSystem.PlayerStats[arg3.UserId].Offense.Receiving.YAC += yac
				RefSystem.PlayerStats[arg3.UserId].Offense.Receiving.Yards += yards
				RefSystem.PlayerStats[arg3.UserId].Offense.Passing.Yards += yards
			end
		else
			warn("Rush")		
			if workspace.Chains.LOS.Line.Position.Z > workspace.Chains.FD.Line.Position.Z then
				warn(arg2.Position.Z)
				local yac = math.floor(((  workspace.Chains.LOS.Line.Position.Z - arg2.Position.Z)/3.65)+.5)
				warn(arg3.Name .. " YARDS r " .. yac )
				RefSystem.PlayerStats[arg3.UserId].Offense.Rushing.Yards += yac
				RefSystem.PlayerStats[arg3.UserId].Offense.Rushing.Attempts += 1
			elseif workspace.Chains.LOS.Line.Position.Z < workspace.Chains.FD.Line.Position.Z then
				warn(arg2.Position.Z)
				local yac = math.floor((( arg2.Position.Z - workspace.Chains.LOS.Line.Position.Z )/3.65)+.5)
				warn(arg3.Name .. " YARDS r " .. yac )
				RefSystem.PlayerStats[arg3.UserId].Offense.Rushing.Yards += yac
				RefSystem.PlayerStats[arg3.UserId].Offense.Rushing.Attempts += 1
			end
			RefSystem.PlayerStats[arg3.UserId].Offense.Rushing.Attempts += 1
		end

		warn("Tackle Pos " .. tostring(arg2.Position.Z))
		warn(arg2) -- Tackle Line
		warn(arg3) -- Carrier
		if arg4 then
			warn("Tackled")
			local tackler = arg4 
			if tackler.Parent == game.Workspace then
				tackler = game.Players:GetPlayerFromCharacter(tackler)
			end
			if game.ReplicatedStorage.GameValues.HomePossession.Value then

				if arg2.Position.Z <= workspace.Chains.LOS.Line.Position.Z then
					warn("Carrier id is " .. arg3.UserId)
					warn("QB Id is " .. game.ReplicatedStorage.GameValues.QB.Value)
					warn(typeof(arg3.UserId))
					warn(typeof(game.ReplicatedStorage.GameValues.QB.Value))
					if tostring(arg3.UserId) == game.ReplicatedStorage.GameValues.QB.Value then
						warn("Sack")
						RefSystem.PlayerStats[arg3.UserId].Offense.Passing.Sacks += 1
						RefSystem.PlayerStats[tackler.UserId].Defense.Sacks += 1
						RefSystem.PlayerStats[tackler.UserId].Defense.TacklesForLoss += 1


					else 
						RefSystem.PlayerStats[tackler.UserId].Defense.TacklesForLoss += 1

						warn("Normal Tackle for loss")
						-- negative gain
					end

				else

					warn("Normal Tackle")
				end
				RefSystem.PlayerStats[tackler.UserId].Defense.Tackles += 1

			else
				if arg2.Position.Z >= workspace.Chains.LOS.Line.Position.Z then
					warn("Carrier id is " .. arg3.UserId)
					warn("QB Id is " .. game.ReplicatedStorage.GameValues.QB.Value)
					warn(typeof(arg3.UserId))
					warn(typeof(game.ReplicatedStorage.GameValues.QB.Value))
					if tostring(arg3.UserId) == game.ReplicatedStorage.GameValues.QB.Value then
						warn("Sack")
						RefSystem.PlayerStats[arg3.UserId].Offense.Passing.Sacks += 1
						RefSystem.PlayerStats[tackler.UserId].Defense.Sacks += 1
						RefSystem.PlayerStats[tackler.UserId].Defense.TacklesForLoss += 1


					else 
						RefSystem.PlayerStats[tackler.UserId].Defense.TacklesForLoss += 1

						warn("Normal Tackle for loss")
						-- negative gain
					end

				else

					warn("Normal Tackle")
				end
				RefSystem.PlayerStats[tackler.UserId].Defense.Tackles += 1

			end
		end
		warn(arg4) -- Tackler
		-- Want to get tackle line pos, if its behind los depending on the possesion then give tackle of loss, or if its behind the goal line give a safety and tackle for loss


		
			RefSystem.ChangeDown()
		

	end



	RefSystem.MatchState.LOS = arg2
	StopPlayDebounce = true

	if PlayClockRun then
		task.cancel(PlayClockRun)
		PlayClockRun = nil
	end

	warn("Stopped Clock")

	if arg1 == "Timeout" then

	elseif arg1 == "StopClock" then
		RefSystem.StopClock()



	elseif arg1 == "RunClock" then


	end
	if Intercepted then
		if game.ReplicatedStorage.GameValues.HomePossession.Value then
			game.ReplicatedStorage.GameValues.HomePossession.Value = false
		else
			game.ReplicatedStorage.GameValues.HomePossession.Value = true
		end
		Intercepted = false
	end
	Events.RemoteEvent:FireAllClients("PlayerStats", RefSystem.PlayerStats)
	wait(2)
	RefSystem.NewPlay()
	StopPlayDebounce = false
end
function RefSystem.EndGame()
	warn("Game Ended")
end
function RefSystem.ChangeTeam()

end
function RefSystem.MoveMarkers()

end

local function AnimateCircle(circle)
	local tweenInfo = TweenInfo.new(
		0.5,
		Enum.EasingStyle.Exponential,
		Enum.EasingDirection.InOut,
		0,
		false,
		0
	)
	local tween = game:GetService("TweenService"):Create(circle, tweenInfo, {Size = UDim2.new(0, 0, 0, 0)})
	tween:Play()
	task.wait(.5)
	circle.Enabled = false
end
function RefSystem.CompletePass(passer, catcher)
	warn(passer)
	warn(catcher.Parent)
	warn(typeof(passer))
	warn(passer.Parent)
	if passer.Parent ~= game.Players then
		passer = game.Players:GetPlayerFromCharacter(passer)
	end
	if catcher.Parent ~= game.Players then
		catcher = game.Players:GetPlayerFromCharacter(catcher)
	end
	
	for i, v in pairs(catcher.Character:FindFirstChild("Football").Handle.Main:GetChildren()) do
		v.Enabled = false
	end
	AnimateCircle(catcher.Character:FindFirstChild("Football").Handle.Circle)
	
	task.wait(1)
	
	
	if catcher.Character:FindFirstChild("Football") then
		catcher.Character:FindFirstChild("Football").Handle.Configuration.Secure.Value = true
		warn("Secured")
		if passer.Team == catcher.Team then
			RefSystem.PlayerStats[passer.UserId].Offense.Passing.Attempts += 1
			RefSystem.PlayerStats[passer.UserId].Offense.Passing.Completions += 1
			RefSystem.PlayerStats[catcher.UserId].Offense.Receiving.Targets += 1
			RefSystem.PlayerStats[catcher.UserId].Offense.Receiving.Receptions += 1
			warn(catcher.Character.Torso.Position.Z)
		else
			RefSystem.PlayerStats[passer.UserId].Offense.Passing.Attempts += 1
			RefSystem.PlayerStats[passer.UserId].Offense.Passing.Interceptions += 1
			RefSystem.PlayerStats[catcher.UserId].Defense.Targets += 1
			RefSystem.PlayerStats[catcher.UserId].Defense.Interceptions += 1
			warn(catcher.Character.Torso.Position.Z)
			if not Intercepted then
				Intercepted = true
			end
		end
	else
		warn("Pass Broken up, logic fixed")
	end
	CatchLine = catcher.Character.Torso.Position.Z

	local yo = RefSystem.GetTargets(catcher)
	warn(yo)
	--?/ Get distance from where they caught the pass, get dist from LOS and Catch, then sub from yards to get YAC
	warn("CompletePass")
end

function RefSystem.ChangeDown(typeofplay)
	warn("ChangeDown")

	if RefSystem.MatchState.Time < 60 then
		warn("Ask captain to go for it, FG")

		if RefSystem.MatchState.Down < 4 then
			RefSystem.MatchState.Down += 1
		else
			warn("Turnover")
		end
	else
		if RefSystem.MatchState.Down < 3 then
			RefSystem.MatchState.Down += 1
		elseif RefSystem.MatchState.Down == 3 then
			RefSystem.MatchState.Down += 1
			warn("Check LOS, ask captain to go for it, FG, punt")
		elseif RefSystem.MatchState.Down == 4 then
			warn("Turnover")
			RefSystem.SwitchPoss()
			RefSystem.MatchState.Down = 1


		end
	end

	warn("Down " .. RefSystem.MatchState.Down)
	game.ReplicatedStorage.GameValues.Down.Value = RefSystem.MatchState.Down
end
function RefSystem.IncompletePass(passer)
	local passer = game.Players:GetPlayerFromCharacter(passer)
	
	RefSystem.PlayerStats[passer.UserId].Offense.Passing.Attempts += 1
	warn(passer.Name .. " Threw a incompletion")
	RefSystem.StopClock()
	local hey = RefSystem.GetTargetsInc()
	warn("IncompletionTarget")
	print(hey)
	for i, v in pairs(workspace:GetDescendants()) do
		if v.Name == "Football" then
			v.Configuration.Catchable.Value = false
		end
	end
	task.spawn(function()
		game.ReplicatedStorage.GameValues.PlayLive.Value = true 
		warn("Incomplete Pass Make Live true")
		RefSystem.ChangeDown()

		RefSystem.StopPlay("StopClock", line.CFrame)
		
		
	end)
	

end

function RefSystem.PassBreakUp(passer : string, defender : string)
	warn("Pass Breakup")
	local PassBroken = true
end

function RefSystem.Swat()
	
end



function RefSystem.Safety(passer : string, defender : string)

	
	warn("Killplaylive for kickoff")
	warn("Wait a bit and play replay, then start kickoff")
	RefSystem.StopClock()
	wait(5)
	game.ReplicatedStorage.GameValues.PlayLive.Value = false
	RefSystem.ClearBalls()
	if not game.ReplicatedStorage.GameValues.HomePossession.Value then
		warn("Give Home Team 2 points")
		game.ReplicatedStorage.GameValues.HomeScore.Value += 2
		game.ReplicatedStorage.GameValues.HomePossession.Value = false
		KickOffReq:KickOffPlaceAway()
	else
		game.ReplicatedStorage.GameValues.HomePossession.Value = true
		game.ReplicatedStorage.GameValues.AwayScore.Value += 2
		KickOffReq:KickOffPlaceHome()
	end

end
function RefSystem.ClearBalls()
	warn("Cleared")
	for i, v in pairs(game.Players:GetPlayers()) do
		if v.Character then
			local humanoid = v.Character:FindFirstChildOfClass("Humanoid")
			local football = v.Character:FindFirstChild("Football")

			if humanoid and football then
				humanoid:UnequipTools()
				v.Character.Hitbox.CharacterValues.Tucking.Value = false

				--football.Handle.RemoteEvent:FireServer({'Tuck'})
				football:Destroy()
			end
		end
	end
	for i, v in pairs(workspace:GetChildren()) do
		if v.Name == "Football" then
			v:Destroy()
		end
	end
end
function RefSystem.SwitchPoss()
	if game.ReplicatedStorage.GameValues.HomePossession.Value then
		game.ReplicatedStorage.GameValues.HomePossession.Value = false
	else
		game.ReplicatedStorage.GameValues.HomePossession.Value = true
	end
end

function RefSystem.Touchdown(player, Distance)
	local Thrown = game.ReplicatedStorage.GameValues.Thrown.Value
	local Player = {
		User = player.Name,
		UserId = player.UserId,
	}

	local play = {
		Play = "",
		Distance = Distance,
	}
	local plrteam = player.Team:GetTags()
	game.ReplicatedStorage.GameValues.PlayLive.Value = false
	warn("Kill play after touchdown")
	game.ReplicatedStorage.GameValues.QB.Value = ""
	if plrteam[1] == "Home" and not game.ReplicatedStorage.GameValues.HomePossession.Value or plrteam[1] == "Away" and game.ReplicatedStorage.GameValues.HomePossession.Value then
		warn("Intercepted")
		play.Play = "Pick6"
		RefSystem.PlayerStats[player.UserId].Defense.Touchdowns += 1
		
	else
		if Thrown then
			warn(Thrown)
			play.Play = "Pass"
			local yards
			local yac
			if plrteam[1] == "Home" then
				yac = math.floor(((workspace.Chains.Yardlines.GoalOne.Position.Z - CatchLine )/3.65)+.5)
				yards = math.floor(((workspace.Chains.Yardlines.GoalOne.Position.Z - workspace.Chains.LOS.Line.Position.Z)/3.65)+.5)
			elseif plrteam[1] == "Away" then
				yac = math.floor(((CatchLine-workspace.Chains.Yardlines.GoalTwo.Position.Z )/3.65)+.5)
				yards = math.floor((( workspace.Chains.LOS.Line.Position.Z- workspace.Chains.Yardlines.GoalTwo.Position.Z)/3.65)+.5)
			end
			warn("Yards are " .. yards)
			RefSystem.PlayerStats[player.UserId].Offense.Receiving.Touchdowns += 1
			RefSystem.PlayerStats[player.UserId].Offense.Receiving.Yards += yards
			RefSystem.PlayerStats[RefSystem.MatchState.QuarterBack].Offense.Passing.Touchdowns += 1
			RefSystem.PlayerStats[RefSystem.MatchState.QuarterBack].Offense.Passing.Yards += yards
			warn("Passer was " .. RefSystem.MatchState.QuarterBack)
			warn("Yac " .. yac)
			RefSystem.PlayerStats[player.UserId].Offense.Receiving.YAC += yac
		elseif not Thrown then
			play.Play = "Run"
			local yards
			if plrteam[1] == "Home" then
				yards = math.floor(((workspace.Chains.Yardlines.GoalOne.Position.Z - workspace.Chains.LOS.Line.Position.Z)/3.65)+.5)
			elseif plrteam[1] == "Away" then
				yards = math.floor((( workspace.Chains.LOS.Line.Position.Z - workspace.Chains.Yardlines.GoalTwo.Position.Z)/3.65)+.5)
			end
			warn("Yards are " .. yards)
			RefSystem.PlayerStats[player.UserId].Offense.Rushing.Touchdowns += 1
			RefSystem.PlayerStats[player.UserId].Offense.Rushing.Yards += yards
			RefSystem.PlayerStats[player.UserId].Offense.Rushing.Attempts += 1
		end
	end
	
	warn(plrteam[1])
	Events.RemoteEvent:FireAllClients("PlayerStats", RefSystem.PlayerStats)
	ReplicatedStorage.Events.RemoteEvent:FireAllClients("Touchdown", Player, play)
	wait(8)
	RefSystem.ClearBalls()	
	game.ReplicatedStorage.GameValues[tostring(plrteam[1]) .. "Score"].Value += 6
	if plrteam[1] == "Away" then

		
		game.ReplicatedStorage.GameValues.HomePossession.Value = false
		KickOffReq:KickOffPlaceAway()

	elseif plrteam[1] == "Home" then
		game.ReplicatedStorage.GameValues.HomePossession.Value = true
		

		KickOffReq:KickOffPlaceHome()
	end
	

end

function RefSystem.FieldGoal(team)
	game.ReplicatedStorage.GameValues.PlayLive.Value = false
end

function RefSystem.Punt(team)

end

function RefSystem.Interception(passer, catcher)
	warn("Intercepted")
	warn(passer)
	warn(catcher.Parent)
	warn(typeof(passer))
	warn(passer.Parent)

	local catcher = game.Players:GetPlayerFromCharacter(catcher)
	RefSystem.PlayerStats[passer.UserId].Offense.Passing.Attempts += 1
	RefSystem.PlayerStats[passer.UserId].Offense.Passing.Interceptions += 1
	RefSystem.PlayerStats[catcher.UserId].Defense.Targets += 1
	RefSystem.PlayerStats[catcher.UserId].Defense.Interceptions += 1
	warn(catcher.Character.Torso.Position.Z)
	CatchLine = catcher.Character.Torso.Position.Z
	if not Intercepted then
		Intercepted = true
	end

	local yo = RefSystem.GetTargets(catcher, "Int")
	warn(yo)
	--?/ Get distance from where they caught the pass, get dist from LOS and Catch, then sub from yards to get YAC
	warn("CompletePass")
end

function RefSystem.FumbleRec(char)
	warn("Fumble Rec")
	local plr = game.Players:GetPlayerFromCharacter(char)
	if plr.Team:HasTag("Home") then
		if game.ReplicatedStorage.GameValues.HomePossession.Value then
			if Intercepted then
				Intercepted = false
			end
		end
		elseif plr.Team:HasTag("Away") then
		if not game.ReplicatedStorage.GameValues.HomePossession.Value then
			if Intercepted then
				Intercepted = false
			end
		end
	end
end

task.spawn(function()
	wait(3)
	--RefSystem.RunClock()
end)
task.spawn(function()
	wait(3)
	--RefSystem.StartPlay()
end)

game.ReplicatedStorage.GameValues.Down:GetPropertyChangedSignal("Value"):Connect(function()
	workspace.Chains.LOS.One.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	workspace.Chains.LOS.One.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	workspace.Chains.LOS.Two.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	workspace.Chains.LOS.Two.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	warn("Update Chains")
end)

task.spawn(function()
	while true do
		if game.ReplicatedStorage.GameStatus.Value == "Game" then

			if game.ReplicatedStorage.GameValues.QB.Value ~= "" then 
				local plr = game.Players:GetPlayerByUserId(game.ReplicatedStorage.GameValues.QB.Value)
				local char = plr.Character
				if plr.Team:HasTag("Home") and game.ReplicatedStorage.GameValues.HomePossession.Value then
					if char.HumanoidRootPart.Position.Z >= workspace.Chains.LOS.Line.Position.Z then
						game.ReplicatedStorage.GameValues.QBPastLOS.Value = true
						if not game.ReplicatedStorage.GameValues.QBPastLOS.Value then
							game.ReplicatedStorage.GameValues.QBPastLOS.Value = true
						end
					end
				elseif plr.Team:HasTag("Away") and not game.ReplicatedStorage.GameValues.HomePossession.Value then
					if char.HumanoidRootPart.Position.Z <= workspace.Chains.LOS.Line.Position.Z then
						if not game.ReplicatedStorage.GameValues.QBPastLOS.Value then
							game.ReplicatedStorage.GameValues.QBPastLOS.Value = true
						end
					end
				end
			end
		end
		wait()
	end
	
end)


for i,v in pairs(workspace.Field["Field Grass"]:GetChildren()) do
	v.Touched:Connect(function(hit)
		if hit.Parent:FindFirstChild("Humanoid") and hit.Parent:FindFirstChild("Football") 
			and hit.Parent.Hitbox.CharacterValues.Diving.Value
		then
			if game.ReplicatedStorage.GameValues.PlayLive.Value then
				local ball = hit.Parent:FindFirstChild("Football").Handle
				line.CFrame = CFrame.new(line.Position.X, line.Position.Y, ball.Position.Z)
				warn(hit.Parent.Name)
				warn("Down play")
				RefSystem.StopPlay("RunClock", line.CFrame, hit.Parent)
			end	
		end
	end)
	
end







return RefSystem
