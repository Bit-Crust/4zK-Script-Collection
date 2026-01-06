function DoubleRoFScript:StartScript()
	self.multiplier = 2;
end
function DoubleRoFScript:UpdateScript()
	for actor in MovableMan.AddedActors do
		for item in actor.Inventory do
			if IsHDFirearm(item) then
				ToHDFirearm(item).RateOfFire = ToHDFirearm(item).RateOfFire * self.multiplier;
			elseif IsActor(item) then
				for inventory in ToActor(item).Inventory do
					if IsHDFirearm(inventory) then
						ToHDFirearm(inventory).RateOfFire = ToHDFirearm(inventory).RateOfFire * self.multiplier;
					end
				end
			end
		end
		local item;
		if IsAHuman(actor) then
			item = ToAHuman(actor).EquippedItem;
			if item and IsHDFirearm(item) then
				ToHDFirearm(item).RateOfFire = ToHDFirearm(item).RateOfFire * self.multiplier;
			end
			item = ToAHuman(actor).EquippedBGItem;
			if item and IsHDFirearm(item)then
				ToHDFirearm(item).RateOfFire = ToHDFirearm(item).RateOfFire * self.multiplier;
			end
		elseif IsACrab(actor) then
			item = ToACrab(actor).EquippedItem;
			if item and IsHDFirearm(item) then
				ToHDFirearm(item).RateOfFire = ToHDFirearm(item).RateOfFire * self.multiplier;
			end
		end
	end
	for item in MovableMan.AddedItems do
		if IsHDFirearm(item) then
			ToHDFirearm(item).RateOfFire = ToHDFirearm(item).RateOfFire * self.multiplier;
		end
	end
end