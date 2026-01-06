function ThrowEverythingScript:StartScript()
	self.activity = ToGameActivity(ActivityMan:GetActivity());
end

function ThrowEverythingScript:OnPieMenu(pieActor)
	if pieActor and IsAHuman(pieActor) then
		local item = ToAHuman(pieActor).EquippedItem;

		if item and not IsThrownDevice(item) then
			--self.activity:AddPieMenuSlice("Throw This Item", "ThrowHeldDevice", Slice.UP, true);
		end
	end
end
