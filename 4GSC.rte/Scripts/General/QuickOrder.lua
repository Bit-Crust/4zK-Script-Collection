function QuickOrderScript:StartScript()
	self.activity = ToGameActivity(ActivityMan:GetActivity());
end
function QuickOrderScript:OnPieMenu(pieActor)
	if pieActor and pieActor:HasObjectInGroup("Brains") then
		self.activity:RemovePieMenuSlice("Brain Hunt AI Mode", "");
		self.activity:AddPieMenuSlice("Quick Order", "QuickOrder", Slice.RIGHT, self.activity:GetDeliveryCount(pieActor.Team) == 0);
	end
end
function QuickOrder(actor)
	local player = actor:GetController().Player;
	local activity = ToGameActivity(ActivityMan:GetActivity());
	activity:SetLandingZone(SceneMan:MovePointToGround(Vector(actor.Pos.X, 0), 0, 1), player);
	activity:CreateDelivery(player);
end