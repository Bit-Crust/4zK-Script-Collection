function StunScript:StartScript()
	self.damage = 0.5;	-- percentage of damage needed
	self.checkTimer = Timer();
	-- carry capacity of actors (0.5 = 50% of actor weight);
	self.carryCap = 0.5;
	-- go over capacity -> actors have difficulties standing up
end
--	50% damage taken
--	-> chance to get stunned
--	(chance relative to amount of health)
function StunScript:UpdateScript()
	if self.checkTimer:IsPastSimMS(67) then	-- check every 4 frames
		self.checkTimer:Reset();
		for actor in MovableMan.Actors do
			if actor.Health > 0 and actor.Status == Actor.STABLE then

				if IsAHuman(actor) then	-- don't target crabs, craft or doors
					actor = ToAHuman(actor)

					local legNum = 1.0;
					if actor.FGLeg and actor.BGLeg then	-- two legs = full power
						legNum = 1.0;
					else
						legNum = 0.7;	-- 1.5*0.7 = 1.05
						if not actor:NumberValueExists("DeLegged") then	-- slow down walking speed as well
							--actor:SetLimbPathSpeed(0, actor:GetLimbPathSpeed(0) * 0.5);
							actor:SetLimbPathSpeed(1, actor:GetLimbPathSpeed(1) * 0.5);
							--actor:SetLimbPathSpeed(2, actor:GetLimbPathSpeed(2) * 0.5);
							actor.LimbPathPushForce = actor.LimbPathPushForce * 0.7;

							actor:SetNumberValue("DeLegged", 1);
						end
					end
					if actor.Jetpack and actor.JetTimeLeft < 1 then	-- this is great lol
						actor.Status = Actor.UNSTABLE;
					end
					if actor:NumberValueExists("MaxMass") then
						if actor.Mass > actor:GetNumberValue("MaxMass") * legNum then	-- this is activated if actor has MaxMass enabled
							-- debug
							-- print(actor.PresetName .. " is " .. actor.Mass-actor:GetNumberValue("MaxMass")*legNum .. " over weight limit!");
							chances = (actor.Mass/(actor:GetNumberValue("MaxMass") * legNum) - 1) * 0.1;
															-- 2 * MaxMass = VERY hard to move
															-- 5 * MaxMass = literally immobile
							if math.random() < chances then	
								actor.Status = Actor.UNSTABLE;
							end
							if actor:IsPlayerControlled() then
								part = CreateMOSParticle("4GSC.rte/Overweight Indicator");
								part.Pos = actor.AboveHUDPos;
								MovableMan:AddParticle(part);
								--PrimitiveMan:DrawTextPrimitive(actor.AboveHUDPos, actor.Mass-actor:GetNumberValue("MaxMass")*legNum .. " overweight!" , true, 1);
							end
						end
					else
						if actor.MaxInventoryMass > 0 then
							actor:SetNumberValue("MaxMass", actor.MaxInventoryMass);
						else				-- MaxMass is read only for now so we go with NumberValue
							local mass = actor.InventoryMass;
							if actor.EquippedItem then	-- crab turret is part of their "initial" mass
								mass = mass + actor.EquippedItem.Mass;
							end
							if actor.EquippedBGItem then
								mass = mass + actor.EquippedBGItem.Mass;
							end
							-- actors can carry n% of their weight (without tripping) unless pre-defined
							actor:SetNumberValue("MaxMass", math.abs((actor.Mass - mass) * (1 + self.carryCap)) + 1);	-- +1 to avoid zero division (just in case)
						end
					end
				end
				if actor.Health < actor.PrevHealth * self.damage and math.random() > actor.Health/actor.MaxHealth then
					actor.Status = Actor.UNSTABLE;
					actor.AngularVel = actor.AngularVel * 1.5 - actor.Vel.X * math.sqrt(actor.Vel.Magnitude);
				end
				if IsAHuman(actor) then
					local human = ToAHuman(actor);
					if not (human.FGLeg or human.BGLeg) then	-- legless actors crawl
						human:GetController():SetState(Controller.BODY_CROUCH, true);
					end
				end
			end
		end
	end
end