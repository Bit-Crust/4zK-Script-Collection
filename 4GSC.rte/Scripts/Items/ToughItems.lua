function ToughItemsScript:StartScript()
	self.regenTimer = Timer();
	self.delay = 1000;
	self.isHealingFrame = false;

	for item in MovableMan.Items do
		if IsHeldDevice(item) then
			self:MarkToughened(ToHeldDevice(item), false);
		end
	end

	for item in MovableMan.AddedItems do
		if IsHeldDevice(item) then
			self:MarkToughened(ToHeldDevice(item), false);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function ToughItemsScript:EndScript()
	for item in MovableMan.Items do
		if IsHeldDevice(item) then
			self:MarkToughened(ToHeldDevice(item), true);
		end
	end

	for item in MovableMan.AddedItems do
		if IsHeldDevice(item) then
			self:MarkToughened(ToHeldDevice(item), true);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, true);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, true);
	end
end

function ToughItemsScript:UpdateScript()
	self.isHealingFrame = self.regenTimer:IsPastSimMS(self.delay);
	
	if self.isHealingFrame then
		self.regenTimer:Reset();
	end
	
	for item in MovableMan.AddedItems do
		if IsHeldDevice(item) then
			self:MarkToughened(ToHeldDevice(item), false);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function ToughItemsScript:CheckActorAndContents(actor, reverse)
	if IsAHuman(actor) then
		local human = ToAHuman(actor);
		local fgItem = human.EquippedItem;
		local bgItem = human.EquippedBGItem;

		if IsHeldDevice(fgItem) then
			self:MarkToughened(fgItem, reverse);
		end

		if IsHeldDevice(bgItem) then
			self:MarkToughened(bgItem, reverse);
		end
	elseif IsACrab(actor) then
		local turret = ToACrab(actor).Turret;

		if turret then
			for mountedDevice in turret:GetMountedDevices() do
				self:MarkToughened(mountedDevice, reverse);
			end
		end
	end

	for item in actor.Inventory do
		if IsHeldDevice(item) then
			self:MarkToughened(ToHeldDevice(item), reverse)
		elseif IsActor(item) then
			self:CheckActorAndContents(ToActor(item), reverse);
		end
	end
end

function ToughItemsScript:MarkToughened(device, reverse)
	if not reverse then
		if self.isHealingFrame then
			device:RemoveWounds(1);
		end

		if not device:NumberValueExists("ToughItemsScript") then
			device.GibWoundLimit = device.GibWoundLimit * 2;
			device.JointStrength = device.JointStrength * 3;
			device:SetNumberValue("ToughItemsScript", 1);
		end
	else
		if device:NumberValueExists("ToughItemsScript") then
			device.GibWoundLimit = device.GibWoundLimit / 2;
			device.JointStrength = device.JointStrength / 3;
			device:RemoveNumberValue("ToughItemsScript");
		end
	end
end
