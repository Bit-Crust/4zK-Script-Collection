function RainScript:StartScript()
	local var = {};

	var.rainCount = 6;
	var.windIncrement = 1;
	var.windStrength = 10;

	self.var = var;
end

function RainScript:UpdateScript()
	local var = self.var;

	local windIncrement = var.windIncrement + RangeRand(-0.1, 0.1) * math.random();
	local windPush = math.sin(windIncrement) * var.windStrength;
	local sceneWidth = SceneMan.SceneWidth;
	local sceneHeight = SceneMan.SceneHeight;
	local dropPreset = ToMOPixel(PresetMan:GetPreset("MOPixel", "Drop Rain", "4GSC.rte"));

	for i = 1, var.rainCount * sceneWidth / 640 do
		local part = dropPreset:Clone();

		if part then
			part.Pos = Vector(RangeRand(0, sceneWidth), -30);
			part.Vel = Vector(RangeRand(-1, 1) + windPush, math.random(20, 40));
			part.Lifetime = sceneHeight * RangeRand(1.7, 2.3);
			part.Sharpness = part.Sharpness + part.Material.StructuralIntegrity * math.random();
			MovableMan:AddParticle(part);
		end
	end

	var.windIncrement = windIncrement;
end
