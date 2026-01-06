--This just crashes sometimes... dunno why
function Create(self)
	local actor = self:GetRootParent();
	if actor and IsAHuman(actor) then
		actor = ToAHuman(actor);
		local name = tostring(string.gsub(self.PresetName, "Thrown ", ""));
		if actor:EquipNamedDevice(name, false) then
			actor:RemoveInventoryItem(name);
		end
	end
end
function OnDetach(self, exParent)
	for att in self.Attachables do
		att.CollidesWithTerrainWhileAttached = true;
		self.item = att;
	end
end
function Destroy(self)
	if self.item and MovableMan:ValidMO(self.item) then
		self.item.CollidesWithTerrainWhileAttached = false;
		local particleCount = self.item.Radius;
		local spread = self.item.AngularVel * TimerMan.DeltaTimeSecs * 0.5;
		for i = 0, particleCount - 1 do
			local damagePar = CreateMOPixel("Smack Particle", "Base.rte");
			damagePar.Mass = self.item.Mass/particleCount;
			damagePar.Sharpness = 1;

			damagePar.Pos = self.PrevPos;
			damagePar.Vel = Vector(self.PrevVel.X, self.PrevVel.Y):RadRotate(spread * 0.5 - spread * i/(particleCount - 1)) * 1.5;

			damagePar:SetWhichMOToNotHit(self.item, -1);
			MovableMan:AddParticle(damagePar);
		end
	end
end