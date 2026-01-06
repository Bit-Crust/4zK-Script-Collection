function Gold4KillsScript:StartScript()
	self.killClaimRange = 100 + FrameMan.PlayerScreenWidth * 0.5;
	self.killValueRate = 0.5;
	self.color = 122;	--Yellow
	self.cashSound = CreateSoundContainer("Cash Money", "4GSC.rte");
end
function Gold4KillsScript:UpdateScript()
	--Currently doesn't take gib death to account, still figuring out how to do so
	for actor in MovableMan.Actors do
		if actor.Status == Actor.DYING and actor.Team ~= -1 and not actor:NumberValueExists("Gold4KillsScript") then
			--Find the killer
			local vec = Vector();
			local killer = MovableMan:GetClosestEnemyActor(actor.Team, actor.ViewPoint, self.killClaimRange, vec);	--Give money to closest actor
			if killer and not IsADoor(killer) and killer.Team ~= -1 then
				local player = killer:GetController().Player;
				local screen = ActivityMan:GetActivity():ScreenOfPlayer(player);
				PrimitiveMan:DrawLinePrimitive(screen, actor.Pos, actor.Pos - vec, self.color);
				PrimitiveMan:DrawCirclePrimitive(screen, killer.Pos, killer.Radius + math.sqrt(killer.Diameter), self.color);

				local gold = actor:GetGoldValue(0, self.killValueRate, self.killValueRate);
				ActivityMan:GetActivity():SetTeamFunds(ActivityMan:GetActivity():GetTeamFunds(killer.Team) + gold, killer.Team);
				self.cashSound:Play(killer.Pos);

				local digits = math.max(math.floor(math.log10(math.abs(gold))), 0) + 1;

				local number = gold;
				local pos = killer.AboveHUDPos + Vector(digits * 5, 2);

				for i = 1, digits do
					local digit = number < 0 and math.abs(math.ceil(number % 10)) or math.abs(math.floor(number % 10));
					local gap = digit == 1 and 5 or 6;	--Number 1 will allign better
					
					part = CreateMOSParticle("4GSC.rte/Number " .. digit);
					part.Pos = pos + Vector(-gap, 0);
					pos = part.Pos + Vector(6 - gap, 0);
					MovableMan:AddParticle(part);
					
					number = number * 0.1;
				end
				local part = CreateMOSParticle("4GSC.rte/Gold");
				part.Pos = pos + Vector(-8, 0);
				MovableMan:AddParticle(part);
--[[ include plus / minus signs
				if gold < 0 then
					local part = CreateMOSParticle("4GSC.rte/Minus");
					part.Pos = pos + Vector(-6, 0);
					MovableMan:AddParticle(part);

				elseif gold > 0 then
					local part = CreateMOSParticle("4GSC.rte/Plus");
					part.Pos = pos + Vector(-6, 0);
					MovableMan:AddParticle(part);
				end
]]--
			end
			actor:SetNumberValue("Gold4KillsScript", 1);
		end
	end
end