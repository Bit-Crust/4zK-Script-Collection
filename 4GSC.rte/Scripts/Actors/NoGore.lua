function NoGoreScript:StartScript()
	for entity in PresetMan:GetAllEntities() do
		entity.Scale = 0;
		if entity.Count then
			entity.Count = 0;
			--print(entity)
		end
		if IsMOSRotating(entity) then
		end
	end
end

function NoGoreScript:UpdateScript()
	local gibClear;
	gibClear = function(mo)
		if IsHeldDevice(mo) then
			return;
		end
		--[[if IsAEmitter(mosr) then
			local aemitter = ToAEmitter(mosr)
			for emission in aemitter.Emissions do
				emission.ParticleCount = 0;
			end
		end--]]
		if IsMOSRotating(mo) then
			local mosr = ToMOSRotating(mo);
			for attachable in mosr.Attachables do
				attachable.ParentBreakWound = nil;
				attachable.BreakWound = nil;
				gibClear(attachable);
			end
			for wound in mosr.Wounds do
				mosr:RemoveWounds(1);
			end
			for gib in mosr.Gibs do
				gib.Count = 0;
			end
		end
		if IsMOSprite(mo) then
			local mos = ToMOSprite(mo);
			mos:SetEntryWound("", "");
			mos:SetExitWound("", "");
		end
	end
	
	for _, set in pairs{ MovableMan.Actors, MovableMan.AddedActors, MovableMan.AddedParticles, MovableMan.Particles } do
		for thing in set do
			gibClear(thing);
		end
	end
end