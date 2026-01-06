function RegenUnitsScript:StartScript()
	self.regenTimer = Timer();
	self.regenTimer:SetSimTimeLimitMS(2000);
end
function RegenUnitsScript:UpdateScript()
	if self.regenTimer:IsPastSimTimeLimit() then
		for actor in MovableMan.Actors do
			if actor.WoundCount > 0 then
				actor:RemoveWounds(1, true, false, false);
			elseif actor.Health < actor.MaxHealth then
				actor.Health = math.min(actor.Health + 1, actor.MaxHealth);
			end
		end
		self.regenTimer:Reset();
	end
end