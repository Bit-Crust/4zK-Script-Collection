function InvisibleHUDScript:UpdateScript()
	for item in MovableMan.Items do
		item.HUDVisible = false;
	end
	for actor in MovableMan.Actors do
		actor.HUDVisible = false;
	end
end