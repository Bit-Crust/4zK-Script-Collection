function Update(self)
	if self.ID ~= self.RootID then
		self.Sharpness = MovableMan:GetMOFromID(self.RootID).Team;
	else
		if self:IsActivated() then
			local bomb = CreateAEmitter("Flare Object");
			bomb.Pos = self.Pos;
			bomb.Vel = self.Vel;
			bomb.AngularVel = self.AngularVel;
			bomb.Sharpness = self.Sharpness;
			bomb.Team = self.Team;
			bomb.IgnoresTeamHits = true;
			MovableMan:AddParticle(bomb);
			self.ToDelete = true;
		end
	end
end