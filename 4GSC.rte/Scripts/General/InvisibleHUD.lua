function InvisibleHUDScript:StartScript()
	for mo in MovableMan.Items do
		self:MarkInvisibleHUD(mo, false);
	end

	for mo in MovableMan.AddedItems do
		self:MarkInvisibleHUD(mo, false);
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function InvisibleHUDScript:EndScript()
	for mo in MovableMan.Items do
		self:MarkInvisibleHUD(mo, true);
	end

	for mo in MovableMan.AddedItems do
		self:MarkInvisibleHUD(mo, true);
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, true);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, true);
	end
end

function InvisibleHUDScript:UpdateScript()
	for mo in MovableMan.AddedItems do
		self:MarkInvisibleHUD(mo, false);
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function InvisibleHUDScript:CheckActorAndContents(actor, reverse)
	self:MarkInvisibleHUD(actor, reverse);
	
	if IsAHuman(actor) then
		local human = ToAHuman(actor);
		local fgItem = human.EquippedItem;
		local bgItem = human.EquippedBGItem;

		if fgItem then
			self:MarkInvisibleHUD(fgItem, reverse);
		end

		if bgItem then
			self:MarkInvisibleHUD(bgItem, reverse);
		end
	elseif IsACrab(actor) then
		local turret = ToACrab(actor).Turret;

		if turret then
			for mountedDevice in turret:GetMountedDevices() do
				self:MarkInvisibleHUD(mountedDevice, reverse);
			end
		end
	end

	for item in actor.Inventory do
		self:MarkInvisibleHUD(item, reverse);
	end
end

function InvisibleHUDScript:MarkInvisibleHUD(mo, reverse)
	if not reverse then
		if mo.HUDVisible and not mo:NumberValueExists("InvisibleHUDScript") then
			mo:SetNumberValue("InvisibleHUDScript", mo.HUDVisible and 1 or -1);
			mo.HUDVisible = false;
		end
	else
		if mo:NumberValueExists("InvisibleHUDScript") then
			mo.HUDVisible = mo:GetNumberValue("InvisibleHUDScript") == 1;
			mo:RemoveNumberValue("InvisibleHUDScript");
		end
	end
end