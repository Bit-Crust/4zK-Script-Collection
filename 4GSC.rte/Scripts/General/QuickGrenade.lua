-----------------------------------------------------------
-- works only with 1 player / keyboard + mouse as of now --
-----------------------------------------------------------
function QuickGrenadeScript:StartScript()
	self.grenadeKey = Key.G;
	
	self.throwTimer1 = Timer();	-- works only with one player atm
	self.chargeTime = 1000;		-- charge delay in MS
	
	self.activity = ActivityMan:GetActivity();
end
function QuickGrenadeScript:UpdateScript()
	local actor = self.activity:GetControlledActor(Activity.PLAYER_1);
	if actor and IsAHuman(actor) and actor.Status < Actor.DYING and actor:IsPlayerControlled() then
		actor = ToAHuman(actor);
		local ctrl = actor:GetController();
		if actor:GetNumberValue("QuickGrenadeScript") < 0 then
			if not ctrl:IsState(Controller.WEAPON_FIRE) then
				ctrl:SetState(Controller.WEAPON_CHANGE_PREV, true);	-- equip original weapon
			end
			-- I'm hoping to make it so that firing manually makes the throw manual but cba
			actor:SetNumberValue("QuickGrenadeScript", 0);	-- relevant
		elseif actor:NumberValueExists("QuickGrenadeScript") and actor:GetNumberValue("QuickGrenadeScript") > 0 then

			if IsTDExplosive(actor.EquippedItem) then
				if self.throwTimer1:IsPastSimMS(self.chargeTime) then

					actor:SetNumberValue("QuickGrenadeScript", -1);	-- relevant
				else
					ctrl:SetState(Controller.WEAPON_FIRE, true);

					ctrl:SetState(Controller.WEAPON_CHANGE_NEXT, false);	-- don't switch weapons
					ctrl:SetState(Controller.WEAPON_CHANGE_PREV, false);
				end
			else
				actor:SetNumberValue("QuickGrenadeScript", 0);
			end
		end
		if UInputMan:KeyPressed(self.grenadeKey) then

			actor:EquipThrowable(true);
			if actor.EquippedItem and IsTDExplosive(actor.EquippedItem) then

				if actor:GetNumberValue("QuickGrenadeScript") > 0 then
					ctrl:SetState(Controller.WEAPON_FIRE, false);	-- grenade spam
				end
				self.throwTimer1:Reset();
				self.chargeTime = actor.ThrowPrepTime;
				actor:SetNumberValue("QuickGrenadeScript", math.max(ToTDExplosive(actor.EquippedItem).MaxThrowVel, 1));	-- skip charge on next press
			end
		end		
	end
end