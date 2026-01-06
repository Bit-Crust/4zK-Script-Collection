function ExplodingUnitsScript:UpdateScript()
	for actor in MovableMan.Actors do
		if actor.Status == Actor.DYING then
			for part in actor.Attachables do
				for att in part.Attachables do
					att:GibThis();
				end

				part:GibThis();
			end

			actor:GibThis();
		end
	end
end
