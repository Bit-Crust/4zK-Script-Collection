function GibNerfScript:StartScript()
	local var = {};
	
	var.checkDelay = 100;
	var.checkTimer = Timer();
	var.gibShrinkRatio = 0.01;
	var.gibTable = {};

	self.var = var;
end

function GibNerfScript:UpdateScript()
	if self.checkTimer:IsPastSimMS(self.checkDelay) then -- check about every 6th frame
		self.checkTimer:Reset();

		for part in MovableMan.Particles do
			if
				part.HitsMOs == true
				and part.Team == -1
				and string.find(part.PresetName, "Gib")
				and part.GetsHitByMOs == false
			then
				local chances = (part.Mass + part.Diameter - part.Vel.Magnitude) * 10;

				if part.Age > chances then
					part.HitsMOs = false;
				elseif part.Age < self.checkDelay and math.random(math.sqrt(chances)) < 10 and IsMOSRotating(part) then
					table.insert(self.gibTable, {
						part = ToMOSRotating(part),
						ratio = RangeRand(-self.gibShrinkRatio, -self.gibShrinkRatio / 10),
					});

					part.HitsMOs = false;
				end
			end
		end
	end

	for i = 1, #self.gibTable do
		local gib = self.gibTable[i];

		if gib and gib.part and IsMOSRotating(gib.part) then
			gib.part.ToSettle = false;
			gib.part.Scale = gib.part.Scale + gib.ratio;

			if gib.part.TravelImpulse.Magnitude > 0 then
				self.gibTable[i] = nil;
			end

			if gib.part.Scale < 0 then
				gib.part.ToDelete = true;
			end
		else
			self.gibTable[i] = nil;
		end
	end
end
