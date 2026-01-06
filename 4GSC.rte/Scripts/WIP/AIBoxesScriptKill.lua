function AIBoxesScriptKill(pieActor)
	local targetTable = {}
	for actor in MovableMan.Actors do
		if
			actor.Team == pieActor.Team
			and not (string.find(actor.PresetName, "AI Box") or actor:HasObjectInGroup("Brains") or actor.ClassName == "ADoor" or actor.PresetName == "Crate" or actor.PresetName == "Drop Crate")
			and actor.Status < Actor.INACTIVE
		then
			local priority = math.ceil((actor.Health / actor.MaxHealth) * actor:GetGoldValue(0, 1, 1))
			table.insert(targetTable, { actor = actor, priority = priority })
		end
	end
	local lowest = { actor = nil, priority = 99999 }
	for i, unit in pairs(targetTable) do
		if unit.priority < lowest.priority then
			lowest = unit
		end
	end
	if lowest.actor then
		lowest.actor.Health = 0
	end
end
