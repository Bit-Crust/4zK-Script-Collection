function ThrowDistanceScript:StartScript()
	self.multiplier = 1.3;	-- technically not double but it still flies hella far
end
function ThrowDistanceScript:UpdateScript()
	for actor in MovableMan.Actors do
		if IsAHuman(actor) then
			local mo = ToAHuman(actor).EquippedItem;
			if mo and IsTDExplosive(mo) then
				local nade = ToTDExplosive(mo);
				if not nade:NumberValueExists("ThrowDistanceScript") then
					nade.MaxThrowVel = nade.MaxThrowVel * self.multiplier;
					nade.MinThrowVel = nade.MinThrowVel * self.multiplier;
					nade:SetNumberValue("ThrowDistanceScript", 1);
				end
			end
		end
	end
end