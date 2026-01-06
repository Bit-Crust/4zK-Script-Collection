function SplitScreenScript:StartScript()
	local playerCount = 0;
	self.activity = ToGameActivity(ActivityMan:GetActivity());
	for player = Activity.PLAYER_1, Activity.MAXPLAYERCOUNT - 1 do
		if self.activity:PlayerActive(player) and self.activity:PlayerHuman(player) then
			playerCount = playerCount + 1;
		end
	end
	if playerCount > 1 then
		self.initialized = true;
	end
end
function SplitScreenScript:UpdateScript()
	if self.initialized then
		local players = {};
		for player = Activity.PLAYER_1, Activity.MAXPLAYERCOUNT - 1 do
			if self.activity:PlayerActive(player) and self.activity:PlayerHuman(player) then
				local scrollTarget = CameraMan:GetScrollTarget(self.activity:ScreenOfPlayer(player));
				
				players["scroll"] = scrollTarget;
			end
		end
		local proximity = true;
		for a = 1, #players do
			for b = 1, #players do
				local startPos = players[a];
				local endPos = players[b];
				local dist = SceneMan:ShortestDistance(startPos, endPos, SceneMan.SceneWrapsX);
				if dist:MagnitudeIsGreaterThan((FrameMan.PlayerScreenWidth + FrameMan.PlayerScreenHeight) / 4) then
					proximity = false;
				end
			end
		end
		if proximity then
			CameraMan:SetScrollTarget
		end
	end
end