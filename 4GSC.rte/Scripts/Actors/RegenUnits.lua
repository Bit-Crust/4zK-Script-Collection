function RegenUnitsScript:StartScript()
	self.regenTimer = Timer();
	self.regenTimer:SetSimTimeLimitMS(200);
end

function RegenUnitsScript:UpdateScript()
	if self.regenTimer:IsPastSimTimeLimit() then
		for actor in MovableMan.Actors do
			actor.Health = math.min(actor.MaxHealth, actor.Health + 0.1);

			if math.random() * 20 < actor.Health / actor.MaxHealth then
				actor:RemoveWounds(1);
			end
		end

		self.regenTimer:Reset();
	end
end
