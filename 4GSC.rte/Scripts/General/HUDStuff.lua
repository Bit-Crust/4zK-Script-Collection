function HUDScript:StartScript()
	self.weaponNameDuration = 600
	self.weaponSwitchTimer = {}
	self.smallText = true

	self.reloadBarWidth = 20
	self.reloadBarHeight = 2
	self.reloadBarColorFG = 118
	self.reloadBarColorBG = 80
	self.reloadBarTimer = { {}, {} }

	self.crosshairDots = 2
	self.crosshairDotsGap = 7

	self.activity = ActivityMan:GetActivity()
end
function HUDScript:UpdateScript()
	for player = Activity.PLAYER_1, Activity.MAXPLAYERCOUNT - 1 do
		local actor = self.activity:GetControlledActor(player)
		if actor and (IsAHuman(actor) or IsACrab(actor)) then
			actor = IsAHuman(actor) and ToAHuman(actor) or ToACrab(actor)
			local screen = self.activity:ScreenOfPlayer(player)
			local ctrl = actor:GetController()
			local velOffset = actor.Vel * rte.PxTravelledPerFrame

			local crossDistance = actor.AimDistance
			local startPos = actor.EyePos

			local weapons = { actor.EquippedBGItem, actor.EquippedItem }
			for i = 1, #weapons do
				local weapon = weapons[i]
				if weapon then
					if IsHDFirearm(weapon) and ToHDFirearm(weapon):IsReloading() then
						if not self.reloadBarTimer[i][player] then
							self.reloadBarTimer[i][player] = Timer()
						elseif not self.weaponSwitchTimer[player] then
							local drawPos = actor.AboveHUDPos
								- Vector(
									self.reloadBarWidth * 0.5 - 3,
									self.reloadBarHeight - 3 - ((i - 1) * (self.reloadBarHeight + 1))
								)
								+ velOffset
							local barLength = self.reloadBarTimer[i][player].ElapsedSimTimeMS
								/ ToHDFirearm(weapon).ReloadTime
							PrimitiveMan:DrawBoxFillPrimitive(
								screen,
								drawPos,
								drawPos + Vector(self.reloadBarWidth, self.reloadBarHeight - 1),
								self.reloadBarColorBG
							)
							PrimitiveMan:DrawBoxFillPrimitive(
								screen,
								drawPos,
								drawPos + Vector(self.reloadBarWidth * barLength, self.reloadBarHeight - 1),
								self.reloadBarColorFG
							)
						end
					else
						self.reloadBarTimer[i][player] = nil
					end
					if self.weaponSwitchTimer[player] then
						if self.weaponSwitchTimer[player]:IsPastRealMS(self.weaponNameDuration) then
							self.weaponSwitchTimer[player] = nil
						else
							PrimitiveMan:DrawTextPrimitive(
								screen,
								actor.AboveHUDPos + Vector(0, (self.smallText and -23 or -26) + 10 * i) + velOffset,
								weapon.PresetName,
								self.smallText,
								1
							)
						end
					end
					if IsHDFirearm(weapon) then
						startPos = ToHDFirearm(weapon).MuzzlePos
					end
				end
			end
			local crossVec = Vector(crossDistance, 0):RadRotate(actor:GetAimAngle(true))
			for i = 1, self.crosshairDots do
				local dot = CreateMOPixel("Glow Yellow Tiny " .. math.random(3))
				dot.Pos = startPos
					+ crossVec
					+ Vector(crossVec.X, crossVec.Y):SetMagnitude(i * self.crosshairDotsGap)
					+ velOffset
				MovableMan:AddParticle(dot)
			end
			if
				ctrl:IsState(Controller.WEAPON_CHANGE_NEXT)
				or ctrl:IsState(Controller.WEAPON_CHANGE_PREV)
				or ctrl:IsState(Controller.WEAPON_DROP)
				or ctrl:IsState(Controller.WEAPON_PICKUP)
			then
				if self.weaponSwitchTimer[player] then
					self.weaponSwitchTimer[player]:Reset()
				else
					self.weaponSwitchTimer[player] = Timer()
				end
			end
		end
	end
end
