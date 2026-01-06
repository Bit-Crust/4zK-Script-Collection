function Create(self)
	self.supplyCount = self:NumberValueExists("SupplyCount") and self:GetNumberValue("SupplyCount") or 50;
	self.supplyRadius = self.Radius + 25;
	self.supplyDelayMax = 1000;
	
	self.grenades = {};
	local id = 1;
	while true do
		if self:StringValueExists("Grenade" .. id) then
			table.insert(self.grenades, self:GetStringValue("Grenade" .. id));
			id = id + 1;
		else
			break;
		end
	end
	if #self.grenades == 0 then
		table.insert(self.grenades, "Base.rte/Frag Grenade");
	end

	self.origMass = self.Mass;
	self.supplyTimer = Timer();
	self.supplyDelay = self.supplyDelayMax;
	self.resupplySound = CreateSoundContainer("Device Switch", "Base.rte");
	self.actors = {};
end
function Update(self)
	if self.supplyCount ~= 0 then
		self.AngularVel = self.AngularVel - math.sin(self.RotAngle) * 0.5;
		if self.supplyTimer:IsPastSimMS(self.supplyDelay) then
			self.supplyTimer:Reset();
			local supplied = false;
			if #self.actors > 0 then
				self.supplyDelay = self.supplyDelayMax;
				for _, actor in pairs(self.actors) do
					if self.supplyCount == 0 then
						break;
					end
					if actor and MovableMan:IsActor(actor) and SceneMan:ShortestDistance(self.Pos, actor.Pos, SceneMan.SceneWrapsX):MagnitudeIsLessThan(self.supplyRadius) then
						for _, grenadeName in pairs(self.grenades) do
							local grenade = CreateTDExplosive(grenadeName);
							if not actor:EquipNamedDevice(grenade.PresetName, false) then
								actor:AddInventoryItem(grenade);
								
								self.supplyDelay = self.supplyDelay + 100;
								self.supplyCount = self.supplyCount - 1;
								supplied = true;
								
								actor:FlashWhite(50);
								local effect = CreateMOPixel("Text Effect", "4GSC.rte");
								effect.PresetName = "+1 " .. grenade.PresetName;
								effect.Pos = actor.AboveHUDPos + Vector(5, 0);
								effect.Vel = Vector(0, -0.1);
								MovableMan:AddParticle(effect);
								break;
							end
							DeleteEntity(grenade);
						end
					end
				end
				if supplied then
					self.resupplySound:Play(self.Pos);
				end
			else
				self.supplyDelay = self.supplyDelayMax * 0.5;
			end
			self.actors = {};
			if self.supplyCount ~= 0 then
				for actor in MovableMan.Actors do
					if (IsAHuman(actor) or IsACrab(actor)) and SceneMan:ShortestDistance(self.Pos, actor.Pos, SceneMan.SceneWrapsX):MagnitudeIsLessThan(self.supplyRadius) then
						actor = IsAHuman(actor) and ToAHuman(actor) or ToACrab(actor);
						table.insert(self.actors, actor);
					end
				end
			else
				self.Frame = 1;	--Empty
				self.HUDVisible = false;
				self.UnPickupable = true;
				self.ToSettle = true;
			end
		end
	end
end
function Destroy(self)
	if MovableMan:ValidMO(self) then
		for i = 1, math.sqrt(self.supplyCount) do
			local grenade = CreateTDExplosive(self.grenades[math.random(#self.grenades)]);
			local offset = Vector(self.Radius * 0.5, 0):RadRotate(math.random() * math.pi * 2);
			grenade.Pos = self.Pos + offset;
			grenade.Vel = self.Vel + Vector(offset.X, offset.Y):SetMagnitude(math.random(10));
			MovableMan:AddParticle(grenade);
		end
	end
end