function NoHeadScript:StartScript()
	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function NoHeadScript:EndScript()
	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, true);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, true);
	end
end

function NoHeadScript:UpdateScript()
	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function NoHeadScript:CheckActorAndContents(actor, reverse)
	for item in actor.Inventory do
		if IsActor(item) then
			self:CheckActorAndContents(ToActor(item), reverse);
		end
	end

	if IsAHuman(actor) then
		self:MarkHumanNoHead(ToAHuman(actor), reverse);
	end
end

function NoHeadScript:MarkHumanNoHead(human, reverse)
	local head = human.Head;

	if head then
		self:MarkNonExistentRecursive(head, reverse);
	end
end

function NoHeadScript:MarkNonExistentRecursive(parent, reverse)
	for attachable in parent.Attachables do
		self:MarkNonExistentRecursive(attachable, reverse);
	end

	self:MarkNonExistent(parent, reverse);
end

function NoHeadScript:MarkNonExistent(attachable, reverse)
	if not reverse then
		if not attachable:NumberValueExists("NoHeadScript") then
			attachable:SetNumberValue("NoHeadScript_oldScale", attachable.Scale);
			attachable:SetNumberValue("NoHeadScript_wasHitsMOs", attachable.HitsMOs and 1 or -1);
			attachable:SetNumberValue("NoHeadScript_wasGetsHitByMOs", attachable.GetsHitByMOs and 1 or -1);
			attachable:SetNumberValue("NoHeadScript_oldGibWoundLimit", attachable.GibWoundLimit);
			attachable:SetNumberValue("NoHeadScript_oldGibImpulseLimit", attachable.GibImpulseLimit);
			attachable:SetNumberValue("NoHeadScript_oldDamageMultiplier", attachable.DamageMultiplier);

			attachable.Scale = 0;
			attachable.HitsMOs = false;
			attachable.GetsHitByMOs = false;
			attachable.GibWoundLimit = 0;
			attachable.GibImpulseLimit = 0;
			attachable.DamageMultiplier = 0;

			attachable:SetNumberValue("NoHeadScript", 1);
		end
	else
		if attachable:NumberValueExists("NoHeadScript") then
			attachable.Scale = attachable:GetNumberValue("NoHeadScript_oldScale");
			attachable.HitsMOs = 1 == attachable:GetNumberValue("NoHeadScript_wasHitsMOs");
			attachable.GetsHitByMOs = 1 == attachable:GetNumberValue("NoHeadScript_wasGetsHitByMOs");
			attachable.GibWoundLimit = attachable:GetNumberValue("NoHeadScript_oldGibWoundLimit");
			attachable.GibImpulseLimit = attachable:GetNumberValue("NoHeadScript_oldGibImpulseLimit");
			attachable.DamageMultiplier = attachable:GetNumberValue("NoHeadScript_oldDamageMultiplier");
			
			attachable:RemoveNumberValue("NoHeadScript");
			attachable:RemoveNumberValue("NoHeadScript_oldScale");
			attachable:RemoveNumberValue("NoHeadScript_wasHitsMOs");
			attachable:RemoveNumberValue("NoHeadScript_wasGetsHitByMOs");
			attachable:RemoveNumberValue("NoHeadScript_oldGibWoundLimit");
			attachable:RemoveNumberValue("NoHeadScript_oldGibImpulseLimit");
			attachable:RemoveNumberValue("NoHeadScript_oldDamageMultiplier");
		end
	end
end