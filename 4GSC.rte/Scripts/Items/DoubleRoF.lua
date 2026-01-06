function DoubleRoFScript:StartScript()
	for mo in MovableMan.Items do
		if IsHDFirearm(mo) then
			self:MarkDoubleRoF(ToHDFirearm(mo), false);
		end
	end

	for mo in MovableMan.AddedItems do
		if IsHDFirearm(mo) then
			self:MarkDoubleRoF(ToHDFirearm(mo), false);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function DoubleRoFScript:EndScript()
	for mo in MovableMan.Items do
		if IsHDFirearm(mo) then
			self:MarkDoubleRoF(ToHDFirearm(mo), true);
		end
	end

	for mo in MovableMan.AddedItems do
		if IsHDFirearm(mo) then
			self:MarkDoubleRoF(ToHDFirearm(mo), true);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, true);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, true);
	end
end

function DoubleRoFScript:UpdateScript()
	for mo in MovableMan.AddedItems do
		if IsHDFirearm(mo) then
			self:MarkDoubleRoF(ToHDFirearm(mo), false);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function DoubleRoFScript:CheckActorAndContents(actor, reverse)
	if IsAHuman(actor) then
		local human = ToAHuman(actor);
		local fgItem = human.EquippedItem;
		local bgItem = human.EquippedBGItem;

		if IsHDFirearm(fgItem) then
			self:MarkDoubleRoF(ToHDFirearm(fgItem), reverse);
		end

		if IsHDFirearm(bgItem) then
			self:MarkDoubleRoF(ToHDFirearm(bgItem), reverse);
		end
	elseif IsACrab(actor) then
		local turret = ToACrab(actor).Turret;

		if turret then
			for mountedDevice in turret:GetMountedDevices() do
				if IsHDFirearm(mountedDevice) then
					self:MarkDoubleRoF(ToHDFirearm(mountedDevice), reverse);
				end
			end
		end
	end

	for item in actor.Inventory do
		if IsHDFirearm(item) then
			self:MarkDoubleRoF(ToHDFirearm(item), reverse)
		elseif IsActor(item) then
			self:CheckActorAndContents(ToActor(item), reverse);
		end
	end
end

function DoubleRoFScript:MarkDoubleRoF(firearm, reverse)
	if not reverse then
		if not firearm:NumberValueExists("DoubleRoFScript") then
			firearm:SetNumberValue("DoubleRoFScript", 1);
			firearm:SetNumberValue("DoubleRoFScript_wasFullAuto", firearm.FullAuto and 1 or -1);
			firearm.RateOfFire = firearm.RateOfFire * 2;
			firearm.FullAuto = true;
		end
	else
		if firearm:NumberValueExists("DoubleRoFScript") then
			firearm.RateOfFire = firearm.RateOfFire / 2;
			firearm.FullAuto = firearm:GetNumberValue("DoubleRoFScript_wasFullAuto") == 1;
			firearm:RemoveNumberValue("DoubleRoFScript");
			firearm:RemoveNumberValue("DoubleRoFScript_wasFullAuto");
		end
	end
end