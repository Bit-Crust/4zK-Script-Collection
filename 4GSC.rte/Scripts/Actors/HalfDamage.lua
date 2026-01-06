function HalfDamageScript:StartScript()
	self.multiplier = 0.5;
end
function HalfDamageScript:UpdateScript()
	for actor in MovableMan.Actors do
		if IsActor(actor) and not actor:NumberValueExists("HalfDamageScript") then
			actor:SetNumberValue("HalfDamageScript", 1)
			actor.DamageMultiplier = actor.DamageMultiplier * self.multiplier;
			if IsAHuman(actor) then
				local human = ToAHuman(actor);
				local parts = {human.Head, human.FGArm, human.BGArm, human.FGLeg, human.BGLeg};
				for i = 1, #parts do
					local limb = parts[i];
					if limb then
						limb.DamageMultiplier = limb.DamageMultiplier * self.multiplier;
					end
				end
			elseif IsACrab(actor) then
				local crab = ToACrab(actor);
				local parts = {crab.Turret, crab.RFGLeg, crab.RBGLeg, crab.LFGLeg, crab.LBGLeg};
				for i = 1, #parts do
					local limb = parts[i];
					if limb then
						limb.DamageMultiplier = limb.DamageMultiplier * self.multiplier;
					end
				end
			end
		end
	end
end