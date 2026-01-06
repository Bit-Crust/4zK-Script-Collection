-- Ronin buy menu functionality
function RoninScript:StartScript()
	-- This list contains all info
	self.list = {};
	
	self.activity = ToGameActivity(ActivityMan:GetActivity());
	
	for player = Activity.PLAYER_1, Activity.MAXPLAYERCOUNT - 1 do
	
		if self.activity:PlayerActive(player) and self.activity:PlayerHuman(player) then
		
			local team = self.activity:GetTeamOfPlayer(player);
			local tech = self.activity:GetTeamTech(team);

			if tech == "Ronin.rte" then
		
				--local module = PresetMan:GetModuleID(tech);
				local menu = self.activity:GetBuyGUI(player);
				
				menu:SetLogoImage("4GSC.rte/Sprites/RoninLogo.bmp");
				menu:SetHeaderImage("4GSC.rte/Sprites/RoninHeader.bmp");
				
				menu:ClearCartList();
				menu:ClearAlwaysAllowedItems();
				menu.ShowOnlyOwnedItems = true;
				
				if RoninLoadouts then
					local loadouts = {"Light", "Heavy", "CQB", "Grenadier", "Sniper", "Engineer"};
					for class = 1, #loadouts do
						menu:AddAlwaysAllowedItem("Ronin.rte/Ronin Infantry ".. loadouts[class]);
					end
				end

				local actor = "Ronin.rte/Ronin Soldier";
				--menu:SetOwnedItemsAmount(actor, 3);
				menu:AddAlwaysAllowedItem(actor);
				local craft = "Ronin.rte/Rocket MK1";
				--menu:SetOwnedItemsAmount(craft, 1);
				menu:AddAlwaysAllowedItem(craft);
				
				local digger = "Ronin.rte/Shovel";
				menu:AddAlwaysAllowedItem(digger);
				
				local weapon = "Ronin.rte/Stone";
				menu:AddAlwaysAllowedItem(weapon);
				
				menu:ForceRefresh();
				
				table.insert(self.list, {player, team, tech, menu});
			end
		end
	end
	self.refreshTimer = Timer();
	self.refreshDelay = 100;
end

function RoninScript:UpdateScript()

	if self.refreshTimer:IsPastSimMS(self.refreshDelay) then
		self.refreshTimer:Reset();
		
		for i = 1, #self.list do
		
			local player = self.list[i][1];
			local team = self.list[i][2];
			local tech = self.list[i][3];
			local menu = self.list[i][4];
			
			-- Clear the cart list if exiting buy menu and thus controlling an actor
			local actor = self.activity:GetControlledActor(player);
			if actor and actor:IsPlayerControlled() then
				menu:ClearCartList();
				menu:ForceRefresh();
			end
			
			local funds = self.activity:GetTeamFunds(team);
			local minBudget = 300;
			local maxBudget = 600;
			
			local rand = math.random();
			
			if funds > maxBudget then
				
				rand = math.random();	-- Update random value every frame
			
				if funds > minBudget then
				
					local item = RandomHDFirearm("Weapons", tech);	-- Default (20%)
					
					if rand < 0.01 then									-- 1%
						item = RandomACRocket(tech);
						if math.random() < 0.3 then
							item = RandomACDropShip(tech);
						end
					elseif rand < 0.25 then
						item = RandomAHuman("Light Infantry", tech);	-- 20%
						if math.random() < 0.3 then
							item = RandomAHuman("Heavy Infantry", tech);
						end
					
					elseif rand < 0.27 then
						item = RandomHDFirearm("Shields", tech);		-- 2%
					elseif rand < 0.30 then					
						item = RandomHDFirearm("Tools", tech);			-- 3%
					elseif rand < 0.45 then							
						item = RandomTDExplosive("Grenades", tech);		-- 15%
						
					-- 60% chance of being any firearm
					elseif rand < 0.55 then							
						item = RandomHDFirearm("Secondary Weapons", tech)		-- 10%
					elseif rand < 0.62 then							
						item = RandomHDFirearm("Primary Weapons", tech)			-- 7%
					elseif rand < 0.72 then							
						item = RandomHDFirearm("Light Weapons", tech)			-- 10%
					elseif rand < 0.77 then							
						item = RandomHDFirearm("Heavy Weapons", tech)			-- 5%
					elseif rand < 0.80 then							
						item = RandomHDFirearm("Explosive Weapons", tech)		-- 3%
					end
					
					if item then
						local value = item:GetGoldValue(0, 1, 1);
						if value < funds then
							funds = funds - value;
							self.activity:SetTeamFunds(funds, team);
							local name = item:GetModuleAndPresetName();
							menu:SetOwnedItemsAmount(name, menu:GetOwnedItemsAmount(name) + 1);
						else
							self.activity:SetTeamFunds(funds, team);
							break;
						end
					end
				else
					self.activity:SetTeamFunds(funds, team);
					break;
				end
			end
		end
	end
end
function RoninScript:OnPieMenu(pieActor)
	if pieActor and pieActor:HasObjectInGroup("Brains") then
		self.activity:RemovePieMenuSlice("Brain Hunt AI Mode", "");
		self.activity:AddPieMenuSlice("Restock", "RoninScriptRestock", Slice.RIGHT, self.activity:GetTeamFunds(pieActor.Team) > 100);
	end
end
function RoninScriptRestock()
	print("doshit()");
end