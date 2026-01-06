function NoGravityScript:StartScript()
	self.originalSceneAcc = SceneMan.Scene.GlobalAcc * 1;
	SceneMan.Scene.GlobalAcc = Vector(0, 0.001);
	self.moveSpeed = 0.001;
end

function NoGravityScript:EndScript()
	SceneMan.Scene.GlobalAcc = self.originalSceneAcc;
end

function NoGravityScript:UpdateScript()
	for actor in MovableMan.Actors do
		if IsAHuman(actor) then
			actor = ToAHuman(actor);
			local stillness = 1 / (1 + (actor.Vel.Magnitude + math.abs(actor.AngularVel) * 0.1) * 0.1);

			if actor.Status < Actor.INACTIVE then
				local controller = actor:GetController();
				local aimAngle = actor:GetAimAngle(false);
				local playerControlled = actor:IsPlayerControlled();
				actor.Status = Actor.UNSTABLE;

				--[[Re-orient the actor at 180 degrees
				if actor.RotAngle > math.pi then
					actor.RotAngle = actor.RotAngle - (math.pi * 2);
				elseif actor.RotAngle < -math.pi then
					actor.RotAngle = actor.RotAngle + (math.pi * 2);
				end]]
				--
				local targetAngle = 0;
				local moveSpeed = 0.001;

				if playerControlled then
					if actor.FGArm then
						local moID = SceneMan:CastMORay(
							actor.FGArm.Pos,
							Vector(actor.FGArm.MaxLength * actor.FlipFactor * math.random(), 0):RadRotate(
								aimAngle + RangeRand(-0.5, 0.5)
							),
							actor.ID,
							Activity.NOTEAM,
							rte.grassID,
							true,
							3
						);

						local item = MovableMan:GetMOFromID(moID);

						if moID ~= rte.NoMOID and item and IsMOSRotating(item) then
							item = ToMOSRotating(item):GetRootParent();

							if IsHeldDevice(item) then
								actor.ItemInReach = ToHeldDevice(item);
							end
						end
					end

					local limbs = { actor.FGArm, actor.BGArm, actor.FGFoot, actor.BGFoot };

					for _, limb in pairs(limbs) do
						if limb then
							local checkPos = limb.HandPos or limb.Pos;

							if checkPos then
								checkPos = checkPos
									+ Vector(0, 1)
									+ SceneMan
										:ShortestDistance(actor.Pos, checkPos, SceneMan.SceneWrapsX)
										:SetMagnitude(1);

								local terrCheck = SceneMan:GetTerrMatter(checkPos.X, checkPos.Y);

								if terrCheck ~= rte.airID then
									moveSpeed = math.min(SceneMan:GetMaterialFromID(terrCheck).Friction * 0.1, 1);
									break;
								end
							end
						end
					end

					moveSpeed = moveSpeed * stillness;

					if actor.Status == Actor.UNSTABLE then
						targetAngle = -math.pi * 0.5; -- + (actor.Jetpack and (actor.Jetpack.EmitAngle - math.pi * 1.5) or 0);
						
						if actor.Jetpack then
							actor.Jetpack.EmitAngle = targetAngle;
						end
					end

					--actor.Status = math.abs(aimAngle) > 1 and Actor.UNSTABLE or actor.Status;

					if controller:IsState(Controller.BODY_JUMP) then
						--controller:SetState(Controller.BODY_JUMP, false);
						actor.Vel = actor.Vel
							+ Vector(0, -moveSpeed * 0.5)
							+ Vector(moveSpeed * 0.5, 0):RadRotate(actor:GetAimAngle(true));
					elseif controller:IsState(Controller.BODY_CROUCH) then
						--controller:SetState(Controller.BODY_CROUCH, false);	-- Avoid flinging yourself forwards?
						actor.Vel = actor.Vel
							+ Vector(0, moveSpeed * 0.5)
							- Vector(moveSpeed * 0.5, 0):RadRotate(actor:GetAimAngle(true));
					elseif controller:IsState(Controller.AIM_UP) or controller:IsState(Controller.AIM_DOWN) then
						actor.Vel = actor.Vel + Vector(0, -moveSpeed * math.sin(aimAngle));
					else
						if controller:IsState(Controller.MOVE_RIGHT) then
							actor.Vel = actor.Vel
								+ Vector(moveSpeed * 0.5, 0)
								+ Vector(moveSpeed * 0.5, 0):RadRotate(actor:GetAimAngle(true));
						end

						if controller:IsState(Controller.MOVE_LEFT) then
							actor.Vel = actor.Vel
								+ Vector(-moveSpeed * 0.5, 0)
								+ Vector(moveSpeed * 0.5, 0):RadRotate(actor:GetAimAngle(true));
						end
					end
				end

				--actor.Status = stillness < 0.66 and Actor.UNSTABLE or actor.Status;
				actor.AngularVel = actor.AngularVel * (1 - stillness)
					- (actor.RotAngle - (aimAngle + targetAngle) * actor.FlipFactor) * 5 * stillness;
			end
		end
	end
end
--[[
function NoGravityScript:UpdateScript()
	for actor in MovableMan.Actors do
		if IsAHuman(actor) then
			actor = ToAHuman(actor)
			if actor.Health > 0 then
				actor.Status = Actor.UNSTABLE;
				actor.AngularVel = actor.AngularVel * 0.99/math.sqrt(math.abs(actor.AngularVel * 0.05) + 1);
				actor.RotAngle = actor:GetAimAngle(true) - math.pi * 0.5;
--angularvel-based ver:
			--	local ang = actor.RotAngle - (actor:GetAimAngle(false)-1.57)*actor.FlipFactor;	-- pi/2 = ~1.57
			--	if ang < 0 then
			--		actor.AngularVel = actor.AngularVel + 0.005*actor.Health*math.sqrt(math.abs(ang));
			--	elseif ang > 0 then
			--		actor.AngularVel = actor.AngularVel - 0.005*actor.Health*math.sqrt(math.abs(ang));
			--	end
				local ctrl = actor:GetController();
				local factor = math.sqrt(math.abs(actor.Health))/(actor.Vel.Magnitude + 1);
				if ctrl:IsState(Controller.BODY_JUMP) or ctrl:IsState(Controller.MOVE_RIGHT) or ctrl:IsState(Controller.MOVE_LEFT) then
					actor.Vel = actor.Vel + Vector(self.moveSpeed * factor, 0):RadRotate(actor:GetAimAngle(true));
				end
				if ctrl:IsState(Controller.MOVE_RIGHT) then
					actor.Vel = actor.Vel + Vector(self.moveSpeed * factor, 0);
				end
				if ctrl:IsState(Controller.MOVE_LEFT) then
					actor.Vel = actor.Vel + Vector(-self.moveSpeed * factor, 0);
				end
				if ctrl:IsState(Controller.BODY_CROUCH) then
					ctrl:SetState(Controller.BODY_CROUCH, false);	-- avoid flinging yourself forwards
					actor.Vel = actor.Vel + Vector(0, self.moveSpeed * factor);
				end
				if actor.FGArm then
					local moID = SceneMan:CastMORay(actor.FGArm.Pos, Vector(actor.FGArm.MaxLength * self.FlipFactor * math.random(), 0):RadRotate(aimAngle + RangeRand(-0.5, 0.5), actor.ID, Activity.NOTEAM, rte.grassID, true, 3);
					local item = MovableMan:GetMOFromID(moID);
					if moID ~= rte.NoMOID and item and IsMOSRotating(item) then
						item = ToMOSRotating(item):GetRootParent();
						if IsHeldDevice(item) then
							actor.ItemInReach = item;
						end
					end
				end
			end
		end
	end
end]]
--
