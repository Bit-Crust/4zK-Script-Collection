function CraftStabilityScript:StartScript()
	self.checkTimer = Timer();
	self.checkTimer:SetSimTimeLimitMS(20);	--Shorter delay makes a stronger effect
end
function CraftStabilityScript:UpdateScript()
	if self.checkTimer:IsPastSimTimeLimit() then
		self.checkTimer:Reset();
		for actor in MovableMan.Actors do
			if IsACDropShip(actor) or IsACRocket(actor) then
				if actor.Status < Actor.DYING and actor.RotAngle ~= 0 then
					actor.AngularVel = actor.AngularVel/(1 + actor.Health * 0.0001) - math.sin(actor.RotAngle * 2) * (actor.Health * 0.001);
				end
			end
		end
	end
end