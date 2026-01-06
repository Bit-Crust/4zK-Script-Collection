function QuickOrder(actor)
	local player = actor:GetController().Player;
	local activity = ToGameActivity(ActivityMan:GetActivity());
	activity:SetLandingZone(SceneMan:MovePointToGround(Vector(actor.Pos.X, 0), 0, 1), player);
	activity:CreateDelivery(player);
end
