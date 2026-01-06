function FogOfWarScript:StartScript()
	-- variables for performance:
	self.checkTime = 24;		-- MS in between fog updates (faster=smoother, slower=janky)
	self.fowSize = 12;		-- size of the unseen squares (~20 is optimal minimum without any visual fringe bugs)
	self.skipPx = math.floor(self.fowSize * 0.5);
	self.arcFactor = 1/(self.fowSize * 0.71);
	
	self.surrSize = 5;			-- size variable of static surrounding reveal area
	self.circular = false;		-- toggle circular actor surroundings (false = square, less resource-heavy)
	
	self.viewDist = FrameMan.PlayerScreenWidth * 0.4;
	self.viewAngle = math.rad(60);

	-- lower (more intense) values can cause performance loss

	self.checkTimer = Timer();

	self.width = math.floor(SceneMan.SceneWidth/self.fowSize);
	self.height = math.floor(SceneMan.SceneWidth/self.fowSize);

	if ActivityMan:GetActivity().ActivityState ~= Activity.EDITING then
		for i = 1, 4 do
			SceneMan:MakeAllUnseen(Vector(self.fowSize, self.fowSize), i - 1);
		end
	end
end
function FogOfWarScript:UpdateScript()

	if self.checkTimer:IsPastSimMS(self.checkTime) then
		self.checkTimer:Reset();

		if ActivityMan:GetActivity().ActivityState ~= Activity.EDITING then
			local actorCount = 0;
					
			for player = Activity.PLAYER_1, Activity.MAXPLAYERCOUNT - 1 do
				if ActivityMan:GetActivity():PlayerActive(player) and ActivityMan:GetActivity():PlayerHuman(player) then

					local team = ActivityMan:GetActivity():GetTeamOfPlayer(player);
				
					SceneMan:MakeAllUnseen(Vector(self.fowSize, self.fowSize), team);

					for actor in MovableMan.Actors do
						if actor.Team == team and actor.ClassName ~= "ADoor" then
							actor = ToActor(actor);
							actor.CanRevealUnseen = false;
							-- round up the starting position of the rays to reduce flicker
							local viewPos = Vector(math.floor(actor.EyePos.X * self.skipPx + 0.5)/self.skipPx, math.floor(actor.EyePos.Y * self.skipPx + 0.5)/self.skipPx);
							local size = self.surrSize * math.sqrt(actor.Diameter + actor.Height);

							if self.circular then
								local out = math.ceil(10 * (self.surrSize * math.sqrt(actor.Diameter + actor.Height))/self.fowSize);
								for i = 0, out do
									SceneMan:CastSeeRay(actor.Team, viewPos, Vector(out * 2, 0):RadRotate(6.283 * (i/out)), Vector(), 1, self.skipPx);
								end
							else
								SceneMan:RevealUnseenBox(actor.Pos.X - size, actor.Pos.Y - size, size * 2, size * 2, actor.Team);	-- rudimentary, less resource-heavy
							end
							local angle = self.viewAngle;
							if (IsAHuman(actor) or IsACrab(actor)) then
								actor = IsAHuman(actor) and ToAHuman(actor) or ToACrab(actor);
								local view = (self.viewDist + actor.AimDistance) * actor.Perceptiveness;
								if actor:GetController():IsState(Controller.AIM_SHARP) then
									angle = angle * 0.5;
									if actor.EquippedItem and IsHDFirearm(actor.EquippedItem) and ToHDFirearm(actor.EquippedItem).SharpLength > 0 then
										view = view + ToHDFirearm(actor.EquippedItem).SharpLength;
										viewPos = Vector(math.floor(ToHDFirearm(actor.EquippedItem).MuzzlePos.X * self.skipPx + 0.5)/self.skipPx, math.floor(ToHDFirearm(actor.EquippedItem).MuzzlePos.Y * self.skipPx + 0.5)/self.skipPx);
									end
								end
								if actor:IsPlayerControlled() then
									local arc = angle/(math.pi * 2) * (math.pi * 2 * view);
									local rayCount = math.ceil(arc * self.arcFactor);
									for i = 0, rayCount do
										SceneMan:CastSeeRay(actor.Team, viewPos, Vector(view, 0):RadRotate(actor:GetAimAngle(true) - (angle * 0.5) + angle * (i/rayCount)), Vector(), 1, self.skipPx);
									end
								else
									local hitPos = Vector();
									local lookVector = Vector(view, 0):RadRotate(actor:GetAimAngle(true));
									if SceneMan:CastSeeRay(actor.Team, viewPos, lookVector, hitPos, 1, self.skipPx) then
										hitPos = hitPos - lookVector:SetMagnitude(self.skipPx + size * 0.5);
									end
									size = self.surrSize * 10;
									if self.circular then
										size = size * 2;
										local rayCount = math.ceil((math.pi * 2 * size) * self.arcFactor);
										for i = 0, rayCount do
											SceneMan:CastSeeRay(actor.Team, hitPos, Vector(size, 0):RadRotate(6.283 * (i/rayCount)), Vector(), 1, self.skipPx);
										end
									else
										SceneMan:RevealUnseenBox(hitPos.X - size, hitPos.Y - size, size * 2, size * 2, actor.Team);
									end
								end
							end
						end
					end
				end
			end
		end
	end
end