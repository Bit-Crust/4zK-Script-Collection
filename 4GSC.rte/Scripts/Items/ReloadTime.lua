function ReloadTimeScript:StartScript()
	for mo in MovableMan.Items do
		if IsHDFirearm(mo) then
			self:ProcessReloadTimeMod(ToHDFirearm(mo), false);
		end
	end

	for mo in MovableMan.AddedItems do
		if IsHDFirearm(mo) then
			self:ProcessReloadTimeMod(ToHDFirearm(mo), false);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function ReloadTimeScript:EndScript()
	for mo in MovableMan.Items do
		if IsHDFirearm(mo) then
			self:ProcessReloadTimeMod(ToHDFirearm(mo), true);
		end
	end

	for mo in MovableMan.AddedItems do
		if IsHDFirearm(mo) then
			self:ProcessReloadTimeMod(ToHDFirearm(mo), true);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, true);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, true);
	end
end

function ReloadTimeScript:UpdateScript()
	for mo in MovableMan.AddedItems do
		if IsHDFirearm(mo) then
			self:ProcessReloadTimeMod(ToHDFirearm(mo), false);
		end
	end

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function ReloadTimeScript:CheckActorAndContents(actor, reverse)
	if IsAHuman(actor) then
		local human = ToAHuman(actor);
		local fgItem = human.EquippedItem;
		local bgItem = human.EquippedBGItem;

		if IsHDFirearm(fgItem) then
			self:ProcessReloadTimeMod(ToHDFirearm(fgItem), reverse);
		end

		if IsHDFirearm(bgItem) then
			self:ProcessReloadTimeMod(ToHDFirearm(bgItem), reverse);
		end
	elseif IsACrab(actor) then
		local turret = ToACrab(actor).Turret;

		if turret then
			for mountedDevice in turret:GetMountedDevices() do
				if IsHDFirearm(mountedDevice) then
					self:ProcessReloadTimeMod(ToHDFirearm(mountedDevice), reverse);
				end
			end
		end
	end

	for item in actor.Inventory do
		if IsHDFirearm(item) then
			self:ProcessReloadTimeMod(ToHDFirearm(item), reverse)
		elseif IsActor(item) then
			self:CheckActorAndContents(ToActor(item), reverse);
		end
	end
end

function ReloadTimeScript:ProcessReloadTimeMod(firearm, reverse)
	if not reverse then
		if not firearm:NumberValueExists("ReloadTimeScript_BaseReloadTime") then
			firearm:SetNumberValue("ReloadTimeScript_BaseReloadTime", firearm.BaseReloadTime);
		end

		if firearm.Magazine then
			if not firearm:NumberValueExists("ReloadTimeScript_NewMag") then
				firearm:SetNumberValue("ReloadTimeScript_NewMag", 1);
			end

			if not firearm:NumberValueExists("ReloadTimeScript_MagCap") then
				firearm:SetNumberValue("ReloadTimeScript_MagCap", firearm.Magazine.Capacity);
			end

			if firearm:IsActivated() then
				firearm:SetNumberValue("ReloadTimeScript_LastAmmo", firearm.Magazine.RoundCount);
			end
		else
			if firearm:IsReloading() then
				if firearm:NumberValueExists("ReloadTimeScript_NewMag") then
					local originalBaseReloadTime = firearm:GetNumberValue("ReloadTimeScript_BaseReloadTime");
					local lastAmmo = firearm:GetNumberValue("ReloadTimeScript_LastAmmo");
					local magCap = firearm:GetNumberValue("ReloadTimeScript_MagCap");
					firearm.BaseReloadTime = firearm.BaseReloadTime + originalBaseReloadTime * 0.1 * (1 - lastAmmo / magCap);
					firearm:SetNumberValue("ReloadTimeScript_baseReloadTimeProportionIncrease", firearm.BaseReloadTime / originalBaseReloadTime - 1);
					firearm:RemoveNumberValue("ReloadTimeScript_NewMag");
				end
			end
		end
	else
		if firearm:NumberValueExists("ReloadTimeScript_baseReloadTimeProportionIncrease") then
			firearm.BaseReloadTime = firearm.BaseReloadTime / (firearm:GetNumberValue("ReloadTimeScript_baseReloadTimeProportionIncrease") + 1);
			firearm:RemoveNumberValue("ReloadTimeScript_baseReloadTimeProportionIncrease");
			firearm:RemoveNumberValue("ReloadTimeScript_BaseReloadTime");
			firearm:RemoveNumberValue("ReloadTimeScript_LastAmmo");
			firearm:RemoveNumberValue("ReloadTimeScript_MagCap");
			firearm:RemoveNumberValue("ReloadTimeScript_NewMag");
		end
	end
end
