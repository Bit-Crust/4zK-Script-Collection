function CraftStabilityScript:StartScript()
end

function CraftStabilityScript:UpdateScript()
	for actor in MovableMan.Actors do
		if IsACDropShip(actor) or IsACRocket(actor) then
			if actor.Status < Actor.DYING and actor.RotAngle ~= 0 then
				actor.AngularVel = actor.AngularVel / (1 + actor.Health * 0.0001)
					- math.sin(actor.RotAngle * 2) * (actor.Health * 0.001);
			end
		end
	end
end
