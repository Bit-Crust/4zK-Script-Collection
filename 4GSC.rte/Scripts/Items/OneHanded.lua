function OneHandedScript:StartScript()
	self.updateTimer = Timer();
end
function OneHandedScript:UpdateScript()
	if self.updateTimer:IsPastSimMS(100) then
		self.updateTimer:Reset();
		
		local total = {};
		for actor in MovableMan.Actors do
			if IsAHuman(actor) and not actor:NumberValueExists("OneHandedScript") then
				actor = ToAHuman(actor)
				if actor.EquippedItem then
					table.insert(total, actor.EquippedItem);
				end
				if actor.EquippedBGItem then
					table.insert(total, actor.EquippedBGItem);
				end
				if actor.InventorySize > 0 then
					for item in actor.Inventory do
						table.insert(total, inventory);
					end
				end
				actor:SetNumberValue("OneHandedScript", 1);
			end
		end
		for item in MovableMan.Items do
			if not item:NumberValueExists("OneHandedScript") then
				table.insert(total, item);
			end
		end
		for i = 1, #total do
			local item = total[i];
			if item then
				if IsHeldDevice(item) and not IsTDExplosive(item) then
					item = ToHeldDevice(item);
					item:SetOneHanded(true);
					item:SetDualWieldable(true);
					item.NoSupportFactor = 1.0;
					item.StanceOffset = Vector((item.StanceOffset.X + item.SharpStanceOffset.X) * 0.5, (item.StanceOffset.Y + item.SharpStanceOffset.Y) * 0.5);
				elseif IsTDExplosive(item) then
					ToTDExplosive(item):SetOneHanded(true);
					ToTDExplosive(item):SetDualWieldable(false);
				end
				ToMOSRotating(item):SetNumberValue("OneHandedScript", 1);
			end
		end
	end
end