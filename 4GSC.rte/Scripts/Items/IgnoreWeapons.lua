function IgnoreWeaponsScript:StartScript()
	self.woundTransferChance = 0.4
end
function IgnoreWeaponsScript:UpdateScript()
	for actor in MovableMan.Actors do
		if
			IsAHuman(actor)
			and ToAHuman(actor).EquippedItem
			and ToAHuman(actor).EquippedItem.ClassName == "HDFirearm"
		then
			actor = ToAHuman(actor)
			local item = ToHDFirearm(actor.EquippedItem)
			if
				item.WoundCount > item:GetNumberValue("IgnoreWeapons LastWoundCount")
				and math.random() < self.woundTransferChance
			then
				local parts = { actor, actor.FGArm, actor.BGArm }
				local target = parts[math.random(#parts)]
				if target and (item.Material.StructuralIntegrity * 1.2) > target.Material.StructuralIntegrity then
					local dist = SceneMan:ShortestDistance(target.Pos, item.Pos, SceneMan.SceneWrapsX)
					target:AddWound(
						CreateAEmitter(target:GetEntryWoundPresetName()),
						dist:SetMagnitude(target.Radius * 0.3),
						false
					)
					item:RemoveWounds(1)
				end
			end
			item:SetNumberValue("IgnoreWeapons LastWoundCount", item.WoundCount)
		end
	end
end
