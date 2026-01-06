function SnowingScript:StartScript()
	local var = {};

	var.snowCount = 3;
	var.snowBallTimer = Timer();

	self.var = var;
end

function SnowingScript:UpdateScript()
	local var = self.var;
	local sceneWidth = SceneMan.SceneWidth;
	local sceneHeight = SceneMan.SceneHeight;
	local flakePresets = {};

	for i = 1, 3 do
		table.insert(flakePresets, ToMOPixel(PresetMan:GetPreset("MOPixel", "Snowflake " .. i, "4GSC.rte")));
	end

	for i = 1, var.snowCount * sceneWidth / 640 do
		local part = flakePresets[math.random(3)]:Clone();

		if part then
			part.Pos = Vector(RangeRand(0, sceneWidth), -10);
			part.Vel = Vector(RangeRand(-1, 1), 10);
			part.Lifetime = sceneHeight * RangeRand(9, 11);
			part.Sharpness = part.Sharpness + part.Material.StructuralIntegrity * math.random();
			MovableMan:AddParticle(part);
		end
	end

	local snowTimer = var.snowBallTimer;

	if snowTimer:IsPastSimMS(1000) then
		snowTimer:Reset();
		local snowBallPreset = ToTDExplosive(PresetMan:GetPreset("TDExplosive", "Snowball", "4GSC.rte"));

		for actor in MovableMan.Actors do
			if IsAHuman(actor) and actor.Status == Actor.STABLE and not actor:HasObject("Snowball") then
				actor:AddInventoryItem(snowBallPreset:Clone());
			end
		end
	end
end
