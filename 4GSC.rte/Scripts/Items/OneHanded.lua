function OneHandedScript:StartScript()
	for item in MovableMan.Items do
		if IsHeldDevice(item) then
			self:MarkOneHanded(ToHeldDevice(item), false);
		end
	end

	for item in MovableMan.AddedItems do
		if IsHeldDevice(item) then
			self:MarkOneHanded(ToHeldDevice(item), false);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function OneHandedScript:EndScript()
	for item in MovableMan.Items do
		if IsHeldDevice(item) then
			self:MarkOneHanded(ToHeldDevice(item), true);
		end
	end

	for item in MovableMan.AddedItems do
		if IsHeldDevice(item) then
			self:MarkOneHanded(ToHeldDevice(item), true);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, true);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, true);
	end
end

function OneHandedScript:UpdateScript()
	for item in MovableMan.AddedItems do
		if IsHeldDevice(item) then
			self:MarkOneHanded(ToHeldDevice(item), false);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function OneHandedScript:CheckActorAndContents(actor, reverse)
	if IsAHuman(actor) then
		local human = ToAHuman(actor);
		local fgItem = human.EquippedItem;
		local bgItem = human.EquippedBGItem;

		if IsHeldDevice(fgItem) then
			self:MarkOneHanded(fgItem, reverse);
		end

		if IsHeldDevice(bgItem) then
			self:MarkOneHanded(bgItem, reverse);
		end
	elseif IsACrab(actor) then
		local turret = ToACrab(actor).Turret;

		if turret then
			for mountedDevice in turret:GetMountedDevices() do
				self:MarkOneHanded(mountedDevice, reverse);
			end
		end
	end

	for item in actor.Inventory do
		if IsHeldDevice(item) then
			self:MarkOneHanded(ToHeldDevice(item), reverse)
		elseif IsActor(item) then
			self:CheckActorAndContents(ToActor(item), reverse);
		end
	end
end

function OneHandedScript:MarkOneHanded(device, reverse)
	if not reverse then
		if not device:NumberValueExists("OneHandedScript") then
			device:SetNumberValue("OneHandedScript", 1);
			device:SetNumberValue("OneHandedScript_wasOneHanded", device:IsOneHanded() and 1 or -1);
			device:SetNumberValue("OneHandedScript_wasDualWieldable", device:IsDualWieldable() and 1 or -1);
			device:SetNumberValue("OneHandedScript_originalStanceOffsetX", device.StanceOffset.X);
			device:SetNumberValue("OneHandedScript_originalStanceOffsetY", device.StanceOffset.Y);
			
			device:SetOneHanded(true);
			device:SetDualWieldable(true);
			device.StanceOffset = (device.StanceOffset + device.SharpStanceOffset) / 2;
		end
	else
		if device:NumberValueExists("OneHandedScript") then
			device:SetOneHanded(device:GetNumberValue("OneHandedScript_wasOneHanded") == 1);
			device:SetDualWieldable(device:GetNumberValue("OneHandedScript_wasDualWieldable") == 1);
			device.StanceOffset = Vector(device:GetNumberValue("OneHandedScript_originalStanceOffsetX"), device:GetNumberValue("OneHandedScript_originalStanceOffsetY"));
			
			device:RemoveNumberValue("OneHandedScript");
			device:RemoveNumberValue("OneHandedScript_wasOneHanded");
			device:RemoveNumberValue("OneHandedScript_wasDualWieldable");
			device:RemoveNumberValue("OneHandedScript_originalStanceOffsetX");
			device:RemoveNumberValue("OneHandedScript_originalStanceOffsetY");
		end
	end
end
