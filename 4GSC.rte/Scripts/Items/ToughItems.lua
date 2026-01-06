--Will replace GetMOIDCount dependancy eventually
function ToughItemsScript:StartScript()
	self.regenTimer = Timer();
	self.delay = 1000;
end
function ToughItemsScript:UpdateScript()
	local items = {};
	for i = 1 , MovableMan:GetMOIDCount() - 1 do
		local mo = MovableMan:GetMOFromID(i);
		if mo and IsHeldDevice(mo) and not mo.ToDelete then
			table.insert(items, ToHeldDevice(mo));
			if not ToHeldDevice(mo):NumberValueExists("ToughItemsScript") then
				if mo.ClassName == "HDFirearm" then
					ToHDFirearm(mo).GibWoundLimit = ToHDFirearm(mo).GibWoundLimit * 2;
					ToHDFirearm(mo).JointStrength = ToHDFirearm(mo).JointStrength * 3;
					ToHDFirearm(mo):SetNumberValue("ToughItemsScript", 1);
				elseif mo.ClassName == "HeldDevice" then
					ToHeldDevice(mo).GibWoundLimit = ToHeldDevice(mo).GibWoundLimit * 2;
					ToHeldDevice(mo).JointStrength = ToHeldDevice(mo).JointStrength * 3;
					ToHeldDevice(mo):SetNumberValue("ToughItemsScript", 1);
				end
			end
		end
	end
	if self.regenTimer:IsPastSimMS(self.delay) then
		for _, item in pairs(items) do
			item:RemoveWounds(1);
		end
		self.regenTimer:Reset();
	end
end