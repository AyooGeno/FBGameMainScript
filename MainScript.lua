local tackle = false
local fumble = false
local call = false
local togo = nil
local newPlay = false
local poss = 'H'
local lastMove = ""
local chains = 0

local function getDistance()
	local dist = 0
	if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
		dist = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z-game.Workspace.Chains.Yardlines.GoalTwo.Position.Z)/3.65)+.5)
	else
		dist = math.floor(((game.Workspace.Chains.Yardlines.GoalOne.Position.Z-game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+.5)
	end
	if dist <= 0 then dist = 1 elseif dist >= 100 then dist = 99 end
	return dist
end

local spotNum = 0
local lastPos = 0
local function spotBall(msg,spotPos)
	spotNum = spotNum + 1
	local cur = spotNum
	local ball = nil
	if msg == "Spot" then
		local canSpot = true
		for i, b in pairs(game.Players:GetPlayers()) do
			if b.Character then
				if b.Character:FindFirstChild("Football") ~= nil then
					if b.Character.Football:IsA("Tool") ~= nil then
						if b.Character.Football.Handle.Configuration.Snap.Value == true then
							canSpot = false
						end
					end
				end
			end
		end
		if canSpot then
			for _, v in pairs(game.Workspace:GetChildren()) do
				if v.Name == "Football" then
					v:Destroy()
				end
			end
			if cur == spotNum then
				ball = game.ServerStorage.Football.Handle:Clone()
				ball.Name = "Football"
				ball.Anchored = true
				ball.CanCollide = true
				ball.Configuration.Snap.Value = true
				if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
					ball.CFrame = CFrame.new(game.Workspace.Chains.Spot.Position.X,game.Workspace.Chains.Spot.Position.Y+.6,game.Workspace.Chains.LOS.Line.Position.Z+.65)*CFrame.Angles(math.rad(game.Workspace.Chains.Spot.RotationValue.Value.X),math.rad(game.Workspace.Chains.Spot.RotationValue.Value.Y),math.rad(game.Workspace.Chains.Spot.RotationValue.Value.Z))
					ball.Parent = game.Workspace
					lastPos = game.Workspace.Chains.Spot.Position.X
				elseif game.Workspace.Chains.LOS.Line.Position.Z < game.Workspace.Chains.FD.Line.Position.Z then
					ball.CFrame = CFrame.new(game.Workspace.Chains.Spot.Position.X,game.Workspace.Chains.Spot.Position.Y+.6,game.Workspace.Chains.LOS.Line.Position.Z-.65)*CFrame.Angles(math.rad(game.Workspace.Chains.Spot.RotationValue.Value.X),math.rad(game.Workspace.Chains.Spot.RotationValue.Value.Y),math.rad(game.Workspace.Chains.Spot.RotationValue.Value.Z))
					ball.Parent = game.Workspace
					lastPos = game.Workspace.Chains.Spot.Position.X
				else
					ball:Destroy()
				end
			end
		end
	elseif msg == "Update" then
		local canSpot = true
		for i, b in pairs(game.Players:GetPlayers()) do
			if b.Character then
				if b.Character:FindFirstChild("Football") ~= nil then
					if b.Character.Football:IsA("Tool") ~= nil then
						if b.Character.Football.Handle.Configuration.Snap.Value == true then
							canSpot = false
						end
					end
				end
			end
		end
		if canSpot then
			for _, v in pairs(game.Workspace:GetChildren()) do
				if v.Name == "Football" then
					v:Destroy()
				end
			end
			if cur == spotNum then
				ball = game.ServerStorage.Football.Handle:Clone()
				ball.Name = "Football"
				ball.Anchored = true
				ball.CanCollide = true
				ball.Configuration.Snap.Value = true
				local spot = game.Workspace.Chains.Spot
				local line = game.Workspace.Chains.LOS.Line
				if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
					if spotPos == "Last" then
						ball.CFrame = CFrame.new(lastPos,spot.Position.Y+.6,line.Position.Z+.7)
					elseif spotPos == "Tackle" then
						ball.CFrame = CFrame.new(game.Workspace.Chains.Spot.Position.X,game.Workspace.Chains.Spot.Position.Y+.6,line.Position.Z+.7)
						lastPos = game.Workspace.Chains.Spot.Position.X
					elseif spotPos == "Center" then
						ball.CFrame = CFrame.new(game.Workspace.Chains.Yardlines.Fifty.Position.X,game.Workspace.Chains.Spot.Position.Y+.6,line.Position.Z+.7)
						lastPos = game.Workspace.Chains.Yardlines.Fifty.Position.X
					elseif spotPos == "Right" then
						ball.CFrame = CFrame.new(game.Workspace.Chains.LeftHash.Position.X,game.Workspace.Chains.Spot.Position.Y+.6,line.Position.Z+.7)
						lastPos = game.Workspace.Chains.LeftHash.Position.X
					elseif spotPos == "Left" then
						ball.CFrame = CFrame.new(game.Workspace.Chains.RightHash.Position.X,game.Workspace.Chains.Spot.Position.Y+.6,line.Position.Z+.7)
						lastPos = game.Workspace.Chains.RightHash.Position.X
					end
					ball.Orientation = spot.RotationValue.Value
					ball.Parent = game.Workspace
				elseif line.Position.Z < game.Workspace.Chains.FD.Line.Position.Z then
					if spotPos == "Last" then
						ball.CFrame = CFrame.new(lastPos,spot.Position.Y+.6,line.Position.Z-.7)
					elseif spotPos == "Tackle" then
						ball.CFrame = CFrame.new(game.Workspace.Chains.Spot.Position.X,game.Workspace.Chains.Spot.Position.Y+.6,line.Position.Z-.7)
						lastPos = game.Workspace.Chains.Spot.Position.X
					elseif spotPos == "Center" then
						ball.CFrame = CFrame.new(game.Workspace.Chains.Yardlines.Fifty.Position.X,game.Workspace.Chains.Spot.Position.Y+.6,line.Position.Z-.7)
						lastPos = game.Workspace.Chains.Yardlines.Fifty.Position.X
					elseif spotPos == "Right" then
						ball.CFrame = CFrame.new(game.Workspace.Chains.RightHash.Position.X,game.Workspace.Chains.Spot.Position.Y+.6,line.Position.Z-.7)
						lastPos = game.Workspace.Chains.RightHash.Position.X
					elseif spotPos == "Left" then
						ball.CFrame = CFrame.new(game.Workspace.Chains.LeftHash.Position.X,game.Workspace.Chains.Spot.Position.Y+.6,line.Position.Z-.7)
						lastPos = game.Workspace.Chains.LeftHash.Position.X
					end
					ball.Orientation = spot.RotationValue.Value
					ball.Parent = game.Workspace
				else
					ball:Destroy()
				end
			end
		end
	end
end

game.ReplicatedStorage.Events.Referee.OnServerEvent:Connect(function(plr,msg,arg1,arg2,arg3,arg4)
	--msg = type of event
	if msg == "Call" and call == false then --specific plays/calls, not general updates like score change
		--arg1 = message displayed on scoreboard
		--arg2+ = extra identifier if arg1 not specific enough (ex. arg1 as "Touchdown!" does not specify what team to add points to)
		call = true
		if arg1 ~= "Touchdown!" and arg1 ~= "Field Goal" and arg1 ~= "Flag" then game.ReplicatedStorage.Events.Update:FireAllClients(msg,plr.Name..": "..arg1) end
		if arg2 == "TD Home" then
			if game.ReplicatedStorage.GameValues.Down.Value ~= "KICKOFF" and (game.ReplicatedStorage.GameValues.HomePossession.Value == true or poss == "H") and (game.ReplicatedStorage.GameValues.Turnover.Value == false or poss == "H") then
				game.ReplicatedStorage.Events.Update:FireAllClients(msg,plr.Name..": "..getDistance().." Yard Touchdown!")
			elseif game.ReplicatedStorage.GameValues.Down.Value == "KICKOFF" and (game.ReplicatedStorage.GameValues.HomePossession.Value == true or poss == "H") and (game.ReplicatedStorage.GameValues.Turnover.Value == false or poss == "H")  then
				game.ReplicatedStorage.Events.Update:FireAllClients(msg,plr.Name..": Kick Return Touchdown!")
			else
				game.ReplicatedStorage.Events.Update:FireAllClients(msg,plr.Name..": Defensive Touchdown!")
			end
			game.ReplicatedStorage.GameValues.HomeTD.Value = true
			newPlay = false
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.Workspace.Sounds.Whistle:Play()
			game.ReplicatedStorage.GameValues.HomeScore.Value = game.ReplicatedStorage.GameValues.HomeScore.Value + 6
			game.ReplicatedStorage.Events.Update:FireAllClients("TD Home")
			wait(.25)
			game.ReplicatedStorage.GameValues.HomePossession.Value = true
			game.ReplicatedStorage.GameValues.AwayPossession.Value = false
			wait(1)
			game.ReplicatedStorage.GameValues.Down.Value = "PAT"
			game.ReplicatedStorage.GameValues.HomeTD.Value = false
		elseif arg2 == "TD Away" then
			if game.ReplicatedStorage.GameValues.Down.Value ~= "KICKOFF" and (game.ReplicatedStorage.GameValues.AwayPossession.Value == true or poss == "A") and (game.ReplicatedStorage.GameValues.Turnover.Value == false or poss == "A") then
				game.ReplicatedStorage.Events.Update:FireAllClients(msg,plr.Name..": "..getDistance().." Yard Touchdown!")
			elseif game.ReplicatedStorage.GameValues.Down.Value == "KICKOFF" and (game.ReplicatedStorage.GameValues.AwayPossession.Value == true or poss == "A") and (game.ReplicatedStorage.GameValues.Turnover.Value == false or poss == "A") then
				game.ReplicatedStorage.Events.Update:FireAllClients(msg,plr.Name..": Kick Return Touchdown!")
			else
				game.ReplicatedStorage.Events.Update:FireAllClients(msg,plr.Name..": Defensive Touchdown!")
			end
			game.ReplicatedStorage.GameValues.AwayTD.Value = true
			newPlay = false
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.Workspace.Sounds.Whistle:Play()
			game.ReplicatedStorage.GameValues.AwayScore.Value = game.ReplicatedStorage.GameValues.AwayScore.Value + 6
			game.ReplicatedStorage.Events.Update:FireAllClients("TD Away")
			wait(.25)
			game.ReplicatedStorage.GameValues.AwayPossession.Value = true
			game.ReplicatedStorage.GameValues.HomePossession.Value = false
			wait(1)
			game.ReplicatedStorage.GameValues.Down.Value = "PAT"
			game.ReplicatedStorage.GameValues.AwayTD.Value = false
		elseif arg2 == "FG Home" then
			game.ReplicatedStorage.Events.Update:FireAllClients(msg,plr.Name..": "..game.ReplicatedStorage.GameValues.HomeInfo.TeamFullName.Value.." Field Goal")
			newPlay = false
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.Workspace.Sounds.Whistle:Play()
			game.ReplicatedStorage.GameValues.HomeScore.Value = game.ReplicatedStorage.GameValues.HomeScore.Value + 3
			wait(1)
			game.ReplicatedStorage.GameValues.Down.Value = "KICKOFF"
		elseif arg2 == "FG Away" then
			game.ReplicatedStorage.Events.Update:FireAllClients(msg,plr.Name..": "..game.ReplicatedStorage.GameValues.AwayInfo.TeamFullName.Value.." Field Goal")
			newPlay = false
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.Workspace.Sounds.Whistle:Play()
			game.ReplicatedStorage.GameValues.AwayScore.Value = game.ReplicatedStorage.GameValues.AwayScore.Value + 3
			wait(1)
			game.ReplicatedStorage.GameValues.Down.Value = "KICKOFF"
		elseif arg2 == "Safety Home" then
			newPlay = false
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.Workspace.Sounds.Whistle:Play()
			game.ReplicatedStorage.GameValues.HomeScore.Value = game.ReplicatedStorage.GameValues.HomeScore.Value + 2
			wait(1)
			game.ReplicatedStorage.GameValues.Down.Value = "KICKOFF"
		elseif arg2 == "Safety Away" then
			newPlay = false
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.Workspace.Sounds.Whistle:Play()
			game.ReplicatedStorage.GameValues.AwayScore.Value = game.ReplicatedStorage.GameValues.AwayScore.Value + 2
			wait(1)
			game.ReplicatedStorage.GameValues.Down.Value = "KICKOFF"
		elseif arg2 == "PAT Home" then
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.Workspace.Sounds.Whistle:Play()
			game.ReplicatedStorage.GameValues.HomeScore.Value = game.ReplicatedStorage.GameValues.HomeScore.Value + 1
			wait(1)
			game.ReplicatedStorage.GameValues.Down.Value = "KICKOFF"
		elseif arg2 == "PAT Away" then
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.Workspace.Sounds.Whistle:Play()
			game.ReplicatedStorage.GameValues.AwayScore.Value = game.ReplicatedStorage.GameValues.AwayScore.Value + 1
			wait(1)
			game.ReplicatedStorage.GameValues.Down.Value = "KICKOFF"
		elseif arg2 == '+1 Home' then
			game.ReplicatedStorage.GameValues.HomeScore.Value = game.ReplicatedStorage.GameValues.HomeScore.Value + 1
		elseif arg2 == '+1 Away' then
			game.ReplicatedStorage.GameValues.AwayScore.Value = game.ReplicatedStorage.GameValues.AwayScore.Value + 1
		elseif arg2 == '-1 Home' then
			game.ReplicatedStorage.GameValues.HomeScore.Value = game.ReplicatedStorage.GameValues.HomeScore.Value - 1
		elseif arg2 == '-1 Away' then
			game.ReplicatedStorage.GameValues.AwayScore.Value = game.ReplicatedStorage.GameValues.AwayScore.Value - 1
		elseif arg2 == "2 Point Conversion Home" then
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.Workspace.Sounds.Whistle:Play()
			game.ReplicatedStorage.GameValues.HomeScore.Value = game.ReplicatedStorage.GameValues.HomeScore.Value + 2
			wait(1)
			game.ReplicatedStorage.GameValues.Down.Value = "KICKOFF"
		elseif arg2 == "2 Point Conversion Away" then
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.Workspace.Sounds.Whistle:Play()
			game.ReplicatedStorage.GameValues.AwayScore.Value = game.ReplicatedStorage.GameValues.AwayScore.Value + 2
			wait(1)
			game.ReplicatedStorage.GameValues.Down.Value = "KICKOFF"
		elseif arg1 == "Incomplete pass" then
			--arg2 = goal to go true/false
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.Workspace.Sounds.Whistle:Play()
			print("Incomplete pass teleport back")
			wait(.1)
			if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
				togo = "GOAL"
			else
				if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
					if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
						togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
					else
						togo = "IN."
					end
				else
					if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
						togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
					else
						togo = "IN."
					end
				end
			end
			if string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "1st" then
				game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
			elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "2nd" then
				game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
			elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "3rd" then
				game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
			elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "4th" then
				game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
			end
			spotBall("Update","Last")
			wait(.5)
		elseif arg1 == "Blown" then
			game.ReplicatedStorage.GameValues.PlayClock.Value = 25
			newPlay = false
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			wait(.25)
			game.ServerScriptService.PlayClockTimer.Disabled = false
			if game.ReplicatedStorage.GameValues.PlayTimerFD.Value then
				game.ReplicatedStorage.GameValues.PlayTimerFD.Value = false
				game.ServerScriptService.Timer.Disabled = false
			end
			workspace.Sounds.PCTimer.Value = true
			if game.ReplicatedStorage.GameValues.Flag.Value == true or game.ReplicatedStorage.GameValues.Challenge.Value == true then
				print("Flag or Challenge is true.")
				wait(1)
				game.ReplicatedStorage.GameValues.Flag.Value = false

				game.Workspace.Sounds.Whistle:Play()
			end

			wait(1)
		elseif arg1 == "Flag" then
			if arg2 ~= nil then
				game.ReplicatedStorage.Events.Update:FireAllClients(msg,plr.Name..": "..arg2)
				print(12)
			else
				game.ReplicatedStorage.Events.Update:FireAllClients(msg,plr.Name..": Flag on the play")
				
			end
			game.ReplicatedStorage.GameValues.Flag.Value = true
			if arg3 == "Dead" then
				game.ServerScriptService.Timer.Disabled = true
				game.ServerScriptService.PlayClockTimer.Disabled = true
				workspace.Sounds.PCTimer.Value = false
				game.Workspace.Sounds.Whistle:Play()
				print(1)
			end
		elseif arg1 == "Challenge" then
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.ReplicatedStorage.GameValues.Challenge.Value = true
		elseif arg1 == "Dead play" then
			newPlay = false
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			game.Workspace.Sounds.Whistle:Play()
		elseif arg1 == "Turnover" then
			wait(.25)
			if game.ReplicatedStorage.GameValues.HomePossession.Value == true then
				if newPlay == false then
					newPlay = true
					poss = "H"
				end
				if poss == "H" then
					game.ReplicatedStorage.GameValues.Turnover.Value = true
				else
					game.ReplicatedStorage.GameValues.Turnover.Value = false
				end
				game.ReplicatedStorage.GameValues.HomePossession.Value = false
				game.ReplicatedStorage.GameValues.AwayPossession.Value = true
			elseif game.ReplicatedStorage.GameValues.AwayPossession.Value == true then
				if newPlay == false then
					newPlay = true
					poss = "A"
				end
				if poss == "A" then
					game.ReplicatedStorage.GameValues.Turnover.Value = true
				else
					game.ReplicatedStorage.GameValues.Turnover.Value = false
				end
				game.ReplicatedStorage.GameValues.AwayPossession.Value = false
				game.ReplicatedStorage.GameValues.HomePossession.Value = true
			end
			wait(1)
		elseif arg1 == "Official's Timeout" then
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			newPlay = false
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			game.Workspace.Sounds.Whistle:Play()
		elseif arg2 == "Timeout Home" then
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			newPlay = false
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			game.ReplicatedStorage.GameValues.HomeTimeouts.Value = game.ReplicatedStorage.GameValues.HomeTimeouts.Value - 1
			game.Workspace.Sounds.Whistle:Play()
			wait(.5)
			game.ReplicatedStorage.GameValues.PlayClock.Value = 40
			wait(.5)
			game.ServerScriptService.PlayClockTimer.Disabled = false
			workspace.Sounds.PCTimer.Value = true
		elseif arg2 == "Timeout Away" then
			game.ServerScriptService.Timer.Disabled = true
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = false
			newPlay = false
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			game.ReplicatedStorage.GameValues.AwayTimeouts.Value = game.ReplicatedStorage.GameValues.AwayTimeouts.Value - 1
			game.Workspace.Sounds.Whistle:Play()
			wait(.5)
			game.ReplicatedStorage.GameValues.PlayClock.Value = 40
			wait(.5)
			game.ServerScriptService.PlayClockTimer.Disabled = false
			workspace.Sounds.PCTimer.Value = true
		end
		call = false
	elseif msg == "Update" then --misc updates to scoreboard
		--arg1 = what being updated
		--arg2+ = values to change (ex. Minutes,Seconds)
		if arg1 == "Home Score" then
			game.ReplicatedStorage.GameValues.HomeScore.Value = arg2
		elseif arg1 == "Away Score" then
			game.ReplicatedStorage.GameValues.AwayScore.Value = arg2
		elseif arg1 == "Home Timeouts" then
			game.ReplicatedStorage.GameValues.HomeTimeouts.Value = arg2
		elseif arg1 == "Away Timeouts" then
			game.ReplicatedStorage.GameValues.AwayTimeouts.Value = arg2
		elseif arg1 == "Home Possession" then
			poss = "H"
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			game.ReplicatedStorage.GameValues.HomePossession.Value = true
			game.ReplicatedStorage.GameValues.AwayPossession.Value = false
		elseif arg1 == "Away Possession" then
			poss = "A"
			game.ReplicatedStorage.GameValues.Turnover.Value = false
			game.ReplicatedStorage.GameValues.AwayPossession.Value = true
			game.ReplicatedStorage.GameValues.HomePossession.Value = false			
		elseif arg1 == "Clock" then
			game.ReplicatedStorage.GameValues.Minutes.Value = arg2
			game.ReplicatedStorage.GameValues.Seconds.Value = arg3
		elseif arg1 == "Clock On/Off" then
			if game.ServerScriptService.Timer.Disabled == true then
				game.ServerScriptService.Timer.Disabled = false
			else
				game.ServerScriptService.Timer.Disabled = true
			end
			-- clockstop
		elseif arg1 == "Play Clock" then
			game.ServerScriptService.PlayClockTimer.Disabled = true
			workspace.Sounds.PCTimer.Value = true
			wait(.25)
			game.ReplicatedStorage.GameValues.PlayClock.Value = arg2
		elseif arg1 == "Period" then
			if game.ReplicatedStorage.GameValues.PeriodNumber.Value == 2 and arg2 == 3 then
				game.ReplicatedStorage.GameValues.HomeTimeouts.Value = 3
				game.ReplicatedStorage.GameValues.AwayTimeouts.Value = 3
			elseif arg2 > 4 then
				game.ReplicatedStorage.GameValues.HomeTimeouts.Value = 1
				game.ReplicatedStorage.GameValues.AwayTimeouts.Value = 1
			end
			game.ReplicatedStorage.GameValues.PeriodNumber.Value = arg2
		elseif arg1 == "End Period" then
			if game.ReplicatedStorage.GameValues.PeriodNumber.Value == 1 or game.ReplicatedStorage.GameValues.PeriodNumber.Value == 3 then
				game.ReplicatedStorage.Events.Update:FireAllClients("Call",plr.Name..": End of "..game.ReplicatedStorage.GameValues.Period.Value)
			elseif game.ReplicatedStorage.GameValues.PeriodNumber.Value == 2 then
				game.ReplicatedStorage.Events.Update:FireAllClients("Call",plr.Name..": Halftime")
			elseif game.ReplicatedStorage.GameValues.HomeScore.Value ~= game.ReplicatedStorage.GameValues.AwayScore.Value then
				if game.ReplicatedStorage.GameValues.Period.Value == "4th" then
					game.ReplicatedStorage.Events.Update:FireAllClients("Call",plr.Name..": Final")
				else
					game.ReplicatedStorage.Events.Update:FireAllClients("Call",plr.Name..": Final/"..game.ReplicatedStorage.GameValues.Period.Value)
				end
				if game.ReplicatedStorage.GameValues.HomeScore.Value > game.ReplicatedStorage.GameValues.AwayScore.Value then
					local usfwin = game.ServerStorage.usfwin:Clone()
					usfwin.Parent = workspace
				else
					local purduewin = game.ServerStorage.purduewin:Clone()
					purduewin.Parent = workspace
				end
			elseif game.ReplicatedStorage.GameValues.Period.Value == "4th" then
				game.ReplicatedStorage.Events.Update:FireAllClients("Call",plr.Name..": End of Regulation")
			else
				game.ReplicatedStorage.Events.Update:FireAllClients("Call",plr.Name..": End of "..game.ReplicatedStorage.GameValues.Period.Value)
			end
			wait()
			game.ReplicatedStorage.GameValues.PeriodNumber.Value = game.ReplicatedStorage.GameValues.PeriodNumber.Value + 1
		elseif arg1 == "Flag" then
			game.ReplicatedStorage.GameValues.Flag.Value = false
		elseif arg1 == "Home Team" then
			if game.ReplicatedStorage.GameValues.AwayInfo.TeamFullName.Value ~= arg2 then
				game.ReplicatedStorage.GameValues.HomeInfo.TeamName.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamName.Value
				game.ReplicatedStorage.GameValues.HomeInfo.TeamColor1.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamColor1.Value
				game.ReplicatedStorage.GameValues.HomeInfo.TeamColor2.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamColor2.Value
				game.ReplicatedStorage.GameValues.HomeInfo.TeamLogo1.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamLogo1.Value
				game.ReplicatedStorage.GameValues.HomeInfo.TeamLogo2.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamLogo2.Value
				game.ReplicatedStorage.GameValues.HomeInfo.TeamFullName.Value = arg2
				game.ReplicatedStorage.GameValues.HomeInfo.TeamAbbreviation.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamAbbreviation.Value
				game.ReplicatedStorage.GameValues.HomeInfo.TeamMascot.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamMascot.Value
				if game.ReplicatedStorage.Weather.NeutralSite.Value == false then
					game.ReplicatedStorage.Weather.City.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).City.Value
					game.ReplicatedStorage.Weather.Climate.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).Climate.Value
				end
				if game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamLogo1.Value ~= 0 then
					game.ReplicatedStorage.GameValues.HomeInfo.TeamLogo1.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamLogo1.Value
				else
					game.ReplicatedStorage.GameValues.HomeInfo.TeamLogo2.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamLogo2.Value
				end
				game.ReplicatedStorage.GameValues.HomeInfo.TeamBrickColor1.Value = BrickColor.new(game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamColor1.Value) 
				game.ReplicatedStorage.GameValues.AwayInfo.TeamBrickColor2.Value = BrickColor.new(game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamColor2.Value)
			end
		elseif arg1 == "Away Team" then
			if game.ReplicatedStorage.GameValues.HomeInfo.TeamFullName.Value ~= arg2 then
				game.ReplicatedStorage.GameValues.AwayInfo.TeamName.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamName.Value
				game.ReplicatedStorage.GameValues.AwayInfo.TeamColor1.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamColor1.Value
				game.ReplicatedStorage.GameValues.AwayInfo.TeamColor2.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamColor2.Value
				game.ReplicatedStorage.GameValues.AwayInfo.TeamLogo1.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamLogo1.Value
				game.ReplicatedStorage.GameValues.AwayInfo.TeamLogo2.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamLogo2.Value
				game.ReplicatedStorage.GameValues.AwayInfo.TeamFullName.Value = arg2
				game.ReplicatedStorage.GameValues.AwayInfo.TeamAbbreviation.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamAbbreviation.Value
				game.ReplicatedStorage.GameValues.AwayInfo.TeamMascot.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamMascot.Value
				if game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamLogo1.Value ~= 0 then
					game.ReplicatedStorage.GameValues.AwayInfo.TeamLogo1.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamLogo1.Value
				else
					game.ReplicatedStorage.GameValues.AwayInfo.TeamLogo2.Value = game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamLogo2.Value
				end
				game.ReplicatedStorage.GameValues.AwayInfo.TeamBrickColor1.Value = BrickColor.new(game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamColor1.Value) 
				game.ReplicatedStorage.GameValues.AwayInfo.TeamBrickColor2.Value = BrickColor.new(game.ReplicatedStorage.Teams:FindFirstChild(arg2).TeamColor2.Value)
			end
		elseif arg1 == "Home Rank" then
			game.ReplicatedStorage.GameValues.HomeInfo.TeamRank.Value = arg2
		elseif arg1 == "Away Rank" then
			game.ReplicatedStorage.GameValues.AwayInfo.TeamRank.Value = arg2
		elseif arg1 == "Home Record" then
			game.ReplicatedStorage.GameValues.HomeInfo.TeamRecord.Value = arg2
		elseif arg1 == "Away Record" then
			game.ReplicatedStorage.GameValues.AwayInfo.TeamRecord.Value = arg2
		elseif arg1 == "Stand Walls" then
			game.ReplicatedStorage.GameValues.StandWalls.Value = arg2
		elseif arg1 == "Chains" then
			if arg2 == "Move LOS" then
				local line = game.Workspace.Chains.LOS.Line
				line.CFrame = CFrame.new(line.Position.X, line.Position.Y, plr.Character.Head.Position.Z)
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					wait(.1)
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				if string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "1st" then
					game.ReplicatedStorage.GameValues.Down.Value = "1st & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "2nd" then
					game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "3rd" then
					game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "4th" then
					game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
				end
			elseif arg2 == "Move FD" then
				local line = game.Workspace.Chains.FD.Line
				line.CFrame = CFrame.new(line.Position.X, line.Position.Y, plr.Character.Head.Position.Z)
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					wait(.1)
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				if string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "1st" then
					game.ReplicatedStorage.GameValues.Down.Value = "1st & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "2nd" then
					game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "3rd" then
					game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "4th" then
					game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
				end
			elseif arg2 == "Spot" then
				chains = chains + 1
				local cur = chains
				wait(.4)
				if cur == chains then
					local dir = ""
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						dir = "+"
					elseif game.Workspace.Chains.LOS.Line.Position.Z < game.Workspace.Chains.FD.Line.Position.Z then
						dir = "-"
					end
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.TackleLine.CFrame
					if dir == "+" and game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z < 0.4 then
						if game.Workspace.Chains.Yardlines.Fifty.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z >= 140 then
							game.ReplicatedStorage.GameValues.GoalToGo.Value = true
						end
						game.Workspace.Chains.NewLOS.Value = true
						game.ReplicatedStorage.GameValues.TimerOn.Value = false
						game.ReplicatedStorage.GameValues.PlayTimerFD.Value = true
						if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
							game.ReplicatedStorage.GameValues.Down.Value = "1st & GOAL"
							game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.Yardlines.Fifty.CFrame - Vector3.new(0,0,182.5)
						else
							game.ReplicatedStorage.GameValues.Down.Value = "1st & 10"
							game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame - Vector3.new(0,0,36.5)
						end
					elseif dir == "-" and game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z < 0.4 then
						if game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.Yardlines.Fifty.Position.Z >= 140 then
							game.ReplicatedStorage.GameValues.GoalToGo.Value = true
						end
						game.Workspace.Chains.NewLOS.Value = true
						game.ReplicatedStorage.GameValues.TimerOn.Value = false
						game.ReplicatedStorage.GameValues.PlayTimerFD.Value = true
						if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
							game.ReplicatedStorage.GameValues.Down.Value = "1st & GOAL"
							game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.Yardlines.Fifty.CFrame + Vector3.new(0,0,182.5)
						else
							game.ReplicatedStorage.GameValues.Down.Value = "1st & 10"
							game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame + Vector3.new(0,0,36.5)
						end
					else
						if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
							togo = "GOAL"
						else
							wait(.1)
							if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
								if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
									togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
								else
									togo = "IN."
								end
							else
								if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
									togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
								else
									togo = "IN."
								end
							end
						end
						if string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "1st" then
							game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
						elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "2nd" then
							game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
						elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "3rd" then
							game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
						elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "4th" then
							game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
						end
					end
					spotBall("Spot")
				end
			elseif arg2 == "New FD" then
				chains = chains + 1
				local cur = chains
				game.Workspace.Chains.NewLOS.Value = true
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					game.ReplicatedStorage.GameValues.GoalToGo.Value = false
					game.ReplicatedStorage.GameValues.Down.Value = "1st & 10"
					if (game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z and game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z > 0.4) or (game.Workspace.Chains.FD.Line.Position.Z > game.Workspace.Chains.LOS.Line.Position.Z and game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z < 0.4) then
						game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame + Vector3.new(0,0,36.5)
					else
						game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame - Vector3.new(0,0,36.5)
					end
				else
					game.ReplicatedStorage.GameValues.Down.Value = "1st & 10"
					if (game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z and game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z > 0.4) or (game.Workspace.Chains.FD.Line.Position.Z > game.Workspace.Chains.LOS.Line.Position.Z and game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z < 0.4) then
						game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame + Vector3.new(0,0,36.5)
					else
						game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame - Vector3.new(0,0,36.5)
					end
					if game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.Yardlines.Fifty.Position.Z >= 140 then
						game.ReplicatedStorage.GameValues.GoalToGo.Value = true
						game.ReplicatedStorage.GameValues.Down.Value = "1st & GOAL"
						if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.Yardlines.Fifty.Position.Z then
							game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.Yardlines.Fifty.CFrame + Vector3.new(0,0,182.5)
						elseif game.Workspace.Chains.LOS.Line.Position.Z < game.Workspace.Chains.Yardlines.Fifty.Position.Z then
							game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.Yardlines.Fifty.CFrame - Vector3.new(0,0,182.5)
						end
					end
					if game.Workspace.Chains.Yardlines.Fifty.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z >= 140 then
						game.ReplicatedStorage.GameValues.GoalToGo.Value = true
						game.ReplicatedStorage.GameValues.Down.Value = "1st & GOAL"
						if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.Yardlines.Fifty.Position.Z then
							game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.Yardlines.Fifty.CFrame + Vector3.new(0,0,182.5)
						elseif game.Workspace.Chains.LOS.Line.Position.Z < game.Workspace.Chains.Yardlines.Fifty.Position.Z then
							game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.Yardlines.Fifty.CFrame - Vector3.new(0,0,182.5)
						end
					end
				end
				if cur == chains then
					spotBall("Update","Last")
				end
			elseif arg2 == "+5" then
				chains = chains + 1
				local cur = chains
				if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
					lastMove = "+"
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame - Vector3.new(0,0,18.25)
				elseif game.Workspace.Chains.LOS.Line.Position.Z < game.Workspace.Chains.FD.Line.Position.Z then
					lastMove = "-"
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame + Vector3.new(0,0,18.25)
				elseif lastMove == "+" then
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame - Vector3.new(0,0,18.25)
				elseif lastMove == "-" then
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame + Vector3.new(0,0,18.25)
				end
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					wait(.1)
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				if string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "1st" then
					game.ReplicatedStorage.GameValues.Down.Value = "1st & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "2nd" then
					game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "3rd" then
					game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "4th" then
					game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
				end
				if cur == chains then
					spotBall("Update","Last")
				end
			elseif arg2 == "-5" then
				chains = chains + 1
				local cur = chains
				if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
					lastMove = "+"
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame + Vector3.new(0,0,18.25)
				elseif game.Workspace.Chains.LOS.Line.Position.Z < game.Workspace.Chains.FD.Line.Position.Z then
					lastMove = "-"
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame - Vector3.new(0,0,18.25)
				elseif lastMove == "+" then
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame + Vector3.new(0,0,18.25)
				elseif lastMove == "-" then
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame - Vector3.new(0,0,18.25)
				end
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					wait(.1)
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				if string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "1st" then
					game.ReplicatedStorage.GameValues.Down.Value = "1st & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "2nd" then
					game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "3rd" then
					game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "4th" then
					game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
				end
				if cur == chains then
					spotBall("Update","Last")
				end
			elseif arg2 == "+1" then
				chains = chains + 1
				local cur = chains
				if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
					lastMove = "+"
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame - Vector3.new(0,0,3.65)
				elseif game.Workspace.Chains.LOS.Line.Position.Z < game.Workspace.Chains.FD.Line.Position.Z then
					lastMove = "-"
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame + Vector3.new(0,0,3.65)
				elseif lastMove == "+" then
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame - Vector3.new(0,0,3.65)
				elseif lastMove == "-" then
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame + Vector3.new(0,0,3.65)
				end
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					wait(.1)
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				if string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "1st" then
					game.ReplicatedStorage.GameValues.Down.Value = "1st & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "2nd" then
					game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "3rd" then
					game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "4th" then
					game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
				end
				if cur == chains then
					spotBall("Update","Last")
				end
			elseif arg2 == "-1" then
				chains = chains + 1
				local cur = chains
				if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
					lastMove = "+"
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame + Vector3.new(0,0,3.65)
				elseif game.Workspace.Chains.LOS.Line.Position.Z < game.Workspace.Chains.FD.Line.Position.Z then
					lastMove = "-"
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame - Vector3.new(0,0,3.65)
				elseif lastMove == "+" then
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame + Vector3.new(0,0,3.65)
				elseif lastMove == "-" then
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.LOS.Line.CFrame - Vector3.new(0,0,3.65)
				end
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					wait(.1)
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				if string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "1st" then
					game.ReplicatedStorage.GameValues.Down.Value = "1st & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "2nd" then
					game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "3rd" then
					game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "4th" then
					game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
				end
				if cur == chains then
					spotBall("Update","Last")
				end
			elseif arg2 == "Add Down" then
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				if game.ReplicatedStorage.GameValues.Down.Value == "KICKOFF" then
					game.ReplicatedStorage.GameValues.Down.Value = "1st & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "1st" then
					game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "2nd" then
					game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "3rd" then
					game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "4th" then
					game.ReplicatedStorage.GameValues.Down.Value = "PAT"
				elseif game.ReplicatedStorage.GameValues.Down.Value == "PAT" then
					game.ReplicatedStorage.GameValues.Down.Value = "KICKOFF"
				end
				workspace.Chains.LOS.One.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.One.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.Two.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.Two.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
			elseif arg2 == "Sub Down" then
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				if game.ReplicatedStorage.GameValues.Down.Value == "KICKOFF" then
					game.ReplicatedStorage.GameValues.Down.Value = "PAT"
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "1st" then
					game.ReplicatedStorage.GameValues.Down.Value = "KICKOFF"
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "2nd" then
					game.ReplicatedStorage.GameValues.Down.Value = "1st & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "3rd" then
					game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "4th" then
					game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
				elseif game.ReplicatedStorage.GameValues.Down.Value == "PAT" then
					game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
				end
				workspace.Chains.LOS.One.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.One.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.Two.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.Two.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
			elseif arg2 == "Goal To Go" then
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					game.ReplicatedStorage.GameValues.GoalToGo.Value = false
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				else
					game.ReplicatedStorage.GameValues.GoalToGo.Value = true
					togo = "GOAL"
					if game.Workspace.Chains.LOS.Line.Position.Z >= game.Workspace.Chains.Yardlines.Fifty.Position.Z then
						game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.Yardlines.Fifty.CFrame + Vector3.new(0,0,182.5)
					elseif game.Workspace.Chains.LOS.Line.Position.Z < game.Workspace.Chains.Yardlines.Fifty.Position.Z then
						game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.Yardlines.Fifty.CFrame - Vector3.new(0,0,182.5)
					end
				end
				if string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "1st" then
					game.ReplicatedStorage.GameValues.Down.Value = "1st & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "2nd" then
					game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "3rd" then
					game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "4th" then
					game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
				end
			elseif arg2 == "Manual LOS" then
				chains = chains + 1
				local cur = chains
				if arg3 == "Left" and arg4 ~= 50 then
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.Yardlines.Fifty.CFrame + Vector3.new(0,0,(50-arg4)*3.65)
				elseif arg3 == "Right" and arg4 ~= 50 then
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.Yardlines.Fifty.CFrame - Vector3.new(0,0,(50-arg4)*3.65)
				else
					game.Workspace.Chains.LOS.Line.CFrame = game.Workspace.Chains.Yardlines.Fifty.CFrame
				end
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					wait(.1)
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				if string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "1st" then
					game.ReplicatedStorage.GameValues.Down.Value = "1st & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "2nd" then
					game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "3rd" then
					game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
				elseif string.sub(game.ReplicatedStorage.GameValues.Down.Value,1,3) == "4th" then
					game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
				end
				if cur == chains and game.ReplicatedStorage.GameValues.Down.Value ~= "KICKOFF" and game.ReplicatedStorage.GameValues.Down.Value ~= "PAT" then
					spotBall("Update","Last")
				end
			elseif arg2 == "FD50" then
				game.Workspace.Chains.FD.Line.CFrame = game.Workspace.Chains.Yardlines.Fifty.CFrame
			elseif arg2 == '1D' then
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					wait(.1)
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				workspace.Chains.LOS.One.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.One.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.Two.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.Two.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
			elseif arg2 == '2D' then
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					wait(.1)
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				game.ReplicatedStorage.GameValues.Down.Value = "2nd & "..togo
				workspace.Chains.LOS.One.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.One.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.Two.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.Two.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
			elseif arg2 == '3D' then
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					wait(.1)
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				game.ReplicatedStorage.GameValues.Down.Value = "3rd & "..togo
				workspace.Chains.LOS.One.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.One.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.Two.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.Two.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
			elseif arg2 == '4D' then
				if game.ReplicatedStorage.GameValues.GoalToGo.Value == true then
					togo = "GOAL"
				else
					wait(.1)
					if game.Workspace.Chains.LOS.Line.Position.Z > game.Workspace.Chains.FD.Line.Position.Z then
						if math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.LOS.Line.Position.Z - game.Workspace.Chains.FD.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					else
						if math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5) >= 1 then
							togo = math.floor(((game.Workspace.Chains.FD.Line.Position.Z - game.Workspace.Chains.LOS.Line.Position.Z)/3.65)+0.5)
						else
							togo = "IN."
						end
					end
				end
				game.ReplicatedStorage.GameValues.Down.Value = "4th & "..togo
				workspace.Chains.LOS.One.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.One.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.Two.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
				workspace.Chains.LOS.Two.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
			elseif arg2 == 'Kickoff' then
				game.ReplicatedStorage.GameValues.Down.Value = "KICKOFF"
				workspace.Chains.LOS.One.Model.Down.One.TextLabel.Text = ''
				workspace.Chains.LOS.One.Model.Down.Two.TextLabel.Text = ''
				workspace.Chains.LOS.Two.Model.Down.One.TextLabel.Text = ''
				workspace.Chains.LOS.Two.Model.Down.Two.TextLabel.Text = ''
			elseif arg2 == 'PAT' then
				game.ReplicatedStorage.GameValues.Down.Value = "PAT"
				workspace.Chains.LOS.One.Model.Down.One.TextLabel.Text = ''
				workspace.Chains.LOS.One.Model.Down.Two.TextLabel.Text = ''
				workspace.Chains.LOS.Two.Model.Down.One.TextLabel.Text = ''
				workspace.Chains.LOS.Two.Model.Down.Two.TextLabel.Text = ''
			end
			--[[if game.Workspace.Chains.LOS.Line.Position.Z <= -87.5 then
				game.ReplicatedStorage.GameValues.Redzone.Value = true
			elseif game.Workspace.Chains.LOS.Line.Position.Z >= 87.5 then
				game.ReplicatedStorage.GameValues.Redzone.Value = true
			else
				game.ReplicatedStorage.GameValues.Redzone.Value = false
			end
			wait(1)
			game.ReplicatedStorage.GameValues.Redzone.Value = false]]
		elseif arg1 == "Ball" then
			if arg2 == "Clean" then
				local clean = false
				for _, v in pairs(game.Workspace:GetChildren()) do
					if v.Name == "Football" then
						clean = true
						v:Destroy()
					end
				end
				if clean == true then
					game.ReplicatedStorage.Events.Update:FireAllClients("Message",plr.Name.." cleaned all footballs")
				end
			elseif arg2 == "Last" then
				chains = chains + 1
				spotBall("Update","Last")
			elseif arg2 == "Tackle" then
				chains = chains + 1
				spotBall("Update","Tackle")
			elseif arg2 == "Center" then
				chains = chains + 1
				spotBall("Update","Center")
			elseif arg2 == "Left" then
				chains = chains + 1
				spotBall("Update","Left")
			elseif arg2 == "Right" then
				chains = chains + 1
				spotBall("Update","Right")
			end
		end
	end
end)

game.ReplicatedStorage.Events.Tackle.OnServerEvent:Connect(function(plr,msg,arg1)
	if msg == "Tackle" and tackle == false then --tackle gui
		--arg1 = tackle message
		tackle = true
		game.ReplicatedStorage.Events.Update:FireAllClients(msg,arg1)
		wait(4)
		tackle = false
	elseif msg == "Fumble" and fumble == false then --tackle gui (fumbles/pbu only)
		--arg1 = tackle message
		fumble = true
		game.ReplicatedStorage.Events.Update:FireAllClients(msg,arg1)
		wait(4)
		fumble = false
	end
end)

game.ReplicatedStorage.Events.Camera.OnServerEvent:Connect(function(plr,msg,arg)
	if msg == "Put Cam In Backpack" then
		local BallCam = game.ReplicatedStorage["Ball Camera"]:Clone()
		BallCam.Parent = arg
	end
end)

game.ReplicatedStorage.GameValues.PeriodNumber.Changed:Connect(function()
	if game.ReplicatedStorage.GameValues.PeriodNumber.Value == 1 then
		game.ReplicatedStorage.GameValues.Period.Value = "1st"
	elseif game.ReplicatedStorage.GameValues.PeriodNumber.Value == 2 then
		game.ReplicatedStorage.GameValues.Period.Value = "2nd"
	elseif game.ReplicatedStorage.GameValues.PeriodNumber.Value == 3 then
		game.ReplicatedStorage.GameValues.Period.Value = "3rd"
	elseif game.ReplicatedStorage.GameValues.PeriodNumber.Value == 4 then
		game.ReplicatedStorage.GameValues.Period.Value = "4th"
	elseif game.ReplicatedStorage.GameValues.PeriodNumber.Value == 5 then
		game.ReplicatedStorage.GameValues.Period.Value = "OT"
	elseif game.ReplicatedStorage.GameValues.PeriodNumber.Value > 5 then
		game.ReplicatedStorage.GameValues.Period.Value = (game.ReplicatedStorage.GameValues.PeriodNumber.Value-4).."OT"
	end
end)

game.ServerScriptService.Timer.Changed:Connect(function()
	if game.ServerScriptService.Timer.Disabled == true then
		game.ReplicatedStorage.GameValues.TimerOn.Value = false
	else
		game.ReplicatedStorage.GameValues.TimerOn.Value = true
	end
end)

workspace.Chains.LOS.Line.Changed:Connect(function()
	workspace.Chains.LOS.One.ANCHOR.CFrame = CFrame.new(workspace.Chains.LOS.One.ANCHOR.Position.X,workspace.Chains.LOS.One.ANCHOR.Position.Y,workspace.Chains.LOS.Line.Position.Z)
	workspace.Chains.LOS.Two.ANCHOR.CFrame = CFrame.new(workspace.Chains.LOS.Two.ANCHOR.Position.X,workspace.Chains.LOS.Two.ANCHOR.Position.Y,workspace.Chains.LOS.Line.Position.Z)
	workspace.Chains.LeftArrow.CFrame = CFrame.new(workspace.Chains.LeftArrow.Position.X, workspace.Chains.LeftArrow.Position.Y, workspace.Chains.LOS.Line.Position.Z-5)
	workspace.Chains.RightArrow.CFrame = CFrame.new(workspace.Chains.RightArrow.Position.X, workspace.Chains.RightArrow.Position.Y, workspace.Chains.LOS.Line.Position.Z-5)
	workspace.Chains.LeftArrow.Orientation = workspace.Chains.LeftArrow.RotationValue.Value
	workspace.Chains.RightArrow.Orientation = workspace.Chains.RightArrow.RotationValue.Value	
	workspace.Chains.LOS.One.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	workspace.Chains.LOS.One.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	workspace.Chains.LOS.Two.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	workspace.Chains.LOS.Two.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
end)

workspace.Chains.FD.Line.Changed:Connect(function()
	workspace.Chains.FD.One.One.ANCHOR.CFrame = CFrame.new(workspace.Chains.FD.One.One.ANCHOR.Position.X,workspace.Chains.FD.One.One.ANCHOR.Position.Y,workspace.Chains.FD.Line.Position.Z)
	workspace.Chains.FD.One.Two.ANCHOR.CFrame = CFrame.new(workspace.Chains.FD.One.Two.ANCHOR.Position.X,workspace.Chains.FD.One.Two.ANCHOR.Position.Y,workspace.Chains.FD.Line.Position.Z)
	workspace.Chains.LOS.One.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	workspace.Chains.LOS.One.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	workspace.Chains.LOS.Two.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	workspace.Chains.LOS.Two.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
end)

workspace.Chains.NewLOS.Changed:Connect(function()
	if workspace.Chains.NewLOS.Value == true then
		workspace.Chains.FD.Two.One.ANCHOR.CFrame = CFrame.new(workspace.Chains.FD.Two.One.ANCHOR.Position.X, workspace.Chains.FD.Two.One.ANCHOR.Position.Y, workspace.Chains.LOS.Line.Position.Z)
		workspace.Chains.FD.Two.Two.ANCHOR.CFrame = CFrame.new(workspace.Chains.FD.Two.Two.ANCHOR.Position.X, workspace.Chains.FD.Two.Two.ANCHOR.Position.Y, workspace.Chains.LOS.Line.Position.Z)
		wait(1)
		workspace.Chains.NewLOS.Value = false
	end
	workspace.Chains.LOS.One.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	workspace.Chains.LOS.One.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	workspace.Chains.LOS.Two.Model.Down.One.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
	workspace.Chains.LOS.Two.Model.Down.Two.TextLabel.Text = game.ReplicatedStorage.GameValues.Down.Value
end)

