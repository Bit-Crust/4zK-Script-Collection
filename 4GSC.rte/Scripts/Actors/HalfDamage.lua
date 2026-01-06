function HalfDamageScript:StartScript()
	self.humanLimbIndices = { "Head", "FGArm", "BGArm", "FGLeg", "BGLeg" };
	self.crabLimbIndices = { "Turret", "RightFGArm", "RightBGArm", "LeftFGLeg", "LeftBGLeg" };
	
	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function HalfDamageScript:EndScript()
	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, true);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, true);
	end
end

function HalfDamageScript:UpdateScript()
	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function HalfDamageScript:CheckActorAndContents(actor, reverse)
	if not actor:NumberValueExists("HalfDamageScript") then
		self:MarkDoubleDamage(actor, reverse);
	end

	for item in actor.Inventory do
		if IsActor(item) then
			self:CheckActorAndContents(ToActor(item), reverse);
		end
	end
end

function HalfDamageScript:MarkDoubleDamage(actor, reverse)
	if not reverse then
		actor:SetNumberValue("HalfDamageScript", 1);
		actor.DamageMultiplier = actor.DamageMultiplier / 2;
	else
		actor:RemoveNumberValue("HalfDamageScript");
		actor.DamageMultiplier = actor.DamageMultiplier * 2;
	end

	local isAHuman = IsAHuman(actor);

	if isAHuman or IsACrab(actor) then
		local limbList = isAHuman and self.humanLimbIndices or self.crabLimbIndices;
		local classedActor = isAHuman and ToAHuman(actor) or ToACrab(actor);

		for i, limbName in ipairs(limbList) do
			local limb = classedActor[limbName];

			if limb then
				if not reverse then
					limb:SetNumberValue("HalfDamageScript", 1);
					limb.DamageMultiplier = limb.DamageMultiplier / 2;
				else
					limb:RemoveNumberValue("HalfDamageScript");
					limb.DamageMultiplier = limb.DamageMultiplier * 2;
				end
			end
		end
	end
end