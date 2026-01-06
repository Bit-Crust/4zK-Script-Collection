function EnvironmentScript:StartScript()
	self.activity = ToGameActivity(ActivityMan:GetActivity());
	
	self.checkTimer = Timer();
	self.checkTimer:SetSimTimeLimitMS(1000);
	
	self.fleshOnScene = {};
	self.grassOnScene = {};
end
function EnvironmentScript:UpdateScript()
	if self.checkTimer:IsPastSimTimeLimit() then
		self.checkTimer:Reset();
		local skipPx = 10;
		local checkPos = SceneMan:MovePointToGround(Vector(math.random(SceneMan.SceneWidth), 0), 0, skipPx);
		--local checkPos = Vector();
		--local distance = SceneMan:CastObstacleRay(Vector(math.random(SceneMan.SceneWidth), 0), Vector(0, SceneMan.SceneHeight), checkPos, Vector(), rte.NoMOID, Activity.TEAM_NONE, rte.airID, 10);
		local materialID = SceneMan:GetTerrMatter(checkPos.X, checkPos.Y);
		local grassOdds = 0;
		local abovePos = checkPos - Vector(0, skipPx);
		if string.find(materialID.PresetName, "Flesh") then
			local fly = CreateMOPixel("Fly", "4GSC.rte");
			fly.Pos = abovePos;
			MovableMan:AddParticle(fly);
			grassOdds = 0.1;
			
			self.fleshOnScene[#self.fleshOnScene + 1] = checkPos;
		else
			if materialID.PresetName == "Topsoil" then
				grassOdds = 1;
			elseif materialID.PresetName == "Grass" then
				grassOdds = 0.8;
			elseif materialID.PresetName == "Vegetation" then
				grassOdds = 0.6;
			elseif materialID.PresetName == "Earth" then
				grassOdds = 0.4;
			elseif materialID.PresetName == "Dense Earth" then
				grassOdds = 0.2;
			elseif materialID.PresetName == "Stone" then
				grassOdds = 0.1;
			end
		end
		if math.random() < grassOdds then
			local grassPos = abovePos;
			local getTerrain = SceneMan:CastStrengthRay(abovePos, Vector(0, skipPx), 0, abovePos, 0, rte.airID, false);

			local grass = CreateMOPixel("Grass", "4GSC.rte");
			grass.Pos = grassPos;
			MovableMan:AddParticle(grass);
			
			self.grassOnScene[#self.grassOnScene + 1] = grassPos;
		end
	end
end