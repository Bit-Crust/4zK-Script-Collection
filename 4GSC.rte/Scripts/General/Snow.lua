function SnowingScript:StartScript()
	self.snowCount = 4;		-- how many snowflakes to spawn every update (per player)
	-- more snow = more lag
	self.snowTimer = Timer();
	self.snowBallTimer = Timer();
end
function SnowingScript:UpdateScript()
	if self.snowTimer:IsPastSimMS(100) then
		for player = Activity.PLAYER_1, Activity.MAXPLAYERCOUNT - 1 do
			if ActivityMan:GetActivity():PlayerHuman(player) then
				-- this script is a bit flukey since it stacks over each player-controlled actor, but oh well...
				local scrollTarget = CameraMan:GetScrollTarget(ActivityMan:GetActivity():ScreenOfPlayer(player));
				for i = 1, self.snowCount do
					local part = CreateMOPixel("Snowflake " .. math.random(3));
					part.Pos = Vector(scrollTarget.X + math.random(-FrameMan.PlayerScreenWidth, FrameMan.PlayerScreenWidth) * 0.75, -10);
					part.Vel = Vector(RangeRand(-1, 1), 10);
					part.Lifetime = SceneMan.SceneHeight * RangeRand(9, 11) * (scrollTarget.Y/SceneMan.SceneHeight);
					part.Sharpness = part.Sharpness + part.Material.StructuralIntegrity * math.random();
					MovableMan:AddParticle(part);
				end
			end
		end
		if self.snowBallTimer:IsPastSimMS(1000) then
			self.snowBallTimer:Reset();
			for actor in MovableMan.Actors do
				if IsAHuman(actor) and actor.Status == Actor.STABLE and not actor:HasObject("Snowball") then
					actor:AddInventoryItem(CreateTDExplosive("Snowball", "4GSC.rte"));
				end
			end
		end
	end
end