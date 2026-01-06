-------------------------------------------------------------------------------
--Works only for one player at a time (assuming they're using keyboard controls, obviously)
-------------------------------------------------------------------------------
function HotkeysScript:StartScript()
	--This should always be the player that is using the keyboard
	self.player = Activity.PLAYER_1
	--Maximum of 10 number hotkeys (from 1 to 9 + 0)
	self.numberKeys = { [0] = 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 27 }
	--You can also assign hotkeys to equip items with a specific group or name (turn off automatic assigning to enable this)
	self.autoAssign = true
	self.hotkeys = {}
	self.hotkeys[#self.hotkeys + 1] = { assignedKey = self.numberKeys[1], groupToEquip = "Weapons - Primary" }
	self.hotkeys[#self.hotkeys + 1] = { assignedKey = self.numberKeys[2], groupToEquip = "Weapons - Secondary" }
	self.hotkeys[#self.hotkeys + 1] = { assignedKey = self.numberKeys[3], groupToEquip = "Bombs - Grenades" }
	self.hotkeys[#self.hotkeys + 1] = { assignedKey = self.numberKeys[4], deviceToEquip = "Medikit" }
	--self.hotkeys[#self.hotkeys + 1] = {assignedKey = self.numberKeys[5], groupToEquip = "GroupNameHere", deviceToEquip = "DeviceNameHere"};

	self.activity = ActivityMan:GetActivity()
	self.errorSound = CreateSoundContainer("Error", "Base.rte")
end
function HotkeysScript:UpdateScript()
	local actor = self.activity:GetControlledActor(self.player)
	if actor and IsAHuman(actor) and UInputMan:AnyPress() then
		actor = ToAHuman(actor)
		if actor:NumberValueExists("Hotkeys") then
			local found = true
			for key = 1, #self.numberKeys - 1 do
				if UInputMan:KeyPressed(self.numberKeys[key]) then
					if
						not actor:StringValueExists("Hotkey" .. key)
						or not actor:EquipNamedDevice(actor:GetStringValue("Hotkey" .. key), true)
					then
						found = false
					else
						found = true
						break
					end
				end
			end
			if not found then
				self.errorSound:Play(actor.Pos)
			end
		else
			for _, hotkey in pairs(self.hotkeys) do
				if UInputMan:KeyPressed(hotkey.assignedKey) then
					if
						(hotkey.groupToEquip and not actor:EquipDeviceInGroup(hotkey.groupToEquip, true))
						or (hotkey.deviceToEquip and not actor:EquipNamedDevice(hotkey.deviceToEquip, true))
					then
						self.errorSound:Play(actor.Pos)
					end
				end
			end
		end
	end
	--Automatic assigning binds hotkeys for the items in an actor's inventory based on their order in the inventory
	if self.autoAssign then
		for actor in MovableMan.AddedActors do
			if IsAHuman(actor) then
				local human = ToAHuman(actor)
				local number = 0
				local equipped = { human.EquippedItem, human.EquippedBGItem }
				for _, item in pairs(equipped) do
					if item then
						number = number + 1
						human:SetStringValue("Hotkey" .. number, item.PresetName)
					end
				end
				for item in human.Inventory do
					number = number + 1
					human:SetStringValue("Hotkey" .. number, item.PresetName)
				end
				human:SetNumberValue("Hotkeys", 1)
			else
				for cargo in actor.Inventory do
					if IsAHuman(cargo) then
						local human = ToAHuman(cargo)
						local lastItem
						local number = 0
						local equipped = { human.EquippedItem, human.EquippedBGItem }
						for _, item in pairs(equipped) do
							if item and not lastItem or item.PresetName ~= lastItem then
								number = number + 1
								human:SetStringValue("Hotkey" .. number, item.PresetName)
								lastItem = item.PresetName
							end
						end
						for item in human.Inventory do
							if not lastItem or item.PresetName ~= lastItem then
								number = number + 1
								human:SetStringValue("Hotkey" .. number, item.PresetName)
								lastItem = item.PresetName
							end
						end
						human:SetNumberValue("Hotkeys", 1)
					end
				end
			end
		end
	end
end
