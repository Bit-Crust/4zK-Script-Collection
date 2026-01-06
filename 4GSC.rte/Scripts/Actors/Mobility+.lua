-- 13/09/19	changed into "lunge" type jump
-- 05/01/20 removed "lunge", added extra features involving movement on top of MOs and terrain
-- 20/03/20 added angular velocity when jumping
-- 20/07/20 utilized AHuman feet, changed pseudoforces to AddAbsForce (which is hopefully better)
-- 22/02/22	added double jump jetpack mechanic
function MobilityPlusScript:StartScript()
	self.jumpStrength = 100;		-- Variable
	-- AI gets less frequent updates in order to boost performance
	self.updateTimer = Timer();
	self.updateDelay = math.ceil(TimerMan.DeltaTimeMS);
	self.jumpSound = {};
	self.jumpSound.soft = CreateSoundContainer("Mobility+ Jump Soft", "4GSC.rte");
	self.jumpSound.hard = CreateSoundContainer("Mobility+ Jump Hard", "4GSC.rte");
end
-- Be warned: this script is a bastard
function MobilityPlusScript:UpdateScript()
	MobilityPlusEnabled = true;	-- Global indicator for cross-compatibility
	for actor in MovableMan.Actors do
		-- Age check is to skip first few frames as reading legs bugs out for some reason?
		if actor.Status < Actor.UNSTABLE and actor.Age > 50 and (actor:IsPlayerControlled() or self.updateTimer:IsPastSimMS(self.updateDelay)) then
			local legs = {};
			local hasFeet = false;
			if IsAHuman(actor) then
				actor = ToAHuman(actor);
				if actor.FGFoot or actor.BGFoot then
					legs = {actor.FGFoot, actor.BGFoot};
					hasFeet = true;
				else
					legs = {actor.FGLeg, actor.BGLeg};
				end
			elseif IsACrab(actor) then
				actor = ToACrab(actor);
				legs = {actor.RFGLeg, actor.LFGLeg};
			end
			local mo;
			local ctrl = actor:GetController();
			local dir, angVel, ground = 0, 0, 0;
			if ctrl:IsState(Controller.MOVE_LEFT) then
				dir = dir - 1;
			end
			if ctrl:IsState(Controller.MOVE_RIGHT) then
				dir = dir + 1;
			end
			local actorVelFactor = 1 + actor.Vel.Magnitude * 0.5;
			for _, leg in pairs(legs) do
				if leg then
					local legVec = Vector((5 + math.abs(dir) + (ToMOSprite(leg):GetSpriteWidth() + leg.SpriteOffset.X) * (leg.Frame/leg.FrameCount)) * leg.FlipFactor, 0):RadRotate(leg.RotAngle);
					local checkPos = Vector();
					if hasFeet then
						checkPos = leg.Pos + Vector(0, 2 + math.abs(dir *  2));
					else
						checkPos = leg.Pos + legVec;
					end
					local terrCheck = SceneMan:GetTerrMatter(checkPos.X, checkPos.Y);
					local moCheck = SceneMan:GetMOIDPixel(checkPos.X, checkPos.Y);
					if moCheck ~= rte.NoMOID then
						mo = MovableMan:GetMOFromID(moCheck);
						if mo and mo.RootID ~= actor.ID and mo.Diameter > actor.Radius then
							ground = ground * 0.5 + (math.min(mo.Material.StructuralIntegrity, 100) * 0.2 + mo.Material.Friction) * 0.2 + 1;
							-- Simulate some half-assed pseudo-forces
							if not ctrl:IsState(Controller.BODY_JUMP) then
								if mo.ID ~= mo.RootID then
									local rootMO = MovableMan:GetMOFromID(mo.RootID);
									if rootMO.ID ~= rte.NoMOID and IsAttachable(mo) then
										mo = rootMO;
									end
								end
								mo:AddAbsForce((SceneMan.GlobalAcc + actor.Vel) * actor.Mass, checkPos);
								actor.Vel = (actor.Vel + mo.Vel) * 0.5 - (SceneMan.GlobalAcc * TimerMan.DeltaTimeSecs) * 0.5 + Vector(dir * actor:GetLimbPathSpeed(1), -math.abs(dir)) * (1.5 - 1.5/ground)/actorVelFactor;
								break;
							end
						end
					end
					if terrCheck ~= rte.airID then
						local mat = SceneMan:GetMaterialFromID(terrCheck);
						ground = ground * 0.5 + (math.min(mat.StructuralIntegrity, 100) * 0.1 + mat.Friction) * 0.1 + 1;
						if IsACrab(actor) then
							dir = dir * 0.5;
							actor.AngularVel = (actor.AngularVel - math.sin(actor.RotAngle)) * 0.75;
						end
					end
					if (actor.Vel.X * dir) < 5 then	-- Allows slight aerial control, like in most 2D games
						actor.Vel.X = actor.Vel.X + dir/(5 + actorVelFactor * 5);
					end
				end
			end
			if ground > 0 and ctrl:IsState(Controller.BODY_JUMPSTART) then
				self:Jump(actor, ground, mo, angVel);
				ctrl:SetState(Controller.BODY_JUMPSTART, false);
				ctrl:SetState(Controller.BODY_JUMP, false);
			elseif ctrl:IsState(Controller.BODY_JUMP) and actor:NumberValueExists("M+Jumped") then
				ctrl:SetState(Controller.BODY_JUMPSTART, false);
				ctrl:SetState(Controller.BODY_JUMP, false);
			else
				actor:RemoveNumberValue("M+Jumped");
			end
		end
	end
	if self.updateTimer:IsPastSimMS(self.updateDelay) then
		self.updateTimer:Reset();
	end
end
function MobilityPlusScript:Jump(actor, ground, mo, angVel)
	if ground > 1 then
		actor:SetNumberValue("M+Jumped", 1);
	end
	local flip = actor.FlipFactor;
	-- Jump backwards if strafing
	if actor:GetController():IsState(Controller.MOVE_RIGHT) then
		flip = 1;
	elseif actor:GetController():IsState(Controller.MOVE_LEFT) then
		flip = -1;
	end
	if actor.Mass > 1 then
		local moVel, jump = 0, 1;
		if actor.Jetpack then	-- Cut jump boost when already jetpacking
			jump = jump * 0.7;
		end
		local power = (actor:NumberValueExists("JumpPower") and actor:GetNumberValue("JumpPower") or self.jumpStrength) * math.sqrt(actor.Mass) * (1 - 1/ground)-- * math.sqrt(actor.Radius)/math.sqrt(actor.Mass) * jump;
		local jumpVec = Vector(0, -power) + Vector(power * 0.5 * flip, 0):RadRotate(actor:GetAimAngle(false) * actor.FlipFactor);
		if mo and mo.Mass > 1 then
			-- Again with super hacky force simulation
			mo:AddImpulseForce(jumpVec/(-math.sqrt(mo.Mass)), Vector());
			moVel = mo.Vel.Magnitude;
		end
		actor.Vel = actor.Vel * 0.9;-- + jumpVec/math.sqrt(1 + moVel);
		actor:AddImpulseForce(jumpVec, Vector());
		actor.AngularVel = actor.AngularVel - actor.Vel.X/(1 + actor.Vel.Magnitude * 0.1);
		--if (actor.Vel.Magnitude + math.abs(actor.AngularVel)) > 20 then
		--	actor.Status = Actor.UNSTABLE;
		--end
	end
	local jumpSound = ground > 3 and self.jumpSound.hard or self.jumpSound.soft;
	jumpSound:Play(actor.Pos);
end
function MobilityPlusScript:PauseScript()
	MobilityPlusEnabled = false;
end