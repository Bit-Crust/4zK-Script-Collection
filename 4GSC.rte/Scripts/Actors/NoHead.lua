function NoHeadScript:UpdateScript()
	for actor in MovableMan.Actors do
		if not actor:NumberValueExists("NoHeadScript") then
			if IsAHuman(actor) and ToAHuman(actor).Head then
				local human = ToAHuman(actor);
				for att in human.Head.Attachables do
					att.Scale = 0;
					att.HitsMOs = false;
					att.GetsHitByMOs = false;
					att.Mass = att.Mass * 0.5;
					att.GibWoundLimit = 0;
					att.GibImpulseLimit = 0;
					att.DamageMultiplier = 0;
				end
				human.Head.Scale = 0;
				human.Head.HitsMOs = false;
				human.Head.GetsHitByMOs = false;
				human.Head.Mass = human.Head.Mass * 0.5;
				human.Head.GibWoundLimit = 0;
				human.Head.GibImpulseLimit = 0;
				human.Head.DamageMultiplier = 0;
			end
			actor:SetNumberValue("NoHeadScript", 1);
		end
	end
end