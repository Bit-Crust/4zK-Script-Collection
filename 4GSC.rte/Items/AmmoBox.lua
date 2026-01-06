function Create(self)
	self.supplyCount = self:NumberValueExists("SupplyCount") and self:GetNumberValue("SupplyCount") or 100
	self.supplyCountMax = self.supplyCount
	self.supplyRadius = self.Radius + 25
	self.supplyDelayMax = 1000

	self.origMass = self.Mass
	self.maxCount = self.supplyCount
	self.supplyTimer = Timer()
	self.supplyDelay = self.supplyDelayMax
	self.resupplySound = CreateSoundContainer("Device Switch", "Base.rte")
	self.actors = {}
	self.gibs = { "Magazine Ronin Desert Eagle", "Magazine Ronin MP5K", "Magazine Ronin AK-47", "Magazine Ronin RPG-7" }
	self.activity = ToGameActivity(ActivityMan:GetActivity())
end
function Update(self)
	local parent = self:GetRootParent()
	if IsActor(parent) then
		parent = ToActor(parent)
		self.RotAngle = 0
		if parent:GetController():IsState(Controller.PIE_MENU_ACTIVE) then
			PrimitiveMan:DrawTextPrimitive(
				self.activity:ScreenOfPlayer(parent:GetController().Player),
				parent.Pos + Vector(0, -parent.Height * 0.5 + 13),
				math.ceil(math.max(self.supplyCount, 0) / self.supplyCountMax * 100) .. "%",
				true,
				1
			)
		end
	end
	if self.supplyCount ~= 0 then
		self.AngularVel = self.AngularVel - math.sin(self.RotAngle) * 0.5
		if self.supplyTimer:IsPastSimMS(self.supplyDelay) then
			self.supplyTimer:Reset()
			local supplied = false
			if #self.actors > 0 then
				self.supplyDelay = self.supplyDelayMax
				for _, actor in pairs(self.actors) do
					if self.supplyCount == 0 then
						break
					end
					if
						actor
						and MovableMan:IsActor(actor)
						and SceneMan:ShortestDistance(self.Pos, actor.Pos, SceneMan.SceneWrapsX).Magnitude
							< self.supplyRadius
					then
						local equipped = { actor.EquippedItem, actor.EquippedBGItem }
						for _, item in pairs(equipped) do
							if item and IsHDFirearm(item) then
								local item = ToHDFirearm(item)
								local ammo = item:GetNumberValue("FA_RoundCount")
								if ammo >= 0 then
									local capacity = item:GetNumberValue("FA_MaxCapacity")
									local maxAmmo = item:GetNumberValue("MagazineCount") * capacity
									--TODO: fix bad code
									local gain = capacity
									local newAmmo = ammo + gain
									if newAmmo > maxAmmo then
										gain = gain - (newAmmo - maxAmmo)
										newAmmo = maxAmmo
									end
									local supplyCost = gain
										/ capacity
										* math.sqrt(1 + math.abs(item:GetGoldValue(0, 1, 1)))
									if ammo < maxAmmo and supplyCost < self.supplyCount then
										if item.Magazine and item.Magazine.Discardable then
											table.insert(self.gibs, item.Magazine:GetModuleAndPresetName())
										end

										item:SetNumberValue("FA_RoundCount", newAmmo)
										self.supplyDelay = self.supplyDelay + 100
										self.supplyCount = self.supplyCount - supplyCost
										supplied = true

										actor:FlashWhite(50)
										local effect = CreateMOPixel("Text Effect", "4GSC.rte")
										effect.PresetName = "+ " .. gain
										effect.Pos = actor.AboveHUDPos + Vector(5, 0)
										effect.Vel = Vector(0, -0.1)
										MovableMan:AddParticle(effect)
										break
									end
								end
							end
						end
						if not supplied then
							for item in actor.Inventory do
								if self.supplyCount == 0 then
									break
								end
								if IsHDFirearm(item) then
									item = ToHDFirearm(item)
									local ammo = item:GetNumberValue("FA_RoundCount")
									if ammo >= 0 then
										local capacity = item:GetNumberValue("FA_MaxCapacity")
										local maxAmmo = item:GetNumberValue("MagazineCount") * capacity
										--TODO: fix bad code
										local gain = capacity
										local newAmmo = ammo + gain
										if newAmmo > maxAmmo then
											gain = gain - (newAmmo - maxAmmo)
											newAmmo = maxAmmo
										end
										local supplyCost = gain
											/ capacity
											* math.sqrt(1 + math.abs(item:GetGoldValue(0, 1, 1)))
										if ammo < maxAmmo and supplyCost < self.supplyCount then
											item:SetNumberValue("FA_RoundCount", newAmmo)
											self.supplyDelay = self.supplyDelay + 100
											self.supplyCount = self.supplyCount - supplyCost
											supplied = true

											actor:FlashWhite(50)
											local effect = CreateMOPixel("Text Effect", "4GSC.rte")
											effect.PresetName = "+ " .. gain
											effect.Pos = actor.AboveHUDPos + Vector(5, 0)
											effect.Vel = Vector(0, -0.1)
											MovableMan:AddParticle(effect)
											break
										end
									end
								end
							end
						end
					end
				end
				if supplied then
					self.resupplySound:Play(self.Pos)
					self.Mass = (self.origMass + self.origMass * self.supplyCount / self.maxCount) * 0.5
				end
			else
				self.supplyDelay = self.supplyDelayMax * 0.5
			end
			self.actors = {}
			if self.supplyCount ~= 0 then
				for actor in MovableMan.Actors do
					if
						(IsAHuman(actor) or IsACrab(actor))
						and SceneMan:ShortestDistance(self.Pos, actor.Pos, SceneMan.SceneWrapsX).Magnitude
							< self.supplyRadius
					then
						actor = IsAHuman(actor) and ToAHuman(actor) or ToACrab(actor)
						table.insert(self.actors, actor)
					end
				end
			else
				self.Frame = 1 --Empty
				self.HUDVisible = false
				self.UnPickupable = true
				self.ToSettle = true
				--self:GibThis();
			end
		end
	end
end
function Destroy(self)
	if MovableMan:ValidMO(self) then
		for i = 1, math.sqrt(self.supplyCount) do
			local gib = CreateMagazine(self.gibs[math.random(#self.gibs)])
			local offset = Vector(self.Radius * 0.5, 0):RadRotate(math.random() * math.pi * 2)
			gib.Pos = self.Pos + offset
			gib.Vel = self.Vel + Vector(offset.X, offset.Y):SetMagnitude(math.random(10))
			MovableMan:AddParticle(gib)
		end
	end
	for player = Activity.PLAYER_1, Activity.MAXPLAYERCOUNT - 1 do
		local menu = self.activity:GetBuyGUI(player)
		if
			self.activity:PlayerActive(player)
			and self.activity:PlayerHuman(player)
			and menu:GetOwnedItemsAmount("4GSC.rte/Ammo Box") == 0
		then
			--menu:AddAlwaysAllowedItem("4GSC.rte/Ammo Box");
			menu:SetOwnedItemsAmount("4GSC.rte/Ammo Box", menu:GetOwnedItemsAmount("4GSC.rte/Ammo Box") + 1)
		end
	end
end
