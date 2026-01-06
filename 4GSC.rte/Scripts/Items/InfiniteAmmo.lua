function InfiniteAmmoScript:UpdateScript()
	for actor in MovableMan.Actors do
		local weapon;
		local item;
		if IsAHuman(actor) then
			item = ToAHuman(actor).EquippedItem;
			if item then
				if IsHDFirearm(item) then
					weapon = ToHDFirearm(item);
				elseif IsTDExplosive(item) then
					local grenade = ToTDExplosive(item);
					if grenade:IsActivated() then
						local count = 0;
						for i = 1, actor.InventorySize do
							local potentialWep = actor:Inventory();
							if potentialWep.PresetName == grenade.PresetName then
								count = count + 1;
							end	
							actor:SwapNextInventory(potentialWep, true);
						end
						if count == 0 then
							actor:AddInventoryItem(CreateTDExplosive(grenade:GetModuleAndPresetName()));
							--actor:GetController():SetState(Controller.WEAPON_CHANGE_PREV,true);
						end
					end
				end
			end
		elseif IsACrab(actor) then
			item = ToACrab(actor).EquippedItem;
			if item and IsHDFirearm(item) then
				weapon = ToHDFirearm(item);
			end
		end
		if weapon and weapon.Magazine then
			if weapon.Magazine.RoundCount == 0 or not weapon:IsActivated() then
				weapon.Magazine.RoundCount = weapon.Magazine.Capacity;
			end
		end
	end
	-- Run this script for rogue weapons as well
	for item in MovableMan.Items do
		if IsHDFirearm(item) then
			weapon = ToHDFirearm(item);
			if weapon.Magazine then
				if weapon.Magazine.RoundCount == 0 or not weapon:IsActivated() then
					weapon.Magazine.RoundCount = weapon.Magazine.Capacity;
				end
			end
		end
	end
end