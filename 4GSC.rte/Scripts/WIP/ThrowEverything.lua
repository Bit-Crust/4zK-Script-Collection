function ThrowEverythingScript:StartScript()
	self.activity = ToGameActivity(ActivityMan:GetActivity());
end
function ThrowEverythingScript:OnPieMenu(pieActor)
	if pieActor and IsAHuman(pieActor) then
		local item = ToAHuman(pieActor).EquippedItem
		if item and not IsThrownDevice(item) then
			self.activity:AddPieMenuSlice("Throw This Item", "ThrowHeldDevice", Slice.UP, true);
		end
	end
end
function ThrowHeldDevice(actor)
	if actor and IsAHuman(actor) then
		actor = ToAHuman(actor)
		if actor.EquippedItem and IsHeldDevice(actor.EquippedItem) and not IsThrownDevice(actor.EquippedItem) then
			local td = CreateThrownDevice("ThrownHeldDevice", "4GSC.rte");
			local hd = ToHeldDevice(actor.EquippedItem):Clone();
			td.ParentOffset = hd.ParentOffset;
			td.StanceOffset = hd.StanceOffset;
			td.SharpStanceOffset = hd.SharpStanceOffset;
			hd.ParentOffset = Vector();
			td:AddAttachable(hd);
			td.PresetName = "Thrown " .. hd.PresetName;
			actor:AddInventoryItem(td);
			actor:EquipNamedDevice(td.PresetName, true);
			return;
		end
	end
end