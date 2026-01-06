--Will replace GetMOIDCount dependancy eventually
function ReloadTimeScript:UpdateScript()
	for i = 1 , MovableMan:GetMOIDCount() - 1 do
		local mo = MovableMan:GetMOFromID(i);
		if mo and mo.ClassName == "HDFirearm" then
			weapon = ToHDFirearm(mo);
			if not weapon:NumberValueExists("BaseReloadTime") then
				weapon:SetNumberValue("BaseReloadTime", weapon.BaseReloadTime);
			end
			if weapon.Magazine then
				if weapon:GetNumberValue("New Mag") ~= 1 then
					weapon:SetNumberValue("New Mag", 1);
				end
				if not weapon:NumberValueExists("MagCap") then
					weapon:SetNumberValue("MagCap", weapon.Magazine.Capacity);
				end
				if weapon:IsActivated() then
					weapon:SetNumberValue("BaseReloadTime LastAmmo", weapon.Magazine.RoundCount);
				end
			else
				if weapon:IsReloading() then
					if weapon:GetNumberValue("New Mag") == 1 then

						local lastAmmo = weapon:GetNumberValue("BaseReloadTime LastAmmo");
						local BaseReloadTime = weapon:GetNumberValue("BaseReloadTime");
						local magCap = weapon:GetNumberValue("MagCap");

						weapon.BaseReloadTime = weapon.BaseReloadTime+BaseReloadTime*(0.1 - 0.1 * lastAmmo/magCap);
						weapon:SetNumberValue("New Mag", 0);
					end
				end
			end
		end
	end
end