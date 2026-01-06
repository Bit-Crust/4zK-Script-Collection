function AIBoxesScript:StartScript()
	self.baseActorLimit = 1;
	self.actorsPerBox = 10;
	self.actorsPerBrain = 5;
	
	self.activity = ToGameActivity(ActivityMan:GetActivity());
	
	self.checkTimer = Timer();
	self.checkTimer:SetSimTimeLimitMS(250);
	
	self:CheckActors();
end
function AIBoxesScript:UpdateScript()
	if self.checkTimer:IsPastSimTimeLimit() then
		self.checkTimer:Reset();
		self:CheckActors();
	end
	for player = 0, self.activity.PlayerCount - 1 do
		local screen = self.activity:ScreenOfPlayer(player);
		if screen ~= -1 then
			local team = self.activity:GetTeamOfPlayer(player);
			local actorCapacity = (self.baseActorLimit + self.boxCount[team]) - self.actorCount[team];
			local text = actorCapacity < 0 and "WARNING: AI POWER EXCEEDED BY ".. -actorCapacity .." UNIT".. (actorCapacity < -1 and "S!" or "!") or "AI Control Capacity: ".. self.actorCount[team] .."/".. self.boxCount[team];
			FrameMan:SetScreenText(text, screen, actorCapacity < 4 and 500 or 0, 500, actorCapacity < 0);
		end
	end
end
function AIBoxesScript:CheckActors()
	--Reset values
	self.actorCount = {[Activity.TEAM_1] = 0, [Activity.TEAM_2] = 0, [Activity.TEAM_3] = 0, [Activity.TEAM_4] = 0};
	self.boxCount = {[Activity.TEAM_1] = 0, [Activity.TEAM_2] = 0, [Activity.TEAM_3] = 0, [Activity.TEAM_4] = 0};
	--Accumulate AI power per AI boxes and brain units
	for actor in MovableMan.Actors do
		if actor.Team ~= -1 and actor.Status < Actor.INACTIVE then
			if actor.ClassName ~= "ADoor" and actor.PresetName ~= "Crate" and actor.PresetName ~= "Drop Crate" then
				self.actorCount[actor.Team] = self.actorCount[actor.Team] + 1;
				if string.find(actor.PresetName, "AI Box") then
					self.boxCount[actor.Team] = self.boxCount[actor.Team] + self.actorsPerBox;
				elseif actor:HasObjectInGroup("Brains") then
					self.boxCount[actor.Team] = self.boxCount[actor.Team] + self.actorsPerBrain;
				end
			end
		end
	end
	for team = 0, #self.actorCount - 1 do
		local actorCapacity = (self.baseActorLimit + self.boxCount[team]) - self.actorCount[team];
		if actorCapacity < 0 then
			self.activity:DisableAIs(true, team);
		else
			self.activity:DisableAIs(false, team);
		end
	end
end
function AIBoxesScript:OnPieMenu(pieActor)
	if pieActor and (string.find(pieActor.PresetName, "AI Box") or pieActor:HasObjectInGroup("Brains")) then
		self.activity:AddPieMenuSlice("Kill Weakest Unit", "AIBoxesScriptKill", Slice.UP, self.actorCount[pieActor.Team] > self.boxCount[pieActor.Team] - 3);
	end
end
function AIBoxesScriptKill(pieActor)
	local targetTable = {};
	for actor in MovableMan.Actors do
		if actor.Team == pieActor.Team and not (string.find(actor.PresetName, "AI Box") or actor:HasObjectInGroup("Brains") or actor.ClassName == "ADoor" or actor.PresetName == "Crate" or actor.PresetName == "Drop Crate") and actor.Status < Actor.INACTIVE then
			local priority = math.ceil((actor.Health/actor.MaxHealth) * actor:GetGoldValue(0, 1, 1));
			table.insert(targetTable, {actor = actor, priority = priority});
		end
	end
	local lowest = {actor = nil, priority = 99999};
	for i, unit in pairs(targetTable) do
		if unit.priority < lowest.priority then
			lowest = unit;
		end
	end
	if lowest.actor then
		lowest.actor.Health = 0;
	end
end