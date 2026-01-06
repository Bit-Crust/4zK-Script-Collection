--230120: introduced a different approach to sharp aim shake
--250120: laying down horizontally now improves accuracy
--203020: enabled sharp aim stance when aiming while moving, moved shakeFactor to a better location
--290320: draw in the gun when reloading
--220720: optional gun condition tag
function RecoilScript:StartScript()
	self.recoilStrength = 1
	self.stutterAI = true -- whether the AI should fire in bursts to avoid accuracy loss
	self.debug = false
	self.conditionAffectsAccuracy = false
end
function RecoilScript:UpdateScript()
	for actor in MovableMan.Actors do
		local items = {}
		local shakeFactor = 1 -- accumulate different values here that will affect accuracy
		local ctrl = actor:GetController()
		if IsAHuman(actor) then
			actor = ToAHuman(actor)
			if actor.EquippedItem and IsHDFirearm(actor.EquippedItem) then
				table.insert(items, ToHDFirearm(actor.EquippedItem))
				if actor:HasObjectInGroup("Actors - Snipers") then
					shakeFactor = shakeFactor * 0.88 -- 12% better intial accuracy for sniper actors
				end
				if ctrl:IsState(Controller.BODY_CROUCH) then
					shakeFactor = shakeFactor * 0.76 -- 24% extra accuracy when crouching (big difference btw)
				end
				if actor.Vel.Magnitude > 3 then
					shakeFactor = shakeFactor * (1 + math.sqrt(actor.Vel.Magnitude) * 0.1)
				else
					shakeFactor = shakeFactor / (1 + math.abs(math.sin(actor.RotAngle)) * 0.2) -- up to additional 10% accuracy boost when horizontal
				end
			end
			if actor.EquippedBGItem and IsHDFirearm(actor.EquippedBGItem) then
				table.insert(items, ToHDFirearm(actor.EquippedBGItem))
				shakeFactor = shakeFactor * 1.3 -- dual-wielding affects accuracy negatively
			end
		elseif IsACrab(actor) then
			if ToACrab(actor).EquippedItem and IsHDFirearm(ToACrab(actor).EquippedItem) then
				table.insert(items, ToHDFirearm(ToACrab(actor).EquippedItem))
				shakeFactor = 0.68 -- crabs get a slight accuracy boost
			end
		end
		if self.conditionAffectsAccuracy then
			shakeFactor = shakeFactor + (1 - (actor.Health / actor.MaxHealth))
		end
		local aiming = ctrl:IsState(Controller.AIM_SHARP)
		local playerControlled = actor:IsPlayerControlled()
		for i = 1, #items do
			local weapon = items[i]
			local parent = weapon:GetParent()
			-- handle dual-wielding mechanics
			if i == 2 then
				local weaponFG = items[1]
				-- reload BG weapon when double-tapping reload or after FG weapon finishes reloading
				if not weapon:IsFull() then
					if
						(weaponFG:DoneReloading() and not ctrl:IsState(Controller.WEAPON_FIRE))
						or (weaponFG:IsReloading() and ctrl:IsState(Controller.WEAPON_RELOAD))
					then
						weapon:Reload()
					end
				end
			end
			-- save original values
			if not weapon:NumberValueExists("SharpLength") then
				weapon:SetNumberValue("SharpLength", weapon.SharpLength)
				weapon:SetNumberValue("ShakeRange", weapon.ShakeRange + 0.1)
				-- simulate accurate first shot by diminishing sharpshake exponentially (while the effct is also exponential)
				weapon:SetNumberValue("SharpShakeRange", math.sqrt(weapon.SharpShakeRange))
				weapon:SetNumberValue("NoSupportFactor", math.min(weapon.NoSupportFactor, 1))
				local reference = CreateHDFirearm(weapon:GetModuleAndPresetName())
				weapon:SetNumberValue("StanceOffset.X", reference.StanceOffset.X)
				weapon:SetNumberValue("StanceOffset.Y", reference.StanceOffset.Y)
				DeleteEntity(reference)
			end
			if self.conditionAffectsAccuracy then
				shakeFactor = shakeFactor
					+ (weapon.GibWoundLimit > 0 and (weapon.WoundCount / weapon.GibWoundLimit) or 0)
			end
			if ctrl:IsState(Controller.BODY_CROUCH) then
				weapon.NoSupportFactor = (1 + weapon:GetNumberValue("NoSupportFactor")) * 0.5 -- support hand doesn't matter as much when crouching
			else
				weapon.NoSupportFactor = weapon:GetNumberValue("NoSupportFactor")
				if weapon:IsReloading() then -- draw in the gun when reloading
					weapon.StanceOffset = Vector(
						weapon:GetNumberValue("StanceOffset.X") - 2,
						weapon:GetNumberValue("StanceOffset.Y") + 4
					) * 0.4
					ctrl:SetState(Controller.AIM_SHARP, false)
				elseif (aiming or weapon:DoneReloading()) and actor.Status == Actor.STABLE then -- display sharp stance offset always when aiming
					if not weapon:NumberValueExists("StanceOffset") then
						weapon:SetNumberValue("StanceOffset", 1)
					end
					-- Reach out with arms if dual-wielding
					if #items == 2 and parent then
						weapon.SharpStanceOffset = Vector(ToMOSprite(parent):GetSpriteWidth(), -1)
					end
					weapon.StanceOffset = Vector(weapon.SharpStanceOffset.X, weapon.SharpStanceOffset.Y)
				elseif weapon:NumberValueExists("StanceOffset") then
					weapon:RemoveNumberValue("StanceOffset")
					weapon.StanceOffset = Vector(
						weapon:GetNumberValue("StanceOffset.X"),
						weapon:GetNumberValue("StanceOffset.Y")
					)
				end
			end
			local sharpRatio = weapon.SharpLength / weapon:GetNumberValue("SharpLength")
			if weapon.Magazine then
				if
					self.stutterAI
					and aiming
					and (weapon.ActivationDelay == 0 and weapon.RateOfFire < 2000)
					and not (playerControlled or weapon:HasObjectInGroup("Tools"))
				then
					if math.random() > (sharpRatio * 1.5) then
						ctrl:SetState(Controller.WEAPON_FIRE, false) -- hold off fire to avoid too much recoil
					end
				end
				if weapon.FiredFrame then
					local setAngle = 0.5 / (math.abs(weapon.SharpLength * 0.1) + 1)
					local round = weapon.Magazine.NextRound
					local parentMass = parent and math.abs(parent.Mass) or 0
					if round and round.NextParticle then
						-- diminish effect exponentially (with square root) to avoid radical differences between weapons
						local total = math.sqrt(
							math.abs(
								round.NextParticle.Mass
									* round.FireVel
									* round.ParticleCount
									* weapon.RecoilTransmission
							)
						) * weapon.RoundsFired
						weapon.SharpLength = weapon.SharpLength / (1 + total / (1 + parentMass) * shakeFactor)
					else
						weapon.SharpLength = weapon.SharpLength / (1 + math.abs(weapon.Mass) / (1 + parentMass))
					end
				end
			end
			if weapon.SharpLength > 0 then
				local sharpTotal = weapon:GetNumberValue("SharpLength") / shakeFactor
				if weapon.SharpLength < sharpTotal then
					weapon.SharpLength = weapon.SharpLength + (sharpTotal / weapon.SharpLength)
				elseif weapon.SharpLength > sharpTotal then
					weapon.SharpLength = sharpTotal
				end
				weapon.ShakeRange = weapon:GetNumberValue("ShakeRange") / sharpRatio
				weapon.SharpShakeRange = weapon:GetNumberValue("SharpShakeRange") / sharpRatio
			end
			if self.debug and playerControlled then
				PrimitiveMan:DrawTextPrimitive(
					actor.AboveHUDPos + Vector(-20, -30),
					"ShakeRange = " .. math.floor(weapon.ShakeRange * 10 + 0.5) * 0.1,
					true,
					0
				)
				PrimitiveMan:DrawTextPrimitive(
					actor.AboveHUDPos + Vector(-20, -20),
					"SharpRange = " .. math.floor(weapon.SharpShakeRange * 10 + 0.5) * 0.1,
					true,
					0
				)
				PrimitiveMan:DrawTextPrimitive(
					actor.AboveHUDPos + Vector(-20, -10),
					"SharpLngth = " .. math.floor((weapon.SharpLength + 0.5) * 0.1) * 10,
					true,
					0
				)
			end
		end
	end
end
