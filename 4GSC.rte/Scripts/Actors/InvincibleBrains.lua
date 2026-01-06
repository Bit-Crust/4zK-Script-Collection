function InvincibleBrainsScript:UpdateScript()
	for actor in MovableMan.Actors do
		if actor and actor:HasObjectInGroup("Brains") then
			if not actor:NumberValueExists("Invincible Brains") then
				actor:SetNumberValue("Invincible Brains", 1);
				actor.MissionCritical = true;
				for mo in MovableMan:GetMOsInRadius(actor.Pos, actor.Radius, -1, false) do
					if mo and IsMOSRotating(mo) and not IsHeldDevice(mo) and ToMOSRotating(mo).RootID == actor.ID then

						mo = ToMOSRotating(mo);
						
						mo.GibWoundLimit = 0;
						mo.GibImpulseLimit = 0;
						mo.DamageMultiplier = 0;
						
						if IsAttachable(mo) then
							ToAttachable(mo).JointStrength = 0;
							ToAttachable(mo).JointStiffness = 0.5;
						end
					end
				end
				local limbs;
				if IsAHuman(actor) then
					actor = ToAHuman(actor);
					limbs = {actor.Head, actor.FGArm, actor.BGArm, actor.FGLeg, actor.BGLeg};
				elseif IsACrab(actor) then
					actor = ToACrab(actor);
					limbs = {actor.Turret, actor.RFGLeg, actor.LFGLeg, actor.RBGLeg, actor.LBGLeg};
				end
				if limbs then
					for i = 1, #limbs do
						local limb = limbs[i];
						if limb then
							limb.GetsHitByMOs = false;	-- This seems to be the only way to prevent limbs from breaking
						end
					end
				end
			end
			if actor.Vel.Magnitude + math.abs(actor.AngularVel) > 500 then
				actor.Vel = actor.Vel * 0.5;
				actor.AngularVel = actor.AngularVel * 0.5;
			end
			actor.Health = actor.MaxHealth;
			actor:RemoveWounds(999);
			if actor.EquippedItem then
				ToMOSRotating(actor.EquippedItem):RemoveWounds(999);
			end
		end
	end
end