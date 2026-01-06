function JetpackScript:StartScript()
	self.fuelCount = 10;
end

function JetpackScript:EndScript()
	for actor in MovableMan.Actors do
		if IsAHuman(actor) and actor.Status ~= Actor.DYING then
			local human = ToAHuman(actor);
			local jetpack = human.Jetpack;

			if jetpack and jetpack:NumberValueExists("JetpackScript") then
				local affectedFuelMod = jetpack:GetNumberValue("JetpackScript_jetTimeTotalProportionIncrease") + 1;
				jetpack.JetTimeTotal = jetpack.JetTimeTotal / affectedFuelMod;
				jetpack:RemoveNumberValue("JetpackScript");
				jetpack:RemoveNumberValue("JetpackScript_jetTimeTotalProportionIncrease");
				jetpack:RemoveNumberValue("JetpackScript_jetTimeLeft");
			end
		end
	end
end

function JetpackScript:UpdateScript()
	for actor in MovableMan.Actors do
		if IsAHuman(actor) and actor.Status ~= Actor.DYING then
			local human = ToAHuman(actor);
			local jetpack = human.Jetpack;

			if jetpack then
				if not jetpack:NumberValueExists("JetpackScript") then
					jetpack:SetNumberValue("JetpackScript", 1);
					jetpack.JetTimeTotal = jetpack.JetTimeTotal * self.fuelCount;
					jetpack:SetNumberValue("JetpackScript_jetTimeTotalProportionIncrease", self.fuelCount - 1);
					jetpack.JetTimeLeft = jetpack.JetTimeTotal;
					jetpack:SetNumberValue("JetpackScript_jetTimeLeft", jetpack.JetTimeLeft);
				elseif jetpack:IsEmitting() then
					local jetTimeLeft = jetpack.JetTimeLeft;

					if not human:IsPlayerControlled() then
						jetTimeLeft = (jetTimeLeft + jetpack:GetNumberValue("JetpackScript_jetTimeLeft")) / 2
					end

					jetpack:SetNumberValue("JetpackScript_jetTimeLeft", jetTimeLeft);
				end
				
				jetpack.JetTimeLeft = jetpack:GetNumberValue("JetpackScript_jetTimeLeft");
				
				if jetpack.JetTimeLeft <= 250 * (jetpack.AdjustsThrottleForWeight and jetpack.ThrottleFactor or 1) then
					local removedJetpack = human:RemoveAttachable(jetpack);

					if removedJetpack then
						local sceneJetpack = ToAEJetpack(removedJetpack);
						local sqrtRadius = math.sqrt(sceneJetpack.Radius);
						sceneJetpack.Vel = human.Vel - Vector(sqrtRadius, -sqrtRadius * 0.5):RadRotate(human.RotAngle) * human.FlipFactor;
						sceneJetpack.AngularVel = sceneJetpack.AngularVel * 0.5 - human.FlipFactor;
						sceneJetpack.PinStrength = 0;
						sceneJetpack.Mass = sceneJetpack.Radius;
						sceneJetpack.HitsMOs = false;
						sceneJetpack.GetsHitByMOs = false;
						sceneJetpack:EnableEmission(false);
						SceneMan:AddParticle(sceneJetpack);
					end
				end
			end
		end
	end
end
