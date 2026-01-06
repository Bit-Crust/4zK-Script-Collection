function HalfReloadTimeScript:StartScript()
	for mo in MovableMan.Items do
		if IsHDFirearm(mo) then
			self:MarkHalfReloadTime(ToHDFirearm(mo), false);
		end
	end

	for mo in MovableMan.AddedItems do
		if IsHDFirearm(mo) then
			self:MarkHalfReloadTime(ToHDFirearm(mo), false);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function HalfReloadTimeScript:EndScript()
	for mo in MovableMan.Items do
		if IsHDFirearm(mo) then
			self:MarkHalfReloadTime(ToHDFirearm(mo), true);
		end
	end

	for mo in MovableMan.AddedItems do
		if IsHDFirearm(mo) then
			self:MarkHalfReloadTime(ToHDFirearm(mo), true);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, true);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, true);
	end
end

function HalfReloadTimeScript:UpdateScript()
	for mo in MovableMan.AddedItems do
		if IsHDFirearm(mo) then
			self:MarkHalfReloadTime(ToHDFirearm(mo), false);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function HalfReloadTimeScript:CheckActorAndContents(actor, reverse)
	if IsAHuman(actor) then
		local human = ToAHuman(actor);
		local fgItem = human.EquippedItem;
		local bgItem = human.EquippedBGItem;

		if IsHDFirearm(fgItem) then
			self:MarkHalfReloadTime(ToHDFirearm(fgItem), reverse);
		end

		if IsHDFirearm(bgItem) then
			self:MarkHalfReloadTime(ToHDFirearm(bgItem), reverse);
		end
	elseif IsACrab(actor) then
		local turret = ToACrab(actor).Turret;

		if turret then
			for mountedDevice in turret:GetMountedDevices() do
				if IsHDFirearm(mountedDevice) then
					self:MarkHalfReloadTime(ToHDFirearm(mountedDevice), reverse);
				end
			end
		end
	end

	for item in actor.Inventory do
		if IsHDFirearm(item) then
			self:MarkHalfReloadTime(ToHDFirearm(item), reverse)
		elseif IsActor(item) then
			self:CheckActorAndContents(ToActor(item), reverse);
		end
	end
end

function HalfReloadTimeScript:MarkHalfReloadTime(firearm, reverse)
	if not reverse then
		if not firearm:NumberValueExists("HalfReloadTimeScript") then
			firearm:SetNumberValue("HalfReloadTimeScript", 1);
			firearm.BaseReloadTime = firearm.BaseReloadTime / 2;
		end
	else
		if firearm:NumberValueExists("HalfReloadTimeScript") then
			firearm:RemoveNumberValue("HalfReloadTimeScript");
			firearm.BaseReloadTime = firearm.BaseReloadTime * 2;
		end
	end
end