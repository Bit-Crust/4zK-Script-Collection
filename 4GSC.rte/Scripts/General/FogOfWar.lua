function FogOfWarScript:StartScript()
	local var = {};
	
	var.fowSize = 4;
	var.fowVector = Vector(var.fowSize, var.fowSize);
	var.skipPx = var.fowSize - 1;
	var.viewDist = FrameMan.PlayerScreenWidth * 0.4;
	var.viewAngle = math.rad(120);
	var.castUnseenRay = SceneMan.CastUnseenRay;
	var.makeAllUnseen = SceneMan.MakeAllUnseen;
	var.getActivity = ActivityMan.GetActivity;
	var.activity = var.getActivity(ActivityMan);
	var.getTeamOfPlayer = var.activity.GetTeamOfPlayer;
	var.playerActive = var.activity.PlayerActive;
	var.playerHuman = var.activity.PlayerHuman;
	var.width = math.floor(SceneMan.SceneWidth / var.fowSize)
	var.height = math.floor(SceneMan.SceneWidth / var.fowSize)
	var.lastActivityState = var.getActivity(ActivityMan).ActivityState;
	var.team_1 = Activity.TEAM_1;
	var.maxTeamCount = Activity.MAXTEAMCOUNT;
	var.activityEditing = Activity.EDITING;
	var.teamFlags = {};
	var.playerActors = {};

	for team = var.team_1, var.maxTeamCount - 1 do
		if var.lastActivityState ~= var.activityEditing then
			var.makeAllUnseen(SceneMan, var.fowVector, team)
		end

		var.playerActors[team] = {};
		var.teamFlags[team] = false;
	end

	var.player_1 = Activity.PLAYER_1;
	var.maxPlayerCount = Activity.MAXPLAYERCOUNT;

	self.var = var;
end

function FogOfWarScript:UpdateScript()
	local var = self.var;
	local output = Vector();
	
	local activity = var.getActivity(ActivityMan);
	local activityState = activity.ActivityState;
	if activityState ~= var.activityEditing then
		for player = var.player_1, var.maxPlayerCount - 1 do
			if var.playerActive(activity, player) and var.playerHuman(activity, player) then
				local team = var.getTeamOfPlayer(activity, player);
				
				if not var.teamFlags[team] then
					var.teamFlags[team] = true;
					var.makeAllUnseen(SceneMan, var.fowVector, team);

					for actor in MovableMan.Actors do
						actor.CanRevealUnseen = false;

						if actor.Team == team and actor.ClassName ~= "ADoor" and actor.ClassName ~= "Actor" then
							table.insert(var.playerActors[team], actor);
						end
					end
				end
			end
		end
	end

	for team = var.team_1, var.maxTeamCount - 1 do
		for _, actor in pairs(var.playerActors[team]) do
			local player = actor:IsPlayerControlled();
			local eyePos = actor.EyePos;
			local viewPosX = math.floor(eyePos.X * (var.skipPx + 1) + 0.5) / (var.skipPx + 1);
			local viewPosY = math.floor(eyePos.Y * (var.skipPx + 1) + 0.5) / (var.skipPx + 1);
			local viewPos = Vector(viewPosX, viewPosY);
			local size = (actor.Diameter + actor.Height) / 2 - 40;
			local out = 20;

			for theta = 1, out do
				local angle = 2 * math.pi * theta / out;
				local vector = Vector(-size * math.cos(angle), -size * math.sin(angle));
				var.castUnseenRay(SceneMan, team, viewPos, vector, output, 25, var.skipPx, true);
			end

			local angle = var.viewAngle;
			local human = IsAHuman(actor);

			if player and (human or IsACrab(actor)) then
				actor = human and ToAHuman(actor) or ToACrab(actor);
				local view = (var.viewDist + actor.AimDistance) * actor.Perceptiveness;
				local equippedItem = actor.EquippedItem;

				if actor:GetController():IsState(Controller.AIM_SHARP) then
					if equippedItem and IsHDFirearm(equippedItem) then
						local weapon = ToHDFirearm(equippedItem);

						if weapon.SharpLength > 0 then
							view = view + weapon.SharpLength;
						end
					end
				end

				local arc = angle * view / (math.pi * 2 * math.sqrt(1.414));
				local rayCount = math.ceil(arc);
				local tangle = actor:GetAimAngle(true);

				for i = 0, rayCount do
					local angle = tangle - (angle * 0.5) + angle * (i / rayCount);
					local ray = Vector(math.cos(angle) * view, -math.sin(angle) * view);
					var.castUnseenRay(SceneMan, actor.Team, viewPos, ray, output, 25, var.skipPx, true);
				end
			end
		end

		var.playerActors[team] = {};
		var.teamFlags[team] = false;
	end

	var.lastActivityState = activityState;
end

function FogOfWarScript:EndScript()
	for i = 0, 3 do
		SceneMan:RevealUnseenBox(0, 0, SceneMan.SceneWidth, SceneMan.SceneHeight, i);
	end
end