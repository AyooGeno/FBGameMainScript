local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Kicker = 4655444274
-- CONFIG
local Referee = require(game.ServerScriptService.MainScript.AutoRefSystem)
local TS = game:GetService("TweenService")
local TweenInf = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut)
local t = 0
local minAngle 
local maxAngle 
local speed = 5
local radius = 7.7
local con
local cursor = workspace:WaitForChild("Kicking"):WaitForChild("Cursor")
local origin = workspace:WaitForChild("Kicking"):WaitForChild("Origin")
local RemoteEvent = ReplicatedStorage:WaitForChild("RemoteEvent")
local Fldr = workspace:WaitForChild("Kicking")
local Foot = Fldr:WaitForChild("Foot")
local Back = Fldr.Back
local Cursor = Fldr.Cursor
local Kick = Fldr.Kicker
local Origin = Fldr.Origin
local tweenTime = 0.15
local easing = Enum.EasingStyle.Sine
local flyingSound = Foot:WaitForChild('FlyingSound')
local CatchSound = Foot:WaitForChild("Catch")
local KickSound = Foot:WaitForChild("Punt")
local GoalPostHit = Foot:WaitForChild("Goalpost")
local Tip = Foot:WaitForChild("Tip")
local currentTween
local Status = ""
local Passed0L 
local Motion = Instance.new("NumberValue")
Motion.Value = 0
Motion.Name = "MotionMultiplier"
Motion.Parent = script
local poss
local motionTween
local currentAngle
local landingpos
local GameTest
local model  -- your model with Pivot as PrimaryPart
local rotateSpeed = 90 -- degrees per second
local aiming = false
local MIN_ANGLE = -50-- left limit
local MAX_ANGLE = 50 -- right limit
local StartKickOff
local rotateLeft = false
local rotateRight = false
local AutoRefSystem = require(game.ServerScriptService.MainScript.AutoRefSystem)
-- current rotation angle (Y axis)
local currentAngle1 = 0
local KickingStatus = "Idle"
local function StartAim()
	if aiming then return end
	aiming = true
	KickingStatus = "WindUp"
	warn(KickingStatus)
	model = workspace.Kicking.ArrowModel
	basePivot = model:GetPivot() 
	currentAngle1 = 0
end


local function TweenRotation(targetRot)
	if currentTween then
		currentTween:Cancel()
	end

	local info = TweenInfo.new(tweenTime, easing, Enum.EasingDirection.Out)
	currentTween = TweenService:Create(cursor, info, {
		Orientation = Vector3.new(0, targetRot, 0)
	})
	currentTween:Play()
end
local dx
local dz
local missMin, missMax
local result
local KickCam = workspace.Cam
local connection1


local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
--local BulletHitEvent = ReplicatedStorage:WaitForChild("BulletHitEvent")
local Football = workspace:WaitForChild("Kicking").Foot  

local BULLET_SPEED = 90         -- studs per second
local BULLET_GRAVITY = 50    -- studs/sec^2
local MAX_FLIGHT_TIME = 15        -- seconds
--Remember Quadtric Motion S = S0 + V0t + 0.5at^2 , Origin + InitialVelocity * Time + 1/2 * Gravity/Accerelation/Force * Time Squared
local tweenin = false

local activeFlight = nil
local flightId = 0

local bounceCount = 0
local finished = false

local GameTest = function()
	if Kicker then
		local Kickerplr = Kicker
		Kicker = nil
		warn("NIl'd Kicker")
		wait(5)
		local IsPlayerOn = game.Players:GetPlayerByUserId(Kickerplr)
		local IsPlr = IsPlayerOn or nil
		warn(IsPlr)

		if IsPlr then
			RemoteEvent:FireClient(IsPlr, "EndKick")
			KickingStatus = "Idle"
		end

		wait(9)
		warn(3)
		warn(connection1)
		if connection1 ~= nil then 
			connection1:Disconnect()
			connection1 = nil
			warn("Hn Dih one")

		end
		Kicker = 4655444274
		StartKickOff(20, "Home")
	end

end
local bounceCount = 0
local maxBounces = 3
local bouncing = false
local finished = false
local catchable = true
local currDirection
local IsOob = false
local touchCooldown = false
local TOUCH_COOLDOWN_TIME = 1 -- 1 second lock

local ballLocked = false -- prevents physics interference
local lastTouchTime = 0


local hasHit = false

local function StartProjectile(origin, direction, speed, gravity, maxBounces, decay)
	warn("Kick Started")
	local pos = origin
	local velocity = direction.Unit * speed

	local bounces = 0
	local finished = false

	task.spawn(function()
		wait(3)
		AutoRefSystem.MatchState.BallPass0YL = false
	end)

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = {
		workspace.Kicking,
		workspace.Markers,
		workspace.Map.Props,
		workspace.Map.CutsceneCams,
		workspace.FieldLighting,
		workspace.Weather,
		workspace.Barrier,
		workspace.Chains.LOS.Border
	}

	local conn

	conn = RunService.Heartbeat:Connect(function(dt)

		if finished then
			conn:Disconnect()
			return
		end

		-- Gravity
		velocity += Vector3.new(0, -gravity, 0) * dt

		local movement = velocity * dt
		local distance = movement.Magnitude

		-- Split large movements into small collision checks
		local maxStep = 2
		local steps = math.max(1, math.ceil(distance / maxStep))
		local stepMovement = movement / steps

		for i = 1, steps do

			if finished then
				break
			end

			local nextPos = pos + stepMovement

			local radius = 1.2

			local result = workspace:Spherecast(
				pos,
				radius,
				stepMovement,
				rayParams
			)

			if result then
					warn(" Tapped " .. result.Instance.Name)
				-- Ignore FGBrick completely
				if result.Instance.Name == "FGBrick" then

					pos = nextPos
					warn("ITS GOOD")

				elseif result.Instance.Name == "OOBPart" then

					-- Go through OOBPart
					pos = nextPos

					if not IsOob then

						warn("Out of bounds")

						game.ReplicatedStorage.GameValues.PlayLive.Value = false
						warn("Kill ball when its oob")
						AutoRefSystem.MatchState.BallPass0YL = true
						AutoRefSystem.StopClock()

						IsOob = true

						warn("This is where u start the Touchback process")

						task.wait(6)

						Football.Position = Vector3.new(0, 0, 0)
						Football.Anchored = true

						if Football:FindFirstChild("Highlight") then
							Football.Highlight.Enabled = false
						end

						IsOob = false

						if not ReplicatedStorage.GameValues.HomePossession.Value then
							warn("Play Live true for newplay")
							game.ReplicatedStorage.GameValues.PlayLive.Value = true
							AutoRefSystem.StopPlay(
								"StopClock",
								CFrame.new(1, 0.011, 109.5)
							)

						else
							warn("Play Live true for newplay")
							game.ReplicatedStorage.GameValues.PlayLive.Value = true
							AutoRefSystem.StopPlay(
								"StopClock",
								CFrame.new(1, 0.011, -109.5)
							)

						end
					end

				elseif result.Instance:IsDescendantOf(workspace.Map.Stadium) then

					-- Stadium collision
					local n = result.Normal

					-- Put ball outside the stadium surface
					pos = result.Position + n * radius

					-- Count this as a bounce
					bounces += 1

					-- Reflect off stadium
					velocity = velocity - 2 * velocity:Dot(n) * n

					-- Apply decay
					velocity *= decay

					-- Mark as OOB
					if not IsOob then

						warn("Stadium OOB")

						game.ReplicatedStorage.GameValues.PlayLive.Value = true
						warn("Kill playlive when its oob")
						AutoRefSystem.MatchState.BallPass0YL = true
						AutoRefSystem.StopClock()

						IsOob = true

						warn("Stadium collision - start Touchback process")

						task.wait(6)

						Football.Position = Vector3.new(0, 0, 0)
						Football.Anchored = true

						if Football:FindFirstChild("Highlight") then
							Football.Highlight.Enabled = false
						end

						IsOob = false

						if not ReplicatedStorage.GameValues.HomePossession.Value then

							AutoRefSystem.StopPlay(
								"StopClock",
								CFrame.new(1, 0.011, 109.5)
							)

						else

							AutoRefSystem.StopPlay(
								"StopClock",
								CFrame.new(1, 0.011, -109.5)
							)

						end
					end
				elseif result.Instance.Name == "TDZoneA"
					or result.Instance.Name == "TDZoneH" then

					pos = nextPos

				else

					local n = result.Normal

					-- Put football outside the surface
					pos = result.Position + n * radius

					-- Count bounce
					bounces += 1

					-- Reflect
					velocity = velocity - 2 * velocity:Dot(n) * n

					-- Decay
					velocity *= decay

					-- Ground
					if n.Y > 0.5 then

						local verticalSpeed = math.abs(velocity.Y)

						-- Slow enough to roll
						if verticalSpeed < 3 then

							velocity = Vector3.new(
								velocity.X,
								0,
								velocity.Z
							)

							-- Completely stopped
							if velocity.Magnitude < 3 then

								finished = true

								Football.Position = Vector3.new(
									pos.X,
									result.Position.Y + radius,
									pos.Z
								)

								Football.Anchored = true

								conn:Disconnect()
								return
							end

						else

							-- Tiny separation from floor
							velocity += n * 0.15

						end
					end

				end

			else

				pos = nextPos

			end

		end

		Football.Position = pos

		Football.CFrame *= CFrame.Angles(
			math.rad(7),
			0,
			math.rad(7)
		)

	end)
end
function fireBullet(origin, targetPos, xRot, yRot, zRot)
	warn("Firing Football")

	-- kill any previous sim instantly
	flightId += 1
	local myId = flightId
	ballLocked = true
	if activeFlight then
		activeFlight:Disconnect()
		activeFlight = nil
		Football.Anchored = false
	end

	Football.Anchored = false

	local startTime = tick()
	currDirection = (targetPos - origin).Unit
	local direction = currDirection
	 hasHit = false
	
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = {
		workspace.Kicking,
		workspace.Markers,
		workspace.Map.Props,
		workspace.Map.CutsceneCams,
		workspace.FieldLighting,
		workspace.Weather,
		workspace.Barrier,
		workspace.Field["Field Goals"].FGBrick,
		workspace.Field["Inside Field Markings"]

	}

	flyingSound:Play()
	warn("Here")
	activeFlight = RunService.Heartbeat:Connect(function()

		--  kill if they have been replace plz remember
		if myId ~= flightId then
			if activeFlight then activeFlight:Disconnect() end
			activeFlight = nil
			return
		end

		if hasHit or finished then return end

		local t = tick() - startTime

		if t > MAX_FLIGHT_TIME then
			activeFlight:Disconnect()
			activeFlight = nil
			ballLocked = false
			flyingSound:Stop()
			return
		end

		local newPos =
			origin +
			direction * BULLET_SPEED * t +
			Vector3.new(0, -0.5 * BULLET_GRAVITY * t^2, 0)



		local prevT = math.max(0, t - (1/60))
		local prevPos =
			origin +
			direction * BULLET_SPEED * prevT +
			Vector3.new(0, -0.5 * BULLET_GRAVITY * prevT^2, 0)

		-- pre-calc 4 the next position
		local nextPos = newPos

		-- raycast VERY first hit 
		local SKIN = Vector3.new(0, 1.4, 0)

		local rayResult = workspace:Raycast(
			prevPos + SKIN,
			(nextPos - prevPos),
			rayParams
		)

		if rayResult then
		
			Football.Position = rayResult.Position

			if rayResult.Instance.Parent:FindFirstChild("Humanoid") then
				warn("Player Hit")
				task.spawn(function()
					Tip:Play()
					wait(1)
					Tip:Stop()
				end)

			elseif rayResult.Instance.Parent.Name == "Field Goals"  then
				if rayResult.Instance.Name == "FGBrick" then
					warn("CUUD")
					return
				else
					warn("Doink")
					task.spawn(function()
						GoalPostHit:Play()
						wait(1)
						GoalPostHit:Stop()
					end)

				end



			else
				task.spawn(function()
					Tip:Play()
					wait(1)
					Tip:Stop()
				end)
				warn(rayResult.Instance.Name)
				warn(rayResult.Instance.Parent.Name)
			end
			warn("STOPPED")
			hasHit = true
			ballLocked = false
			activeFlight:Disconnect()
			activeFlight = nil
			flyingSound:Stop()
	
		end

		-- only move if its not a hti
		local safePos = nextPos 

		local rot = CFrame.Angles(
			math.rad(xRot),
			math.rad(yRot),
			math.rad(zRot)
		)

		Football.Position = safePos
		Football.CFrame *= rot 
		--warn(Football.CFrame.Rotation)
	end)
end





local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")

-- CREATE COLLISION GROUPS
pcall(function()
	PhysicsService:RegisterCollisionGroup("Football")
end)

pcall(function()
	PhysicsService:RegisterCollisionGroup("Players")
end)

-- Football does not physically collide with players
PhysicsService:CollisionGroupSetCollidable("Football", "Players", false)


-- PUT ALL PLAYER BODY PARTS IN PLAYERS COLLISION GROUP
local function SetPlayerCollisionGroup(character)

	for _, part in pairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CollisionGroup = "Players"
		end
	end

	-- Anything added later also gets the collision group
	character.DescendantAdded:Connect(function(part)
		if part:IsA("BasePart") then
			part.CollisionGroup = "Players"
		end
	end)

end


-- EXISTING PLAYERS
for _, plr in pairs(Players:GetPlayers()) do
	if plr.Character then
		SetPlayerCollisionGroup(plr.Character)
	end

	plr.CharacterAdded:Connect(function(character)
		SetPlayerCollisionGroup(character)
	end)
end


-- NEW PLAYERS
Players.PlayerAdded:Connect(function(plr)

	plr.CharacterAdded:Connect(function(character)
		SetPlayerCollisionGroup(character)
	end)

end)


-- PUT FOOTBALL IN FOOTBALL COLLISION GROUP
if Football:IsA("BasePart") then
	Football.CollisionGroup = "Football"
	Football.CanTouch = true
end

for _, part in pairs(Football:GetDescendants()) do
	if part:IsA("BasePart") then
		part.CollisionGroup = "Football"
		part.CanTouch = true
	end
end


for i,v in pairs(workspace.Field["Field Grass"]:GetChildren()) do
	if v.Name == "Actual Grass" then
		v.Touched:Connect(function(hit)
			if AutoRefSystem.MatchState.BallPass0YL then return end
			if hit.Parent:FindFirstChild("Humanoid") and hit.Parent:FindFirstChild("Football") then
				warn("Player with ball not in endzone")
				AutoRefSystem.MatchState.BallPass0YL = true
			elseif hit.Name == "Football" then
				warn("Ball Out of endzone, has passed line")
				AutoRefSystem.MatchState.BallPass0YL = true
			end
			
		end)
	end
end

-- FOOTBALL TOUCH SYSTEM
Football.Touched:Connect(function(hit)

	if tick() - lastTouchTime < TOUCH_COOLDOWN_TIME then
		return
	end
	warn(hit.Name)
	if hit.Name == "TDZoneA" or hit.Name == "TDZoneH" then return end
	--------------------------------------------------
	-- PART / GROUND / OOB DETECTION
	--------------------------------------------------

	local character = hit.Parent
	local humanoid = character and character:FindFirstChild("Humanoid")

	if not humanoid then

		-- FIELD GOAL
		if hit.Name == "FGBrick" then
			warn("ITS GOOD")
		end

		-- OUT OF BOUNDS
		if hit.Name == "OOBPart" or hit.Name == "Union" or hit.Name == "Side Piece" or hit.Name == "Endzone Piece" or hit.Name == "Outer Endzone Line" or hit.Name == "Inner Border" then
			
			
			warn("BALL IS OOB")
			catchable = false
		end
		
		

		-- Ground does nothing.
		-- Ball remains catchable.
		return
	end


	--------------------------------------------------
	-- PLAYER TOUCH
	--------------------------------------------------

	lastTouchTime = tick()

	warn(character.Name .. " touched ball")


	-- DO NOTHING IF FLIGHT SIMULATION IS ACTIVE
	if activeFlight then

		task.spawn(function()
			Tip:Play()
			task.wait(1)
			Tip:Stop()
		end)

		return
	end


	--------------------------------------------------
	-- CATCH LOGIC
	--------------------------------------------------

	if hit.Parent:FindFirstChild("Hitbox")
		and hit.Parent.Hitbox.CharacterValues.Catching.Value
		and catchable then
		local TouchBack 
		if ReplicatedStorage.GameValues.Kickoff.Value == true then
			warn("KICKOFF RECEIVED")
			
		end

		warn("Caught")

		catchable = false

		Football.Anchored = true
		Football.Transparency = 1

		local hl = Football:FindFirstChild("Highlight")

		if hl then
			hl.Enabled = false
		end


		-- REMOVE / REPLACE BALL
		if not character:FindFirstChild("Football") then

			Football.Position = Vector3.new(0, 0, 0)

			local NewBall = game.ServerStorage.Football:Clone()
			NewBall.Parent = character

			task.spawn(function()
				CatchSound:Play()
				task.wait(1)
				CatchSound:Stop()
			end)

		else
			warn("BALL ALREADY IN POSSESSION")
		end

		return

	else
		warn("Prob y it stopped")
	end


	--------------------------------------------------
	-- NON-CATCH TOUCH
	--------------------------------------------------

	if not catchable then
		return
	end

	task.spawn(function()
		Tip:Play()
		task.wait(1)
		Tip:Stop()
	end)

end)

local function KickBall(DISTANCE)
	local rad = math.rad(currentAngle1)
	Motion.Value = 0
	warn("This where kick at?")
	aiming = false
	rotateLeft = false
	rotateRight = false
	-- calculate offset
	local offset

	if poss == "Home" then
		offset = Vector3.new(
			(-math.sin(rad) * DISTANCE),
			0,
			(-math.cos(rad) * DISTANCE)
		)
	elseif poss == "Away" then
		offset = Vector3.new(
			(math.sin(rad) * DISTANCE),
			0,
			(math.cos(rad) * DISTANCE)
		)
	end
	con:Disconnect()

	local spawnPos = basePivot.Position + offset

	-- create part
	local part = Instance.new("Part")
	part.Size = Vector3.new(1,1,1)
	part.Anchored = true
	part.Color = Color3.new(1,0,0)
	part.Material = Enum.Material.Neon
	part.Position = spawnPos
	part.Parent = workspace
	if tweenin == false then
		tweenin = true
		print(spawnPos.X)
		local dx1 = spawnPos.X - KickCam.Position.X
		local dz1 = spawnPos.Z - KickCam.Position.Z

		local angielie = math.atan2(dz1, dx1)

		local newCframe =
			CFrame.new(KickCam.Position) *
			CFrame.Angles(0, -angielie + math.rad(-90), 0)

		TweenService:Create(
			KickCam,
			TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			{CFrame = newCframe}
		):Play()

		print(spawnPos)
		warn("AHHHH")
	else return end
	warn("fye")
	warn("Checkpoint6")

	--fireBullet( ,,  30, 0, 5)
	StartProjectile(
		workspace.Kicking.Foot.Position,
		(part.Position + Vector3.new(0,200,0)) - workspace.Kicking.Foot.Position,
		DISTANCE,   -- speed
		50,   -- gravity
		4,    -- max bounces
		0.4  -- decay
	)
	warn(DISTANCE)
	task.spawn(function()
		wait(5)
		GameTest()
	end)

end
local PowerMeter = game.Workspace.Kicking.ArrowModel:WaitForChild("Arrow").SurfaceGui.Meter
local offset =  0.07
local max = -.123
local upvel = .3
local goingup = true
local TapHold = false
--TapHold false is when automatic goes up tap to stop true to hold
local function OffsetToPower(offset)

	local minOffset = -0.123
	local maxOffset = 0.07

	-- normalize (0 → 1)
	local alpha = (offset - minOffset) / (maxOffset - minOffset)

	-- flip so lower offset = higher power
	alpha = 1 - alpha

	-- curve (optional boost)
	alpha = alpha ^ 1.5

	-- map to power range
	local power = 40 + (120 - 40) * alpha

	return power
end

local function StopMovement()
	warn(KickingStatus)
	warn("Testingthis")
	print(motionTween)
	warn(connection1)
	if KickingStatus == "Idle"  then return end
	--if connection1 ~= nil then return end
	if not motionTween  then 
		KickingStatus = "Kicking"
		motionTween = TweenService:Create(
			Motion,
			TweenInfo.new(.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ Value = 0 }
		)
		motionTween:Play()
		motionTween.Completed:Wait()
		warn("HERECHECKPOINT?1")

		if currentAngle > 82.7 and currentAngle < 97 then
			result = "Good" -- green

		elseif (currentAngle > 97 and currentAngle < 113) or (currentAngle > 63 and currentAngle < 82.7) then
			result = "Alr" -- yellow

		elseif (currentAngle > 113 and currentAngle < 130) or (currentAngle > 45.5 and currentAngle < 63) then
			result = "Ehh" -- orange

		elseif (currentAngle > 130 and currentAngle < 150) or (currentAngle > 30 and currentAngle < 45.5) then
			result = "Hn" -- red

		end


		local accuracy = math.clamp(1 - (math.abs(currentAngle - 90) / 60), 0, 1)
		local curve = (1 - accuracy) ^ 1.1
		print(accuracy)

		local maxMiss =  55
		print(curve)

		local missRange = curve * maxMiss
		--print(missRange)

		missMin = -missRange
		missMax = missRange

		local missAngle = math.random(missMin * 100, missMax * 100) / 100

		currentAngle1 += missAngle
		aiming = false

		if TapHold then

		else
			warn("Checkpoint1")


			PowerMeter.UIGradient.Enabled = true
			PowerMeter.Image = "rbxassetid://93109826060315"
			PowerMeter.ImageColor3 = Color3.new(1,1,1)
			warn("Checkpoint2")
			warn(goingup)
			warn(offset)
			warn(upvel)
			flyingSound:Play()
			connection1 = RunService.Heartbeat:Connect(function(dt)



				if goingup then
					
					offset -= upvel * dt
					
					upvel += offset / 30
					warn(upvel)
					warn("Checkpoint3")

					-- offset 
					-- minoffset == .07 , maxoffset == -.123
					-- pOWER BETWEEN 0.75 AND -0.123 , .7 the lower -0.123 the highest

					if offset <= max then
						warn("Checkpoint4")
						upvel = .65
						goingup = false
						connection1:Disconnect()
						connection1 = nil


						PowerMeter.UIGradient.Enabled = false
						PowerMeter.Parent.RedMeter.ImageTransparency = 0
						PowerMeter.ImageTransparency = 1

						local cnt = 0
						local times = 0
						local dir = "right"
						local chosenkick = math.random(1, 3)
						local kicked = false
						while true do
							warn("Checkpoint5")
							if times == 1 and not kicked then
								warn("Dih one")
								local pwr = math.random(0,80)
								KickBall(60)
								kicked = true
							end
							if times == 4 then break end
							if dir == "right" then
								currentAngle1 += rotateSpeed * .05
							elseif dir == "left" then
								currentAngle1 -= rotateSpeed * .05
							end
							cnt += 1
							model:PivotTo(basePivot * CFrame.Angles(0, math.rad(currentAngle1), 0))
							if cnt >= math.random(5,8) then
								if dir == "right" then
									dir = "left"
								elseif dir == "left" then
									dir = "right"
								end
								cnt = 0
								times += 1
							end

							wait()
						end

					end

					PowerMeter.UIGradient.Offset = Vector2.new(0, offset)




				end
			end)
		end

	else
		warn("HEREE???")
		if connection1 ~= nil then 
			connection1:Disconnect()
			connection1 = nil

			warn("Hn Dih one")
			local pwr = OffsetToPower(offset)
			
			warn(pwr)
			KickBall(pwr)
			print(offset)
		end



		-- power

	end





	--[[speed = 5
	Motion.Value = .1
	motionTween = nil]]
	--Marker:Destroy()
end




RemoteEvent.onServerEvent:Connect(function(player : Player, action, arg1)



	--if Kicker == nil then warn("Not Here") return end

	if player.UserId ~= Kicker then return end
	warn("Worked")
	if action == "StopMovement" then

		StopMovement()
	else
		warn("Worked2")
		if aiming then
			if action == "Right" then
				if arg1 == true then
					rotateRight = true
				elseif arg1 == false then
					rotateRight = false
				end
			elseif action == "Left" then
				if arg1 == true then
					rotateLeft = true
				elseif arg1 == false then
					rotateLeft = false
				end
			end
			print("Turned " .. action .. " " .. tostring(arg1))
		end
	end
end)

print("YRAA")


StartKickOff = function(YardLine , Possession)

	warn(Kicker)

	if Kicker == nil then print("No kicker new kicker") return end
	poss = Possession
	BULLET_SPEED = 90
	BULLET_GRAVITY = 50
	catchable = true
	warn("starting")
	warn(YardLine)
	offset =  0.07
	goingup = true
	tweenin = false
	max = -.123
--// We will change this apon distance
	upvel = .2
	finished = false
	if activeFlight then
		activeFlight:Disconnect()
		activeFlight = nil
	end
	if con then
		con:Disconnect()
		con = nil
	end
	flightId = 0
	bounceCount = 0
	PowerMeter.Parent.RedMeter.ImageTransparency = 1
	Fldr.ArrowModel.Arrow.SurfaceGui.Meter.UIGradient.Offset = Vector2.new(0, 0.07)
	Fldr.ArrowModel.Arrow.SurfaceGui.Meter.UIGradient.Enabled = true
	motionTween = nil
	local randomz = math.random(-230 , -100)
	Football.CFrame = CFrame.new(1.192, 1.355, -36.275) * CFrame.Angles(math.rad(0), math.rad(0), math.rad(90))
	warn("It's " .. Possession .. "'s Ball!")
	if Possession == "Home" then
		Fldr.ArrowModel:PivotTo(CFrame.new(-50.501, 94.33, -217.045) * CFrame.Angles(0,-90, -45))
		minAngle = math.rad(30)
		maxAngle = math.rad(147)
		con = RunService.Heartbeat:Connect(function(dt)
			t += dt * speed * Motion.Value

			local alpha = (math.sin(t) + 1) / 2
			local angle = math.rad(30) + (maxAngle - minAngle) * alpha

			local offsetX = -math.cos(angle) * radius
			local offsetZ = -math.sin(angle) * radius

			cursor.Position = origin.Position + Vector3.new(offsetX, 0, offsetZ)

			dx = cursor.Position.X - origin.Position.X
			dz = cursor.Position.Z - origin.Position.Z
			local worldAngle = math.deg(-math.atan2(dz, dx))

			TweenRotation(worldAngle)

			currentAngle = math.deg(angle)

			if aiming then 
				if rotateLeft then
					currentAngle1 += rotateSpeed * .01
				elseif rotateRight then
					currentAngle1 -= rotateSpeed * .01
				end

				-- clamp the angle
				currentAngle1 = math.clamp(currentAngle1, MIN_ANGLE, MAX_ANGLE)

				-- apply rotation around pivot
				model:PivotTo(
					basePivot * CFrame.Angles(0, math.rad(currentAngle1), 0)
				)

			end

		end)

		cursor = workspace:WaitForChild("Kicking"):WaitForChild("Cursor")
		origin = workspace:WaitForChild("Kicking"):WaitForChild("Origin")

		Fldr.ArrowModel.Arrow.Position = Foot.Position - Vector3.new(-1.1366806030273438, -6.8563232421875, 0.4571685791015625)
		Fldr.ArrowModel.Arrow.Orientation = Vector3.new(Fldr.ArrowModel.Arrow.Orientation.X , (90 - 180) , Fldr.ArrowModel.Arrow.Orientation.Z)
		Back.Position = Foot.Position - Vector3.new(-0.8175430297851562, -1.6601409912109375, -7.942230224609375 )
		Back.Orientation = Vector3.new(Back.Orientation.X , (90.588 - 180) , Back.Orientation.Z)
		Cursor.Position = Foot.Position - Vector3.new(-3.9219284057617188, -0.11141204833984375, -14.474777221679688)
		Kick.Position = Foot.Position - Vector3.new(-0.8820838928222656, -0.11141204833984375, -10.7955322265625)
		Origin.Position = Foot.Position - Vector3.new(-0.17028427124023438, -3.366790771484375, -16.003005981445312)
		Origin.Orientation = Vector3.new(Origin.Orientation.X , (90.588 - 180) , Origin.Orientation.Z)
		warn("Placed Cam")
		workspace.Cam.Position = Foot.Position - Vector3.new(-0.8859519958496094, -31.65447235107422, -48.14179992675781)
		workspace.Cam.Orientation = Vector3.new(-19.054000854492188, .026, -0.006000000052154064)
		warn(workspace.Cam.Orientation)
		if Kicker then
			warn("Kicker is " .. Kicker)
			local KickerPlr = game.Players:GetPlayerByUserId(Kicker)
			local IsKickerIn = KickerPlr or nil
			warn(IsKickerIn)
			if IsKickerIn then
				RemoteEvent:FireClient(KickerPlr, "StartKick")
			else
				warn("Kicker is not in game, pick another")

				wait(10)
				StartKickOff(20, "Home")
			end

		end


		wait(4)
		StartAim()
		Motion.Value = 1
		print(Motion.Value)

	elseif Possession == "Away" then
		minAngle = math.rad(30 - 180)
		maxAngle = math.rad(147 - 180)
		con = RunService.Heartbeat:Connect(function(dt)
			t += dt * speed * Motion.Value

			local alpha = (math.sin(t) + 1) / 2
			local angle = math.rad(30) + (maxAngle - minAngle) * alpha

			local offsetX = math.cos(angle) * radius
			local offsetZ = math.sin(angle) * radius

			cursor.Position = origin.Position + Vector3.new(offsetX, 0, offsetZ)

			dx = cursor.Position.X - origin.Position.X
			dz = cursor.Position.Z - origin.Position.Z
			local worldAngle = math.deg(-math.atan2(dz, dx))

			TweenRotation(worldAngle)

			currentAngle = math.deg(angle)
			
			if aiming then
				if rotateLeft then
					currentAngle1 += rotateSpeed * .01
				elseif rotateRight then
					currentAngle1 -= rotateSpeed * .01
				end

				-- clamp the angle
				currentAngle1 = math.clamp(currentAngle1, MIN_ANGLE, MAX_ANGLE)

				-- apply rotation around pivot
				model:PivotTo(
					basePivot * CFrame.Angles(0, math.rad(currentAngle1), 0)
				)

			end

		end)

		cursor = workspace:WaitForChild("Kicking"):WaitForChild("Cursor")
		origin = workspace:WaitForChild("Kicking"):WaitForChild("Origin")

		Fldr.ArrowModel.Arrow.Position = Foot.Position - Vector3.new(1.1366806030273438, -6.8563232421875, -0.4571685791015625)
		Fldr.ArrowModel.Arrow.Orientation = Vector3.new(Fldr.ArrowModel.Arrow.Orientation.X , (90) , Fldr.ArrowModel.Arrow.Orientation.Z)
		Back.Position = Foot.Position - Vector3.new(0.8175430297851562, -1.6601409912109375, 7.942230224609375 )
		Back.Orientation = Vector3.new(Back.Orientation.X , 90.588 , Back.Orientation.Z)
		Cursor.Position = Foot.Position - Vector3.new(-3.9219284057617188, -0.11141204833984375, -14.474777221679688)
		Kick.Position = Foot.Position - Vector3.new(0.8820838928222656, -0.11141204833984375, 10.7955322265625)

		Origin.Position = Foot.Position - Vector3.new(0.17028427124023438, -3.366790771484375, 16.003005981445312)
		Origin.Orientation = Vector3.new(Origin.Orientation.X , 90.588 , Origin.Orientation.Z)
		workspace.Cam.Position = Foot.Position - Vector3.new(0.8859519958496094, -31.65447235107422, 48.14179992675781)

		workspace.Cam.Orientation = Vector3.new(workspace.Cam.Orientation.X, -179.974, workspace.Cam.Orientation.Z)  
		warn("Kicker is " .. Kicker)
		RemoteEvent:FireClient(game.Players[Kicker], "StartKick")


		wait(4)
		StartAim()
		Motion.Value = 1
		print(Motion.Value)
	end

end

--StartKickOff(20, "Home")



local randspeed = math.random(100,115)



local GameTee = workspace.Map.Stadium["KSW Kicking Net V1"].GameTee
local function KickOffKick(poss)

	TweenService:Create(
		GameTee,
		TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut),
		{Transparency = 0}
	):Play()

	Football.Transparency = 0

	TweenService:Create(
		Football,
		TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut),
		{Transparency = 0}
	):Play()

	AutoRefSystem.MatchState.BallPass0YL = true

	local hl = Football:FindFirstChild("Highlight")

	if hl then
		hl.Enabled = false
	end

	--------------------------------------------------
	-- AWAY KICKOFF
	--------------------------------------------------

	if poss == "Home" then
		task.spawn(function()
			
			ReplicatedStorage.GameValues.HomePossession.Value = false
		end)
		Football.CFrame =
			CFrame.new(1.587, 1.503, -36.512)
			* CFrame.Angles(0, 0, math.rad(101.429))

		GameTee.CFrame =
			CFrame.new(1.934, 0.749, -36.516)
			* CFrame.Angles(
				math.rad(87.845),
				0,
				math.rad(90)
			)

		BULLET_SPEED = 70
		BULLET_GRAVITY = 20
		catchable = true

		local RandomG = math.random(25, 40)

		task.wait(3)

		if hl then
			hl.Enabled = true
		end
		Football.Punt:Play()
		StartProjectile(
			Vector3.new(1.587, 1.503, -36.512),
			Vector3.new(1.488, 0.341, -41.111)
				+ Vector3.new(-35, 100.10887908935547, 150.65408325195312),
			90,
			RandomG,
			5,
			0.4
		)
		game.ReplicatedStorage.GameValues.PlayLive.Value = true
		task.wait(3)

		TweenService:Create(
			GameTee,
			TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut),
			{Transparency = 1}
		):Play()

	--------------------------------------------------
	-- HOME KICKOFF
	--------------------------------------------------

	elseif poss == "Away" then
		task.spawn(function()
			
			ReplicatedStorage.GameValues.HomePossession.Value = true
		end)
		Football.CFrame =
			CFrame.new(1.587, 1.503, 36.472)
			* CFrame.Angles(0, 0, math.rad(101.429))

		GameTee.CFrame =
			CFrame.new(1.934, 0.749, 36.467)
			* CFrame.Angles(
				math.rad(87.845),
				0,
				math.rad(90)
			)

		BULLET_SPEED = 70
		BULLET_GRAVITY = 20
		catchable = true

		local RandomG = math.random(25, 40)

		task.wait(3)

		if hl then
			hl.Enabled = true
		end
		Football.Punt:Play()
		StartProjectile(
			Vector3.new(1.587, 1.503, 36.472),
			Vector3.new(1.488, 0.341, 40.064)
				+ Vector3.new(-35, 100.109, -153.252),
			90,
			RandomG,
			5,
			0.4
		)
		game.ReplicatedStorage.GameValues.PlayLive.Value = true
		task.wait(3)

		TweenService:Create(
			GameTee,
			TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut),
			{Transparency = 1}
		):Play()
	end
end

game.ServerScriptService.MainScript.ServerEvent.Event:Connect(function(action, arg1)
	if action == "KickOff" then
		if arg1 == "Home" then
			KickOffKick("Home")
		elseif arg1 == "Away" then
			KickOffKick("Away")
		
		end
	end
end)
