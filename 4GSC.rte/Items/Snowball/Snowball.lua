function Update(self)
	if self.RootID == self.ID then
		self.Mass = 1 + math.sqrt(self.Vel.Magnitude);
		if self.ToDelete then
			local damageParticle = CreateMOPixel("4GSC.rte/Ice flake");
			damageParticle.Pos = Vector(self.Pos.X, self.Pos.Y);
			damageParticle.Vel = Vector(self.Vel.X, self.Vel.Y);
			damageParticle.Mass = self.Mass;
			damageParticle.Sharpness = damageParticle.Sharpness * math.random();
			MovableMan:AddParticle(damageParticle);
		end
	else
		self:Deactivate();
		self.Mass = 0.1;
	end
end