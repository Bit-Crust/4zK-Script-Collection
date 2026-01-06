function ThrowDistanceScript:StartScript()
	self.multiplier = 1.4;

	for mo in MovableMan.Items do
		if IsThrownDevice(mo) then
			self:MarkDoubleDistance(ToThrownDevice(mo), false);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end
end

function ThrowDistanceScript:EndScript()
	for mo in MovableMan.Items do
		if IsThrownDevice(mo) then
			self:MarkDoubleDistance(ToThrownDevice(mo), true);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, true);
	end
end

function ThrowDistanceScript:UpdateScript()
	for mo in MovableMan.AddedItems do
		if IsThrownDevice(mo) then
			self:MarkDoubleDistance(ToThrownDevice(mo), false);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end
end

function ThrowDistanceScript:CheckActorAndContents(actor, reverse)
	if IsAHuman(actor) then
		local human = ToAHuman(actor);
		local fgItem = human.EquippedItem;
		local bgItem = human.EquippedBGItem;

		if IsThrownDevice(fgItem) then
			self:MarkDoubleDistance(ToThrownDevice(fgItem), reverse);
		end

		if IsThrownDevice(bgItem) then
			self:MarkDoubleDistance(ToThrownDevice(bgItem), reverse);
		end
	elseif IsACrab(actor) then
		local turret = ToACrab(actor).Turret;

		if turret then
			for mountedDevice in turret:GetMountedDevices() do
				if IsThrownDevice(mountedDevice) then
					self:MarkDoubleDistance(ToThrownDevice(mountedDevice), reverse);
				end
			end
		end
	end

	for item in actor.Inventory do
		if IsThrownDevice(item) then
			self:MarkDoubleDistance(ToThrownDevice(item), reverse)
		elseif IsActor(item) then
			self:CheckActorAndContents(ToActor(item), reverse);
		end
	end
end

function ThrowDistanceScript:MarkDoubleDistance(throwable, reverse)
	if not reverse then
		if not throwable:NumberValueExists("ThrowDistanceScript") then
			--print("Doubling throwable distance: " .. tostring(throwable));
			throwable:SetNumberValue("ThrowDistanceScript", 1);
			throwable.MinThrowVel = throwable.MinThrowVel * self.multiplier;
			throwable.MaxThrowVel = throwable.MaxThrowVel * self.multiplier;
		end
	else
		if throwable:NumberValueExists("ThrowDistanceScript") then
			--print("Undoubling throwable distance: " .. tostring(throwable));
			throwable:RemoveNumberValue("ThrowDistanceScript");
			throwable.MinThrowVel = throwable.MinThrowVel / self.multiplier;
			throwable.MaxThrowVel = throwable.MaxThrowVel / self.multiplier;
		end
	end
end