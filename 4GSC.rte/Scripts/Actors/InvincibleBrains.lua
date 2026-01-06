function InvincibleBrainsScript:StartScript()
	self.humanLimbIndices = { "Head", "FGArm", "BGArm", "FGLeg", "BGLeg" };
	self.crabLimbIndices = { "Turret", "RightFGArm", "RightBGArm", "LeftFGLeg", "LeftBGLeg" };

	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function InvincibleBrainsScript:EndScript()
	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, true);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, true);
	end
end

function InvincibleBrainsScript:UpdateScript()
	for actor in MovableMan.Actors do
		self:CheckActorAndContents(actor, false);
	end

	for actor in MovableMan.AddedActors do
		self:CheckActorAndContents(actor, false);
	end
end

function InvincibleBrainsScript:CheckActorAndContents(actor, reverse)
	for item in actor.Inventory do
		if IsActor(item) then
			self:CheckActorAndContents(ToActor(item), reverse);
		end
	end

	if actor:IsInGroup("Brains") then
		self:MarkInvincible(actor, reverse);
	end
end

function InvincibleBrainsScript:MarkInvincible(actor, reverse)
	if not reverse then
		-- protection against in-source "too fast metric"
		if actor.Vel.Magnitude + math.abs(actor.AngularVel) > 500 then
			actor.Vel = actor.Vel * 0.5;
			actor.AngularVel = actor.AngularVel * 0.5;
		end

		actor.Health = actor.MaxHealth;
		actor:RemoveWounds(999);
		local fgItem = actor.EquippedItem;
		local bgItem = actor.EquippedBGItem;

		if fgItem then
			fgItem:RemoveWounds(999);
		end

		if bgItem then
			bgItem:RemoveWounds(999);
		end

		self:MarkMosrInvincibleRecursive(actor, false);
	else
		self:MarkMosrInvincibleRecursive(actor, true);
	end
end

function InvincibleBrainsScript:MarkMosrInvincibleRecursive(mosrotating, reverse)
	for attachable in mosrotating.Attachables do
		self:MarkMosrInvincibleRecursive(attachable, reverse);
	end
	
	if not reverse then
		if not mosrotating:NumberValueExists("InvincibleBrainsScript") then
			mosrotating:SetNumberValue("InvincibleBrainsScript_wasMissionCritical", mosrotating.MissionCritical and 1 or -1);
			mosrotating:SetNumberValue("InvincibleBrainsScript_wasGetsHitByMOs", mosrotating.GetsHitByMOs and 1 or -1);
			mosrotating:SetNumberValue("InvincibleBrainsScript_originalGibWoundLimit", mosrotating.GibWoundLimit);
			mosrotating:SetNumberValue("InvincibleBrainsScript_originalGibImpulseLimit", mosrotating.GibImpulseLimit);
			mosrotating:SetNumberValue("InvincibleBrainsScript_originalDamageMultiplier", mosrotating.DamageMultiplier);

			if IsAttachable(mosrotating) then
				local attachable = ToAttachable(mosrotating);
				attachable:SetNumberValue("InvincibleBrainsScript_originalJointStrength", attachable.JointStrength);
				attachable.JointStrength = 999999999;
			end

			mosrotating.MissionCritical = true;
			mosrotating.GetsHitByMOs = false;
			mosrotating.GibWoundLimit = 999999999;
			mosrotating.GibImpulseLimit = 999999999;
			mosrotating.DamageMultiplier = 0;

			mosrotating:SetNumberValue("InvincibleBrainsScript", 1);
		end
	else
		if mosrotating:NumberValueExists("InvincibleBrainsScript") then
			mosrotating.MissionCritical = 1 == mosrotating:GetNumberValue("InvincibleBrainsScript_wasMissionCritical");
			mosrotating.GetsHitByMOs = 1 == mosrotating:GetNumberValue("InvincibleBrainsScript_wasGetsHitByMOs");
			mosrotating.GibWoundLimit = mosrotating:GetNumberValue("InvincibleBrainsScript_originalGibWoundLimit");
			mosrotating.GibImpulseLimit = mosrotating:GetNumberValue("InvincibleBrainsScript_originalGibImpulseLimit");
			mosrotating.DamageMultiplier = mosrotating:GetNumberValue("InvincibleBrainsScript_originalDamageMultiplier");
			
			if IsAttachable(mosrotating) then
				local attachable = ToAttachable(mosrotating);
				attachable.JointStrength = attachable:GetNumberValue("InvincibleBrainsScript_originalJointStrength");
				attachable:RemoveNumberValue("InvincibleBrainsScript_originalJointStrength");
			end

			mosrotating:RemoveNumberValue("InvincibleBrainsScript_wasMissionCritical");
			mosrotating:RemoveNumberValue("InvincibleBrainsScript_wasGetsHitByMOs");
			mosrotating:RemoveNumberValue("InvincibleBrainsScript_originalGibWoundLimit");
			mosrotating:RemoveNumberValue("InvincibleBrainsScript_originalGibImpulseLimit");
			mosrotating:RemoveNumberValue("InvincibleBrainsScript_originalDamageMultiplier");
			
			mosrotating:RemoveNumberValue("InvincibleBrainsScript");
		end
	end
end