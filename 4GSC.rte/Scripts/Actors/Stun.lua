function StunScript:StartScript()
	self.damage = 0.5;
	self.carryCap = 0.5;
	self.massEffectPreset = ToMOSParticle(PresetMan:GetPreset("MOSParticle", "Overweight Indicator", "4GSC.rte"));
end

function StunScript:UpdateScript()
	for actor in MovableMan.Actors do
		if IsAHuman(actor) and actor.Health > 0 then
			local human = ToAHuman(actor);
			local jetpack = human.Jetpack;

			if jetpack.JetTimeLeft < 1 then
				human.Status = Actor.UNSTABLE;
			end

			if human.Health < human.PrevHealth * self.damage and math.random() > human.Health / human.MaxHealth then
				human.Status = Actor.UNSTABLE;
				human.AngularVel = human.AngularVel * 1.5 - human.Vel.X * math.sqrt(human.Vel.Magnitude);
			end

			local legSupportFactor = 1.0;

			if not human.FGLeg or not human.BGLeg then
				legSupportFactor = 0.7;

				if not human:NumberValueExists("DeLegged") then
					human:SetLimbPathTravelSpeed(1, human:GetLimbPathTravelSpeed(1) * 0.5);
					human:SetLimbPathPushForce(1, human:GetLimbPathPushForce(1) * 0.7);
					human:SetNumberValue("DeLegged", 1);
				end
			else
				if human:NumberValueExists("DeLegged") then
					human:SetLimbPathTravelSpeed(1, human:GetLimbPathTravelSpeed(1) / 0.5);
					human:SetLimbPathPushForce(1, human:GetLimbPathPushForce(1) / 0.7);
					human:RemoveNumberValue("DeLegged");
				end
			end

			if not (human.FGLeg or human.BGLeg) then
				human:GetController():SetState(Controller.BODY_CROUCH, true);
			end

			if not human:NumberValueExists("MaxMass") then
				if human.MaxInventoryMass > 0 then
					human:SetNumberValue("MaxMass", human.MaxInventoryMass);
				else
					local mass = human.InventoryMass;

					if human.EquippedItem then
						mass = mass + human.EquippedItem.Mass;
					end

					if human.EquippedBGItem then
						mass = mass + human.EquippedBGItem.Mass;
					end

					human:SetNumberValue("MaxMass", math.abs((human.Mass - mass) * (1 + self.carryCap)) + 1);
				end
			end

			local effectiveMaxMass = human:GetNumberValue("MaxMass") * legSupportFactor;

			if human.Mass > effectiveMaxMass then
				local chances = (human.Mass / effectiveMaxMass - 1) * 0.016;

				if math.random() < chances then
					human.Status = Actor.UNSTABLE;
				end

				if human:IsPlayerControlled() then
					PrimitiveMan:DrawBitmapPrimitive(human.AboveHUDPos, self.massEffectPreset, 0, 0);
				end
			end
		end
	end
end
