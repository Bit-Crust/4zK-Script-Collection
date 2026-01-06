function JetpackScript:StartScript()
	self.fuelCount = 10;	--1 = one full, continuous jetpack blast
end
function JetpackScript:UpdateScript()

	for actor in MovableMan.Actors do
		if IsAHuman(actor) and ToAHuman(actor).Jetpack and actor.Status ~= Actor.DYING then
			local human = ToAHuman(actor);

			if not human:NumberValueExists("JetTimeTotal") then

				human:SetNumberValue("JetTimeTotal", 1);
				human.JetTimeTotal = human.JetTimeTotal * self.fuelCount;
				human.JetTimeLeft = human.JetTimeTotal;
				human:SetNumberValue("JetTimeLeft", human.JetTimeLeft);

			elseif human.Jetpack:IsEmitting() then
				human:SetNumberValue("JetTimeLeft", (human:IsPlayerControlled() and human.JetTimeLeft or (human:GetNumberValue("JetTimeLeft") + human.JetTimeLeft) * 0.5));
			end
			human.JetTimeLeft = human:GetNumberValue("JetTimeLeft");

			if human.JetTimeLeft <= 0 then
				local jetpack = ToAEmitter(human.Jetpack);
				--human.Jetpack.ToDelete = true;
				human:RemoveAttachable(jetpack, true, true);
				--Create a "gib" particle in order to add velocity to the detaching jetpack
				--local jetpack = CreateAEmitter(human.Jetpack:GetModuleAndPresetName());
				--jetpack.Pos = human.Jetpack.Pos;
				--jetpack.RotAngle = human.Jetpack.RotAngle;
				--jetpack.HFlipped = human.Jetpack.HFlipped;
				
				jetpack.Vel = human.Vel - Vector(math.sqrt(jetpack.Radius), -math.sqrt(jetpack.Radius) * 0.5):RadRotate(human.RotAngle) * human.FlipFactor;
				jetpack.AngularVel = jetpack.AngularVel * 0.5 - human.FlipFactor;

				jetpack.PinStrength = 0;
				jetpack.Mass = jetpack.Radius;

				jetpack.HitsMOs = false;
				jetpack.GetsHitByMOs = false;
				
				--MovableMan:AddParticle(jetpack);
				ToAEmitter(jetpack):EnableEmission(false);
			end
		end
	end
end