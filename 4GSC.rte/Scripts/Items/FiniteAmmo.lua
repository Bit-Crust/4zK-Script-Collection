-- 25/01/20: Some table optimization and dissection of the script
-- 03/04/20: Fix negative counter bug
-- 13/10/20: Remove MovableMan.Items reference because it somehow screws up group reading
-- 10/08/21: Rework, added Ammo Box item
function FiniteAmmoScript:StartScript()
	self.magCountDefault = 10;		--
	-- Ammo counts for different groupings
	self.magCountSecondary = 8;	
	self.magCountPrimary = 6;
	self.magCountLight = 6;
	self.magCountHeavy = 4;
	self.magXMultiplier = 0.70;		-- Explosive weapons get 70% of assigned mags

	self.difficultyFactor = 1;
	-- Use this if you want difficulty to also affect mag count
	--self.difficultyFactor = math.max(ActivityMan:GetActivity().Difficulty, 10)/50;	-- Max difficulty = /2 ammo, min difficulty = *5 ammo
	self.scrapList = {};
	self.scrapDelay = 30000;	-- for how long in MS until weapons with no ammo get destroyed automatically
	self.magDump = false;
	self.blinkTimer = Timer();
	
	local activity = ToGameActivity(ActivityMan:GetActivity());
	for player = Activity.PLAYER_1, Activity.MAXPLAYERCOUNT - 1 do
		if activity:PlayerActive(player) and activity:PlayerHuman(player) then
			local menu = activity:GetBuyGUI(player);
			if ActivityMan:GetActivity().Difficulty <= GameActivity.EASYDIFFICULTY then
				menu:AddAlwaysAllowedItem("4GSC.rte/Ammo Box");
			else
				menu:SetOwnedItemsAmount("4GSC.rte/Ammo Box", menu:GetOwnedItemsAmount("4GSC.rte/Ammo Box") + 1);
			end
		end
	end
end
function FiniteAmmoScript:UpdateScript()
	local weaponList = {};
	local noBlink = self.blinkTimer:IsPastSimMS(1000);
	local blink = self.blinkTimer:IsPastSimMS(500);
	for actor in MovableMan.Actors do
		if IsAHuman(actor) then
			actor = ToAHuman(actor);
			if actor.EquippedItem and IsHDFirearm(actor.EquippedItem) then
				table.insert(weaponList, ToHDFirearm(actor.EquippedItem));
			end
			if actor.EquippedBGItem and IsHDFirearm(actor.EquippedBGItem) then
				table.insert(weaponList, ToHDFirearm(actor.EquippedBGItem));
			end
		elseif IsACrab(actor) and ToACrab(actor).EquippedItem and IsHDFirearm(ToACrab(actor).EquippedItem) then
			table.insert(weaponList, ToHDFirearm(ToACrab(actor).EquippedItem));
		end
	end
	--[[for item in MovableMan.Items do	-- Treat rogue items as well?
		if IsHDFirearm(item) then
			table.insert(weaponList, ToHDFirearm(item));
		end
	end]]--
	for i = 1, #weaponList do
		local weapon = weaponList[i];
		local roundCount = weapon:GetNumberValue("FA_RoundCount");
		if roundCount >= 0 and
		not (weapon.PresetName == "Lancer"	-- Gotta leave out weapons with a special reloading process, e.g. the Dummy Lancer
		or weapon.PresetName == "Annihilator"	-- 
		or weapon.PresetName == "Constructor"	-- 
		or weapon:HasObjectInGroup("Lua Weapons")) then
			local parent = weapon:GetRootParent();
			local ctrl;
			local isAHuman = false;
			if IsAHuman(parent) then
				isAHuman = true;
				parent = ToAHuman(parent);
				ctrl = parent:GetController();
			elseif IsACrab(parent) then
				parent = ToACrab(parent);
				ctrl = parent:GetController();
			else
				parent = nil;
			end
			if weapon:NumberValueExists("FA_RoundCount") then
				if weapon.FiredFrame then
					weapon:SetNumberValue("FA_LeftOver", weapon.RoundInMagCount);
				end
				if weapon:DoneReloading() then
					local ammo = roundCount + weapon:GetNumberValue("FA_LeftOver");
					if weapon.Magazine then
						if ammo <= weapon.Magazine.Capacity then
							weapon.Magazine.RoundCount = ammo;
							weapon.Reloadable = false;
							roundCount = 0;
							weapon:SetNumberValue("FA_RoundCount", 0);
						else
							roundCount = ammo - weapon.Magazine.Capacity;
							weapon:SetNumberValue("FA_RoundCount", roundCount);
						end
					end
					weapon:SetNumberValue("FA_LeftOver", weapon.RoundInMagCount);
				end
				if roundCount == 0 then 
					if weapon.RoundInMagCount == 0 and not (parent and parent:IsPlayerControlled()) then
						weapon:Deactivate();
						ToMOSRotating(weapon:GetParent()):RemoveAttachable(weapon, true, false);
						weapon.GetsHitByMOs = false;
						weapon.UnPickupable = true;
						weapon.HUDVisible = false;	-- Comment this to enable zero ammo indicator
						weapon:SetNumberValue("FA_RoundCount", -1);
						table.insert(self.scrapList, {weapon, Timer()});
					end
				elseif not weapon.Reloadable then	-- Zero ammo has been reached, but we just gained more ammo
					weapon.Reloadable = true;
				end
				local lowAmmo = roundCount < weapon:GetNumberValue("FA_MaxCapacity");

				if not weapon:IsReloading() and parent and parent:IsPlayerControlled() and parent.HUDVisible and parent.EquippedItem and parent.EquippedItem.ID == weapon.ID then
					local ammoDisplay = roundCount;
					local text = tostring(weapon.RoundInMagCount);
					local itemBG = parent.EquippedBGItem;
					if itemBG and IsHDFirearm(itemBG) then
						itemBG = ToHDFirearm(itemBG);
						local roundCountBG = itemBG:GetNumberValue("FA_RoundCount");
						if roundCountBG >= 0 then
							ammoDisplay = ammoDisplay + roundCountBG;
						end
						-- TODO: Fix this for crabs!!
						text = text .. " | " .. (itemBG:IsReloading() and "Reloading" or (itemBG.RoundInMagCount == -1 and "Infinite" or itemBG.RoundInMagCount)) .. " ";
					end
					local textWidth = FrameMan:CalculateTextWidth(text, true);
					local screen = ActivityMan:GetActivity():ScreenOfPlayer(ctrl.Player);
					local yPos = (isAHuman and 7 or 14) + (parent.GoldCarried > 0 and -10 or 0);
					if ctrl:IsState(Controller.PIE_MENU_ACTIVE) then
						if isAHuman then
							yPos = 16;	-- Align ammo counter (doesn't display properly in splitscreen)
						end
					elseif not parent.ItemInReach and lowAmmo and not noBlink and blink then
						PrimitiveMan:DrawTextPrimitive(screen, parent.AboveHUDPos + parent.Vel * rte.PxTravelledPerFrame + Vector(0, yPos - 8), (roundCount == 0 and weapon.RoundInMagCount == 0) and "NO AMMO!" or "LOW AMMO!", true, 1);
					end
					PrimitiveMan:DrawTextPrimitive(screen, Vector(parent.AboveHUDPos.X, math.max(parent.AboveHUDPos.Y, parent.Pos.Y - parent.Height * 0.5 - 16)) + parent.Vel * rte.PxTravelledPerFrame + Vector(textWidth, yPos), "/".. ammoDisplay, true, 0);
				end
			elseif weapon.Magazine then
				if weapon.Magazine.RoundCount == -1 or not weapon.Reloadable then
					weapon:SetNumberValue("FA_RoundCount", -1);
				else
					weapon:SetNumberValue("FA_MaxCapacity", weapon.RoundInMagCapacity);
					local magCount = self.magCountDefault;
					if not weapon.Reloadable then
						magCount = 0;
						weapon:SetNumberValue("FA_RoundCount", weapon.RoundInMagCapacity);
					else
						if weapon:NumberValueExists("MagazineCount") then
							magCount = weapon:GetNumberValue("MagazineCount");
						elseif not IsACrab(parent) then
							if weapon:HasObjectInGroup("Weapons - Primary") then
								magCount = self.magCountPrimary;
							elseif weapon:HasObjectInGroup("Weapons - Secondary") then
								magCount = self.magCountSecondary;
							end
							if weapon:HasObjectInGroup("Weapons - Heavy") then
								magCount = self.magCountHeavy;
							elseif weapon:HasObjectInGroup("Weapons - Light") then
								magCount = self.magCountLight;
							end
							if weapon:HasObjectInGroup("Weapons - Explosive") then
								magCount = math.floor(magCount * self.magXMultiplier + 0.5);
							end
						end
						if magCount == 0 then
							weapon.Reloadable = false;
						end
						weapon:SetNumberValue("FA_RoundCount", weapon:GetNumberValue("FA_MaxCapacity") * math.floor(magCount/self.difficultyFactor));
					end
					weapon:SetNumberValue("MagazineCount", magCount);
				end
			end
			if not weapon:GetParent() then
				--[[ Options for "NO AMMO" display
				if weapon:GetNumberValue("FA_RoundCount") <= 0 and weapon.HUDVisible then
					for i = 1, ActivityMan:GetActivity().TeamCount do
						if not SceneMan:IsUnseen(weapon.Pos.X, weapon.Pos.Y, i - 1) then
							PrimitiveMan:DrawTextPrimitive(i - 1, weapon.AboveHUDPos + Vector(0, -5) + weapon.Vel * rte.PxTravelledPerFrame, "NO AMMO!", true, 1);
						end
					end
				end]]--
				if self.magDump and weapon.Magazine then
					local mags = math.ceil(weapon:GetNumberValue("FA_RoundCount")/weapon.Magazine.Capacity)
					for i = 1, mags do
						local mag = CreateMagazine(weapon.Magazine:GetModuleAndPresetName());
						mag.Pos = weapon.Pos;
						mag.AngularVel = weapon.AngularVel + RangeRand(-weapon.Vel.Magnitude * 0.2, weapon.Vel.Magnitude * 0.2)
						mag.Vel = weapon.Vel + Vector(math.random() * weapon.Vel.Magnitude * 0.5, 0):RadRotate(6.28 * math.random());
						MovableMan:AddParticle(mag);
					end
					weapon.Magazine.ToDelete = true;
					weapon:SetNumberValue("FA_RoundCount", 0);
				end
			end
		end
	end
	for i = 1, #self.scrapList do
		local item = self.scrapList[i];
		if item and IsHeldDevice(item[1]) and not item[1]:GetParent() then
			if item[2]:IsPastSimMS(self.scrapDelay) then
				item[1]:GibThis();
			end
		else
			self.scrapList[i] = nil;
		end
	end
	if noBlink then
		self.blinkTimer:Reset();
	end
end