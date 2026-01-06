function DoubleDamageScript:StartScript()
	self.multiplier = 2;
end
function DoubleDamageScript:UpdateScript()
	for actor in MovableMan.Actors do
		if not actor:NumberValueExists("DoubleDamageScript") then
			self:DeployEffect(actor);
			for item in actor.Inventory do
				if IsActor(item) then
					self:DeployEffect(ToActor(item));
				end
			end
		end
	end
end
function DoubleDamageScript:DeployEffect(actor)
	actor:SetNumberValue("DoubleDamageScript", 1)
	actor.DamageMultiplier = actor.DamageMultiplier * self.multiplier;
	for limb in actor.Attachables do
		limb.DamageMultiplier = limb.DamageMultiplier * self.multiplier;
	end
end