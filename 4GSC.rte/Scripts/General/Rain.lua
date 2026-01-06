function RainScript:StartScript()
	self.rainCount = 4;	
	self.rainTimer = Timer();
	self.windIncrement = 1;
	self.windStrength = 10;
end
function RainScript:UpdateScript()
	if self.rainTimer:IsPastSimMS(100) then
		self.windIncrement = self.windIncrement + RangeRand(-0.1, 0.1) * math.random();
		for player = Activity.PLAYER_1, Activity.MAXPLAYERCOUNT - 1 do
			if ActivityMan:GetActivity():PlayerHuman(player) then
				-- this script is a bit flukey since it stacks over each player-controlled actor, but oh well...
				local scrollTarget = CameraMan:GetScrollTarget(ActivityMan:GetActivity():ScreenOfPlayer(player));
				for i = 1, self.rainCount do
					local part = CreateMOPixel("Drop Rain");
					part.Pos = Vector(scrollTarget.X + math.random(-FrameMan.PlayerScreenWidth, FrameMan.PlayerScreenWidth) * 0.75, -30);
					part.Vel = Vector(RangeRand(-1, 1) + (math.sin(self.windIncrement) * self.windStrength), math.random(20, 40));
					part.Lifetime = SceneMan.SceneHeight * RangeRand(1.7, 2.3) * (scrollTarget.Y/SceneMan.SceneHeight);
					part.Sharpness = part.Sharpness + part.Material.StructuralIntegrity * math.random();
					MovableMan:AddParticle(part);
				end
			end
		end
	end
end